# Copyright (C) 2026 scidCommunity contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# enginelist_search_paths.tcl -- where the default engines are looked for.
#
#   tclsh tests/tcl/enginelist_search_paths.tcl
#
# With no saved engine list, tcl/tools/enginelist.tcl looks for Stockfish,
# Phalanx and Toga in a fixed list of folders. Homebrew installs into
# /usr/local/bin on Intel Macs and into /opt/homebrew/bin on Apple silicon;
# the list had only the first, so a Homebrew Stockfish on an Apple silicon Mac
# was installed but never offered.
#
# tcl/tools/enginelist.tcl cannot be sourced on its own (it reads the user's
# engine list and runs the search), so the procedure under test is lifted out
# of it by name. A rename or a move fails the extraction loudly rather than
# passing silently.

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

# --------------------------------------------------------------- extraction --
set root [file normalize [file join [file dirname [info script]] .. ..]]
set src [file join $root tcl tools enginelist.tcl]
set fh [open $src r]
set lines [split [read $fh] "\n"]
close $fh

set start [lsearch -exact $lines "proc ::enginelist::defaultSearchPaths {} {"]
if {$start < 0} {
    puts "FAIL cannot find ::enginelist::defaultSearchPaths in $src"
    exit 1
}
set text ""
for {set i $start} {$i < [llength $lines]} {incr i} {
    append text [lindex $lines $i] "\n"
    if {[info complete $text]} break
}
namespace eval ::enginelist {}
eval $text
check "::enginelist::defaultSearchPaths was extracted" \
        [expr {[llength [info procs ::enginelist::defaultSearchPaths]] == 1}]

# -------------------------------------------------------------------- set-up --
set ::scidEnginesDir /app/engines-dir
set ::scidExeDir /app/bin
set ::scidShareDir /app/share
set ::scidUserDir /home/user/.scid

set paths [::enginelist::defaultSearchPaths]

# --------------------------------------------------------------------- checks --
puts "\n== Homebrew on both kinds of Mac =="
check "/usr/local/bin (Homebrew on Intel) is searched" \
        [expr {"/usr/local/bin" in $paths}] $paths
check "/opt/homebrew/bin (Homebrew on Apple silicon) is searched" \
        [expr {"/opt/homebrew/bin" in $paths}] $paths

puts "\n== the folders searched before are still searched =="
foreach dir {
    /app/engines-dir
    /app/bin
    /app/bin/engines
    /app/share/engines
    /home/user/.scid/engines
    /usr/local/share/scid/engines
    /usr/bin
    /usr/local/games
    /usr/games
    /app/bin/engines/phalanx-scid
    /app/bin/engines/togaII1.2.1a/src
} {
    check "$dir is searched" [expr {$dir in $paths}] $paths
}

puts "\n== the application's own folders come before the system ones =="
check "the user's engines folder is ahead of /usr/local/bin" \
        [expr {[lsearch -exact $paths /home/user/.scid/engines] < [lsearch -exact $paths /usr/local/bin]}] $paths

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
