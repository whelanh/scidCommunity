# Copyright (C) 2026 Tommaso Bergamasco
# SPDX-License-Identifier: GPL-2.0-or-later
#
# cb2_export.tcl -- sc_base export writes a ChessBase 2CBH database.
#
#   xvfb-run -a ./scidCommunity tests/tcl/cb2_export.tcl
#
# Imports three PGN games into a new SCID5 database, exports the filter
# with sc_base export ... 2CBH, imports the result into another SCID5
# database with the ChessBase reader and compares the games. Checks the
# counts the command returns (written games, skipped Chess960 game, lost
# tags and colours), that an existing database is never overwritten, the
# export of the current game, the export of a folder of databases, and
# that Stop removes the partial files.
# The byte layout is covered by gtest/test_cb2_writer.cpp.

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

set tmp /tmp
foreach v {TMPDIR TEMP TMP} {
    if {[info exists ::env($v)]} { set tmp $::env($v); break }
}
set stem [file join $tmp "scid_cb2_export_[pid]"]
set exts {.2cbh .2cbg .2cba .2lid .2lgd .2lcd}
proc cbFiles {path} {
    set found {}
    foreach ext $::exts {
        if {[file exists [file rootname $path]$ext]} { lappend found $ext }
    }
    return $found
}
proc writeFile {path data} {
    set fd [open $path w]
    fconfigure $fd -encoding utf-8
    puts -nonewline $fd $data
    close $fd
}
# The movetext of game n: the reader gives an empty Site or Round as "", not
# "?", so the tags are compared one by one where it matters.
proc pgnOf {n} {
    sc_game load $n
    set pgn [sc_game pgn]
    set body [string range $pgn [string first "\n\n" $pgn] end]
    return [string trim [string map {"\n" " "} $body]]
}

writeFile $stem.pgn {[Event "Test"]
[Site "Here"]
[Date "2020.01.02"]
[Round "3"]
[White "Doe, John"]
[Black "Roe, Jane"]
[Result "1-0"]
[WhiteElo "2100"]
[BlackElo "2000"]
[Opening "King's pawn"]

1. e4 {Open game.} e5 (1... c5 $1 {Sicilian}) 2. Nf3 $14 {[%cal Ga1a2,Bb1b2]} Nc6 1-0

[Event "Ending"]
[White "A"]
[Black "B"]
[Result "*"]
[SetUp "1"]
[FEN "4k3/8/8/8/8/8/4P3/4K3 w - - 0 1"]

1. e4 Kd7 2. e5 *

[Event "Fischer random"]
[White "C"]
[Black "D"]
[Result "*"]
[Variant "chess960"]
[SetUp "1"]
[FEN "bqnb1rkr/pp3ppp/3ppn2/2p5/5P2/P2P4/NPP1P1PP/BQ1BNRKR w HFhf - 0 9"]

10. Nb3 *
}

set src [sc_base create SCID5 ${stem}_src]
lassign [sc_base import $src $stem.pgn] count msg
check "the source database holds the three games" [expr {$count == 3}] "$count $msg"
sc_base switch $src

# The filter, into a new 2CBH database.
set res [sc_base export filter 2CBH $stem.2cbh]
lassign $res written warnings losses
check "two games are written" [expr {$written == 2}] $res
check "the Chess960 game is skipped and named" [string match "Game 3: Chess960*" $warnings] $warnings
check "the Chess960 game is counted" [expr {[dict get $losses chess960] == 1}] $losses
check "the Opening tag is counted as lost" [expr {[dict get $losses tags] >= 1}] $losses
check "the blue arrow is counted as lost" [expr {[dict get $losses colours] == 1}] $losses
check "all six files are written" [expr {[cbFiles $stem.2cbh] eq $exts}] [cbFiles $stem.2cbh]

# An existing database is refused and left as it was.
set size [file size $stem.2cbh]
check "an existing database is not overwritten" [catch {sc_base export filter 2CBH $stem.2cbh}]
check "the existing database is untouched" [expr {[file size $stem.2cbh] == $size}]

# Read back with the ChessBase reader.
set back [sc_base create SCID5 ${stem}_back]
lassign [sc_base import $back $stem.2cbh] count msg
check "both games read back" [expr {$count == 2}] "$count $msg"
sc_base switch $src
set before2 [pgnOf 2]
sc_base switch $back
set after1 [pgnOf 1]
check "the tags read back" [expr {[sc_game tags get White] eq "Doe, John"
    && [sc_game tags get Black] eq "Roe, Jane" && [sc_game tags get Round] eq "3"
    && [sc_game tags get Date] eq "2020.01.02" && [sc_game tags get WhiteElo] == 2100}]
foreach part {"1.e4 \{Open game.\} 1...e5 ( 1...c5 \$1 \{Sicilian\} ) 2.Nf3" "\[%cal Ga1a2\]" "Nc6 1-0"} {
    check "game 1 keeps: $part" [expr {[string first $part $after1] >= 0}] $after1
}
check "game 1 keeps its evaluation NAG" [regexp {Nf3 (\$14|\+=)} $after1] $after1
check "the set-up game reads back unchanged" [expr {[pgnOf 2] eq $before2}] "[pgnOf 2] <> $before2"
sc_base close $back

# The current game alone.
sc_base switch $src
sc_game load 2
lassign [sc_base export current 2CBH ${stem}_one.2cbh] written
check "the current game is written alone" [expr {$written == 1}]

# The export window's exportBaseToFile (Database > Export Filter to
# ChessBase, the switcher's menu), with the GUI helpers it calls stubbed:
# the log names the counts, and the current database is the same after.
package require Tk
wm withdraw .
namespace eval win { proc createDialog {w} { toplevel $w } }
namespace eval ERROR {
    variable UserCancel 2
    proc getErrorMsg {} { return "error" }
}
# Disabled like the real one, so a line written before enabling it is lost.
proc autoscrollText {bars frame text style} { ttk::frame $frame; text $text -state disabled; pack $text -in $frame }
proc progressBarSet {args} {}
proc busyCursor {args} {}
proc unbusyCursor {args} {}
proc tr {key} {
    if {$key eq "ExportLeftOut"} { return "<ExportLeftOut %d %d %d>" }
    return "<$key>"
}
array set ::tr {Stop Stop Close Close}
source [file join [file dirname [info script]] .. .. tcl tools import.tcl]

set other [sc_base create SCID5 ${stem}_other]
sc_base switch $other
importLogWindow .ipgnWin title
set res [exportBaseToFile .ipgnWin $src ${stem}_gui.2cbh]
set log [.ipgnWin.text get 1.0 end]
check "the window exports the filter of the chosen database" \
    [expr {$res eq {0 0} && [string match "<ExportingTo> [file tail ${stem}_gui.2cbh]...\n<Exported> 2 <games>.\n<ExportLeftOut 1 0 1>\n<ImportErrorsWarnings>\nGame 3: Chess960 game from a position that is not one of the 960\n*" $log]}] "$res $log"
check "the current database is the same after" [expr {[sc_base current] == $other}]
set res [exportBaseToFile .ipgnWin $src ${stem}_gui.2cbh]
check "the window reports an existing database as an error" \
    [expr {$res eq {1 0} && [string match "*already exists*" [.ipgnWin.text get 1.0 end]]}] $res
# The WM close button: Stop while the work runs, Close once it is done.
proc progressBarCancel {} { set ::progressCanvas(cancel) 1 }
set ::progressCanvas(cancel) 0
uplevel #0 [wm protocol .ipgnWin WM_DELETE_WINDOW]
check "closing the window while it works is Stop" \
    [expr {$::progressCanvas(cancel) == 1 && [winfo exists .ipgnWin]}]
importLogDone .ipgnWin
uplevel #0 [wm protocol .ipgnWin WM_DELETE_WINDOW]
check "closing the window when done closes it" [expr {![winfo exists .ipgnWin]}]
sc_base close $other

# A folder of Scid databases (Tools > Import/Export a Folder of Databases,
# direction Export): each .si5 becomes a .2cbh in the same subfolder, other
# files are ignored, a second run skips what is there, and a database open
# in the app is reported and left open.
proc progressBarCancel {} {}
set ::progressCanvas(cancel) 0
set root ${stem}_root
set out ${stem}_out
file mkdir [file join $root sub]
foreach rel {a sub/b} {
    set h [sc_base create SCID5 [file join $root $rel.si5]]
    sc_base import $h $stem.pgn
    sc_base close $h
}
file copy $stem.pgn [file join $root c.pgn]
sc_base switch $src
set before [sc_base current]
importFolderRun $root $out 0 1
set made [lsort [glob -nocomplain -directory $out -tails *.2cbh sub/*.2cbh]]
check "each Scid database becomes a 2CBH database in its subfolder" \
    [expr {$made eq {a.2cbh sub/b.2cbh}}] "$made\n[.ipgnWin.text get 1.0 end]"
check "the current database is put back after a folder export" \
    [expr {[sc_base current] == $before}]
set back [sc_base create SCID5 ${stem}_folderback]
lassign [sc_base import $back [file join $out sub b.2cbh]] n
check "the exported database reads back with its games" [expr {$n == 2}] $n
sc_base close $back
importFolderRun $root $out 0 1
set log [.ipgnWin.text get 1.0 end]
check "a second folder export skips every database" \
    [expr {[regexp -all {<AlreadyExistsSkipped>} $log] == 2}] $log
foreach f [glob -directory $out a.*] { file delete $f }
set open [sc_base open SCID5 [file join $root a.si5]]
importFolderRun $root $out 0 1
set log [.ipgnWin.text get 1.0 end]
check "a database open in the app is reported and stays open" \
    [expr {![file exists [file join $out a.2cbh]] && [string match "*a.si5\nerror\n*" $log]
           && [sc_base slot [file join $root a.si5]] == $open}] $log
check "the refusal adds no blank lines" [string match "*a.si5\nerror\n\nb.2cbh: *" $log] $log
sc_base close $open
# Flattened: every database lands in the output folder, a clash gets _2.
set h [sc_base create SCID5 [file join $root sub a.si5]]
sc_base import $h $stem.pgn
sc_base close $h
importFolderRun $root ${stem}_flat 1 1
set made [lsort [glob -nocomplain -directory ${stem}_flat -tails *.2cbh]]
check "a flattened folder export puts every database in one folder" \
    [expr {$made eq {a.2cbh a_2.2cbh b.2cbh}}] "$made\n[.ipgnWin.text get 1.0 end]"
destroy .ipgnWin

# Stop: the callback refuses after "init", so the export ends with
# UserCancel and leaves no files. Reports reach Tcl only every 1024 games
# and 30 ms, hence the many games.
set fd [open ${stem}_many.pgn w]
for {set i 0} {$i < 20000} {incr i} { puts $fd "\[Result \"*\"\]\n\n1. e4 e5 *\n" }
close $fd
set many [sc_base create SCID5 ${stem}_many]
sc_base import $many ${stem}_many.pgn
sc_base switch $many
proc ::progressCallBack {args} {
    if {[lindex $args 0] eq "init"} { return }
    error stop
}
set code [catch {sc_base export filter 2CBH ${stem}_stop.2cbh} msg]
check "Stop ends with an error" [expr {$code == 1}] "$code $msg"
check "Stop reports UserCancel" [expr {$::errorCode == 2}] $::errorCode
check "Stop leaves no files" [expr {[cbFiles ${stem}_stop.2cbh] eq ""}] [cbFiles ${stem}_stop.2cbh]

foreach h [list $src $many] { sc_base close $h }
foreach f [glob -nocomplain $stem*] { file delete -force $f }

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
