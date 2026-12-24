# Copyright (C) 2026 Hugh Whelan
# SPDX-License-Identifier: GPL-2.0-or-later
#
# review_coach.tcl -- the facts a coach may use, and the prompts built from them.
#
# The deterministic half: every claim it makes about a position comes from
# ::facts::forMove (comment_facts.tcl), and every claim about the game as a
# whole comes from the deterministic report (review_report.tcl). Nothing here
# calls a model, a network or the engine, so all of it is testable in tclsh.
#
# The prompt texts turn those facts into a request. The model reasons freely over
# the fact block for its subject - a larger model reasons better - and the block
# is what its prose may ASSERT: a reply that names a move, a number or a phase
# the block does not carry is a failed request, not text to fix up. The shape is
# a short task, hard rules ("use only FACTS; never name what is not there"), and
# the FACTS block last. The constraint is grounding, not capability.
#
# The queue that sends the prompts, and the prose that comes back, are the next
# slice, not this file.
#
# The summary and phase facts, and the prompt texts, are adapted from David
# Crandall's "game-review" plugin (15_cr_llm.tcl and 17_cr_facts.tcl), which is
# GPL-2.0-or-later like this project and the reference for this layer rather
# than a runtime dependency. The move facts themselves are comment_facts.tcl,
# itself derived from Patzer's comment_facts and carrying its MIT notice. The
# file-by-file record is docs/third-party-notices.md.
#
namespace eval ::reviewcoach {
    # The whole-game request in flight, and whether the reader has dropped it.
    # A batch is one request for a game's questions and it does not go through the
    # per-question queue, so it owns its own token: without one, Cancel found no
    # prose job to stop and the answer still arrived after the run had closed.
    variable batchToken ""
    variable batchCancelled 0
    # The batch is the coach's usual path - any game with more than one question -
    # so a gateway that blinks for a second used to cost the whole review's prose.
    # These are the attempt, when it began, and the backoff timer that has not
    # fired yet; the policy itself is ::reviewprose's, the same one the
    # per-question queue uses.
    variable batchAttempt 0
    variable batchStarted 0
    variable batchTimer ""
}

proc ::reviewcoach::gameNumber {} {
    if {[catch { sc_game number } n]} { return "" }
    return $n
}

# Load what the facts and report need when the caller has not.
if {[llength [info commands ::chessboard::fromFen]] == 0} {
    foreach f [list [file join $::scidTclDir utils chessboard.tcl] \
                   [file join [file dirname [info script]] .. utils chessboard.tcl]] {
        if {[file exists $f]} { catch { source -encoding utf-8 $f } ; break }
    }
}
if {[llength [info commands ::facts::forMove]] == 0} {
    foreach f [list [file join $::scidTclDir tools comment_facts.tcl] \
                   [file join [file dirname [info script]] comment_facts.tcl]] {
        if {[file exists $f]} { catch { source -encoding utf-8 $f } ; break }
    }
}
if {[llength [info commands ::reviewreport::sideSummary]] == 0} {
    foreach f [list [file join $::scidTclDir tools review_report.tcl] \
                   [file join [file dirname [info script]] review_report.tcl]] {
        if {[file exists $f]} { catch { source -encoding utf-8 $f } ; break }
    }
}
if {[llength [info commands ::commentcolors::wrap]] == 0} {
    foreach f [list [file join $::scidTclDir tools comment_colors.tcl] \
                   [file join [file dirname [info script]] comment_colors.tcl]] {
        if {[file exists $f]} { catch { source -encoding utf-8 $f } ; break }
    }
}

proc ::reviewcoach::balanceWord {cpWhite} {
    set a [expr {abs($cpWhite)}]
    if {$a < 100} { return "level" }
    set who [expr {$cpWhite > 0 ? "White" : "Black"}]
    if {$a < 300} { return "$who somewhat better" }
    if {$a < 600} { return "$who clearly better" }
    if {$a < 1000} { return "$who winning" }
    return "$who completely winning"
}

# The words a game's play is described by. The argument is the PERFORMANCE
# rating - what this game's moves suggest - never the rating the PGN carries:
# repeating a player's own rating back at him is not a description of his play.
# (::reviewreport::sideSummary's `rating` is exactly that number, and it is the
# same one the report prints, so the prose and the header cannot disagree.)
#
# The bands are the review's vocabulary, not measured strata: they are round
# numbers on the rating scale, seven of them, and the calibration study samples
# its corpus by these same bands so that a table fitted on it speaks about the
# population the words name.
proc ::reviewcoach::levelBand {elo} {
    # A side the report could not rate has no band, and the callers may pass it
    # as "" as well as 0: comparing "" raises in expr, which would fail the whole
    # facts document over one missing line.
    if {![string is integer -strict $elo] && ![string is double -strict $elo]} { return "" }
    if {$elo <= 0} { return "" }
    if {$elo < 800}  { return "beginner" }
    if {$elo < 1200} { return "improver" }
    if {$elo < 1600} { return "club player" }
    if {$elo < 2000} { return "advanced club player" }
    if {$elo < 2200} { return "expert" }
    if {$elo <= 2400} { return "master" }
    return "grandmaster"
}

# The coaching figures, from the mover's point of view. The model never sees
# these as numbers; they weight and select what the FACTS describe.
proc ::reviewcoach::_cpSwing {m} {
    if {![dict exists $m player_before] || [dict get $m player_before] eq ""} { return 0.0 }
    if {![dict exists $m player_after] || [dict get $m player_after] eq ""} { return 0.0 }
    return [expr {[dict get $m player_before] - [dict get $m player_after]}]
}

proc ::reviewcoach::_winSwing {m} {
    if {![dict exists $m player_before] || [dict get $m player_before] eq ""} { return 0.0 }
    if {![dict exists $m player_after] || [dict get $m player_after] eq ""} { return 0.0 }
    return [expr {[::reviewreport::winPct [dict get $m player_before]] - [::reviewreport::winPct [dict get $m player_after]]}]
}

proc ::reviewcoach::contestion {evalWhite} {
    set a [expr {abs($evalWhite)}]
    if {$a <= 200} { return 1.0 }
    if {$a >= 800} { return 0.0 }
    return [expr {(800 - $a) / 600.0}]
}

proc ::reviewcoach::_significance {m} {
    # A move with no eval is not a scored move: it has no balance to weigh its
    # swing by, and its swing is 0 anyway (`_winSwing`), so it scores 0 rather
    # than raising on an empty figure.
    set ev 0
    if {[dict exists $m eval_before_cp] && [dict get $m eval_before_cp] ne ""} {
        set ev [dict get $m eval_before_cp]
    }
    return [expr {[_winSwing $m] * [contestion $ev]}]
}

proc ::reviewcoach::_bySignificance {moves limit} {
    set sorted [lsort -command {apply {{a b} {
        set sa [::reviewcoach::_significance $a] ; set sb [::reviewcoach::_significance $b]
        if {$sa > $sb} { return -1 }
        if {$sa < $sb} { return 1 }
        return 0
    }}} $moves]
    return [lrange $sorted 0 [expr {$limit - 1}]]
}

proc ::reviewcoach::_bySwing {moves limit} {
    set sorted [lsort -command {apply {{a b} {
        set sa [::reviewcoach::_cpSwing $a] ; set sb [::reviewcoach::_cpSwing $b]
        if {$sa > $sb} { return -1 }
        if {$sa < $sb} { return 1 }
        return 0
    }}} $moves]
    return [lrange $sorted 0 [expr {$limit - 1}]]
}

proc ::reviewcoach::moveAt {moves ply} {
    foreach m $moves { if {[dict get $m ply] == $ply} { return $m } }
    return ""
}

# Which side the turn line may name, from the evaluation. The evaluation is the
# evidence; the result is the record of an event, and the two can legitimately
# disagree - a player resigns or flags in a won position, and a draw is agreed
# one move from mate. Three steps decide the side, in this order:
#
# 1. The side behind at the seal - the decisive lead (|cp| >= 800) that held to
#    the end, the same event `turnFacts` names and `turningMove`'s window stops
#    at. The side is read off the turn list itself (`sealSide`), never
#    re-derived, so the summary's side and the turns fact cannot disagree. A
#    resignation, a flag-fall or an agreed draw cannot distort it, because the
#    result is not consulted.
# 2. No seal? Then the sign of the final eval decides which side was worse.
# 3. Otherwise "" - the final eval is level (|cp| < 100, the line the turn list
#    itself calls level) or there is no eval at all. A game is rarely even
#    throughout, so at some point one side was winning: a draw is a loss for
#    that side and a win for the other, and the move that threw the win is
#    still worth naming - without calling either side the winner or the loser,
#    which is why the fallback keeps both sides here.
proc ::reviewcoach::evalSide {moves} {
    set behind [sealSide $moves]
    if {$behind ne ""} { return $behind }
    set LAST ""
    foreach m $moves {
        if {[dict exists $m unsearched]} continue
        if {![dict exists $m eval_after_cp] || [dict get $m eval_after_cp] eq ""} continue
        set LAST $m
    }
    if {$LAST eq ""} { return "" }
    set final [dict get $LAST eval_after_cp]
    if {abs($final) < 100} { return "" }
    return [expr {$final > 0 ? "black" : "white"}]
}

# The side the turn line may name, or "" when there is none to name: a level
# final eval with no seal, or no eval at all. It reads the EVALUATION only - the
# side behind at the seal (`turnEvents`), else the sign of the final eval.
#
# The result is deliberately NOT consulted. The review is about the game, not
# the players: a winning player who resigns or agrees a draw made a player
# decision, not a chess one, and it does not move the point at which the game
# turned. The line still names the move that threw the win, and says nothing
# about the player - that question belongs to player analysis, not to a game's
# annotation.
proc ::reviewcoach::losingSide {moves result} {
    return [evalSide $moves]
}

# The ply of the loser's last decisive lead that he gave back, or "" when he
# never held one that he lost: the lead itself is the last `lead` event in the
# turn list that belongs to the loser and is not the seal - a lead that held to
# the end decided the game and nothing is given back. Read from the turn list, so
# this bound and the turns fact are one derivation.
#
# An error made at or before that ply is an error the loser recovered from: after
# it he was still winning, so it cannot be the move the game turned on. Both
# readers of the turn apply it - `turningMove` to where its scan starts, and the
# summary's fallback to which errors it may reach back to - so the two cannot
# disagree about a move the scan correctly excluded.
#
# "" is not "the first ply": it means the loser gave no lead back, and a bound of
# none. A game with no loser (a level final eval) has no side whose lead could be
# given back, so there is nothing to bound by.
proc ::reviewcoach::gaveBackPly {moves loser} {
    if {$loser eq ""} { return "" }
    set evs [turnEvents $moves]
    set last [expr {[llength $evs] - 1}]
    for {set e $last} {$e >= 0} {incr e -1} {
        lassign [lindex $evs $e] eply ekind ewho
        if {$ekind ne "lead"} continue
        if {$e == $last} continue
        if {[string tolower $ewho] ne $loser} continue
        return $eply
    }
    return ""
}

# The move the game turned on.
#
# Two facts have to agree: the move has to be one of the loser's errors, and it
# has to be the error that began the collapse rather than a later move that
# crossed a line. So: find the last position at which the loser was still in the
# game (20% win chance), and take the FIRST error by the loser from there on -
# the move played from that position is the move that left it. That is the
# turning point a coach names.
#
# Significance alone cannot answer once the game is decided. Significance is the
# win swing weighted by `contestion`, and contestion is 0 at |eval| >= 800, so in
# an already-lost position every candidate scores 0. The scan used to fall
# through to the move that crossed the 10% line - the last nail, not the turn: a
# game whose phases put the collapse at 26.Ne3 was summarised as turning on
# 37.Ke4, the move that walked into mate. So the order is: the first error that
# clears the significance bar, else the first error at all, and only when the
# loser made none, the move that crossed the 10% line - and that one only when
# it cost something (a swing of less than ten win-percentage points names
# nothing; `_winSwing` is in win-percentage points, and ten is the bar
# `docs/review-ui.md` documents).
#
# The window stops at the seal - the decisive lead (|cp| >= 800) that held to
# the end - because from there the game was decided, so an error after it
# cannot be the move that decided it. That is the lead `turnFacts` names
# ("sealed for White with a decisive lead from move 34"), taken from the turn
# list itself (`turnEvents`) rather than re-derived here, which is what keeps
# the summary's sentence and the turns fact from disagreeing - a review may not
# say in one paragraph that the game was sealed from move 34 and in another that
# it turned three moves later. A lead the game gave back is not a seal, and a
# game that never sealed has no seal: there the window is the whole game.
#
# The win-chance line alone starts the collapse a move late at the bottom of its
# curve: 20.3% is a lost position, and a game at 20.3% after the opponent's best
# reply sent the scan past the error that created the mess to the next one that
# deepened it (26.Ne3 - 37.6% to 24.1% - then 27.Kg3). So the collapse starts at
# the earlier of the last position the loser was still at 20% and the last
# position the review's own balance words still call contestable (|cp| < 300,
# `balanceWord`'s "clearly better" boundary). Both are the same ply in an
# ordinary game; they differ only at that tail, where the earlier one is the
# answer a coach gives.
#
# The loser is the side `losingSide` answers from the evaluation - the side
# behind at the seal, else the sign of the final eval - so a resignation or an
# agreed draw cannot misname it. "" means there is no line to write: the scan
# names a loser's error and nothing else. A game with no seal, no decisive final
# eval or no eval at all answers "". The result is not consulted (see
# `losingSide`), so a resignation or an agreed draw in a won position does not
# take the line away.
proc ::reviewcoach::turningMove {moves {result ""}} {
    set loser [losingSide $moves $result]
    if {$loser eq ""} { return "" }
    set LINE 10.0
    set seq {}
    foreach m $moves {
        if {[dict exists $m unsearched]} continue
        if {![dict exists $m eval_after_cp] || [dict get $m eval_after_cp] eq ""} continue
        set ev [dict get $m eval_after_cp]
        set wp [expr {$loser eq "white" ? [::reviewreport::winPct $ev] : [::reviewreport::winPct [expr {-$ev}]]}]
        lappend seq [list [dict get $m ply] $wp $m]
    }
    set n [llength $seq]
    set stop [expr {$n - 1}]
    # The window ends at the seal: the decisive lead that held to the end, which
    # is the lead `turnFacts` names ("sealed for White with a decisive lead from
    # move 34"). Taken from the turn list rather than re-derived here, so the
    # summary's sentence and the turn line cannot disagree. A lead the game gave
    # back is not a seal - the game went on - and a competitive reading after the
    # seal is a wobble inside a decided game, so the markers below are read no
    # further than it.
    set sealed [sealPly $moves]
    if {$sealed ne ""} {
        for {set k 0} {$k < $n} {incr k} {
            if {[lindex $seq $k 0] == $sealed} { set stop $k ; break }
        }
    }
    set comp -1
    set compEval -1
    for {set k 0} {$k < $n && $k <= $stop} {incr k} {
        lassign [lindex $seq $k] ply wp m
        if {$wp >= 20.0} { set comp $k }
        if {abs([dict get $m eval_after_cp]) < 300} { set compEval $k }
    }
    set from 0
    if {$comp >= 0} { set from [expr {$comp + 1}] }
    if {$compEval >= 0 && [expr {$compEval + 1}] < $from} {
        set from [expr {$compEval + 1}]
    }
    # Neither marker may start the scan before the loser's last decisive lead
    # that the loser gave back. Both are read from the whole collapse, and in a
    # game that swings they sit before it: White-relative 0, +900, -900, -900,
    # -900, +900 puts the balance marker at the first ply and the win-chance one
    # at the fourth, so the scan started at the error that GAVE the lead away and
    # named it instead of the error that gave it back - the move the game turned
    # on. The lead is the one the turn list names, so this bound and the turns
    # fact are one derivation; a lead that held to the end is the seal, not a
    # lead given back, and does not bound anything.
    set bound 0
    set back [gaveBackPly $moves $loser]
    if {$back ne ""} {
        for {set j 0} {$j < $n} {incr j} {
            if {[lindex $seq $j 0] == $back} { set bound $j ; break }
        }
    }
    if {$bound > $from} { set from $bound }
    set first ""
    for {set k $from} {$k <= $stop} {incr k} {
        lassign [lindex $seq $k] ply wp m
        set cls ""
        catch { set cls [dict get $m classification] }
        if {[lsearch -exact {inaccuracy mistake miss blunder} $cls] < 0} continue
        set side ""
        catch { set side [dict get $m side] }
        if {$side ne $loser} continue
        if {$first eq ""} { set first $m }
        if {[_significance $m] >= 0.5} { return $m }
    }
    if {$first ne ""} { return $first }
    # No error by the loser in the collapse: name the move that crossed the 10%
    # line, and only when it cost something. Read inside the same window: a
    # crossing after the seal did not decide anything.
    set start [expr {$stop + 1}]
    for {set k $stop} {$k >= 0} {incr k -1} {
        lassign [lindex $seq $k] ply wp m
        if {$wp < $LINE} { set start $k } else { break }
    }
    if {$start <= $stop} {
        set m [lindex $seq $start 2]
        if {[_winSwing $m] >= 10.0} { return $m }
    }
    return ""
}

# The first ply after the turning move at which the move is neither a capture
# nor a check and leaves no material threat: the exchange it started has settled
# there. A recapture is a capture and a delaying check is a check, so this test
# alone walks an exchange to its end - a lookahead at the ply before or after
# skips the real end, because the last ply of an exchange IS a capture, and the
# next one is the first move of the next sequence.
#
# Two cases are guarded, both of them a quiet ply that has not settled anything:
# a zwischenzug between a capture and its recapture, and a quiet fork, which
# attacks two pieces without capturing or checking and wins one of them next
# move. A capture on the ply after the candidate also keeps the walk going: the
# position is still being paid for.
#
# Bounded at twelve plies. A walk whose window runs out with material still
# moving has no settled position, and the caller states neither the material nor
# the balance: the last ply walked is the fallback only when the game itself
# ends there.
proc ::reviewcoach::settledMove {moves tply} {
    set last ""
    set settled ""
    set limit [expr {$tply + 12}]
    for {set ply [expr {$tply + 1}]} {$ply <= $limit} {incr ply} {
        set m [moveAt $moves $ply]
        if {$m eq ""} { break }
        set last $m
        set d ""
        catch { set d [::facts::describeMove [dict get $m fen_before] [dict get $m played]] }
        if {$d eq ""} { break }
        set cap [dict get $d capture]
        if {$cap ne "" || [dict get $d check]} { continue }
        # A quiet ply. The exchange has settled there unless material is still
        # to come: a recapture behind the quiet move, any capture on the ply
        # after it, or a quiet fork that wins a piece. Stopping on a fork read
        # the pawn the blunder had taken as the whole cost and missed the rook.
        set nxt [moveAt $moves [expr {$ply + 1}]]
        if {$nxt ne ""} {
            set nd ""
            catch { set nd [::facts::describeMove [dict get $nxt fen_before] [dict get $nxt played]] }
            if {$nd ne "" && [dict get $nd capture] ne ""} { continue }
        }
        if {[_quietFork $m $d]} { continue }
        set settled $m
        break
    }
    if {$settled ne ""} { return $settled }
    # The walk stopped because the game ran out: the last ply is the furthest
    # position the game has. A walk that used the whole window with material
    # still moving has no settled position to measure, and the caller states no
    # material rather than a twelve-ply snapshot - unless nothing follows the
    # window either, where the position it last walked is the final one and
    # nothing more can change the count. A game ending one ply earlier already
    # returns that position; this keeps the two endings answering alike.
    if {$ply > $limit && [moveAt $moves [expr {$limit + 1}]] ne ""} { return "" }
    return $last
}

# A quiet move that forks has won nothing yet. The test is the fork itself: two
# or more pieces worth a minor piece attacked from the landing square, each
# legally takeable from there.
proc ::reviewcoach::_quietFork {m d} {
    set to [dict get $d to]
    if {$to eq ""} { return 0 }
    set fa [::facts::afterMoveFen [dict get $m fen_before] [dict get $m played]]
    if {$fa eq ""} { return 0 }
    set pos ""
    catch { set pos [::chessboard::fromFen $fa] }
    if {$pos eq ""} { return 0 }
    set toIdx [::chessboard::sqIndex $to]
    set mover [expr {[dict get $d side] eq "White" ? "w" : "b"}]
    set them [::facts::other $mover]
    set board [dict get $pos board]
    set targets 0
    for {set sq 0} {$sq < 64} {incr sq} {
        set p [lindex $board $sq]
        if {$p eq ""} continue
        if {[::chessboard::colorOf $p] ne $them} continue
        if {[string tolower $p] eq "k"} continue
        if {[::facts::valueOf $p] < 3} continue
        if {![::facts::attacksFrom $pos $toIdx $sq]} continue
        if {![::facts::legalCapture $pos $toIdx $sq $mover]} continue
        incr targets
        if {$targets >= 2} { return 1 }
    }
    return 0
}

# What actually punished a move: the reply, whether it attacked the piece that
# moved, the fork that followed, the net material and the forced answer.
# The position after a punishment, with the attacking side to move: captureNet
# plays its move for whoever is on the move, and the punished side is the side
# to move in that position. Only the turn and the ep square change, so the
# capture is legal for the attacker exactly as legalCapture already tested it.
proc ::reviewcoach::attackerFen {pos byColor} {
    set parts [split [::chessboard::toFen $pos] " "]
    lset parts 1 $byColor
    lset parts 3 -
    return [join $parts " "]
}

proc ::reviewcoach::punishmentFacts {turn moves} {
    set out {}
    if {$turn eq ""} { return $out }
    set tply [dict get $turn ply]
    set td [::facts::describeMove [dict get $turn fen_before] [dict get $turn played]]
    set tside [expr {[dict get $td side] eq "White" ? "w" : "b"}]
    set tpiece [dict get $td piece]
    set reply [moveAt $moves [expr {$tply + 1}]]
    if {$reply ne ""} {
        lappend out "the punishment: [::facts::phaseMoveLine $reply]"
        # The punishment according to the engine, and whether its line ends in
        # mate. A summary told only about material reported "Black won a pawn"
        # for a game that was lost to a mating attack: the pawn came three moves
        # later, and the mate was the reason. The mate is a fact the reader can
        # check on the scoresheet, like the material. The moves of the line are
        # not printed: reciting them is what made a note read as a walk through
        # a game nobody played, and the reader has the scoresheet.
        if {[dict exists $turn punish_pv]} {
            set ppv [dict get $turn punish_pv]
            if {[llength $ppv]} {
                set tfa ""
                catch {
                    set tfa [::chessboard::toFen [::chessboard::makeMove \
                        [::chessboard::fromFen [dict get $turn fen_before]] \
                        [dict get $turn played]]]
                }
                if {$tfa ne "" && [::facts::mateAtEnd $tfa $ppv]} {
                    lappend out "the punishment according to the engine ends in checkmate"
                }
            }
        }
        if {[catch {
            set rpos [::chessboard::makeMove [::chessboard::fromFen [dict get $reply fen_before]] [dict get $reply played]]
            set tsq [dict get $td to]
            set hits [::facts::attackersOf $rpos [::chessboard::sqIndex $tsq] [::facts::other $tside]]
        }]} { set hits {} }
        # Only an attack that could be carried out counts: a pinned attacker
        # threatens nothing, and a fact that calls the knight on d4 attacked by a
        # knight that cannot move is a fact the model then repeats. An attacker
        # that is simply lost where it stands is the same defect - the punished
        # side takes it - so the piece has to survive on its own square too.
        # ... and an attack that loses material when it is carried out is not
        # an attack either: a knight taken on c5 that is answered by a rook
        # winning the bishop on b1 is a poisoned piece, not a hanging one. The
        # capture is valued with the attacker to move, because the position
        # after the reply has the punished side to move and captureNet only
        # plays a move for the side whose turn it is.
        set aFen ""
        catch {
            set aFen [::reviewcoach::attackerFen $rpos [::facts::other $tside]]
        }
        set legal {}
        foreach a $hits {
            set from [lindex $a 2]
            set tIdx [::chessboard::sqIndex $tsq]
            set ok 0
            catch { set ok [::facts::legalCapture $rpos $from $tIdx [::facts::other $tside]] }
            if {!$ok} continue
            set gift 0
            catch { set gift [expr {[::chessboard::see $rpos $from] > 0}] }
            if {$gift} continue
            if {$aFen ne ""} {
                set net 0
                catch {
                    set uci "[::chessboard::sqName $from][::chessboard::sqName $tIdx]"
                    set piece [lindex [dict get $rpos board] $from]
                    set rank [::chessboard::rankOf $tIdx]
                    if {[string tolower $piece] eq "p" && ($rank == 0 || $rank == 7)} {
                        append uci q
                    }
                    set net [::facts::captureNet $aFen $uci]
                }
                if {$net <= 0} continue
            }
            lappend legal $a
        }
        if {[llength $legal]} {
            # The fact names the punished piece standing on the square and the
            # attack on it. It does not claim the engine's move shared that
            # cost, and a test for one cannot be written: a square is not a
            # piece. The alternative may leave a knight where the punished rook
            # stood, or the same colour's other rook on the same square - two
            # rooks are two pieces - and neither is the piece the punishment
            # attacks. A cost the two moves really share is a question about
            # the moves, and ::facts::phaseMoveLine answers it (`shared` /
            # `extras`); this fact only reports the board.
            lappend out "the punishment attacks the $tpiece on $tsq"
        }
        foreach pply [list [expr {$tply + 1}] [expr {$tply + 2}] [expr {$tply + 3}]] {
            set pm [moveAt $moves $pply]
            if {$pm eq ""} continue
            set fl ""
            catch { set fl [::facts::forkLine [dict get $pm fen_before] [dict get $pm played]] }
            if {$fl ne ""} { lappend out $fl ; break }
        }
        # The cost of the punishment, read where the exchange settles - not at a
        # fixed distance from it. A six-ply window closed in the middle of the
        # exchange it was measuring: one ply before the recapture, White's
        # temporary rook counted as won, and six plies out another error's pawn
        # was charged to this move.
        set settled [settledMove $moves $tply]
        set swing ""
        if {$settled ne ""} {
            catch { set swing [::facts::materialSwing [dict get $turn fen_before] [dict get $settled fen_after]] }
        }
        if {$swing ne ""} { lappend out "net material after the punishment: $swing" }
        # A quiet punishment has no material to name, and the prompt forbids
        # stating the mechanism while it demands the outcome - so a block with a
        # move and a reply and no consequence is an invitation to invent one.
        # Material and balance are separate facts from the same position pair:
        # material counts pieces, this reads the two evals.
        set b0 ""
        set b1 ""
        if {[dict exists $turn eval_before_white] && [dict get $turn eval_before_white] ne ""} {
            set b0 [dict get $turn eval_before_white]
        }
        # Both ends are the punishment's, so the right one is read where the
        # material is: at the settled position. A window that used its whole
        # span with material still moving has none, and the turn's own
        # eval_after_white is the position after the mistake, before the reply
        # - stating it labelled the mistake's own change as the punishment's
        # result, so the balance is omitted with the material.
        if {$settled ne ""} {
            if {[dict exists $settled eval_after_white] && [dict get $settled eval_after_white] ne ""} {
                set b1 [dict get $settled eval_after_white]
            }
            if {$b0 ne "" && $b1 ne ""} {
                lappend out "balance after the punishment: [balanceWord $b0] -> [balanceWord $b1]"
            }
        }
        set answer [moveAt $moves [expr {$tply + 2}]]
        if {$answer ne ""} {
            # In win points, not centipawns: "the answer was forced" compares two
            # costs, and a centipawn loss is a different size in a decided position
            # than in a level one. 15 points is a real error, 4 is a shrug.
            set prevDrop [winDropOf $turn]
            set ansDrop [winDropOf $answer]
            if {$prevDrop >= 15 && $ansDrop <= 4} {
                set txt [::facts::phaseMoveLine $answer -noclass]
                lappend out "the punished side answered with: $txt"
                lappend out "that answer was forced by the earlier mistake"
            } else {
                lappend out "the punished side answered with: [::facts::phaseMoveLine $answer]"
            }
        }
        # No "and then": a fact that carries the game on past the punishment is
        # the recitation the notes were criticised for. The scoresheet has those
        # moves; the netting-out below compares the answer with the move after
        # it, and names the pieces, not the sequence.
        set after [moveAt $moves [expr {$tply + 3}]]
        if {$answer ne "" && $after ne ""} {
            if {[catch {
                set da [::facts::describeMove [dict get $answer fen_before] [dict get $answer played]]
                set df [::facts::describeMove [dict get $after fen_before] [dict get $after played]]
                set took [dict get $da capture]
                set lost [dict get $df capture]
            }]} { set took "" ; set lost "" }
            if {$took ne "" && $lost ne ""} {
                set who [expr {$tside eq "w" ? "White" : "Black"}]
                lappend out "netted out: $who's $lost went for a $took"
            }
        }
    }
    return $out
}

# One error in the short form the summary's list uses: the move, and the reply
# that punished it. Two halves, both from the board, so the model can see what a
# run of errors has in common without being handed a verdict about it.
proc ::reviewcoach::_errorLine {moves m} {
    set line ""
    if {[catch {
        set d [::facts::describeMove [dict get $m fen_before] [dict get $m played]]
        set line "move [expr {([dict get $m ply] + 1) / 2}], [dict get $d side]: [::facts::movePhrase $d]"
    }]} { return "" }
    # The answer's side is named once, in the list's own heading: repeating it on
    # every line is where "answered by White's the pawn moves ..." came from.
    set reply [moveAt $moves [expr {[dict get $m ply] + 1}]]
    if {$reply ne ""} {
        catch {
            set r [::facts::describeMove [dict get $reply fen_before] [dict get $reply played]]
            append line " - answered: [::facts::movePhrase $r]"
        }
    }
    return $line
}

# The turns of a game, in order, keyed on the evaluation - not on material,
# which on its own proves nothing: a big material swing that leaves the score
# where it was is not a turn. A decisive lead is |cp| >= 800 (the win
# percentage follows the eval, so the two agree); a turn-back is the eval
# returning to level (|cp| < 100) or the sign flipping, and it names the ply
# where the eval returns, not the move that caused it - attribution is the
# review's error list, not this fact.
#
# One fact line carries every turn, with no cap on how many: a turn list is
# data, and the prose that reads it is the model's. The fact this replaces took
# the FIRST ply either side reached eight pawns and said the result was "no
# longer in doubt" after it - false in a game that swings back.

# The same list as {ply kind who}, one event per change: {51 lead White} for a
# decisive lead beginning at ply 51, {23 turn level} for the eval coming back to
# level, {40 turn Black} for the sign flipping. A flip straight past the
# threshold is one lead event, not a turn-back followed by a lead on the same
# ply. `turnFacts` words these; `turningMove` reads the seal off the same list,
# so the summary and the turn line cannot disagree.
proc ::reviewcoach::turnEvents {moves} {
    set events {}
    set lead "" ;# the side whose decisive lead we are inside, "" for none
    foreach m $moves {
        if {[dict exists $m unsearched]} continue
        if {![dict exists $m eval_after_cp] || [dict get $m eval_after_cp] eq ""} continue
        set cp [dict get $m eval_after_cp]
        set side [expr {$cp > 0 ? "White" : "Black"}]
        if {abs($cp) >= 800} {
            if {$lead ne $side} { lappend events [list [dict get $m ply] lead $side] }
            set lead $side
            continue
        }
        if {$lead eq ""} continue
        if {abs($cp) < 100} {
            lappend events [list [dict get $m ply] turn level]
            set lead ""
        } elseif {$side ne $lead} {
            lappend events [list [dict get $m ply] turn $side]
            set lead ""
        }
    }
    return $events
}

# The ply at which the game was sealed, or "" when no decisive lead held to the
# end: the last event of the turn list, when that event is a lead. `turnFacts`
# words it ("sealed for White with a decisive lead from move 34") and
# `turningMove` bounds its window with it, so the two cannot disagree.
#
# The event itself, {ply lead who}, is what `sealSide` reads the side from: the
# seal carries whose lead it was, and re-deriving it would be a second answer to
# the same question.
proc ::reviewcoach::sealEvent {moves} {
    set events [turnEvents $moves]
    if {![llength $events]} { return "" }
    set last [lindex $events end]
    if {[lindex $last 1] ne "lead"} { return "" }
    return $last
}

proc ::reviewcoach::sealPly {moves} {
    set ev [sealEvent $moves]
    if {$ev eq ""} { return "" }
    return [lindex $ev 0]
}

# The side behind at the seal, or "" when the game never sealed. The seal is the
# lead that held to the end, so the side behind it is the side that finished the
# game worse - the evaluation's answer to who lost, and the only one `evalSide`
# needs when a seal exists.
proc ::reviewcoach::sealSide {moves} {
    set ev [sealEvent $moves]
    if {$ev eq ""} { return "" }
    lassign $ev ply kind who
    return [expr {$who eq "White" ? "black" : "white"}]
}

proc ::reviewcoach::turnFacts {moves} {
    set events [turnEvents $moves]
    if {![llength $events]} { return {} }
    # The last lead is the seal only when nothing came after it: it held to the
    # end. A lead the game later left is just a lead.
    set n [llength $events]
    set seal -1
    if {[lindex $events end 1] eq "lead"} { set seal [expr {$n - 1}] }
    set parts {}
    for {set k 0} {$k < $n} {incr k} {
        lassign [lindex $events $k] ply kind who
        # The scoresheet's own number, from the position the move was played
        # from. The ply is a count from the game's first move, so in a game set
        # up at White's 30th it calls that move "move 1" while the annotation on
        # the same move says 30... - and the summary is told to use these numbers.
        set move [expr {($ply + 1) / 2}]
        set rec [moveAt $moves $ply]
        if {$rec ne "" && [dict exists $rec fen_before]} {
            set start [::facts::fenStart [dict get $rec fen_before]]
            if {[llength $start]} { lassign $start num side ; set move $num }
        }
        if {$kind eq "lead"} {
            if {$k == $seal} {
                lappend parts "sealed for $who with a decisive lead from move $move"
            } else {
                lappend parts "a decisive lead for $who from move $move"
            }
        } elseif {$who eq "level"} {
            lappend parts "level again on move $move"
        } else {
            lappend parts "$who ahead from move $move"
        }
    }
    return [list "the game's turns, in order: [join $parts {; }]"]
}

# What a bad move cost, as facts. A block that only describes what happened
# reads the same whether the move is praised or condemned, and the verdict word
# alone does not say what the move failed to gain or prevent. The two ends are
# the balance vocabulary, one definition of it for the whole review, and the
# alternative's kept balance is the position's own score before the move - a
# root search scores its best move as the position stands.
#
# Three labelled facts, not one sentence. "the balance went from X to Y, where
# the better move would have kept it X" was our phrasing; the model handed it
# wrote it into every bad move of a game, which reads as boilerplate. FACTS
# states what was measured and the sentence that draws the consequence is the
# model's, in the words the rest of that note is in.
proc ::reviewcoach::costFacts {m} {
    set cls ""
    catch { set cls [dict get $m classification] }
    if {[lsearch -exact {inaccuracy mistake miss blunder} $cls] < 0} { return {} }
    set b ""
    set a ""
    catch { set b [dict get $m eval_before_white] }
    catch { set a [dict get $m eval_after_white] }
    if {![string is double -strict $b] || ![string is double -strict $a]} { return {} }
    # A mate score is the end of the curve, not a point on it.
    if {abs($b) >= 90000 || abs($a) >= 90000} { return {} }
    set was [balanceWord $b]
    set now [balanceWord $a]
    if {$was eq $now} { return {} }
    return [list "balance before: $was" "balance after: $now" \
                 "after the better move: $was"]
}

# Everything a move prompt may say about one move.
proc ::reviewcoach::moveFacts {m} {
    set lines {}
    if {[dict exists $m classification]} {
        lappend lines "verdict: [dict get $m classification]"
    }
    # forMove returns the whole block, newline-joined: append it as one line list
    # element rather than iterating it, or every word becomes its own line.
    lappend lines [::facts::forMove $m]
    foreach f [costFacts $m] { lappend lines $f }
    return [join $lines "\n"]
}

# The game-level facts: the result and opening, each side's measured level, the
# move the game turned on and what punished it, the errors that changed the
# result, each side's best moves, the chances offered and the weakest phases.
# The figures themselves stay in the report header; the model is told not to
# repeat numbers, so they are not repeated here.
proc ::reviewcoach::summaryFacts {moves game} {
    set w [::reviewreport::sideSummary $moves white]
    set b [::reviewreport::sideSummary $moves black]
    set lines {}
    # `rating` is the figure the report prints: the level named here and the
    # number printed in the header are one estimate, not two.
    set bw [levelBand [dict get $w rating]]
    set bb [levelBand [dict get $b rating]]
    if {$bw ne "" && $bb ne ""} {
        # The words are what this game's play showed, not the player's rating:
        # the line says so, because the model quotes it back ("the measured
        # levels were grandmaster for White") and a reader then hears a claim
        # about a 1883-rated player.
        lappend lines "the level this game's play showed: White $bw, Black $bb"
        lappend lines "the weaker side: [expr {[dict get $w rating] >= [dict get $b rating] ? "Black" : "White"}]"
    }
    set res ""
    catch { set res [string trim [dict get $game result]] }
    if {$res eq "1-0"} { lappend lines "result: White won" } \
    elseif {$res eq "0-1"} { lappend lines "result: Black won" } \
    elseif {$res eq "1/2-1/2"} { lappend lines "result: drawn" }
    set opening ""
    catch { set opening [dict get $game opening] }
    if {$opening ne ""} { lappend lines "opening: $opening" } \
    else { lappend lines "opening: no name recorded" }
    set tree ""
    catch { set tree [dict get $game database] }
    if {$tree ne ""} { lappend lines "database: $tree" }

    foreach l [turnFacts $moves] { lappend lines $l }

    set bad {}
    set whiteCostly {}
    set blackCostly {}
    set gains {}
    foreach m $moves {
        if {[dict exists $m unsearched]} continue
        set cls ""
        catch { set cls [dict get $m classification] }
        set side [dict get $m side]
        if {[lsearch -exact {inaccuracy mistake miss blunder} $cls] >= 0} {
            lappend bad $m
            if {$side eq "white"} { lappend whiteCostly $m } else { lappend blackCostly $m }
        } elseif {[lsearch -exact {book forced} $cls] < 0} {
            set gain [expr {-[_winSwing $m]}]
            if {$gain >= 10.0} { lappend gains [list $gain $side $m] }
        }
    }
    set whiteBest {}
    set blackBest {}
    foreach e [lsort -command {apply {{a b} {
        set sa [lindex $a 0] ; set sb [lindex $b 0]
        if {$sa > $sb} { return -1 }
        if {$sa < $sb} { return 1 }
        return 0
    }}} $gains] {
        lassign $e gain side m
        if {$side eq "white"} {
            if {[llength $whiteBest] < 2} { lappend whiteBest $m }
        } else {
            if {[llength $blackBest] < 2} { lappend blackBest $m }
        }
    }

    set turn [turningMove $moves $res]
    if {$turn eq ""} {
        # No error inside the window. Take the costliest error at or before the
        # seal: a move made after the game was decided cannot be the move that
        # decided it, and the turns fact above says where the seal is. A game
        # that never sealed has no seal and uses the whole game.
        set sealed [sealPly $moves]
        # Only the losing side's errors can be named: a fact that marks the
        # winner's own error as the turn contradicts the game. `losingSide`
        # answers "" for a draw, where the move that lost the win may belong to
        # either side, so both sides stay.
        set loser [losingSide $moves $res]
        # ...and none from before a decisive lead the loser held and gave back:
        # he was still winning after that error, so it is not the move the game
        # turned on. The scan that found nothing is bounded by the same ply, so
        # reaching back past it would restore an error the scan excluded.
        set gaveBack [gaveBackPly $moves $loser]
        set inside {}
        foreach m $bad {
            # Only a move the engine scored can be costed: with no eval there is
            # no cost, so nothing here is "the costliest error" - a game the
            # review could not score names no move at all.
            if {![dict exists $m eval_after_cp] || [dict get $m eval_after_cp] eq ""} continue
            if {$sealed ne "" && [dict get $m ply] > $sealed} continue
            if {$gaveBack ne "" && [dict get $m ply] <= $gaveBack} continue
            if {$loser ne "" && [dict get $m side] ne $loser} continue
            lappend inside $m
        }
        foreach m [_bySignificance $inside 1] { set turn $m }
    }
    if {$turn ne ""} { lappend lines "the game turned here: [::facts::phaseMoveLine $turn]" }
    foreach l [punishmentFacts $turn $moves] { lappend lines $l }

    # The weaker side's errors, each with what answered it. The summary's
    # common-error statement is a generalisation about what those errors had in
    # common, so the facts have to show more than one of them: with a single
    # "costliest error" fact the
    # answer became a recitation of that move, which the scoresheet already
    # annotates, instead of a statement about the sort of mistake repeated.
    # Ordered by the damage each did, so the most common kind is the one the
    # model has most evidence for.
    # A side the report could not rate has no band, and asking which is weaker of
    # "" and a number raises in expr and fails the whole document. One unrated side
    # means no comparison to make.
    set weaker ""
    set rw ""
    set rb ""
    catch { set rw [dict get $w rating] }
    catch { set rb [dict get $b rating] }
    if {[string is double -strict $rw] && [string is double -strict $rb]} {
        set weaker [expr {$rw >= $rb ? "black" : "white"}]
    }
    set mine {}
    if {$weaker ne ""} {
        foreach m $bad {
            if {[dict get $m side] eq $weaker} { lappend mine $m }
        }
    }
    set theirs {}
    foreach m [_bySignificance $mine 4] {
        lappend theirs [_errorLine $moves $m]
    }
    if {[llength $theirs]} {
        set who [expr {$weaker eq "white" ? "White" : "Black"}]
        set them [expr {$weaker eq "white" ? "Black" : "White"}]
        lappend lines "the errors by $who, each with $them's answer:"
        foreach t $theirs { lappend lines "  $t" }
    }

    foreach {who lst} [list White $whiteCostly Black $blackCostly] {
        set picked {}
        foreach m [_bySwing $lst 8] {
            if {[_significance $m] < 0.5} continue
            if {[_winSwing $m] < 10.0} continue
            if {$turn ne "" && [dict get $m ply] == [dict get $turn ply]} continue
            lappend picked $m
            if {[llength $picked] >= 2} break
        }
        if {![llength $picked]} continue
        set out {}
        foreach m $picked { lappend out [::facts::phaseMoveLine $m] }
        lappend lines "errors by $who that changed the result: [join $out {; }]"
    }
    foreach {who lst} [list White $whiteBest Black $blackBest] {
        set picked [lrange $lst 0 1]
        if {![llength $picked]} continue
        set out {}
        foreach m $picked { lappend out [::facts::phaseMoveLine $m] }
        lappend lines "$who's best moves: [join $out {; }]"
    }

    set gifts {}
    foreach m [_bySwing $bad 2] {
        set ply [dict get $m ply]
        set ans [moveAt $moves [expr {$ply + 1}]]
        set line "[::facts::phaseMoveLine $m]"
        if {$ans ne ""} { append line "; answered by [::facts::phaseMoveLine $ans]" } \
        else { append line "; nobody could answer it, the game was over" }
        lappend gifts $line
    }
    if {[llength $gifts]} {
        lappend lines "chances offered and taken:"
        foreach g $gifts { lappend lines "  $g" }
    }

    set phases [::reviewreport::phaseSplit $moves]
    set weak {}
    foreach side {white black} {
        set key [expr {$side eq "white" ? "accW" : "accB"}]
        set worst "" ; set worstAcc 101.0
        foreach ph {opening middlegame endgame} {
            set st ""
            catch { set st [dict get $phases $ph] }
            if {$st eq ""} continue
            set a [dict get $st $key]
            if {$a < $worstAcc} { set worstAcc $a ; set worst $ph }
        }
        if {$worst ne ""} {
            lappend weak "[expr {$side eq "white" ? "White" : "Black"}]'s weakest phase: $worst"
        }
    }
    if {[llength $weak]} { lappend lines [join $weak {; }] }
    return [join $lines "\n"]
}

proc ::reviewcoach::gameFacts {moves game} {
    return [summaryFacts $moves $game]
}

proc ::reviewcoach::phaseNotable {moves phase} {
    set phases [::reviewreport::phaseSplit $moves]
    set st ""
    catch { set st [dict get $phases $phase] }
    if {$st eq ""} { return {} }
    set out {}
    foreach m $moves {
        set ply [dict get $m ply]
        if {$ply < [dict get $st from] || $ply > [dict get $st to]} continue
        if {[dict exists $m unsearched]} continue
        set cls ""
        catch { set cls [dict get $m classification] }
        # A move belongs in this list when the facts can say something about it
        # beyond naming it: an error has a label, a better move and its own
        # section, and a great move won something. A swing threshold put the
        # opposite set in: it admitted quiet moves in a level opening (a two
        # point swing at 50% is noise) and it dropped the errors of a phase that
        # was already decided - which is how a phase could list four errors and
        # then tell the reader it may name none.
        if {[lsearch -exact {inaccuracy mistake miss blunder} $cls] >= 0} {
            # An error is listed only when its facts carry the alternative the
            # line promises. A line reading "(blunder) (see [facts error …])"
            # and nothing else names a mistake without explaining it - the same
            # defect as the quiet move that had nothing to say about itself.
            set better 0
            catch {
                if {[dict exists $m best_san] && [dict get $m best_san] ne ""} { set better 1 }
                if {[dict exists $m best_uci] && [dict get $m best_uci] ne ""} { set better 1 }
            }
            if {$better} { lappend out $m }
        } elseif {[lsearch -exact {great brilliant} $cls] >= 0} {
            # A great move earns its place only when the facts can say what it
            # won: a bare "the queen moves from d1 to h5" is the same noise the
            # swing rule admitted.
            set mover [expr {[dict get $m side] eq "white" ? "w" : "b"}]
            if {[llength [::facts::gainsOf [dict get $m fen_before] [dict get $m played] $mover]]} {
                lappend out $m
            }
        }
        if {[llength $out] >= 8} break
    }
    return $out
}

# A move as the scoresheet names it: its number and side with its SAN, as
# ::facts::annotated writes it, and the descriptive phrase only when the board
# cannot produce one. A fact that names a move has to name one the reader can
# find in the scoresheet, and "the pawn moves from b2 to b3" is not an index
# entry.
proc ::reviewcoach::annotationOf {m} {
    set san ""
    catch { set san [::facts::moveSan $m] }
    set name ""
    catch { set name [::facts::annotated [dict get $m fen_before] [dict get $m ply] $san] }
    if {$name eq ""} {
        catch {
            set d [::facts::describeMove [dict get $m fen_before] [dict get $m played]]
            set name [::facts::movePhrase $d]
        }
    }
    return $name
}

# The winning chances a move gave up, in points on ::accuracy::winPercent. Both
# ends are read at the ceiling the label ladder uses, so a proved win is worth
# what it is worth everywhere else in the review.
proc ::reviewcoach::winDropOf {m} {
    set eb ""
    set ea ""
    catch { set eb [dict get $m eval_before_white] }
    catch { set ea [dict get $m eval_after_white] }
    if {$eb eq "" || $ea eq ""} { return 0.0 }
    if {[llength [info commands ::accuracy::winPercent]] == 0} { return 0.0 }
    # The ceiling the label ladder reads, taken from it when it is loaded and the
    # documented value otherwise: a coach can be built without the ladder module.
    set cap 2000
    catch { set cap $::movelabels::DECISIVE_CP }
    set b [expr {$eb > $cap ? $cap : ($eb < -$cap ? -$cap : $eb)}]
    set a [expr {$ea > $cap ? $cap : ($ea < -$cap ? -$cap : $ea)}]
    return [expr {abs([::accuracy::winPercent $b] - [::accuracy::winPercent $a])}]
}

# The signal that ended a phase, in words a reader can weigh against the board.
# The line states the cause and never the move's name: the phase block already
# sits on that move in the scoresheet.
#
# The `pieces` wording is deliberate: openingBoundary counts the knights,
# bishops, rooks and queens of both sides, and pawns are not pieces - so the
# line says "10 or fewer pieces remained on the board". Do not reword it to
# "pieces beyond the pawns" or to a list of piece types: a review bot reads it
# as a count of every unit on the board and flags it, and the wording stands.
proc ::reviewcoach::boundaryWords {b} {
    switch -- [dict get $b signal] {
        mixedness { return "the position became greatly entangled" }
        pieces    { return "10 or fewer pieces remained on the board" }
        smyrnov   { return "minor piece development was completed" }
    }
    # Never reached: the split names one of the signals above for every phase
    # change, so an unknown one is a programming error, not a phase whose reason
    # needs words.
    error "Unknown boundary signal \"[dict get $b signal]\""
}

proc ::reviewcoach::phaseFacts {moves phase} {
    set phases [::reviewreport::phaseSplit $moves]
    set st ""
    catch { set st [dict get $phases $phase] }
    if {$st eq ""} { return "" }
    set lines {}
    lappend lines "phase: $phase"
    set fromMove [expr {([dict get $st from] + 1) / 2}]
    set toMove [expr {([dict get $st to] + 1) / 2}]
    lappend lines "moves in this phase: $fromMove-$toMove"
    # Where this phase's edge fell, and the reason the split gives for it. The
    # boundary is the split's own decision, so it is read from the split rather
    # than derived again; the line states the cause and never the move's name,
    # because the phase block sits on that move in the scoresheet already.
    # The boundary belongs to the phase that STARTS there, not to the one that ends
    # there: a middlegame paragraph says why the middlegame began, an endgame
    # paragraph why the endgame began, and an opening paragraph says nothing --
    # the game's first move is not a boundary worth a sentence.
    if {$phase eq "middlegame"} {
        set bnd ""
        catch { set bnd [dict get $phases openingEnd] }
        if {$bnd ne ""} {
            lappend lines "the middlegame begins when [boundaryWords $bnd]"
        }
    } elseif {$phase eq "endgame"} {
        set start ""
        catch { set start [dict get $phases endgameStart] }
        if {$start ne ""} {
            # The endgame rule's own figure, stated as the rule rather than as
            # the total this board happened to land on.
            lappend lines "the endgame begins when 26 points or fewer of material remained on the board"
        }
    }
    lappend lines "accuracy: White [format %.1f [dict get $st accW]], Black [format %.1f [dict get $st accB]]"
    lappend lines "average centipawn loss: White [dict get $st acplW], Black [dict get $st acplB]"
    set firstM "" ; set lastM ""
    foreach m $moves {
        set ply [dict get $m ply]
        if {$ply < [dict get $st from] || $ply > [dict get $st to]} continue
        if {$firstM eq ""} { set firstM $m }
        set lastM $m
    }
    if {$firstM ne ""} {
        # A move with no evaluation still had a board: the state line is about
        # the position, so a missing number reads as level rather than raising.
        set b0 0 ; set b1 0
        if {[dict exists $firstM eval_before_white] && [dict get $firstM eval_before_white] ne ""} {
            set b0 [dict get $firstM eval_before_white]
        }
        if {[dict exists $lastM eval_after_white] && [dict get $lastM eval_after_white] ne ""} {
            set b1 [dict get $lastM eval_after_white]
        }
        # The opening has no earlier state for the paragraph to give: its focus
        # asks only where it ended, so its start line is dropped while the
        # middlegame and endgame keep both ends.
        if {$phase in {middlegame endgame}} {
            lappend lines "state at the start of this phase: [balanceWord $b0]"
        }
        lappend lines "state at the end of this phase: [balanceWord $b1]"
    }
    set errs {}
    foreach m $moves {
        set ply [dict get $m ply]
        if {$ply < [dict get $st from] || $ply > [dict get $st to]} continue
        set cls ""
        catch { set cls [dict get $m classification] }
        if {[lsearch -exact {inaccuracy mistake miss blunder} $cls] < 0} continue
        lappend errs [::facts::errorLabel $m]
    }
    if {[llength $errs]} {
        # Semicolons, not commas: "move 14, Black" already carries one, and a
        # comma-joined list of four of them reads as eight things.
        lappend lines "errors in this phase: [join $errs {; }] - each has its own section below, saying what that move allowed and, where the balance changed, what it measured before and after it and what the better move would have kept"
    }
    set notable {}
    foreach m [phaseNotable $moves $phase] { lappend notable [::facts::phaseMoveLine $m] }
    if {[llength $notable]} {
        lappend lines "the moves that shaped this phase, in game order:"
        foreach n $notable { lappend lines "  $n" }
    } else {
        lappend lines "moves you may name in this phase: none"
    }
    return [join $lines "\n"]
}

# A string this layer writes into the game, in the window's language. The
# English text is the default and the fallback: a tclsh test has no language
# files, and an untranslated key reads in English rather than as its key name.
proc ::reviewcoach::phrase {key english} {
    set out $english
    if {[llength [info commands ::tr]]} {
        set text ""
        catch { set text [::tr $key] }
        if {$text ne "" && $text ne $key} { set out $text }
    }
    return $out
}

# Text as a regular-expression literal, for the labels a comment is stripped by.
proc ::reviewcoach::escape {text} {
    regsub -all {([][(){}*+?.^$|\\])} $text {\\\1} text
    return $text
}

# The label a phase block opens with: the words a reader needs, in the order
# the window's language puts them - "Opening phase", "Eröffnungsphase",
# "Phase d'ouverture". It used to be the English tag "Phase" followed by the
# translated noun, which reads backwards in English: "Phase opening".
proc ::reviewcoach::phaseLabel {name} {
    set word "[string totitle $name] phase"
    return [phrase "ReviewCoach[string totitle $name]Phase" $word]
}

# Every label a phase block can carry: the English ones, the current
# language's, and every other language's. A game reviewed before the language
# changed still has to lose the block it was written with, so a catalogue this
# session never sourced is read for its labels rather than skipped.
proc ::reviewcoach::phaseLabels {} {
    set out [list "Opening phase" "Middlegame phase" "Endgame phase"]
    foreach phase {Opening Middlegame Endgame} {
        set word [phaseLabel [string tolower $phase]]
        if {$word ne "" && $word ni $out} { lappend out $word }
    }
    if {[info exists ::languages]} {
        foreach lang $::languages {
            foreach phase {Opening Middlegame Endgame} {
                set word [::reviewreport::catalogueWord $lang ReviewCoach${phase}Phase]
                if {$word ne "" && $word ni $out} { lappend out $word }
            }
        }
    }
    return $out
}

# A move label in the window's language, through the same table the scoresheet
# uses: a banned word has to be banned in the language the answer is written in.
proc ::reviewcoach::labelWord {label} {
    if {[llength [info commands ::movelabels::text]]} {
        return [::movelabels::text $label]
    }
    return $label
}

# The language the coach writes in: the one the window is showing, named the way
# a model recognises it. English is the prompts' own language and needs no
# directive; an unknown letter gets none rather than a wrong one.
proc ::reviewcoach::answerLanguage {} {
    set lang ""
    catch { set lang $::language }
    set names {
        K Catalan   C Czech      D German     F French     G Greek
        H Hungarian I Italian    N Dutch      O Norwegian  P Polish
        B Portuguese R Russian   Y Serbian    S Spanish    U Finnish
        W Swedish   M Chinese    T Turkish    J Serbian    A Japanese
        L Romanian  V Hebrew     Z Swahili    h Hindi      Q Ukrainian
        b Bengali   k Korean     g Bulgarian  d Danish
    }
    if {[dict exists $names $lang]} { return [dict get $names $lang] }
    return ""
}

# One line, appended to a prompt: the answer is prose, and it is prose in the
# language the reader chose. Empty for English, which the prompt already uses,
# so an English prompt is byte-identical to what it was before the languages
# existed. The trailing newline is part of the line.
proc ::reviewcoach::languageDirective {} {
    set name [answerLanguage]
    if {$name eq ""} { return "" }
    return "- Write the answer in $name. Keep SAN moves exactly as FACTS writes them; every other word belongs to that language.\n"
}

# The summary's shape is English labels the parser reads back, so only the
# text after them is translated.
proc ::reviewcoach::summaryLanguageDirective {} {
    set name [answerLanguage]
    if {$name eq ""} { return "" }
    return "- Write the text of each line in $name, but keep the labels SUMMARY: and OPENING: exactly as written, and write NONE exactly as written when FACTS gives no opening name.\n"
}

proc ::reviewcoach::banWords {label} {
    set out {}
    foreach w {inaccuracy mistake blunder miss} {
        if {$w ne $label} {
            lappend out "\"$w\""
            # The same ban in the language the answer is written in: telling a
            # model not to use "mistake" does not stop it using "error".
            set word [labelWord $w]
            if {$word ne $w} { lappend out "\"$word\"" }
        }
    }
    return [join $out {, }]
}

# ── the prompts a review asks ───────────────────────────────────────────────
#
# Each question is built in two parts: what is particular to it (its move, its
# phase, its label and the words it may not use), and the rules that hold for
# every question of its kind. The per-item path composes the two, because it
# sends one question; the batch sends the shared part once per kind, so ten
# annotated moves do not carry ten copies of the same rules. Every question a
# caller sees is therefore identical in both paths; only the packing changes.
#
# One rule per line, one idea per rule. A rule that can be read two ways is a
# rule the model will break in the way it read it: "do not describe what a line
# shows beyond the moves printed in it" forbade adding to the line and could be
# read as an instruction to recite it - the opposite of the rule that forbids
# reciting.

proc ::reviewcoach::moveRules {} {
    return "You are a chess coach annotating one move for a club player who will read the scoresheet later.

Rules:
- Write about this move only, and use only the FACTS.
- FACTS states one measurement per line, in our words, not words to copy: put the facts that answer the question into your own sentence, and never repeat a fact's phrasing as a fixed construction - the same words in every note read as boilerplate.
- Never name a piece, square or move that is not in FACTS. FACTS lists every piece on the board: a piece it does not list is not there.
- Name every move you mention by its annotation, with its number - 9.b3, 9...a6. Never name a move without its number, and never describe the piece and the squares it moved between instead.
- A move the game did not play is hypothetical, and written as one: what the side could have played, and the one consequence FACTS states for it. It carries its number like any other move, and is never written as a move that happened.
- Whether a move is hypothetical is a question about that move alone, not about the line it sits in: a move the game played is a fact and is written as one, and a move it did not play stays hypothetical however close to it that line runs.
- Go one move into a line: the move, and the consequence FACTS states for it. Never reach past a line's first move, and never describe a position no FACTS line states.
- A better move is treated as the punishment is: hypothetical, numbered, one move deep.
- FACTS gives you the punishment move and what it does, and says whether the game played it. Say what it did when it was played; when it was not, write it as what the side could have played, and never narrate what would have followed it: a continuation has left nothing to say.
- Do not claim a piece is undefended, unattacked or safe unless a FACTS line says so. The same holds for what a move attacked: FACTS names the targets a move hits, and a move it does not say hit anything hit nothing.
- Mention castling, en passant, repetition or the fifty-move rule only if FACTS mentions it.
- Never mention FACTS, the facts, the analysis, the evaluation or the engine: the reader does not see any of them. Never write that a reason is missing, not given or not captured.
- Write no digits except the number a move's annotation carries: no scores, percentages, accuracy figures or other move numbers. Material in words (\"two rooks\") is allowed when FACTS states it.
- Name the better move and what it achieves. If FACTS says nothing about what it achieves, name the move and stop. Never write that a machine preferred, liked or wanted a move.
- When a cost applies to the better move as well, FACTS says so. Never present a shared property of the position as the cost of the move played.
- Write the better move as what would have happened in the sentence that names it, never as something that happened and never as a trailing clause. FACTS gives the balance after that move: draw the consequence from it yourself and write it in your own words - whether the move kept, changed or reversed the balance is your inference from that line, never a stock phrase copied from these rules.
- Plain prose, two or three sentences: no list, no heading, no preamble, no markdown.
"
}

# What one annotation is asked, in this move's own terms. The banned words are
# particular to the verdict, so they travel with the question and not with the
# shared rules: two blunders do not ban the same words as a mistake does.
proc ::reviewcoach::moveAsk {m} {
    set label [dict get $m classification]
    set whose [::facts::errorLabel $m]
    return "The move you are annotating is $whose. Its facts are the section \[facts error $whose\].
Say why this move is judged a $label: what it fails to prevent, what it allows, and what the better move achieves.
Do not open by repeating the move's number and side - its annotation already says both. Do not use the words [banWords $label]."
}

proc ::reviewcoach::movePrompt {m doc} {
    return "[moveAsk $m]\n[moveRules][languageDirective]FACTS:\n$doc"
}

proc ::reviewcoach::momentPrompt {m doc} {
    return [movePrompt $m $doc]
}

proc ::reviewcoach::phaseRules {} {
    return "You are a chess coach writing one paragraph about one phase of a game, for a club player who will read the scoresheet later.

Rules:
- Write about both sides by colour - \"White\" and \"Black\". Never address the reader as \"you\".
- Use only the FACTS. Never name a piece, square or move that is not in FACTS.
- FACTS states one measurement per line, in our words, not words to copy: put the facts that answer the question into your own sentence, and never repeat a fact's phrasing as a fixed construction - the same words in every note read as boilerplate.
- Do not call a move or a stretch of play an \"event\": the word means nothing to a player reading a scoresheet.
- Do not walk through the moves in order. That means no forward markers (\"first\", \"then\", \"next\", \"after that\", \"later\") and no backward ones (\"earlier\", \"before that\", \"finally\"): the scoresheet already lists the moves in order.
- Name a move only when you are stating what it allowed or prevented. Never simply report that a move was played.
- Name every move you mention by its annotation, with its number - 9.b3, 9...a6. Never name a move without its number, and never describe the piece and the squares it moved between instead.
- A move the game did not play is hypothetical, and written as one: what the side could have played, and the one consequence FACTS states for it. It carries its number like any other move, and is never written as a move that happened.
- Whether a move is hypothetical is a question about that move alone, not about the line it sits in: a move the game played is a fact and is written as one, and a move it did not play stays hypothetical however close to it that line runs.
- Go one move into a line: the move, and the consequence FACTS states for it. Never reach past a line's first move, and never describe a position no FACTS line states.
- Write a move FACTS calls better as what would have happened, never as something that happened, and never as a trailing clause after the sentence.
- Where FACTS says a cost applies to the better move too, it is not a cost of the move that was played: do not present it as one.
- Do not use chess-teacher adjectives (retreat, develop, passive, active, natural, aggressive) unless FACTS uses them, and never call a move a retreat because it went backwards.
- If one side was already completely winning, say what the losing side was still playing for instead of listing small errors.
- Never quote accuracy, centipawn, evaluation or ply figures, never give a percentage, and never compare the two sides' accuracy even in words. The reader sees the figures already.
- If FACTS says there are no moves you may name, write about the phase as a whole and name no move.
- Keep the sides distinct: never credit one side with the other's move.
- FACTS lists every piece on the board and whether each side has castled. A piece it lists was not lost, and a side it lists as castled did not still have to castle: never tell a reader that a side lost something it still holds.
- Plain prose: no list, no heading, no preamble, no markdown.
- End with one thing the side that fared worse should have done differently, stated in terms FACTS supports.
"
}

# The phase paragraph's focus: the state of the phase and the boundary reason
# are phase-conditional, so they live here while the shared rules hold the
# invariants and the opening has neither.
proc ::reviewcoach::phaseAsk {phase} {
    switch -- $phase {
        opening {
            return "You are writing about the opening phase: the section \[facts phase opening\]. Write a paragraph that describes how the opening went: who stood better by its end and what the opening produced for the middlegame. The opening has no boundary reason and no earlier state in FACTS; do not write about how it began."
        }
        middlegame {
            return "You are writing about the middlegame: the section \[facts phase middlegame\]. Write a paragraph that describes the middlegame as a phase. Begin with the reason FACTS gives for the middlegame beginning where it did; do not name the move that starts it. Say who stood better when it began, who stood better when it ended, and how the balance moved between the two; then what the phase was like - what the better side did to build or keep the advantage, and what the worse side was trying to do. The errors in this phase each have their own note: do not recount them here. Name a move only where the phase's story turns on it, and only for what it did to the balance."
        }
        endgame {
            return "You are writing about the endgame: the section \[facts phase endgame\]. Write a paragraph that describes the ending. Begin with the reason FACTS gives for the endgame beginning where it did; do not name the move that starts it. Say who stood better when it began and when it ended - whether the better side converted cleanly or let chances slip, and whether the worse side had a real chance. The errors in this phase each have their own note: do not recount them here. Name a move only where the story of the ending turns on it."
        }
    }
    error "Unknown phase \"$phase\""
}

proc ::reviewcoach::phasePrompt {phase doc} {
    return "[phaseAsk $phase]\n\n[phaseRules][languageDirective]FACTS:\n$doc"
}

proc ::reviewcoach::summaryRules {{hasTurn 1}} {
    # The move-and-cost rules say what only facts that exist can support. With
    # no turning move the review supplies neither the move nor a punishment for
    # it, so a rule that demanded them and a rule that forbade naming anything
    # not in FACTS could not both be obeyed - the model had to break one.
    if {$hasTurn} {
        set turnRules "- Name the move FACTS marks \"the game turned here\" in your first sentence, and do not say that any other move turned the game.
- FACTS gives the punishment's consequence, never a continuation. Do not narrate a line of moves: say what the punishment did.
- Prefer the consequence to the sequence: Black taking on e4 and losing the queen for a rook is a summary; naming each move in order is not. If FACTS gives the net exchange, put it in the first sentence.
- What the error cost is what FACTS says the punishment did: the net material if FACTS gives it, otherwise what the punishment took. When FACTS says the punishment according to the engine ends in checkmate, the forced mate the move allowed is the cost, not the pawn the line happened to collect on the way. That line is the engine's, not necessarily the game's: say the move allowed a forced mate, and say the game ended in mate only if the moves FACTS says were played do. If FACTS calls the punishment a fork, the fork is how it happened."
    } else {
        set turnRules "- FACTS names no move the game turned on and no punishment for one. Name none: never say a move turned the game, decided it, or cost either side anything, and open the summary with what the facts do show about the result and where the game stood."
    }
    return "You are a chess coach writing the closing note of a game review, for a club player who will read the scoresheet later.

Rules:
- Write about both sides by colour - \"White\" and \"Black\". Never address the reader as \"you\".
- Use only the FACTS. Never name a piece, square or move that is not in FACTS.
- FACTS states one measurement per line, in our words, not words to copy: put the facts that answer the question into your own sentence, and never repeat a fact's phrasing as a fixed construction - the same words in every note read as boilerplate.
- Never quote accuracy, Elo, centipawn, evaluation or percentage figures, and never count moves or errors.
- Do not call a move great, brilliant, best, an inaccuracy, a mistake or a blunder: the scoresheet already labels it. Say what it did or allowed.
- Name every move you mention by its annotation, with its number - 9.b3, 9...a6. Never name a move without its number, and never describe the piece and the squares it moved between instead.
- A move the game did not play is hypothetical, and written as one: what the side could have played, and the one consequence FACTS states for it. It carries its number like any other move, and is never written as a move that happened.
- Whether a move is hypothetical is a question about that move alone, not about the line it sits in: a move the game played is a fact and is written as one, and a move it did not play stays hypothetical however close to it that line runs.
- Go one move into a line: the move, and the consequence FACTS states for it. Never reach past a line's first move, and never describe a position no FACTS line states.
- When you name a better move, say what it achieves, in the same sentence that names it. If FACTS says nothing about that, name the move and stop. Never write that a machine preferred, liked or wanted a move, and never explain what is missing.
- Never invent an opening name, never quote an ECO code, and never say a name is missing: the header carries the code.
$turnRules
- The FACTS line that gives the game's turns is where the result stood, not a verdict on one move: a side can hold a decisive lead from move N and lose it later, and that line names a turn-back by the move where the evaluation returned, not by the move that caused it. Never say one move settled the game, or that its outcome was clear from there on, unless the line shows a lead holding from that move to the end; and use only the move numbers that line carries.
- No list, no heading, no preamble, no markdown.
"
}

# The summary is the one answer with labels of its own, and the one a model
# confuses with the answer labels: in a live run it wrote "[summary]: The game
# turned on move 27 ..." followed by "OPENING:", then corrected itself
# mid-answer. Say that the lines are inside this one answer, and name them
# before describing them.
proc ::reviewcoach::summaryAsk {{hasTurn 1}} {
    # The first sentence's requirement is a condition on the facts: with no
    # turning move, asking for it names a move FACTS forbids.
    if {$hasTurn} {
        set openSentence "The first sentence must name the move the game turned on and what it cost: the net material if FACTS gives it, else the finish FACTS says the punishment forced - as in \"the game turned on move 9, when Black's queen took the pawn on e4 and was won for a rook\". When FACTS says the punishment according to the engine ends in checkmate, say that the move allowed a forced mate, not the material the line collected on the way. Never state material or a finish FACTS does not give."
    } else {
        set openSentence "FACTS names no move the game turned on, so name none and give no cost: open with what the facts do show about the result and where the game stood, and never say a move turned the game or decided it."
    }
    return "[summaryLanguageDirective]Answer in exactly two lines, in this order, each beginning at the start of a line. Both are this one answer: SUMMARY: and OPENING: are labels inside it, not separate answers, and nothing is written before the first of them.
SUMMARY: one short paragraph giving the whole game overview. $openSentence Then say how each side played this game, taking each level from the FACTS line \"the level this game's play showed\" and writing it about the play - \"White played like a grandmaster in this game\", never \"White is a grandmaster\". Then say, in one general statement, what most of the weaker side's errors had in common, from the FACTS list of that side's errors and what answered each: the kind of mistake that came up more than once, and what correcting it would have changed. Do not name or recite a single error - each one is already annotated on the scoresheet - and do not use the words habit or pattern: one game shows neither. Do not explain the mechanism; the reader has the scoresheet. Do not mention an error that did not change the result.
OPENING: the opening's name as a player writes it, and nothing else - no judgement, no moves, no events. If FACTS gives no name, write exactly NONE and nothing else about it."
}

proc ::reviewcoach::summaryPrompt {doc} {
    # One derivation, from the facts the question is sent with: the rules and
    # the ask say what only this document can support.
    set hasTurn [expr {[string first "the game turned here" $doc] >= 0}]
    return "[summaryRules $hasTurn][summaryAsk $hasTurn]\nFACTS:\n$doc"
}

proc ::reviewcoach::parseSummary {text} {
    set out [dict create summary "" opening ""]
    # A model that writes its labels on one line is still giving both values -
    # "SUMMARY: ... OPENING: ..." arrived from a live run. Break the line
    # before LEVEL: and OPENING: wherever they sit, so the labels are read the
    # same way however the model laid them out. LEVEL: is no longer asked for:
    # breaking it out keeps an old reply's level text from sitting inside the
    # summary, and the line itself is read past.
    # Anchored: a label opens a line or follows a sentence end. Unanchored, the
    # first sentence of a summary that said "the opening: a Sicilian" was split at
    # "opening:" and the rest became a fake OPENING line.
    # A full-width or Devanagari sentence end needs no space after it: a Chinese
    # answer writes "。LEVEL:" and the label is still the start of a line.
    regsub -all -nocase {(^[ \t]+|[.!?][ \t]+|[\u3002\uff01\uff1f\u0964][ \t]*)(level):} $text "\\1\n\\2:" text
    regsub -all -nocase {(^[ \t]+|[.!?][ \t]+|[\u3002\uff01\uff1f\u0964][ \t]*)(opening):} $text "\\1\n\\2:" text
    set seen 0
    # The block a line currently belongs to, so a model that wraps the paragraph
    # keeps its continuation lines. Each block is written on one line, so those
    # lines are joined with a space.
    set current ""
    foreach line [split $text "\n"] {
        set t [string trim $line]
        if {$t eq ""} continue
        set matched ""
        foreach tag {SUMMARY LEVEL OPENING} {
            if {[string match -nocase "${tag}:*" $t]} { set matched $tag ; break }
        }
        if {$matched ne ""} {
            # A LEVEL line still counts as a label here: a reply that is only
            # that line must not fall back to treating the whole reply as the
            # summary.
            set seen 1
            if {$matched eq "LEVEL"} { set current "" ; continue }
            set current [string tolower $matched]
            set value [string trim [string range $t [expr {[string length $matched] + 1}] end]]
            # An empty labelled line is not a value: it must not wipe the
            # block a previous line filled, nor be mistaken for no labels.
            if {$value ne ""} {
                dict set out $current $value
            }
            continue
        }
        if {$current eq ""} continue
        # A model's own label (MOTIFS:) is not a continuation of our block.
        if {[regexp {^[A-Z][A-Z0-9 ]*:} $t]} { set current "" ; continue }
        # Only the summary wraps, and the opening's name may start on the line
        # after its label. Once OPENING: already holds a value, an unlabelled
        # line is prose the model added and is not folded into the name.
        if {$current ne "summary" \
                && !($current eq "opening" && [dict get $out opening] eq "")} continue
        if {[dict get $out $current] ne ""} {
            dict set out $current "[dict get $out $current] $t"
        } else {
            dict set out $current $t
        }
    }
    if {!$seen} {
        # no labels at all: the whole answer is the summary
        dict set out summary [string trim $text]
    }
    # "NONE" is the answer the prompt asks for when there is no opening name.
    if {[string match -nocase {none*} [dict get $out opening]]} {
        dict set out opening ""
    }
    return $out
}

# ── prompts for a whole review ──────────────────────────────────────────────

proc ::reviewcoach::gameMeta {} {
    set game [dict create result "" opening ""]
    catch { dict set game result [string trim [sc_game tags get Result]] }
    catch { dict set game opening [string trim [sc_game tags get Opening]] }
    # A header with only an ECO code still has a name in the opening table;
    # the prose must not say the name is missing when it can be derived.
    if {[dict get $game opening] eq ""} {
        set eco ""
        catch { set eco [string trim [sc_game tags get ECO]] }
        if {$eco ne "" && [llength [info commands ::auto_comment::getOpeningName]]} {
            set name ""
            catch { set name [::auto_comment::getOpeningName $eco] }
            if {$name ne "" && $name ne $eco} { dict set game opening $name }
        }
    }
    return $game
}

# The prompts a review asks for: one for each mistake, miss or blunder (capped
# at ten moves), then one per phase with figures, then the summary. That is the
# order they are asked in, and it is a reading order: the whole review is one
# request, so one answer is in the model's context when the next is written.
# The errors come first and the phases and the summary last, because those two
# are the model's account of the game, and it knows what happened once it has
# argued through the moves that decided it. Asking for the summary first meant
# writing the verdict before a single error had been reasoned through.
# A key moment that is a good move gets no prompt: the move prompt asks what
# the move failed to do, which is the wrong question there, and tier 2 is
# mistakes only.
# No token cap. A cap is on the whole completion, and a model that reasons before
# it writes spends it on the reasoning: a budget sized for the answer turns into
# a shorter answer, or - when the thinking eats all of it - into none at all,
# which is how a phase came out with figures and no prose. The length is asked
# for in the prompt instead, where the model can see it; the stored text is not
# cut by length, because a cut would drop the answer's own labels.
proc ::reviewcoach::buildPrompts {moves game} {
    set prompts {}
    # The facts are built once, as one document, and sent once with the batch.
    # Three builders each embedding their own slice meant the game-level facts
    # travelled in the request five times, and a phase question could not see
    # the lines that explain the errors inside its own phase.
    set doc [factsDocument $moves $game]
    if {$doc eq ""} { return $prompts }
    # `prompt` is the whole question, for the path that asks one at a time;
    # `rules` and `ask` are the same text split, so the batch can send the
    # shared half once per kind. Both are built from one source, so the two
    # paths cannot drift into asking different questions.
    set n 0
    foreach m $moves {
        set cls ""
        catch { set cls [dict get $m classification] }
        if {[lsearch -exact {mistake miss blunder} $cls] < 0} continue
        if {[incr n] > 10} break
        # The answer label is the move, with its side, and it is the same name
        # as the section that question is about. The ply ("moment 16") looks
        # like a move number and is not one: a model told to answer as
        # [moment 16] has to be told what that means.
        set lbl "moment [dict get $m ply]"
        catch { if {[dict exists $m side]} { set lbl [::facts::errorLabel $m] } }
        lappend prompts [dict create kind moment key [dict get $m ply] label $lbl \
            prompt [momentPrompt $m $doc] \
            rules "[moveRules][languageDirective]" ask [moveAsk $m]]
    }

    set phases [::reviewreport::phaseSplit $moves]
    foreach ph {opening middlegame endgame} {
        set st ""
        catch { set st [dict get $phases $ph] }
        if {$st eq ""} { continue }
        lappend prompts [dict create kind phase key $ph label "phase $ph" \
            prompt [phasePrompt $ph $doc] \
            rules "[phaseRules][languageDirective]" ask [phaseAsk $ph]]
    }

    # Last, so it is written from the whole game as the model has just worked
    # through it rather than before it has read a single error. The rules and
    # ask name the turning move only when the document carries one.
    set hasTurn [expr {[string first "the game turned here" $doc] >= 0}]
    lappend prompts [dict create kind summary key 0 label summary \
        prompt [summaryPrompt $doc] rules [summaryRules $hasTurn] ask [summaryAsk $hasTurn]]
    return $prompts
}

# Every error carries the engine's answer to the move played. It is the line
# from the position after it, which the next analysed position's search started
# on, so it is the refutation rather than an inference from the alternative.
proc ::reviewcoach::withPunish {moves} {
    set out {}
    foreach m $moves {
        set cls ""
        catch { set cls [dict get $m classification] }
        if {[lsearch -exact {inaccuracy mistake miss blunder} $cls] >= 0
            && [dict exists $m ply]} {
            set ply [dict get $m ply]
            foreach cand $moves {
                if {[dict exists $cand ply] && [dict get $cand ply] == $ply + 1} {
                    set pv {}
                    if {[dict exists $cand best_pv_long]} { set pv [dict get $cand best_pv_long] }
                    if {![llength $pv] && [dict exists $cand best_pv]} {
                        set pv [dict get $cand best_pv]
                    }
                    if {[llength $pv]} {
                        dict set m punish_pv $pv
                        # And whether the game played that move. The line is
                        # the engine's answer to the position, and the game may
                        # have answered differently: a note that said "Black
                        # follows with the bishop to g5" described a move the
                        # game never played, because nothing in FACTS said so.
                        # The flag is what lets the prose write it as a fact
                        # when the game followed it and as hypothetical when it
                        # did not.
                        set was 0
                        catch { set was [expr {[dict get $cand played] eq [lindex $pv 0]}] }
                        # The UCI token is the engine's own spelling of the move
                        # and the SAN is the scoresheet's: castling, a promotion
                        # and an en-passant capture can be written two ways for
                        # one move. The same move written two ways is still the
                        # game's, and calling it hypothetical would be the
                        # original defect with the sides swapped.
                        if {!$was} {
                            catch {
                                set csan [::facts::moveSan $cand]
                                set psan [::facts::sanOf [dict get $cand fen_before] [lindex $pv 0]]
                                if {$csan ne "" && $psan ne "" && $csan eq $psan} { set was 1 }
                            }
                        }
                        dict set m punish_played $was
                        if {!$was} {
                            set reply [annotationOf $cand]
                            if {$reply ne ""} { dict set m punish_game_reply $reply }
                        }
                    }
                    break
                }
            }
        }
        lappend out $m
    }
    return $out
}

# The score and win chance of every move, so a question about a phase can see
# the direction of the game rather than only its own errors.
proc ::reviewcoach::scoreTable {moves} {
    set lines {}
    lappend lines "every move, from White's point of view: the move, the engine's score of the position it reached in pawns (a plus is White ahead, a minus Black; 'mate' is a forced mate), White's win chance of that position as a percentage, and a label where the move was an error"
    set row ""
    foreach m $moves {
        if {[dict exists $m unsearched]} continue
        if {![dict exists $m ply]} continue
        set ply [dict get $m ply]
        if {![string is integer -strict $ply]} continue
        set num [expr {($ply + 1) / 2}]
        set dots [expr {$ply % 2 ? "." : "..."}]
        set san [expr {[dict exists $m san] ? [dict get $m san] : "?"}]
        set score ""
        if {[dict exists $m eval_after_white]} { set score [dict get $m eval_after_white] }

        # A mate is a result, not a score: "+100.00" in a table is the engine's
        # sentinel leaking into prose the model will quote, so the score reads
        # "mate" and the row carries no percentage. The two are decided here, not
        # inside the win-chance branch: a mate has no win chance to print, and the
        # naming used to sit inside that branch and never be reached.
        set cell ""
        if {[string is double -strict $score]} {
            # The move labels' mate threshold (::movelabels::isMate): mate scores
            # encode past 90000, and a tablebase win in centipawns is not a mate.
            if {abs($score) >= 90000} {
                set cell [format "%d%s %s  mate" $num $dots $san]
            } elseif {[llength [info commands ::facts::winPct]]} {
                set pct [::facts::winPct $m eval_after_white]
                if {$pct ne ""} {
                    # Built outside expr: a `+` inside expr is a sign, not text,
                    # and expr hands back the number without it.
                    set shown [format "%+.2f" [expr {$score / 100.0}]]
                    set cell [format "%d%s %s  %s  %.0f%%" $num $dots $san $shown $pct]
                }
            }
        }
        if {$cell eq ""} { set cell [format "%d%s %s  -" $num $dots $san] }
        set cls ""
        catch { set cls [dict get $m classification] }
        if {[lsearch -exact {inaccuracy mistake miss blunder} $cls] >= 0} {
            append cell "  $cls"
        }
        # A White cell still waiting for its Black partner is written before
        # another White cell takes its place: a ply without a usable score is
        # left out of the collection, and pairing across the gap dropped the
        # earlier move from the table.
        if {$ply % 2 == 1} {
            if {$row ne ""} { lappend lines " $row" }
            set row $cell
        } else {
            lappend lines " $row       $cell"
            set row ""
        }
    }
    if {$row ne ""} { lappend lines " $row" }
    return $lines
}

# One document, one send. Each question names its own section, so the model
# reads the part it needs without the same text travelling six times.
proc ::reviewcoach::factsDocument {moves game} {
    set moves [withPunish $moves]
    set out {}
    set gf [gameFacts $moves $game]
    if {$gf ne ""} {
        lappend out "\[facts game\]"
        lappend out $gf
    }
    set table [scoreTable $moves]
    if {[llength $table] > 1} {
        lappend out ""
        lappend out "\[facts moves\]"
        foreach l $table { lappend out $l }
    }
    foreach ph {opening middlegame endgame} {
        set pf [phaseFacts $moves $ph]
        if {$pf eq ""} { continue }
        lappend out ""
        lappend out "\[facts phase $ph\]"
        lappend out $pf
    }
    # Every classified error, not only the ones that get an annotation: the
    # phase text has to be able to say what a move allowed, and the summary has
    # to be able to name the price.
    set seen {}
    foreach m $moves {
        set cls ""
        catch { set cls [dict get $m classification] }
        if {[lsearch -exact {inaccuracy mistake miss blunder} $cls] < 0} continue
        if {[dict exists $m ply]} {
            if {[lsearch -exact $seen [dict get $m ply]] >= 0} continue
            lappend seen [dict get $m ply]
        }
        lappend out ""
        lappend out "\[facts error [::facts::errorLabel $m]\]"
        lappend out [moveFacts $m]
    }
    return [join $out "\n"]
}

# A `format` string of the phase figures as a regular expression: everything is
# escaped and the conversions become number patterns, so a catalogue whose
# figures open with the numbers (Korean, Turkish: "%d-%d 이동 - ...") matches
# the same way as one that opens with a word. `%%` is the literal percent sign.
proc ::reviewcoach::figuresPattern {figures} {
    set out ""
    set i 0
    set n [string length $figures]
    while {$i < $n} {
        set rest [string range $figures $i end]
        if {[regexp {^%(%|\.?[0-9]*[df])} $rest conv]} {
            if {$conv eq "%%"} {
                append out "%"
            } elseif {[string index $conv end] eq "f"} {
                append out {[\d.]+}
            } else {
                append out {\d+}
            }
            incr i [string length $conv]
            continue
        }
        append out [escape [string index $figures $i]]
        incr i
    }
    return $out
}

# The label a phase block opens with and the figures that follow it, one pair
# per catalogue. The figures are what tells this layer's line from a reader's
# sentence that happens to name a phase: the label alone is words a reader may
# write ("[Opening phase] my own analysis"), and the whole figures string is
# what only this layer writes.
proc ::reviewcoach::phaseFigurePairs {} {
    set pairs {}
    set seen {}
    set english {moves %d-%d - accuracy W %.1f%% B %.1f%%, ACPL W %d B %d.}
    # The English labels and figures this layer has always written: a game
    # reviewed in English keeps being strippable after the window switches
    # language.
    foreach phase {Opening Middlegame Endgame} {
        lappend pairs [list "$phase phase" $english]
        lappend seen "$phase phase|$english"
    }
    # The window's own language, as the words this layer writes now - with no
    # language file read (a tclsh harness has none).
    set figures [phrase ReviewCoachPhase $english]
    foreach phase {Opening Middlegame Endgame} {
        set label [phaseLabel [string tolower $phase]]
        set key "$label|$figures"
        if {$label eq "" || $figures eq "" || [lsearch -exact $seen $key] >= 0} { continue }
        lappend seen $key
        lappend pairs [list $label $figures]
    }
    # A catalogue this session never sourced is read for its pair too: a game
    # reviewed before the language changed is replaced, not stacked.
    if {[info exists ::languages]} {
        foreach lang $::languages {
            set figures [::reviewreport::catalogueWord $lang ReviewCoachPhase]
            if {$figures eq ""} { continue }
            foreach phase {Opening Middlegame Endgame} {
                set label [::reviewreport::catalogueWord $lang ReviewCoach${phase}Phase]
                if {$label eq ""} { continue }
                set key "$label|$figures"
                if {[lsearch -exact $seen $key] >= 0} { continue }
                lappend seen $key
                lappend pairs [list $label $figures]
            }
        }
    }
    return $pairs
}

# The pattern a phase block is removed by: a label, then the figures that
# catalogue writes, then the rest of the line. A line that carries the label
# without the figures is the reader's, and is left alone.
proc ::reviewcoach::phaseStripPattern {} {
    set alts {}
    set figs {}
    foreach pair [phaseFigurePairs] {
        lassign $pair label figures
        set fp [figuresPattern $figures]
        if {$fp eq ""} { continue }
        lappend alts [format {\[%s\][ \t]+%s} [escape $label] $fp]
        if {[lsearch -exact $figs $fp] < 0} { lappend figs $fp }
    }
    # The blocks this layer wrote before the label reorder began with the
    # English "Phase" and a translated noun; their figures are one of the
    # catalogue strings above. Without an alternative here a re-review would
    # leave the old line beside the new one. The label itself may not cross a
    # line break either: a reader can write "[Phase" at the end of one line.
    if {[llength $figs]} {
        lappend alts [format {\[Phase [^\]\n]*\][ \t]+(?:%s)} [join $figs |]]
    }
    if {![llength $alts]} { return "" }
    return [format {(?:%s)[^\n]*} [join $alts |]]
}

# Remove the prose this layer wrote, keeping the review's own label, eval and
# marks. A phase block or a coach note is marked AND is one line: the block ends
# at the end of its line, so a note the user wrote below it is not taken with it.
# (The previous rule ran to the next "[" or the end of the comment, which ate
# everything the reader had added underneath.)
proc ::reviewcoach::strip {comment} {
    # The line may carry the coach's colour span; stripLine takes the wrapper
    # with it. A phase line is recognised by its label AND by the figures that
    # follow it: the label is words a reader may write, and a comment that says
    # "1. e4 e5 [Opening phase] my own analysis" is the reader's sentence, not
    # a block to delete.
    set pattern [phaseStripPattern]
    if {$pattern ne ""} {
        set comment [::commentcolors::stripLine $comment $pattern]
    }
    set comment [::commentcolors::stripLine $comment {\[Coach\][^\n]*}]
    # The removed line leaves its separator behind; a block at the end leaves one
    # trailing blank. Neither is prose, so neither is kept.
    regsub -all {[ \t]+\n} $comment "\n" comment
    regsub -all {\n\n\n+} $comment "\n\n" comment
    return [string trim $comment]
}

# The header block is labelled lines. The report's own header lines are
# indented under [Game review] and say "White:", "Black:" and "Phases:", so a
# label at the start of a line is this layer's and nobody else's. The lines it
# writes now carry no level label; an older review's Level line is still
# stripped, so its catalogue key stays.
proc ::reviewcoach::stripHeader {comment} {
    # The labels are written in the window's language; every language's
    # own labels are stripped as well, so a game written before the language
    # changed does not keep its old header beside the new one.
    set alts {}
    foreach word [headerLabels] { lappend alts [escape $word] }
    # A header line may carry the coach's colour span; the wrapper is part of
    # the line, not text before the label.
    set out [regsub -line -all "^(?:<span\[^>\]*>)?([join $alts |]):.*$" $comment ""]
    regsub -all {\n\n\n+} $out "\n\n" out
    return [string trim $out]
}

# The English labels, the current language's, and every other language's: a
# catalogue this session did not read is read for its words, so a header written
# before the language changed is replaced rather than left beside the new one.
proc ::reviewcoach::headerLabels {} {
    set out {Summary Level Opening}
    foreach pair {{ReviewCoachSummaryLabel Summary} \
                  {ReviewCoachLevelLabel Level} \
                  {ReviewCoachOpeningLabel Opening}} {
        set word [phrase [lindex $pair 0] [lindex $pair 1]]
        if {$word ne "" && $word ni $out} { lappend out $word }
    }
    if {[info exists ::languages]} {
        foreach lang $::languages {
            foreach key {ReviewCoachSummaryLabel ReviewCoachLevelLabel ReviewCoachOpeningLabel} {
                set word [::reviewreport::catalogueWord $lang $key]
                if {$word ne "" && $word ni $out} { lappend out $word }
            }
        }
    }
    return $out
}

# Take the coach's header block off, if this game has one.
proc ::reviewcoach::stripHeaderAtStart {} {
    if {[catch { sc_move ply 0 }] || [sc_pos location] != 0} { return }
    set old [sc_pos getComment]
    set new [stripHeader $old]
    if {$new ne [string trim $old]} { sc_pos setComment $new }
    return
}

# ── the prose layer: where the answers land, and how a re-run replaces them ──

# A user-visible string this module owns. A tclsh test has no language files, so
# a missing ::tr leaves the key - which is what Scid does for an untranslated
# string anyway.
proc ::reviewcoach::tr {key} {
    if {[llength [info commands ::tr]] == 0} { return $key }
    # No `return` inside the catch body: Tcl turns it into TCL_RETURN and catch
    # reports a failure, which would silently throw the translation away.
    set out $key
    catch { set out [::tr $key] }
    return $out
}

proc ::reviewcoach::say {key args} {
    if {[llength [info commands tk_messageBox]] == 0} { return }
    catch {
        tk_messageBox -icon info -title "scidCommunity" \
            -message [format [::reviewcoach::tr $key] {*}$args]
    }
    return
}

# Take this layer's old prose off one location of the game, once per run.
# Placement can write two answers to the same square - a move note and the phase
# block that ends there - and only the first write at a location clears what the
# previous review left: a second strip would take the first answer with it.
proc ::reviewcoach::stripAt {strippedVar loc} {
    upvar 1 $strippedVar stripped
    if {[dict exists $stripped $loc]} { return }
    dict set stripped $loc 1
    set old [sc_pos getComment]
    set new [::reviewcoach::strip $old]
    if {$new ne [string trim $old]} { sc_pos setComment $new }
}

# Put the answers where they belong, then hand control back to the driver.
#
#   summary  the labelled lines at the start of the game's comment (ply 0)
#   phase    a line at the phase's last move: its figures, then the prose
#   moment   "[Coach] ..." at the move the prompt was about
#
# Every block is written on one line. That is what makes the strip in
# ::reviewcoach::strip possible: the next run takes off the whole line and
# nothing else, so a note the reader wrote underneath survives.
#
# The previous run's blocks are taken off first - even where this run has no new
# text - so a phase whose answer failed cannot leave its old paragraph beside the
# new figures.
proc ::reviewcoach::place {p moves prompts results} {
    variable game
    if {$game ne "" && [gameNumber] ne $game} { return 0 }
    set phases {}
    catch { set phases [::reviewreport::phaseSplit $moves] }
    set cursor ""
    catch { set cursor [::review::cursorSave] }
    stripHeaderAtStart
    # Each destination is stripped once per run. A prompted move can also be the
    # last ply of a phase, so two answers land on one comment - and a strip
    # before each write deleted the answer the previous write had just put there.
    set stripped {}
    foreach m $moves {
        set ply [dict get $m ply]
        if {[catch { sc_move ply $ply }] || [sc_pos location] != $ply} { continue }
        stripAt stripped $ply
    }
    # The prompts are ASKED in reading order - the errors first, then the
    # game-level account - but a phase block and a moment note can land on the
    # same node: the phase anchors at its last ply, and that ply can itself be
    # a mistake. The order they are WRITTEN in is the order the reader sees, so
    # the phase goes first and the note under it, which is how the comment read
    # before the ask order changed. The summary is written at ply 0 and shares
    # no node with either.
    set order {}
    foreach want {phase moment summary} {
        foreach item $prompts {
            if {[dict get $item kind] eq $want} { lappend order $item }
        }
    }
    foreach item $order {
        set kind [dict get $item kind]
        set key [dict get $item key]
        set prompt [dict get $item prompt]
        set text ""
        catch { set text [dict get $results [list $kind $key $prompt]] }
        # A phase whose prose never arrived still gets its figures: the phase
        # happened, and an absent block reads as a bug in the review.
        if {$text eq "" && $kind ne "phase"} { continue }
        if {$kind eq "summary"} {
            if {[catch { sc_move ply 0 }] || [sc_pos location] != 0} { continue }
            set sm [::reviewcoach::parseSummary $text]
            set lines {}
            if {[dict get $sm summary] ne ""} {
                lappend lines "[phrase ReviewCoachSummaryLabel Summary]: [dict get $sm summary]"
            }
            set opening [dict get $sm opening]
            if {$opening ne ""} {
                lappend lines "[phrase ReviewCoachOpeningLabel Opening]: $opening"
            }
            if {![llength $lines]} { continue }
            set block [::commentcolors::wrapCoachLines [join $lines "\n"]]
            stripAt stripped 0
            set old [sc_pos getComment]
            sc_pos setComment [string trim "$old\n\n$block"]
            continue
        }
        if {$kind eq "phase"} {
            set st ""
            catch { set st [dict get $phases $key] }
            if {$st eq ""} { continue }
            set anchor [dict get $st to]
            if {[catch { sc_move ply $anchor }] || [sc_pos location] != $anchor} { continue }
            set fromMove [expr {([dict get $st from] + 1) / 2}]
            set toMove [expr {([dict get $st to] + 1) / 2}]
            # The label is the reader's words and the figures follow them, both
            # in the window's language.
            set figures [format [phrase ReviewCoachPhase \
                    {moves %d-%d - accuracy W %.1f%% B %.1f%%, ACPL W %d B %d.}] \
                $fromMove $toMove \
                [dict get $st accW] [dict get $st accB] \
                [dict get $st acplW] [dict get $st acplB]]
            set block "\[[phaseLabel $key]\] $figures"
            if {$text ne ""} {
                append block " " [string trim [regsub -all {\s+} $text " "]]
            }
            set block [::commentcolors::wrapCoach $block]
            stripAt stripped $anchor
            set old [sc_pos getComment]
            sc_pos setComment [string trim "$old\n\n$block"]
            continue
        }
        if {$kind eq "moment"} {
            if {[catch { sc_move ply $key }] || [sc_pos location] != $key} { continue }
            set note "\[Coach\] [string trim [regsub -all {\s+} $text " "]]"
            stripAt stripped $key
            set old [sc_pos getComment]
            sc_pos setComment [string trim "$old\n\n[::commentcolors::wrapCoach $note]"]
        }
    }
    catch { if {$cursor ne ""} { ::review::cursorRestore $cursor } }
    return 1
}

# Keep the notation FACTS wrote. `::auto_comment::cleanupText` upper-cases a
# lower-case piece letter, and a b-file pawn capture is spelled exactly like a
# lower-case bishop capture: `bxc6` came back as `Bxc6`, a different move from
# the one the scoresheet annotates. A reply that copied "9.bxc6" from FACTS was
# therefore saved as "9.Bxc6", and the move rules ask the model to copy each
# annotation as FACTS writes it - so this happens in a normal review. The
# cleaner has no board to ask; FACTS knows what it wrote.
#
# The evidence is the game, not the token. `Bxc6` is a pawn capture miscased
# only when the game cannot be naming a bishop capture on that square instead:
# a game whose own SANs include `Bxc6` has a move the capital belongs to, and
# rewriting the answer there misstates a real bishop capture. So a pawn capture
# is put back only where no move of the game is written the same way, and a game
# carrying both notations leaves the text as the model wrote it rather than
# guessing. The comparison ignores a trailing `+`, `#`, `!` or `?`: FACTS writes
# a bishop capture with check as `Bxc6+` and with mate as `Bxc6#`, and a bare
# `Bxc6` looked up against those spellings found nothing, so a real bishop
# capture with check was rewritten to the pawn capture. The annotation's anchor
# (`9.`, `9...`) is never touched - only the SAN token after it is put back.
proc ::reviewcoach::keepFactsSan {text moves} {
    # Every SAN the game carries, without its suffix, so a capital in the answer
    # can be recognised as a move rather than assumed to be the cleaner's doing.
    set gameSans {}
    foreach m $moves {
        set san ""
        catch { set san [::facts::moveSan $m] }
        if {$san ne ""} { lappend gameSans [string trimright $san "+#!?"] }
    }
    foreach m $moves {
        set san ""
        catch { set san [::facts::moveSan $m] }
        # Only a pawn capture is at risk: `b` is the one piece letter that is
        # also a file letter. FACTS writes a bishop capture with a capital, and
        # the cleaner leaves that alone.
        if {![regexp {^(b(x[a-h][1-8]))} $san -> all rest]} continue
        set wrong "B$rest"
        if {[string first $wrong $text] < 0} continue
        # The game may have the move the capital names. Then the answer is not a
        # miscased pawn capture but possibly a real bishop capture on that
        # square, and there is nothing to put back.
        if {[lsearch -exact $gameSans $wrong] >= 0} continue
        regsub -all "(^|\[^A-Za-z0-9\])${wrong}(\[^A-Za-z0-9\]|\$)" $text "\\1$all\\2" text
    }
    return $text
}

# The answers have landed (or the queue was cancelled): write what arrived, then
# tell the driver the run is over.
proc ::reviewcoach::finish {p moves prompts cb results errors cancelled} {
    variable game
    # Only an answer with the shape its question asked for is prose. The batch
    # path checks each answer as it parses; the queue and the re-ask did not, so a
    # model that answered "The opening was level." to a phase question put four
    # words on the scoresheet where a paragraph was asked for, and the same for a
    # summary that named one of its own labels. Every path ends here, so the
    # rule is applied once, here, and a refused answer is reported as missing
    # rather than written or silently dropped.
    set shaped [dict create]
    dict for {k txt} $results {
        set kind [lindex $k 0]
        # The cleaner may have turned a pawn capture into a piece capture; the
        # FACTS notation is what the scoresheet annotates and what the rules told
        # the model to copy, so it is restored before the answer is judged.
        set txt [keepFactsSan $txt $moves]
        set ok 1
        catch { set ok [answerFits $kind $txt] }
        if {$ok} {
            dict set shaped $k $txt
        } else {
            dict set errors $k "the answer did not have the shape the question asked for"
            # The prose queue cached it when it arrived; a refused answer left
            # there is served again by the next identical question instead of
            # asking the model.
            catch { dict unset ::reviewprose::cache $k }
        }
    }
    set results $shaped
    set placed 1
    catch { set placed [::reviewcoach::place $p $moves $prompts $results] }
    if {!$placed && $game ne "" && [gameNumber] ne $game} {
        # place already refused; say so once rather than finishing a review that
        # looks like the coach simply had nothing to add.
        ::reviewcoach::say ReviewCoachDiscarded
    }
    # A question that failed is prose the review does not have, and a review that
    # quietly writes none reads as "the coach had nothing to say". Say it once,
    # with the count and the first reason: a model that answered nothing (an
    # endpoint that spent its completion on reasoning, a wrong model name, a
    # refused request) is then diagnosable instead of guessed at.
    set nErr [dict size $errors]
    if {$nErr > 0 && !$cancelled} {
        set first ""
        catch {
            foreach k [dict keys $errors] { set first [dict get $errors $k] ; break }
        }
        ::reviewcoach::say ReviewCoachFailed $nErr [llength $prompts] \
            [expr {[llength $prompts] - $nErr}] $first
    }
    # Cancel keeps the prose that had already been written - it is part of a game
    # that was written - so say what that was.
    set kept [dict size $results]
    if {$cancelled && $kept > 0} {
        ::reviewcoach::say ReviewCoachKept $kept [llength $prompts]
    }
    set game ""
    # The run's own end is the callback's business, and a cancelled queue is not
    # a finished one: pass on which of the two closed it. The driver turns that
    # into the state a caller reads, so a review the user stopped is never
    # reported as a review that ran to the end.
    if {$cb ne ""} { catch { {*}$cb $cancelled } }
    return
}

# Take every coach block out of the game, on every planned move. Called before
# the writer, so a review run with the coach off does not leave the last run's
# prose behind, and before placement, so a new answer replaces the old one.
proc ::reviewcoach::clear {p results} {
    set moves {}
    catch { set moves [::reviewreport::collect $p $results] }
    set cursor ""
    catch { set cursor [::review::cursorSave] }
    stripHeaderAtStart
    foreach m $moves {
        set ply [dict get $m ply]
        if {[catch { sc_move ply $ply }] || [sc_pos location] != $ply} { continue }
        set old [sc_pos getComment]
        set new [::reviewcoach::strip $old]
        if {$new ne [string trim $old]} { sc_pos setComment $new }
    }
    catch { if {$cursor ne ""} { ::review::cursorRestore $cursor } }
    return
}

# Collect the facts, run the prompts and place the prose. Returns 1 when the
# queue started, 0 when there is nothing to ask (no provider, no moves).
#   onText, when given, is the caller's live view of the answer being written:
#   the coach carries it, unchanged, to whichever request asks the model (the
#   whole-game batch or the per-question queue). It knows nothing of what the
#   view shows.
proc ::reviewcoach::start {p results cb {onProgress ""} {onText ""}} {
    if {[llength [info commands ::reviewprose::run]] == 0} { return 0 }
    if {[llength [info commands ::auto_comment::providerReady]] == 0} { return 0 }
    set why ""
    catch { set why [::auto_comment::providerReady] }
    if {$why ne ""} {
        # The switch alone is not a provider. Say so once rather than finishing a
        # review that looks like it silently ignored the setting.
        ::reviewcoach::say ReviewCoachNoModel
        return 0
    }
    set moves {}
    catch { set moves [::reviewreport::collect $p $results] }
    if {![llength $moves]} { return 0 }
    set ::reviewcoach::game [gameNumber]
    set prompts [buildPrompts $moves [gameMeta]]
    if {![llength $prompts]} {
        set ::reviewcoach::game ""
        return 0
    }
    # The queue's own answer, not 1: a queue that refuses to start (one is
    # already running) must not leave this run waiting for a callback that will
    # never come.
    # One request for the whole game when there is more than one question: every
    # fact a question is built from is in hand before the first is asked, so five
    # round trips buy nothing but latency and five chances to fail. The per-item
    # queue is still there, and stays the path for a single question.
    if {[llength $prompts] > 1 && [llength [info commands ::auto_comment::queryAsync]] > 0} {
        if {[::reviewcoach::startBatch $p $moves $prompts $cb $onText]} { return 1 }
    }

    set started [::reviewprose::run $prompts $onProgress \
        [list ::reviewcoach::finish $p $moves $prompts $cb] $onText]
    if {!$started} { set ::reviewcoach::game "" }
    return $started
}

# Whether a whole-game request is out. ::reviewdriver::proseActive asks this so a
# batch keeps the run — and Cancel — open exactly as the per-question queue does.
proc ::reviewcoach::batchActive {} {
    if {$::reviewcoach::batchCancelled} { return 0 }
    # A retry waiting in its backoff is still a run in flight, and there is no
    # token while it waits: reporting "not active" between the failure and the
    # re-send would disable Cancel for exactly the window a reader is most likely
    # to press it.
    return [expr {$::reviewcoach::batchToken ne "" || $::reviewcoach::batchTimer ne ""}]
}

# Drop the whole-game request: the token is cancelled (the transport drops an
# answer it can no longer deliver) and the flag refuses one that is already in
# the event queue. Returns 1 when there was one to drop.
proc ::reviewcoach::batchStop {} {
    if {![::reviewcoach::batchActive]} { return 0 }
    catch { ::auto_comment::cancelAsync $::reviewcoach::batchToken }
    set ::reviewcoach::batchCancelled 1
    set ::reviewcoach::batchToken ""
    # A retry that is still waiting in its backoff has sent nothing, and the run it
    # belongs to is over.
    catch { after cancel $::reviewcoach::batchTimer }
    set ::reviewcoach::batchTimer ""
    return 1
}

# Ask every question in one request. Answers come back keyed the way the queue
# keys them ({kind key prompt}), so placement is the same code either way: a batch
# answer is not a second kind of answer.
#
# A reply that failed is reported by ::reviewcoach::finish as a run whose answers
# all failed, which is what it is - the message names the reason once.
proc ::reviewcoach::startBatch {p moves prompts cb {onText ""}} {
    set batch ""
    catch { set batch [::reviewprose::batchPrompt $prompts] }
    if {$batch eq ""} { return 0 }
    # The ceiling is the coach's Total time limit setting, passed by the
    # transport itself: a whole-game request carries more than a single answer,
    # and the setting's default lets a long generation run to its end.
    set token ""
    # Reset before the request, not after it: a transport that refuses returns no
    # token, and the scheduled ERROR callback was then swallowed by whatever the
    # previous batch's cancel had left here.
    set ::reviewcoach::batchCancelled 0
    set ::reviewcoach::batchAttempt 1
    set ::reviewcoach::batchStarted [clock milliseconds]
    set ::reviewcoach::batchTimer ""
    # The transport appends the reply to its callback; the live view rides beside
    # it so batchReply can carry the view to a retry.
    set done [list apply {{p moves prompts cb onText text} {
        ::reviewcoach::batchReply $p $moves $prompts $cb $text $onText
    }} $p $moves $prompts $cb $onText]
    catch {
        set token [::auto_comment::queryAsync $batch 0 $done "" $onText]
    }
    if {$token eq ""} {
        # The transport refused before it sent anything - no provider, no key, a
        # request it could not build - and it has already scheduled its ERROR
        # callback. The batch still owns the run: handing the questions back to
        # the per-question queue would start a second path that finishes the same
        # run, and the one that ran first would be the one nobody meant.
        return 1
    }
    set ::reviewcoach::batchToken $token
    return 1
}

# Whether an answer has the shape its question asked for. The summary is the one
# question whose answer carries labels of its own (SUMMARY:, OPENING:) while
# every answer begins with a bracketed label, and that is the shape a model
# mixes up: in a real review the summary's labelled lines were answered
# under the opening phase's label and the middlegame question went unanswered. An
# answer that contradicts its kind is treated as missing, so it is asked again.
proc ::reviewcoach::answerFits {kind text} {
    set t [string trim $text]
    # A placeholder is not an answer. A model that decides to be brief writes the
    # shape and none of the content - "Opening summary paragraph about French
    # Advance opening etc." - and every other check passes it: it names the
    # label, it has the right section, it is prose. Ten words is not a sentence;
    # the floors are below anything the questions ask for, so a terse answer
    # that is real still fits.
    set floor [dict get {summary 10 phase 10 moment 7} $kind]
    if {[llength [regexp -all -inline {\S+} $t]] < $floor} { return 0 }
    if {$kind eq "summary"} {
        # The labels, wherever the model put them: a summary answer with only
        # SUMMARY: is the shape a model produces when it runs the labels
        # together with the next question's answer. An old LEVEL line is not
        # required and does not refuse an answer that has the labels asked for.
        # The label shapes match what parseSummary reads, so an answer the
        # parser cannot split is refused rather than written as an empty block.
        if {![regexp -line -nocase {^\s*SUMMARY:} $t]} { return 0 }
        if {![regexp -nocase {(^|\n|[.!?][ \t]+|[\u3002\uff01\uff1f\u0964][ \t]*)[ \t]*OPENING:} $t]} { return 0 }
        # A SUMMARY: line with no text on it (or anywhere after it) is the
        # shape of an answer, not one: the parser is what says whether a
        # summary was actually written, and an empty one would leave place
        # with only the opening line and no retry.
        if {[dict get [::reviewcoach::parseSummary $t] summary] eq ""} { return 0 }
        return 1
    }
    if {$kind eq "phase"} {
        return [expr {![regexp -line -nocase {^\s*\**\s*(?:SUMMARY|LEVEL|OPENING)\s*:} $t]}]
    }
    return 1
}

# Ask the same whole-game question again after its backoff. The attempt is counted
# here, not in startBatch, so a retry cannot restart the count. onText is the same
# live view the failed attempt carried, so the retry's answer shows where the
# first one was shown.
proc ::reviewcoach::batchRetry {p moves prompts cb {onText ""}} {
    set ::reviewcoach::batchTimer ""
    if {$::reviewcoach::batchCancelled} { return }
    incr ::reviewcoach::batchAttempt
    set ::reviewcoach::batchStarted [clock milliseconds]
    set batch ""
    catch { set batch [::reviewprose::batchPrompt $prompts] }
    if {$batch eq ""} { return }
    set token ""
    set done [list apply {{p moves prompts cb onText text} {
        ::reviewcoach::batchReply $p $moves $prompts $cb $text $onText
    }} $p $moves $prompts $cb $onText]
    catch {
        set token [::auto_comment::queryAsync $batch 0 $done "" $onText]
    }
    set ::reviewcoach::batchToken $token
    return
}

# The whole-game answer arrives here. onText, when given, is the live view the
# request carried, so a retry of that request is asked with it too.
proc ::reviewcoach::batchReply {p moves prompts cb text {onText ""}} {
    # The reader cancelled while this request was out: the answer is dropped,
    # and the run was closed by ::reviewdriver::cancel when it happened. Placing
    # it would write prose into a game the reader had already stopped the review
    # of, and would close a run that is no longer open.
    if {$::reviewcoach::batchCancelled} {
        set ::reviewcoach::batchToken ""
        return
    }
    set ::reviewcoach::batchToken ""
    if {[string match "ERROR:*" $text]} {
        set reason [string trim [string range $text 6 end]]
        # The batch is the path a normal review takes, so a request that never
        # reached the model is asked again here exactly as the queue asks one
        # question again: same policy, same backoff, and the same refusal to
        # repeat anything that was being answered (::reviewprose::retryDelay).
        set delay [::reviewprose::retryDelay $reason \
            $::reviewcoach::batchAttempt $::reviewcoach::batchStarted]
        if {$delay ne "" && !$::reviewcoach::batchCancelled} {
            set ::reviewcoach::batchTimer [after $delay \
                [list ::reviewcoach::batchRetry $p $moves $prompts $cb $onText]]
            return
        }
        # One request failed, so every question in it went unanswered: the run
        # says so per question rather than as "1 of 6", which read like five had
        # been answered and one had not.
        set failure [::reviewprose::attempted $reason $::reviewcoach::batchAttempt]
        set errors [dict create]
        foreach item $prompts {
            set key [list [dict get $item kind] [dict get $item key] [dict get $item prompt]]
            dict set errors $key $failure
        }
        ::reviewcoach::finish $p $moves $prompts $cb {} $errors 0
        return
    }
    set answers [::reviewprose::parseBatch $text $prompts]
    set results [dict create]
    set missing {}
    # Only the answer the model was still writing when the reply was cut can end
    # mid-sentence: the last one that came back. The answers before it were
    # finished, and an OPENING line with no full stop is a whole answer.
    set lastId ""
    foreach item $prompts {
        set id [::reviewprose::itemId $item]
        if {[dict exists $answers $id] && [dict get $answers $id] ne ""} { set lastId $id }
    }
    foreach item $prompts {
        set id [::reviewprose::itemId $item]
        set k [list [dict get $item kind] [dict get $item key] [dict get $item prompt]]
        set txt ""
        catch { set txt [dict get $answers $id] }
        # A batch answer is written to the scoresheet like any other, so it is
        # cleaned like any other: no brackets of its own, no character cap.
        # A reply the transport says was cut at its budget loses the sentence the
        # model was still writing, as the queue's answers do.
        if {$txt ne ""} {
            set txt [::reviewprose::clean $txt]
            if {$id eq $lastId && [::reviewprose::wasCut]} {
                set txt [::reviewprose::wholeSentences $txt]
            }
        }
        if {$txt ne "" && [::reviewcoach::answerFits [dict get $item kind] $txt]} {
            dict set results $k $txt
        } else {
            lappend missing $item
        }
    }
    if {![llength $missing]} {
        # A batch answer is prose the game gets, so a game that changed under the
        # model is discarded by ::reviewcoach::place exactly as it is for the queue.
        ::reviewcoach::finish $p $moves $prompts $cb $results {} 0
        return
    }
    # Ask again for what the batch did not answer, and only that. A reply that
    # names three of four questions used to cost the fourth for good: one request
    # is a gamble, and a gamble needs a second ask rather than a message saying
    # the review has no prose. The questions are the per-item ones, so they carry
    # their own rules and facts; the answers that did arrive are kept beside them.
    set merge [list apply {{p moves prompts cb batch results errors cancelled} {
        set all [dict create]
        dict for {k v} $batch { dict set all $k $v }
        dict for {k v} $results { dict set all $k $v }
        set errs [dict create]
        foreach item $prompts {
            set k [list [dict get $item kind] [dict get $item key] [dict get $item prompt]]
            if {[dict exists $all $k]} continue
            set why "the answer did not name '[::reviewprose::itemId $item]'"
            catch { if {[dict exists $errors $k]} { set why [dict get $errors $k] } }
            dict set errs $k $why
        }
        ::reviewcoach::finish $p $moves $prompts $cb $all $errs $cancelled
    }} $p $moves $prompts $cb $results]
    set started 0
    catch { set started [::reviewprose::run $missing "" $merge $onText] }
    if {!$started} {
        # No queue to ask with, or one already running: say what arrived rather
        # than wait for a callback that will never come.
        set errs [dict create]
        foreach item $missing {
            set k [list [dict get $item kind] [dict get $item key] [dict get $item prompt]]
            dict set errs $k "the answer did not name '[::reviewprose::itemId $item]'"
        }
        ::reviewcoach::finish $p $moves $prompts $cb $results $errs 0
    }
    return
}
