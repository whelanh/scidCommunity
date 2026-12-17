#!/usr/bin/env tclsh
# Copyright (C) 2026 scidCommunity contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# engine_download.tcl -- Offline tests for local & cloud engine catalog/installer.
#
#   tclsh tests/tcl/engine_download.tcl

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
set work [file join [expr {[info exists env(TMPDIR)] ? $env(TMPDIR) : "/tmp"}] "scid_engdl_[pid]"]
file delete -force $work
file mkdir $work

set ::scidUserDir $work
set ::engines(list) {}
set ::writeCount 0
namespace eval ::enginecfg {}
proc ::enginecfg::write {} { incr ::writeCount }
proc ::enginecfg::uniquename {name} { return $name }

set ::windowsOS 0
set ::macOS 0
source [file join $root tcl tools lucaschess.tcl]
source [file join $root tcl tools cloud_engine.tcl]
source [file join $root tcl tools engine_download.tcl]

puts "Stockfish platform asset selection"
checkEq "Linux x86_64"   [::enginedl::stockfishAssetName unix Linux x86_64] "stockfish-linux-x86-64-universal.tar.gz"
checkEq "Linux arm64"    [::enginedl::stockfishAssetName unix Linux aarch64] "stockfish-linux-arm64-universal.tar.gz"
checkEq "Windows x86_64" [::enginedl::stockfishAssetName windows Windows amd64] "stockfish-windows-x86-64-universal.zip"
checkEq "Windows arm64"  [::enginedl::stockfishAssetName windows Windows arm64] "stockfish-windows-arm64-universal.zip"
checkEq "macOS universal" [::enginedl::stockfishAssetName unix Darwin arm64] "stockfish-macos-universal.tar.gz"

puts "\nGitHub release JSON parser (including nested uploader objects & globs)"
set ghJson {{"tag_name":"sf_19","name":"Stockfish 19","assets":[{"name":"stockfish-linux-x86-64-universal.tar.gz","uploader":{"login":"github-actions[bot]","id":41898282},"size":81388977,"browser_download_url":"https://github.com/official-stockfish/Stockfish/releases/download/sf_19/stockfish-linux-x86-64-universal.tar.gz"},{"name":"stockfish-windows-x86-64-universal.zip","uploader":{"login":"github-actions[bot]"},"size":81431614,"browser_download_url":"https://github.com/official-stockfish/Stockfish/releases/download/sf_19/stockfish-windows-x86-64-universal.zip"}]}}
set parsed [::enginedl::parseStockfishRelease $ghJson "stockfish-linux-x86-64-universal.tar.gz"]
checkEq "tag_name parsed" [dict get $parsed tag] "sf_19"
checkEq "release name parsed" [dict get $parsed name] "Stockfish 19"
checkEq "size parsed across nested uploader object" [dict get $parsed size] 81388977
check "download URL parsed across nested uploader object" [string match "*stockfish-linux-x86-64-universal.tar.gz" [dict get $parsed url]]
checkEq "missing asset returns empty" [::enginedl::parseStockfishRelease $ghJson "nonexistent.zip"] {}

set plentyJson {{"tag_name":"b-v8.0.0","name":"PlentyChess 8.0.0","assets":[{"name":"PlentyChess-8.0.0-linux-generic","uploader":{"login":"bot"},"size":53545768,"browser_download_url":"https://github.com/Yoshie2000/PlentyChess/releases/download/b-v8.0.0/PlentyChess-8.0.0-linux-generic"},{"name":"PlentyChess-8.0.0-linux-avx2","uploader":{"login":"bot"},"size":53608928,"browser_download_url":"https://github.com/Yoshie2000/PlentyChess/releases/download/b-v8.0.0/PlentyChess-8.0.0-linux-avx2"}]}}
set parsedPlenty [::enginedl::parseGithubRelease $plentyJson {PlentyChess-*-linux-avx2 PlentyChess-*-linux-generic}]
checkEq "priority glob prefers avx2 over generic" [dict get $parsedPlenty asset] "PlentyChess-8.0.0-linux-avx2"
checkEq "glob parser extracts size" [dict get $parsedPlenty size] 53608928
set parsedGeneric [::enginedl::parseGithubRelease $plentyJson {PlentyChess-*-linux-generic}]
checkEq "non-avx2 glob selects generic" [dict get $parsedGeneric asset] "PlentyChess-8.0.0-linux-generic"

puts "\nFOSS catalog across platforms"
set linuxCat [::enginedl::localCatalog {unix Linux x86_64} 1]
set linuxKeys [lmap e $linuxCat {dict get $e key}]
checkEq "catalog has 12 FOSS local engines" [llength $linuxCat] 12
check "Komodo/Dragon entries removed" [expr {"dragon" ni $linuxKeys && "komodo13" ni $linuxKeys}]
foreach k {stockfish reckless plentychess pawnocchio gaia viridithas fairystockfish lc0 maia} {
    set it [::enginedl::findLocalItem $k {unix Linux x86_64}]
    check "Linux x86_64 has $k" [expr {[dict size $it] > 0}]
}
# Check every Local engine has valid ISO YYYY-MM-DD releaseDate and non-empty owner
set badMeta {}
foreach e $linuxCat {
    if {![regexp {^\d{4}-\d{2}-\d{2}$} [dict get $e releaseDate]] || [dict get $e owner] eq ""} {
        lappend badMeta [dict get $e key]
    }
}
checkEq "all 12 FOSS engines have ISO YYYY-MM-DD releaseDate and owner" $badMeta ""
set sfItem [::enginedl::findLocalItem stockfish {unix Linux x86_64}]
checkEq "Stockfish owner is The Stockfish Project" [dict get $sfItem owner] "The Stockfish Project"
checkEq "Stockfish releaseDate is 2026-09-05" [dict get $sfItem releaseDate] "2026-09-05"

# 32-bit x86 (i686) Linux must NOT be treated as x86_64
set i686Local [::enginedl::localCatalog {unix Linux i686} 0]
set i686Avail {}
foreach e $i686Local {
    if {[dict get $e available]} { lappend i686Avail [dict get $e key] }
}
checkEq "Linux i686 (32-bit) marks x86_64 local engines unavailable" $i686Avail {}

# Check AVX2 vs non-AVX2 Linux selection
set linuxNoAvx [::enginedl::localCatalog {unix Linux x86_64} 0]
set recklessNoAvx {}
set viriNoAvx {}
foreach e $linuxNoAvx {
    if {[dict get $e key] eq "reckless"} { set recklessNoAvx $e }
    if {[dict get $e key] eq "viridithas"} { set viriNoAvx $e }
}
check "Reckless falls back to generic without AVX2" [string match "*reckless-linux-generic" [dict get $recklessNoAvx ghFallbackUrl]]
checkEq "Viridithas marked unavailable on non-AVX2 Linux x86_64" [dict get $viriNoAvx available] 0

# Windows x86_64 with AVX2 should have ALL 12 engines available; without AVX2 excludes Obsidian & Viridithas
set winCat [::enginedl::localCatalog {windows Windows amd64} 1]
set winAvailCount 0
foreach e $winCat {
    if {[dict get $e available]} { incr winAvailCount }
}
checkEq "Windows x86_64 (AVX2) has all 12 FOSS engines available" $winAvailCount 12
set winNoAvxCat [::enginedl::localCatalog {windows Windows amd64} 0]
set winNoAvxAvail {}
foreach e $winNoAvxCat {
    if {[dict get $e available]} { lappend winNoAvxAvail [dict get $e key] }
}
check "Windows x86_64 without AVX2 hides Obsidian and Viridithas" \
    [expr {"obsidian" ni $winNoAvxAvail && "viridithas" ni $winNoAvxAvail && "stockfish" in $winNoAvxAvail}]

# Linux arm64 should have Stockfish, PlentyChess, pawnocchio, Gaia, Viridithas available
set armCat [::enginedl::localCatalog {unix Linux aarch64} 0]
set armAvail {}
foreach e $armCat {
    if {[dict get $e available]} { lappend armAvail [dict get $e key] }
}
check "Linux arm64 supports Stockfish, PlentyChess, pawnocchio, Gaia, Viridithas" \
    [expr {"stockfish" in $armAvail && "plentychess" in $armAvail && "pawnocchio" in $armAvail && "gaia" in $armAvail && "viridithas" in $armAvail}]

# macOS arm64 checks
set macSf [::enginedl::findLocalItem stockfish {unix Darwin arm64}]
set macLc0 [::enginedl::findLocalItem lc0 {unix Darwin arm64}]
set macGaia [::enginedl::findLocalItem gaia {unix Darwin arm64}]
checkEq "macOS Stockfish is available" [dict get $macSf available] 1
checkEq "macOS arm64 Gaia is available" [dict get $macGaia available] 1
checkEq "macOS Lc0 marked unavailable with guidance" [dict get $macLc0 available] 0

puts "\nStockfish binary discovery"
set sfDir [file join $work sf_extract stockfish]
file mkdir $sfDir
set fh [open [file join $sfDir README.md] w]; puts $fh "doc"; close $fh
set fh [open [file join $sfDir stockfish-ubuntu-x86-64] w]; puts $fh [string repeat "X" 500]; close $fh
set fh [open [file join $sfDir stockfish-nnue.nnue] w]; puts $fh [string repeat "N" 2000]; close $fh
checkEq "ignores .nnue and .md, finds binary" \
    [file tail [::enginedl::findStockfishBinary [file join $work sf_extract] 0]] \
    "stockfish-ubuntu-x86-64"

puts "\ncloud & local engine registration"
checkEq "lichess initially not installed" [::enginedl::installedPresetName cloud lichess] ""
set p1 [::enginedl::addCloudEngine lichess]
checkEq "addCloudEngine returns Lichess Cloud" $p1 "Lichess Cloud"
checkEq "engines(list) has UCI=3" [lindex $::engines(list) 0 7] 3
checkEq "engines(list) has cloud://lichess" [lindex $::engines(list) 0 1] "cloud://lichess"
checkEq "installedPresetName detects Lichess Cloud" [::enginedl::installedPresetName cloud lichess] "Lichess Cloud"
set writesBefore $::writeCount
set p1Again [::enginedl::addCloudEngine lichess]
checkEq "re-adding cloud engine is idempotent" [llength $::engines(list)] 1
checkEq "idempotent add does not rewrite file" $::writeCount $writesBefore

set fakeSibling [file join $work engines stockfish-custom stockfish-19]
file mkdir [file dirname $fakeSibling]
close [open $fakeSibling w]
set pSib [::enginedl::registerLocalEngine "Stockfish Custom" $fakeSibling [file dirname $fakeSibling] 3635]
checkEq "sibling dir engines/stockfish-custom does not match stockfish" [::enginedl::installedPresetName local stockfish] ""

set fakeBin [file join $work engines stockfish stockfish-19]
file mkdir [file dirname $fakeBin]
close [open $fakeBin w]
set pSf [::enginedl::registerLocalEngine "Stockfish 19" $fakeBin [file dirname $fakeBin] 3635]
checkEq "registerLocalEngine registers Stockfish" $pSf "Stockfish 19"
checkEq "installedPresetName detects local Stockfish" [::enginedl::installedPresetName local stockfish] "Stockfish 19"

# Rollback on ::enginecfg::write failure (both update-in-place and new-entry append)
set beforeFail $::engines(list)
proc ::enginecfg::write {} { error "disk full" }
check "addCloudEngine propagates write error" [catch {::enginedl::addCloudEngine chessdb}]
checkEq "addCloudEngine rolls back ::engines(list) on write failure" $::engines(list) $beforeFail
check "registerLocalEngine update-in-place propagates write error" [catch {::enginedl::registerLocalEngine "Broken Update" $fakeBin [file dirname $fakeBin] 3000}]
checkEq "registerLocalEngine rolls back update-in-place on write failure" $::engines(list) $beforeFail
set fakeBinNew [file join $work engines reckless reckless-0.9]
file mkdir [file dirname $fakeBinNew]
close [open $fakeBinNew w]
check "registerLocalEngine new-entry append propagates write error" [catch {::enginedl::registerLocalEngine "Broken New" $fakeBinNew [file dirname $fakeBinNew] 3644}]
checkEq "registerLocalEngine rolls back new-entry append on write failure" $::engines(list) $beforeFail
proc ::enginecfg::write {} { incr ::writeCount }

# Persistent cancelRequested stops subsequent steps until resetCancel
::enginedl::cancel
lassign [::enginedl::downloadFileAsync "https://example.com/a" [file join $work never_dl] "test"] cSt cErr
checkEq "cancelRequested blocks subsequent downloadFileAsync step" $cSt "cancel"
::enginedl::resetCancel

puts "\nrelease date age formatting and chronological sort keys"
# Local noon: formatReleaseAge reads the date in local time, and midnight UTC
# is still the day before west of Greenwich.
set refNow [clock scan "2026-12-17 12:00" -format "%Y-%m-%d %H:%M"]
checkEq "under 1 month formats as <1m" [::enginedl::formatReleaseAge "2026-12-04" $refNow] "2026-12-04 (<1m)"
checkEq "3 months formats as 3m" [::enginedl::formatReleaseAge "2026-09-05" $refNow] "2026-09-05 (3m)"
checkEq "exact 3 years formats as 3y" [::enginedl::formatReleaseAge "2023-12-17" $refNow] "2023-12-17 (3y)"
checkEq "5 years 3 months formats as 5y3m" [::enginedl::formatReleaseAge "2021-09-10" $refNow] "2021-09-10 (5y3m)"
checkEq "year-only formats as Xy" [::enginedl::formatReleaseAge "2011" $refNow] "2011 (15y)"
checkEq "Rolling label kept unchanged" [::enginedl::formatReleaseAge "Rolling (Weekly)" $refNow] "Rolling (Weekly)"
checkEq "Rolling sort key sorts newest" [::enginedl::releaseDateSortKey "Rolling (Weekly)"] "9999-99-99"
checkEq "year-only sort key pads month/day" [::enginedl::releaseDateSortKey "2022"] "2022-00-00"

puts "\nOther (Lucas Chess) deduplicated catalog & registration"
set lucasLinux [::enginedl::lucasOtherCatalog]
set lucasLinuxKeys [lmap e $lucasLinux {dict get $e key}]
check "Lucas Other catalog has archive engines" [expr {[llength $lucasLinux] > 40}]
set missingLucasMeta {}
foreach e $lucasLinux {
    if {[dict get $e owner] eq "" || [dict get $e releaseDate] eq "" || [dict get $e source] ne "Lucas Chess R6"} {
        lappend missingLucasMeta [dict get $e key]
    }
}
checkEq "all Lucas Other engines have owner, releaseDate, and source" $missingLucasMeta ""
check "Lucas Other excludes Stockfish (base & depth), Lc0, Maia" \
    [expr {"stockfish" ni $lucasLinuxKeys && "stockfish-d1" ni $lucasLinuxKeys && "lc0" ni $lucasLinuxKeys && "maia-1500" ni $lucasLinuxKeys && "maia-2200" ni $lucasLinuxKeys}]
check "Lucas Other retains archive engines (arasan, fruit, fruit-d4)" \
    [expr {"arasan" in $lucasLinuxKeys && "fruit" in $lucasLinuxKeys && "fruit-d4" in $lucasLinuxKeys}]

set lucasWin [::enginedl::lucasOtherCatalog {windows Windows amd64}]
set lucasWinKeys [lmap e $lucasWin {dict get $e key}]
check "Lucas Other (Windows) excludes Gaia, Stockfish, Lc0, Maia" \
    [expr {"gaia" ni $lucasWinKeys && "stockfish" ni $lucasWinKeys && "lc0" ni $lucasWinKeys && "maia-1500" ni $lucasWinKeys}]

set lucasMac [::enginedl::lucasOtherCatalog {unix Darwin arm64}]
checkEq "Lucas Other marks engines unavailable on macOS" [dict get [lindex $lucasMac 0] available] 0
set lucasI686 [::enginedl::lucasOtherCatalog {unix Linux i686}]
checkEq "Lucas Other marks engines unavailable on 32-bit Linux i686" [dict get [lindex $lucasI686 0] available] 0

# Base vs depth variant preset coexistence & detection + safe remove
set fruitBin [file join $work engines lucaschess fruit Fruit-2.1]
file mkdir [file dirname $fruitBin]
close [open $fruitBin w]
set pFruit [::enginedl::registerLocalEngine "Lucas Chess Fruit 2.1" $fruitBin [file dirname $fruitBin] 2784 {} 1]
checkEq "installedPresetName matches base Fruit 2.1" [::enginedl::installedPresetName lucas_other fruit] "Lucas Chess Fruit 2.1"
checkEq "installedPresetName does not falsely match Fruit 2.1 (depth 4)" [::enginedl::installedPresetName lucas_other fruit-d4] ""
set pFruitD4 [::enginedl::registerLocalEngine "Lucas Chess Fruit 2.1 (depth 4)" $fruitBin [file dirname $fruitBin] 1876 {} 1]
checkEq "installedPresetName detects Fruit 2.1 (depth 4) separately" [::enginedl::installedPresetName lucas_other fruit-d4] "Lucas Chess Fruit 2.1 (depth 4)"

# A name ::enginecfg::uniquename disambiguated still counts as installed, and a
# reinstall updates that preset instead of adding another.
lappend ::engines(list) [list "Lucas Chess Fruit 2.1 (depth 3) (1)" $fruitBin {} [file dirname $fruitBin] 1737 0 {} 1 {}]
checkEq "installedPresetName accepts a uniquename suffix" [::enginedl::installedPresetName lucas_other fruit-d3] "Lucas Chess Fruit 2.1 (depth 3) (1)"
checkEq "the suffix does not match another depth" [::enginedl::installedPresetName lucas_other fruit-d2] ""
set nBefore [llength $::engines(list)]
set pFruitD3 [::enginedl::registerLocalEngine "Lucas Chess Fruit 2.1 (depth 3)" $fruitBin [file dirname $fruitBin] 1737 {} 1 {depth 3}]
checkEq "reinstall reuses the suffixed preset" [list $pFruitD3 [llength $::engines(list)]] [list "Lucas Chess Fruit 2.1 (depth 3) (1)" $nBefore]
checkEq "reinstall stores the calibrated depth" [lindex [lsearch -exact -inline -index 0 $::engines(list) $pFruitD3] 9] {depth 3}
set pFruitD1 [::enginedl::registerLocalEngine "Lucas Chess Fruit 2.1 (depth 1)" $fruitBin [file dirname $fruitBin] 1478 {} 1 {depth 1}]
checkEq "a new depth variant stores its depth as the preset limit" [lindex [lsearch -exact -inline -index 0 $::engines(list) $pFruitD1] 9] {depth 1}
checkEq "a preset without limits keeps nine elements" [llength [lsearch -exact -inline -index 0 $::engines(list) $pFruit]] 9

# Safe remove: refuse deleting shared dir while sibling presets remain, allow once last preset removed
set arasanBin [file join $work engines lucaschess arasan arasanx-64]
file mkdir [file dirname $arasanBin]
close [open $arasanBin w]
set pArasan [::enginedl::registerLocalEngine "Lucas Chess Arasan 22.2" $arasanBin [file dirname $arasanBin] 3259 {} 1]
set pArasanD4 [::enginedl::registerLocalEngine "Lucas Chess Arasan 22.2 (depth 4)" $arasanBin [file dirname $arasanBin] 2000 {} 1 {depth 4}]
checkEq "canDeleteEngineFiles refuses deletion while sibling preset shares dir" \
    [::enginedl::canDeleteEngineFiles $pArasanD4] ""
::enginedl::removeEnginePreset $pArasanD4 0
checkEq "removing depth variant keeps base Arasan installed" \
    [::enginedl::installedPresetName lucas_other arasan] $pArasan
check "canDeleteEngineFiles permits deletion once last preset in dir" \
    [expr {[::enginedl::canDeleteEngineFiles $pArasan] ne ""}]
checkEq "removeEnginePreset reports no folder left behind" \
    [::enginedl::removeEnginePreset $pArasan 1] ""
check "removeEnginePreset deletes managed folder when deleteFiles=1" \
    [expr {![file exists [file dirname $arasanBin]]}]

# A folder that cannot be deleted is reported, not passed off as removed.
if {$::tcl_platform(platform) eq "unix"} {
    set lockedBin [file join $work engines lucaschess locked eng]
    file mkdir [file dirname $lockedBin]
    close [open $lockedBin w]
    set pLocked [::enginedl::registerLocalEngine "Locked" $lockedBin [file dirname $lockedBin] 0]
    set lucasDir [file join $work engines lucaschess]
    file attributes $lucasDir -permissions 0555
    set left [::enginedl::removeEnginePreset $pLocked 1]
    file attributes $lucasDir -permissions 0755
    checkEq "a folder that could not be deleted is returned" $left [file normalize [file dirname $lockedBin]]
    checkEq "and the preset is removed anyway" [lsearch -exact -index 0 $::engines(list) $pLocked] -1
}

# UCI smoke-test probe & Load Local Engine (POSIX)
if {$::tcl_platform(platform) eq "unix"} {
    set mockUci [file join $work mock_uci.sh]
    set fh [open $mockUci w]
    puts $fh "#!/bin/sh"
    puts $fh {while read line; do}
    puts $fh {  if [ "$line" = "uci" ]; then echo "id name MockUCI 1.0"; echo "id author Tester"; echo "uciok"; fi}
    puts $fh {  if [ "$line" = "quit" ]; then exit 0; fi}
    puts $fh {done}
    close $fh
    file attributes $mockUci -permissions 0755
    set pr [::enginedl::probeUciEngine $mockUci 3000]
    checkEq "probeUciEngine succeeds on mock UCI binary" [dict get $pr ok] 1
    checkEq "probeUciEngine reads id name" [dict get $pr name] "MockUCI 1.0"
    lassign [::enginedl::registerUserLocalEngine $mockUci] uSt uPreset uPath
    checkEq "registerUserLocalEngine registers probed binary" $uSt "ok"
    checkEq "registerUserLocalEngine uses UCI id name" $uPreset "MockUCI 1.0"
    checkEq "canDeleteEngineFiles refuses external user binary outside enginesRootDir" \
        [::enginedl::canDeleteEngineFiles "MockUCI 1.0"] ""

    set badBin [file join $work bad_uci.sh]
    set fh [open $badBin w]
    puts $fh "#!/bin/sh"
    puts $fh "exit 1"
    close $fh
    file attributes $badBin -permissions 0755
    lassign [::enginedl::registerUserLocalEngine $badBin] bSt bErr
    checkEq "registerUserLocalEngine rejects non-UCI binary" $bSt "error"

    # Stop during the UCI check ends it at once and registers nothing.
    set silentBin [file join $work silent_uci.sh]
    set fh [open $silentBin w]
    puts $fh "#!/bin/sh"
    puts $fh {while read line; do :; done}
    close $fh
    file attributes $silentBin -permissions 0755
    set nBefore [llength $::engines(list)]
    after 200 ::enginedl::cancel
    set t0 [clock milliseconds]
    lassign [::enginedl::registerUserLocalEngine $silentBin] sSt
    set waited [expr {[clock milliseconds] - $t0}]
    checkEq "Stop during the UCI check returns cancel" $sSt "cancel"
    check "and does not wait out the probe timeout" [expr {$waited < 5000}] "waited $waited ms"
    checkEq "and registers no preset" [llength $::engines(list)] $nBefore
    ::enginedl::resetCancel
}

# Directory destination check
set dirConflict [file join $work dir_dest]
file mkdir $dirConflict
lassign [::enginedl::downloadFileAsync "https://example.com/x" $dirConflict "test"] dlSt dlErr
checkEq "downloadFileAsync rejects directory destination" $dlSt "error"

file delete -force $work
puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
