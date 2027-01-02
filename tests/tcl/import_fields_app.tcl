# SPDX-License-Identifier: GPL-2.0-or-later
#
# import_fields_app.tcl -- the "Import my Lichess" and "Import my chess.com"
# dialogs remember their fields after a restart (Discussion #819).
#
#   xvfb-run -a ./scidCommunity tests/tcl/import_fields_app.tcl
#
# The script starts the program twice, in a home directory of its own: the first
# run fills in the dialogs and saves the options, the second reads the dialogs.

set dialogs {::lichess::importGames .lichessDialog ::chesscom::importGames .chesscomDialog}
set typed(.lichessDialog) {some_user 2026 12 1}
set typed(.chesscomDialog) {Other-User 2025 08 1}

set root [file normalize [file join [file dirname [info script]] .. ..]]

if {[info exists ::env(IMPORT_FIELDS_RUN)]} {
    cd $root
    source -encoding utf-8 [file join $root tcl start.tcl]
    update idletasks
    foreach {open w} $dialogs {
        $open
        set fields [lmap f {userEntry yearEntry monthEntry} { set _ $w.content.$f }]
        if {$::env(IMPORT_FIELDS_RUN) eq "fill"} {
            foreach f $fields text [lrange $typed($w) 0 2] { $f insert end $text }
            $w.content.stripComments invoke
        } else {
            set got [lmap f $fields { $f get }]
            lappend got [set [$w.content.stripComments cget -variable]]
            puts "FIELDS $w $got"
        }
        # Closed without a download
        $w.buttons.cancel invoke
    }
    if {$::env(IMPORT_FIELDS_RUN) eq "fill"} { options.write }
    exit 0
}

set fails 0
set checks 0
proc checkEq {label got want} {
    incr ::checks
    if {$got eq $want} {
        puts "  ok   $label"
    } else {
        incr ::fails
        puts "  FAIL $label -- got '$got' want '$want'"
    }
}

close [file tempfile home]
file delete $home
file mkdir $home
set ::env(HOME) $home

proc run {mode} {
    set ::env(IMPORT_FIELDS_RUN) $mode
    set code [catch {exec [info nameofexecutable] [file join $::root tests tcl import_fields_app.tcl] 2>@1} out]
    if {$code} { puts $out }
    checkEq "the program runs ($mode)" $code 0
    return $out
}
run fill
set out [run read]
foreach {open w} $dialogs {
    set got ""
    regexp -line "^FIELDS $w (.*)\$" $out -> got
    checkEq "$w has what was typed before the restart" $got $typed($w)
}
file delete -force $home

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
