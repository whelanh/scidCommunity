# Copyright (C) 2026 Hugh Whelan
# SPDX-License-Identifier: GPL-2.0-or-later
#
# import_nodup_link.tcl -- an updated online game replaces its old copy.
#
#   xvfb-run -a ./scidCommunity tests/tcl/import_nodup_link.tcl
#
# A daily game imported while it was in progress must be updated in place
# when the finished PGN (same chess.com Link) arrives. The old short copy and
# the new long copy must not both remain in the database.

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

source [file join [file dirname [info script]] .. .. tcl tools import.tcl]
set stripGames [lsort [importStripGames 5 7 {6 10}]]
check "the strip list covers appended and updated games once" \
    [expr {$stripGames eq [lsort {6_0 7_0 10_0}]}] "stripGames=$stripGames"

set stem [file join /tmp "scid_import_link_[pid]"]
set shortPgn "${stem}_short.pgn"
set longPgn "${stem}_long.pgn"
set tags {[Event "Live Chess"]
[Site "Chess.com"]
[Date "2026.11.10"]
[Round "-"]
[White "alice"]
[Black "bob"]
[Link "https://www.chess.com/game/daily/123456"]}

set fd [open $shortPgn w]
puts $fd $tags
puts $fd {[Result "*"]}
puts $fd ""
puts $fd {1. e4 {[%clk 0:03:00]} e5 2. Nf3 Nc6 3. Bb5 a6 *}
close $fd
set fd [open $longPgn w]
puts $fd $tags
puts $fd {[Result "1-0"]}
puts $fd ""
puts $fd {1. e4 e5 2. Nf3 Nc6 3. Bb5 a6 4. Ba4 Nf6 5. O-O Be7 1-0}
close $fd

set h [sc_base create SCID5 "${stem}_db"]
lassign [sc_base import_nodup $h $shortPgn] ni ns nu
check "the short game is imported once" [expr {$ni == 1 && $ns == 0 && $nu == 0}] "imported=$ni skipped=$ns updated=$nu"
lassign [sc_base import_nodup $h $longPgn] ni ns nu warnings updatedGames
check "the finished game updates the short copy" [expr {$ni == 0 && $ns == 0 && $nu == 1}] "imported=$ni skipped=$ns updated=$nu"
check "the update reports its game number" [expr {$updatedGames eq "1"}] "updatedGames=$updatedGames"
check "there is still one game" [expr {[sc_base numGames $h] == 1}] "games=[sc_base numGames $h]"
sc_game load 1
set pgn [sc_game pgn -tags 0]
check "the stored game has the full move list" [expr {[string first "5.O-O" $pgn] >= 0}] $pgn
lassign [sc_base import_nodup $h $shortPgn] ni ns nu
check "the shorter PGN does not downgrade it" [expr {$ni == 0 && $ns == 1 && $nu == 0}] "imported=$ni skipped=$ns updated=$nu"
check "there is still one game after the short re-import" [expr {[sc_base numGames $h] == 1}]

# An import that stops with an error keeps the games added before it, so the
# windows must be refreshed as after a complete import.
# This harness does not load the application: stub what importPgnNoDup calls.
set ::notified {}
set ::errorShown 0
set ::clipbase_db -1
set ::curr_db $h
array set ::tr {ImportingIn "" Cancel ""}
namespace eval ::notify {}
namespace eval ::ERROR {}
namespace eval ::file {}
proc ::notify::DatabaseModified {base args} { lappend ::notified $base }
proc ::ERROR::MessageBox {args} { incr ::errorShown }
proc ::file::BaseName {base} { return "test" }
proc tr {args} { return [lindex $args 0] }
foreach name {setWinLocation progressWindow closeProgressWindow} { proc $name {args} {} }
rename tkwait tkwait_orig
rename grab grab_orig
proc grab {args} {}
proc tkwait {what w} { set ::importBaseResult 1; destroy $w }
set res [importPgnNoDup "${stem}_missing.pgn" "Import test"]
update
rename tkwait {}
rename grab {}
rename tkwait_orig tkwait
rename grab_orig grab
check "a failed import reports the error" [expr {$res == 0 && $::errorShown == 1}] "res=$res shown=$::errorShown"
check "a failed import refreshes the windows" [expr {$h in $::notified}] "notified=$::notified"
sc_base close $h

foreach f [glob -nocomplain "${stem}*"] {
    catch {file delete -force $f}
}

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
