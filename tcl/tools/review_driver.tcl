# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
########################################################################
### The engine pass behind Game Review and Move Comment.
###
### The pass runs on its own engine connection (id 20) so it never disturbs the
### analysis window's search: changing MultiPV on a window's engine restarts what
### the user is watching (::enginewin::changeOption), and a review that borrowed
### that connection would do the same.
###
### The driver is deliberately dumb about positions: the caller hands it
### {ply positionSpec} pairs, the same shape ::engine::send Go takes, because
### turning a game into position specs needs the game commands and this module
### must stay testable without them.
###
### onprogress {done total ply lines} reports each finished position, and ondone
### {results} fires exactly once per pass: on the last reply, or when the engine
### is lost. A results dict with fewer plies than the positions handed in is how a
### pass that was cut short is reported.

namespace eval reviewdriver {}

variable job
variable seq 0

# The pass ::reviewdriver::run has in flight (token, snapshot, cursor, options),
# and the public half of it that ::reviewdriver::status reports. Declared here so
# that a fresh session and a refused run start from the same empty state.
namespace eval ::reviewdriver {
    variable pass {}
    variable state {}
    # The coach's queue, while a run is waiting on it: the answers are the last
    # thing a review writes, so this is the one part of a run that outlives the
    # engine.
    variable proseJob {}
}

set ::reviewdriver::ENGINE_ID 20
# Extra connections for callers that run several passes at once (the Woodpecker evaluation): ids 21..28.
set ::reviewdriver::LAST_ID 28

# Whether an engine window may take this connection id. Window ids come from the
# same pool as every other engine connection, and ::engine::connect closes
# whatever already holds the id it is given, so a window opened on the pass's id
# would take the pass's engine - and the pass would take the window's.
# ::enginewin::Open asks this before it takes an id.
proc ::reviewdriver::reservedId {id} {
    return [expr {[string is integer -strict $id] && $id >= $::reviewdriver::ENGINE_ID && $id <= $::reviewdriver::LAST_ID}]
}

# Start one pass. `cloud` is the cloud pre-pass switch, and it defaults to OFF:
# a caller that has not read the configuration asks Lichess nothing, so a new
# caller cannot fall into the cloud by omission. ::reviewdriver::run passes
# ::review::effective's answer for the engine config; the verifier passes 0 on
# purpose (a stored evaluation is not a second opinion - ::reviewverify::begin
# says why).
proc ::reviewdriver::start {enginecfg positions mpv lim onprogress ondone {cloud 0} {variant standard} {id ""}} {
    variable job
    variable seq
    if {$id eq ""} { set id $::reviewdriver::ENGINE_ID }
    if {[::reviewdriver::busy $id]} {
        error "engine $id is already running a pass"
    }
    # A new cloud-enabled pass starts asking again: the last pass's transport
    # failure was that pass's answer, not the session's. A pass with the pre-pass
    # off neither clears the flag nor sets it.
    if {$cloud && [::reviewdriver::cloudModule]} {
        ::reviewcloud::newPass
    }
    incr seq
    set token "pass$seq"
    set job($token) [dict create \
        id $id enginecfg $enginecfg positions $positions index -1 \
        mpv $mpv limits $lim results {} lines {} shown {} configured 0 \
        stopped 0 onprogress $onprogress ondone $ondone \
        cloud $cloud variant $variant sources {} waiting "" inflight "" \
        decided {} cloudwins {}]
    set exe [lindex $enginecfg 1]
    set args [lindex $enginecfg 2]
    ::engine::setLogCmd $id {}
    if {[catch {
        # The preset's args go in as one element, the way ::enginewin and
        # ::engineNoWin pass them: ::engine::connect takes the protocol from its
        # last positional, so splatting here either swallows "uci" into the
        # engine's own argv (Stockfish runs it as a command and exits) or gives
        # connect more positionals than it has parameters.
        ::engine::connect $id [list ::reviewdriver::callback $token] $exe $args uci
    } err]} {
        unset -nocomplain job($token)
        error $err
    }
    return $token
}

# Is a pass using this engine id? A finished pass leaves its connection open
# until the queued close runs, so the id can be occupied with nothing to run.
proc ::reviewdriver::busy {id} {
    variable job
    foreach token [array names job] {
        if {[dict get $job($token) id] eq $id} {
            return 1
        }
    }
    return 0
}

# Stop a pass: no further positions are started and the engine is closed.
# `restore` is 0 when the game the pass was reading has gone (a new game was
# loaded): putting the old cursor back would move the board in the new game.
proc ::reviewdriver::stop {token {restore 1}} {
    variable job
    variable pass
    variable state
    variable lineAt
    if {![info exists job($token)]} {
        return 0
    }
    set id [dict get $job($token) id]
    # A reply that arrives after the pass is gone has no position to belong to.
    foreach key {waiting inflight} {
        set handle ""
        catch { set handle [dict get $job($token) $key] }
        if {$handle ne "" && [::reviewdriver::cloudModule]} {
            catch { ::reviewcloud::drop $handle }
        }
    }
    unset job($token)
    unset -nocomplain lineAt($token)
    catch { ::engine::send $id StopGo }
    ::reviewdriver::closeSoon $id
    # A run of ours that is stopped here writes nothing - the write phase only
    # ever runs once the search has finished - and puts the reader back where
    # the pass found them, which cursorSave has already walked out of.
    if {[dict size $pass] && [dict get $pass token] eq $token} {
        set p $pass
        set pass {}
        dict set state state cancelled
        # The run is over, so it ends the way every run ends: the pane stops
        # drawing it, the reader goes back if the game is still there, and the
        # board is told - which is the only signal ::enginewin gets to hand the
        # window back (its status line and its Cancel button). A cancelled pass
        # that ended any other way left the window live over a run that was gone.
        ::reviewdriver::endRun $p $restore
    }
    return 1
}

# The caller's completion hook, if it gave one: called exactly once per pass,
# with the run's status. `stop` calls it for a cancelled run and `endRun` for one
# that finished or failed, so a caller that chains passes (annotate mode's batch)
# has one place to advance from and a cancel is not a pass it waits forever for.
proc ::reviewdriver::runDoneHook {p} {
    set done ""
    catch { set done [dict get $p done] }
    if {$done eq ""} { return }
    catch { {*}$done [::reviewdriver::status] }
    return
}

# Nothing may close a connection from inside an engine reply. ::engine::close runs
# ::engine::destroy_, which unsets the arrays ::engine::reply walks *after* the
# callback returns, so a close in finish, or in an onprogress handler that stops the
# pass, throws on every completed pass. Queue the close instead, and take the channel
# it was queued for: a pass that starts in the meantime has its own connection and
# must keep it.
proc ::reviewdriver::closeSoon {id} {
    set channel ""
    catch { set channel $::engconn(channel_$id) }
    if {$channel eq ""} {
        return
    }
    after idle [list ::reviewdriver::closeConn $id $channel]
}

proc ::reviewdriver::closeConn {id channel} {
    if {![info exists ::engconn(channel_$id)]} {
        return
    }
    if {$::engconn(channel_$id) ne $channel} {
        return
    }
    catch { ::engine::close $id }
    # The connection is free, and this is the one point where the old one is
    # known to be gone: a verification queued behind it can start now. A queued
    # search would otherwise wait for an event that has already been and gone.
    if {[llength [info commands ::reviewverify::advance]]} {
        catch { ::reviewverify::advance }
    }
}

# The engine messages for a pass.
proc ::reviewdriver::callback {token msg} {
    variable job
    if {![info exists job($token)]} {
        return
    }
    lassign $msg msgType msgData
    switch -- $msgType {
        "InfoConfig" {
            # SetOptions answers with another InfoConfig: configure once.
            if {[dict get $job($token) configured]} {
                return
            }
            dict set job($token) configured 1
            ::reviewdriver::configure $token
            ::reviewdriver::next $token
        }
        "InfoPV" {
            ::reviewdriver::collect $token $msgData
        }
        "InfoBestMove" {
            # The last MultiPV set of a position can arrive inside the throttle's
            # window and never be drawn; publishing it here costs one paint and
            # leaves the reader looking at the lines the search actually ended on.
            catch { ::reviewdriver::publishLines $token 1 }
            ::reviewdriver::next $token
        }
        "InfoReady" {
            # The engine was stopped: ::reviewdriver::cloudArrived sends StopGo
            # when a cloud reply is deeper than the depth bound, and the engine
            # layer answers that with InfoReady (it suppresses InfoBestMove on
            # a stop). The search is over, and its last set deserves the same
            # flush before the pass moves on.
            catch { ::reviewdriver::publishLines $token 1 }
            ::reviewdriver::next $token
        }
        "InfoDisconnected" {
            # The process died mid-pass: its connection is already gone, and the
            # caller would otherwise wait forever for a pass nobody will finish.
            ::reviewdriver::lost $token
        }
    }
}

proc ::reviewdriver::configure {token} {
    variable job
    set id [dict get $job($token) id]
    set opts [list [list MultiPV [dict get $job($token) mpv]]]
    # ::review::effective, not the preset itself: a pass is a second engine, and
    # that is where the ceiling on the threads and hash it may take lives. Ask
    # the preset here and a 110 GB transposition table is allocated twice.
    #
    # The preset is the user's choice, for the verifier as much as for the pass:
    # a second opinion is configured from ITS preset - its threads, its hash,
    # under the review's own caps - and is only made to search as deep or as long
    # as the pass by the limits `Go` carries. The pass's limits therefore do not
    # change which threads the second engine asks for.
    set eff [::review::effective [dict get $job($token) enginecfg]]
    foreach key {threads hash} {
        set value [dict get $eff $key]
        if {$value ne ""} {
            lappend opts [list [expr {$key eq "threads" ? "Threads" : "Hash"}] $value]
        }
    }
    ::engine::send $id SetOptions $opts
}

# Whether a line's score is something ::reviewdriver::lineScore would use.
# `cp` and `mate` are measurements; `lowerbound`/`upperbound` are how far a search
# had got when it stopped, which is not a verdict - so a bound must never take a
# MultiPV slot from a line that can be judged, however deep it got.
proc ::reviewdriver::exactScore {score_type} {
    return [expr {$score_type eq "cp" || $score_type eq "mate"}]
}

# Keep the best line seen for each MultiPV slot of the current position: a
# verdict first, then the deepest one, and the later line when two are equally
# good.
#
# The order matters only since a pass can be cut off by time. A capped search
# reports a slot as a bound at the depth it had reached, then finishes the line;
# ranking by depth alone let the bound hold the slot - the exact line at the same
# depth was "not deeper" and was dropped, and a deeper bound overwrote an exact
# line already in hand. Either way ::reviewdriver::lineScore refuses what was
# kept and the ply gets no verdict at all.
#
# Two lines at the same depth and the same kind are the engine repeating itself,
# or finishing an iteration: the later one is the fresher reading of the same
# search, so it takes the slot rather than leaving a stale line in hand.
#
# A line with no depth at all is still a line: an engine may omit `depth`, and
# ::uci::parseline leaves the slot empty when it does. Dropping those recorded
# every such ply as unjudged. With no depth the line ranks below any measured
# one - zero against the -1 "nothing yet" sentinel - so it fills an empty slot
# and loses to a real depth, which is what the collector did before this ranking
# was written.
proc ::reviewdriver::collect {token msgData} {
    variable job
    lassign $msgData multipv depth seldepth nodes nps hashfull tbhits time \
        score score_type score_wdl pv
    if {$multipv eq "" || $score eq ""} {
        return
    }
    if {![string is integer -strict $depth]} {
        set depth 0
    }
    set lines [dict get $job($token) lines]
    set oldDepth -1
    set oldExact 0
    if {[dict exists $lines $multipv]} {
        lassign [dict get $lines $multipv] oldDepth oldScore oldType oldPv
        set oldExact [::reviewdriver::exactScore $oldType]
    }
    set exact [::reviewdriver::exactScore $score_type]
    if {$exact < $oldExact} {
        return
    }
    if {$exact == $oldExact && $depth < $oldDepth} {
        return
    }
    dict set lines $multipv [list $depth $score $score_type $pv]
    dict set job($token) lines $lines
    # What the pane shows is this position's slot set as it stands: a slot it
    # has not reported yet keeps the previous depth's line, as the engine
    # window's own MultiPV list does. The set starts empty at each position (see
    # ::reviewdriver::next) - the pane is not repainted until the new position
    # reports, so it does not blink, but a line from the position before is never
    # drawn under this one's board.
    # Once a deeper cloud reply has won this position, its set is what the pane
    # shows and the verdict uses: the local search's last lines before it stops
    # do not replace it.
    if {[dict exists $job($token) index] \
            && [dict exists $job($token) cloudwins [dict get $job($token) index]]} {
        return
    }
    set shown {}
    catch { set shown [dict get $job($token) shown] }
    dict set job($token) shown \
        [dict merge $shown [dict create $multipv [list $depth $score $score_type $pv]]]
    # The pane follows the search, not the position boundaries: the reader is
    # watching the lines being considered, and a line a ply old is not that.
    # publishLines throttles, so an Info line is not a paint.
    ::reviewdriver::publishLines $token
}

# Is the cloud pre-pass module in this tree? A harness that drives the driver
# without it (the driver's own, annotate's) then behaves exactly as a pass with
# the pre-pass off, and the pass never depends on a module it did not load.
proc ::reviewdriver::cloudModule {} {
    return [expr {[llength [info commands ::reviewcloud::begin]] > 0}]
}

proc ::reviewdriver::next {token} {
    variable job
    if {![info exists job($token)]} {
        return
    }
    while {1} {
        set j $job($token)
        set positions [dict get $j positions]
        set index [dict get $j index]
        if {$index >= 0} {
            # The position we were searching has finished: keep what it found,
            # which is the cloud's evaluation when that one is deeper.
            lassign [lindex $positions $index] ply spec
            set lines [::reviewdriver::settle $token $index $ply]
            set results [dict get $j results]
            dict set results $ply $lines
            dict set job($token) results $results
            dict set job($token) lines {}
            if {[dict get $j onprogress] ne ""} {
                catch { {*}[dict get $j onprogress] [expr {$index + 1}] [llength $positions] $ply $lines }
                # The handler may have stopped the pass. Then there is no job to
                # advance and no engine left to search the next position.
                if {![info exists job($token)]} {
                    return
                }
            }
        }
        incr index
        if {$index >= [llength $positions]} {
            ::reviewdriver::finish $token
            return
        }
        dict set job($token) index $index
        dict set job($token) lines {}
        # The slot set starts again too. The pane is not repainted here, so it
        # keeps the last lines until this position reports - but a slot left over
        # from the position before must not be merged into this one's set, where
        # it would be numbered and signed from this position's FEN.
        dict set job($token) shown {}
        lassign [lindex $positions $index] ply spec
        # This position has reported no line yet. The pane keeps the lines of the
        # one before until this position answers - a static display, as the engine
        # window's own MultiPV list is - and its board has already moved here
        # through runProgress.
        set id [dict get $j id]
        # The cloud first: a position it already covers at the depth the pass was
        # asked for is not searched again. ::reviewcloud decides, from the
        # position's own FEN and the pass's limits.
        set action local
        set decision ""
        if {[dict get $j cloud] && [::reviewdriver::cloudModule]} {
            catch {
                set decision [::reviewcloud::begin [list $token $index] $spec \
                    [dict get $j limits] [dict get $j mpv] [dict get $j variant] \
                    [list ::reviewdriver::cloudArrived $token]]
                set action [dict get $decision action]
            }
        }
        if {$action eq "cloud"} {
            # No Go at all for this position.
            dict set job($token) decided $index [dict create \
                lines [dict get $decision lines] depth [dict get $decision depth]]
            # The pane shows what the run considered, and for this position that
            # is the cloud's set: it is the evaluation the verdict will use, and a
            # pane left on the position before would be showing lines this run
            # never considered here.
            dict set job($token) shown [dict get $decision lines]
            # Forced: the position before has just flushed its own set, so an
            # unforced publish lands inside the throttle and is dropped, leaving
            # the old lines under this position's board.
            ::reviewdriver::publishLines $token 1
            continue
        }
        if {$action eq "wait"} {
            # The lookup decides whether this position is searched at all; the
            # pass continues from ::reviewdriver::cloudArrived. The wait is
            # bounded: a transport that never reports back (a curl that hangs, a
            # Windows Tcl handed a program it could not start) would otherwise
            # leave the pass on this position for ever - the review that stops on
            # its first position and never moves.
            dict set job($token) waiting [list $token $index]
            ::reviewdriver::cloudDeadline $token
            return
        }
        dict set job($token) waiting ""
        if {$action eq "query"} {
            dict set job($token) inflight [list $token $index]
        } else {
            dict set job($token) inflight ""
        }
        # Both bounds in one Go, built by ::enginelimits::goLimits from the dict
        # ::review::passLimits decided: the preset's depth (or the unconfigured
        # one) and, when the preset sets one, its time cap. The engine stops at
        # whichever comes first.
        ::engine::send $id Go [list $spec [::enginelimits::goLimits [dict get $j limits]]]
        return
    }
}

# The depth of a line dict's PRIMARY line - MultiPV 1 - never the deepest slot.
# A deeper second-best line is not a deeper evaluation of the position.
proc ::reviewdriver::primaryDepth {lines} {
    if {![dict exists $lines 1]} { return 0 }
    set depth [lindex [dict get $lines 1] 0]
    if {![string is integer -strict $depth]} { return 0 }
    return $depth
}

# What one finished position keeps: the local lines, or the cloud's evaluation
# when that one is deeper. Also records where the evaluation came from, so a
# report can say which positions the cloud answered.
#
# A cloud evaluation is adopted on three conditions, in this order:
#   * the search was stopped because the cloud was deeper than the depth bound;
#   * the local search produced nothing (the engine refused or went away);
#   * the cloud is strictly deeper than the local primary line. A tie is local:
#     the local engine is the one the user configured.
proc ::reviewdriver::settle {token index ply} {
    variable job
    variable state
    set j $job($token)
    set local [dict get $j lines]
    set chosen ""
    set source local
    set depth 0
    set decided ""
    catch { set decided [dict get $j decided $index] }
    if {$decided ne ""} {
        set chosen [dict get $decided lines]
        set source cloud
        set depth [dict get $decided depth]
    } else {
        set entry ""
        if {[::reviewdriver::cloudModule]} {
            set entry [::reviewcloud::take [list $token $index]]
        }
        set cloudLines ""
        if {$entry ne ""} {
            set cloudLines [::reviewcloud::usable $entry [dict get $j mpv]]
        }
        set C -1
        if {[::reviewdriver::cloudModule]} {
            set C [::reviewcloud::depth $entry]
        }
        set L [::reviewdriver::primaryDepth $local]
        set cloudwins 0
        catch { set cloudwins [dict get $j cloudwins $index] }
        if {$cloudLines ne ""} {
            if {$cloudwins} {
                set chosen $cloudLines
                set source cloud
                set depth $C
            } elseif {![llength $local]} {
                set chosen $cloudLines
                set source cloud
                set depth $C
            } elseif {[::reviewcloud::decide 0 1 $C $L] eq "cloud"} {
                set chosen $cloudLines
                set source cloud
                set depth $C
            }
        }
        if {$chosen eq ""} {
            set chosen $local
            set source local
            set depth $L
        }
    }
    dict set job($token) sources $ply [dict create source $source depth $depth]
    # The pre-pass's own tally, kept on the run's live state so the status line can
    # say how much of the pass the cloud answered. It is a fact about this run, not
    # about the game: it goes nowhere near the game's record.
    if {$source eq "cloud"} {
        set n 0
        catch { set n [dict get $state cloudAdopted] }
        dict set state cloudAdopted [expr {$n + 1}]
    }
    return $chosen
}

# A cloud reply landed.
#
# Two cases. The pass may be WAITING for it (a depth bound with no time cap): the
# position is not searched at all unless the cloud is too shallow. Or a local
# search is running beside it (a time cap) and the cloud is already deeper than
# the depth bound, in which case the search cannot reach past it and is stopped
# rather than run out. A reply merely AT the bound does not stop the search: the
# search can still reach it, and a tie goes to the local engine, so the reply is
# left for the comparison at completion.
proc ::reviewdriver::cloudArrived {token handle entry} {
    variable job
    if {![info exists job($token)]} { return }
    if {![::reviewdriver::cloudModule]} { return }
    set j $job($token)
    if {[dict get $j waiting] eq $handle} {
        ::reviewdriver::cloudWaitDone $token $handle $entry
        return
    }
    if {[dict get $j inflight] ne $handle} { return }
    if {$entry eq ""} { return }
    set lines [::reviewcloud::usable $entry [dict get $j mpv]]
    if {$lines eq ""} { return }
    set D 0
    catch { set D [dict get [dict get $j limits] depth] }
    if {![::reviewcloud::deeper $D [dict get $entry depth]]} { return }
    set index [dict get $j index]
    dict set job($token) cloudwins $index 1
    # The pane shows the set the verdict is about to use: a deeper cloud reply is
    # this position's evaluation, and the local search is being stopped for it.
    dict set job($token) shown $lines
    ::reviewdriver::publishLines $token
    catch { ::engine::send [dict get $j id] StopGo }
    return
}

# The reply a depth-only pass was waiting for: adopt the cloud and move on, or
# search the position locally after all.
proc ::reviewdriver::cloudWaitDone {token handle entry} {
    variable job
    if {![info exists job($token)]} { return }
    set j $job($token)
    ::reviewdriver::cloudDeadlineOff $token
    dict set job($token) waiting ""
    set index [dict get $j index]
    lassign [lindex [dict get $j positions] $index] ply spec
    set lines ""
    if {$entry ne ""} {
        set lines [::reviewcloud::usable $entry [dict get $j mpv]]
    }
    set D 0
    catch { set D [dict get [dict get $j limits] depth] }
    set adopt 0
    if {$lines ne ""} {
        set adopt [expr {[::reviewcloud::decide $D 0 [dict get $entry depth] 0] eq "cloud"}]
    }
    ::reviewcloud::drop $handle
    if {$adopt} {
        dict set job($token) decided $index [dict create \
            lines $lines depth [dict get $entry depth]]
        # The pane shows the set the verdict uses, as on the cached path.
        dict set job($token) shown $lines
        catch { ::reviewdriver::publishLines $token 1 }
        ::reviewdriver::next $token
        return
    }
    ::engine::send [dict get $j id] Go [list $spec [::enginelimits::goLimits [dict get $j limits]]]
    return
}

# How long a depth-only pass waits for a cloud reply before searching the
# position itself. A real lookup is one cheap HTTP call with a ten-second cap on
# curl's own side; this is the backstop for the transport that never reports back
# at all, which is the one failure a timeout cannot see.
proc ::reviewdriver::cloudWaitMs {} {
    return 15000
}

# Start the backstop for the position the pass is waiting on.
proc ::reviewdriver::cloudDeadline {token} {
    variable job
    if {![info exists job($token)]} { return }
    ::reviewdriver::cloudDeadlineOff $token
    dict set job($token) cloudTimer \
        [after [::reviewdriver::cloudWaitMs] [list ::reviewdriver::cloudTimedOut $token [dict get $job($token) waiting]]]
    return
}

# Cancel it. Called when the reply lands and when the run ends: an `after` that
# fires against a job nobody is holding is a stray callback at best.
proc ::reviewdriver::cloudDeadlineOff {token} {
    variable job
    if {![info exists job($token)]} { return }
    catch { after cancel [dict get $job($token) cloudTimer] }
    catch { dict unset job($token) cloudTimer }
    return
}

# The reply did not come. The pass searches the position itself and stops asking
# for the rest of the run: a review that waits for ever on its first position is
# the worst outcome available, and one slow position is not worth the risk of it.
proc ::reviewdriver::cloudTimedOut {token handle} {
    variable job
    variable state
    if {![info exists job($token)]} { return }
    if {[dict get $job($token) waiting] ne $handle} { return }
    catch { ::reviewcloud::giveUp $handle }
    catch { dict incr state cloudTimeouts }
    ::reviewdriver::cloudWaitDone $token $handle ""
    return
}

proc ::reviewdriver::finish {token} {
    variable job
    variable state
    variable lineAt
    if {![info exists job($token)]} {
        return
    }
    set j $job($token)
    ::reviewdriver::cloudDeadlineOff $token
    set id [dict get $j id]
    set results [dict get $j results]
    set done [dict get $j ondone]
    unset job($token)
    unset -nocomplain lineAt($token)
    # finish runs inside the last InfoBestMove reply, so the close is queued rather
    # than done here; ondone still sees the whole result.
    ::reviewdriver::closeSoon $id
    # Where each evaluation came from, before the run reports: the status is what
    # a report or a future UI reads.
    if {![dict size $state]} { set state [::reviewdriver::blankState] }
    dict set state sources [dict get $j sources]
    if {$done ne ""} {
        catch { {*}$done $results }
    }
    return $results
}

# The engine is gone: report what finished and forget the pass. Nothing is closed,
# because there is nothing left to close.
proc ::reviewdriver::lost {token} {
    variable job
    variable state
    variable lineAt
    if {![info exists job($token)]} {
        return
    }
    set j $job($token)
    set results [dict get $j results]
    # The position that was searching when the engine went away still has an
    # evaluation if the cloud answered: a local failure falls back to it. The
    # local lines it had are not recorded - a half-finished search is not a
    # result, which is why a lost pass reports fewer positions than it planned.
    #
    # The sources are built here rather than in the job dict: the source of the
    # position this fallback answers belongs in the status this proc publishes,
    # and the job dict is discarded a few lines below.
    set sources [dict get $j sources]
    set index [dict get $j index]
    if {$index >= 0 && [::reviewdriver::cloudModule]} {
        lassign [lindex [dict get $j positions] $index] ply spec
        set entry [::reviewcloud::take [list $token $index]]
        set lines ""
        if {$entry ne ""} {
            set lines [::reviewcloud::usable $entry [dict get $j mpv]]
        }
        if {[llength $lines]} {
            dict set results $ply $lines
            dict set sources $ply [dict create \
                source cloud depth [::reviewcloud::depth $entry]]
        }
    }
    if {![dict size $state]} { set state [::reviewdriver::blankState] }
    dict set state sources $sources
    unset job($token)
    unset -nocomplain lineAt($token)
    set done [dict get $j ondone]
    if {$done ne ""} {
        catch { {*}$done $results }
    }
    # A lost connection is free in the same way a closed one is, but this runs
    # inside InfoDisconnected while ::engine::destroy_ is still tearing the old
    # connection down. Advancing synchronously would open the replacement on the
    # same id before destroy_ finished and then lose its callback. Wait a turn,
    # as the close path does.
    if {[llength [info commands ::reviewverify::advance]]} {
        catch { after idle ::reviewverify::advance }
    }
    return $results
}

########################################################################
### The half the caller owns: the plan, the verdicts, and the write.
###
### Everything above only searches positions it is handed. What turns the
### engine's messages into a review is three decisions that need the game and
### the settings:
###
###   * which positions to search, read from the snapshot map - the board is
###     never moved to build them, and never read again once the pass is over;
###   * what the engine's lines mean for one move: a label, and the White's-POV
###     [%eval] of the position after the move;
###   * searching the whole line first and writing afterwards, because a write
###     navigates the game, and an open engine window would re-enter its
###     sendPosition from the middle of the pass.

# The positions a pass searches, as the {ply positionSpec} pairs
# ::reviewdriver::start takes. ::review::searchPlies decides which positions and
# in what order; this only reads where each one is from the snapshot map.
# A position the map cannot name, and an empty spec, are dropped: an empty
# positional argument is a Go with no position in it.
proc ::reviewdriver::positions {map plies bookEnd} {
    return [::reviewdriver::planPositions $map [::review::plan $plies $bookEnd]]
}

# The positions a list of moves needs searched: the reference position before
# each move it judges, plus the position after each one, so the move can still be
# judged when the engine did not rank the move played (judge falls back to the
# searched successor).
#
# The plan is the caller's: ::review::plan is the whole line, but a single move
# has to be reviewable on its own (Move Comment writes one move and no others),
# and the positions follow from the moves rather than being worked out again.
# A position the map cannot name, and an empty spec, are dropped: an empty
# positional argument is a Go with no position in it.
proc ::reviewdriver::planPositions {map plan} {
    if {![llength $plan]} { return {} }
    set want {}
    foreach ply $plan { lappend want [expr {$ply - 1}] $ply }
    set out {}
    foreach ply [lsort -unique -integer $want] {
        if {$ply < 0} { continue }
        set spec ""
        if {[catch { set spec [dict get [dict get $map positions] $ply] }]} {
            continue
        }
        if {[string trim $spec] eq ""} {
            continue
        }
        lappend out [list $ply $spec]
    }
    return $out
}

# One engine line's score as centipawns from the mover's point of view, or ""
# when the line carries no score this pass may use.
#
# The searched position is the one BEFORE the move, so its side to move is the
# mover: no colour flip. `mate` is a distance to mate and becomes the encoding
# the label ladder and the graph share. `lowerbound`/`upperbound` are bounds on a
# score the engine never finished, which is not a verdict.
#
# This is the one place an engine line becomes a score the review reasons on, so
# it is also the place the ceiling lives (::movelabels::capCp): a `cp` in the
# thousands is how an engine reports a win it has proved but cannot yet call a
# mate, not a count of pawns, and every figure built from this - the ladder's
# pair, the comment's [%eval], a variation's score, the coach's facts - reads the
# same number at the same ceiling.
proc ::reviewdriver::lineScore {line} {
    set cp [::reviewdriver::lineRawScore $line]
    if {$cp eq ""} { return "" }
    return [::movelabels::capCp $cp]
}

# The line's own score before the ceiling: a mate keeps its distance encoding and
# a centipawn is left exactly as the engine reported it. `lineScore` is what
# everything reads; this is the parse underneath it.
proc ::reviewdriver::lineRawScore {line} {
    if {[llength $line] < 4} { return "" }
    lassign $line depth score score_type pv
    if {$score eq "" || ![string is integer -strict $score]} { return "" }
    switch -- $score_type {
        cp   { return $score }
        mate { return [::movelabels::mateToCp $score] }
    }
    return ""
}

# The lines at searched position `ply` - the key ::reviewdriver::start records
# its results under - in ::review::writeMove's `{cp pv}` shape.
#
# MultiPV index order, never sorted by score: index 1 is the engine's best line
# and ::review::selectLines reads element 0 as the best line. A slot the engine
# never reported is simply absent rather than renumbered, and nothing past `mpv`
# is kept.
proc ::reviewdriver::lines {results ply mpv} {
    set out {}
    if {![string is integer -strict $mpv] || $mpv < 1} { return $out }
    if {![dict exists $results $ply]} { return $out }
    set got [dict get $results $ply]
    for {set i 1} {$i <= $mpv} {incr i} {
        if {![dict exists $got $i]} { continue }
        set line [dict get $got $i]
        set cp [::reviewdriver::lineScore $line]
        if {$cp eq ""} { continue }
        set pv [lindex $line 3]
        if {![llength $pv]} { continue }
        lappend out [list $cp $pv]
    }
    return $out
}

# A position's MultiPV set as ::reviewprogress draws it:
# {multipv depth score score_type pv} in MultiPV order.
#
# The pane needs the slot's own score type as well as the score - a mate is not
# a centipawn count - and index order is the only order that means anything: a
# set sorted by score would renumber the lines while they are on screen. A slot
# the engine never reported is absent rather than renumbered, exactly as
# ::reviewdriver::lines has always treated it.
proc ::reviewdriver::lineEntries {lines} {
    set out {}
    if {![dict size $lines]} { return $out }
    set slots {}
    foreach slot [dict keys $lines] {
        if {[string is integer -strict $slot]} { lappend slots $slot }
    }
    foreach slot [lsort -integer $slots] {
        lassign [dict get $lines $slot] depth score scoreType pv
        if {![llength $pv]} { continue }
        # The moves are the rest of the entry, as ::reviewprogress::lineParts
        # reads them (lrange 4 end): nested as one element, a three-move line
        # reached the pane as one unreadable "move".
        lappend out [list $slot $depth $score $scoreType {*}$pv]
    }
    return $out
}

# The side to move at every position of the snapshot, from the map itself.
#
# Parity cannot answer this: a game may start from a FEN with Black to move, and
# a null move is a fresh `position fen ... moves` header that leaves the same side
# to move without advancing the ply counter. The header of each position says who
# starts, and only a real move flips the side.
proc ::reviewdriver::sides {map} {
    set sides {}
    set side ""
    catch {
        set words [split [dict get [dict get $map positions] 0]]
        if {[lindex $words 1] eq "startpos"} {
            set side w
        } elseif {[lindex $words 1] eq "fen"} {
            set side [lindex $words 3]
        }
    }
    if {$side ne "w" && $side ne "b"} { set side w }
    dict set sides 0 $side
    set plies 0
    catch { set plies [dict get $map plies] }
    for {set p 1} {$p <= $plies} {incr p} {
        set move ""
        catch { set move [dict get [dict get $map moves] $p] }
        if {$move eq ""} {
            # A null move's own header: it names the side to move, and the ply
            # counter is not a move.
            catch {
                set words [split [dict get [dict get $map positions] $p]]
                if {[lindex $words 1] eq "fen"} {
                    set side [lindex $words 3]
                } elseif {[lindex $words 1] eq "startpos"} {
                    set side w
                }
            }
        } else {
            set side [expr {$side eq "w" ? "b" : "w"}]
        }
        dict set sides $p $side
    }
    return $sides
}

# The position a driver spec stands for, as ::chessboard holds it, or "" when the
# spec cannot be replayed.
#
# A map's `positions` is the shape ::engine::send Go takes - `position startpos
# moves e2e4 ...` or `position fen <fen> moves ...` - so the board is built from
# the spec itself and never from the game on screen: a pass runs with the reader
# somewhere else, a line pass needs the variation's positions rather than the
# main line's, and walking the board with sc_move would move the cursor the write
# phase then has to put back. A spec this cannot follow (an unknown header, a
# move that will not apply - a variant's drop, say) is a position with no board,
# and every caller treats that as no evidence rather than as a board with no
# pieces on it.
proc ::reviewdriver::specPosition {spec} {
    if {[llength [info commands ::chessboard::makeMove]] == 0} { return "" }
    set words [regexp -all -inline {\S+} [string trim $spec]]
    if {[lindex $words 0] ne "position"} { return "" }
    set i 1
    set pos ""
    switch -- [lindex $words $i] {
        startpos {
            if {[catch {
                set pos [::chessboard::fromFen \
                    {rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1}]
            }]} {
                return ""
            }
            incr i
        }
        fen {
            set fields [lrange $words [expr {$i + 1}] [expr {$i + 6}]]
            if {[llength $fields] < 4} { return "" }
            if {[catch { set pos [::chessboard::fromFen [join $fields " "]] }]} {
                return ""
            }
            incr i 7
        }
        default { return "" }
    }
    if {[lindex $words $i] eq "moves"} {
        incr i
        foreach move [lrange $words $i end] {
            if {[catch { set pos [::chessboard::makeMove $pos $move] }]} {
                return ""
            }
        }
    }
    return $pos
}

# The FEN of the position after `ply`, from the map's own position string.
#
# This is the one-position answer, for a caller that judges a move on its own
# (Move Comment, a harness, a writer that reads one verdict). A pass hands the
# whole map's boards in instead - see ::reviewdriver::fens - because replaying a
# cumulative string once per ply replays the opening once per ply.
proc ::reviewdriver::fenAt {map ply} {
    if {![string is integer -strict $ply]} { return "" }
    set spec ""
    catch { set spec [dict get [dict get $map positions] $ply] }
    if {[string trim $spec] eq ""} { return "" }
    set fen ""
    catch {
        set pos [::reviewdriver::specPosition $spec]
        if {$pos ne ""} { set fen [::chessboard::toFen $pos] }
    }
    return $fen
}

# ply -> the FEN of the position after that ply, for every ply the map can name.
#
# One forward walk, not one replay per ply: the strings are cumulative, so asking
# fenAt for each ply of a 40-move game replays the opening forty times. A null
# move's own header restarts the walk, because that is where the game restarts.
# A position that will not replay is simply absent, and its successors with it
# until the next header.
proc ::reviewdriver::fens {map} {
    set out [dict create]
    set moves {}
    set positions {}
    set plies 0
    catch { set moves [dict get $map moves] }
    catch { set positions [dict get $map positions] }
    catch { set plies [dict get $map plies] }
    set pos ""
    for {set ply 0} {$ply <= $plies} {incr ply} {
        if {![dict exists $positions $ply]} {
            set pos ""
            continue
        }
        set move ""
        if {$ply > 0} { catch { set move [dict get $moves $ply] } }
        if {$ply == 0 || $move eq ""} {
            set next ""
            catch { set next [::reviewdriver::specPosition [dict get $positions $ply]] }
            set pos $next
        } elseif {$pos ne ""} {
            if {[catch { set pos [::chessboard::makeMove $pos $move] }]} { set pos "" }
        }
        if {$pos ne ""} {
            set fen ""
            catch { set fen [::chessboard::toFen $pos] }
            if {$fen ne ""} { dict set out $ply $fen }
        }
    }
    return $out
}

# The pass's own context for ::movelabels::refine: the boards it reads and the
# book boundary it decided.
#
# Built once per pass, not once per move: `fens` is a replay of the whole line,
# and the whole point of the walk is that it happens once.
#
# `bookEnd` is this review's own book answer - the last ply it writes as Book -
# rather than the ladder's ply window. The review walked a book file: a game that
# leaves it at move 5 has its moves 6 to 12 judged, and calling those "book" when
# the book itself says the game is out of it would be the pass contradicting its
# own evidence. 0 is the pass that judged the opening - skip_book off, no book
# selected, a named-ply pass - and then no move is theory.
proc ::reviewdriver::refineContext {map {bookEnd 0}} {
    if {![string is integer -strict $bookEnd] || $bookEnd < 0} { set bookEnd 0 }
    return [dict create fens [::reviewdriver::fens $map] bookEnd $bookEnd]
}

# How many *moves* a position offers, as ::movelabels::refine's forced test means
# it.
#
# ::chessboard::legalMoves is pseudoMoves filtered for check, and pseudoMoves emits
# one entry per promotion piece (a7a8q a7a8r a7a8b a7a8n). Counted by entries, a
# position whose only legal move is a promotion reported four, so the forced test -
# exactly one - never fired and the only move in the position was labelled `best`.
# Two promotions of the same pawn are one choice, which is what the test asks: the
# from-to squares are the count.
proc ::reviewdriver::moveCount {position} {
    set fromto {}
    foreach uci [::chessboard::legalMoves $position] {
        lappend fromto [string range $uci 0 3]
    }
    return [llength [lsort -unique $fromto]]
}

# The context ::movelabels::refine reads for one move, from what judge already
# holds plus the pass's `ctx`.
#
# `lines` is the results dict at the position before the move - MultiPV order,
# one entry per slot the engine (or the adopted cloud reply) reported.
#
# Every key is left out when its evidence is missing, rather than filled with a
# guess: no board means no `legal_moves` and no `fen_before`/`fen_after`, so
# `forced` and the sacrifice test cannot fire on a position nobody can show; one
# line means no `candidates`, so `great`'s gap cannot be claimed from an engine
# that never named a second line - and neither is a slot-2 bound, or a slot-2 line
# from a different search, a second line; no search of the reached position means no
# `pv_after_played`, so a sacrifice stays unproven.
proc ::reviewdriver::refineArgs {map results lines ctx ply played cpBefore cpAfter isBest} {
    set before [expr {$ply - 1}]
    set bookEnd 0
    if {[llength $ctx] && [dict exists $ctx bookEnd]} {
        catch { set bookEnd [dict get $ctx bookEnd] }
    }
    # `in_book` is always the pass's own answer: the ladder's default would be the
    # ply number, and this caller can say where the book actually ended.
    set out [dict create is_best $isBest played $played ply $ply \
        cp_before $cpBefore cp_after $cpAfter \
        cp_loss [::movelabels::cpLoss $cpBefore $cpAfter] \
        win_drop [::movelabels::winDrop $cpBefore $cpAfter] \
        in_book [expr {$bookEnd > 0 && $ply <= $bookEnd}]]
    set fenBefore ""
    if {[llength $ctx] && [dict exists $ctx fens]} {
        catch { set fenBefore [dict get [dict get $ctx fens] $before] }
    }
    if {$fenBefore eq ""} { set fenBefore [::reviewdriver::fenAt $map $before] }
    # The board is needed for two things: how many moves the mover had (the forced
    # test) and what the move did to the material (the free-capture exclusion and
    # the sacrifice test). The first is a count the pass can often answer from
    # evidence it already holds - two distinct root moves in the engine's own lines
    # prove the mover had at least two legal moves - and the two material tests
    # only ever read the board for the engine's own move. So a move that was not
    # the engine's choice, at a position it gave two alternatives for, is decided
    # without generating a single move.
    #
    # "Distinct" is distinct *moves*, not distinct UCI strings: a MultiPV reply that
    # names two promotions of one pawn (h7h8q, h7h8r) has named one move, exactly as
    # ::reviewdriver::moveCount counts it. Counting the strings would make the
    # engine's own alternatives stand in for a choice the mover never had, skip the
    # board, and leave the only legal move unforced.
    set distinct {}
    foreach idx [dict keys $lines] {
        set pv [lindex [dict get $lines $idx] 3]
        set first [lindex $pv 0]
        if {$first ne ""} { lappend distinct [string range $first 0 3] }
    }
    set distinct [llength [lsort -unique $distinct]]
    if {$fenBefore ne "" && ($isBest || $distinct < 2)} {
        set legal ""
        set fenAfter ""
        catch {
            set pos [::chessboard::fromFen $fenBefore]
            # A promotion is one move, not the four the board's move list spells
            # out (see ::reviewdriver::moveCount).
            set legal [::reviewdriver::moveCount $pos]
            set fenAfter [::chessboard::toFen [::chessboard::makeMove $pos $played]]
        }
        # A move the board refuses is not a move the board can measure: the pawn
        # capture, the sacrifice and the count all come from this position.
        if {$legal ne "" && $fenAfter ne ""} {
            dict set out legal_moves $legal
            dict set out fen_before $fenBefore
            dict set out fen_after $fenAfter
        }
    }
    # The alternatives at the position before the move, best first. A reply that
    # carries one line has none: the gap to a second line is unknown, and that is
    # exactly what the mpv rule protects.
    #
    # The gap is the engine's own first two ranked slots, and both have to be
    # measurements from the same search.
    #
    # A bound is not a score. `lowerbound`/`upperbound` is how far a search had got
    # when it stopped, which ::reviewdriver::lineScore refuses; skipping the bound
    # and taking the next exact line instead read a gap of 330 where the truth was
    # at most 10 - slot 2 said the second-best line was *at least* 20, so the gap to
    # it is a ceiling, not a measurement. There is no fallback to a later slot: a
    # gap to a bound is unknown rather than small.
    #
    # Nor is a gap across two searches a gap. Each slot carries the depth it was
    # reported at, and a capped search can replace slot 1 with a newer, deeper line
    # while slot 2 still holds an older one; pairing them would measure two
    # searches, the evidence the cloud pre-pass refuses to commit to. So slot 2 must
    # share slot 1's depth, or there are no candidates and no claim.
    set cands {}
    set slot1 {}
    catch { set slot1 [dict get $lines 1] }
    if {[llength $slot1] >= 4 && [::reviewdriver::exactScore [lindex $slot1 2]]} {
        set depth1 [lindex $slot1 0]
        set topScore [::reviewdriver::lineScore $slot1]
        set slot2 {}
        catch { set slot2 [dict get $lines 2] }
        if {$topScore ne "" && [llength $slot2] >= 4 \
            && [::reviewdriver::exactScore [lindex $slot2 2]] \
            && [string is integer -strict $depth1] \
            && [string is integer -strict [lindex $slot2 0]] \
            && [lindex $slot2 0] == $depth1} {
            set secondScore [::reviewdriver::lineScore $slot2]
            if {$secondScore ne ""} { set cands [list $topScore $secondScore] }
        }
    }
    # Sorted rather than trusted to arrive in order, so a slot the engine reported
    # out of turn cannot widen the gap.
    #
    # And a gap is only a claim beside the board that can test it. `great` skips
    # its free-capture exclusion when `fen_before` is missing - a missing board is
    # not evidence that the move did not simply take what was left hanging - so a
    # caller whose replay failed withholds `candidates` rather than leave the
    # ladder to read an absence as a pass.
    if {[llength $cands] >= 2 && [dict exists $out fen_before]} {
        dict set out candidates [lsort -integer -decreasing $cands]
    }
    # The line the search of the reached position found: the evidence a sacrifice
    # has to come back from.
    if {[dict exists $results $ply]} {
        set got [dict get $results $ply]
        if {[dict exists $got 1]} {
            set pv [lindex [dict get $got 1] 3]
            if {[llength $pv]} { dict set out pv_after_played $pv }
        }
    }
    return $out
}

# One move's verdict, as a dict: `label`, `base` (the ladder's own grade before
# refine, for the missed-chance fallback word), `eval_cp`, the two figures the label
# ladder used (`before` = the best line's score at the position before the move,
# `after` = the score of the position the move reached - the same figure as
# `eval_cp`, from the mover's side), and `isBest`.
#
# Returned as a dict rather than the {label eval_cp} pair ::reviewdriver::verdicts
# publishes because annotate mode needs the pair the ladder measured - the NAG
# and difficulty comments are written from the same drop the label came from -
# and recomputing it elsewhere would be a second, drifting copy of this
# reasoning. `before`/`after` are centipawns from the mover's point of view.
#
# `ctx` is the pass's own context (::reviewdriver::refineContext) when the caller
# has one: the boards of every position, and the ply the book ended at. A caller
# that passes none still gets a verdict - the one position is replayed on demand
# and no move is called book, because a caller with no book has no book evidence.
proc ::reviewdriver::judge {map results sides ply {ctx ""}} {
    set before [expr {$ply - 1}]
    if {![dict exists $results $before]} { return "" }
    set lines [dict get $results $before]
    if {![dict exists $lines 1]} { return "" }
    set best [dict get $lines 1]
    set cp1 [::reviewdriver::lineScore $best]
    if {$cp1 eq ""} { return "" }
    set pv1 [lindex $best 3]
    set played [::review::playedMove $map $ply]
    # No move, no verdict: a null move is a header, not a move to label, and
    # writing a comment and variations into it would corrupt the game.
    if {$played eq ""} { return "" }
    set isBest [expr {[string equal [lindex $pv1 0] $played]}]
    # The line the move owns at this root, when the engine ranked it. Its score
    # is the root's own opinion of playing the move, measured at the position
    # BEFORE it - which is why it is not the ladder's `after` (see below).
    set ranked ""
    foreach idx [lsort -integer [dict keys $lines]] {
        set line [dict get $lines $idx]
        if {[string equal [lindex [lindex $line 3] 0] $played]} {
            set ranked [::reviewdriver::lineScore $line]
            break
        }
    }
    # The searched successor is the engine's own evaluation of the position
    # the move reaches, from the opponent's point of view; negate it to the
    # mover's. This is the figure the comment's [%eval] carries, and the graph's.
    set successor ""
    if {[dict exists $results $ply] && [dict exists [dict get $results $ply] 1]} {
        set succLine [dict get [dict get $results $ply] 1]
        set successor [::reviewdriver::lineScore $succLine]
        if {$successor ne ""} { set successor [expr {-$successor}] }
    }
    # ONE source for the label and the printed token: the ladder's `after` is the
    # score of the position the move reached, exactly as `eval_cp` below is.
    #
    # The alternative - preferring the root's score for the played move's line -
    # subtracts the root's opinion of the position BEFORE the move from a
    # different search's opinion of the position AFTER it, and then prints the
    # second number beside a label built from the first. At 43...Rxf4 the root
    # ranked Rc4 first at 5085 and Rxf4 lower, while the dedicated search of the
    # reached position answered 8229 for Black: the reader compared 5085 with
    # 8229 (an improvement) and the ladder compared 5085 with the root's ranked
    # figure (a loss), and the move was a Blunder. With one source that
    # disagreement cannot be constructed: a move the engine's own successor
    # search rates above its best line has a loss of zero, whatever the root
    # said about it.
    set after $successor
    if {$after eq ""} { set after $ranked }
    # The ladder needs a pair of evaluations. A move the engine measured - the
    # searched successor, or the score of the line the move owns when the pass
    # never searched the reached position - has one; a move it never measured
    # does not, and "no drop measured" is not the same as "excellent". Only the
    # engine's own move is judged without a successor (it is `best` by
    # definition); anything else is left unlabelled rather than given a verdict
    # nothing supports.
    if {$after eq "" && !$isBest} { return "" }
    set judged $after
    if {$judged eq ""} { set judged $cp1 }
    # [%eval] is White's point of view. The figure is the mover's, and the
    # mover is whoever is to move in the position before the move - read from
    # the snapshot, not from ply parity.
    set shown $successor
    if {$shown eq ""} { set shown $ranked }
    set eval_cp ""
    if {$shown ne ""} {
        set mover ""
        catch { set mover [dict get $sides $before] }
        set eval_cp [expr {$mover eq "b" ? -$shown : $shown}]
    }
    set base [::movelabels::label $cp1 $judged $isBest]
    set label $base
    # The refinement layer: the ladder above reads one score pair, and these read
    # what the move did as well - a reply with no choice, a book move, a sound
    # sacrifice, the only move that keeps the game, a win thrown away. Every
    # figure it needs is already here except the board and the book, which the
    # pass handed in as `ctx`.
    #
    # It is given the score of the position the move *reached*, not the pair the
    # base ladder measured. For the engine's own move the root line's score IS
    # the before figure - it is the same line - so handing it over twice would
    # let `cp_after >= cp_before - 20` be read off a number compared with itself,
    # and the move would be called `great` without evidence it kept anything.
    # The searched successor is the only real measurement there; with none, the
    # score-based refinements have nothing to say and only the position facts
    # (forced, book) are left to speak. A move the engine did not rank has the
    # searched successor as its `judged` figure, so it is the same pair the
    # ladder measured.
    set reached $judged
    if {$isBest} { set reached $successor }
    # With no score for the position the move reached there is no second figure
    # to compare, but `forced` and `book` are facts about the position before
    # the move and need none. Hand `refine` those facts alone: the score pair,
    # the candidate gap and the replay the sacrifice test reads are all
    # withheld, so a judgement cannot be claimed from evidence that is absent.
    set refineAfter $reached
    if {$refineAfter eq ""} { set refineAfter $cp1 }
    set refineFacts [::reviewdriver::refineArgs $map $results $lines $ctx $ply \
        $played $cp1 $refineAfter $isBest]
    if {$reached eq ""} {
        set facts [dict create]
        foreach k {is_best played legal_moves in_book} {
            if {[dict exists $refineFacts $k]} {
                dict set facts $k [dict get $refineFacts $k]
            }
        }
        set refineFacts $facts
    }
    set label [::movelabels::refine $label $refineFacts]
    # The second engine's verdict, when it withdrew this label: ::reviewdriver::
    # verified folds the verifier's corrections into the results, so every writer
    # that judges a move sees the same label the verifier agreed with. A
    # correction only ever moves a label DOWN (see ::reviewdriver::labelRank):
    # whatever a corrections dict carries, nothing here can promote a move.
    if {[dict exists $results corrections]} {
        set corrections [dict get $results corrections]
        if {[dict exists $corrections $ply]} {
            set want [dict get $corrections $ply]
            set mine [::reviewdriver::labelRank $label]
            set theirs [::reviewdriver::labelRank $want]
            if {$mine ne "" && $theirs ne "" && $theirs < $mine} { set label $want }
        }
    }
    return [dict create label $label base $base \
        eval_cp $eval_cp before $cp1 after $judged isBest $isBest]
}

# Where a label sits on the ladder, higher meaning better. A label not named here
# (book, forced - both position facts rather than judgements) has no rank and is
# never replaced by a correction.
#
# This is the guard that makes a verifier safe: the second engine's answer is a
# subtraction, so its corrections can only ever withdraw the two labels it was
# asked about, never write a better one.
proc ::reviewdriver::labelRank {label} {
    switch -- $label {
        brilliant  { return 5 }
        great      { return 4 }
        best       { return 3 }
        excellent  { return 2 }
        good       { return 1 }
        inaccuracy { return 0 }
        mistake    { return -1 }
        miss       { return -1 }
        blunder    { return -2 }
    }
    return ""
}

# ply -> {label base eval_cp} for every move the pass can judge, from the results of
# the positions it searched.
#
# For move `ply` the reference position is `ply - 1`: its best line gives the
# evaluation before the move (cp1) and the engine's preferred move (the first
# move of that line, pv1). The evaluation after the move is the same figure
# `eval_cp` publishes - the searched successor position `ply`, negated because
# its side to move is the opponent - so the label cannot disagree with the pair
# the comment prints. Only when the pass never searched the reached position
# does the root's score for the move's own line answer instead.
#
# `label` is ::movelabels::label's, refined by ::movelabels::refine: both figures
# from the mover's point of view, and the move's own board and the pass's book
# answer beside them.
# `eval_cp` is White's-POV centipawns of the position AFTER the move - never the
# best-line score - because that is what a [%eval] token means to the graph. When
# there is no successor to compare against, eval_cp is "" and ::review::commentText
# omits the token.
#
# `bookEnd` is the pass's book boundary, the last ply written as Book; it is the
# in_book answer ::movelabels::refine is given (see ::reviewdriver::refineContext).
proc ::reviewdriver::verdicts {map results {bookEnd 0}} {
    set out {}
    set sides [::reviewdriver::sides $map]
    set ctx [::reviewdriver::refineContext $map $bookEnd]
    set plies 0
    catch { set plies [dict get $map plies] }
    for {set ply 1} {$ply <= $plies} {incr ply} {
        set v [::reviewdriver::judge $map $results $sides $ply $ctx]
        if {$v eq ""} { continue }
        dict set out $ply [list [dict get $v label] [dict get $v base] [dict get $v eval_cp]]
    }
    return $out
}

# A run's public state as ::reviewdriver::status answers it. `reason` is why a run
# failed ("" otherwise) and `restored` is 1 when the cursor was verified back where
# the pass found it - a restore that fell back to a known position is not a failed
# review, because the comments landed.
#
# `warnings` is the marks the game had no room for: the writer places a refused
# NAG here instead of in `errors`, so a pass whose only miss was a symbol still
# closes `done`. It is a list, empty when nothing was refused, and it is part of
# the blank state so a caller reading the state before any write finds a list
# rather than a missing key.
proc ::reviewdriver::blankState {{state idle}} {
    return [dict create state $state searched 0 total 0 written 0 failed 0 \
        coachDone 0 coachTotal 0 errors {} warnings {} reason "" restored 0 sources {} \
        cloudTimeouts 0]
}

proc ::reviewdriver::status {} {
    variable state
    if {![dict size $state]} { return [::reviewdriver::blankState] }
    return $state
}

# Search the whole main line and then write the verdicts into the game.
#
# `engine` is the preset (::enginecfg::get's shape); "" is a refusal rather than a
# silent choice of some other engine. Returns "" when the pass started, otherwise
# the reason it did not - and in that case nothing was started, nothing was moved
# and nothing was written.
#
#   -bookEnd N      where the opening book ends (default 0)
#   -plies {list}   the moves to judge (default: every move the plan covers), so
#                   that Move Comment can review one move and no others
#   -depth N        the depth to search (default: ::review::effective's, which is
#                   the review's own floor over the preset's)
#   -progress cmd   called as {*}$cmd <done> <total> as positions finish
#   -notify 0|1     refresh the board when the write phase ends (default 0)
#   -coach 0|1      override the ::review::coach setting for this pass; annotate
#                   mode passes 0 because its dialog ships tier 1 without prose
#   -line <map>     the line to review, when the reader is not on the main line:
#                   a ::review::currentLineMap dict. The plan is its `judged`
#                   set, the board is not read for a map of its own, bookEnd is
#                   0 whatever -bookEnd says, and the pass writes the move
#                   layer only (see ::reviewdriver::writeLine)
#   -force 0|1      judge every node of the line, not just the unlabelled ones
#                   (the driver half of the skip rule; no UI row sets it)
#
# There is no -movetime: the time cap is the preset's Limits.movetime
# (::review::passLimits), and a pass has no cap of its own to disagree with it.
proc ::reviewdriver::run {engine args} {
    variable pass
    variable state
    set bookEnd 0
    set plies ""
    set want ""
    set progress ""
    set notify 0
    set coachOpt ""
    # The line map a variation pass is handed, and whether it judges every node
    # of it. Both empty on the main-line path, which is unchanged (D1).
    set line ""
    set force 0
    # The progress board's header fields, composed by the caller: the source,
    # the engine name and where the run came from. The driver begins the job
    # and feeds it the position it is on; it never composes the header itself.
    set header ""
    # The caller's completion hook: annotate mode chains one pass per game, so
    # the chain lives in the pass dict rather than in a module variable.
    set done ""
    # The write phase, and the one place a caller can change it: annotate mode
    # (tcl/tools/review_annotate.tcl) writes the classic annotator's marks beside
    # the label, and it must not carry a second copy of the plan ::review::plan
    # already decided. Same contract as writeResults: called as
    # {*}$writer <pass> <results>, returning {written failed errors warnings}.
    set writer ::reviewdriver::writeResults
    for {set i 0} {$i < [llength $args]} {incr i} {
        set opt [lindex $args $i]
        switch -- $opt {
            -bookEnd  { incr i ; set bookEnd [lindex $args $i] }
            -plies    { incr i ; set plies [lindex $args $i] }
            -depth    { incr i ; set want [lindex $args $i] }
            -progress { incr i ; set progress [lindex $args $i] }
            -notify   { incr i ; set notify [lindex $args $i] }
            -done     { incr i ; set done [lindex $args $i] }
            -writer   { incr i ; set writer [lindex $args $i] }
            -coach    { incr i ; set coachOpt [lindex $args $i] }
            -header   { incr i ; set header [lindex $args $i] }
            -line     { incr i ; set line [lindex $args $i] }
            -force    { incr i ; set force [lindex $args $i] }
            default   { return "unknown option: $opt" }
        }
    }
    if {![string is integer -strict $bookEnd]} { return "-bookEnd must be a whole number" }
    if {$force ne 0 && $force ne 1} { return "-force must be 0 or 1" }
    # A line map is a snapshot, and this pass reads only what is in it: a map
    # missing one of its tables would be searched as if the line ended early, so
    # it is refused rather than half-trusted.
    if {$line ne ""} {
        foreach key {plies moves positions nodes judged} {
            if {![dict exists $line $key]} {
                return "the line map has no $key"
            }
        }
    }
    if {[llength $plies]} {
        foreach ply $plies {
            if {![string is integer -strict $ply] || $ply < 1} {
                return "-plies must be a list of move numbers"
            }
        }
        set plies [lsort -unique -integer $plies]
        # A caller that names the moves is asking for those moves, whatever the
        # book says: Move Comment on a book move still gets its comment.
        set bookEnd 0
    }
    if {$want ne "" && (![string is integer -strict $want] || $want < 1)} {
        return "-depth must be a whole number"
    }
    if {$coachOpt ne "" && $coachOpt ni {0 1}} {
        return "-coach must be 0 or 1"
    }
    if {[llength $engine] == 0} { return "no engine selected" }
    # The pass pins the protocol to uci: an XBoard preset would never answer the
    # handshake, and the run would sit in `searching` until the user cancelled.
    if {[lindex $engine 7] eq "" || [lindex $engine 7] eq 0} {
        return "the review needs a UCI engine"
    }
    # A cloud preset has no process to open, and answers only for positions its
    # service has cached (tcl/tools/cloud_engine.tcl).
    if {[lindex $engine 7] eq 3} {
        return "the review needs a local engine, not a cloud one"
    }
    # One run at a time, and refusal before anything is read: a second call must
    # not rewrite the counts of the pass that is already searching.
    if {[dict size $pass]} {
        return "engine 20 is already running a pass"
    }
    # What the pass may spend is ::review::effective's answer, not a second set of
    # defaults here: Threads, Hash, MultiPV, depth and the time cap are all the
    # engine preset's, and ::review::passLimits resolves the last two.
    set eff [::review::effective $engine]
    set mpv [dict get $eff mpv]
    set lim [dict create depth [dict get $eff depth] movetime [dict get $eff movetime]]
    # A caller that knows the depth (Move Comment: the window's analysis, or the
    # review's own when the setting says to wait for it) is the depth searched.
    # The time cap is not the caller's: it bounds the pass, and a caller lowering
    # the depth is asking for a shallower search anyway.
    if {$want ne ""} { dict set lim depth $want }
    # MultiPV is asked for on the pass's own connection and an engine that does
    # not offer it ignores the option, so a preset that never overrode it is not
    # evidence of anything: ::enginecfg::save drops options sitting at their
    # default, so most presets have no mpv key at all. A one-line engine simply
    # returns one line and the verdicts fall back to the searched successor.
    set map ""
    if {$line ne ""} {
        # A variation pass is handed the map the caller built from the cursor
        # (::review::currentLineMap). Building mainLineMap here is exactly the
        # failure this card closes: the reader is looking at a variation, and
        # the main line would be searched and labelled instead.
        set map $line
    } elseif {[catch { set map [::review::mainLineMap [sc_game UCI_mainLine]] } err]} {
        return $err
    }
    set plan $plies
    if {$line eq ""} {
        # The whole line, not the plan minus the book: the book moves are written
        # (as [Book]) rather than searched, and the writer needs them in the plan.
        if {![llength $plan]} { set plan [::review::plan [dict get $map plies] 0] }
    } else {
        # D6: the map's judged set - the nodes no verdict is on - unless the
        # caller names moves (-plies) or asks for every node (-force 1).
        if {![llength $plan]} {
            if {$force} {
                set plan [::review::plan [dict get $map plies] 0]
            } else {
                set plan [dict get $map judged]
            }
        }
        # D7: the book is a main-line concept. A line pass starts at the first
        # move of the line whatever -bookEnd said, so a prefix node already
        # labelled [Book] is skipped by the judged set and never by the book gate.
        set bookEnd 0
    }
    # The positions to search: from the last book move on, so the move that
    # leaves the book has its reference position, and the early opening is not
    # searched for moves that are only going to be labelled Book.
    set search $plan
    if {$bookEnd > 0} {
        set search {}
        foreach ply $plan {
            if {$ply >= $bookEnd} { lappend search $ply }
        }
    }
    set positions [::reviewdriver::planPositions $map $search]
    if {![llength $positions]} {
        # Nothing to search is a pass that finished, not a failure: the book
        # covered the game.
        set state [::reviewdriver::blankState done]
        return ""
    }
    # Before anything touches the board and before the engine starts: the restore
    # at the end is the only thing that puts the reader back where the pass found
    # them. cursorSave itself walks out to the main-line base, so put the cursor
    # back at once: a variation pass must not leave the reader on the branch
    # point for the length of the search.
    set cursor [::review::cursorSave]
    catch { ::review::cursorRestore $cursor }
    # Not published until the pass has started: a refusal must leave the status
    # of a run that is already in flight alone.
    set starting [dict merge [::reviewdriver::blankState searching] \
        [dict create total [llength $positions]]]
    # The cloud pre-pass switch is read once, here, from the engine config
    # (::review::effective: config over the built-in default), like the coach and
    # the verifier: a toggle flipped mid-run must not split one pass in two. The
    # variant is the game's, because the cloud is only asked about standard chess
    # - the FEN this module replays is a standard one.
    set cloud [dict get $eff cloud_eval]
    set variant standard
    catch {
        if {[sc_game variant] ne "standard"} { set variant [sc_game variant] }
    }
    set token ""
    if {[catch {
        set token [::reviewdriver::start $engine $positions $mpv $lim \
            ::reviewdriver::runProgress ::reviewdriver::runDone $cloud $variant]
    } err]} {
        # id 20 is already running a pass, or the engine could not be opened. A
        # pass that is already running keeps its own state: this refusal is the
        # caller's answer, not a report about that run.
        catch { ::review::cursorRestore $cursor }
        if {![dict size $pass]} {
            set state [dict merge [::reviewdriver::blankState failed] \
                [dict create total [llength $positions] reason $err]]
        }
        return $err
    }
    set state $starting
    # `plan` is the moves this run judges (all of them, or -plies); `plies` and
    # `bookEnd` are kept for a writer that derives its own plan (annotate mode).
    #
    # `report` is 1 for a whole-game pass with the default writer (Game Review):
    # it owns the prose on its moves, so a run with the coach off still takes the
    # last run's blocks off. An annotate pass uses its own writer and leaves the
    # coach's blocks alone; a pass over named moves (Move Comment) is not a
    # review. `coach` is the setting read once, here, so a mid-run edit cannot
    # split one run in two.
    set coach 0
    catch { set coach [::review::get coach] }
    if {$coachOpt ne ""} { set coach $coachOpt }
    if {[llength $plies]} { set coach 0 }
    # D5, and the boundary this card exists to draw: ::reviewcoach::place and
    # ::reviewcoach::clear read $p map + $p plan through sc_move ply and write
    # prose about the game. A line map is a variation; there is no whole game
    # under it for them to read, so a line pass never asks for prose.
    if {$line ne ""} { set coach 0 }
    # The verifier is read once, here, like the coach: an engine picked (or
    # cleared) mid-run must not split one run in two. "" is Off - the default -
    # and then no second search happens and every label stays as it was.
    set verifier ""
    catch { set verifier [::review::verifier] }
    # `report` is the whole-game switch, and a variation line is not a whole
    # game: ::reviewreport::collect reads $p map + $p plan through sc_move ply and
    # would write the main-line report from a variation's nodes. Off for a line
    # pass, which is why writeResults' report, opening mark and Annotator tag are
    # never reached (D5).
    set report [expr {[llength $plies] ? 0 : [string equal $writer ::reviewdriver::writeResults]}]
    if {$line ne ""} { set report 0 }
    set pass [dict create token $token map $map plan $plan \
        plies [dict get $map plies] bookEnd $bookEnd mpv $mpv \
        positions $positions cursor $cursor engine $engine done $done \
        progress $progress notify $notify writer $writer \
        verifier $verifier limits $lim \
        coach $coach report $report]
    if {$line ne ""} {
        # What makes this pass a line pass for everything downstream: the writer
        # branch, and the route and anchors the map was addressed by, kept with
        # the run so a failure can say which line it was.
        dict set pass lineKind variation
        dict set pass lineRoute [dict get $map cursorRoute]
        dict set pass lineAnchors [dict get $map anchors]
    }
    # The board is decoration over this run: it starts when the run does, and it
    # is told nothing the pass has not already decided.
    if {$header ne "" && [llength [info commands ::reviewprogress::begin]]} {
        catch { dict set pass progressToken [::reviewprogress::begin $header] }
        # The run's first position, before the first search finishes: otherwise
        # the pane shows no board at all until position one has been searched.
        if {[dict exists $pass progressToken] && [llength $positions]} {
            catch {
                ::reviewprogress::setSpec [dict get $pass progressToken] \
                    [lindex $positions 0 1] 0 [llength $positions]
            }
        }
    }
    return ""
}

# Stop the run ::reviewdriver::run started. The search writes nothing when it is
# cancelled - the write phase only ever runs once the search has finished - and
# the prose phase has already written the game, so cancelling it keeps what the
# model had answered and drops the rest.
proc ::reviewdriver::cancel {{restore 1}} {
    variable pass
    variable state
    if {![dict size $pass]} { return 0 }
    set token [dict get $pass token]
    if {[::reviewdriver::proseActive $token]} {
        # A whole-game request is not in the queue: cancelling the queue would
        # leave it running, and dropping the request also drops the callback that
        # would have closed the run - so the run is closed here, the way the
        # waiting verification is closed below. Nothing has been written yet.
        set stopped 0
        if {[llength [info commands ::reviewcoach::batchStop]]} {
            catch { set stopped [::reviewcoach::batchStop] }
        }
        if {$stopped} {
            set p $pass
            set pass {}
            dict set state state cancelled
            # 0: the write phase already put the reader back before the coach was
            # asked, and moving them again would drag a board they have browsed
            # since back to where the pass began.
            ::reviewdriver::endRun $p 0
            return 1
        }
        catch { ::reviewprose::cancel }
        return 1
    }
    # Waiting on a second opinion is still a run in flight, and the main pass's
    # job is already gone - ::reviewdriver::stop would find no token to stop and
    # leave the run open. Stop the verification instead and close the run here:
    # nothing has been written yet, so the reader goes back where the pass found
    # them and no label is written at all.
    set pending ""
    catch { set pending [dict get $pass verifyPending] }
    if {$pending ne ""} {
        set p $pass
        set pass {}
        dict set state state cancelled
        ::reviewdriver::endRun $p $restore
        return 1
    }
    set verify ""
    catch { set verify [dict get $pass verifyToken] }
    if {$verify ne ""} {
        set p $pass
        set pass {}
        catch { ::reviewverify::stop $verify }
        dict set state state cancelled
        ::reviewdriver::endRun $p $restore
        return 1
    }
    return [::reviewdriver::stop $token $restore]
}

# The coach's progress, in the caller's own vocabulary: {*}$cmd <done> <total>.
# The window's status line reads the counts through ::reviewdriver::status, so a
# review that is waiting for a model says so instead of going quiet.
proc ::reviewdriver::proseProgress {done total args} {
    variable pass
    variable state
    if {![dict size $pass]} { return }
    dict set state coachDone $done
    dict set state coachTotal $total
    # The pane's second measure: the search bar is full by now, and the prose
    # bar is what says the model is still working.
    if {[dict exists $pass progressToken] \
            && [llength [info commands ::reviewprogress::setProse]]} {
        catch { ::reviewprogress::setProse [dict get $pass progressToken] $done $total }
    }
    set cmd [dict get $pass progress]
    if {$cmd ne ""} { catch { {*}$cmd $done $total } }
    return
}

# ::reviewdriver::proseLive
#   What the model is writing for the pass `token`, as the transport reports it
#   through the progress command the coach was handed: the answer so far (text)
#   and the model's thinking so far (thinking). Only the pass that is open
#   publishes: a chunk that arrives after its run ended has no job left to draw
#   on, and the pane's own token check would refuse it anyway. Nothing is shown
#   on a pane that is not there; the job keeps the text for the next time the
#   tab is opened.
proc ::reviewdriver::proseLive {token text {thinking ""}} {
    variable pass
    if {![dict size $pass] || [dict get $pass token] ne $token} { return }
    if {![dict exists $pass progressToken]} { return }
    if {[llength [info commands ::reviewprogress::setProseText]] == 0} { return }
    catch { ::reviewprogress::setProseText [dict get $pass progressToken] $text $thinking }
    return
}

# Between searches a run reports progress only, and the caller's command hears
# about it in its own vocabulary: {*}$cmd <done> <total>.
proc ::reviewdriver::runProgress {done total ply lines} {
    variable pass
    variable state
    if {![dict size $pass]} { return }
    dict set state searched $done
    # The progress board follows the search: the position the pass is on now,
    # replayed from the spec the driver queued, never from the game.
    if {[dict exists $pass progressToken]} {
        set spec ""
        catch {
            # The position that just finished is not the one being searched
            # now: show the next queued position, and keep the last one at the
            # end of the run.
            set queue [dict get $pass positions]
            set at [lsearch -index 0 $queue $ply]
            if {$at >= 0} {
                if {$at + 1 < [llength $queue]} { incr at }
                set spec [lindex [lindex $queue $at] 1]
            }
        }
        if {$spec ne ""} {
            catch {
                ::reviewprogress::setSpec [dict get $pass progressToken] $spec \
                    $done $total
            }
        }
    }
    set cmd [dict get $pass progress]
    if {$cmd ne ""} { catch { {*}$cmd $done $total } }
}

# How often the pane's lines may be repainted, in milliseconds. An engine
# reports a MultiPV set many times a second; the pane is decoration over a run,
# and a run whose event loop serves the pane is a run that has stopped
# searching.
variable ::reviewdriver::LINE_TICK 200

# Publish the lines the search in flight is considering, for the position the
# pane's board is showing. Nothing is published for a pass that is not the
# pane's run - the verifier starts a job of its own on the same array - and
# nothing for a token the run has already finished with.
proc ::reviewdriver::publishLines {token {force 0}} {
    variable job
    variable pass
    variable lineAt
    if {![info exists job($token)]} { return 0 }
    if {![dict size $pass] || [dict get $pass token] ne $token} { return 0 }
    if {![dict exists $pass progressToken]} { return 0 }
    set now [clock milliseconds]
    if {!$force && [info exists lineAt($token)] \
            && $now - $lineAt($token) < $::reviewdriver::LINE_TICK} {
        return 0
    }
    set j $job($token)
    set index [dict get $j index]
    set positions [dict get $j positions]
    if {$index < 0 || $index >= [llength $positions]} { return 0 }
    lassign [lindex $positions $index] ply spec
    set lineAt($token) $now
    # What the pane shows, not what this position has collected: the cloud's set
    # when it won, otherwise this position's slots so far. A position the search
    # has only just started is not published at all, so the lines already up stay
    # until it reports its own.
    set entries [::reviewdriver::lineEntries [dict get $j shown]]
    catch { ::reviewprogress::setLines [dict get $pass progressToken] $spec $entries }
    return 1
}

# Whether two presets are the same engine: the same executable with the same
# arguments. A duplicate preset has a different name but the same engine, and a
# second opinion from it is not independent either.
proc ::reviewdriver::sameEngine {a b} {
    if {[llength $a] < 2 || [llength $b] < 2} { return 0 }
    return [expr {[lindex $a 1] eq [lindex $b 1] \
        && [lindex $a 2] eq [lindex $b 2]}]
}

# The shared transform every writer runs before it writes: the verifier's
# corrections folded into the results, so the label each move is written with is
# the one the second engine agreed with.
#
# Pure, and the identity when there is nothing to correct - a review with the
# verifier off (the default) gets back exactly the results the search produced.
# `corrections` is the ply -> label map ::reviewverify::corrections answers, and
# the writer's label comes through ::reviewdriver::judge, which reads it from the
# results: no writer has to know the verifier exists.
proc ::reviewdriver::verified {results corrections} {
    if {![dict size $corrections]} { return $results }
    return [dict set results corrections $corrections]
}

# Get the verifier's corrections for this pass, then write - or write at once
# when there is nothing to verify.
#
# This is the seam #380 and #422 call ::reviewdriver::verified: the verifier feeds
# the verdicts and does not run inside the write, so every path that writes a
# review comes through here with its own writer - the pass, the batch annotator
# and Rapid Annotate alike. `write` is called as `{*}$write <results>
# <corrections>`, and the writer folds the corrections in with
# ::reviewdriver::verified immediately before it writes.
#
# The search goes through ::reviewdriver::start - the pass's own connection and
# per-position queue - and answers through the event loop: nothing here waits,
# so a caller inside an engine reply or a button press is not blocked.
#
# Returns 1 when the search is in flight (the write happens in its answer), 0
# when it has already happened.
proc ::reviewdriver::verifyWrite {p results write} {
    variable pass
    variable state
    set none [dict create]
    set name ""
    catch { set name [dict get $p verifier] }
    # A second opinion from the same engine is not a second opinion. The UI lists
    # every preset; a run whose verifier names the engine that produced the labels
    # - or a duplicate preset of the same executable and arguments - writes them
    # unverified rather than letting the engine confirm itself.
    set analysisCfg ""
    catch { set analysisCfg [dict get $p engine] }
    set cfg ""
    if {$name ne ""} { catch { set cfg [::enginecfg::get $name] } }
    if {$name ne "" && [::reviewdriver::sameEngine $analysisCfg $cfg]} {
        set name ""
        set cfg ""
    }
    set jobs {}
    if {$name ne "" && [llength [info commands ::reviewverify::jobs]]} {
        set labels [dict create]
        set bookEnd 0
        catch { set bookEnd [dict get $p bookEnd] }
        # The labels the pass decided, from the same results the writer will
        # read: Brilliant and Great are the only labels a verifier has an opinion
        # about, and the ladder is the only place those words come from. Judged
        # with the pass's own book boundary, because a ply the writer calls Book
        # is theory rather than a claim a second engine should confirm.
        catch {
            set verdicts [::reviewdriver::verdicts [dict get $p map] $results $bookEnd]
            dict for {ply v} $verdicts { dict set labels $ply [lindex $v 0] }
        }
        catch {
            set jobs [::reviewverify::jobs [dict get $p map] $results $labels $bookEnd]
        }
    }
    if {![llength $jobs]} {
        {*}$write $results $none
        return 0
    }
    # Two lines whatever the pass asked for: a Great claim is the gap between the
    # best and the second line, and one line cannot measure it.
    set mpv 2
    catch {
        set passMpv [dict get $p mpv]
        if {$passMpv > $mpv} { set mpv $passMpv }
    }
    set lim [dict create]
    catch { set lim [dict get $p limits] }
    set token ""
    if {[llength $cfg]} {
        catch {
            set token [::reviewverify::start $cfg $jobs $mpv $lim \
                [list ::reviewdriver::verifiedDone $p $write $results]]
        }
    }
    if {$token eq ""} {
        # No verifier, a preset this tree cannot open, or a connection already
        # taken: a skipped second opinion, not a failed review. The labels are
        # written exactly as the search produced them.
        {*}$write $results $none
        return 0
    }
    # The run stays open while it is searched: Cancel reads this.
    if {[dict size $pass] && [dict exists $p token] &&
        [dict get $pass token] eq [dict get $p token]} {
        dict set pass verifyToken $token
    }
    return 1
}

# The verifier answered: write the review with what it agreed to.
#
# The second engine's answer is only ever a subtraction, so an empty corrections
# dict - nothing verified, or nothing usable came back - writes the labels the
# search itself produced.
proc ::reviewdriver::verifiedDone {p write results corrections} {
    variable pass
    if {[dict size $pass] && [dict exists $p token] &&
        [dict get $pass token] eq [dict get $p token]} {
        dict set pass verifyToken ""
    }
    {*}$write $results $corrections
}

# The runner finished: now, and only now, the game is written.
proc ::reviewdriver::runDone {results} {
    variable pass
    variable state
    if {![dict size $pass]} { return }
    set p $pass
    set total [llength [dict get $p positions]]
    dict set state searched [dict size $results]
    if {[dict size $results] < $total} {
        # A pass that lost its engine reports what it had through the same
        # callback. Half a review is worse than none: nothing is written.
        dict set state state failed
        dict set state reason \
            "the engine stopped after [dict size $results] of $total positions"
        ::reviewdriver::endRun $p
        return
    }
    dict set state state writing
    # The verifier, when Review Settings names one, gets the last word on
    # Brilliant and Great before anything is written: it is a second engine and a
    # second search, so it runs here - after the pass, before the game changes.
    #
    # Start it one event turn later. runDone is called inside the main engine's
    # reply, and ::reviewverify::start opens a new connection on the same id; the
    # old connection's close is already queued, and starting a replacement before
    # that close has run would let the old reader walk the new connection's
    # handshake. The batch and Rapid Annotate are not inside a reply and call
    # verifyWrite directly.
    set verifier ""
    catch { set verifier [dict get $p verifier] }
    if {$verifier ne ""} {
        # The idle callback is a pending part of this run: Cancel has to see it
        # before verifyWrite has a verifyToken to stop.
        dict set pass verifyPending 1
        after idle [list ::reviewdriver::verifyAfterIdle $p $results]
    } else {
        ::reviewdriver::verifyWrite $p $results [list ::reviewdriver::writeRun $p]
    }
}

# The verifier start, one event turn after the main pass answered. The pass may
# have been cancelled or replaced while that turn waited; then there is nothing
# to verify and nothing to write.
proc ::reviewdriver::verifyAfterIdle {p results} {
    variable pass
    if {![dict size $pass] || [dict get $pass token] ne [dict get $p token]} {
        return
    }
    if {![dict exists $pass verifyPending]} { return }
    dict unset pass verifyPending
    ::reviewdriver::verifyWrite $p $results [list ::reviewdriver::writeRun $p]
}

# The one write phase, after the search. The coach is started from here, after
# the labels are in the game: prose is the last layer, and it must not be written
# into a game the writer is still changing.
proc ::reviewdriver::writeRun {p results {corrections ""}} {
    variable pass
    variable state
    # The verifier's corrections travel with the pass as well as with the
    # results: the deterministic report reads the verdicts the write was made
    # from, and a report that tallied the labels the verifier withdrew would
    # describe a game that is not the one in front of the reader.
    if {[dict size $corrections]} { dict set p corrections $corrections }
    # The shared transform, immediately before the writer: the label the game is
    # written with is the one the second engine agreed with. Identity when there
    # is no verifier or nothing was corrected.
    set results [::reviewdriver::verified $results $corrections]
    # A full review owns the coach blocks on its moves: take the previous run's
    # prose off first, whether or not this run has a provider.
    set report 0
    catch { set report [dict get $p report] }
    if {$report && [llength [info commands ::reviewcoach::clear]]} {
        catch { ::reviewcoach::clear $p $results }
    }
    set counts ""
    if {[catch { set counts [{*}[dict get $p writer] $p $results] } err]} {
        # A writer that blew up wrote part of a review: report it rather than
        # calling the pass clean, and still put the cursor back.
        dict incr state failed
        dict lappend state errors "write phase: $err"
    } else {
        foreach key {written failed} {
            if {[dict exists $counts $key]} {
                dict set state $key [dict get $counts $key]
            }
        }
        if {[dict exists $counts errors]} {
            dict set state errors [dict get $counts errors]
        }
        # A mark the game had no room for is not a move this pass failed to
        # write: the writer keeps those in `warnings` and still counts the move
        # written. It travels beside the counts, not inside them, so the status
        # line and any report can say a symbol was refused without calling a
        # finished review a failed one. A writer that reports no `warnings` key
        # (the annotate pass owns its own writer) leaves the empty list
        # ::reviewdriver::blankState gave the state.
        if {[dict exists $counts warnings]} {
            dict set state warnings [dict get $counts warnings]
        }
    }
    # The labels and the report are in the game now. Put the reader back before
    # the coach starts: prose can take minutes, and a review the user cannot see
    # reads as one that never ran at all. The redraw itself is announced once per
    # end: endRun does it for a run that stops here, and the coach's own end does
    # it when prose is still to come - so a finished review notifies exactly once
    # and a coached one once per change the reader can see.
    ::reviewdriver::restoreRun $p
    # The coach is the last layer: it reads the written game and says nothing
    # about where the moves are. A switch with no provider behind it is a no-op,
    # not an error, and a queue that cannot start must not hold the run open.
    set coach 0
    catch { set coach [dict get $p coach] }
    if {$coach && [llength [info commands ::reviewcoach::start]]} {
        variable proseJob
        set proseJob [dict create token [dict get $p token] p $p]
        set started 0
        catch {
            set started [::reviewcoach::start $p $results \
                [list ::reviewdriver::proseDone [dict get $p token]] \
                ::reviewdriver::proseProgress \
                [list ::reviewdriver::proseLive [dict get $p token]]]
        }
        if {$started} {
            # The run stays open for the coach: redraw now, so the labels are on
            # screen while the model works. ::reviewdriver::proseDone announces
            # the prose through endRun when the queue is done.
            ::reviewdriver::notifyBoard $p
            return
        }
        set proseJob {}
    }
    dict set state state done
    ::reviewdriver::endRun $p 0
}

# The queue is live for the pass `token`: what Cancel has to drop, and what keeps
# the run open.
proc ::reviewdriver::proseActive {token} {
    variable proseJob
    if {![dict size $proseJob]} { return 0 }
    if {[dict get $proseJob token] ne $token} { return 0 }
    # The coach has two shapes: a queue of per-question requests, and one request
    # for the whole game. The batch does not run through the queue, so the queue's
    # status cannot speak for it, and a run that was a batch looked finished to
    # Cancel while its answer was still on its way.
    if {[llength [info commands ::reviewcoach::batchActive]] \
            && [::reviewcoach::batchActive]} { return 1 }
    if {[llength [info commands ::reviewprose::status]] == 0} { return 0 }
    set st [dict create active 0]
    catch { set st [::reviewprose::status] }
    if {[dict get $st active]} { return 1 }
    return 0
}

# Prose finished, failed or was cancelled: the answers are in the game and the
# pass can close. `restore 0` because the write phase already put the reader
# back before the coach started, and moving them again would drag a board they
# have since browsed back to where the pass began.
#
# `cancelled` is the queue's own report of how it ended (::reviewcoach::finish
# passes it through from ::reviewprose::finish), and it is what the state says.
# A stopped review closed as `done` is a lie a caller cannot see through: the
# window, the annotate batch and any hook all read this one word, and Cancel
# emptied the run before the driver here, so nothing else would correct it.
proc ::reviewdriver::proseDone {token {cancelled 0}} {
    variable pass
    variable state
    variable proseJob
    if {![dict size $pass] || [dict get $pass token] ne $token} { return }
    set p ""
    catch { set p [dict get $proseJob p] }
    set proseJob {}
    dict set state state [expr {$cancelled ? "cancelled" : "done"}]
    if {$p ne ""} { ::reviewdriver::endRun $p 0 }
}

# How many marks the move before `ply` can still take, and whether it already
# carries the diagram. D belongs on the move before the verdict's - the position
# the mistake was played from - so it competes for that move's slots, which that
# move's own verdict has also been writing into.
#
# MAX_NAGS is 8 with a NUL sentinel (src/movetree.h), and Game::AddNag appends
# only while nagCount + 1 < MAX_NAGS (src/game.cpp): seven are usable, so a move
# carrying six has exactly one slot left. A first move has no predecessor -
# ::review::setDiagram refuses ply < 2 - so nothing is reserved there and `free`
# is 0.
#
# The cursor is put back on `ply`: the caller is about to write that move's
# assessment, and ::review::setAssessment addresses the current move.
proc ::reviewdriver::predecessorRoom {ply} {
    set none [dict create free 0 diagram 0]
    if {![string is integer -strict $ply] || $ply < 2} { return $none }
    set prev [expr {$ply - 1}]
    if {[catch { sc_move ply $prev }] ||
        [catch { sc_pos location } loc] || $loc != $prev} {
        catch { sc_move ply $ply }
        return $none
    }
    set marks {}
    catch { set marks [::review::nags] }
    set free [expr {7 - [llength $marks]}]
    if {$free < 0} { set free 0 }
    set room [dict create free $free \
        diagram [expr {[lsearch -exact $marks D] >= 0}]]
    catch { sc_move ply $ply }
    return $room
}

# The tactical-exercise marks for one judged move, run last by
# ::review::applyMarks. The verdict is the full judge record (::reviewdriver::
# verdicts keeps only the written pair the comment needed), and the mover is
# what the exercise's thresholds are measured from.
proc ::reviewdriver::writeExercise {ply map results sides mpv nag} {
    set verdict [::reviewdriver::judge $map $results $sides $ply]
    if {$verdict eq ""} { return }
    set mover ""
    catch { set mover [dict get $sides [expr {$ply - 1}]] }
    if {$mover eq ""} { set mover w }
    ::reviewannotate::writeTactical $ply $verdict $mover $results $mpv $nag
    return
}

# Write one move at a time, ascending, from the verdicts the search produced.
# A writeMove refusal is collected and the next move is still written: writeMove
# leaves the game where it found it on every path, so one refusal cannot corrupt
# the rest.
#
# Nothing is cleared wholesale any more: the writer writes only what this pass
# has to say. A mark or assessment already on a move the review is about to
# write is replaced only when replace_marks is on (::review::applyMarks), and a
# move the pass writes nothing on keeps whatever it carried.
proc ::reviewdriver::writeResults {p results} {
    # A variation pass writes nodes, not the game. Everything below this line -
    # the loop, the deterministic report, the opening mark, the Annotator tag and
    # the whole-game fallback - reads $p map and $p plan as main-line plies
    # through sc_move ply, so a line pass returns to its own writer before any of
    # it runs.
    if {[dict exists $p lineKind] && [dict get $p lineKind] eq "variation"} {
        return [::reviewdriver::writeLine $p $results]
    }
    set map [dict get $p map]
    set mpv [dict get $p mpv]
    set bookEnd 0
    catch { set bookEnd [dict get $p bookEnd] }
    set diagram 0
    catch { set diagram [::review::get diagram] }
    set written 0
    set failed 0
    set errors {}
    # A mark the review could not place - the move's NAG list is full - is not
    # a move this pass failed to write: the verdict comment, its [%eval] and
    # any variation are in the game. Kept apart from `errors` so a completed
    # review is not reported as a failed one (::reviewui::statusText turns any
    # failed move into "Review failed: <first error>").
    set warnings {}
    set engineName ""
    catch { set engineName [lindex [dict get $p engine] 0] }
    set verdicts [::reviewdriver::verdicts $map $results $bookEnd]
    set sides [::reviewdriver::sides $map]
    # A whole-game pass is the only one that owns the game's tags. Move Comment
    # names one ply (report 0), and the Game List batch hands the writer a
    # hand-built pass without `report`, so the plan is the fallback: a plan that
    # covers every ply is a whole-game pass. An explicit report 0 stays 0.
    set hasReport [dict exists $p report]
    set isReport 0
    if {$hasReport} { catch { set isReport [dict get $p report] } }
    set wholeGame $isReport
    if {!$hasReport} {
        set mapPlies 0
        catch { set mapPlies [dict get $map plies] }
        set planPlies 0
        catch { set planPlies [llength [dict get $p plan]] }
        if {$mapPlies > 0 && $planPlies >= $mapPlies} { set wholeGame 1 }
    }
    # The position assessment is decoupled from the move mark and written only
    # where the position's band changes from the band last written. A game
    # starts from the equal band; Move Comment names one move, so its start is
    # the band of the position before that move - the single-move case of the
    # same rule. Book and unscored moves carry the band over. The band advances
    # only when its assessment is in the game: an assessment the diagram took
    # the move-before's last mark from, or a comment that never landed, leaves
    # the band pending for the next scored move rather than losing the change.
    set lastBand "="
    if {!$wholeGame && [llength [dict get $p plan]] == 1} {
        set only [lindex [dict get $p plan] 0]
        set cpBefore ""
        catch {
            set cpBefore [::reviewdriver::lineScore \
                [dict get [dict get $results [expr {$only - 1}]] 1]]
        }
        if {$cpBefore ne ""} {
            set mover ""
            catch { set mover [dict get $sides [expr {$only - 1}]] }
            set whiteCp [expr {$mover eq "b" ? -$cpBefore : $cpBefore}]
            set lastBand [::review::assessmentNag $whiteCp]
            if {$lastBand eq ""} { set lastBand "=" }
        }
    }
    foreach ply [dict get $p plan] {
        if {$ply <= $bookEnd} {
            # In the book: theory, not a verdict. No [%eval] and no variation,
            # because there was no search behind either.
            catch { sc_move ply $ply }
            set err [::review::writeMove $ply book "" {} $engineName]
            if {$err eq ""} {
                incr written
            } else {
                incr failed
                lappend errors $err
            }
            continue
        }
        # A ply with no verdict was not measured: leave the previous review's
        # comment and marks exactly as they were rather than half-clearing it.
        if {![dict exists $verdicts $ply]} { continue }
        catch { sc_move ply $ply }
        lassign [dict get $verdicts $ply] label base eval_cp
        # Only a move the label says could have been better carries a line: a
        # best/excellent/good move's "variation" would be the next-best line,
        # which is not an improvement and only fills the game.
        set lines {}
        if {[::review::variationWanted $label]} {
            set lines [::reviewdriver::lines $results [expr {$ply - 1}] $mpv]
        }
        set err [::review::writeMove $ply $label $eval_cp $lines $engineName $base]
        # writeMove writes the comment before it tries the variations. A refused
        # variation returns an error but leaves the verdict comment behind, and
        # that comment must still get the marks it promises.
        # writeMove accumulates variation failures in a list, so the message can
        # arrive braced ({the variation move x was rejected}); look for the text
        # rather than matching the first word.
        set commentLanded [expr {$err eq "" || [string first "the variation" $err] >= 0}]
        if {$commentLanded} {
            # The mark beside the word, and a diagram where the mistake was
            # played. writeMove leaves the cursor where it found it, which is
            # this move. ::review::applyMarks owns the order - D first, then the
            # mark, then the assessment, then the exercise - and the read-back of
            # each: AddNag has a fixed capacity and sc_pos ignores its refusal,
            # so a comment without the mark it promises is a partial write.
            catch { sc_move ply $ply }
            # Which mark gets the last slot the move before can give? D is the
            # one the game cannot say in words - the diagram's place is a
            # position - while the assessment is the very score the [%eval]
            # beside the verdict already shows, so when that move is down to one
            # slot the diagram takes it and the assessment steps aside. Decided
            # before anything is written, so the reverse (the assessment in, the
            # diagram refused for want of the slot) cannot happen.
            set marks [::review::markSet $label $eval_cp]
            set nag [dict get $marks nag]
            # The assessment this move's own band calls for, when it differs
            # from the band last written; "" when the band held, so the move
            # carries no assessment of its own.
            set band [::review::assessmentNag $eval_cp]
            set assess ""
            if {$band ne "" && $band ne $lastBand} { set assess $band }
            set marks [dict create nag $nag assess $assess]
            set diagramFirst 0
            if {$assess ne "" && $diagram} {
                set room [::reviewdriver::predecessorRoom $ply]
                set diagramFirst [::review::diagramTakesLastSlot $label $diagram \
                    [dict get $room free] [dict get $room diagram]]
            }
            # A first move has no predecessor to hang D on (::review::setDiagram
            # refuses ply < 2), so there is nothing to place and nothing to
            # verify: it is not a capacity failure.
            set placeDiagram {}
            set checkDiagram {}
            if {$diagram && $ply >= 2 && ($label eq "mistake" || $label eq "blunder")} {
                set placeDiagram [list ::review::setDiagram $ply 1]
                set checkDiagram [list ::review::hasDiagram $ply]
            }
            # The tactical-exercise marks are Review Settings' own, and the same
            # helper writes them for the annotate pass and the Game List batch.
            # They go last, after the mark: the exercise's own nag is the symbol
            # just placed, so it finds it there and writes only the flag and the
            # difficulty comment. The verdict is the full judge record (verdicts
            # keeps only the written pair), and it is needed only for a move the
            # label already marks ? or ??.
            set exercise {}
            if {($nag eq "?" || $nag eq "??")
                && [llength [info commands ::reviewannotate::writeTactical]]} {
                set exercise [list ::reviewdriver::writeExercise $ply $map \
                    $results $sides $mpv $nag]
            }
            set markFail {}
            set markErr [::review::applyMarks $label $eval_cp $diagram \
                -errorVar markFail \
                -where "ply $ply" \
                -reserve $diagramFirst \
                -marks $marks \
                -diagram $placeDiagram \
                -diagramCheck $checkDiagram \
                -onMove [list sc_move ply $ply] \
                -exercise $exercise]
            # A mark the move had no room for is a warning, not a refused move:
            # AddNag has a fixed capacity (MAX_NAGS 8) and sc_pos ignores its
            # refusal, so a move that arrived already annotated loses the
            # symbol. The verdict comment, its [%eval] and any variation are in
            # the game, which is what the review is for; reporting the pass as
            # failed over a NAG it could not place was wrong.
            foreach e $markErr { lappend warnings $e }
            # The band advances only when its assessment is really on the move:
            # the diagram took the move-before's last mark, the option kept an
            # assessment already there, or the move had no room for it - the band
            # stays pending, so the next scored move writes it instead of the
            # change being lost.
            set assessLanded [expr {$assess ne ""}]
            if {$assessLanded} {
                foreach why $markErr {
                    if {[string first "$assess left out" $why] >= 0 ||
                        [string first "no room for the $assess assessment" $why] >= 0} {
                        set assessLanded 0
                    }
                }
            }
            if {$assessLanded} { set lastBand $assess }
            if {$err ne "" || $markFail ne ""} {
                # A mark the move had no room for is a warning; a writer that
                # threw is a move this pass failed to annotate.
                if {$err ne ""} { lappend errors $err }
                foreach e $markFail { lappend errors $e }
                incr failed
            } else {
                incr written
            }
        } else {
            incr failed
            lappend errors $err
        }
    }
    # The opening-errors entry is Review Settings' own: write it from the same
    # helper the annotate pass uses, at the ply the opening book ended.
    if {$wholeGame && [llength [info commands ::reviewannotate::openingMark]]} {
        catch { ::reviewannotate::openingMark $p }
    }
    # A whole-game review records what produced it. Move Comment names one ply
    # (report 0) and the classic annotate pass has its own tag; both keep their
    # hands off it. The model is part of the record when coach prose was asked
    # for and a provider was configured, whether or not a later request failed:
    # the tag says what was used, not what answered.
    set coachOn 0
    catch { set coachOn [dict get $p coach] }
    # The limits the pass ran with travel with the record: they are what a later
    # run compares against before trusting the evaluations already in the game.
    set passLimits {}
    catch { set passLimits [dict get $p limits] }
    if {$engineName ne "" && $isReport && $written > 0} {
        catch {
            ::review::appendAnnotator \
                [::review::annotatorRecord $engineName $coachOn $passLimits]
        }
    }
    # The deterministic report belongs to the pass, not to a caller: it is
    # written once, from the same results, after the moves are in the game.
    # ::reviewreport::write returns at once for a pass that asked for no report
    # (Move Comment names one ply), so this is the whole-game switch.
    if {[llength [info commands ::reviewreport::write]]} {
        catch { ::reviewreport::write $p $results }
    }
    # The counts, not the state: runDone owns the status dict, so a -writer that
    # is not this proc reports in the same vocabulary - `warnings` included, so
    # a caller can tell a mark that did not fit from a review that was not
    # written.
    return [dict create written $written failed $failed errors $errors warnings $warnings]
}

# Write a variation line, one node at a time, ascending, from the verdicts the
# search produced. The node-local twin of writeResults' loop, and the only writer
# a variation pass reaches.
#
# ::review::writeNode stands on the node by route, so the verdict lands on the
# variation move at that index and the main-line move at the same ply is not
# touched. It also writes the marks beside the verdict - the label's NAG only
# when the move has none, the assessment from the same score the [%eval] shows,
# and D on the move before, at index-1 - all with the cursor on the node, and
# with the diagram's claim on that move's last mark decided before the
# assessment is written (::review::roomAt). They are deliberately not written
# again from here: ::review::addNag, ::review::setAssessment and
# ::review::setDiagram address a move with sc_move ply, which walks the main
# line. What this writer does own is the classification of the reasons
# writeNode returns, the reservation's own omission among them.
#
# There is no tactical write either. ::reviewannotate::writeTactical sets the
# database game flag T and navigates by ply: it describes a whole game's
# exercise, and it is the main-line writer's to call.
#
# Nothing after writeResults' loop is reached on this path, and the report,
# opening mark, Annotator tag and coach are off in ::reviewdriver::run for the
# same reason one level up: ::reviewreport::collect and ::reviewcoach::place /
# clear read $p map and $p plan through sc_move ply and describe the whole game -
# feeding them a variation map would write the main-line report from the wrong
# nodes.
#
# The cursor is left where it was found on every path by ::review::visitLine, and
# ::reviewdriver::restoreRun remains the single restore: a node that is no longer
# where the map said writes nothing further and leaves the board on the base ply,
# which is what cursorRestore falls back to when the line has gone.
proc ::reviewdriver::writeLine {p results} {
    set map [dict get $p map]
    set mpv 0
    catch { set mpv [dict get $p mpv] }
    set written 0
    set failed 0
    set errors {}
    # Mark-capacity refusals are warnings on a variation line too: the node's
    # verdict comment and its [%eval] are in the game, only the symbol beside
    # the move is missing.
    set warnings {}
    set engineName ""
    catch { set engineName [lindex [dict get $p engine] 0] }
    set verdicts [::reviewdriver::verdicts $map $results]
    # The line's assessment policy is the main line's: the band last written,
    # starting from the equal band - or, for a single-node Move Comment inside a
    # variation, from the band of the position before that move, which the pass
    # searched as index - 1. The band advances only when its assessment is in
    # the game: one the diagram took the node-before's last mark from, or one the
    # node had no room for, leaves the band pending for the next scored node
    # rather than losing the change.
    set lastBand "="
    if {[llength [dict get $p plan]] == 1} {
        set only [lindex [dict get $p plan] 0]
        set cpBefore ""
        catch {
            set cpBefore [::reviewdriver::lineScore \
                [dict get [dict get $results [expr {$only - 1}]] 1]]
        }
        if {$cpBefore ne ""} {
            set sides [::reviewdriver::sides $map]
            set mover ""
            catch { set mover [dict get $sides [expr {$only - 1}]] }
            set whiteCp [expr {$mover eq "b" ? -$cpBefore : $cpBefore}]
            set lastBand [::review::assessmentNag $whiteCp]
            if {$lastBand eq ""} { set lastBand "=" }
        }
    }
    foreach i [dict get $p plan] {
        # A node with no verdict was not measured: leave the previous review's
        # comment and marks exactly as they were rather than half-clearing it.
        if {![dict exists $verdicts $i]} { continue }
        lassign [dict get $verdicts $i] label base eval_cp
        # Only a move the label says could have been better carries a line: a
        # best/excellent/good move's "variation" would be the next-best line.
        set lines {}
        if {[::review::variationWanted $label]} {
            set lines [::reviewdriver::lines $results [expr {$i - 1}] $mpv]
        }
        # The assessment this node's own band calls for, when it differs from the
        # band last written; "" when the band held.
        set band [::review::assessmentNag $eval_cp]
        set assess ""
        if {$band ne "" && $band ne $lastBand} { set assess $band }
        set marks [dict create nag [::review::nagForLabel $label] assess $assess]
        set err [::review::writeNode $map $i $label $eval_cp $lines $engineName $base $marks]
        set stale 0
        set refused 0
        set nodeLost 0
        if {$err eq ""} {
            incr written
        } else {
            # writeNode answers with a list of reasons: one move's verdict can
            # land while its alternatives are refused, and each reason is kept as
            # its own entry (the same vocabulary writeResults reports in). A
            # reason about a mark that would not fit - "index 3: no room for the
            # ?? mark", the assessment or the diagram - is a warning: the node's
            # verdict comment and its [%eval] are in the game, so the node was
            # written. "the diagram took the last mark, = left out" is the same
            # kind of miss, chosen rather than forced: writeNode writes the marks
            # for a line node - including the diagram on the node before, and the
            # reservation that keeps it - and reports the assessment it left out.
            # Anything else is a node this pass could not address, and it is
            # counted failed.
            foreach why $err {
                if {[string first "no room for the" $why] >= 0 ||
                    [string first "left out" $why] >= 0} {
                    lappend warnings $why
                    continue
                }
                lappend errors $why
                set refused 1
                # The alternatives are written after the verdict and its marks:
                # their failure costs the node its lines, not its verdict.
                if {[string first "the alternatives could not be written" $why] < 0} {
                    set nodeLost 1
                }
                # The line is not the one the map described - an anchor
                # renumbered under the write - so this node cannot be addressed,
                # and neither can any node after it on the same line: nothing
                # further is written.
                if {[string first "is not on this line" $why] >= 0} { set stale 1 }
            }
            if {$refused} { incr failed } else { incr written }
        }
        # The band advances only when its assessment is on the node: the diagram
        # took the node-before's last mark, the option kept an assessment already
        # there, the node had no room for it, or the node never took its verdict -
        # the change stays pending for the next scored node.
        set assessLanded [expr {$assess ne "" && !$nodeLost}]
        if {$assessLanded} {
            foreach why $err {
                if {[string first "$assess left out" $why] >= 0 ||
                    [string first "no room for the $assess assessment" $why] >= 0} {
                    set assessLanded 0
                }
            }
        }
        if {$assessLanded} { set lastBand $assess }
        if {$stale} { break }
    }
    return [dict create written $written failed $failed errors $errors warnings $warnings]
}

# Put the cursor back and say whether it landed exactly. Never raises: a restore
# that could not be verified leaves the board on a known position.
proc ::reviewdriver::restoreRun {p} {
    variable state
    # cursorRestore's own answer, not a loc/level comparison: a game that changed
    # while the pass ran can put the same ply on a different position, and only
    # the FEN check inside cursorRestore tells the two apart. 1 is exact, 0 is a
    # known fallback, -1 an unknown one.
    set restored 0
    catch { set restored [::review::cursorRestore [dict get $p cursor]] }
    if {![string is integer -strict $restored] || $restored != 1} {
        set restored 0
    }
    dict set state restored $restored
    return $restored
}

# Tell the board the game text changed, when the caller asked for it. The driver
# itself has no Tk, so a missing notification is a no-op.
proc ::reviewdriver::notifyBoard {p} {
    if {[dict get $p notify] && [llength [info commands ::notify::PosChanged]]} {
        # -pgn, not "": the write phase changed comments and variations across
        # the whole game, so the game text has to be regenerated. An empty
        # argument only refreshes the current move, which left the review
        # invisible in the PGN pane until something else redrew it.
        catch { ::notify::PosChanged -pgn }
    }
    return
}

# The end of a run: the cursor goes back once, unless the caller says the game
# has gone, and the board is told the game changed when the caller asked for it.
# `restore 0` is for a run that already put the reader back before the coach
# started: moving them again would drag a board they have since browsed back to
# where the pass began.
#
# The caller's completion hook fires last, with the run's status: it is the only
# point at which a chained run (annotate mode's batch) knows the game it just
# searched has been written.
proc ::reviewdriver::endRun {p {restore 1}} {
    variable pass
    set pass {}
    # The progress pane is decoration over this run: when the run ends, the
    # window says so and falls back to the pane's position rather than leaving
    # the last position of a pass that is over on screen.
    if {[dict exists $p progressToken]} {
        catch { ::reviewprogress::finish [dict get $p progressToken] }
    }
    if {$restore} { ::reviewdriver::restoreRun $p }
    ::reviewdriver::notifyBoard $p
    ::reviewdriver::runDoneHook $p
}
