# Copyright (C) 2026 scidCommunity contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# snap_user_dir.tcl -- paths saved into a snap revision folder (issue #737).
#
#   tclsh tests/tcl/snap_user_dir.tcl
#
# In a snap, HOME is ~/snap/scidcommunity/<revision>, which snapd deletes a
# few refreshes later. The user directory moved to $SNAP_USER_COMMON, and
# snapFixRevisionPaths in tcl/start.tcl rewrites the paths that the config
# files saved into a revision folder: an engine's Dir set with the "~/.scid"
# button, or the Cmd of an engine installed by the download manager.
#
# tcl/start.tcl cannot be sourced on its own (it starts the application), so
# the procedures under test are lifted out of it by name. A rename or a move
# fails the extraction loudly rather than passing silently.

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
set src [file join $root tcl start.tcl]
set fh [open $src r]
set lines [split [read $fh] "\n"]
close $fh

foreach name {snapFixRevisionPaths InitDirs} {
    set start [lsearch -glob $lines "proc $name *"]
    if {$start < 0} {
        puts "FAIL cannot find $name in $src"
        exit 1
    }
    set text ""
    for {set i $start} {$i < [llength $lines]} {incr i} {
        append text [lindex $lines $i] "\n"
        if {[info complete $text]} break
    }
    eval $text
    check "$name was extracted" [expr {[llength [info procs $name]] == 1}]
}

# -------------------------------------------------------------------- set-up --
set snapDir /home/user/snap/scidcommunity
set common /home/user/snap/scidcommunity/common/.scid5.1
set home /home/user/snap/scidcommunity/351
proc fix {content} {
    snapFixRevisionPaths $content $::snapDir .scid5.1 $::common $::home
}

# ------------------------------------------------------------------- checks --
# The engine directory from the issue: set with "~/.scid" under revision 349.
set dat "engine {\n  Name Stockfish\n  Cmd /usr/games/stockfish\n  Dir /home/user/snap/scidcommunity/349/.scid5.1\n}\n"
set want "engine {\n  Name Stockfish\n  Cmd /usr/games/stockfish\n  Dir $common\n}\n"
check "Dir from the ~/.scid button goes to the common folder" \
        [expr {[fix $dat] eq $want}] [fix $dat]

set got [fix "Cmd /home/user/snap/scidcommunity/349/.scid5.1/engines/stockfish/sf"]
check "downloaded engine Cmd goes to the common folder" \
        [expr {$got eq "Cmd $common/engines/stockfish/sf"}] $got

set got [fix "Dir {/home/user/snap/scidcommunity/350/.scid5.1}"]
check "a braced path is rewritten" [expr {$got eq "Dir {$common}"}] $got

set got [fix {set recent "/home/user/snap/scidcommunity/349/.scid5.1/data/x.si4"}]
check "a quoted path is rewritten" \
        [expr {$got eq "set recent \"$common/data/x.si4\""}] $got

set got [fix "/home/user/snap/scidcommunity/current/.scid5.1/engines"]
check "the 'current' revision link is rewritten" \
        [expr {$got eq "$common/engines"}] $got

set got [fix "Cmd /home/user/snap/scidcommunity/x1/.scid5.1/engines/sf"]
check "a sideloaded revision (x1) is rewritten" \
        [expr {$got eq "Cmd $common/engines/sf"}] $got

set got [fix "base /home/user/snap/scidcommunity/349/chess/games.si4"]
check "other files in an old revision home go to the current home" \
        [expr {$got eq "base $home/chess/games.si4"}] $got

set got [fix "/home/user/snap/scidcommunity/349/.scid5.10/x"]
check "a longer folder name is not the user directory" \
        [expr {$got eq "$home/.scid5.10/x"}] $got

foreach keep {
    /usr/games/stockfish
    /home/user/snap/scidcommunity/common/.scid5.1/engines
    /home/user/snap/otherapp/349/.scid5.1
    /home/user/chess/snap/scidcommunity/349x/y
} {
    check "unchanged: $keep" [expr {[fix $keep] eq $keep}] [fix $keep]
}

set once [fix $dat]
check "a second pass changes nothing" [expr {[fix $once] eq $once}]

# A dot in the snap folder must not match any character.
set got [snapFixRevisionPaths "/home/a.b/snap/s/7/.scid5.1 /home/aXb/snap/s/7/.scid5.1" \
        /home/a.b/snap/s .scid5.1 /home/a.b/snap/s/common/.scid5.1 /home/a.b/snap/s/9]
check "the snap folder is matched literally" \
        [expr {$got eq "/home/a.b/snap/s/common/.scid5.1 /home/aXb/snap/s/7/.scid5.1"}] $got

# ------------------------------------------------------ InitDirs in a snap --
# A fake snap home in a temporary folder: revision 351 holds the user
# directory that snapd copied from 349, with paths still pointing into 349.
set tmpRoot [file join [expr {[info exists env(TMPDIR)] ? $env(TMPDIR) : "/tmp"}] \
        "scid-snap-test-[pid]"]
file delete -force -- $tmpRoot
set snap [file join $tmpRoot snap scidcommunity]
set rev [file join $snap 351 .scid5.1]
file mkdir [file join $snap common] [file join $rev config] [file join $rev woodpecker]
set fd [open [file join $rev config engines.dat] w]
puts $fd "engine {\n  Name SF\n  Cmd $snap/349/.scid5.1/engines/sf/sf\n  Dir $snap/349/.scid5.1\n}"
close $fd

set ::windowsOS 0
set ::macOS 0
set ::scidVersionShort 5.1
set env(HOME) [file join $snap 351]
set env(SNAP_USER_DATA) [file join $snap 351]
set env(SNAP_USER_COMMON) [file join $snap common]
InitDirs

set newDir [file join $snap common .scid5.1]
check "the user directory is in SNAP_USER_COMMON" [expr {$::scidUserDir eq $newDir}] $::scidUserDir
check "the whole revision user directory was copied" \
        [file isdirectory [file join $newDir woodpecker]]
set fd [open [file join $newDir config engines.dat]]
set dat [read $fd]
close $fd
check "engines.dat no longer points into revision 349" \
        [expr {[string first /349/ $dat] < 0 && [string first "Dir $newDir\n" $dat] >= 0}] $dat
check "no temporary file is left in config" \
        [expr {[glob -nocomplain -directory [file join $newDir config] *.tmp] eq ""}]
file delete -force -- $tmpRoot

# A copy that fails (here an unreadable folder; for a user, a full disk) must
# leave the stable directory absent so the next launch retries, and this
# session must keep the user's settings in the revision directory.
set snap [file join $tmpRoot snap scidcommunity]
set rev [file join $snap 352 .scid5.1]
file mkdir [file join $snap common] [file join $rev config] [file join $rev locked]
file attributes [file join $rev locked] -permissions 000
set env(HOME) [file join $snap 352]
set env(SNAP_USER_DATA) [file join $snap 352]
set env(SNAP_USER_COMMON) [file join $snap common]
if {[file readable [file join $rev locked]]} {
    puts "  skip failed-copy checks: running with permission to read anything"
} else {
    InitDirs
    check "a failed copy keeps using the revision directory" \
            [expr {$::scidUserDir eq $rev}] $::scidUserDir
    check "a failed copy leaves no stable directory, so it is retried" \
            [expr {![file exists [file join $snap common .scid5.1]]}]
    check "the config directory follows the user directory" \
            [expr {$::scidConfigDir eq [file join $rev config]}] $::scidConfigDir
}
file attributes [file join $rev locked] -permissions 0700
file delete -force -- $tmpRoot

puts "$checks checks, $fails failures"
exit [expr {$fails > 0}]
