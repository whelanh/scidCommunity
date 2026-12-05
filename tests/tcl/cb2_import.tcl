# Copyright (C) 2026 Tommaso Bergamasco
# SPDX-License-Identifier: GPL-2.0-or-later
#
# cb2_import.tcl -- sc_base import reads ChessBase 2CBH and CBH databases.
#
#   xvfb-run -a ./scidCommunity tests/tcl/cb2_import.tcl
#
# Builds a two-record 2CBH database byte by byte (2027 layout: 208-byte
# header records), imports it into a new SCID5 database with sc_base import,
# and checks the counts, the tags, a variation and a comment. The format
# details are covered by gtest/test_codec_cb2.cpp; this checks the binary's
# own command, which chooses the reader by the .2cbh extension, and the
# import window's importPgnFile, which sends a ChessBase file to it.
# A one-game classic CBH database, covered by gtest/test_codec_cbh.cpp, goes
# through the import window and the folder conversion.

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

# Move words of ChessBase's enumeration (pinned in gtest/test_codec_cb2.cpp).
set W(e2e4) 0xad3f
set W(e7e5) 0xb02d
set W(g1f3) 0x325f
set W(c7c5) 0xaf71
set ALT 0xfffd
set END 0xffff

# The checksum of a frame's content: byte i is the sum of the i-th of eight
# equal runs, a remainder ignored; content under 8 bytes is its own value.
proc checksum {content} {
    binary scan $content cu* bytes
    set n [llength $bytes]
    set m [expr {$n / 8}]
    set sums {}
    if {$m == 0} {
        set sums [concat $bytes [lrepeat [expr {8 - $n}] 0]]
    } else {
        for {set i 0} {$i < 8} {incr i} {
            set s 0
            foreach b [lrange $bytes [expr {$i * $m}] [expr {($i + 1) * $m - 1}]] {
                incr s $b
            }
            lappend sums [expr {$s & 0xff}]
        }
    }
    # Little-endian value, written big-endian: reverse the bytes.
    return [binary format c* [lreverse $sums]]
}

# A frame: magic, content size, spare size, checksum (big-endian), tag,
# content, trailing length.
proc frame {tag content} {
    set a [string length $content]
    return [binary format c8ii {0x88 0x77 0x66 0x55 0x44 0x33 0x22 0x11} $a 0][checksum $content][binary format s $tag]${content}[binary format w [expr {$a + 34}]]
}

proc words {list} {
    set out ""
    foreach w $list { append out [binary format s $w] }
    return $out
}

proc str {s} {
    set b [encoding convertto utf-8 $s]
    return [binary format i [string length $b]]$b
}
proc container {data size} {
    set c [binary format i [string length $data]]$data
    return $c[string repeat \0 [expr {$size - [string length $c]}]]
}

set stem [file join [expr {[info exists ::env(TMPDIR)] ? $::env(TMPDIR) : "/tmp"}] "scid_cb2_import_[pid]"]

# .2lid: players 0 Anand, 1 Carlsen; tournament 0. Six entity types.
set sizes {96 160 16 16 16 16}
set counts {2 1 0 0 0 0}
set lid [binary format II 132 6]
foreach size $sizes count $counts {
    append lid [binary format IWW $size $count -1]
}
append lid [string repeat \0 [expr {132 - [string length $lid]}]]
set players [list [str Anand][str Viswanathan] [str Carlsen][str Magnus]]
set tournaments [list [str Chennai][str "World Championship"][binary format i [expr {(2013 << 9) | (11 << 5) | 9}]]]
for {set id 0} {$id < 2} {incr id} {
    append lid [container [lindex $players $id] 96]
    append lid [container [expr {$id < 1 ? [lindex $tournaments $id] : ""}] 160]
    foreach size {16 16 16 16} { append lid [container "" $size] }
}

# .2cbg and .2cba: 12-byte headers, then the frames.
# Game 1: 1.e4 e5 (1...c5) 2.Nf3 with "Open game." after 1.e4.
set cbg [string repeat \0 12]
set cba [string repeat \0 12]
set moves1 [string length $cbg]
append cbg [frame 1 [words [list 0xfffc $W(e2e4) $W(e7e5) $ALT $W(g1f3) $END $W(c7c5) $END]]]
set moves2 [string length $cbg]
append cbg [frame 1 [words [list 0xfffc $W(e2e4) $END]]]
set ann1 [string length $cba]
append cba [frame 0x2000 [binary format iisss 0 1 0x02 0 0][str "Open game."][binary format i 0x7fffffff]]

# .2cbh: 208-byte records (Mega Database 2027), version 6.
proc record {byte0 moves ann white black tournament result round elo1 elo2 date} {
    set r [binary format ccc $byte0 0 1][string repeat \0 5]
    append r [binary format wwwwwwww $moves $ann $white $black $tournament -1 -1 -1]
    append r [string repeat \0 [expr {0x58 - [string length $r]}]]
    append r [binary format cc $result 0][binary format ss $round 0]
    append r [string repeat \0 [expr {0x60 - [string length $r]}]]
    append r [binary format s $elo1][string repeat \0 14][binary format s $elo2]
    append r [string repeat \0 [expr {0xbc - [string length $r]}]]
    append r [binary format i $date]
    # The 16 bytes that 2027 records add: an i64 -1, then a small i64.
    append r [binary format ww -1 3]
    return $r[string repeat \0 [expr {208 - [string length $r]}]]
}
set head [string repeat \0 208]
set head [string replace $head 10 11 [binary format s 208]]
set head [string replace $head 13 13 [binary format c 6]]
set cbh $head
append cbh [record 0x00 $moves1 $ann1 0 1 0 1 6 2775 2870 [expr {(2013 << 9) | (11 << 5) | 16}]]
append cbh [record 0x80 $moves2 -1 1 0 0 2 7 0 0 0]

foreach {ext data} [list .2cbh $cbh .2cbg $cbg .2cba $cba .2lid $lid] {
    set fd [open $stem$ext wb]
    puts -nonewline $fd $data
    close $fd
}

set h [sc_base create SCID5 "${stem}_db"]
set res [sc_base import $h "${stem}.2cbh"]
lassign $res count messages
check "one game is imported, the deleted record is skipped" [expr {$count == 1}] $res
check "the summary counts the records" [string match "*2 entries, 1 game imported*" $messages] $messages
check "the summary names the skipped record" [string match "*  1 deleted game (marked as deleted in ChessBase)*" $messages] $messages
check "the database holds the game" [expr {[sc_base numGames $h] == 1}]

sc_game load 1
check "White" [expr {[sc_game tags get White] eq "Anand, Viswanathan"}] [sc_game tags get White]
check "Black" [expr {[sc_game tags get Black] eq "Carlsen, Magnus"}] [sc_game tags get Black]
check "Event" [expr {[sc_game tags get Event] eq "World Championship"}] [sc_game tags get Event]
check "Site" [expr {[sc_game tags get Site] eq "Chennai"}] [sc_game tags get Site]
check "Round" [expr {[sc_game tags get Round] eq "6"}] [sc_game tags get Round]
check "WhiteElo" [expr {[sc_game tags get WhiteElo] == 2775}] [sc_game tags get WhiteElo]
check "Date" [expr {[sc_game tags get Date] eq "2013.11.16"}] [sc_game tags get Date]
set pgn [sc_game pgn -tags 0]
check "the moves, the variation and the comment" \
    [expr {[string first "1.e4 \{Open game.\} 1...e5 ( 1...c5 ) 2.Nf3" [string map {"\n" " "} $pgn]] >= 0}] $pgn

# A .2cbh name whose files are missing is an error, not an empty import.
set h2 [sc_base create SCID5 "${stem}_db2"]
check "a missing database is an error" [catch {sc_base import $h2 "${stem}_missing.2cbh"}]
sc_base close $h2
sc_base close $h

# The import window (Database > Import Games from PGN/ChessBase Files...)
# sends a .2cbh file to sc_base import, since sc_base import_nodup reads PGN
# only. The real importPgnFile runs with the GUI helpers it calls stubbed.
package require Tk
wm withdraw .
namespace eval win { proc createDialog {w} { toplevel $w } }
namespace eval notify { proc DatabaseModified {args} {} }
namespace eval ERROR {
    variable UserCancel 2
    variable FileInUse 107
    variable Exists 203
    proc getErrorMsg {} { return "error" }
}
proc autoscrollText {bars frame text style} { ttk::frame $frame; text $text; pack $text -in $frame }
proc progressBarSet {args} {}
proc busyCursor {args} {}
proc unbusyCursor {args} {}
proc tr {key} { return "<$key>" }
array set ::tr {Stop Stop Close Close ImportingFrom From ImportingFiles Files}
source [file join [file dirname [info script]] .. .. tcl tools import.tcl]

# Under uppercase names, as old databases have them: on a case-sensitive file
# system the header named is opened and its files are found in the same case.
foreach ext {.2cbh .2cbg .2cba .2lid} {
    file copy $stem$ext ${stem}_UP[string toupper $ext]
}
set h3 [sc_base create SCID5 "${stem}_db3"]
importPgnFile $h3 [list "${stem}_UP.2CBH"]
set log [.ipgnWin.text get 1.0 end]
# Read as PGN, the binary file would still give one (empty) game: check White.
sc_base switch $h3
sc_game load 1
check "the import window imports the ChessBase game" \
    [expr {[sc_base numGames $h3] == 1 && [sc_game tags get White] eq "Anand, Viswanathan"}] $log
check "the import window reports it without the PGN wording" \
    [expr {[string match "*<Imported> 1 <game>.\nChessBase 2CBH database: 2 entries*" $log]
           && ![string match "*Pgn*" $log]}] $log
sc_base close $h3

# A classic .cbh database: 46-byte big-endian records, entity files of
# fixed-size records, and move bytes encrypted by encoding mode 0.
proc field {s width} {
    return $s[string repeat \0 [expr {$width - [string length $s]}]]
}
proc entityFile {records size} {
    set b [binary format iiiiiiii [llength $records] 0 1234567890 $size 0 0 4 0]
    foreach r $records { append b [string repeat \0 9][field $r $size] }
    return $b
}
proc be3 {n} { return [string range [binary format I $n] 1 3] }

set old "${stem}_old"
# 1.e4 e5 and the end of the line; flags 0 (mode 0) and the record's size.
set cbg [string repeat \0 26][binary format c 0][be3 7][binary format c3 {0xff 0x00 0x0e}]
# "Old game." after 1.e4 (text, any language).
set item "[be3 0][binary format cS 2 17][binary format cc 0 0]Old game."
set cba [string repeat \0 26][be3 1][binary format c4 {1 0 14 14}][be3 2][binary format I [expr {14 + [string length $item]}]]$item
set head [string repeat \0 46]
set head [string replace $head 3 4 [binary format S 46]]
# One game: moves at 26, annotations at 26, White 0, Black 1.
set r [binary format cII 1 26 26][be3 0][be3 1][be3 0][be3 0xffffff][be3 0]
append r [string repeat \0 [expr {0x1b - [string length $r]}]][binary format c 2]
set cbh $head[field $r 46]
set players [list [field Morphy 30][field Paul 20] [field Anderssen 30][field Adolf 20]]
foreach {ext data} [list .cbh $cbh .cbg $cbg .cba $cba \
        .cbp [entityFile $players 58] \
        .cbt [entityFile [list [field Casual 40][field Paris 30]] 90] \
        .cbc [entityFile {} 53]] {
    set fd [open $old$ext wb]
    puts -nonewline $fd $data
    close $fd
}

set h4 [sc_base create SCID5 "${stem}_db4"]
importPgnFile $h4 [list "${old}.cbh"]
sc_base switch $h4
set got ""
if {[sc_base numGames $h4] == 1} {
    sc_game load 1
    set got "[sc_game tags get White] / [string map {"\n" " "} [sc_game pgn -tags 0]]"
}
check "the import window imports a classic .cbh database" \
    [string match "Morphy, Paul / *1.e4 \{Old game.\} 1...e5*" $got] \
    "$got\n[expr {[winfo exists .ipgnWin] ? [.ipgnWin.text get 1.0 end] : ""}]"
sc_base close $h4

# Database > Convert a Folder to Scid Databases.
set root "${stem}_root"
file mkdir [file join $root sub]
set game "\[White \"A\"\]\n\[Black \"B\"\]\n\n1. e4 *\n"
foreach rel {a.pgn sub/A.PGN sub/games.v2.pgn sub/x.txt} {
    set fd [open [file join $root $rel] w]
    puts $fd $game
    close $fd
}
foreach ext {.2cbh .2cbg .2cba .2lid} {
    file copy $stem$ext [file join $root a$ext]
}
# The same database in both formats, and one that is only classic.
foreach ext {.cbh .cbg .cba .cbp .cbt .cbc} {
    file copy $old$ext [file join $root a$ext]
    file copy $old$ext [file join $root sub old$ext]
}

proc targets {plan} {
    lmap item $plan { string range [lindex $item 1] [string length "${::stem}_out/"] end }
}
set keep [targets [importFolderPlan $root "${stem}_out" 0]]
check "the plan keeps the subfolders, numbers a repeated name and skips a .cbh twin" \
    [expr {$keep eq {a a_2 sub/A sub/games.v2 sub/old}}] $keep
set flat [targets [importFolderPlan $root "${stem}_out" 1]]
check "the flat plan numbers names that differ only in case" \
    [expr {$flat eq {a a_2 A_3 games.v2 old}}] $flat

proc progressBarCancel {} {}
set ::progressCanvas(cancel) 0
set out "${stem}_out"
set before [sc_base current]
importFolderRun $root $out 0
set found {}
foreach name {a a_2 sub/A sub/games.v2 sub/old} {
    if {[catch {sc_base open SCID5 [file join $out $name.si5]} h]} {
        lappend found $h
        continue
    }
    lappend found [sc_base numGames $h]
    sc_base close $h
}
check "each file becomes a database with its game" \
    [expr {$found eq {1 1 1 1 1}}] "$found\n[.ipgnWin.text get 1.0 end]"
check "the current database is put back" [expr {[sc_base current] == $before}]
importFolderRun $root $out 0
set log [.ipgnWin.text get 1.0 end]
check "a second run skips every database" \
    [expr {[regexp -all {<AlreadyExistsSkipped>} $log] == 5}] $log

# A file that cannot be imported leaves no database behind, to be retried.
close [open [file join $root bad.2cbh] w]
importFolderRun $root $out 0
check "a failed import leaves no partial database" \
    [expr {[glob -nocomplain -directory $out bad.*] eq ""}] [.ipgnWin.text get 1.0 end]

# A creation refused because of a leftover file removes only what it made.
set fd [open [file join $root orphan.pgn] w]
puts $fd $game
close $fd
close [open [file join $out orphan.sg5] w]
importFolderRun $root $out 0
set left [glob -nocomplain -tails -directory $out orphan.s?5]
check "a refused creation keeps the file that was there and leaves no other" \
    [expr {$left eq "orphan.sg5"}] $left

set code [catch {sc_base create SCID5 [file join $out orphan.si5]}]
check "sc_base create refuses a leftover file with the Exists code" \
    [expr {$code == 1 && $::errorCode == $::ERROR::Exists}] "$code $::errorCode"

# Another program makes the same database just before it is created here: the
# creation is refused and its files stay.
close [open [file join $root late.pgn] w]
rename sc_base real_sc_base
proc sc_base {cmd args} {
    if {$cmd eq "create" && [string match *late.si5 [lindex $args end]]} {
        close [open [lindex $args end] w]
        return -code error -errorcode $::ERROR::Exists "exists"
    }
    uplevel 1 [list real_sc_base $cmd {*}$args]
}
importFolderRun $root $out 0
rename sc_base {}
rename real_sc_base sc_base
check "files that appear before a refused creation are kept" \
    [file exists [file join $out late.si5]]
file delete [file join $root late.pgn]

# A partial database that cannot be removed is reported; the run goes on.
rename file real_file
proc file {args} {
    if {[lindex $args 0] eq "delete"} { error "held by another program" }
    uplevel 1 [list real_file {*}$args]
}
set code [catch {importFolderRun $root $out 0} msg]
rename file {}
rename real_file file
set log [.ipgnWin.text get 1.0 end]
check "a file that cannot be removed is reported and the run finishes" \
    [expr {!$code && [string first "<CannotRemoveFile> held by" $log] >= 0
           && [.ipgnWin.buttons.close cget -state] eq "normal"}] "$msg\n$log"

# Stop reaches Tcl as an error with the UserCancel code: no further file is read.
rename sc_base real_sc_base
set ::asked 0
proc sc_base {cmd args} {
    if {$cmd ne "import"} { return [uplevel 1 [list real_sc_base $cmd {*}$args]] }
    incr ::asked
    return -code error -errorcode $::ERROR::UserCancel "user cancel"
}
set h5 [real_sc_base create SCID5 "${stem}_db5"]
importPgnFile $h5 [list "${stem}.2cbh" "${stem}.2cbh"]
rename sc_base {}
rename real_sc_base sc_base
check "Stop ends the import of several files" \
    [expr {$::asked == 1 && [string first INTERRUPTED [.ipgnWin.text get 1.0 end]] >= 0}] $::asked
sc_base close $h5

foreach f [glob -nocomplain "${stem}*"] {
    catch {file delete -force $f}
}

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
