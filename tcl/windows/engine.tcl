########################################################################
# Copyright (C) 2020-2026 Fulvio Benini
#
# This file is part of Scid (Shane's Chess Information Database).
# Scid is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation.

### Window for chess engine configuration and position analysis

source [file join $::scidTclDir tools accuracy.tcl]

# Functions callable from outside:
# ::enginewin::listEngines
#   Return a list containing the engine's ID, name and running state.
# ::enginewin::start id ?enginename?
#   Start an engine (opens window if necessary).
# ::enginewin::stop id
#   Stop the engine.
# ::enginewin::toggleStartStop id ?enginename?
#   Toggle the running state of the engine.
# ::enginewin::Open id ?enginename?
#   Open a new engine window.
#
# Functions responding to events:
# ::enginewin::onNewGame id
#   Handles the <<NotifyNewGame>> event, flagging the engine to reset.
# ::enginewin::onPosChanged ?ids?
#   Sends the updated position to the active engines.

namespace eval enginewin {}

# Legacy depth and movetime values, shared across all engines. They are only a
# fallback now: search limits belong to the engine preset (tools/engine_limits.tcl)
# and each window keeps its own copy, so "Stockfish Deep" and "Stockfish Quick"
# can differ in the limit that matters most. Options written by an older version
# still load here and seed any preset that has no limits of its own.
if {![info exists ::enginewin::depth_limit]} {
    set ::enginewin::depth_limit ""
}
if {![info exists ::enginewin::movetime_limit]} {
    set ::enginewin::movetime_limit ""
}
::options.store ::enginewin::depth_limit
::options.store ::enginewin::movetime_limit

# Per-window limits, taken from the preset when the engine is opened.
if {![info exists ::enginewin::depth]} { array set ::enginewin::depth {} }
if {![info exists ::enginewin::movetime]} { array set ::enginewin::movetime {} }

# Depth and time limits belong to the engine preset, so there is no per-session
# reminder to keep: the save happens silently (see ::enginewin::applyLimits).

# Engine states:
# close.follow            -> No engine is open.
# close.follow.disconnect -> The engine was open, but the connection was terminated.
# ready.follow.pause      -> The engine is open and ready (paused).
# ready.follow.autorun    -> The engine is analyzing the current game.
# ready.follow.run        -> The engine is analyzing the current position.
# ready.follow.run.done   -> The engine has finished analyzing the current position.
# ready.follow.run.idle   -> The engine is idle after changing an option.
# ready.locked.run        -> The engine is analyzing a fixed position.
# ready.locked.run.done   -> The engine has finished analyzing a fixed position.
# ready.locked.run.idle   -> The engine is idle after changing an option.
array set ::enginewin::engState {}

# "Play from here": the engine answers the reader's moves after a time or depth
# limit, whichever comes first. The mode is per window and writes into the game,
# so it is off by default and refused while a review or Finish Game is writing.
array set ::enginewin::playOn {}
array set ::enginewin::playLimits {}
array set ::enginewin::playArmed {}
array set ::enginewin::playStart {}
array set ::enginewin::playPos {}
array set ::enginewin::playAfter {}
array set ::enginewin::playOwn {}
array set ::enginewin::playBest {}
array set ::enginewin::playSeenDepth {}
array set ::enginewin::playStartedEngine {}

# The first of the two limits reached, or false. A zero limit is no limit.
proc ::enginewin::playLimitReached {timeMs depthLimit depth elapsed} {
    if {$timeMs > 0 && $elapsed >= $timeMs} { return 1 }
    if {$depthLimit > 0 && $depth >= $depthLimit} { return 1 }
    return 0
}

# True when `after` is `before` with exactly one move appended. Navigation can
# change the position without adding a move, and a comment change notifies the
# board without changing the position at all; neither is the reader's move.
proc ::enginewin::playSuccessor {before after} {
    set a [split [string trim $before]]
    set b [split [string trim $after]]
    if {[llength $b] != [llength $a] + 1} { return 0 }
    return [expr {[lrange $b 0 end-1] eq $a}]
}

# Seconds in the dialog to the stored millisecond limit. A positive value that
# rounds to zero is one millisecond, not "no limit".
proc ::enginewin::playTimeMs {seconds} {
    set ms [expr {int(round($seconds * 1000))}]
    if {$seconds > 0 && $ms < 1} { set ms 1 }
    return $ms
}

# Read the two dialog fields. A blank field is zero (no limit); a malformed
# value is a refusal. Returns {timeMs depth} or "" when neither limit is set.
proc ::enginewin::playLimitsFromInput {seconds depth} {
    set t 0.0
    set d 0
    set rawT [string trim $seconds]
    set rawD [string trim $depth]
    if {$rawT ne "" && [catch { set t [expr {double($rawT)}] }]} {
        return ""
    }
    if {$rawD ne ""} {
        if {![string is integer -strict $rawD]} { return "" }
        set d $rawD
    }
    if {$t < 0 || $t >= 1000 || $d < 0 || $d > 200} { return "" }
    set ms [::enginewin::playTimeMs $t]
    if {$ms <= 0 && $d <= 0} { return "" }
    return [list $ms $d]
}

# The search limits to send while Play from here is on. The engine window's
# toolbar limits are for analysis; a play session uses the two values from its
# own dialog so a stored depth of 66 does not outlive a requested depth of 1.
proc ::enginewin::playSearchLimits {id} {
    # An e-board driver answers when the player moves on the board, however
    # long that takes: a depth or a time limit is a search the driver does not
    # run, and a "go movetime" would have it give up waiting for the player.
    if {[::enginewin::isEboard $id] || ([llength [info commands ::enginewin::isCloud]] && [::enginewin::isCloud $id])} {
        return [list depth "" movetime ""]
    }
    set depth ""
    set movetime ""
    catch { set depth $::enginewin::depth($id) }
    catch { set movetime $::enginewin::movetime($id) }
    if {[::enginewin::playActive $id]} {
        catch { set depth [dict get $::enginewin::playLimits($id) depth] }
        catch { set movetime [dict get $::enginewin::playLimits($id) time] }
    }
    # goLimits filters empty values, not zero: a zero here means "no limit" and
    # must not become "go depth 0" or "go movetime 0".
    if {[string is integer -strict $depth] && $depth == 0} { set depth "" }
    if {[string is integer -strict $movetime] && $movetime == 0} { set movetime "" }
    return [list depth $depth movetime $movetime]
}

# True when the Tree Window is training on the current base. Both modes answer
# the reader's move, so only one may be on.
proc ::enginewin::playTreeBusy {} {
    if {![info exists ::tree::trainingBase] || $::tree::trainingBase == 0} {
        return 0
    }
    set base ""
    catch { set base [sc_base current] }
    return [expr {$base ne "" && $::tree::trainingBase == $base}]
}

# True while this window is in "Play from here".
proc ::enginewin::playActive {id} {
    return [expr {[info exists ::enginewin::playOn($id)] && $::enginewin::playOn($id)}]
}

# A review or Finish Game owns the game while it writes; a Play-from-here move
# must not land in the middle of that.
proc ::enginewin::playBusy {id} {
    if {[info exists ::finishgame::active] && $::finishgame::active} { return 1 }
    if {[info exists ::enginewin::reviewowner] && $::enginewin::reviewowner ne ""} {
        return 1
    }
    if {[llength [info commands ::reviewdriver::busy]] && [::reviewdriver::busy $id]} {
        return 1
    }
    return 0
}

# Ask for the time and depth limits. Either one ends the engine's turn; zero
# means no limit for that one, but at least one must be set.
proc ::enginewin::playDialog {id} {
    set w .enginePlayDialog
    if {[winfo exists $w]} { destroy $w }
    set limits [dict create time 4000 depth 0]
    catch { set limits $::enginewin::playLimits($id) }
    set ::enginewin::playDlgSeconds [expr {[dict get $limits time] / 1000.0}]
    set ::enginewin::playDlgDepth [dict get $limits depth]
    set ::enginewin::playDlgOK 0

    ::win::createDialog $w
    wm title $w "scidCommunity: [tr PlayFromHere]"
    wm resizable $w 0 0
    set f [ttk::frame $w.f -padding 10]
    pack $f -fill both -expand 1
    ttk::label $f.help -text [tr PlayFromHereHelp] -wraplength 360 -justify left
    ttk::label $f.tl -text "[tr Time] (s):"
    ttk::spinbox $f.time -from 0 -to 999 -increment 0.5 -width 7 \
        -textvariable ::enginewin::playDlgSeconds
    ttk::label $f.dl -text "[tr Depth]:"
    ttk::spinbox $f.depth -from 0 -to 200 -width 7 \
        -textvariable ::enginewin::playDlgDepth
    grid $f.help -row 0 -column 0 -columnspan 2 -sticky w -pady {0 8}
    grid $f.tl -row 1 -column 0 -sticky w -pady 2
    grid $f.time -row 1 -column 1 -sticky w -padx {8 0} -pady 2
    grid $f.dl -row 2 -column 0 -sticky w -pady 2
    grid $f.depth -row 2 -column 1 -sticky w -padx {8 0} -pady 2

    set b [ttk::frame $w.b]
    pack $b -fill x -padx 10 -pady {0 10}
    ttk::button $b.ok -text [tr OK] -command [list apply {{id w} {
        set values [::enginewin::playLimitsFromInput \
            $::enginewin::playDlgSeconds $::enginewin::playDlgDepth]
        if {![llength $values]} {
            tk_messageBox -parent $w -icon warning -type ok \
                -message [tr PlayFromHereLimit]
            return
        }
        lassign $values ms d
        set ::enginewin::playLimits($id) [dict create time $ms depth $d]
        set ::enginewin::playDlgOK 1
        catch { grab release $w }
        destroy $w
    }} $id $w]
    ttk::button $b.cancel -text [tr Cancel] -command [list apply {{w} {
        set ::enginewin::playDlgOK 0
        catch { grab release $w }
        destroy $w
    }} $w]
    grid $b.cancel $b.ok -sticky e -padx 4
    bind $w <Escape> [list $b.cancel invoke]
    bind $w <Return> [list $b.ok invoke]
    setWinLocation $w
    catch { grab $w }
    tkwait window $w
    return $::enginewin::playDlgOK
}

# Turn the mode on or off. Turning it on starts the stopped engine and makes
# the current position's move; later reader moves are answered in turn.
proc ::enginewin::playToggle {id} {
    if {[::enginewin::playActive $id]} {
        ::enginewin::playStop $id
        return
    }
    if {[info exists ::enginewin::pgnviewer($id)] && $::enginewin::pgnviewer($id)} {
        return
    }
    # An e-board's "engine" is the player at the board: there is no engine
    # to play the other side, and its answer is a move made by hand, not one
    # a time limit could cut short.
    if {[::enginewin::isEboard $id] || ([llength [info commands ::enginewin::isCloud]] && [::enginewin::isCloud $id])} { return }
    # The mode is offered only while the engine is stopped: starting it here
    # would take the engine away from an analysis the reader is watching.
    if {[::enginewin::stateFollow $id] || [::enginewin::stateLocked $id]} {
        return
    }
    if {[::enginewin::playBusy $id]} {
        tk_messageBox -icon info -type ok -title "scidCommunity" \
            -message [tr PlayFromHereBusy]
        return
    }
    if {![::enginewin::playDialog $id]} { return }
    if {![winfo exists .engineWin$id]} { return }
    # One engine window owns the reader's turns. Starting a session here takes
    # the turn from any other Play-from-here window, so two engines cannot
    # mistake each other's moves for the reader's.
    foreach other [array names ::enginewin::playOn] {
        if {$other ne $id && $::enginewin::playOn($other)} {
            ::enginewin::playStop $other
        }
    }
    # The Tree Window's training also answers the reader's move. Two automatic
    # replies would write two moves, so starting Play from here ends the
    # statistical trainer on the current base.
    if {[info exists ::tree::trainingBase] && $::tree::trainingBase != 0
        && $::tree::trainingBase == [sc_base current]} {
        set b $::tree::trainingBase
        catch {
            set ::tree(training$b) 0
            ::tree::toggleTraining $b
        }
    }
    set ::enginewin::playOn($id) 1
    set ::enginewin::playArmed($id) 0
    set ::enginewin::playStart($id) 0
    set ::enginewin::playBest($id) ""
    set ::enginewin::playSeenDepth($id) 0
    set ::enginewin::playOwn($id) 0
    set ::enginewin::playStartedEngine($id) 0
    catch { set ::enginewin::playPos($id) [sc_game UCI_currentPos] }
    set w .engineWin$id
    if {[info exists ::enginewin::pgnviewer($id)] && $::enginewin::pgnviewer($id)} {
        set w .pv$::enginewin::pgnviewer($id).engineWin$id
    }
    # Start the stopped engine for this session. The first move is the position
    # the reader is on, not the next move they make.
    if {[catch { ::enginewin::start $id }]} {
        ::enginewin::playStop $id
        return
    }
    if {![::enginewin::stateFollow $id]} {
        ::enginewin::playStop $id
        return
    }
    set ::enginewin::playStartedEngine($id) 1
    catch { set ::enginewin::playPos($id) [sc_game UCI_currentPos] }
    ::enginewin::playArm $id
    catch { $w.btn.playfromhere state pressed }
}

proc ::enginewin::playStop {id {stopEngine 1}} {
    set started 0
    catch { set started $::enginewin::playStartedEngine($id) }
    ::enginewin::playCancel $id
    set ::enginewin::playOn($id) 0
    set ::enginewin::playBest($id) ""
    set ::enginewin::playSeenDepth($id) 0
    set ::enginewin::playStartedEngine($id) 0
    set w .engineWin$id
    if {[info exists ::enginewin::pgnviewer($id)] && $::enginewin::pgnviewer($id)} {
        set w .pv$::enginewin::pgnviewer($id).engineWin$id
    }
    catch { $w.btn.playfromhere state !pressed }
    # The mode started this engine; leaving it searching would keep the window
    # busy after the reader stopped playing. A caller already inside a state
    # change asks for no second stop.
    if {$started && $stopEngine} { catch { ::enginewin::stop $id } }
}

proc ::enginewin::playCancel {id} {
    if {[info exists ::enginewin::playAfter($id)] && $::enginewin::playAfter($id) ne ""} {
        catch { after cancel $::enginewin::playAfter($id) }
    }
    set ::enginewin::playAfter($id) ""
    set ::enginewin::playArmed($id) 0
    set ::enginewin::playBest($id) ""
    set ::enginewin::playSeenDepth($id) 0
}

# A position change. The engine answers only a move the reader just made, never
# its own move, and never a navigation or a comment edit.
proc ::enginewin::playPosition {id position pgn} {
    if {![::enginewin::playActive $id]} { return }
    if {[info exists ::enginewin::pgnviewer($id)] && $::enginewin::pgnviewer($id)} { return }
    if {$pgn eq "newgame"} { ::enginewin::playStop $id ; return }
    set before ""
    catch { set before $::enginewin::playPos($id) }
    set ::enginewin::playPos($id) $position
    if {$pgn ne "-pgn" || ([info exists ::enginewin::playOwn($id)] && $::enginewin::playOwn($id))} {
        ::enginewin::playCancel $id
        return
    }
    if {[::enginewin::playTreeBusy]} {
        ::enginewin::playStop $id
        return
    }
    if {[::enginewin::playSuccessor $before $position]} {
        ::enginewin::playArm $id
    } else {
        ::enginewin::playCancel $id
    }
}

proc ::enginewin::playArm {id} {
    ::enginewin::playCancel $id
    set ::enginewin::playArmed($id) 1
    set ::enginewin::playStart($id) [clock milliseconds]
    set time 0
    catch { set time [dict get $::enginewin::playLimits($id) time] }
    if {$time > 0} {
        set ::enginewin::playAfter($id) [after $time [list ::enginewin::playCheck $id]]
    }
}

# The engine sent a PV for the current position. Record the best move and depth
# even if the chart is hidden: Play from here must not depend on the chart.
proc ::enginewin::playInfo {id depth pv} {
    if {![::enginewin::playActive $id]} { return }
    if {![info exists ::enginewin::playArmed($id)] || !$::enginewin::playArmed($id)} { return }
    if {[info exists ::enginewin::playOwn($id)] && $::enginewin::playOwn($id)} { return }
    if {[info exists ::enginewin::pv_(pos,$id)] && [info exists ::enginewin::m_(position,$id)] &&
        $::enginewin::pv_(pos,$id) ne $::enginewin::m_(position,$id)} { return }
    set best [lindex [split $pv] 0]
    if {$best eq ""} { return }
    set ::enginewin::playBest($id) $best
    set ::enginewin::playSeenDepth($id) [expr {[string is integer -strict $depth] ? $depth : 0}]
    ::enginewin::playCheck $id
}

# The engine's turn: play the best move when the first limit is reached. A time
# that expires before any PV is retried, because the engine may still be
# starting the new position.
proc ::enginewin::playCheck {id} {
    if {![::enginewin::playActive $id]} { return }
    if {![info exists ::enginewin::playArmed($id)] || !$::enginewin::playArmed($id)} { return }
    if {[info exists ::enginewin::playOwn($id)] && $::enginewin::playOwn($id)} { return }
    if {[info exists ::enginewin::m_(position,$id)] &&
        $::enginewin::m_(position,$id) ne $::enginewin::playPos($id)} { return }
    if {![::enginewin::stateFollow $id] || [::enginewin::stateLocked $id]} {
        ::enginewin::playCancel $id
        return
    }
    if {[::enginewin::playBusy $id] || [::enginewin::playTreeBusy]} {
        ::enginewin::playStop $id
        return
    }
    set timeMs 0
    set depthLimit 0
    catch { set timeMs [dict get $::enginewin::playLimits($id) time] }
    catch { set depthLimit [dict get $::enginewin::playLimits($id) depth] }
    set elapsed [expr {[clock milliseconds] - $::enginewin::playStart($id)}]
    set depth 0
    catch { set depth $::enginewin::playSeenDepth($id) }
    if {![::enginewin::playLimitReached $timeMs $depthLimit $depth $elapsed]} {
        return
    }
    set best ""
    catch { set best $::enginewin::playBest($id) }
    if {$best eq ""} {
        # The limit fired before the engine had a move for this position. Keep
        # waiting for the PV the search is going to send.
        ::enginewin::playCancel $id
        set ::enginewin::playArmed($id) 1
        set ::enginewin::playAfter($id) [after 100 [list ::enginewin::playCheck $id]]
        return
    }
    ::enginewin::playCancel $id
    # Do not add a move inside the engine's message callback: the move starts a
    # new search for the next position while this message is still being read.
    set ::enginewin::playBest($id) $best
    set ::enginewin::playAfter($id) [after idle [list ::enginewin::playFire $id]]
}

# The engine finished its own search before the Play-from-here limit was
# reached. The engine window's depth or time cap may be lower than the limit the
# dialog asked for; its best move is still the answer, and waiting for a depth
# the engine will never reach would leave the session armed forever.
proc ::enginewin::playDone {id} {
    if {![::enginewin::playActive $id]} { return }
    if {![info exists ::enginewin::playArmed($id)] || !$::enginewin::playArmed($id)} { return }
    if {[info exists ::enginewin::m_(position,$id)] &&
        $::enginewin::m_(position,$id) ne $::enginewin::playPos($id)} { return }
    set best ""
    catch { set best $::enginewin::playBest($id) }
    if {$best eq ""} { return }
    ::enginewin::playCancel $id
    set ::enginewin::playBest($id) $best
    set ::enginewin::playAfter($id) [after idle [list ::enginewin::playFire $id]]
}

# The idle step that writes the engine's move. A move the reader made between
# the limit firing and this callback cancels it: the position no longer matches.
proc ::enginewin::playFire {id} {
    if {![::enginewin::playActive $id]} { return }
    if {[::enginewin::playTreeBusy] || [::enginewin::playBusy $id]} {
        ::enginewin::playStop $id
        return
    }
    if {[info exists ::enginewin::m_(position,$id)] &&
        $::enginewin::m_(position,$id) ne $::enginewin::playPos($id)} { return }
    set best ""
    catch { set best $::enginewin::playBest($id) }
    set ::enginewin::playBest($id) ""
    if {$best eq ""} { return }
    set ::enginewin::playOwn($id) 1
    catch { set ::tree::trainingMove 1 }
    set ok 0
    if {![catch { ::addMoveUCI $best } moved] && $moved} { set ok 1 }
    catch { set ::tree::trainingMove 0 }
    set ::enginewin::playOwn($id) 0
    if {!$ok} { return }
    catch { set ::enginewin::playPos($id) [sc_game UCI_currentPos] }
}

# Return a list containing the engine's ID, engine's name and true if it is running.
# Return only the engines available for current position analysis.
proc ::enginewin::listEngines {} {
    lmap id [array names ::enginewin::engState] {
        set follow [::enginewin::stateFollow $id]
        if {!$follow && ![::enginewin::statePaused $id] || [info exists ::enginewin::pgnviewer($id)] && $::enginewin::pgnviewer($id)} { continue }
        list $id $::enginewin_lastengine($id) $follow
    }
}

# Handles <<NotifyNewGame>>. Schedule a NewGame msg for the engine.
# Seed the score graph from the evaluations the game already carries.
#
# A game from Lichess, from a previous review or from Ctrl+Shift+A knows its own
# scores; re-searching them costs time and replaces a stored score with a
# shallower guess. The seeded plies are also marked in the depth map, which is
# what ::enginewin::analyzeMainLine tests before it queues a position, so the
# Autorun pass only fills the gaps.
proc ::enginewin::seedChart {id} {
    # An embedded viewer shows a game the board does not hold: sc_move would read
    # the wrong game, so those windows are left to the engine pass.
    if {[info exists ::enginewin::pgnviewer($id)] && $::enginewin::pgnviewer($id)} {
        return 0
    }
    set w .engineWin$id
    if {![winfo exists $w.chart.canvas]} { return 0 }
    set canvas $w.chart.canvas
    set ply0 0
    catch { set ply0 [sc_pos location] }
    set n 0
    catch { set n [expr {[llength $::enginewin::m_(mainLine,$id)] - 1}] }
    if {$n < 1} { return 0 }
    # The walk below is a main-line walk, but the board may not be on the main
    # line: the ply counter cannot describe a variation, and `sc_move ply` only
    # ever lands on the main line. So the whole cursor is saved before the first
    # move and restored after the last - see ::review::cursorSave.
    set cursor [::review::cursorSave]
    # The seeded plies are marked in their own map, not in the depth map: Autorun
    # tests for them so it does not re-search a stored score, but a manual search
    # still reaches updateChart's depth check and replaces the point, which a
    # marker of 100000 in the depth map would have blocked.
    upvar ::enginewin::pv_(seeded,$id) seeded
    upvar ::enginewin::pv_(depths,$id) depths
    if {![info exists depths]} { set depths [dict create] }
    set seeded [dict create]
    set count 0
    for {set i 1} {$i <= $n} {incr i} {
        if {[catch { sc_move ply $i }]} break
        if {[catch { sc_pos location } loc] || $loc != $i} break
        set cp [::seed::score [sc_pos getComment]]
        if {$cp eq ""} continue
        set side white
        catch { set side [sc_pos side] }
        set scoreside white
        catch { set scoreside $::enginewin::m_(scoreside,$id) }
        ::chart::setDataPoint $canvas $i [::seed::forSide $cp $side $scoreside] \
            [list ::enginewin::seedLabel]
        dict set seeded $i 1
        # A depth entry left by an earlier pass would gate a manual search at
        # this ply again, so it goes with the marker.
        if {[dict exists $depths $i]} { dict unset depths $i }
        incr count
    }
    # Every way out of the walk comes through here, a break included. 0 means
    # the variation could not be re-entered but the board is on the saved
    # main-line base - a known position, and not the absolute ply counter, which
    # points somewhere else entirely when the cursor was inside a variation.
    # Only -1 ("no position at all") needs the saved counter as a last resort.
    set restored 0
    catch { set restored [::review::cursorRestore $cursor] }
    if {$restored < 0} { catch { sc_move ply $ply0 } }
    # Accuracy means something only when the stored scores cover the game: the
    # chart carries a missing ply forward, so a handful of evaluations would be
    # averaged as if the line between them had been played.
    if {$count && [::seed::covers $seeded $n]} {
        set scores [::chart::getScores $canvas]
        if {[llength $scores] > 1} {
            lassign [::accuracy::calculate $scores] wAcc bAcc
            catch { ::chart::setAccuracy $canvas $wAcc $bAcc }
        }
    }
    return $count
}

# The chart calls a point's callback as {xIndex score}, so this takes exactly
# those two arguments; anything else raises on hover.
proc ::enginewin::seedLabel {ply score} {
    set mv [expr {($ply + 1) / 2}]
    set suffix [expr {$ply % 2 ? "." : "..."}]
    # A click calls the callback with an empty score, the way chartCallback
    # treats it: navigate to the ply instead of formatting a label. The label
    # itself is discarded by ::chart::_onClick, so it only has to be a string -
    # formatting an empty score would raise inside a Tk callback.
    if {$score eq ""} {
        catch {
            sc_move start
            sc_move forward $ply
            ::notify::PosChanged -pgn
        }
        return "$mv$suffix stored"
    }
    return "$mv$suffix stored\n[::seed::label $score]"
}

proc ::enginewin::onNewGame {id} {
    ::enginewin::playStop $id
    ::enginewin::eboardCancelGuide $id
    set ::enginewin::m_(newgame,$id) true
    ::stored_eval::clear $id
    # A request still waiting out the debounce was scheduled for the old game's
    # position; it would be sent with the new game's variant.
    ::stored_eval::cancelPending $id
    ::rapid_annotate::onNewGame
    # A new game is a new main line: stop a pass over the old one, whichever
    # window started it. Its verdicts were being written into the game that is
    # going away.
    catch { ::enginewin::reviewStopAll }
    catch { ::enginewin::reviewRefresh $id }
    set w .engineWin$id
    if { [info exists ::enginewin::pgnviewer($id)] && $::enginewin::pgnviewer($id) } {
        set w .pv$::enginewin::pgnviewer($id).engineWin$id
    }
    if {[winfo exists $w.chart.canvas]} {
        set mainLine [sc_game UCI_mainLine]
        if { [info exists ::enginewin::pgnviewer($id)] && $::enginewin::pgnviewer($id) } {
            set mainLine [::pgnviewer::getMainline $::enginewin::pgnviewer($id)]
        }
        ::enginewin::clearChart_ $w.chart.canvas [expr {max(1, [llength $mainLine] - 1)}]
    }
}

# Sends the updated position to the active engines
proc ::enginewin::onPosChanged { {ids ""} {pgn ""} } {
    set position ""
    foreach {id} [array names ::enginewin::engState] {
        if {![::enginewin::stateFollow $id]} { continue }
        if {$ids ne "" && $id ni $ids} { continue }
        if {$ids == $id && $::enginewin::pgnviewer($id) } {
            lassign [::pgnviewer::getPosition $::enginewin::pgnviewer($ids)] position ply
            if {[catch { ::enginewin::sendPosition $ids $position $ply }]} {
                ::enginewin::changeState $id paused.deceased
            } else {
                ::enginewin::playPosition $id $position $pgn
            }
            break
        } else {
            ::enginewin::eboardCancelGuide $id
            if {$position eq ""} {
                set position [sc_game UCI_currentPos]
                set ply [expr {[sc_var level] ? -1 : [sc_pos location]}]
            }
            if {[catch { ::enginewin::sendPosition $id $position $ply }]} {
                ::enginewin::changeState $id paused.deceased
            } else {
                ::enginewin::playPosition $id $position $pgn
            }
        }
    }
    # Update stored eval display for all engine windows
    foreach {id} [array names ::enginewin::engState] {
        set w .engineWin$id
        if { [info exists ::enginewin::pgnviewer($id)] && $::enginewin::pgnviewer($id) } {
            set w .pv$::enginewin::pgnviewer($id).engineWin$id
        }
        if {[winfo exists $w.stored_eval]} {
            ::enginewin::updateStoredEvalDisplay $id
        }
    }
    # A review's write phase ends with this notification: ::reviewdriver::run is
    # told -notify 1 by the window that started it, so the game has just been
    # written into and that window has to be given back (its status line and its
    # buttons). Guarded by the owner so every other position change is free.
    if {$::enginewin::reviewowner ne ""} {
        catch { ::enginewin::reviewRefreshAll }
    }
}

# Start an engine (if necessary it will opens a new enginewin window).
# Return the engine's id.
proc ::enginewin::start { {id ""} {enginename ""} {pgnviewer 0}} {
    if { $pgnviewer > 0 } {
        if { $id eq "" || ![winfo exists .pv$pgnviewer.engineWin$id]} {
            set id [::enginewin::Open $id $enginename $pgnviewer]
        } elseif {![::enginewin::statePaused $id]} {
            return $id
        }
    } elseif {$id eq "" || ![winfo exists .engineWin$id]} {
        set id [::enginewin::Open $id $enginename $pgnviewer]
    } elseif {![::enginewin::statePaused $id]} {
        return $id
    }
    ::enginewin::changeState $id follow.*
    ::enginewin::onPosChanged $id
    return $id
}

# Stop the engine.
# Return true if a StopGo message was sent to the engine.
proc ::enginewin::stop {id} {
    set w .engineWin$id
    if {[info exists ::enginewin::pgnviewer($id)] && $::enginewin::pgnviewer($id)} {
        set w .pv$::enginewin::pgnviewer($id).engineWin$id
    }
    if {[winfo exists $w] &&
        ([::enginewin::stateFollow $id] || [::enginewin::stateLocked $id])} {
        ::enginewin::changeState $id paused.*
        ::enginewin::rapidProgressEnd $id
        ::engine::send $id StopGo
        return true
    }
    return false
}

# If the engine is running, stop it. Otherwise invoke ::enginewin::start
# Return the engine's id.
proc ::enginewin::toggleStartStop { {id ""} {enginename ""} } {
    if {[::enginewin::stop $id]} {
        return $id
    }
    set pgnviewer 0
    if {[info exists ::enginewin::pgnviewer($id)]} {
        set pgnviewer $::enginewin::pgnviewer($id)
    }
    return [::enginewin::start $id $enginename $pgnviewer]
}

# Whether the connection id belongs to someone other than an engine window. The
# review pass runs on a connection of its own (tools/review_driver.tcl), and
# ::engine::connect closes any connection that already holds the id it is given,
# so a window must not be opened on it.
proc ::enginewin::idReserved {id} {
    if {[llength [info commands ::reviewdriver::reservedId]]} {
        return [::reviewdriver::reservedId $id]
    }
    return 0
}

proc ::enginewin::Open { {id ""} {enginename ""} {pgnviewer 0} } {
    if {$id == ""} {
        set id 1
        if { $pgnviewer } {
            while {[info exists ::enginewin::pgnviewer($id)] || [::enginewin::idReserved $id]} {
                incr id
            }
        } else {
            while {[winfo exists .engineWin$id] || [::enginewin::idReserved $id]} {
                incr id
            }
        }
    }
    if { $pgnviewer } {
        set w .pv$pgnviewer.engineWin$id
        ttk::frame $w
    } else {
        set w .engineWin$id
        if {! [::win::createWindow $w ""]} {
            ::win::makeVisible $w
            return
        }
    }
    set ::enginewin::pgnviewer($id) $pgnviewer
    set ::enginewin::w($id) $w
    set ::enginewin::playOn($id) 0
    set ::enginewin::playArmed($id) 0
    set ::enginewin::playPos($id) ""
    set ::enginewin::playAfter($id) ""
    set ::enginewin::playOwn($id) 0
    set ::enginewin::playBest($id) ""
    set ::enginewin::playSeenDepth($id) 0
    set ::enginewin::playStartedEngine($id) 0
    if {![info exists ::enginewin::playLimits($id)]} {
        set ::enginewin::playLimits($id) [dict create time 4000 depth 0]
    }

    ::options.store ::enginewin_lastengine($id) ""
    ::options.store ::enginewin_autorun($id) {{movetime 50}}
    ::options.store ::enginewin_chartH($id) 160
    ::options.store ::enginewin_storedEvalH($id) 140

    # The main windows is divided in three parts:
    # - at the top $w.header_info which shows time, nps, etc...
    # - at the bottom the buttons bar
    # - in the middle $w.main which is further divided in parts:
    #   - $w.debug where all the engine's i/o is shown (can be hidden)
    #   - $w.display where the pv lines are shown
    #   - $w.chart where the evaluation chart is shown
    #   - right: $w.config with all the engine options (can be hidden)

    ttk::frame $w.header_info
    ttk_text $w.header_info.text -style Toolbutton -wrap word -height 1 -pady 2
    autoscrollBars y $w.header_info $w.header_info.text

    ttk::frame $w.main

    ttk::frame $w.config
    ttk::frame $w.config.btn
    ::enginecfg::createConfigButtons $id $w.config.btn
    bind $w.config.btn <<EngineCfgConnect>> "::enginewin::connectEngine {*}%d"
    ttk::frame $w.config.options
    ::enginecfg::createConfigOptions $id $w.config.options
    bind $w.config.options <<EngineCfgConnect>> "::enginewin::connectEngine {*}%d"
    bind $w.config.options <<EngineCfgLayout>> "::enginewin::changeDisplayLayout {*}%d"
    grid columnconfigure $w.config 0 -weight 1
    grid rowconfigure $w.config 1 -weight 1
    grid $w.config.btn
    grid $w.config.options -sticky news

    ttk::panedwindow $w.pane -orient vertical
    ttk::frame $w.stored_eval
    ::enginewin::createStoredEvalFrame $id $w.stored_eval
    $w.pane add $w.stored_eval -weight 1
    ttk::frame $w.debug
    ttk_text $w.debug.lines -state disabled
    autoscrollBars y $w.debug $w.debug.lines
    ttk::frame $w.display
    ::enginewin::createDisplayFrame $id $w.display
    $w.pane add $w.display -weight 2
    ttk::frame $w.chart
    ttk_canvas $w.chart.canvas -highlightthickness 0
    ::chart::init $w.chart.canvas {FONT font_Regular}
    grid $w.chart.canvas -sticky news
    grid rowconfigure $w.chart 0 -weight 1
    grid columnconfigure $w.chart 0 -weight 1
    $w.pane add $w.chart -weight 0
    bind $w.pane <Map>  [list apply {{id w} {
        update idletasks
        set npanes [llength [$w.pane panes]]
        set chartSash [expr {$npanes - 2}]
        $w.pane sashpos $chartSash \
            [expr {[winfo height $w.pane] - $::enginewin_chartH($id)}]
        set storedIdx [lsearch -exact [$w.pane panes] $w.stored_eval]
        $w.pane sashpos $storedIdx $::enginewin_storedEvalH($id)
    }} $id $w]
    bind $w.pane <ButtonRelease-1> [list apply {{id w} {
        set npanes [llength [$w.pane panes]]
        set n_sash [expr {$npanes - 2}]
        set ::enginewin_chartH($id) [expr {[winfo height $w.pane] - [$w.pane sashpos $n_sash]}]
        set storedIdx [lsearch -exact [$w.pane panes] $w.stored_eval]
        set ::enginewin_storedEvalH($id) [$w.pane sashpos $storedIdx]
    }} $id $w]

    grid $w.pane -row 0 -column 0 -in $w.main -sticky news
    grid $w.config -row 0 -column 1 -in $w.main -sticky news -padx {10 0}
    grid rowconfigure $w.main 0 -weight 1
    grid columnconfigure $w.main 0 -weight 1000
    grid columnconfigure $w.main 1 -weight 1

    ttk::frame $w.btn
    ::enginewin::createButtonsBar $id $w.btn $w.display

    grid $w.header_info -sticky news
    grid $w.main -sticky news
    grid $w.btn -sticky news
    grid rowconfigure $w 0 -weight 0
    grid rowconfigure $w 1 -weight 1
    grid rowconfigure $w 2 -weight 0
    grid columnconfigure $w 0 -weight 1

    bind $w <<NotifyNewGame>> "::enginewin::onNewGame $id"

    # Play the engine's best move with the spacebar (Lichess-style shortcut).
    # A custom bind tag is used because $w is a plain frame that can be docked
    # inside a notebook, in which case a binding on $w would not reach the
    # widgets inside the window.
    set ::enginewin::spaceTag($id) "EnginewinSpace$id"
    # Tk matches <space> for Ctrl+Space too, which opens Quick Find.
    bind $::enginewin::spaceTag($id) <Control-space> { excludeTextWidget %W; ::quickfind::ui::open; break }
    bind $::enginewin::spaceTag($id) <space> \
        "if {\[::enginewin::spaceKey $id %W\]} { break }"
    ::addBindtagToTree $w $::enginewin::spaceTag($id)

    # Ctrl+Shift+A writes the score graph and its annotations into the game
    # (see tools/rapid_annotate.tcl). Same custom-tag technique as <space>, so
    # the key works from any widget of the window, docked or not.
    # Shift is named explicitly: <Control-A> also matches Ctrl+A with Caps Lock
    # on. A docked window also reaches the main-window binding through the "."
    # bind tag, so the unconditional break stops the key being handled twice
    # (two message boxes) when commit has nothing to do.
    set ::enginewin::rapidTag($id) "EnginewinRapid$id"
    bind $::enginewin::rapidTag($id) <Control-Shift-A> \
        { excludeTextWidget %W ; ::rapid_annotate::commit ; break }
    ::addBindtagToTree $w $::enginewin::rapidTag($id)

    # The engine should be closed before the debug .text is destroyed
    bind $w.config <Destroy> [list apply {{id w} {
        catch { ::enginewin::playStop $id }
        if {![info exists ::enginewin::engState($id)]} { return }
        # A review pass on its own connection would otherwise be left searching
        # a game nothing shows any more - and ::reviewdriver::busy would keep
        # every other window from starting one. A watcher (the EPD pass) is told
        # first and released: closing the window it drives ends the pass.
        catch { ::enginewin::reviewCancel $id }
        catch { ::enginewin::rapidProgressEnd $id }
        catch { ::enginewin::watcherGone $id }
        catch { ::enginewin::unwatch $id }
        ::stored_eval::cancelQuery $id
        ::stored_eval::clear $id
        unset ::enginewin::engState($id)
        ::engine::close $id
        array unset ::enginewin::m_ *,$id
        array unset ::enginewin::pv_ *,$id
        catch { unset ::enginecfg::engConfig_$id }
        catch { unset ::enginewin::spaceTag($id) }
        catch { unset ::enginewin::rapidTag($id) }
        unset ::enginewin::pgnviewer($id)
        ::notify::EngineBestMove $id {} {} {}
    }} $id $w]

    set ::enginewin::engState($id) {}
    set ::enginewin::m_(afterId,$id) {}
    set ::enginewin::m_(pvlines,$id) {}
    set ::enginewin::m_(position,$id) ""
    set ::enginewin::m_(posPly,$id) ""
    set ::enginewin::m_(mainLine,$id) ""
    set ::enginewin::m_(newgame,$id) true
    set ::enginewin::m_(startTime,$id) [clock milliseconds]
    set ::enginewin::m_(currentFen,$id) ""
    set ::enginewin::m_(currentPVs,$id) {}
    set ::enginewin::m_(currentDepth,$id) 0

    if {$enginename eq ""} {
        # The shortcut's assigned preset wins over the last engine used in the
        # slot: that is the point of the assignment. Only the two top-level
        # windows take part - an embedded PGN viewer's id is not a slot.
        if {$pgnviewer == 0} {
            set enginename [::enginecfg::windowEngine $id $::enginewin_lastengine($id)]
        } else {
            set enginename $::enginewin_lastengine($id)
        }
    }
    # A slot that has never been used (or whose last engine was renamed or
    # deleted) has no remembered engine. Start the most recently used
    # configured engine instead of opening an empty engine window; if none are
    # configured, leave the config pane visible so the user can add one.
    if {$enginename eq "" || [::enginecfg::get $enginename] eq ""} {
        set enginename [lindex [::enginecfg::names] 0]
    }
    catch { ::enginewin::connectEngine $id $enginename }
    if {$enginename ne ""} {
        ::enginewin::toggleConfigPane $id hide
    }
    return $id
}

# Creates $w.display, where the pv lines sent by the engine will be shown.
proc ::enginewin::createDisplayFrame {id display} {
    set pv_lines $display.pv_lines
    ttk_text $pv_lines -exportselection true -padx 4 -state disabled
    autoscrollBars both $display $pv_lines

    set tab [font measure font_Regular -displayof $display "xxxxxxx"]
    $pv_lines configure -tabs [list [expr {$tab * 2}] right [expr {int($tab * 2.2)}]]
    $pv_lines tag configure lmargin -lmargin2 [expr {$tab * 3}]
    $pv_lines tag configure markmove -underline 1
    # A MultiPV run keeps one block per depth: the best line of each block is
    # blue, the other lines the widget's normal colour, and a dashed rule
    # separates the blocks. The colours are the retired Analysis window's, so a
    # display carried over from it reads the same.
    $pv_lines tag configure blue -foreground DodgerBlue3
    $pv_lines tag configure gray -foreground gray
    $pv_lines tag bind moves <ButtonRelease-1> {
        if {[%W tag ranges sel] eq ""} {
            ::enginewin::exportMoves %W @%x,%y
        }
    }
    $pv_lines tag bind moves <Motion> [list apply {{id} {
        set old_markmove [%W tag nextrange markmove 1.0]
        if {[%W tag ranges sel] ne ""} {
            destroy .enginewinBoard
            if {$old_markmove ne ""} { %W tag remove markmove {*}$old_markmove }
            return
        }
        # TODO:
        # Using wordstart and wordend would be a lot more efficient.
        # However they do not consider the [+.-] chars as part of the word.
        # set movestart [%W index "@%x,%y wordstart"]
        # %W tag add markmove $movestart "$movestart wordend"
        set movestart "[%W search -backwards -regexp {\s} "@%x,%y"] +1chars"
        # Limit the forward search to the current line: when the pv is the last
        # text on the line (e.g. the engine sent no node count or WDL info) there
        # is no trailing space and an unbounded search would wrap onto the next
        # line, highlighting the depth/score/first move of the following line.
        set moveend [%W search " " $movestart "$movestart lineend"]
        if {$moveend eq ""} { set moveend [%W index "$movestart lineend"] }
        set new_markmove [list [%W index $movestart] $moveend]
        if {$new_markmove eq $old_markmove} { return }

        if {$old_markmove ne ""} { %W tag remove markmove {*}$old_markmove }
        %W tag add markmove {*}$new_markmove
        after cancel $::enginewin::m_(afterId,$id)
        set ::enginewin::m_(afterId,$id) [after 10 [list apply {{id w} {
            # An exception will be thrown if the engine sent an illegal pv,
            # the tag was removed, the text widget is destroyed or not visible
            if {[catch {
                lassign [$w tag nextrange markmove 1.0] index
                set moves [::enginewin::getMoves $w $index]
                set pos [sc_pos board $::enginewin::m_(position,$id) $moves]
                lassign [$w bbox $index] x y width height
                set x [expr {$x + [winfo rootx $w] + $width}]
                incr y [winfo rooty $w]
                ::board::popup .enginewinBoard $pos $x $y $height
                ::board::flip .enginewinBoard.bd [main_isFlipped]
            }]} {
                destroy .enginewinBoard
            }
        }} $id %W]]
    }} $id]
    $pv_lines tag bind moves <Any-Leave> {
        %W tag remove markmove 1.0 end
        destroy .enginewinBoard
    }
    # Right-click anywhere in the pane: the lines go into the move's comment.
    # On macOS (aqua) the right button is button 2.
    set rightButton [expr {[tk windowingsystem] eq "aqua" ? 2 : 3}]
    bind $pv_lines <ButtonRelease-$rightButton> \
        [list ::enginewin::copyLinesToComment $id %W]
}

# Creates $w.stored_eval, where stored evaluation results are shown.
proc ::enginewin::createStoredEvalFrame {id frame} {
    # $frame is already created (e.g., .engineWin1.stored_eval)
    # We just need to populate it with widgets
    
    ttk::label $frame.title -text "Stored Evaluations" -font font_Bold
    
    text $frame.text -exportselection true -padx 4 -state disabled -height 12 -wrap word
    $frame.text tag configure header -font font_Bold
    $frame.text tag configure pvnum -font font_Bold
    $frame.text tag configure score -font font_Bold \
        -foreground [::themeScoreColor [$frame.text cget -background]]
    $frame.text tag configure moves -font font_Regular
    autoscrollBars y $frame $frame.text
    
    grid $frame.title -sticky ew
    grid $frame.text -sticky news
    grid rowconfigure $frame 1 -weight 1
    grid columnconfigure $frame 0 -weight 1
}

# Update the stored eval display for the current board position.
proc ::enginewin::updateStoredEvalDisplay {id} {
    set w .engineWin$id
    if { [info exists ::enginewin::pgnviewer($id)] && $::enginewin::pgnviewer($id) } {
        set w .pv$::enginewin::pgnviewer($id).engineWin$id
    }
    if {![winfo exists $w.stored_eval]} { return }
    
    set fen [sc_pos fen]
    set fenKey [::stored_eval::fenKey $fen]
    set storedData [::stored_eval::get $id $fenKey]
    
    $w.stored_eval.text configure -state normal
    $w.stored_eval.text delete 1.0 end
    
    if {$storedData ne ""} {
        # Nothing to ask for here, and a request still waiting out the debounce
        # belongs to a position the reader has left: stepping from an unstored
        # position onto a stored one never reaches the query branch below, so
        # this is the only place that can drop it.
        ::stored_eval::cancelPending $id
        lassign $storedData depth source pvlines
        if {[llength $pvlines] > 0} {
            lassign [lindex $pvlines 0] multipv score score_type pv_uci
            set scoreStr $score
            if {$score_type eq "mate"} {
                set scoreStr [expr {$score >= 0 ? "+M$score" : "-M[expr {abs($score)}]"}]
            } else {
                set scoreStr [format "%+.2f" [expr {$score / 100.0}]]
            }
            # Update the evaluation bar with the best stored line.
            # Only the bar: the arrows belong to the engine and must survive
            # this refresh (the engine may already have stopped searching).
            ::updateMainEvalBarOnly $id $scoreStr
        }

        set formatted [::stored_eval::formatForDisplay $storedData $fen]
        foreach item $formatted {
            lassign $item tag text
            $w.stored_eval.text insert end $text $tag
        }
    } else {
        # No stored data - query Lichess
        $w.stored_eval.text insert end "Querying Lichess..." header
        # Clear only the evaluation bar while waiting for Lichess/Engine.
        # Do not touch the engine's best-move arrows.
        ::updateMainEvalBarOnly $id ""
        ::stored_eval::queryLichessAsync $id $fen ::enginewin::onLichessResult
    }
    
    $w.stored_eval.text configure -state disabled
}

# Callback when a Lichess cloud eval query completes.
proc ::enginewin::onLichessResult {id fen result} {
    if {$result ne ""} {
        lassign $result depth pvlines
        set fenKey [::stored_eval::fenKey $fen]
        ::stored_eval::store $id $fenKey $depth "lichess" $pvlines
        # Refresh the display only if the board is still on the queried
        # position. A late reply for an earlier position must not restart
        # (or clear) the query for the current one.
        if {[::stored_eval::fenKey [sc_pos fen]] eq $fenKey} {
            ::enginewin::updateStoredEvalDisplay $id
        }
    }
}

# ::enginewin::Style
#   The autorun button's marker style, written once per theme: on load and
#   again on a theme change, guarded on the theme already written so a window
#   open never reconfigures it. Configuring a style while windows are on screen
#   makes ttk invalidate every widget and repaint the app.
proc ::enginewin::Style {} {
    set theme ""
    catch { set theme [ttk::style theme use] }
    if {[info exists ::enginewin::styled_] && $::enginewin::styled_ eq $theme} {
        return
    }
    ttk::style map EnginewinAuto.Toolbutton -foreground {user1 #FF5E0E}
    set ::enginewin::styled_ $theme
}

# Creates the buttons bar
proc ::enginewin::createButtonsBar {id btn display} {
    ttk::button $btn.startStop -image [list ::icon::tb_eng_on pressed ::icon::tb_eng_off user1 ::icon::tb_eng_off] \
        -style Toolbutton -command "::enginewin::toggleStartStop $id"
    #TODO: change the tooltip to "Start/stop engine"
    ::utils::tooltip::Set $btn.startStop [tr StartEngine]

    ttk::button $btn.lock -image ::icon::tb_eng_lock -style Toolbutton -command [list apply {{id} {
        if {[::enginewin::stateLocked $id]} {
            ::enginewin::changeState $id follow.*
            ::enginewin::onPosChanged $id
        } elseif {[::enginewin::stateFollow $id]} {
            ::enginewin::changeState $id locked.*
        }
    }} $id]
    ::utils::tooltip::Set $btn.lock [tr LockEngine]

    set pv_lines $display.pv_lines
    ttk::button $btn.addbestmove -image ::icon::tb_eng_addbestmove -style Toolbutton \
        -command [list ::enginewin::exportCurrentMove $pv_lines]
    ::utils::tooltip::Set $btn.addbestmove [tr AddMove]
    ttk::button $btn.addlines -image ::icon::tb_eng_addlines -style Toolbutton \
        -command [list ::enginewin::exportLines $id $pv_lines]
    ::utils::tooltip::Set $btn.addlines [tr AddAllVariations]

    # Plays the rest of the game out with the engines chosen in its dialog. The
    # pass runs on its own connections, so it never takes this window's engine.
    ttk::button $btn.finish -image ::icon::tb_finish_off -style Toolbutton \
        -command [list ::enginewin::finishGame $id]
    ::utils::tooltip::Set $btn.finish [tr FinishGame]

    # Play from here: the engine answers the reader's moves with the limits the
    # button asks for. It is the window's own engine, so there is no engine
    # chooser here; the toolbar's Config still changes that engine.
    ttk::button $btn.playfromhere -image ::icon::tb_training -style Toolbutton \
        -command [list ::enginewin::playToggle $id]
    ::utils::tooltip::Set $btn.playfromhere [tr PlayFromHere]
    if {[info exists ::enginewin::pgnviewer($id)] && $::enginewin::pgnviewer($id)} {
        $btn.finish configure -state disabled
        $btn.playfromhere configure -state disabled
    }

    ttk::spinbox $btn.multipv -increment 1 -width 4 -state disabled \
        -validate key -validatecommand [list ::validate::integer %P 0] \
        -command "after idle \[bind $btn.multipv <FocusOut>\]"
    bind $btn.multipv <Return> { {*}[bind %W <FocusOut>] }
    bind $btn.multipv <FocusOut> "::enginewin::changeOption $id multipv $btn.multipv"
    ::utils::tooltip::Set $btn.multipv [tr Lines]

    menu $btn.menus
    ttk::menubutton $btn.overflow -text "..." -style Toolbutton \
        -direction above -menu $btn.menus

    menu $btn.menus.threads
    foreach {threads_value} {1 2 4 6 8 12 16 32 64} {
        $btn.menus.threads add command -label "$threads_value CPU" -command \
            "::enginewin::changeOption $id threads $threads_value"
    }
    #TODO: change keyboard focus to the threads widget
    $btn.menus.threads add command -label "..." -command \
        "::enginewin::toggleConfigPane $id threads"
    ttk::menubutton $btn.threads -text "1 CPU" -state disabled \
        -style Toolbutton -direction above -menu $btn.menus.threads

    menu $btn.menus.hash
    foreach {hash_value} {16 64 256 1024 2048 4096 8192} {
        $btn.menus.hash add command -label "$hash_value MB" -command \
            "::enginewin::changeOption $id hash $hash_value"
    }
    $btn.menus.hash add command -label "..." -command \
        "::enginewin::toggleConfigPane $id hash"
    ttk::menubutton $btn.hash -text "?? MB" -state disabled \
        -style Toolbutton -direction above -menu $btn.menus.hash

    ttk::label $btn.depth_label -text "[tr Depth]:" -style Toolbutton
    ttk::entry $btn.depth -textvariable ::enginewin::depth($id) -width 6 -justify right \
        -validate key -validatecommand {expr {[string is integer %P] || [string length %P] == 0}}
    bind $btn.depth <Return> "::enginewin::applyLimits $id"
    bind $btn.depth <FocusOut> "::enginewin::applyLimits $id"
    ::utils::tooltip::Set $btn.depth "Search depth limit (leave empty for unlimited)"

    ttk::label $btn.movetime_label -text "[tr TimeMs]:" -style Toolbutton
    ttk::entry $btn.movetime -textvariable ::enginewin::movetime($id) -width 8 -justify right \
        -validate key -validatecommand {expr {[string is integer %P] || [string length %P] == 0}}
    bind $btn.movetime <Return> "::enginewin::applyLimits $id"
    bind $btn.movetime <FocusOut> "::enginewin::applyLimits $id"
    ::utils::tooltip::Set $btn.movetime "Move time limit in milliseconds (leave empty for unlimited)"

    menu $btn.menus.autorun
    $btn.menus.autorun add radiobutton -label "Off" -value {{}} -variable ::enginewin_autorun($id)
    foreach {ms} {10 25 50 100 250 500 1000} {
        $btn.menus.autorun add radiobutton -variable ::enginewin_autorun($id) \
            -label "$ms ms" -value [list [list movetime $ms]]
    }
    catch { ::enginewin::Style }
    ttk::menubutton $btn.autorun -text "\u601D" \
        -style EnginewinAuto.Toolbutton -direction above -menu $btn.menus.autorun

    ttk::button $btn.config -image ::icon::tb_eng_config -style Toolbutton \
        -command "::enginewin::toggleConfigPane $id"
    $btn.config state pressed

    ttk::button $btn.gamereview -image ::icon::tb_review_game -style Toolbutton \
        -command [list ::enginewin::reviewGame $id]
    ::utils::tooltip::Set $btn.gamereview [::reviewui::label ReviewGameButtonTooltip]

    ttk::button $btn.movecomment -image ::icon::tb_review_move -style Toolbutton \
        -command [list ::enginewin::reviewMove $id]
    ::utils::tooltip::Set $btn.movecomment [::reviewui::label ReviewMoveButtonTooltip]

    # What's the Threat? is a later slice: the button exists only when its
    # command does. The icon is already in img/buttons for the day it lands.
    # An embedded PGN viewer shows a game the main board does not hold, and the
    # probe reads the main board's position: no button there.
    if {[llength [info commands ::enginewin::threat]]} {
        if {![info exists ::enginewin::pgnviewer($id)] || !$::enginewin::pgnviewer($id)} {
            ttk::button $btn.threat -image ::icon::tb_review_threat -style Toolbutton \
                -command [list ::enginewin::threat $id]
            ::utils::tooltip::Set $btn.threat [::reviewui::label ToolsWhatThreatTooltip]
        }
    }

    ttk::button $btn.reviewsettings -image ::icon::tb_review_settings -style Toolbutton \
        -command [list ::enginewin::reviewSettings $id]
    ::utils::tooltip::Set $btn.reviewsettings [::reviewui::label ReviewSettingsTooltip]

    # Live only while a pass runs: a pass has its own engine connection and the
    # only thing the user can do with it is stop it. reviewRefresh hides the
    # icon when there is no pass, so it costs no width when idle.
    ttk::button $btn.reviewcancel -image ::icon::tb_review_stop -style Toolbutton \
        -command [list ::enginewin::reviewCancel $id]
    ::utils::tooltip::Set $btn.reviewcancel [tr Cancel]
    set ::enginewin::reviewstatus($id) ""
    ttk::label $btn.reviewstatus -textvariable ::enginewin::reviewstatus($id) \
        -anchor w
    # The way to the progress pane: the status line is the review control that
    # says a run is going, so it is the one that opens the pane onto it. No new
    # toolbar icon.
    catch {
        ::utils::tooltip::Set $btn.reviewstatus [::reviewui::label ReviewProgressTitle]
        bind $btn.reviewstatus <Button-1> \
            [list ::reviewprogress::ui::open]
    }

    set reviewButtons [list $btn.gamereview $btn.movecomment]
    if {[winfo exists $btn.threat]} { lappend reviewButtons $btn.threat }
    lappend reviewButtons $btn.reviewsettings $btn.reviewcancel $btn.reviewstatus
    # A visible divider, not weighted space: the review controls and the engine
    # Config button are different jobs, and without it the two settings icons
    # sit flush.
    ttk::separator $btn.reviewgap -orient vertical
    lappend reviewButtons $btn.reviewgap

    grid $btn.startStop $btn.lock $btn.addbestmove $btn.addlines $btn.finish \
         $btn.playfromhere $btn.multipv $btn.depth_label $btn.depth \
         $btn.movetime_label $btn.movetime $btn.autorun $btn.threads $btn.hash \
         $btn.overflow x {*}$reviewButtons $btn.config -sticky ew
    grid configure $btn.reviewgap -padx 9 -sticky ns
    grid columnconfigure $btn 14 -weight 1
    grid remove $btn.overflow

    set collapsible [dict create autorun "Autoscan" threads "CPUs" hash "Hash"]
    bind $btn <Configure> [list ::collapseMenubuttons %W overflow $collapsible]
    ::enginewin::reviewRefresh $id
}

########################################################################
### Game Review and Move Comment
###
### Two buttons over one engine pass. The pass (::reviewdriver) runs on its own
### connection, so neither button disturbs the analysis the user is watching.
### ::reviewdriver::run is the whole of it: it snapshots the main line, searches
### the positions, turns the replies into verdicts and writes them into the game
### with ::review::writeMove - labels, [%eval] and variations - and puts the board
### back where the reader left it. This window decides nothing about that; it asks
### ::reviewui::runCall what to call, calls it, and shows ::reviewdriver::status.
###
### Everything decided here is decided in tcl/tools/review_ui.tcl, where a tclsh
### test can reach it. The glue below is guarded: no widget, no engine, no
### driver, no pass - and no error in the middle of a game.
########################################################################

array set ::enginewin::reviewstatus {}
array set ::enginewin::reviewsetting {}
# The window that started the pass in flight. One run exists at a time (the
# driver refuses a second), so the Cancel button and the status line belong to
# whoever started it, and to no other engine window.
set ::enginewin::reviewowner ""

# The toplevel of this engine's window: an embedded PGN viewer's engine window
# lives under the viewer, not at .engineWin.
proc ::enginewin::reviewWindow {id} {
    if {[info exists ::enginewin::pgnviewer($id)] && $::enginewin::pgnviewer($id)} {
        return .pv$::enginewin::pgnviewer($id).engineWin$id
    }
    return .engineWin$id
}

# The pass state this window is in, as ::reviewui::buttons wants it: "" unless
# this window started the run that is in flight.
proc ::enginewin::reviewPass {id} {
    variable reviewowner
    if {$reviewowner ne $id} { return "" }
    if {[llength [info commands ::reviewdriver::status]] == 0} { return "" }
    set state ""
    catch { set state [dict get [::reviewdriver::status] state] }
    if {$state eq "searching" || $state eq "writing"} { return $state }
    return ""
}


# The facts ::reviewui::buttons needs, read from the window and the board.
proc ::enginewin::reviewState {id} {
    set state [dict create game 0 engine "" pass "" move ""]
    # An embedded PGN viewer shows a game the main board does not hold, and the
    # review reads the board's game: not offered there rather than reviewing
    # something the window is not showing.
    if {[info exists ::enginewin::pgnviewer($id)] && $::enginewin::pgnviewer($id)} {
        return $state
    }
    # The engine this window analyses with. Its preset is where Threads, Hash and
    # MultiPV come from (::review::effective reads them from there), so the pass
    # is configured from the same one the window shows.
    set name ""
    catch { set name $::enginewin_lastengine($id) }
    if {$name ne ""} { dict set state engine $name }
    dict set state pass [::enginewin::reviewPass $id]
    if {[catch { set map [::review::mainLineMap [sc_game UCI_mainLine]] }]} {
        return $state
    }
    dict set state game [dict get $map plies]
    # Move Comment labels the move the reader is on - the one that produced this
    # position - so the start of the line has nothing to offer while the last
    # move does. On the main line that move is a ply of `map`. Inside a
    # variation the map's indexes are the line's, not the game's, but "is there a
    # move here" is still an O(1) question: the board's own previous move names
    # it. No map is built on a button refresh (D10) - the press builds it.
    set level 0
    if {[llength [info commands sc_var]]} {
        catch { set level [sc_var level] }
        if {$level > 0} {
            # ::review::nodeMove is the map's own definition of a node's move: ""
            # at the start of a line and at a null move (0000), the two nodes a
            # comment has nothing to label.
            set prev ""
            catch { set prev [::review::nodeMove] }
            if {$prev ne ""} { dict set state move $prev }
        } elseif {![catch { set here [sc_pos location] }]} {
            catch {
                set ply [::reviewui::moveCommentPly $map $here]
                if {$ply ne ""} {
                    dict set state move [::review::playedMove $map $ply]
                }
            }
        }
    }
    return $state
}

# Put the bar in the state ::reviewui::buttons says it is in. Never touches the
# status line: the pass owns that.
proc ::enginewin::reviewRefresh {id} {
    set w [::enginewin::reviewWindow $id]
    if {![winfo exists $w.btn.gamereview]} { return }
    set b [::reviewui::buttons [::enginewin::reviewState $id]]
    # -state, not `state`: ttk's state subcommand takes flags (disabled,
    # !disabled), while ::reviewui answers in the widget-state vocabulary.
    catch { $w.btn.gamereview configure -state [dict get $b review] }
    catch { $w.btn.movecomment configure -state [dict get $b movecomment] }
    catch { $w.btn.reviewcancel configure -state [dict get $b cancel] }
    # The stop icon is only there while a pass is: an idle disabled button would
    # be width the toolbar does not need.
    if {[winfo exists $w.btn.reviewcancel]} {
        if {[dict get $b cancel] eq "normal"} {
            grid $w.btn.reviewcancel
        } else {
            grid remove $w.btn.reviewcancel
        }
    }
}

# The book Game Review reads: the one loaded in the Book window's first slot,
# else the book configured as #1. "" when there is neither.
proc ::enginewin::reviewBook {} {
    set name ""
    if {[info exists ::book::currentBook1] && $::book::currentBook1 ne ""} {
        set name $::book::currentBook1
    } elseif {[info exists ::book::lastBook1]} {
        set name $::book::lastBook1
    }
    if {$name eq ""} { return "" }
    set dir ""
    catch { set dir $::scidBooksDir }
    if {$dir ne "" && [file dirname $name] eq "."} {
        set name [file join $dir $name]
    }
    return $name
}

# The state ::reviewui::runCall decides from: the open game's own line, the preset
# this window analyses with, and what this build's driver offers.
#
# `plies` is the moves to judge ("" for the whole planned line) and `depth` the
# depth to search ("" to let the pass take the review's own).
#
# `line` is a ::review::currentLineMap a caller has already built for the press.
# An empty one is built here; a caller that has one (Move Comment, which needs
# the map's cursorIndex as well) hands it in, so the press never walks the board
# twice for one answer.
#
# The line is the one the reader is looking at. On the main line that is the game,
# and this is the state it always was (D1). Inside a variation it is the line the
# cursor stands on: ::review::currentLineMap, built here, once, and carried in the
# state as `line`, so the press decides the line and the driver is handed what was
# decided rather than reading the board for a map of its own.
proc ::enginewin::reviewRunState {id {plies ""} {depth ""} {source review} {line ""}} {
    set state [dict create game 0 engine "" driver 0 bookEnd 0 plies $plies depth $depth \
        progress [list ::enginewin::reviewProgress $id] notify 1]
    if {[llength [info commands ::reviewdriver::run]]} { dict set state driver 1 }
    set name ""
    catch { set name $::enginewin_lastengine($id) }
    if {$name ne ""} {
        # The engine options panel edits the LIVE config; ::engines(list) is
        # written only when the frame is destroyed (::enginecfg::autoSaveConfig).
        # A switch or option the reader has just changed must be the one this
        # pass reads, so the live config wins when the window has one for this
        # engine; the saved preset is the fallback when it does not.
        set engine ""
        catch { set engine [set ::enginecfg::engConfig_$id] }
        if {$engine eq "" || [lindex $engine 0] ne $name} {
            set engine ""
            catch { set engine [::enginecfg::get $name] }
        }
        if {$engine ne ""} { dict set state engine $engine }
        # The header's fields, composed here while the window still knows which
        # engine it is pointed at. The driver turns them into the one string the
        # popup draws, so a header can never name an engine the reader has since
        # switched the window to.
        dict set state header [dict create source $source engine $name \
            origin [list enginewin [string trimleft $id .engineWin]] \
            cancel ::reviewdriver::cancel]
    }
    # A cursor inside a variation is reviewing that variation, not the game. One
    # map, built once: `game` is the line's plies, so it is both the run's size and
    # the guard `::reviewui::runCall` reads (no game, no press).
    set level 0
    catch { set level [sc_var level] }
    if {$level > 0} {
        if {$line eq "" && [catch { set line [::review::currentLineMap] } why]} {
            # A line that cannot be built is a refusal in the map's own words; no
            # game is claimed for it, and ::reviewui::runCall answers it as its
            # reason, which the window shows through the existing ReviewFailed
            # string.
            return [dict set state refusal $why]
        }
        dict set state game [dict get $line plies]
        dict set state line $line
        # The book is a main-line concept: a variation starts at its branch point,
        # and a prefix node already labelled [Book] is skipped by the judged set
        # (D7). Forcing 0 here also keeps ::review::bookEnd - a walk of the main
        # line - out of the press entirely.
        dict set state bookEnd 0
        return $state
    }
    catch {
        dict set state game [dict get [::review::mainLineMap [sc_game UCI_mainLine]] plies]
    }
    # Game Review leaves the opening to the book: the moves up to the book end
    # are written as [Book], not judged. Move Comment names the move it wants,
    # so it asks for nothing here.
    if {![llength $plies]} {
        set skip 1
        catch { set skip [::review::get skip_book] }
        if {$skip} {
            set book [::enginewin::reviewBook]
            if {$book ne ""} {
                set end 0
                # allBook 1: a game that stays in the book is all book, and
                # every move of it is labelled rather than judged.
                catch { set end [::review::bookEnd $book 5 1] }
                if {$end > 0} { dict set state bookEnd $end }
            }
        }
    }
    return $state
}

# Show what the driver's state says, for the window that started the pass.
# Never raises: it is called from a progress callback and from the notification
# that ends the write phase.
proc ::enginewin::reviewStatus {id} {
    variable reviewowner
    if {$reviewowner ne $id} { return }
    if {[llength [info commands ::reviewdriver::status]] == 0} { return }
    set text ""
    catch { set text [::reviewui::statusText [::reviewdriver::status]] }
    if {![info exists ::enginewin::reviewstatus($id)]} {
        set ::enginewin::reviewstatus($id) ""
    }
    set ::enginewin::reviewstatus($id) $text
    # A run that is over hands the window back: another press must be able to
    # start one, and another window may start its own.
    if {[::enginewin::reviewPass $id] eq ""} { set reviewowner "" }
}

# Start the run the decision names. "" when nothing started, which is not an
# error: the status line has already said why.
proc ::enginewin::reviewStart {id state} {
    variable reviewowner
    set w [::enginewin::reviewWindow $id]
    if {![winfo exists $w.btn.gamereview]} { return "" }
    # A review writes the game; a Play-from-here session must let go first.
    ::enginewin::playStop $id
    set call [::reviewui::runCall $state]
    if {[dict get $call entry] eq ""} {
        set ::enginewin::reviewstatus($id) \
            [::reviewui::failedText [dict get $call reason]]
        ::enginewin::reviewRefresh $id
        return ""
    }
    # The window owns the pass only from the moment it has one: a refused start
    # must not take a run that is already in flight away from the window that
    # started it, and the driver's refusals include exactly that case (a second
    # press while a pass is searching).
    set entry [dict get $call entry]
    set err [catch { $entry {*}[dict get $call args] } why]
    if {$err} {
        set why "the review could not start: $why"
    }
    if {$why ne ""} {
        # ::reviewdriver::run answers a refusal in words instead of raising: no
        # engine, an engine that cannot be opened, a pass already running. The
        # last is another window's run, so nothing here is claimed and nothing
        # there is given up - only the refusing window says why.
        set ::enginewin::reviewstatus($id) [::reviewui::failedText $why]
        ::enginewin::reviewRefresh $id
        return ""
    }
    # The run is in flight and this window started it.
    set reviewowner $id
    # Nothing to search is a run that finished (a book cover, an empty plan):
    # the driver says so, and there is nothing left to show.
    ::enginewin::reviewStatus $id
    # The progress pane is a pane of the app, not a window this one owns: the
    # run publishes into the job and the pane reads it whenever the reader has
    # it open. Starting a run does not create or select a tab: the docked layout
    # is the reader's, and the status line below is the way to the pane.
    ::enginewin::reviewRefresh $id
    return 1
}

# Game Review: the whole main line, from where the plan says to start.
#
# bookEnd is 0: the pass starts at the first move. Asking a book where the game
# leaves it would be a second search before the first, and ::review::startPly
# already knows what to do with the answer once something supplies it.
# Finish Game: play the rest of the game out. The dialog and the pass live in
# tools/finish_game.tcl; while a pass is running the same button cancels it.
proc ::enginewin::finishGame {id} {
    if {[llength [info commands ::finishgame::dialog]] == 0} { return }
    # A play session and a two-engine pass cannot both move the game.
    ::enginewin::playStop $id
    # A PGN viewer's engine has its own game; sc_pos/sc_game are the main
    # board's, so the pass would play into the wrong game.
    if {[info exists ::enginewin::pgnviewer($id)] && $::enginewin::pgnviewer($id)} {
        return
    }
    if {$::finishgame::active} {
        ::finishgame::stop
        return
    }
    ::finishgame::dialog $id
    return
}

# Game Review: the current line - the whole game on the main line, the variation
# the cursor stands on inside one.
#
# The state is the guard: it carries the line's plies (0 when there is no game to
# review) and the map when the reader is in a variation, and ::reviewui::runCall
# refuses a press with nothing to review. Nothing here builds a map of its own.
proc ::enginewin::reviewGame {id} {
    set w [::enginewin::reviewWindow $id]
    if {![winfo exists $w.btn.gamereview]} { return }
    # A review is long enough that its progress belongs on screen without the
    # reader hunting for a menu. Open the pane on a successful start; a refused
    # start (no engine, no game) leaves the layout alone.
    set started [::enginewin::reviewStart $id [::enginewin::reviewRunState $id]]
    if {$started eq 1} { catch { ::reviewprogress::ui::open } }
}

# What's the threat? uses this window's preset, so the answer comes from the
# engine the reader is looking at. With no engine selected, the probe falls back
# to the first configured preset and says what it needs.
proc ::enginewin::threat {id} {
    # The probe asks the board's position. An embedded PGN viewer's game is not
    # on the board, so the button is not built there; this guard also covers a
    # direct call.
    if {[info exists ::enginewin::pgnviewer($id)] && $::enginewin::pgnviewer($id)} {
        return
    }
    set name ""
    catch { set name $::enginewin_lastengine($id) }
    set cfg ""
    if {$name ne ""} { catch { set cfg [::enginecfg::get $name] } }
    ::reviewthreat::ask $cfg
}

# Move Comment: the move the reader is on, and only that move.
#
# Two positions, the one before the move and the one after it, because a verdict
# needs both scores: what the move was worth and what it brought. The depth comes
# from moveCommentDepth - if the window's own analysis has already reached the
# review's depth, comment from that and wait for nothing; otherwise search at the
# review's depth.
#
# Which move that is depends on the line the reader is on (D10). On the main line
# it is a ply of the game's own map, as it always was. Inside a variation it is
# the line's index: the map is built once here, its `cursorIndex` (base + the
# route's depths) is the move that produced this position, and both the map and
# that one index go into the state so the driver reviews the line the reader is
# looking at. `sc_pos location` is never the index: inside a variation it counts
# plies on a line whose map is keyed by something else.
proc ::enginewin::reviewMove {id} {
    set w [::enginewin::reviewWindow $id]
    if {![winfo exists $w.btn.movecomment]} { return }
    set level 0
    if {[llength [info commands sc_var]]} { catch { set level [sc_var level] } }
    set line ""
    if {$level > 0} {
        if {[catch { set line [::review::currentLineMap] }]} { return }
        if {[catch { set ply [dict get $line cursorIndex] }]} { return }
        # The start of the line has nothing to label, exactly as on the main line.
        if {![string is integer -strict $ply] || $ply < 1} { return }
    } else {
        if {[catch { set map [::review::mainLineMap [sc_game UCI_mainLine]] }]} { return }
        if {[catch { set here [sc_pos location] }]} { return }
        set ply [::reviewui::moveCommentPly $map $here]
        if {$ply eq ""} { return }
    }
    # The position BEFORE the commented move: the pass searches it first, and the
    # window's depth map is keyed by it. Writing at `ply` puts the label and
    # [%eval] after the move, and a diagram before it.
    #
    # Inside a variation `from` is a line index, not a main-line ply: a
    # coincident entry in the window's depth map describes another position, so
    # the comment searches at the review's depth instead.
    set from [expr {$ply - 1}]
    # What the window has already reached for that position: the depth map the
    # Autorun pass fills in. A missing entry is "nothing yet".
    set depth_now ""
    if {$level == 0 && [info exists ::enginewin::pv_(depths,$id)]} {
        set depths $::enginewin::pv_(depths,$id)
        if {[dict exists $depths $from]} { set depth_now [dict get $depths $from] }
    }
    # The depth the review would search at, which is the preset's own floor when
    # that is deeper than the setting: a comment has to agree with a review, or
    # the same move gets two verdicts at two depths.
    set target ""
    set name ""
    catch { set name $::enginewin_lastengine($id) }
    if {$name ne ""} {
        catch { set target [dict get [::review::effective [::enginecfg::get $name]] depth] }
    }
    set plan [::reviewui::moveCommentDepth $depth_now $target]
    ::enginewin::reviewStart $id [::enginewin::reviewRunState $id \
        [list $ply] [dict get $plan depth] movecomment $line]
}

# Cancel: the pass stops where it is, and the write phase never runs - the driver
# writes only once the whole search has finished - so nothing is written.
#
# Only the window that started the pass stops it: an engine window closing is not
# a reason to throw away a review another window is running.
proc ::enginewin::reviewCancel {id} {
    variable reviewowner
    # Only the window that started the pass may stop it. A run started outside
    # the window - annotate mode calls the same driver - belongs to no window,
    # and closing one must not cancel it.
    if {$reviewowner ne $id} { return }
    catch { ::reviewdriver::cancel }
    set reviewowner ""
    if {[info exists ::enginewin::reviewstatus($id)]} {
        set ::enginewin::reviewstatus($id) ""
    }
    catch { ::enginewin::reviewRefresh $id }
}

# ::enginewin::rapidProgressEnd id
#   Ends this window's Autoscan (rapid annotate) job on the review progress
#   pane: the window is closing, or its engine was stopped, disconnected or
#   replaced, so the pass it was reporting has ended. The pane shows one run
#   for the whole app, and a job nothing will finish stays on it as a run in
#   progress. ::rapid_annotate::progressDone ends only the job this window
#   began; another window's run is left alone.
proc ::enginewin::rapidProgressEnd {id} {
    if {[llength [info commands ::rapid_annotate::progressDone]]} {
        catch { ::rapid_annotate::progressDone $id }
    }
}

# The game changed under the board. A pass reads a snapshot of it, so whatever was
# running is writing into a game that is gone: stop it, whichever window started
# it, and take every window's status line back with it.
proc ::enginewin::reviewStopAll {} {
    variable reviewowner
    # The cursor the pass saved belongs to the game that is going away: restoring
    # it would move the board to that ply in the new game.
    catch { ::reviewdriver::cancel 0 }
    set reviewowner ""
    foreach id [array names ::enginewin::engState] {
        if {[info exists ::enginewin::reviewstatus($id)]} {
            set ::enginewin::reviewstatus($id) ""
        }
        catch { ::enginewin::reviewRefresh $id }
    }
}

# The driver's progress callback: {*}[list ::enginewin::reviewProgress $id] <done>
# <total>. The counts are already in ::reviewdriver::status, so all this does is
# put them on the status line.
proc ::enginewin::reviewProgress {id done total} {
    ::enginewin::reviewStatus $id
    catch { ::enginewin::reviewRefresh $id }
}

# The board changed under every window, which is how a finished review announces
# itself: the driver asks for this notification (-notify 1) once the write phase
# has ended, and the window that started the pass has to be given back.
proc ::enginewin::reviewRefreshAll {} {
    foreach id [array names ::enginewin::engState] {
        catch { ::enginewin::reviewStatus $id }
        catch { ::enginewin::reviewRefresh $id }
    }
}

# The settings dialog: the review rows on a Review tab, the per-label word
# checkboxes on a Labels tab, and the coach's model configuration on a Coach tab.
# One OK/Cancel serves all three.
#
# Threads and Hash are deliberately not here. They belong to the engine preset
# (#382) and are set from the window's own controls; the dialog shows what the
# preset carries, read-only, so the numbers are visible where the review's are.
#
# The window remembers where and at what size it was left, like a window: a
# dialog the reader places once comes back there, clamped to the screen. The
# Coach tab is not a dialog of its own, so the window holds no grab.
proc ::enginewin::reviewSettings {id} {
    # Review Settings edits global Review and Coach values; keep one window
    # across every engine window so two dialogs cannot carry one shared edit.
    if {[info exists ::enginewin::reviewDialog] && $::enginewin::reviewDialog ne "" \
            && [winfo exists $::enginewin::reviewDialog]} {
        raise $::enginewin::reviewDialog
        return $::enginewin::reviewDialog
    }
    set w [::enginewin::reviewWindow $id].reviewSettings
    if {[winfo exists $w]} {
        raise $w
        return $w
    }
    set name ""
    catch { set name $::enginewin_lastengine($id) }
    # What the rows' notes read: the preset this window has open. A window with no
    # engine yet has no preset, and a note then stays empty rather than guessing.
    set ::enginewin::reviewsetcfg($id) {}
    catch { set ::enginewin::reviewsetcfg($id) [::enginecfg::get $name] }
    # The pass's numbers are this preset's, so the dialog's one capping range and
    # its read-only note both read the same ::review::effective.
    # With no preset there is nothing to cap the setting: effective {} would
    # answer the built-in mpv 2 and lock the spinbox to 0-2.
    set presetMpv 5
    if {$::enginewin::reviewsetcfg($id) ne ""} {
        catch { set presetMpv [dict get [::review::effective $::enginewin::reviewsetcfg($id)] mpv] }
    }
    # The theme background, the transient-to-engine-window hint and the geometry
    # memory all come from the dialog helper; the Coach tab inside the window
    # inherits the window's memory.
    ::win::createDialog $w 10 -remember 1
    wm title $w [::reviewui::label ReviewSettings]
    catch { wm transient $w [::enginewin::reviewWindow $id] }
    ttk::notebook $w.nb
    grid $w.nb -row 0 -column 0 -sticky news
    grid rowconfigure $w 0 -weight 1
    grid columnconfigure $w 0 -weight 1
    set reviewTab $w.nb.review
    set labelsTab $w.nb.labels
    set coachTab $w.nb.coach
    ttk::frame $reviewTab -padding 10
    ttk::frame $labelsTab -padding 10
    ttk::frame $coachTab
    $w.nb add $reviewTab -text [::reviewui::label ReviewTab]
    $w.nb add $labelsTab -text [::reviewui::label ReviewLabelsTab]
    $w.nb add $coachTab -text [::reviewui::label ReviewCoachTab]
    set row 0
    foreach key [::reviewui::settingKeys] {
        set value [::review::get $key]
        if {[lsearch -exact {replace_marks move_comment_wait diagram opening_errors tactical_exercises coach} $key] >= 0} {
            # On/off settings are a checkbox, not a number box holding 0 or 1: a
            # spinbox beside "Coach prose" offers "2", which the setter refuses.
            set ::enginewin::reviewsetting($id,$key) $value
            ttk::label $reviewTab.l$key -text "[::reviewui::settingLabel $key]:" -anchor w
            ttk::checkbutton $reviewTab.v$key -onvalue 1 -offvalue 0 \
                -variable ::enginewin::reviewsetting($id,$key)
        } elseif {$key eq "verifier"} {
            # The verifier names an engine preset, so its row is a list of the
            # presets this session has, with Off first: the second engine is the
            # point, and Off - the default - means "write the labels the search
            # produced and nothing else". The variable holds the label on show;
            # ::reviewui::verifierValue turns it back into the setting's value.
            set ::enginewin::reviewsetting($id,$key) [::reviewui::verifierLabel $value]
            ttk::label $reviewTab.l$key -text "[::reviewui::settingLabel $key]:" -anchor w
            ttk::combobox $reviewTab.v$key -values [::reviewui::verifierChoices] \
                -state readonly -width 22 \
                -textvariable ::enginewin::reviewsetting($id,$key)
        } else {
            lassign [::reviewui::settingRange $key $presetMpv] lo hi
            set ::enginewin::reviewsetting($id,$key) $value
            ttk::label $reviewTab.l$key -text "[::reviewui::settingLabel $key]:" -anchor w
            ttk::spinbox $reviewTab.v$key -from $lo -to $hi -increment 1 -width 6 \
                -textvariable ::enginewin::reviewsetting($id,$key)
        }
        grid $reviewTab.l$key -row $row -column 0 -sticky w -pady 2
        grid $reviewTab.v$key -row $row -column 1 -sticky w -padx {10 0} -pady 2
        # Kept per key so a row can be revisited: the time cap's note is a third
        # column of the row the setting is on.
        set rowOf($key) $row
        incr row
    }
    # The review keeps no MultiPV, depth or time cap of its own any more: they
    # are the engine preset's, shown by the note below, and the window's own
    # controls are where they change. Only the variation count is left to follow
    # a number the preset holds, so its box is capped by the preset's MultiPV
    # when the dialog opens.
    set note ""
    if {$name ne ""} {
        catch { set note [::reviewui::presetNote [::enginecfg::get $name]] }
    }
    if {$note ne ""} {
        ttk::label $reviewTab.preset -text $note -anchor w
        grid $reviewTab.preset -row $row -column 0 -columnspan 2 -sticky w -pady {8 0}
        incr row
    }
    # Labels tab: one checkbox per word the review may write into a comment, in
    # ladder order, each with an italic one-line description beside it. The intro
    # line says what the boxes govern and what they leave alone.
    ttk::label $labelsTab.intro -text [::reviewui::label ReviewLabelsIntro] \
        -anchor w -justify left -wraplength 520
    grid $labelsTab.intro -row 0 -column 0 -columnspan 2 -sticky w -pady {0 8}
    set lrow 1
    foreach key [::reviewui::labelKeys] {
        set ::enginewin::reviewsetting($id,$key) [::review::get $key]
        ttk::checkbutton $labelsTab.v$key -text [::reviewui::labelText $key] \
            -onvalue 1 -offvalue 0 \
            -variable ::enginewin::reviewsetting($id,$key)
        ttk::label $labelsTab.d$key -text [::reviewui::labelDesc $key] \
            -anchor w -font font_Italic
        grid $labelsTab.v$key -row $lrow -column 0 -sticky w -pady 2
        grid $labelsTab.d$key -row $lrow -column 1 -sticky w -padx {12 0} -pady 2
        incr lrow
    }
    # Coach tab: the model configuration, built by the module that owns it.
    set ::enginewin::reviewcoachsnap($id) {}
    if {[llength [info commands ::auto_comment::buildSettings]]} {
        # What Cancel and the window's close button put back: the tab edits the
        # live coach variables, and a cancelled edit must not ride the next
        # options write. Captured before buildSettings, which can normalize a
        # saved effort to the model's own default. The review rows are read live
        # only on OK, and OK restores them if persistence fails.
        set ::enginewin::reviewcoachsnap($id) [dict create \
            coach [::auto_comment::settingsSnapshot] \
            review [::enginewin::reviewValuesSnapshot]]
        ::auto_comment::buildSettings $coachTab
    }
    # A refusal is shown here rather than in a message box: the dialog stays open
    # on the value that was refused, so it can be corrected without losing the
    # rest of the edit. The variable exists before the label names it, and it
    # sits below both tabs so a Coach refusal is visible there too.
    set ::enginewin::reviewwhy($id) ""
    ttk::label $w.why -textvariable ::enginewin::reviewwhy($id) -anchor w
    grid $w.why -row 1 -column 0 -sticky w -padx 10 -pady {0 4}
    ttk::frame $w.b
    grid $w.b -row 2 -column 0 -sticky e -padx 10 -pady {0 10}
    ttk::button $w.b.ok -text [tr OK] \
        -command [list ::enginewin::reviewSettingsApply $id $w]
    ttk::button $w.b.cancel -text [tr Cancel] -command [list destroy $w]
    grid $w.b.ok $w.b.cancel -padx 4
    bind $w <Destroy> [list ::enginewin::reviewSettingsClosed $id %W]
    set ::enginewin::reviewDialog $w
    return $w
}

# ::enginewin::reviewValuesSnapshot
#   The current Review tab values as a dict keyed by setting name, for restoring
#   them when options persistence fails after an OK.
proc ::enginewin::reviewValuesSnapshot {} {
    set vals [dict create]
    if {[llength [info commands ::reviewui::settingKeys]] == 0} { return $vals }
    foreach key [concat [::reviewui::settingKeys] [::reviewui::labelKeys]] {
        catch { dict set vals $key [::review::get $key] }
    }
    return $vals
}

# ::enginewin::reviewValuesRestore vals
#   Put previously applied Review tab values back, without converting labels:
#   the snapshot holds the stored values already.
proc ::enginewin::reviewValuesRestore {vals} {
    dict for {key value} $vals {
        catch { ::review::setValue $key $value }
    }
    return
}

# ::enginewin::reviewSettingsClosed id target
#   The Review Settings window is being destroyed. Cancel and the close button
#   both leave without an accepted edit, so the coach and review values go back to
#   what they were when the window opened; the one-window rule means no other
#   dialog can have accepted an edit meanwhile. OK clears the snapshot first, and
#   a child widget's own destroy event names another window.
proc ::enginewin::reviewSettingsClosed {id target} {
    if {[info exists ::enginewin::reviewDialog] \
            && $::enginewin::reviewDialog eq $target} {
        set ::enginewin::reviewDialog ""
    }
    set w [::enginewin::reviewWindow $id].reviewSettings
    if {$target ne $w} { return }
    if {![info exists ::enginewin::reviewcoachsnap($id)]} { return }
    set snap $::enginewin::reviewcoachsnap($id)
    unset ::enginewin::reviewcoachsnap($id)
    if {[llength [info commands ::auto_comment::settingsRestore]]} {
        catch { ::auto_comment::settingsRestore [dict get $snap coach] }
    }
    catch { ::enginewin::reviewValuesRestore [dict get $snap review] }
}

# ::enginewin::reviewSettingsApply id w
#   The window's OK: the coach fields are checked, the review settings applied
#   through ::reviewui::applySettings (which owns the rules), and both halves
#   written to the options file. A refusal of either kind leaves the window open
#   with the reason on its own line.
proc ::enginewin::reviewSettingsApply {id w} {
    if {![winfo exists $w]} { return }
    if {[llength [info commands ::auto_comment::settingsError]]} {
        set coachWhy [::auto_comment::settingsError]
        if {$coachWhy ne ""} {
            set ::enginewin::reviewwhy($id) $coachWhy
            # The refusal is on the Coach tab: bring it forward so the edit
            # that has to be corrected is the one on screen.
            catch { $w.nb select $w.nb.coach }
            return
        }
    }
    set values [dict create]
    foreach key [concat [::reviewui::settingKeys] [::reviewui::labelKeys]] {
        if {[info exists ::enginewin::reviewsetting($id,$key)]} {
            dict set values $key $::enginewin::reviewsetting($id,$key)
        }
    }
    set reviewBefore [::enginewin::reviewValuesSnapshot]
    set why [::reviewui::applySettings $values]
    if {[llength $why]} {
        # applySettings keeps the fields it accepted; the window stays open so
        # the user can correct the refused ones, and Cancel restores the
        # snapshot taken at open if they leave instead.
        set ::enginewin::reviewwhy($id) [join $why "; "]
        # The refusal is on the Review tab: bring it forward.
        catch { $w.nb select $w.nb.review }
        return
    }
    if {[catch {set saved [options.write]} err]} {
        catch { ::enginewin::reviewValuesRestore $reviewBefore }
        set ::enginewin::reviewwhy($id) \
            "Could not save the settings to the options file: $err"
        return
    }
    if {!$saved} {
        # A failed write leaves the live Review values as they were before OK;
        # the fields stay open so the edit can be retried.
        catch { ::enginewin::reviewValuesRestore $reviewBefore }
        set ::enginewin::reviewwhy($id) \
            "Could not save the settings to the options file."
        return
    }
    # Accepted: keep both tabs' values when the window goes.
    unset -nocomplain ::enginewin::reviewcoachsnap($id)
    destroy $w
    ::enginewin::reviewRefresh $id
}

# Apply depth and movetime limits and restart engine if running
proc ::enginewin::applyLimits {id} {
    # The EPD pass has borrowed these fields for its run (see holdLimits): what
    # they show is the pass's budget, and saving it would change the reader's
    # preset for every later search.
    if {[info exists ::enginewin::m_(limitsHeld,$id)]} { return }
    # A half-typed number must not reach the preset: put the stored values back.
    if {![::enginelimits::valid depth $::enginewin::depth($id)] ||
        ![::enginelimits::valid movetime $::enginewin::movetime($id)]} {
        ::enginewin::loadLimits $id
        return
    }
    # Limits belong to the engine preset, so they follow that engine everywhere
    # and no longer need a separate "Save Options" step.
    set name $::enginewin_lastengine($id)
    set lim [list depth $::enginewin::depth($id) movetime $::enginewin::movetime($id)]
    # Limits belong to the preset, so this save is the whole of it. It used to
    # announce itself with a one-time message box ("now saved with the engine
    # preset"): a dialog on the first edit that told the reader something the
    # window had just done, and which swallowed the click that opened Review
    # Settings. Say it in the window, not in a box.
    ::enginelimits::saveFor $name $lim
    # The open configuration panel shows the same two numbers: hand it the ones
    # just saved, so its next focus-out does not write the old ones back.
    ::enginewin::showLimits $id

    # If engine is running, restart it with new limits
    set state $::enginewin::engState($id)
    if {[string match *.run $state] || [string match *.autorun $state]} {
        # Stop and restart with new limits
        ::engine::send $id StopGo
        set position [sc_game UCI_currentPos]
        set ply [expr {[sc_var level] ? -1 : [sc_pos location]}]
        ::enginewin::sendPosition $id $position $ply
    }
}

# Show or hide the configuration pane for a specific engine window.
# Show can be "hide", "" (toggle), or the name of an option
proc ::enginewin::toggleConfigPane {id {show ""}} {
    set w .engineWin$id
    if { [info exists ::enginewin::pgnviewer($id)] && $::enginewin::pgnviewer($id) } {
        set w .pv$::enginewin::pgnviewer($id).engineWin$id
    }
    set isVisible [expr {[grid info $w.config] ne ""}]
    if {$show eq "" && $isVisible} { set show "hide" }

    if {$show eq "hide"} {
        $w.btn.config state !pressed
        grid remove $w.config
    } else {
        $w.btn.config state pressed
        grid $w.config
        if {$show ne ""} {
            ::enginecfg::focusOption $id $w.config.options $show
        }
    }
}

proc ::enginewin::changeDisplayLayout {id param value} {
    set w .engineWin$id
    if { [info exists ::enginewin::pgnviewer($id)] && $::enginewin::pgnviewer($id) } {
        set w .pv$::enginewin::pgnviewer($id).engineWin$id
    }
    switch $param {
        "debug" {
            ::enginewin::logEngine $id $value
        }
        "notation" -
        "scoreside" {
            set ::enginewin::m_($param,$id) $value
        }
        "wrap" {
            $w.display.pv_lines configure -wrap $value
        }
    }
}

proc ::enginewin::logEngine {id on} {
    set w .engineWin$id
    if { [info exists ::enginewin::pgnviewer($id)] && $::enginewin::pgnviewer($id) } {
        set w .pv$::enginewin::pgnviewer($id).engineWin$id
    }
    catch { $w.pane forget $w.debug }
    $w.debug.lines configure -state normal
    $w.debug.lines delete 1.0 end
    $w.debug.lines configure -state disabled
    if {$on} {
        $w.pane insert 0 $w.debug -weight 1
        ::engine::setLogCmd $id \
            [list ::enginewin::updateDebug $id $w.debug.lines "" ""]\
            [list ::enginewin::updateDebug $id $w.debug.lines header ">>"]
    } else {
        ::engine::setLogCmd $id "" ""
    }
}

# Determine whether it is Black to move in a given UCI "position" string.
# Returns {isBlackToMove plyCount}.
proc ::enginewin::blackToMove {uci_pos} {
    set idx [string first "moves" $uci_pos]
    if {$idx < 0} {
        set n 0
    } else {
        set t [string range $uci_pos $idx end]
        set n [expr {[string length $t] - [string length [string map {{ } {}} $t]]}]
        set uci_pos [string range $uci_pos 0 $idx]
    }
    if {[string first "fen" $uci_pos] >= 0 && [string first "w" $uci_pos] < 0} {
        set base 1
    } else {
        set base 0
    }
    return [list [expr {($base + $n) % 2 == 1}] $n]
}

# Checks if the given UCI position appears within the main line of moves.
# ply_pos: the number of plies contained in uci_pos.
# Returns a list of all the plies where the position appears in the main line.
# or an empty list if not found. Multiple matches are possible due to null moves.
proc ::enginewin::inMainLine {main_line uci_pos ply_pos {acc {}}} {
    set match [string last $uci_pos [join $main_line]]
    if {$match == -1} {
        return $acc
    }
    if {$match == 0} {
        return [lappend acc $ply_pos]
    }
    set pre_ply 0
    set i 0
    while {$i < $match} {
        incr i [expr {[string length [lindex $main_line $pre_ply]] + 1}]
        incr pre_ply
    }
    tailcall inMainLine [lrange $main_line 0 [expr {$pre_ply - 1}]] \
        $uci_pos $ply_pos [lappend acc [expr {$pre_ply + $ply_pos}]]
}

proc ::enginewin::formatPV {notation position pv} {
    set translated untranslated
    if {$notation > 0} {
        # One conversion for the whole application: ::pvtext::moves is what the
        # review's progress pane draws its lines with, so the same PV cannot
        # read two ways in two places. The engine window keeps move numbers
        # unless Preferences > Moves turns them off.
        set keepNumbers 1
        if {[info exists ::enginewin_moveNumbers] && !$::enginewin_moveNumbers} {
            set keepNumbers 0
        }
        set pv [::pvtext::moves $position $pv $keepNumbers]
    }
    if {$notation == 1 || $notation == -1} {
        set pv [::trans $pv]
        set translated translated
    } elseif {$notation == 3 || $notation == -3} {
        set pv [string map {K "\u2654" Q "\u2655" R "\u2656" B "\u2657" N "\u2658"} $pv]
    }
    return [list $pv $translated]
}

proc ::enginewin::updateDebug {id widget tag prefix msg} {
    set t [format "(%.3f) " \
        [expr {( [clock milliseconds] - $::enginewin::m_(startTime,$id) ) / 1000.0}]]
    $widget configure -state normal
    $widget insert end "$t[set prefix]$msg\n" $tag
    $widget see end
    $widget configure -state disabled
}

proc ::enginewin::updateChart {id {msgData ""}} {
    # Read the PV before the chart-height guard: Play from here works with the
    # chart hidden, and needs the depth and best move either way.
    lassign $msgData multipv depth seldepth nodes nps hashfull tbhits time score score_type score_wdl pv
    if {$multipv == 1 && $pv ne ""} {
        catch { ::enginewin::playInfo $id $depth $pv }
    }
    if {[set ::enginewin_chartH($id)] < 10} { return }

    set w .engineWin$id
    if { [info exists ::enginewin::pgnviewer($id)] && $::enginewin::pgnviewer($id) } {
        set w .pv$::enginewin::pgnviewer($id).engineWin$id
    }

    if {$multipv != 1 || $score eq ""} { return }

    upvar ::enginewin::pv_(depths,$id) depths
    set plies [lmap elem $::enginewin::pv_(ply,$id) {
        if {[dict exists $depths $elem] && $depth < [dict get $depths $elem]} { continue }
        set elem
    }]
    if {$plies eq ""} { return }

    # Keep the evaluations for ::rapid_annotate (Ctrl+Shift+A) before the
    # display conversions below rewrite the score.
    ::rapid_annotate::record $id $plies $depth $score $score_type $pv

    if {$::enginewin::m_(scoreside,$id) eq "white" && $::enginewin::pv_(btm,$id)} {
        set score [expr { - $score }]
    }
    if {$score_type eq "mate"} {
        set score [expr {$score * 100000}]
    }

    foreach ply $plies {
        dict set depths $ply $depth
        ::chart::setDataPoint $w.chart.canvas $ply $score \
            [list ::enginewin::chartCallback $id $::enginewin::pv_(pos,$id) $depth $seldepth]
    }

    # Not for every line: it costs more than all the rest of the message, and
    # after a step an engine sends a line for each of the first depths at once.
    # The board would not be redrawn until all of them are answered.
    set canvas $w.chart.canvas
    if {![info exists ::enginewin::accuracyDue($canvas)]} {
        set ::enginewin::accuracyDue($canvas) [after 200 [list ::enginewin::updateAccuracy_ $canvas]]
    }
}

# Empty the score graph, with the accuracy still due for the scores it had.
proc ::enginewin::clearChart_ {canvas nPlies} {
    if {[info exists ::enginewin::accuracyDue($canvas)]} {
        after cancel $::enginewin::accuracyDue($canvas)
        unset ::enginewin::accuracyDue($canvas)
    }
    ::chart::clear $canvas $nPlies
}

proc ::enginewin::updateAccuracy_ {canvas} {
    unset ::enginewin::accuracyDue($canvas)
    if {![winfo exists $canvas]} { return }
    set currentScores [::chart::getScores $canvas]
    if {[llength $currentScores] > 1} {
        lassign [::accuracy::calculate $currentScores] wAcc bAcc
        ::chart::setAccuracy $canvas $wAcc $bAcc
    }
}

proc ::enginewin::chartCallback {id uci_pos depth seldepth ply value} {
    if {$value eq "" } {
        # Navigate to the clicked ply in the main line
        sc_move start
        sc_move forward $ply
        # Trigger position change notifications for engine and stored eval
        ::notify::PosChanged -pgn
        return ""
    }
    if {$ply == 0} {
        set txt ""
    } else {
        set move [lindex $uci_pos end]
        if {[catch {
            lassign [::enginewin::formatPV $::enginewin::m_(notation,$id) [lrange $uci_pos 0 end-1] $move] txt
        }]} {
            set moveNum [expr {($ply + 1) / 2}]
            set suffix  [expr {$ply % 2 ? "." : "..."}]
            set txt "$moveNum$suffix$move"
        }
    }
    if {abs($value) < 100000} {
        set value [format {%+.2f} [expr {$value / 100.0}]]
    } else {
        set value "#[format {%+d} [expr {$value / 100000}]]"
    }
    if {$seldepth ne ""} { set depth "$depth/$seldepth" }
    return "$txt\n$value\n$depth"
}

# A MultiPV run keeps the current iteration in a fixed block at the top of the
# widget: row 1 is the best line (blue), the other rows are the other multipv
# slots. The block is rewritten in place as the engine reports each index, so
# the rows do not move while the search deepens. When the best line reaches a
# new depth, the completed iteration goes to the top of the history below the
# live block, after a dashed rule, and each older iteration follows it; the
# history keeps the blue best line but loses the "header" tag,
# so only the live block is exportable (see ::enginewin::firstPvLine). The
# display never scrolls itself: the reader's eye stays on line 1 and the
# history is read by scrolling down. ::enginewin_history (Preferences > Moves)
# turns the history off, leaving only the live block.
#
# The block is keyed by the best line's depth and written from the latest line
# seen for each multipv index, not from the lines of that depth alone. Engines
# report the indices one at a time, and an index can still carry the depth
# before the best line's depth; keeping the last line per index is what makes
# every block show the configured number of lines, as the Analysis window did.

# Remove one tag from a tag list.
proc ::enginewin::pvTagRemove {tags tag} {
    set out {}
    foreach t $tags {
        if {$t ne $tag} { lappend out $t }
    }
    return $out
}

# Insert `text` at `index` and apply `tags` to it, without letting it inherit
# the tags of the character beside the insertion point. Tk gives inserted text
# the tags of that character: a history block inserted after the grey rule
# would render grey, and a rule inserted after a live row could inherit
# "header" and become part of the exportable block.
proc ::enginewin::pvInsertText {w index text {tags {}}} {
    set base [$w index $index]
    $w insert $base $text
    set end [$w index "$base + [string length $text] chars"]
    foreach tag [$w tag names $base] {
        if {$tag ni $tags} {
            $w tag remove $tag $base $end
        }
    }
    foreach tag $tags {
        $w tag add $tag $base $end
    }
    return $end
}

# Insert a rendered block at `index`. `rows` is a list of {multipv chunks}; the
# best line (multipv 1) is blue. A history block passes stripHeader=1: it keeps
# the colours but must not carry the tag that marks the exportable block.
proc ::enginewin::pvInsertBlock {w index rows {stripHeader 0}} {
    if {[llength $rows] == 0} { return }
    set text ""
    set specs {}
    set col 0
    set first 1
    foreach row $rows {
        lassign $row key chunks
        set lineTags [expr {$key == 1 ? [list blue] : {}}]
        # Newlines separate rows; the text widget supplies the final one. A
        # trailing newline here would leave a blank line between blocks.
        if {!$first} { append text "\n" ; incr col }
        set first 0
        foreach chunk $chunks {
            lassign $chunk chunkText tags
            if {$stripHeader} {
                set tags [::enginewin::pvTagRemove $tags header]
            }
            lappend specs [list $col [expr {$col + [string length $chunkText]}] \
                [concat $tags $lineTags]]
            append text $chunkText
            incr col [string length $chunkText]
        }
    }
    # Resolve the insertion point before inserting: "end" moves when the text
    # is added, so the tag ranges must be measured from the old position. The
    # plain insert keeps the block from inheriting the rule's grey or the live
    # line's header.
    set base [$w index $index]
    set after [::enginewin::pvInsertText $w $base $text]
    # If the block is inserted above existing text, keep it on its own line.
    if {[$w compare $after < "end-1c"]} {
        $w insert $after "\n"
    }
    foreach spec $specs {
        lassign $spec from to tags
        if {[llength $tags] == 0} { continue }
        set fromIndex [$w index "$base + $from chars"]
        set toIndex [$w index "$base + $to chars"]
        foreach tag $tags {
            $w tag add $tag $fromIndex $toIndex
        }
    }
}

# Put the completed live block at the top of the history, directly below the
# live block, after a dashed rule. The history is newest-first: the iteration
# that just finished is nearest the live block and older ones follow, so the
# whole display reads from the most recent line to the oldest.
proc ::enginewin::pvPushHistory {id w} {
    variable m_
    if {![info exists m_(pvList,$id)] || [dict size $m_(pvList,$id)] == 0} {
        return
    }
    if {[info exists ::enginewin_history] && !$::enginewin_history} { return }
    set rows {}
    foreach key [lsort -integer [dict keys $m_(pvList,$id)]] {
        lappend rows [list $key [dict get $m_(pvList,$id) $key]]
    }
    set liveRows 0
    catch { set liveRows $m_(pvLiveRows,$id) }
    set line [expr {$liveRows + 1}]
    if {[$w compare "$line.0" < "end-1c"]} {
        # There is already history: put the new rule at its top and the block
        # between that rule and the old one.
        ::enginewin::pvInsertText $w "$line.0" "[string repeat {-} 70]\n" \
            [list gray]
        ::enginewin::pvInsertBlock $w [expr {$line + 1}].0 $rows 1
    } else {
        # No history yet: the live block has no newline of its own after the
        # last row, so start the rule on a new line.
        ::enginewin::pvInsertText $w [$w index end-1c] \
            "\n[string repeat {-} 70]\n" [list gray]
        ::enginewin::pvInsertBlock $w "end-1c" $rows 1
    }
}

# Rewrite the live block in rows 1..K from the latest line of each multipv
# index. A line whose index has not been reported for this depth yet keeps the
# previous depth's text, which is what the Analysis window showed. The history
# below starts at row K+1 and is left untouched; it shifts by the difference in
# the block's height, never the block itself.
proc ::enginewin::pvRenderLive {id w} {
    variable m_
    set oldRows 0
    catch { set oldRows $m_(pvLiveRows,$id) }
    if {$oldRows > 0 && [$w compare "$oldRows.0" < end]} {
        $w delete 1.0 [expr {$oldRows + 1}].0
    }
    set rows {}
    foreach key [lsort -integer [dict keys $m_(pvList,$id)]] {
        lappend rows [list $key [dict get $m_(pvList,$id) $key]]
    }
    ::enginewin::pvInsertBlock $w 1.0 $rows
    set m_(pvLiveRows,$id) [llength $rows]
}

# The history preference changed. Turning it off removes the history already
# on screen, so the window shows only the live block; turning it on starts
# collecting from the next depth.
proc ::enginewin::historyChanged {} {
    if {![info exists ::enginewin_history] || $::enginewin_history} { return }
    foreach id [array names ::enginewin::engState] {
        set w .engineWin$id
        if {[info exists ::enginewin::pgnviewer($id)] && $::enginewin::pgnviewer($id)} {
            set w .pv$::enginewin::pgnviewer($id).engineWin$id
        }
        if {![winfo exists $w.display.pv_lines]} { continue }
        set rows 0
        catch { set rows $::enginewin::m_(pvLiveRows,$id) }
        if {$rows > 0} {
            set pvLines $w.display.pv_lines
            $pvLines configure -state normal
            $pvLines delete [expr {$rows + 1}].0 end
            $pvLines configure -state disabled
        }
    }
}

# True when `depth` restarts the search shallower than `old`: a new search at
# the same position (Autorun, Stop then Start) begins at depth 1, and the old
# Analysis window dropped its history there instead of appending the new depths
# below the old ones.
proc ::enginewin::pvDepthWentBack {depth old} {
    if {![string is integer -strict $depth] \
            || ![string is integer -strict $old]} {
        return 0
    }
    return [expr {$depth < $old}]
}

# Record a line and write the live block. Only the best line (multipv 1)
# starts a new block: the other indices arrive one at a time for the same
# depth, and a late one may still carry the previous depth.
proc ::enginewin::pvBlockUpdate {id w multipv depth chunks} {
    variable m_

    if {![info exists m_(pvBlockDepth,$id)]} {
        # The first multi-line message. The line already on screen (written by
        # the single-PV branch) is the best line of the first block, because
        # the engine sends multipv 1 before 2, 3, ... Take it from the last
        # chunks and drop any older single-PV lines: block mode keeps its own
        # history from here on.
        set m_(pvBlockDepth,$id) ""
        set m_(pvList,$id) [dict create]
        if {[info exists m_(pvLastChunks,$id)] && [info exists m_(pvLastDepth,$id)]} {
            $w delete 2.0 end
            set m_(pvLiveRows,$id) 1
            set m_(pvList,$id) [dict create 1 $m_(pvLastChunks,$id)]
            set m_(pvBlockDepth,$id) $m_(pvLastDepth,$id)
            set m_(pvBestDepth,$id) $m_(pvLastDepth,$id)
        }
    }

    if {$multipv == 1} {
        if {![info exists m_(pvBestDepth,$id)]} {
            # The first best line names the block. It may arrive after a
            # secondary line from another depth; that line is kept, not treated
            # as a search that ran backwards.
            set m_(pvBestDepth,$id) $depth
            set m_(pvBlockDepth,$id) $depth
        } elseif {$m_(pvBestDepth,$id) ne $depth} {
            if {[::enginewin::pvDepthWentBack $depth $m_(pvBestDepth,$id)]} {
                # A new, shallower search: start the history again.
                $w delete 1.0 end
                set m_(pvLiveRows,$id) 0
                set m_(pvList,$id) [dict create]
            } else {
                # A new depth: the completed iteration becomes history.
                ::enginewin::pvPushHistory $id $w
            }
            set m_(pvBestDepth,$id) $depth
            set m_(pvBlockDepth,$id) $depth
        }
    } elseif {$m_(pvBlockDepth,$id) eq ""} {
        # No best line yet (an engine that reports multipv 2 first); give the
        # block a home and let the best line fill index 1 when it arrives.
        set m_(pvBlockDepth,$id) $depth
    }

    dict set m_(pvList,$id) $multipv $chunks
    ::enginewin::pvRenderLive $id $w
}

# The physical line holding the live block's best line. A single-PV window
# keeps its newest line at the top and leaves the obsolete lines below it with
# no header tag; a MultiPV window keeps the live block at the top and the
# history below it without the tag. Either way it is the first line that still
# carries it.
proc ::enginewin::firstPvLine {w} {
    lassign [$w tag nextrange header 1.0] first
    if {$first eq ""} { return "" }
    return [lindex [split $first .] 0]
}

# The time the engine has spent on the search, appended to every PV line the
# way the retired Analysis window did it - seconds with two decimals in
# parentheses, last on the line - with the unit made explicit: "(12.34s)".
proc ::enginewin::pvTimeLabel {timeMs} {
    return [format "(%.2fs)" [expr {$timeMs / 1000.0}]]
}

proc ::enginewin::updateDisplay {id msgData} {
    lassign $msgData multipv depth seldepth nodes nps hashfull tbhits time score score_type score_wdl pv
    # An engine that reports no time must not be given a made-up one, so the
    # fact that the field was there is kept before the default is applied.
    set timeReported [expr {$time ne ""}]
    if {$time eq ""} { set time 0 }
    if {$nps eq ""} { set nps 0 }
    if {$hashfull eq ""} { set hashfull 0 }
    if {$tbhits eq ""} { set tbhits 0 }

    set w .engineWin$id
    if { [info exists ::enginewin::pgnviewer($id)] && $::enginewin::pgnviewer($id) } {
        set w .pv$::enginewin::pgnviewer($id).engineWin$id
    }
    $w.header_info.text configure -state normal
    $w.header_info.text delete 1.0 end
    $w.header_info.text insert end "[tr Time]: " header
    $w.header_info.text insert end [format "%.2f s" [expr {$time / 1000.0}]]
    $w.header_info.text insert end "   [tr Nodes]: " header
    $w.header_info.text insert end [format "%.2f Kn/s" [expr {$nps / 1000.0}]]
    $w.header_info.text insert end "   Hash: " header
    $w.header_info.text insert end [format "%.1f%%" [expr {$hashfull / 10.0}]]
    $w.header_info.text insert end "   TB Hits: " header
    $w.header_info.text insert end $tbhits
    $w.header_info.text configure -state disabled

    set pv_lines $w.display.pv_lines
    $pv_lines configure -state normal
    if {$msgData eq ""} {
        $pv_lines delete 1.0 end
        $pv_lines configure -state disabled
        unset -nocomplain ::enginewin::m_(pvBlockDepth,$id) \
            ::enginewin::m_(pvLiveRows,$id) ::enginewin::m_(pvBestDepth,$id) \
            ::enginewin::m_(pvList,$id) ::enginewin::m_(pvLastDepth,$id) \
            ::enginewin::m_(pvLastChunks,$id)
        # Clear stored PV lines for multi-arrow display
        set ::enginewin::m_(pvlines,$id) {}
if {[array exists ::enginewin::pvBestMove]} {
    foreach key [array names ::enginewin::pvBestMove "$id,*"] {
        unset ::enginewin::pvBestMove($key)
    }
}
        return
    }

    set notation $::enginewin::m_(notation,$id)
    set scoreside $::enginewin::m_(scoreside,$id)

    set pvDisplay $pv
    # Limit the length of each PV line according to the user preference
    # (the preference is expressed in moves; 1 move = 2 plies).
    if {[info exists ::enginePvDisplayLength] && $::enginePvDisplayLength > 0} {
        set pvDisplay [lrange $pvDisplay 0 [expr {$::enginePvDisplayLength * 2 - 1}]]
    }
    if {[catch {
        lassign [::enginewin::formatPV $notation $::enginewin::pv_(pos,$id) $pvDisplay] pvDisplay translated
    }]} {
        set pvDisplay "illegal_pv! $pvDisplay"
        set translated untranslated
    }

    set scoreStr $score
    if {$scoreStr ne ""} {
        # The score text is ::pvtext::score's, the same one the review's
        # progress pane writes: a mate is +M3 on both surfaces, and a score the
        # engine reported for White while Black is to move is flipped the same
        # way on both.
        set scoreStr [::pvtext::score $score $score_type \
            [expr {$scoreside eq "white" && $::enginewin::pv_(btm,$id)}]]
        if {$score_type eq "lowerbound" || $score_type eq "upperbound"} {
            lappend extraInfo $score_type
        }
    }
    set depthStr $depth
    if {$seldepth ne ""} {
        set depthStr "$depthStr/$seldepth"
    }
    if {$score_wdl ne ""} {
        lassign $score_wdl win draw lose
        if {$draw eq ""} { set draw 0 }
        if {$lose eq ""} { set lose 0 }
        lappend extraInfo [format "W: %.1f%%" [expr {$win / 10.0}]]
        lappend extraInfo [format "D: %.1f%%" [expr {$draw / 10.0}]]
        lappend extraInfo [format "L: %.1f%%" [expr {$lose / 10.0}]]
    }
    if {$nodes ne ""} {
        if {$nodes > 100000000} {
            lappend extraInfo [format "%.2fM nodes" [expr {$nodes / 1000000.0}]]
        } else {
            lappend extraInfo [format "%.2fK nodes" [expr {$nodes / 1000.0}]]
        }
    }
    set pvline ""
    # End of the first move: first space after the first alpha char
    regexp {^(.*?[A-Za-z].*?)(\s.*)$} $pvDisplay -> pvDisplay pvline

    # One rendered line, as {text tags} chunks. A MultiPV block stores them and
    # writes the block again whenever a line arrives; the single-PV display
    # writes them once, below the newest line.
    # A score shown from Black's side (the side to move's view, Black to move)
    # is tagged so: the row keeps what its figure means after the view setting
    # changes or the engine moves on, and Add all lines turns it to White's.
    set scoreTags [list header]
    if {$scoreside ne "white" && $::enginewin::pv_(btm,$id)} {
        lappend scoreTags blackview
    }
    set chunks [list \
        [list "$depthStr\t" {}] \
        [list "$scoreStr" $scoreTags] \
        [list "\t" {}] \
        [list "$pvDisplay" [list header moves $translated]] \
        [list "$pvline" [list lmargin moves]]]
    if {[info exists extraInfo]} {
        lappend chunks [list "  ([join $extraInfo {  }])" [list lmargin]]
    }
    if {$timeReported} {
        lappend chunks [list " [::enginewin::pvTimeLabel $time]" [list lmargin]]
    }

    set line $multipv
    if {$multipv > 1 || [info exists ::enginewin::m_(pvBlockDepth,$id)]} {
        # MultiPV: the live block at the top, refreshed in place; line 1 is blue.
        ::enginewin::pvBlockUpdate $id $pv_lines $multipv $depth $chunks
    } else {
        # One line: the newest PV replaces line 1. With history on, the
        # preceding iterations stay below it; with history off, only the live
        # line remains.
        if {[info exists ::enginewin_history] && !$::enginewin_history} {
            $pv_lines delete 1.0 end
        } else {
            if {$multipv == 1} {
                # Previous line nr. 1 is now obsolete
                $pv_lines tag remove header 1.0 1.end
            }
            # If the engine has repeatedly sent multipv 1, do not delete the obsolete lines
            catch { $pv_lines tag nextrange header 2.0 } multilines
            if {$line > 1 || $multilines ne ""} {
                # Multipv lines >= than the current one are now obsolete and deleted.
                $pv_lines delete $line.0 end
            }
        }
        $pv_lines insert $line.0 "\n"
        foreach chunk $chunks {
            lassign $chunk text tags
            if {[llength $tags]} {
                $pv_lines insert $line.end $text $tags
            } else {
                $pv_lines insert $line.end $text
            }
        }
        # The single-PV display has one live row; the iterations below it are
        # its history. Block mode takes this row as index 1 of its first block.
        set ::enginewin::m_(pvLiveRows,$id) 1
    }
    set ::enginewin::m_(pvLastDepth,$id) $depth
    set ::enginewin::m_(pvLastChunks,$id) $chunks
    $pv_lines configure -state disabled

    # Accumulate raw PV data for stored eval cache
    if {$pv ne ""} {
        set depthNum $depth
        if {![string is integer -strict $depthNum]} { set depthNum 0 }
        set pvEntry [list $multipv $score $score_type $pv]
        if {$multipv == 1} {
            set ::enginewin::m_(currentPVs,$id) [list $pvEntry]
            set ::enginewin::m_(currentDepth,$id) $depthNum
        } else {
            lappend ::enginewin::m_(currentPVs,$id) $pvEntry
        }
    }

    # Extract best move (UCI format) from raw PV for arrow display
    set best_move [lindex [split $pv] 0]

    # show bestmove for first three multipv
    if {$line < 4 && ![::enginewin::stateLocked $id]} {
        if { $line == 1 } {
            set ::enginewin::scorePV1($id) $scoreStr
        } elseif { $::enginewin::scorePV1($id) ne "" && $scoreStr ne "" && \
                   [string index $::enginewin::scorePV1($id) 1] ne "M" && [string index $scoreStr 1] ne "M" && \
                   [catch {expr { abs($::enginewin::scorePV1($id) - $scoreStr) }} diff] == 0 && \
                   $diff > $::informant(+/-) } {
            set scoreStr ""
            set best_move ""
        }
        if {$scoreside eq "engine" && $::enginewin::pv_(btm,$id) && $scoreStr ne ""} {
            set sign_reversed [expr { [string index $scoreStr 0] eq "+" ? "-" : "+" }]
            set scoreStr "$sign_reversed[string range $scoreStr 1 end]"
        }
        if { [info exists ::enginewin::pgnviewer($id)] && $::enginewin::pgnviewer($id) } {
            ::pgnviewer::EngineBestMove $::enginewin::pgnviewer($id) $id $scoreStr $best_move [::enginewin::getEngineColor 1 $line]
        } else {
            set ::enginewin::pvBestMove($id,$multipv) $best_move
            if {$multipv == 1} {
                foreach key [array names ::enginewin::pvBestMove $id,*] {
                    if {$key ne "$id,1"} { unset ::enginewin::pvBestMove($key) }
                }
            }
set allMoves {}
for {set pv 1} {$pv <= 3} {incr pv} {
    if {[info exists ::enginewin::pvBestMove($id,$pv)]} {
        lappend allMoves $::enginewin::pvBestMove($id,$pv)
    }
}
set notifyScore $scoreStr
if {$multipv != 1 && [info exists ::enginewin::scorePV1($id)]} {
    set notifyScore $::enginewin::scorePV1($id)
}
::notify::EngineBestMove $id $best_move $notifyScore $allMoves
        }
    }
}

# The toplevel of an engine window: its own window, or the pane of one inside a
# PGN viewer.
proc ::enginewin::winPath {id} {
    if {[info exists ::enginewin::pgnviewer($id)] && $::enginewin::pgnviewer($id)} {
        return .pv$::enginewin::pgnviewer($id).engineWin$id
    }
    return .engineWin$id
}

# Take the search limits (and autorun cadence) from the engine's preset.
# Any key the preset leaves unset falls back to the legacy global settings.
proc ::enginewin::loadLimits {id {name ""}} {
    if {$name eq ""} {
        set name $::enginewin_lastengine($id)
    }
    set fallback [list depth $::enginewin::depth_limit \
                       movetime $::enginewin::movetime_limit]
    set lim [::enginelimits::forName $name $fallback]
    set ::enginewin::depth($id) [dict get $lim depth]
    set ::enginewin::movetime($id) [dict get $lim movetime]
    if {[dict get $lim autorun] ne ""} {
        # The Autorun menu's radio values are one-element lists; the variable
        # must have the same shape or the menu shows no selection.
        set ::enginewin_autorun($id) [list [list movetime [dict get $lim autorun]]]
    }
    # An open configuration panel still shows the limits of the engine this
    # window had a moment ago.
    ::enginewin::showLimits $id
    return $lim
}

# Put the limits this window holds into the configuration panel's two fields.
# The toolbar entries follow their variables, so they need no telling; the
# panel's fields are plain widgets filled from the preset when the panel is
# built, and nothing wrote them again. A time cap typed into the toolbar left
# the panel showing the old one, and the panel's next focus-out wrote that old
# number back over the new one - so the two places disagreed and the disagreement
# cost the edit. Do nothing when the panel is closed or was never built.
proc ::enginewin::showLimits {id} {
    set text [::enginewin::winPath $id].config.text
    foreach {widget key} {limitdepth depth limitmovetime movetime} {
        if {![winfo exists $text.$widget]} { continue }
        set var "::enginewin::${key}($id)"
        $text.$widget delete 0 end
        $text.$widget insert end [set $var]
    }
}

# Invoked when the engine's name changes.
# Update the window's title and ::enginewin_lastengine accordingly.
proc ::enginewin::updateEngineName {id name} {
    set ::enginewin_lastengine($id) $name
    ::enginewin::loadLimits $id $name
    set w [::enginewin::winPath $id]
    ::setTitle $w "[tr Engine]: $name"
    event generate $w.config.btn <<UpdateEngineName>> -data [list $name]
}

proc ::enginewin::updateOptions {id msgData} {
    set w .engineWin$id
    if { [info exists ::enginewin::pgnviewer($id)] && $::enginewin::pgnviewer($id) } {
        set w .pv$::enginewin::pgnviewer($id).engineWin$id
    }
    if {$msgData eq ""} {
        $w.btn.multipv set ""
        $w.btn.multipv configure -state disabled
        $w.btn.threads configure -state disabled -text "1 CPU"
        $w.btn.hash configure -state disabled -text "?? MB"
        return
    }
    lassign $msgData protocol netclients options
    for {set i 0} {$i < [llength $options]} {incr i} {
        lassign [lindex $options $i] name value type default min max var_list internal
        if {$internal || $type in [list button save reset]} { continue }

        if {[string equal -nocase $name "multipv"] && $min ne "" && $max ne ""} {
            $w.btn.multipv configure -state normal -from $min -to $max -style {}
            $w.btn.multipv set $value
        } elseif {[string equal -nocase $name "threads"]} {
            $w.btn.threads configure -state normal -text "$value CPU"
        } elseif {[string equal -nocase $name "hash"]} {
            $w.btn.hash configure -state normal -text "$value MB"
        }
    }
}

# Retrieve the moves at the line specified by index.
# An index linenumber.0 can be used to retrive just the first move.
# An index linenumber.end can be used to retrive all the moves.
# If index is not valid an exception is raised.
proc ::enginewin::getMoves {w index} {
    lassign [$w tag nextrange moves "$index linestart"] begin end
    # Constrain the forward search to the current line. If the pv is the last
    # text on the line (e.g. the engine sent no node count or WDL info) there is
    # no trailing space; an unbounded search would wrap onto the next line and
    # return moves mixed with the depth/score of the following line, which would
    # make the last move impossible to select. In that case fall back to the end
    # of the moves range ($end) so the whole line (including the last move) is used.
    if {[regexp {^\d+\.0$} $index]} {
        set space [$w search " " $begin "$begin lineend"]
        if {$space ne ""} { set end $space }
    } elseif {![regexp {^\d+\.end$} $index]} {
        set space [$w search " " $index "$index lineend"]
        if {$space ne ""} { set end $space }
    }
    if {[$w tag nextrange translated $begin $end] eq ""} {
        set moves [$w get $begin $end]
    } else {
        set moves [::untrans [$w get $begin $end]]
    }
    return [string map {"\u2654" K "\u2655" Q "\u2656" R "\u2657" B "\u2658" N} $moves]
}

# Add the moves to the current game
# An index linenumber.0 can be used to add just the first move.
# An index linenumber.end can be used to add all the moves.
# Return false if index is not valid.
proc ::enginewin::exportMoves {w index} {
    # A finish pass is playing the game; a move added by hand would make the
    # position the pass is waiting on stale.
    if {[info exists ::finishgame::active] && $::finishgame::active} { return false }
    if {[catch {::enginewin::getMoves $w $index} line]} {
        return false
    }
    return [::enginewin::importLine $line]
}

# Add one line of moves ("1.e4 e5 2.Nf3" or "3...Nc6"), as text, at the cursor,
# and leave the cursor at its end. When the line is already in the game here it
# is not added again: the cursor walks into the copy that is there. Return false
# when nothing was added (a finish pass is running, or the moves do not fit the
# position). The engine window and the Lichess cloud-eval window both use it.
proc ::enginewin::importLine {line} {
    if {[info exists ::finishgame::active] && $::finishgame::active} { return false }
    set before [list [sc_pos location] [sc_game info previous]]
    ::undoFeature save
    set location [sc_move pgn]
    set count [sc_var count]
    catch {sc_game import $line}
    # Clicking the same line twice walks into the line already in the game
    # rather than adding a copy of it beside itself.
    set here [sc_move pgn]
    sc_move pgn $location
    set dup [::enginewin::dropDuplicateVar $count]
    if {$dup eq ""} {
        sc_move pgn $here
    } else {
        ::enginewin::walkInto {*}$dup
    }
    # sc_game import reports errors in its result instead of raising, so check
    # whether the position actually changed. If nothing was imported, do not
    # touch the board or notify the engines.
    if {[list [sc_pos location] [sc_game info previous]] eq $before} {
        return false
    }
    ::notify::PosChanged -pgn
    return true
}

# Handle a <space> keypress in an engine window.
# Return true if the key was consumed (the caller then stops the binding chain).
proc ::enginewin::spaceKey {id widget} {
    if {![spaceTriggersEngineMove $widget]} { return false }
    ::enginewin::playBestMove $id
    return true
}

# Play the engine's best move (the first move of the first PV line) in the
# current game. This is the action bound to the spacebar in engine windows,
# and matches Lichess' behaviour. In multiPV mode only the best line is used.
# Return true if the move was successfully added.
proc ::enginewin::playBestMove {id} {
    if {[info exists ::finishgame::active] && $::finishgame::active} { return false }
    set w .engineWin$id
    if {[info exists ::enginewin::pgnviewer($id)] && $::enginewin::pgnviewer($id)} {
        set w .pv$::enginewin::pgnviewer($id).engineWin$id
    }
    if {![winfo exists $w]} { return false }
    # Only act while the engine is actually analyzing a position. Otherwise
    # the stored best move / display may be stale (e.g. after the engine was
    # stopped), and playing it would disturb the board or restart the engine.
    if {![info exists ::enginewin::engState($id)]} { return false }
    if {![::enginewin::stateFollow $id] && ![::enginewin::stateLocked $id]} { return false }
    # Prefer the raw UCI best move: it is independent of the display notation
    # and of non-move prefixes in the PV text.
    if {[info exists ::enginewin::pvBestMove($id,1)] && $::enginewin::pvBestMove($id,1) ne ""} {
        if {[catch {::addMoveUCI $::enginewin::pvBestMove($id,1)} ok] == 0 && $ok} {
            return true
        }
    }
    # Fall back to the first move shown in the PV display.
    return [::enginewin::exportCurrentMove $w.display.pv_lines]
}

# Put the window's engine name on a PV line as a comment after its first move.
# The comment travels with the imported variation, so a variation the reader
# adds later can be told from the engine's.
#
# `eval` is the row's score as an [%eval] value in White's view (see rowEval),
# or "". It goes in the same comment, so the line says how good it is: an engine
# line without its score tells the reader much less.
proc ::enginewin::markEngineLine {line engine {eval ""}} {
    # PGN comments are brace-delimited; a brace in a preset's name would end the
    # comment early, so it becomes a parenthesis.
    set name [string map {"{" "(" "}" ")"} $engine]
    if {$eval ne ""} { set name [string trim "$name \[%eval $eval\]"] }
    if {$name eq ""} { return $line }
    # A PV is normally "1.e4 ..." (number and move one token), but accept the
    # spaced "1. e4 ..." form too: the comment belongs after the move, not
    # between the number and the move.
    if {[regexp {^(\d+\.+)(\s+)(\S+)(\s*)(.*)$} $line -> num space move space2 rest]} {
        return "$num$space$move {${name}}$space2$rest"
    }
    if {[regexp {^(\S+)(\s*)(.*)$} $line -> first space rest]} {
        return "$first {${name}}$space$rest"
    }
    return $line
}

# The [%eval] value for the score on PV row `row`, in White's view, with the
# row's depth: "+0.85,24", "#3", "#-2,30". "" when the row has no score.
# A row drawn with its score from Black's side carries the `blackview` tag on
# the score (the info handler sets it from the view and the side to move at the
# time), so the row is read the way it was written even after the reader
# switches the view or the engine moves on.
proc ::enginewin::rowEval {w row} {
    if {[catch { $w get $row.0 $row.end } text]} { return "" }
    lassign [split $text "\t"] depth score
    set depth [lindex [split [string trim $depth] /] 0]
    set score [string trim $score]
    set flip 0
    set tab [$w search "\t" $row.0 "$row.0 lineend"]
    if {$tab ne "" && [lsearch -exact [$w tag names "$tab + 1c"] blackview] >= 0} {
        set flip 1
    }
    if {[regexp {^([+-]?)M(\d+)$} $score -> sign n]} {
        set neg [expr {($sign eq "-") != $flip}]
        set eval [expr {$neg ? "#-$n" : "#$n"}]
    } elseif {[string is double -strict $score]} {
        if {$flip} { set score [expr {-$score}] }
        set eval [format %+.2f $score]
    } else {
        return ""
    }
    if {[string is integer -strict $depth]} { append eval ",$depth" }
    return $eval
}

# The moves, in UCI, of variation `n` of the next move, or of the main line's
# continuation when `n` is "main", at most `limit` of them (0: all). The cursor
# comes back to the branch point.
proc ::enginewin::branchUCI {n {limit 0}} {
    set moves {}
    if {$n eq "main"} {
        set steps 0
        while {![sc_pos isAt vend] && ($limit == 0 || $steps < $limit)} {
            lappend moves [sc_game info nextMoveUCI]
            sc_move forward
            incr steps
        }
        if {$steps} { sc_move back $steps }
        return $moves
    }
    if {[catch { sc_var enter $n }]} { return $moves }
    lappend moves [sc_game info previousMoveUCI]
    while {![sc_pos isAt vend] && ($limit == 0 || [llength $moves] < $limit)} {
        lappend moves [sc_game info nextMoveUCI]
        sc_move forward
    }
    sc_var exit
    return $moves
}

# After an import at the cursor: when the import added a variation (there are
# more than `countBefore`) whose moves are already in the game here - the start
# of another variation or of the main line's continuation - delete it. Returns
# {which length}, the line it duplicated ("main" or a variation number) and the
# length of the removed line, or "" when the new line was kept. The cursor is
# on the branch point before and after.
proc ::enginewin::dropDuplicateVar {countBefore} {
    set count [sc_var count]
    if {$count <= $countBefore} { return "" }
    set new [expr {$count - 1}]
    set moves [::enginewin::branchUCI $new]
    set len [llength $moves]
    if {!$len} { return "" }
    set found ""
    if {[::enginewin::branchUCI main $len] eq $moves} {
        set found main
    } else {
        for {set i 0} {$i < $new} {incr i} {
            if {[::enginewin::branchUCI $i $len] eq $moves} { set found $i ; break }
        }
    }
    if {$found eq ""} { return "" }
    sc_var enter $new
    sc_var delete
    return [list $found $len]
}

# Put the cursor `len` moves into the line dropDuplicateVar found, as the
# import would have left it on the copy.
proc ::enginewin::walkInto {which len} {
    if {$which eq "main"} {
        sc_move forward $len
        return
    }
    sc_var enter $which
    if {$len > 1} { sc_move forward [expr {$len - 1}] }
}

# A line that was already in the game takes the new score on its first move,
# when it is the engine's. On a variation that is a comment naming the engine,
# one carrying an [%eval], or none at all (a line added by clicking the PV); a
# reader's own comment is left alone. On the main line it is only a comment
# naming the engine (a line Add all lines continued the game with): the game's
# own moves keep their comments, a review's verdict and [%eval] among them.
# The cursor is on the branch point before and after.
proc ::enginewin::refreshMark {which len engine eval} {
    if {$eval eq ""} { return }
    if {$which eq "main"} {
        sc_move forward
    } elseif {[catch { sc_var enter $which }]} {
        return
    }
    set old [sc_pos getComment]
    set name [string map {"{" "(" "}" ")"} $engine]
    set ours [expr {$name ne "" && [string first $name $old] >= 0}]
    if {$which ne "main" && !$ours} {
        set ours [expr {[string trim $old] eq "" ||
                        [string first "\[%eval" $old] >= 0}]
    }
    if {$ours} {
        set new [string trim [regsub -all {\s*\[%eval\s+[^\]]*\]} $old ""]]
        if {$name ne "" && [string first $name $new] < 0} {
            set new [string trim "$new $name"]
        }
        set new [string trim "$new \[%eval $eval\]"]
        if {$new ne $old} { sc_pos setComment $new }
    }
    if {$which eq "main"} { sc_move back } else { sc_var exit }
}

# Add all the move lines to the current game.
proc ::enginewin::exportLines {id w} {
    if {[info exists ::finishgame::active] && $::finishgame::active} { return }
    # A MultiPV run keeps the completed iterations as history; only the live
    # block still carries the header tag, so that is the block to export.
    set i_line [::enginewin::firstPvLine $w]
    if {$i_line eq ""} { return }
    set engine ""
    catch { set engine $::enginewin_lastengine($id) }
    set rows {}
    while {![catch {::enginewin::getMoves $w $i_line.end} line]} {
        lassign [$w tag nextrange header "$i_line.end linestart"] is_latest
        if {$is_latest eq ""} { break }
        lappend rows [list $line [::enginewin::rowEval $w $i_line]]
        incr i_line
    }
    ::enginewin::importLines $rows $engine
}

# Add lines to the game as variations of the next move, the cursor staying put.
# `rows` is a list of {moves eval}: the moves as text ("1.e4 e5 2.Nf3"), the
# eval an [%eval] value in White's view ("+0.85,24", "#-2") or "". Each line
# carries `source` (the engine's name, or "Lichess") and its eval as a comment
# after its first move. The engine window and the Lichess cloud-eval window
# both use it.
proc ::enginewin::importLines {rows source} {
    if {[info exists ::finishgame::active] && $::finishgame::active} { return }
    if {![llength $rows]} { return }
    set location [sc_move pgn]
    ::undoFeature save
    foreach row $rows {
        lassign $row line eval
        set count [sc_var count]
        catch {sc_game import [::enginewin::markEngineLine $line $source $eval]}
        sc_move pgn $location
        # Adding the lines again at the same position does not stack copies: the
        # line already there keeps its place and takes the new score.
        set dup [::enginewin::dropDuplicateVar $count]
        if {$dup ne ""} { ::enginewin::refreshMark {*}$dup $source $eval }
    }
    ::notify::PosChanged pgnonly
}

# The live block's lines as comment text, one row per line:
# "(d24) +0.85: 2.Nc3 Nf6 3.Bc4". The score is White's view, as in [%eval].
# "" when the window shows no line.
proc ::enginewin::linesAsComment {w} {
    set i_line [::enginewin::firstPvLine $w]
    if {$i_line eq ""} { return "" }
    set rows {}
    while {![catch {::enginewin::getMoves $w $i_line.end} line]} {
        lassign [$w tag nextrange header "$i_line.end linestart"] is_latest
        if {$is_latest eq ""} { break }
        lassign [split [::enginewin::rowEval $w $i_line] ,] score depth
        set prefix ""
        if {$depth ne ""} { append prefix "(d$depth) " }
        if {$score ne ""} { append prefix "$score: " }
        # PGN comments are brace-delimited.
        lappend rows [string map {"{" "(" "}" ")"} "$prefix[string trim $line]"]
        incr i_line
    }
    return [join $rows "\n"]
}

# Right-click in the PV pane: add the live block's lines to the current move's
# comment, after any comment already there. Only when the board is on the
# position the lines were searched from: after the reader moves on, the lines
# belong to another move and nothing is copied.
proc ::enginewin::copyLinesToComment {id w} {
    if {[info exists ::finishgame::active] && $::finishgame::active} { return false }
    if {![info exists ::enginewin::pv_(pos,$id)] || $::enginewin::pv_(pos,$id) eq ""} {
        return false
    }
    if {[catch {lindex [sc_pos board $::enginewin::pv_(pos,$id) ""] 0} searched]
            || $searched ne [sc_pos board]} {
        return false
    }
    set text [::enginewin::linesAsComment $w]
    if {$text eq ""} { return false }
    set old [string trimright [sc_pos getComment]]
    ::undoFeature save
    sc_pos setComment [expr {$old eq "" ? $text : "$old\n$text"}]
    ::notify::PosChanged pgnonly
    return true
}

# Add the live block's best line to the game. The line is found through the
# header tag rather than "1.0": the history below the live block has no header
# tag, so the first tagged line is the live best line.
proc ::enginewin::exportCurrentMove {w} {
    set line [::enginewin::firstPvLine $w]
    if {$line eq ""} { return false }
    return [::enginewin::exportMoves $w "$line.0"]
}

# Sends a SetOptions message to the engine if an option's value is different.
proc ::enginewin::changeOption {id name widget_or_value} {
    set restart [expr {[::enginewin::stateFollow $id] || [::enginewin::stateLocked $id]}]
    set idx [::enginecfg::findOption $id $name]
    if {[winfo exists $widget_or_value]} {
        set changed [::enginecfg::setOptionFromWidget $id $idx $widget_or_value]
    } else {
        set changed [::enginecfg::setOption $id $idx $widget_or_value]
    }
    if {$changed} {
        # These controls have no config frame of their own, and the frame's close
        # is what writes a UCI option to engines.dat: a value changed here was
        # sent to the engine and then forgotten at exit. Persist the row so the
        # next start applies what this one was told.
        set value $widget_or_value
        if {[winfo exists $widget_or_value]} { catch { set value [$widget_or_value get] } }
        catch { ::enginecfg::rememberOption $id $idx $value }
    }
    if {$changed && $restart} {
        set ply [expr {[sc_var level] ? -1 : [sc_pos location]}]
        ::enginewin::sendPosition $id $::enginewin::m_(position,$id) $ply
    }
}

# Sets the current state of the engine and updates the relevant buttons.
# The first part is the USER-REQUESTED MODE:
#    - paused:   The engine is not analyzing
#    - follow:   The engine analyzes the current board position
#    - locked:   The engine remains fixed on a specific position
# The second part is the ENGINE STATUS:
#    - closed:   The engine process is not running (connection closed)
#    - deceased: The engine process terminated unexpectedly
#    - idle:     The engine is idle and waiting for a task
#    - done:     The engine has completed its assigned task (e.g., reached the depth/time limit).
#    - run:      The engine is currently analyzing
#
# | engState             | startStop | lock | addbestmove | addlines | limits |
# |----------------------|-----------|------|-------------|----------|--------|
# | paused.closed        | D         | D    | D           | D        | D      |
# | paused.deceased      | D         | D    | D           | D        | D      |
# | paused.idle          |           | D    |             |          |        |
# | follow.idle          | U         |      |             |          |        |
# | follow.done          | U         |      |             |          | P      |
# | follow.run           | P         |      |             |          |        |
# | follow.done.autorun  | P         |      |             | P        | P      |
# | follow.idle.autorun  | P         |      |             | P        |        |
# | locked.run           | P         | P    |             |          |        |
# | locked.idle          | U         | P    |             |          |        |
# | locked.done          | U         | P    |             |          | P      |
#
# newState can contain "*" as a placeholder for the old corresponding part.
proc ::enginewin::changeState {id newState} {
    # Handle pattern with * placeholder
    if {[string first * $newState] >= 0} {
        set newState [join [lmap new [split $newState .] old [split $::enginewin::engState($id) .] {
            set v [expr {$new eq "*" ? $old : $new}]
            expr {$v eq "" ? [continue] : $v}
        }] .]
    }

    if {$::enginewin::engState($id) eq $newState} { return }

    set buttons {
        btn.addbestmove {}
        btn.addlines    {}
        btn.autorun     {*autorun user1   * !user1}
        btn.lock        {l* pressed   * !pressed}
        btn.startStop   {p* {!pressed !user1}   *run {pressed !user1}   * {!pressed user1}}
    }
    set w .engineWin$id
    if { [info exists ::enginewin::pgnviewer($id)] && $::enginewin::pgnviewer($id) } {
        set w .pv$::enginewin::pgnviewer($id).engineWin$id
    }
    set closed [string match *sed $newState]
    foreach {btn btnspec} $buttons {
        if {$closed} {
            $w.$btn configure -state disabled
            $w.$btn state {!pressed !user1}
        } else {
            $w.$btn configure -state normal
            foreach {p s} $btnspec {
                if {[string match $p $newState]} {
                    $w.$btn state $s
                    break
                }
            }
        }
    }

    # Play from here is offered while the engine is stopped: starting it is
    # this mode's job. While a session is active the button stays live so the
    # same click can end it; when the engine is running for analysis it is
    # disabled.
    if {[winfo exists $w.btn.playfromhere]} {
        # Decide from the state being entered, not the one being left. Starting
        # the engine passes through paused.* -> follow.*: reading the old
        # paused state there would cancel the play session that just started it.
        set newFollow [string match f* $newState]
        set newLocked [string match l* $newState]
        set newPaused [string match p* $newState]
        if {[::enginewin::playActive $id] && ($closed || $newLocked || $newPaused)} {
            ::enginewin::playStop $id 0
        }
        if {[::enginewin::playActive $id]} {
            $w.btn.playfromhere configure -state normal
            catch { $w.btn.playfromhere state pressed }
        } elseif {$closed || $newFollow || $newLocked} {
            $w.btn.playfromhere configure -state disabled
        } else {
            # The engine is stopped (paused.closed included): this mode starts it.
            $w.btn.playfromhere configure -state normal
        }
    }

    if {![string match f* $newState]} {
        if {[string match p* $newState]} {
            $w.btn.lock configure -state disabled
        }
        ::chart::moveCursorLine $w.chart.canvas ""
        # Mirror cursor hide to PGN viewer chart
        if {$::enginewin::pgnviewer($id)} {
            set pvCanvas .pv$::enginewin::pgnviewer($id).c
            if {[winfo exists $pvCanvas]} { ::chart::moveCursorLine $pvCanvas "" }
        }
        if { $::enginewin::pgnviewer($id) } {
            ::pgnviewer::EngineBestMove $::enginewin::pgnviewer($id) $id "" "" [::enginewin::getEngineColor 1 1]
            ::pgnviewer::EngineBestMove $::enginewin::pgnviewer($id) $id "" "" [::enginewin::getEngineColor 1 2]
            ::pgnviewer::EngineBestMove $::enginewin::pgnviewer($id) $id "" "" [::enginewin::getEngineColor 1 3]
        } else {
if {[array exists ::enginewin::pvBestMove]} {
    foreach key [array names ::enginewin::pvBestMove "$id,*"] {
        unset ::enginewin::pvBestMove($key)
    }
}
            ::notify::EngineBestMove $id "" "" {}
            ::notify::EngineBestMove $id "" "" {}
            ::notify::EngineBestMove $id "" "" {}
        }
    } elseif {$::enginewin::engState($id) in {paused.idle paused.closed}} {
        ::enginewin::toggleConfigPane $id hide
    }
    set ::enginewin::engState($id) $newState
    # An engine that has just started, stopped or died changes what the review
    # buttons can do. Guarded: the window may not have its bar yet.
    catch { ::enginewin::reviewRefresh $id }
}

proc ::enginewin::stateFollow {id} {string match f* $::enginewin::engState($id)}
proc ::enginewin::stateLocked {id} {string match l* $::enginewin::engState($id)}
proc ::enginewin::statePaused {id} {string match p* $::enginewin::engState($id)}

proc ::enginewin::getEngineColor {id pv} {
    array set color {
        1 "#ff0000"  2 "#ff4000"  3 "#ff4040"
        4 "#00ff00"  5 "#40ff00"  6 "#40ff40"
        7 "#0000ff"  8 "#4000ff"  9 "#4040ff"
       10 "#ffff00" 11 "#ffff40" 12 "#ffff80"
    }
    set id [expr {($id-1) * 3 + $pv}]
    if { $id > 12 } { set id 1 }
    return $color($id)
}

# If any, closes the connection with the current engine.
# If "config" is not "" opens a connection with a new engine.
# The protocols ::engine::connect tries for a preset's protocol field.
# A preset marked UCI is spoken to in UCI only. Trying xboard as well, 2 s
# after "uci" went unanswered, is for a new preset whose protocol is not yet
# known (it is saved once the engine answers): an engine known to be UCI that
# is merely slow to answer - an e-board driver still reaching its board -
# would be sent "xboard" and "protover 2", and Graham O'Neill's drivers then
# switch to xboard mode. A preset that is really xboard can be set so in its
# Protocol field.
proc ::enginewin::protocolFor {uci} {
    switch -- $uci {
        0 { return "xboard" }
        1 { return "uci" }
        2 { return "network" }
        3 { return "cloud" }
        default { return [list uci xboard] }
    }
}

proc ::enginewin::connectEngine {id enginename} {
    ::enginewin::playStop $id
    ::engine::close $id
    ::stored_eval::clear $id
    ::enginewin::updateDisplay $id ""
    ::enginewin::updateOptions $id ""
    ::enginewin::changeState $id paused.closed
    ::enginewin::rapidProgressEnd $id

    set ::enginewin::pv_(depths,$id) [dict create]
    # The seeded markers belong to the same chart as the depths: a new engine
    # must not inherit them, or Autorun would skip a ply nothing has searched.
    set ::enginewin::pv_(seeded,$id) [dict create]
    set ::enginewin::pv_(pos,$id) ""
    set ::enginewin::pv_(limits,$id) ""
    set ::enginewin::pv_(btm,$id) 0
    set ::enginewin::pv_(ply,$id) ""
    set ::enginewin::pv_(postponed,$id) ""

    set config [::enginecfg::get $enginename]
    lassign $config name cmd args wdir elo time _ uci options
    ::enginewin::updateEngineName $id $name

    set configFrame .engineWin$id.config.options
    if { [info exists ::enginewin::pgnviewer($id)] && $::enginewin::pgnviewer($id) } {
        set configFrame .pv$::enginewin::pgnviewer($id).engineWin$id.config.options
    }
    set netport [::enginecfg::resetConfigOptions $id $configFrame $config]

    if {$config eq ""} { return }
    
    # Save accumulated PVs from the previous session before clearing
    ::enginewin::saveAccumulatedPVs $id

    update idletasks

    set protocol [::enginewin::protocolFor $uci]
    if {[catch {
        if {$protocol ne "cloud" && $wdir != "" && $wdir != "."} {
            set oldwdir [pwd]
            cd $wdir
        }
        ::engine::connect $id [list ::enginewin::callback $id] $cmd $args $protocol
        if {[info exists oldwdir]} {
            cd $oldwdir
        }
    } errorMsg]} {
        return [::enginewin::callback $id [list InfoDisconnected [list $errorMsg]]]
    }

    if {[catch { ::enginecfg::setupNetd $id $netport }]} {
        ERROR::MessageBox
    }

    # The review's own row in element 8 (the cloud pre-pass switch) is not a
    # UCI option and is never sent: a setoption for a name the engine does not
    # advertise is ignored at best and a lie in the engine's log at worst. Filter
    # BEFORE the emptiness check: a preset whose only stored row is that switch
    # filters down to nothing, and a SetOptions with an empty list reaches
    # ::uci::sendOptions without its data argument.
    set options [::engine::uciOptions $options]
    if {[llength $options]} {
        ::engine::send $id SetOptions $options
    }
    # Send a NewGame message to receive InfoReady when the engine completes the initialization.
    ::engine::send $id NewGame [list {}]
    # But also schedule a NewGame message, that depends on the position, when the engine starts.
    set ::enginewin::m_(newgame,$id) true
}

# A tool can watch one window's engine messages. The EPD pass drives a window
# and has to know the exact moment a position's search ends, so it is told here
# instead of polling the arrays below. The script runs as
# {*}$script $id $type $msgData, after the window has taken the message, so a
# watcher reading pvBestMove or the pv_ array sees what is on screen. The same
# shape as ::rapid_annotate::record, which the display calls.
proc ::enginewin::watch {id script} {
    set ::enginewin::watch_($id) $script
    return
}

proc ::enginewin::unwatch {id} {
    unset -nocomplain ::enginewin::watch_($id)
    return
}

# Autorun is a pass over the game's main line; an EPD pass drives the same
# window one position at a time, and a queued scan would keep answering
# positions the pass did not ask for. The EPD pass turns Autoscan off for its
# run and puts it back afterwards. The saved value lives on the window, so a
# second Off before a restore does not lose the reader's setting.
proc ::enginewin::autorunOff {id} {
    if {![info exists ::enginewin_autorun($id)]} { return }
    if {[info exists ::enginewin::m_(autorunSaved,$id)]} { return }
    set ::enginewin::m_(autorunSaved,$id) $::enginewin_autorun($id)
    set ::enginewin_autorun($id) {{}}
    # The lit button is the reader's cue that a scan is running.
    catch { [::enginewin::reviewWindow $id].btn.autorun state !user1 }
    return
}

proc ::enginewin::autorunRestore {id} {
    if {![info exists ::enginewin::m_(autorunSaved,$id)]} { return }
    set ::enginewin_autorun($id) $::enginewin::m_(autorunSaved,$id)
    unset ::enginewin::m_(autorunSaved,$id)
    if {[lindex $::enginewin_autorun($id) 0] ne ""} {
        catch { [::enginewin::reviewWindow $id].btn.autorun state user1 }
    }
    return
}

# The EPD pass searches every position for the time its own dialog asks for,
# not for the window's depth or time limit. It borrows the window's limits for
# the run instead of hiding the search behind them: the toolbar shows the
# budget, so the reader sees the job that is running. The held flag keeps a
# stray focus-out in the toolbar from saving the borrowed values to the engine
# preset, which is the reader's setting, not the pass's.
proc ::enginewin::holdLimits {id limits} {
    if {[info exists ::enginewin::m_(limitsHeld,$id)]} { return "" }
    set saved [list $::enginewin::depth($id) $::enginewin::movetime($id)]
    set ::enginewin::m_(limitsHeld,$id) 1
    catch { set ::enginewin::depth($id) [dict get $limits depth] }
    catch { set ::enginewin::movetime($id) [dict get $limits movetime] }
    return $saved
}

proc ::enginewin::releaseLimits {id saved} {
    unset -nocomplain ::enginewin::m_(limitsHeld,$id)
    if {![llength $saved]} { return }
    catch { set ::enginewin::depth($id) [lindex $saved 0] }
    catch { set ::enginewin::movetime($id) [lindex $saved 1] }
    return
}

# The window is being destroyed. A watcher that is waiting on an answer must not
# wait for one that can never come: it is told, before it is released.
proc ::enginewin::watcherGone {id} {
    if {![info exists ::enginewin::watch_($id)]} { return }
    catch { {*}$::enginewin::watch_($id) $id "InfoWindowClosed" {} }
    return
}

# Receive the engine's messages
proc ::enginewin::callback {id msg} {
    variable pv_
    set configFrame .engineWin$id.config.options
    if { [info exists ::enginewin::pgnviewer($id)] && $::enginewin::pgnviewer($id) } {
        set configFrame .pv$::enginewin::pgnviewer($id).engineWin$id.config.options
    }
    lassign $msg msgType msgData
    switch $msgType {
        "InfoConfig" {
            ::enginewin::updateOptions $id $msgData
            set renamed [::enginecfg::updateConfigOptions $id $configFrame $msgData]
            if {$renamed ne ""} {
                ::enginewin::updateEngineName $id $renamed
            }
            ::enginewin::changeState $id *.idle
            ::enginewin::eboardIdentified $id
        }
        "InfoGo" {
            lassign $msgData pv_(pos,$id) pv_(limits,$id)
            lassign [blackToMove $pv_(pos,$id)] pv_(btm,$id) n_ply
            if {$::enginewin::m_(posPly,$id) ne "" && $pv_(pos,$id) eq $::enginewin::m_(position,$id)} {
                set pv_(ply,$id) $::enginewin::m_(posPly,$id)
                if {$pv_(ply,$id) < 0} { set pv_(ply,$id) "" }
                set ::enginewin::m_(posPly,$id) ""
                ::enginewin::changeState $id *.run
                set cw .engineWin$id
                if { [info exists ::enginewin::pgnviewer($id)] && $::enginewin::pgnviewer($id) } {
                    set cw .pv$::enginewin::pgnviewer($id).engineWin$id
                }
                ::chart::moveCursorLine $cw.chart.canvas $pv_(ply,$id)
                # Mirror cursor to PGN viewer chart
                if {[info exists ::enginewin::pgnviewer($id)] && $::enginewin::pgnviewer($id)} {
                    set pvCanvas .pv$::enginewin::pgnviewer($id).c
                    if {[winfo exists $pvCanvas]} { ::chart::moveCursorLine $pvCanvas $pv_(ply,$id) }
                }
            } else {
                ::enginewin::changeState $id *.*.autorun
                set pv_(ply,$id) [inMainLine $::enginewin::m_(mainLine,$id) $pv_(pos,$id) $n_ply]
            }
        }
        "InfoPV" {
            if {$pv_(pos,$id) eq $::enginewin::m_(position,$id)} {
                ::enginewin::updateDisplay $id $msgData
            }
            ::enginewin::updateChart $id $msgData
        }
        "InfoBestMove" {
            # Whether the answer is for the position on screen; read before the
            # bookkeeping below sends the next search.
            set onScreen [expr {$pv_(pos,$id) eq $::enginewin::m_(position,$id)}]
            # The limits this search was started with
            set expectedLimits [::enginelimits::goLimits [::enginewin::playSearchLimits $id]]
            if {$pv_(limits,$id) eq $expectedLimits
                && $pv_(pos,$id) eq $::enginewin::m_(position,$id)} {
                ::enginewin::saveAccumulatedPVs $id
                ::enginewin::changeState $id *.done
            }
            if {![::enginewin::analyzeMainLine $id]} {
                # The Autoscan pass is over: the pane's rapid job ends with the
                # last answer rather than staying live until a new game.
                ::enginewin::rapidProgressEnd $id
                ::enginewin::changeState $id *.*
                if {$pv_(postponed,$id) ne ""} {
                    ::enginewin::sendPosition $id $::enginewin::m_(position,$id) $pv_(postponed,$id)
                }
            }
            ::enginewin::playDone $id
            if {[::enginewin::isEboard $id]} {
                # The move the player made on the board. Idle, not now: adding
                # it sends the next position to this engine, from inside the
                # engine's own reply.
                after idle [list ::enginewin::eboardMove $id \
                    [lindex $msgData 0] $::enginewin::m_(position,$id) $onScreen]
            }
        }
        "InfoEboard" {
            after idle [list ::enginewin::eboardNav $id {*}$msgData]
        }
        "InfoReady" {
            ::enginecfg::autoSaveConfig $id $configFrame true
            ::enginewin::saveAccumulatedPVs $id
            ::enginewin::changeState $id *.idle
            # Trigger initial stored eval lookup for current position
            after idle [list ::enginewin::updateStoredEvalDisplay $id]
        }
        "InfoDisconnected" {
            ::enginewin::updateOptions $id ""
            ::enginecfg::autoSaveConfig $id $configFrame false
            ::enginecfg::updateConfigOptions $id $configFrame {}
            ::enginewin::changeState $id paused.deceased
            ::enginewin::rapidProgressEnd $id
            lassign $msgData errorMsg
            if {$errorMsg eq ""} {
                set errorMsg "The connection with the engine terminated unexpectedly."
            }
            tk_messageBox -icon warning -type ok -parent . -message $errorMsg
        }
    }
    # A watcher (the EPD pass) is told after the window has taken the message,
    # so the arrays it reads are the ones on screen. A message from a search it
    # did not ask for is its own to ignore, by position.
    if {[info exists ::enginewin::watch_($id)]} {
        catch { {*}$::enginewin::watch_($id) $id $msgType $msgData }
    }
}

# The engine has just said who it is. The first position was sent before
# that, while the window took a driver for an engine: with a game loaded,
# Autoscan queued a timed search of the game's last unevaluated position,
# which the board would show. For a driver the position on the screen
# replaces it (a new Go replaces a queued one; see ::engine::send).
proc ::enginewin::eboardIdentified {id} {
    if {[::enginewin::isEboard $id]} {
        ::enginewin::onPosChanged $id
    }
}

# True when the window's engine uses the cloud protocol (Lichess Cloud / ChessDB).
proc ::enginewin::isCloud {id} {
    return [expr {[info exists ::engconn(protocol_$id)] && $::engconn(protocol_$id) eq "cloud"}]
}

# True when the window's engine is an e-board driver (see ::uci::parseline).
# Only a window that follows the main game drives it: a PGN viewer's engine
# pane shows another game, and a move on the board is a move in this one.
proc ::enginewin::isEboard {id} {
    if {[info exists ::enginewin::pgnviewer($id)] && $::enginewin::pgnviewer($id)} {
        return 0
    }
    return [::engine::state $id eboard 0]
}

# Guided replay. The driver lights the move that led to the position it is
# sent; once that move has been made on the board it reports the board's
# placement. If that is the position on the screen, the game steps to its next
# move, which the board then lights: a game is replayed on the board at the
# player's own pace. eboardGuidePause, in seconds, is a time to think before
# the next move is lit. A report that does not match (the screen moved on in
# the meantime, or a piece is on the wrong square) changes nothing.
if {![info exists ::enginewin::eboardGuide]} { set ::enginewin::eboardGuide 1 }
if {![info exists ::enginewin::eboardGuidePause]} { set ::enginewin::eboardGuidePause 0 }
if {![info exists ::enginewin::eboardGuidePauseAnnotated]} { set ::enginewin::eboardGuidePauseAnnotated 1 }
if {![info exists ::enginewin::eboardSoundPollMs]} { set ::enginewin::eboardSoundPollMs 100 }
if {![info exists ::enginewin::eboardSoundWaitCapMs]} { set ::enginewin::eboardSoundWaitCapMs 5000 }
# Cancels any pending guided-replay step for @p id and invalidates callbacks
# already queued for an earlier game or position.
proc ::enginewin::eboardCancelGuide {id} {
    incr ::enginewin::guideGen($id)
    if {[info exists ::enginewin::guideTimer($id)]} {
        catch { after cancel $::enginewin::guideTimer($id) }
        unset -nocomplain ::enginewin::guideTimer($id)
    }
}

proc ::enginewin::eboardPlaced {id placement} {
    if {!$::enginewin::eboardGuide} { return }
    ::enginewin::eboardCancelGuide $id
    set gen $::enginewin::guideGen($id)
    set pause $::enginewin::eboardGuidePause
    if {[string is double -strict $pause] && $pause > 0} {
        set ::enginewin::guideTimer($id) [after [expr {int($pause * 1000)}] \
            [list ::enginewin::eboardGuideStep $id $placement "" $gen]]
    } else {
        ::enginewin::eboardGuideStep $id $placement "" $gen
    }
}

# True when the current position carries an annotation mark or a comment that
# ::utils::sound::CuesFor recognizes (so [%...] metadata alone does not stop
# guided replay).
proc ::enginewin::eboardPosAnnotated {} {
    if {![llength [info commands ::utils::sound::CuesFor]]} { return 0 }
    set nags {}
    set comment ""
    catch { set nags [sc_pos getNags] }
    catch { set comment [sc_pos getComment] }
    return [expr {[llength [::utils::sound::CuesFor $nags $comment]] > 0}]
}

# The step itself. After a pause the window, the switch, the game or the screen
# may have changed, so all of it is checked again here. Holds on an annotated
# move when eboardGuidePauseAnnotated is on, and waits up to
# eboardSoundWaitCapMs for queued annotation cues to finish so ::move::Forward
# does not cut them off.
proc ::enginewin::eboardGuideStep {id placement {deadline ""} {gen ""}} {
    unset -nocomplain ::enginewin::guideTimer($id)
    if {$gen ne "" && [info exists ::enginewin::guideGen($id)]
        && $gen != $::enginewin::guideGen($id)} { return }
    if {!$::enginewin::eboardGuide || ![::engine::connected $id]
        || ![::enginewin::stateFollow $id] || ![::enginewin::isEboard $id]} { return }
    if {[lindex [split [sc_pos fen]] 0] ne $placement} { return }
    if {$::enginewin::eboardGuidePauseAnnotated && [::enginewin::eboardPosAnnotated]} {
        return
    }
    if {[llength [info commands ::utils::sound::CuePending]]
        && [::utils::sound::CuePending]} {
        set now [clock milliseconds]
        if {$deadline eq ""} {
            set deadline [expr {$now + $::enginewin::eboardSoundWaitCapMs}]
        }
        if {$now < $deadline} {
            set ::enginewin::guideTimer($id) [after $::enginewin::eboardSoundPollMs \
                [list ::enginewin::eboardGuideStep $id $placement $deadline $gen]]
            return
        }
    }
    # As the Forward button: at a move with variations it shows them and waits
    # for a choice (on the screen, or a move made on the board), and against an
    # engine the game's own mode decides.
    ::move::Forward
}

# The presets whose engine window is running an e-board driver. Play vs. Engine
# reads it so that it doesn't offer a board that is already in use as the
# opponent (see ::sergame::avoidEboard).
proc ::enginewin::eboardEngines {} {
    set names {}
    foreach id [array names ::enginewin::engState] {
        if {[catch {::enginewin::isEboard $id} eboard] || !$eboard} { continue }
        if {[info exists ::enginecfg::engConfig_$id]} {
            lappend names [lindex [set ::enginecfg::engConfig_$id] 0]
        }
    }
    return $names
}

# A move made on the e-board, reported by the driver as its bestmove for
# @p position. It goes in the way a move made with the mouse does (addMoveUCI):
# the next move of the game is followed rather than added again, so replaying a
# game on the board walks through it, and a game against an engine or on FICS
# hears the move as the player's.
proc ::enginewin::eboardMove {id move position onScreen} {
    if {![::engine::connected $id] || ![::enginewin::stateFollow $id]} { return }
    if {$onScreen && $move ni {"" 0000 (none) null}
        && [sc_game UCI_currentPos] eq $position} {
        if {[catch {addMoveUCI $move} ok] == 0 && $ok} { return }
        # The board and the game disagree: the move is not legal here.
        catch { ::utils::sound::PlaySound sound_alert }
    }
    # Nothing was added, so no new position will be sent: the driver has
    # answered and would wait for nothing. Send the position again.
    ::enginewin::onPosChanged $id
}

# The driver's navigation commands: "move start" and "move back N".
proc ::enginewin::eboardNav {id cmd count} {
    if {![::engine::connected $id] || ![::enginewin::stateFollow $id]
        || ![::enginewin::isEboard $id]} { return }
    if {$cmd eq "placed"} {
        ::enginewin::eboardPlaced $id $count
        return
    }
    set before [sc_game UCI_currentPos]
    switch -- $cmd {
        start { ::move::Start }
        back  { ::move::Back $count }
    }
    if {[sc_game UCI_currentPos] eq $before} {
        ::enginewin::onPosChanged $id
    }
}

# Save the accumulated engine PV data for multi-arrow display.
# Called before sending a new position or when the engine stops.
proc ::enginewin::saveAccumulatedPVs {id} {
    set fen $::enginewin::m_(currentFen,$id)
    if {$fen eq ""} { return }

    set pvs $::enginewin::m_(currentPVs,$id)
    if {[llength $pvs] == 0} { return }

    set line1Depth $::enginewin::m_(currentDepth,$id)
    if {$line1Depth == 0} { return }

    # UCI engines report scores from side-to-move's perspective.
    # Normalize to White's perspective (matching Lichess convention).
    set sideToMove [lindex [split $fen] 1]
    if {$sideToMove eq "b"} {
        set normalizedPVs {}
        foreach pv $pvs {
            lassign $pv multipv score score_type pv_uci
            set score [expr {-$score}]
            lappend normalizedPVs [list $multipv $score $score_type $pv_uci]
        }
        set pvs $normalizedPVs
    }

    # Store the PVs in the stored_eval database
    set fenKey [::stored_eval::fenKey $fen]
    ::stored_eval::store $id $fenKey $line1Depth "engine" $pvs

    # Clear accumulated data
    set ::enginewin::m_(currentPVs,$id) {}
    set ::enginewin::m_(currentDepth,$id) 0
}

# Sends a position to an engine.
# When the engine replies with an InfoGo message the state will change to "run".
proc ::enginewin::sendPosition {id position plyInMainLine} {
    variable m_
    # Save accumulated PVs for the previous position before clearing
    ::enginewin::saveAccumulatedPVs $id
    
    set ::enginewin::pv_(postponed,$id) ""
    ::enginewin::updateDisplay $id ""
    # Clear stored PV lines for multi-arrow display
    set ::enginewin::m_(pvlines,$id) {}
    set ::enginewin::m_(currentPVs,$id) {}
    set ::enginewin::m_(currentDepth,$id) 0
    if {$m_(newgame,$id)} {
        set m_(newgame,$id) false
        ::engine::send $id NewGame [list analysis post_pv post_wdl [sc_game variant]]
        set oldMainLine [expr {[info exists m_(mainLine,$id)] ? $m_(mainLine,$id) : ""}]
        set m_(mainLine,$id) [sc_game UCI_mainLine]
        if { [info exists ::enginewin::pgnviewer($id)] && $::enginewin::pgnviewer($id) } {
            set m_(mainLine,$id) [::pgnviewer::getMainline $::enginewin::pgnviewer($id)]
        }
        set w .engineWin$id
        if { [info exists ::enginewin::pgnviewer($id)] && $::enginewin::pgnviewer($id) } {
            set w .pv$::enginewin::pgnviewer($id).engineWin$id
        }
        if {$oldMainLine eq ""} {
            ::enginewin::clearChart_ $w.chart.canvas [expr {[llength $m_(mainLine,$id)] - 1}]
        }
        # Mirror disabled: the embedded engine window handles chart/display.
        # if {$::enginewin::pgnviewer($id)} {
        #     set pvN $::enginewin::pgnviewer($id)
        #     set pvCanvas .pv$pvN.c
        #     if {[winfo exists $pvCanvas]} {
        #         ::chart::clear $pvCanvas [expr {[llength $m_(mainLine,$id)] - 1}]
        #         if {[lsearch [.pv$pvN.p panes] $pvCanvas] == -1} {
        #             .pv$pvN.p add $pvCanvas -weight 0
        #         }
        #     }
        # }
        set ::enginewin::pv_(depths,$id) [dict create]
        set ::enginewin::pv_(seeded,$id) [dict create]
        set ::enginewin::pv_(postponed,$id) $plyInMainLine
        # What the game already knows, before any engine starts. This has to
        # come AFTER the depth reset above: the seeded markers are what
        # analyzeMainLine tests before it queues a position, so seeding earlier
        # would let Autorun re-search - and overwrite - a stored score.
        catch { ::enginewin::seedChart $id }
    }
    set m_(position,$id) $position
    set m_(posPly,$id) ""
    # Update current FEN for PV tracking
    set ::enginewin::m_(currentFen,$id) [sc_pos fen]
    if {$::enginewin::pv_(postponed,$id) eq "" || ![analyzeMainLine $id]} {
        set ::enginewin::pv_(postponed,$id) ""
        set m_(posPly,$id) $plyInMainLine
        # Limits come from the engine preset, with the legacy globals as fallback;
        # a Play-from-here session overrides both with its own dialog values.
        set limits [::enginelimits::goLimits [::enginewin::playSearchLimits $id]]
        ::engine::send $id Go [list $position $limits]
    }
}

# Searches for unevaluated positions in the main line.
# Returns 0 if all positions have been evaluated, otherwise, returns 1 and
# starts analyzing the last unevaluated position.
proc ::enginewin::analyzeMainLine {id} {
    # An e-board shows the position it is sent: Autoscan would walk the board
    # through every earlier position of the game, each with a time limit.
    if {[lindex $::enginewin_autorun($id) 0] eq ""
        || [::enginewin::isEboard $id]
        || [::enginewin::stateLocked $id]} { return 0 }

    upvar ::enginewin::pv_(depths,$id) depths
    upvar ::enginewin::pv_(seeded,$id) seeded
    if {![info exists seeded]} { set seeded [dict create] }
    set i [llength $::enginewin::m_(mainLine,$id)]
    while {[incr i -1] >= 0} {
        if {![dict exists $depths $i] && ![dict exists $seeded $i] \
            && $i ne $::enginewin::pv_(postponed,$id)} {
            dict set depths $i 0
            set uci_pos [join [lrange $::enginewin::m_(mainLine,$id) 0 $i]]
            set uci_pos [string range $uci_pos [string last "position" $uci_pos] end]
            ::engine::send $id Go [list $uci_pos $::enginewin_autorun($id)]
            return 1
        }
    }
    return 0
}

# Write the autorun button style before any window exists; ::configure_style
# and createButtonsBar keep it in step with the theme.
catch { ::enginewin::Style }
