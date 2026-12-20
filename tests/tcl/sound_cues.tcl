#!/usr/bin/env tclsh
# SPDX-License-Identifier: GPL-2.0-or-later
#
# sound_cues.tcl -- the annotation cues played when stepping forward.
#
#   tclsh tests/tcl/sound_cues.tcl
#
# Stepping forward onto a move marked !!, !, !?, ?!, ? or ?? plays that mark's
# cue, and a move with a comment plays the comment cue, so a game can be
# replayed - on an e-board, say - without watching the screen. The cue files are
# shipped in sounds/ and may be overridden by a theme.
#
# tcl/utils/sound.tcl is sourced whole with sound forced off, so its Setup
# plays nothing; the player is then replaced by a recorder, so what is
# asserted is the queue of sounds a step would play.

set fails 0
set checks 0
proc check {label cond {detail ""}} {
    incr ::checks
    if {$cond} {
        puts "  ok   $label"
    } else {
        incr ::fails
        if {$detail eq ""} { puts "  FAIL $label" } else { puts "  FAIL $label -- $detail" }
    }
}
proc checkEq {label got want} {
    check $label [expr {$got eq $want}] "got '$got' want '$want'"
}

set root [file normalize [file join [file dirname [info script]] .. ..]]

# What sound.tcl reads at load time. No audio package and no player: Setup
# finds none (auto_execok is answered "" for every player) and leaves sound off.
set ::scidShareDir $root
set ::windowsOS 0
set ::macOS 0
namespace eval ::utils::sound {}
set ::utils::sound::soundFolder [file join $root sounds]
set ::utils::sound::announceNew 0
set ::utils::sound::announceForward 0
set ::utils::sound::announceBack 0
proc tr {key} { return $key }
rename auto_execok _auto_execok
proc auto_execok {name} { return "" }
source [file join $root tcl utils sound.tcl]
rename auto_execok {}
rename _auto_execok auto_execok

# The recorder: what would be played, in order.
rename ::utils::sound::CancelSounds ::utils::sound::_realCancelSounds
proc ::utils::sound::PlaySound {s} { lappend ::played $s }
proc ::utils::sound::CancelSounds {} { lappend ::played CANCEL }
proc ::utils::sound::AnnounceMove {m} { lappend ::played "move $m" }
set ::utils::sound::hasSound 1

puts "the cue for each mark"
foreach {nag cue} {
    !! cue_brilliant  ! cue_good  !? cue_interesting
    ?! cue_dubious    ? cue_mistake  ?? cue_blunder
} {
    checkEq "$nag" [::utils::sound::CuesFor [list $nag] ""] [list $cue]
}
checkEq "a mark as \$4, the way a game stores it" [::utils::sound::CuesFor {$4} ""] cue_blunder
checkEq "or as a bare code" [::utils::sound::CuesFor {3} ""] cue_brilliant
checkEq "a mark that is not about the move (+-) has no cue" [::utils::sound::CuesFor {+- $18} ""] {}
checkEq "a move with no marks (getNags says 0) has none" [::utils::sound::CuesFor {0} ""] {}
checkEq "with two marks, the first move-quality one counts" \
    [::utils::sound::CuesFor {$18 ?! !} ""] cue_dubious

puts "\ncomments"
checkEq "a comment has its cue" [::utils::sound::CuesFor {} "Better was Nf3."] cue_comment
checkEq "after the mark's" [::utils::sound::CuesFor {??} "Loses the queen."] {cue_blunder cue_comment}
checkEq "a clock is not a comment" [::utils::sound::CuesFor {} {[%clk 0:05:12]}] {}
checkEq "nor an evaluation with an arrow" \
    [::utils::sound::CuesFor {} {[%eval 0.31] [%cal Ge2e4]}] {}
checkEq "but words beside them are" \
    [::utils::sound::CuesFor {} {[%eval -2.10] The losing move.}] cue_comment
checkEq "blank is not a comment" [::utils::sound::CuesFor {} "  \n "] {}

puts "\na step forward"
set ::utils::sound::annotationCues 1
set ::played {}
::utils::sound::AnnounceForwardFrom e4 {!} "Best by test."
checkEq "cues alone: the last step's sounds are cut, then the cues" \
    $::played {CANCEL sound_cue_good sound_cue_comment}

set ::played {}
::utils::sound::AnnounceForwardFrom e4 {} ""
checkEq "a plain move plays nothing and cuts nothing" $::played {}

set ::utils::sound::moveSoundOnly 1
set ::played {}
::utils::sound::AnnounceForwardFrom Qxf7# {!!} ""
checkEq "with move sounds on, the move's sound first, then the cue" \
    $::played {{move Qxf7#} sound_cue_brilliant}
set ::utils::sound::moveSoundOnly 0

set ::utils::sound::annotationCues 0
set ::played {}
::utils::sound::AnnounceForwardFrom e4 {??} "Ouch."
checkEq "with the option off, nothing" $::played {}

puts "\nthe main game"
proc sc_pos {sub} {
    switch -- $sub {
        getNags    { return {?} }
        getComment { return {[%clk 0:01:00] Drops a pawn.} }
    }
}
set ::utils::sound::annotationCues 1
set ::played {}
::utils::sound::AnnounceForward Nxe5
checkEq "the move just made is read from the game" \
    $::played {CANCEL sound_cue_mistake sound_cue_comment}
set ::utils::sound::annotationCues 0
set ::read 0
proc sc_pos {sub} { incr ::read; return "" }
set ::played {}
::utils::sound::AnnounceForward Nxe5
checkEq "with cues off the game is not read" $::read 0

puts "\na played move that follows the game (mouse or e-board)"
# addMoveUCI marks the follow as a played move; ::move::EnterVar's step
# forward then announces it once, with its cues after it.
proc sc_pos {sub} {
    switch -- $sub {
        getNags    { return {!!} }
        getComment { return "" }
    }
}
set ::utils::sound::annotationCues 1
proc followed {new fwd mso} {
    set ::utils::sound::announceNew $new
    set ::utils::sound::announceForward $fwd
    set ::utils::sound::moveSoundOnly $mso
    set ::played {}
    set ::utils::sound::playedMove 1            ;# what addMoveUCI does
    ::utils::sound::AnnounceForward Bxc6        ;# what EnterVar does
    set ::utils::sound::playedMove 0
    update
    return $::played
}
checkEq "nothing announced: the cue alone" [followed 0 0 0] {CANCEL sound_cue_brilliant}
checkEq "move sounds: the move once, then the cue (not the move twice)" \
    [followed 0 0 1] {{move Bxc6} sound_cue_brilliant}
checkEq "forward steps announced: the same" [followed 1 1 0] {{move Bxc6} sound_cue_brilliant}
checkEq "only new moves announced: the move is still said, and the cue once, after it" \
    [followed 1 0 0] {{move Bxc6} sound_cue_brilliant}
set ::played {}
::utils::sound::AnnounceForward Bxc6
checkEq "a plain step forward still follows the forward option" $::played \
    {CANCEL sound_cue_brilliant}
set ::utils::sound::announceNew 0
set ::utils::sound::announceForward 0
set ::utils::sound::moveSoundOnly 0

puts "\nthe files"
foreach cue {cue_brilliant cue_good cue_interesting cue_dubious cue_mistake cue_blunder cue_comment} {
    set f [file join $root sounds $cue.wav]
    check "$cue.wav is shipped" [file readable $f]
    check "$cue is loaded with the other sounds" [expr {$cue in $::utils::sound::soundFiles}]
    check "and a theme may replace it" [expr {$cue in $::utils::sound::themeSoundNames}]
    if {[file readable $f]} {
        set fh [open $f rb]
        set head [read $fh 12]
        close $fh
        check "$cue.wav is a WAV file" [expr {[string range $head 0 3] eq "RIFF"
            && [string range $head 8 11] eq "WAVE"}]
    }
}

# jottojott (#658): German switches the sound folder to deutsch_sounds, the
# spoken German moves, which has no cues; the cues went silent.
puts "\na language's own sound folder"
set ::utils::sound::soundFolder [file join $root sounds deutsch_sounds]
check "the German folder has no cues of its own" \
    [expr {![file exists [file join $::utils::sound::soundFolder cue_comment.wav]]}]
checkEq "a cue comes from the shipped sounds" [::utils::sound::SoundFile cue_comment] \
    [file join $root sounds cue_comment.wav]
checkEq "a spoken word still comes from the language's folder" [::utils::sound::SoundFile King] \
    [file join $root sounds deutsch_sounds King.wav]
set ::utils::sound::soundFolder [file join $root nonexistent]
checkEq "only cues are borrowed: a spoken word the folder lacks is not" \
    [::utils::sound::SoundFile King] ""
set ::utils::sound::soundFolder [file join $root sounds]

check "their source and licence are recorded" \
    [file readable [file join $root sounds cues-copyright.txt]]

puts "\nCuePending tracks active and queued annotation cues"
set ::utils::sound::currentSound ""
set ::utils::sound::soundQueue {}
checkEq "idle: not pending" [::utils::sound::CuePending] 0
set ::utils::sound::currentSound sound_King
set ::utils::sound::soundQueue {sound_e sound_4}
checkEq "only spoken move playing/queued: not pending" [::utils::sound::CuePending] 0
set ::utils::sound::soundQueue {sound_e sound_cue_good}
checkEq "cue queued behind a spoken move: pending" [::utils::sound::CuePending] 1
set ::utils::sound::currentSound sound_cue_good
set ::utils::sound::soundQueue {}
checkEq "cue currently playing: pending" [::utils::sound::CuePending] 1
set ::utils::sound::hasSound 0
checkEq "sound disabled: not pending" [::utils::sound::CuePending] 0
set ::utils::sound::hasSound 1
set ::utils::sound::soundQueue {sound_cue_comment}
set ::utils::sound::currentSound sound_cue_good
::utils::sound::SoundFinished
after cancel ::utils::sound::CheckSoundQueue
checkEq "gap between chained cues: still pending" [::utils::sound::CuePending] 1
set ::utils::sound::soundQueue {}
set ::utils::sound::currentSound sound_cue_comment
::utils::sound::SoundFinished
after cancel ::utils::sound::CheckSoundQueue
checkEq "after last cue finishes: not pending" [::utils::sound::CuePending] 0
set ::utils::sound::currentSound sound_cue_blunder
set ::utils::sound::soundQueue {sound_cue_comment}
::utils::sound::_realCancelSounds
checkEq "after CancelSounds: not pending" [::utils::sound::CuePending] 0

# Retired playback callbacks must not clear a replacement cue.
set oldToken $::utils::sound::playToken
incr ::utils::sound::playToken
set ::utils::sound::isPlayingSound 1
set ::utils::sound::currentSound sound_cue_good
set ::utils::sound::soundQueue {}
::utils::sound::SoundFinished $oldToken
checkEq "stale SoundFinished leaves replacement cue pending" [::utils::sound::CuePending] 1
::utils::sound::_realCancelSounds $oldToken
checkEq "stale watchdog CancelSounds leaves replacement cue pending" [::utils::sound::CuePending] 1
::utils::sound::SoundFinished $::utils::sound::playToken
after cancel ::utils::sound::CheckSoundQueue
checkEq "matching SoundFinished clears replacement cue" [::utils::sound::CuePending] 0

# scidsnd pipe reader drains stale lines when idle and honours playToken.
set tmpPipe [file tempfile tmpPipePath sound_cues.txt]
puts $tmpPipe "done1"
puts $tmpPipe "done2"
puts $tmpPipe "done3"
close $tmpPipe
set ::utils::sound::pipe [open $tmpPipePath r]
incr ::utils::sound::playToken
set scidOldToken $::utils::sound::playToken
incr ::utils::sound::playToken
set ::utils::sound::isPlayingSound 1
set ::utils::sound::currentSound sound_cue_good
set ::utils::sound::soundQueue {}
::utils::sound::ScidsndReadable ""
checkEq "scidsnd drain mode ignores stale line" [::utils::sound::CuePending] 1
::utils::sound::ScidsndReadable $scidOldToken
checkEq "scidsnd stale token ignores completion line" [::utils::sound::CuePending] 1
::utils::sound::ScidsndReadable $::utils::sound::playToken
after cancel ::utils::sound::CheckSoundQueue
checkEq "scidsnd matching token clears cue" [::utils::sound::CuePending] 0
close $::utils::sound::pipe
file delete $tmpPipePath

# A partial line on a non-blocking pipe (gets returns -1, not EOF) must not finish the cue.
lassign [chan pipe] pipeR pipeW
fconfigure $pipeR -blocking 0 -buffering line
fconfigure $pipeW -buffering line
set ::utils::sound::pipe $pipeR
incr ::utils::sound::playToken
set ::utils::sound::isPlayingSound 1
set ::utils::sound::currentSound sound_cue_good
set ::utils::sound::soundQueue {}
puts -nonewline $pipeW "do"
flush $pipeW
::utils::sound::ScidsndReadable $::utils::sound::playToken
checkEq "scidsnd partial line leaves cue pending" [::utils::sound::CuePending] 1
puts $pipeW "ne"
flush $pipeW
::utils::sound::ScidsndReadable $::utils::sound::playToken
after cancel ::utils::sound::CheckSoundQueue
checkEq "scidsnd completed line clears cue" [::utils::sound::CuePending] 0
close $pipeR
close $pipeW
set ::utils::sound::pipe ""
set ::utils::sound::hasSound 1

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
