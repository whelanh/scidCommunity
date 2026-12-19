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
foreach entry {ToolsDownloadTWIC ToolsDownloadManager} {
    check "$entry is in the Database menu" \
        [regexp "set m .menu.db\n.*-label $entry .*\nset m .menu.edit" $menus]
}
# The collections are reached through the Download Manager's Databases tab.
foreach entry {DbImportLumbra DbImportAjedrezCorr DbImportAjedrezOTB DbImportMillionBase} {
    check "$entry has no menu entry of its own" \
        [expr {![regexp -- "-label $entry " $menus]}]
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

puts "\nTWIC archive parsing, filenames, and multi-issue merge"
set sampleTwicHtml {
  <p><a href="https://theweekinchess.com/twic-archive-2">Issues before 1600</a></p>
  <table>
  <tr>
  <td>1675</td>
  <td>2026-12-14</td>
  <td><a href="https://theweekinchess.com/html/twic1675.html">HTML</a></td>
  <td><a href="https://theweekinchess.com/zips/twic1675g.zip">PGN</a></td>
  <td><a href="https://theweekinchess.com/zips/twic1675c6.zip">Chessbase</a></td>
  <td>7978</td>
  <td>66</td>
  </tr>
  <td>1674</td>
  <td>2026-12-07</td>
  <td><a href="https://theweekinchess.com/html/twic1674.html">HTML</a></td>
  <td><a href="https://theweekinchess.com/zips/twic1674g.zip">PGN</a></td>
  <td><a href="https://theweekinchess.com/zips/twic1674c6.zip">Chessbase</a></td>
  <td>8710</td>
  <td>33</td>
  </tr>
  <tr>
  <td>1626</td>
  <td>2026-01-05</td>
  <td><a href="https://theweekinchess.com/html/twic1626.html">HTML</a></td>
  <td><a href="https://theweekinchess.com/zips/twic1626g.zip">PGN</a></td>
  <td><a href="https://theweekinchess.com/zips/twic1626c6.zip">Chessbase</a></td>
  <td>8412</td>
  <td>40</td>
  </tr>
  <tr>
  <td>1625</td>
  <td>2025-12-29</td>
  <td><a href="https://theweekinchess.com/html/twic1625.html">HTML</a></td>
  <td><a href="https://theweekinchess.com/zips/twic1625g.zip">PGN</a></td>
  <td><a href="https://theweekinchess.com/zips/twic1625c6.zip">Chessbase</a></td>
  <td>8400</td>
  <td>38</td>
  </tr>
  </table>
}
set parsed [::dbdownload::twicParseArchiveHtml $sampleTwicHtml]
checkEq "twicParseArchiveHtml extracts latestIssue" [dict get $parsed latestIssue] 1675
checkEq "twicParseArchiveHtml extracts latestDate" [dict get $parsed latestDate] "2026-12-14"
checkEq "twicParseArchiveHtml extracts latestGames" [dict get $parsed latestGames] 7978
checkEq "twicParseArchiveHtml extracts archive2Url" [dict get $parsed archive2Url] "https://theweekinchess.com/twic-archive-2"
checkEq "twicParseArchiveHtml handles rows missing leading <tr>" [dict size [dict get $parsed entries]] 4

checkEq "twicFormatInt formats thousands" [::dbdownload::twicFormatInt 374380] "374,380"
checkEq "lumbraParseReleaseDate picks newest ISO date" \
    [::dbdownload::lumbraParseReleaseDate {<p class="lgb-download__version">Version: 2026-11-01</p><p class="lgb-download__version">Version: 2026-12-01</p>}] \
    "2026-12-01"
checkEq "twicDefaultStem latest" [::dbdownload::twicDefaultStem latest 920 1675 2026] "TWIC_1675"
checkEq "twicDefaultStem all" [::dbdownload::twicDefaultStem all 920 1675 2026] "TWIC_920_1675"
checkEq "twicDefaultStem current_year" [::dbdownload::twicDefaultStem current_year 920 1675 2026] "TWIC_2026"

::dbdownload::twicApplyParsed_ $parsed 1
set y2026 [::dbdownload::twicCurrentYearInfo [clock scan "2026-12-17" -format "%Y-%m-%d" -gmt 1]]
checkEq "current_year resolves year 2026" [dict get $y2026 year] "2026"
checkEq "current_year resolves first issue 1626" [dict get $y2026 firstIssue] 1626
checkEq "current_year resolves last issue 1675" [dict get $y2026 lastIssue] 1675
checkEq "current_year resolves 50 weekly issues" [dict get $y2026 count] 50
checkEq "current_year sums parsed games" [dict get $y2026 totalGames] 25100
checkEq "current_year needsArchive2 is 0 when 2025 row present" [dict get $y2026 needsArchive2] 0

# Early January fallback when no issue of the new year exists yet
set y2027 [::dbdownload::twicCurrentYearInfo [clock scan "2027-01-02" -format "%Y-%m-%d" -gmt 1]]
checkEq "early Jan falls back to latest published year 2026" [dict get $y2027 year] "2026"

# Catalog reflects live TWIC issue number and all 3 TWIC entries
set catKeys {}
set catByKey [dict create]
foreach item [::dbdownload::catalog] {
    set k [dict get $item key]
    lappend catKeys $k
    dict set catByKey $k $item
}
check "catalog has twic_latest, twic_current_year, twic_all" \
    [expr {"twic_latest" in $catKeys && "twic_current_year" in $catKeys && "twic_all" in $catKeys}]
checkEq "twic_latest displays live latest issue number" \
    [dict get [dict get $catByKey twic_latest] name] "The Week in Chess (TWIC) latest (#1675)"
checkEq "twic_all displays range #920-#1675" \
    [dict get [dict get $catByKey twic_all] name] "The Week in Chess (TWIC) all issues (#920-#1675)"
checkEq "twic_current_year displays current year" \
    [dict get [dict get $catByKey twic_current_year] name] "The Week in Chess (TWIC) 2026"

# End-to-end offline merge test for importTwic (stubbing network, chooseTarget, unpack, importPgn)
set ::twicTestTargetName ""
set ::twicTestImportedFiles {}
set ::twicTestMergedContent ""
rename ::dbdownload::chooseTarget ::dbdownload::chooseTarget_orig
rename ::dbdownload::downloadTwicZip_ ::dbdownload::downloadTwicZip_orig
rename ::dbdownload::unpackCommand ::dbdownload::unpackCommand_orig
rename ::dbdownload::importPgn ::dbdownload::importPgn_orig
rename ::dbdownload::twicCurrentYearInfo ::dbdownload::twicCurrentYearInfo_orig
rename ::dbdownload::fetchTwicPage_ ::dbdownload::fetchTwicPage_orig
set ::twicTestPageFetches 0
set ::twicTestMissingIssues {}
proc ::dbdownload::fetchTwicPage_ {url} {
    incr ::twicTestPageFetches
    return {error ""}
}

proc ::dbdownload::chooseTarget {title defaultName} {
    set ::twicTestTargetName $defaultName
    return [list new [file join $::work $defaultName]]
}
proc ::dbdownload::twicCurrentYearInfo {{nowSec ""}} {
    return [dict create year 2026 firstIssue 1674 lastIssue 1675 issues {1674 1675} count 2 totalGames 16688 needsArchive2 0]
}
proc ::dbdownload::downloadTwicZip_ {url file label} {
    foreach n $::twicTestMissingIssues {
        if {$label eq "twic${n}g.zip"} { return notfound }
    }
    set fh [open $file wb]
    puts -nonewline $fh "FAKEZIP_$label"
    close $fh
    return ""
}
proc ::dbdownload::unpackCommand {archive dir} {
    set sh [auto_execok sh]
    if {$sh eq ""} { return "" }
    set base [file rootname [file tail $archive]]
    return [list {*}$sh -c "printf '\[Event \"%s\"\]\n\n1. e4 e5 1-0\n' '$base' > '$dir/${base}.pgn'"]
}
proc ::dbdownload::importPgn {target newFile pgnFiles title {expectedIdentity ""}} {
    set ::twicTestImportedFiles $pgnFiles
    if {[llength $pgnFiles] == 1 && [file exists [lindex $pgnFiles 0]]} {
        set fh [open [lindex $pgnFiles 0] r]
        set ::twicTestMergedContent [read $fh]
        close $fh
    }
    return ok
}

if {$sh ne ""} {
    ::dbdownload::importTwic current_year
    checkEq "importTwic current_year uses TWIC_2026.si5 default filename" $::twicTestTargetName "TWIC_2026.si5"
    checkEq "importTwic merges all issues into a single PGN for O(N) import" [llength $::twicTestImportedFiles] 1
    checkEq "merged PGN filename is TWIC_2026.pgn" [file tail [lindex $::twicTestImportedFiles 0]] "TWIC_2026.pgn"
    check "merged PGN contains both issues separated cleanly" \
        [expr {[string first {Event "twic1674g"} $::twicTestMergedContent] >= 0 && \
               [string first {Event "twic1675g"} $::twicTestMergedContent] >= 0}]
    checkEq "the archive page is read again on every import" $::twicTestPageFetches 1
    ::dbdownload::importTwic current_year
    checkEq "a second import reads it again" $::twicTestPageFetches 2

    # A listed issue the server will not give is named before the rest is imported.
    set ::twicTestMissingIssues {1674}
    set ::messages {}
    set ::twicTestImportedFiles {}
    ::dbdownload::importTwic current_year
    check "a missing issue is reported before the import" \
        [expr {[lsearch -exact $::messages DbDlTwicMissing] >= 0}] $::messages
    checkEq "and the issues that were downloaded are still imported" [llength $::twicTestImportedFiles] 1
    set ::twicTestMissingIssues {}
}

# appendPgnNoBom_ strips a leading UTF-8 BOM from each concatenated issue PGN.
set bom1 [file join $work "issue1.pgn"]
set bom2 [file join $work "issue2.pgn"]
set bomEmpty [file join $work "empty_bom.pgn"]
set mergedOut [file join $work "merged_bom.pgn"]
foreach {p content} [list \
    $bom1 "\xEF\xBB\xBF\[Event \"First\"\]\n\n1. e4 e5 1-0\n" \
    $bom2 "\xEF\xBB\xBF\[Event \"Second\"\]\n\n1. d4 d5 0-1\n" \
    $bomEmpty "\xEF\xBB\xBF"] {
    set fh [open $p wb]
    puts -nonewline $fh $content
    close $fh
}
set outfd [open $mergedOut wb]
set totalBytes 0
incr totalBytes [::dbdownload::appendPgnNoBom_ $bom1 $outfd 0]
incr totalBytes [::dbdownload::appendPgnNoBom_ $bomEmpty $outfd [expr {$totalBytes > 0}]]
incr totalBytes [::dbdownload::appendPgnNoBom_ $bom2 $outfd [expr {$totalBytes > 0}]]
close $outfd
set fh [open $mergedOut rb]
set mergedRaw [read $fh]
close $fh
checkEq "appendPgnNoBom_ strips UTF-8 BOM from every concatenated file" \
    [string first "\xEF\xBB\xBF" $mergedRaw] -1
check "appendPgnNoBom_ keeps both games separated cleanly" \
    [expr {[string first {[Event "First"]} $mergedRaw] == 0 && \
           [string first "\n\n\[Event \"Second\"\]" $mergedRaw] > 0}]

rename ::dbdownload::chooseTarget ""
rename ::dbdownload::chooseTarget_orig ::dbdownload::chooseTarget
rename ::dbdownload::downloadTwicZip_ ""
rename ::dbdownload::downloadTwicZip_orig ::dbdownload::downloadTwicZip_
rename ::dbdownload::unpackCommand ""
rename ::dbdownload::unpackCommand_orig ::dbdownload::unpackCommand
rename ::dbdownload::importPgn ""
rename ::dbdownload::importPgn_orig ::dbdownload::importPgn
rename ::dbdownload::fetchTwicPage_ ""
rename ::dbdownload::fetchTwicPage_orig ::dbdownload::fetchTwicPage_
rename ::dbdownload::twicCurrentYearInfo ""
rename ::dbdownload::twicCurrentYearInfo_orig ::dbdownload::twicCurrentYearInfo

file delete -force $work
puts ""
puts "$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
