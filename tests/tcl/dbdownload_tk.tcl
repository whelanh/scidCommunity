#!/usr/bin/env wish
# Copyright (C) 2026 Hugh Whelan
# SPDX-License-Identifier: GPL-2.0-or-later
#
# dbdownload_tk.tcl -- Database > Import Lumbra Gigabase / Import Ajedrez ...
#
#   xvfb-run -a wish tests/tcl/dbdownload_tk.tcl
#
# The parts of tcl/tools/dbdownload.tcl that need no network: which program
# unpacks an archive, finding the games in what it unpacked, running a program
# without freezing the window (and stopping it), and a Scid database download
# taking the name chosen for the new database. Also the wiring: the menu
# entries and every catalogue key the module asks for exist.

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
proc readText {path} {
    set fh [open $path r]
    fconfigure $fh -encoding utf-8
    set text [read $fh]
    close $fh
    return $text
}

set root [file normalize [file join [file dirname [info script]] .. ..]]

# The app around the module.
set ::windowsOS 0
set ::clipbase_db 9
proc tr {tag} { return $tag }
proc setWinLocation {w} {}
set ::messages {}
proc tk_messageBox {args} { lappend ::messages [dict get $args -message]; return ok }
set ::opened {}
namespace eval ::file {}
proc ::file::Open {f} { lappend ::opened $f }
source [file join $root tcl tools dbdownload.tcl]

set work [file join [expr {[info exists env(TMPDIR)] ? $env(TMPDIR) : "/tmp"}] \
    "scid_dbdownload_[pid]"]
file delete -force $work
file mkdir $work
proc touch {path} { file mkdir [file dirname $path]; close [open $path w] }

puts "the catalogue and the menu"
set english [readText [file join $root tcl lang english.tcl]]
set module [readText [file join $root tcl tools dbdownload.tcl]]
set missing {}
foreach {whole key} [regexp -all -inline {\[tr (Db[A-Za-z]+)\]} $module] {
    if {![regexp "\n(translate|menuText) E $key " $english]} { lappend missing $key }
}
foreach key {DbImportAjedrezCorr DbImportAjedrezOTB} {
    if {![regexp "\nmenuText E $key " $english]} { lappend missing $key }
}
checkEq "every catalogue key the module asks for is in english.tcl" [lsort -unique $missing] ""
set menus [readText [file join $root tcl menus.tcl]]
foreach entry {ToolsDownloadTWIC DbImportLumbra DbImportAjedrezCorr DbImportAjedrezOTB} {
    check "$entry is in the Database menu" \
        [regexp "set m .menu.db\n.*-label $entry .*\nset m .menu.edit" $menus]
}
check "Download TWIC Games has left the Tools menu" \
    [expr {[regexp -all -- {-label ToolsDownloadTWIC } $menus] == 1}]
check "the module is loaded at startup" \
    [regexp {\ntools/dbdownload.tcl\n} [readText [file join $root tcl start.tcl]]]

puts "\nwhich program unpacks"
rename auto_execok real_auto_execok
proc auto_execok {name} {
    if {$name in $::tools} { return [list /bin/$name] }
    return ""
}
set ::tools {7za bsdtar unzip}
checkEq "7-Zip is preferred" [::dbdownload::unpackCommand a.7z out] {/bin/7za x -y -oout a.7z}
set ::tools {7zr}
checkEq "7zr unpacks a .7z" [::dbdownload::unpackCommand a.7z out] {/bin/7zr x -y -oout a.7z}
checkEq "but not a .zip" [::dbdownload::unpackCommand a.zip out] ""
set ::tools {bsdtar}
checkEq "bsdtar when there is no 7-Zip" [::dbdownload::unpackCommand a.7z out] {/bin/bsdtar -xf a.7z -C out}
set ::tools {unzip}
checkEq "unzip only for a .zip" [list [::dbdownload::unpackCommand a.7z out] \
    [::dbdownload::unpackCommand a.zip out]] {{} {/bin/unzip -q -o a.zip -d out}}
rename auto_execok {}
rename real_auto_execok auto_execok

puts "\nfinding the games"
touch [file join $work found a.PGN]
touch [file join $work found sub b.pgn]
touch [file join $work found sub c.si5]
touch [file join $work found readme.txt]
set pgns [lsort [::dbdownload::findFiles [file join $work found] {.pgn}]]
checkEq "PGN files are found in subfolders too, whatever the case" \
    [lmap f $pgns {file tail $f}] {a.PGN b.pgn}
checkEq "a Scid database is found" \
    [lmap f [::dbdownload::findFiles [file join $work found] {.si5 .si4}] {file tail $f}] {c.si5}

puts "\nrunning a program"
set sh [auto_execok sh]
if {$sh ne ""} {
    lassign [::dbdownload::run [list {*}$sh -c "echo hello; exit 0"]] status output
    checkEq "a program that succeeds" [list $status [string trim $output]] {ok hello}
    lassign [::dbdownload::run [list {*}$sh -c "echo broken >&2; exit 3"]] status output
    check "a program that fails reports its error output" \
        [expr {$status eq "error" && [string match "*broken*" $output]}] "$status $output"
    set ::polls 0
    after 1200 ::dbdownload::cancel
    set t0 [clock milliseconds]
    lassign [::dbdownload::run [list {*}$sh -c "sleep 30"] {incr ::polls}] status output
    check "Cancel stops a program at once" \
        [expr {$status eq "cancel" && [clock milliseconds] - $t0 < 10000}] $status
    check "the window is updated while it runs" [expr {$::polls >= 2}] "polls=$::polls"
    lassign [::dbdownload::run [list {*}$sh -c "exit 0"]] status output
    checkEq "a stale Cancel does not stop the next program" $status ok
}
lassign [::dbdownload::run [list scid-no-such-program-[pid]]] status output
checkEq "a missing program is an error, not a hang" $status error

puts "\na Scid database becomes the new database"
set dl [file join $work dl]
foreach ext {si5 sg5 sn5} { touch [file join $dl "Lumbras GigaBase.$ext"] }
touch [file join $dl "Lumbras GigaBase extra.si5"]
set target [file join $work "My \[base\].si5"]
::dbdownload::installNative [file join $dl "Lumbras GigaBase.si5"] $target 1 T
checkEq "its files take the new name" \
    [lsort [lmap f [glob -directory $work -tails -type f *] {set f}]] \
    [list "My \[base\].sg5" "My \[base\].si5" "My \[base\].sn5"]
checkEq "a database with a longer name is left alone" \
    [glob -directory $dl -tails *] [list "Lumbras GigaBase extra.si5"]
checkEq "and the new database is opened" [lindex $::opened end] $target
foreach ext {si5 sg5 sn5} { touch [file join $dl "Lumbras GigaBase.$ext"] }
set ::messages {}
::dbdownload::installNative [file join $dl "Lumbras GigaBase.si5"] $target 1 T
check "a name already taken is refused" \
    [expr {[lindex $::messages end] eq "DbDlExists" \
        && [file exists [file join $dl "Lumbras GigaBase.si5"]]}] $::messages
set picked [file join $dl "Lumbras GigaBase.si5"]
::dbdownload::installNative $picked $target 0 T
checkEq "a database the user picked is opened where it is" [lindex $::opened end] $picked

puts "\na failed size check is not the end of the update series"
if {$sh ne ""} {
    set bin [file join $work bin]
    file mkdir $bin
    set fh [open [file join $bin curl] w]
    puts $fh "#!/bin/sh\necho \"curl: (22) The requested URL returned error: \$FAKE_CODE\" >&2\nexit 22"
    close $fh
    file attributes [file join $bin curl] -permissions 0755
    set oldPath $::env(PATH)
    set ::env(PATH) "$bin:$oldPath"
    set ::env(FAKE_CODE) 404
    checkEq "a 404 means there is no such file" [::dbdownload::remoteSize http://x/a.7z] -1
    set ::env(FAKE_CODE) 503
    checkEq "a server error is a failure, not a missing file" [::dbdownload::remoteSize http://x/a.7z] -2
    set ::env(PATH) $oldPath
}

file delete -force $work
puts ""
puts "$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
