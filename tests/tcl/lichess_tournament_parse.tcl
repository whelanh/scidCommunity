#!/usr/bin/env tclsh
# Copyright (C) 2026 Hugh Whelan
# SPDX-License-Identifier: GPL-2.0-or-later
#
# lichess_tournament_parse.tcl -- Tk-free tests for the Lichess broadcast
# reading in tcl/tools/lichess_tournament.tcl.
#
#   tclsh tests/tcl/lichess_tournament_parse.tcl
#
# Lichess serves the broadcast web pages behind an anti-bot challenge, so the
# selector list comes from https://lichess.org/api/broadcast/top and the moves
# come from the round's PGN export, which holds every game of the round. The
# checks below run on recorded replies, so they need no network and no display.

set fails 0
set checks 0

proc check {label cond {detail ""}} {
    incr ::checks
    if {$cond} {
        puts "  ok   $label"
    } else {
        incr ::fails
        if {$detail eq ""} {
            puts "  FAIL $label"
        } else {
            puts "  FAIL $label -- $detail"
        }
    }
}

proc checkEq {label got want} {
    check $label [expr {$got eq $want}] "got '$got' want '$want'"
}

set root [file normalize [file join [file dirname [info script]] .. ..]]
source [file join $root tcl tools lichess_tournament.tcl]
source [file join $root tcl tools woodpecker_core.tcl]

set dir [file join [expr {[info exists ::env(TMPDIR)] ? $::env(TMPDIR) : "/tmp"}] \
    "lichess_tournament_parse_[pid]"]
catch {file delete -force $dir}
file mkdir $dir

proc writeFile {path text} {
    set fh [open $path w]
    fconfigure $fh -encoding utf-8
    puts -nonewline $fh $text
    close $fh
}

# ------------------------------------------------------------- reply shapes --
# What /api/broadcast/top answers: active and upcoming are lists of {tour
# round} pairs, past is a page object, and each round carries its own slug.
set listReply {{
  "active": [
    {"tour": {"id": "qfkdt8mn", "name": "FIDE World Chess Championship 2026",
              "slug": "fide-world-chess-championship-2026"},
     "round": {"id": "bAU22Apj", "name": "Game 11", "slug": "game-11",
               "ongoing": true}},
    {"tour": {"id": "abc", "name": "Campionato Italiano 2026",
              "slug": "campionato-italiano-2026"},
     "round": {"id": "xKSgFf49", "name": "Round 7", "slug": "round-7"}}
  ],
  "upcoming": [
    {"tour": {"id": "u1", "name": "Some Open", "slug": "some-open"},
     "round": {"id": "up1", "name": "Round 1", "slug": "round-1"}}
  ],
  "past": {"currentPage": 1, "maxPerPage": 20, "currentPageResults": []}
}}

# A round export: two games, each with its own GameURL, one of them carries a
# black-to-move position. The move parser must only see the one asked for.
set roundPgn {[Event "Test Open"]
[Site "Portimao, Portugal"]
[Round "1.1"]
[White "Lagarde, Maxime"]
[Black "Kollars, Dmitrij"]
[Result "1-0"]
[GameURL "https://lichess.org/broadcast/test-open/round-1/ROUND01/CHAPTERA"]

1. e4 { [%eval 0.18] } 1... e5 2. Nf3 *

[Event "Test Open"]
[Site "Portimao, Portugal"]
[Round "1.2"]
[White "Other, Player"]
[Black "Someone, Else"]
[Result "*"]
[GameURL "https://lichess.org/broadcast/test-open/round-1/ROUND01/CHAPTERB"]

1. d4 { [%eval -0.20] } 1... d5 2. c4 e6 *

}

set roundFile [file join $dir round.pgn]
writeFile $roundFile $roundPgn

# --------------------------------------------------------------- the listing --
puts "\nthe broadcast list"
set listFile [file join $dir broadcast.json]
writeFile $listFile $listReply
set tours [::lichess_tournament::parseBroadcasts $listFile]

check "two rounds are offered" [expr {[llength $tours] == 4}]
checkEq "the first is named after the tournament and its round" \
    [lindex $tours 0] "FIDE World Chess Championship 2026 - Game 11"
checkEq "its URL is the round page, the one .pgn is appended to" \
    [lindex $tours 1] \
    "https://lichess.org/broadcast/fide-world-chess-championship-2026/game-11/bAU22Apj"
checkEq "the second round follows" [lindex $tours 2] \
    "Campionato Italiano 2026 - Round 7"
check "a round that has not started is not offered" \
    [expr {[lsearch -exact $tours "Some Open - Round 1"] < 0}]

# An anti-bot page answers 200 with HTML, and the reader must say so rather
# than report a confusing parse error.
puts "\na challenge page instead of the API"
set blockedFile [file join $dir blocked.json]
writeFile $blockedFile "<!DOCTYPE html><html><title>Just a moment...</title></html>"
check "a web page is reported as such" \
    [catch {::lichess_tournament::parseBroadcasts $blockedFile} err] "no error"
check "and the message names the missing data" \
    [expr {[string first "did not return broadcast data" $err] >= 0}] $err

# ------------------------------------------------------------ picking a game --
puts "\none game out of the round"
set chapterA "https://lichess.org/broadcast/test-open/round-1/ROUND01/CHAPTERA"
set chapterB "https://lichess.org/broadcast/test-open/round-1/ROUND01/CHAPTERB"

set gameA [::lichess_tournament::extractGameFromPgn $roundPgn $chapterA]
check "only the first game's headers come back" \
    [expr {[regexp -all {\[Event } $gameA] == 1}]
check "and they are the first game's player" \
    [expr {[string first {Lagarde, Maxime} $gameA] >= 0}]

set movesA [::lichess_tournament::extractMovesFromPgnText $gameA]
checkEq "its moves are parsed" [llength $movesA] 3
checkEq "first move" [lindex [lindex $movesA 0] 0] "e4"
checkEq "last move" [lindex [lindex $movesA end] 0] "Nf3"
check "its comment is kept" \
    [expr {[string first "%eval 0.18" [lindex [lindex $movesA 0] 1]] >= 0}]

set movesB [::lichess_tournament::extractMovesFromPgnText \
    [::lichess_tournament::extractGameFromPgn $roundPgn $chapterB]]
checkEq "the other game has its own moves" [lindex [lindex $movesB 0] 0] "d4"
checkEq "and its own count" [llength $movesB] 4

check "a chapter the export does not hold yields nothing" \
    [expr {[::lichess_tournament::extractGameFromPgn $roundPgn \
        "https://lichess.org/broadcast/test-open/round-1/ROUND01/NOPE"] eq ""}]

# A round with a single game still answers to its own chapter, and not to
# another game's chapter from the same round.
set oneGame {[Event "Test Open"]
[GameURL "https://lichess.org/broadcast/test-open/round-1/ROUND01/CHAPTERA"]

1. e4 *

}
check "a one-game export answers to its chapter" \
    [expr {[string first "1. e4" [::lichess_tournament::extractGameFromPgn \
        $oneGame "https://lichess.org/broadcast/test-open/round-1/ROUND01/CHAPTERA"]] >= 0}]
check "and not to another one" \
    [expr {[::lichess_tournament::extractGameFromPgn $oneGame \
        "https://lichess.org/broadcast/test-open/round-1/ROUND01/CHAPTERB"] eq ""}]

# Older exports without GameURL tags can only be handed over whole.
set untagged {[Event "Test Open"]

1. e4 *

}
check "an export without GameURL tags is kept whole" \
    [expr {[string first "1. e4" [::lichess_tournament::extractGameFromPgn \
        $untagged "https://lichess.org/broadcast/test-open/round-1/ROUND01/ANY"]] >= 0}]

# A reply body that is not a PGN must not be read as moves; downloadGameMoves
# rejects it before parsing.
puts "\na body that is not a PGN"
proc ::lichess_tournament::downloadUrl {url file} {
    writeFile $file "404 - Resource not found\n"
}
checkEq "a non-PGN body is an error" \
    [::lichess_tournament::downloadGameMoves "https://example.invalid/r.pgn" \
        $chapterA [file join $dir body.pgn]] -1

# --------------------------------------------- no chapter in the export ----
# A chapter the export does not hold (the game has not been published there
# yet) is a failed lookup, not a game with zero moves. Read as zero moves it
# becomes a baseline of 0, so the next poll appends from ply 0 and fails on
# the first move forever; on resume it reads as a game that was reset, and
# every move is demoted to a comment.
puts "\na chapter the export does not hold"
proc ::lichess_tournament::downloadUrl {url file} {
    writeFile $file $::roundPgn
    return $file
}
checkEq "an absent chapter is a failed lookup" \
    [::lichess_tournament::downloadGameMoves "https://example.invalid/r.pgn" \
        "https://lichess.org/broadcast/test-open/round-1/ROUND01/NOPE" \
        [file join $dir absent.pgn]] -1

# A matched game that has no moves yet is a real game of zero moves, so the
# lookup succeeds; the baseline still must not go backwards.
puts "\na matched game with no moves"
proc ::lichess_tournament::downloadGameMoves {pgnUrl gameUrl outFile} {
    return {}
}
proc ::lichess_tournament::getGameMoves {} {
    return {{e4 {}} {e5 {}}}
}
set ::lichess_tournament::tempDir $dir
checkEq "the move baseline does not go backwards" \
    [::lichess_tournament::updateGameFromPgn "https://example.invalid/r.pgn" 2 \
        $chapterA] 2

# Pausing, adding moves, then resuming must not demote them when the lookup
# failed.
puts "\na resume with a failed lookup"
proc ::lichess_tournament::downloadGameMoves {pgnUrl gameUrl outFile} {
    return -1
}
set ::demotions {}
proc ::lichess_tournament::demoteUserMovesToVariation {ply} {
    lappend ::demotions $ply
    # 0 = the demotion failed, so the branch stops here: the check is whether
    # it was attempted at all, and the rest of that path needs the whole game
    # engine stubbed out.
    return 0
}
proc sc_game {args} { return 1 }
proc sc_base {args} { return 0 }
proc winfo {args} { return 0 }
set ::lichess_tournament::isPaused 1
set ::lichess_tournament::gamePollingData \
    [dict create pgnUrl "https://example.invalid/r.pgn" gameUrl $chapterA \
        lastMoveCount 2]
::lichess_tournament::togglePause
checkEq "a failed lookup demotes nothing" $::demotions {}
::lichess_tournament::stopGamePolling

# A demotion puts the game back on the server's line, so the game is shorter
# than the stored baseline. The poll must store the shorter count: keeping the
# older, higher one makes the next polls add nothing and eventually skip the
# plies between the two.
puts "\na demotion lowers the baseline"
proc ::lichess_tournament::updateGameFromPgn {pgnUrl lastMoveCount gameUrl} {
    return 51
}
proc ::lichess_tournament::scheduleNextPoll {} {}
proc sc_game {args} { return "*" }
set ::lichess_tournament::isPaused 0
set ::lichess_tournament::gamePollingData \
    [dict create pgnUrl "https://example.invalid/r.pgn" gameUrl $chapterA \
        lastMoveCount 60]
::lichess_tournament::pollGameUpdates
checkEq "the stored baseline follows the game down" \
    [dict get $::lichess_tournament::gamePollingData lastMoveCount] 51

# The handled game is remembered so a PGN refresh does not treat the same game
# as newly opened; the finished-game path relies on stopping the timer without
# forgetting it, or every refresh would jump to the end and schedule another.
puts "\nstopping the poll and the handled game"
set ::lichess_tournament::lastHandledGameKey "db:7"
set keptFailed [catch {::lichess_tournament::stopGamePolling 1} keptErr]
checkEq "keeping the key leaves the game marked" \
    [expr {$keptFailed ? "error: $keptErr" : $::lichess_tournament::lastHandledGameKey}] \
    "db:7"
::lichess_tournament::stopGamePolling
checkEq "a plain stop forgets it" $::lichess_tournament::lastHandledGameKey ""

# Opening a game that is not a broadcast game must stop the monitoring that was
# running for the previous one: every poll edits whichever game is open, so a
# timer left running would append the broadcast game's moves to this one.
puts "\nthe user opens a non-broadcast game"
set ::stopped 0
set ::keptKeys {}
proc ::lichess_tournament::getBroadcastGameUrl {} {
    return ""
}
proc ::lichess_tournament::stopGamePolling {{keepKey 0}} {
    incr ::stopped
    lappend ::keptKeys $keepKey
    set ::lichess_tournament::gamePollingData {}
}
set ::lichess_tournament::tournamentModeActive 1
::lichess_tournament::onGameOpened
checkEq "monitoring stops" $::stopped 1
checkEq "the game is forgotten, so coming back jumps again" $::keptKeys {0}

# The same holds for a finished broadcast game: the Result check returns
# before the polling starts, and a timer left over from a live game would
# otherwise keep editing this one until its next tick noticed the result.
puts "\nthe user opens a finished broadcast game"
set ::stopped 0
set ::keptKeys {}
set ::curr_db "db"
set ::lichess_tournament::lastHandledGameKey ""
proc ::lichess_tournament::getBroadcastGameUrl {} {
    return "https://lichess.org/broadcast/test-open/round-1/ROUND01/CHAPTERA"
}
proc sc_game {args} { return "1-0" }
proc sc_move {args} { return 1 }
namespace eval ::notify {}
proc ::notify::PosChanged {args} {}
::lichess_tournament::onGameOpened
checkEq "monitoring stops for a finished game too" $::stopped 1
checkEq "the finished game stays marked, so the refresh does not jump again" \
    $::keptKeys {1}

# The poll that discovers the result stops the timer the same way: the update
# it just made may have scheduled a refresh, and that refresh must not jump the
# board to the end while the user is reading the finished game.
puts "\nthe poll finds the result"
set ::keptKeys {}
proc sc_game {args} { return "1-0" }
set ::lichess_tournament::isPaused 0
set ::lichess_tournament::gamePollingData \
    [dict create pgnUrl "https://example.invalid/r.pgn" gameUrl $chapterA \
        lastMoveCount 10]
::lichess_tournament::pollGameUpdates
checkEq "the finished game stays marked here too" $::keptKeys {1}

file delete -force $dir

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
