#!/usr/bin/env wish
# Copyright (C) 2026 scidCommunity contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# download_manager_tk.tcl -- Tk UI, wiring, and i18n checks for Download Manager.
#
#   wish tests/tcl/download_manager_tk.tcl
#   (or xvfb-run -a wish tests/tcl/download_manager_tk.tcl on headless Linux)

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

# ------------------------------------------------------------------ wiring --
puts "catalogue keys and application wiring"
set english [readText [file join $root tcl lang english.tcl]]
set missing {}
foreach rel {
    tcl/tools/download_manager.tcl
    tcl/tools/engine_download.tcl
    tcl/tools/study_download.tcl
    tcl/tools/cloud_engine.tcl
} {
    set txt [readText [file join $root $rel]]
    foreach {whole key} [regexp -all -inline {\[tr ([A-Za-z0-9_]+)\]} $txt] {
        if {![regexp "\n(translate|menuText) E $key " $english]} {
            lappend missing "$rel:$key"
        }
    }
}
check "DbImportMillionBase exists in english.tcl" [regexp "\nmenuText E DbImportMillionBase " $english]
checkEq {every [tr ...] key across DM modules exists in english.tcl} [lsort -unique $missing] ""

set startTxt [readText [file join $root tcl start.tcl]]
foreach f {tools/cloud_engine.tcl tools/engine_download.tcl tools/study_download.tcl tools/download_manager.tcl} {
    check "$f is sourced in start.tcl" [regexp "\n$f\n" $startTxt]
}

set menusTxt [readText [file join $root tcl menus.tcl]]
check "ToolsDownloadManager is in Tools menu" \
    [regexp {set m \.menu\.tools\n.*-label ToolsDownloadManager .*\nset m \.menu\.options} $menusTxt]
check "the Database menu opens the Download Manager on its Databases tab" \
    [regexp {set m \.menu\.db\n.*-label ToolsDownloadManager -command \{::downloadmgr::open databases\}.*\nset m \.menu\.edit} $menusTxt]


# -------------------------------------------------------------- live Tk UI --
puts "\nDownload Manager Tk dialog"
wm withdraw .
set ::windowsOS 0
set ::macOS 0
set ::scidUserDir [file join [expr {[info exists env(TMPDIR)] ? $env(TMPDIR) : "/tmp"}] "scid_dm_tk_[pid]"]
file mkdir $::scidUserDir
set ::engines(list) {}
font create font_Regular -family Helvetica -size 10
font create font_Bold -family Helvetica -size 10 -weight bold
font create font_Small -family Helvetica -size 9
proc tr {tag} { return $tag }
proc setTitle {w t} { wm title $w $t }
proc setWinLocation {w} {}
proc dialogbutton {w args} { ttk::button $w {*}$args }
namespace eval ::win {}
proc ::win::createDialog {w args} { toplevel $w }
namespace eval ::enginecfg {}
proc ::enginecfg::write {} {}
proc ::enginecfg::uniquename {name} { return $name }
set ::msgs {}
set ::msgReply "ok"
proc tk_messageBox {args} { lappend ::msgs [dict get $args -message]; return $::msgReply }

source [file join $root tcl tools lucaschess.tcl]
source [file join $root tcl tools dbdownload.tcl]
source [file join $root tcl tools cloud_engine.tcl]
source [file join $root tcl tools engine_download.tcl]
source [file join $root tcl tools study_download.tcl]
source [file join $root tcl tools download_manager.tcl]

set ::downloadmgr::autoProbeTwic 0
::downloadmgr::open
update
set w .downloadManager
check "dialog created" [winfo exists $w]
checkEq "3 top-level category tabs" [llength [$w.nb tabs]] 3
checkEq "Engines has 3 sub-tabs (Local/Cloud/Other)" [llength [$w.nb.engines.sub tabs]] 3
checkEq "Databases has 1 sub-tab (Local)" [llength [$w.nb.databases.sub tabs]] 1
checkEq "Studies has 5 sub-tabs (Endgames/Openings/Middlegames/Game Collections/Tournaments)" [llength [$w.nb.studies.sub tabs]] 5

# Check populated items in every section
set localTree $w.nb.engines.sub.local.list.tree
set cloudTree $w.nb.engines.sub.cloud.list.tree
set lucasTree $w.nb.engines.sub.lucas.list.tree
set dbTree    $w.nb.databases.sub.local.list.tree
set endTree   $w.nb.studies.sub.endgames.list.tree
set openTree  $w.nb.studies.sub.openings.list.tree
set midTree   $w.nb.studies.sub.middlegames.list.tree
set gcTree    $w.nb.studies.sub.game_collections.list.tree
set trnTree   $w.nb.studies.sub.tournaments.list.tree

checkEq "Local engines populated with 12 FOSS engines" [llength [$localTree children {}]] 12
checkEq "Local engines table has ReleaseDate and Owner columns" \
    [$localTree cget -columns] {Name Version ReleaseDate Owner Elo Size Source Status}
check "Stockfish row shows ISO release date with relative age" \
    [regexp {^2026-09-05 \([^)]+\)$} [$localTree set eng_local_stockfish ReleaseDate]]
checkEq "Stockfish row shows The Stockfish Project owner" [$localTree set eng_local_stockfish Owner] "The Stockfish Project"
check "Load Local Engine button exists on Local & Other tabs" \
    [expr {[winfo exists $w.nb.engines.sub.local.bar.loadlocal] && [winfo exists $w.nb.engines.sub.lucas.bar.loadlocal]}]
check "Show available only checkbox exists on Local tab" \
    [winfo exists $w.nb.engines.sub.local.bar.availonly]
check "Open Local PGN button exists on Studies tab" \
    [winfo exists $w.nb.studies.sub.endgames.bar.openpgn]
check "No Komodo entries in local engines tree" [expr {![$localTree exists eng_local_dragon] && ![$localTree exists eng_local_komodo13]}]
check "No separate Lucas Chess popup button in Local bar" [expr {![winfo exists $w.nb.engines.sub.local.bar.lucas]}]
checkEq "Cloud engines has Lichess Cloud and ChessDB" [llength [$cloudTree children {}]] 2
checkEq "Cloud engines table includes Owner column" [$cloudTree cget -columns] {Name Owner Url Type Status}
check "Other (Lucas Chess) populated with deduplicated archive engines" [expr {[llength [$lucasTree children {}]] > 40}]
checkEq "Other (Lucas Chess) table has aligned Engine columns" \
    [$lucasTree cget -columns] {Name Version ReleaseDate Owner Elo LucasElo Source Status}
check "Other (Lucas Chess) excludes Stockfish, Lc0, Maia" \
    [expr {![$lucasTree exists eng_lucas_stockfish] && ![$lucasTree exists eng_lucas_lc0] && ![$lucasTree exists eng_lucas_maia-1500]}]
check "Other (Lucas Chess) includes archive engines like Fruit and Arasan" \
    [expr {[$lucasTree exists eng_lucas_fruit] && [$lucasTree exists eng_lucas_arasan]}]
checkEq "Databases has 7 collections (including TWIC latest/current_year/all)" [llength [$dbTree children {}]] 7
check "TWIC latest, current_year, and all rows present in Databases" \
    [expr {[$dbTree exists db_twic_latest] && [$dbTree exists db_twic_current_year] && [$dbTree exists db_twic_all]}]
# Simulate live TWIC network probe finishing and verify rows refresh dynamically
set twicSample {
  <tr><td>1675</td><td>2026-12-14</td><td><a href="https://theweekinchess.com/zips/twic1675g.zip">PGN</a></td><td>7978</td></tr>
  <tr><td>1626</td><td>2026-01-05</td><td><a href="https://theweekinchess.com/zips/twic1626g.zip">PGN</a></td><td>8412</td></tr>
  <tr><td>1625</td><td>2025-12-29</td><td><a href="https://theweekinchess.com/zips/twic1625g.zip">PGN</a></td><td>8400</td></tr>
}
::dbdownload::twicApplyParsed_ [::dbdownload::twicParseArchiveHtml $twicSample] 1
::downloadmgr::onTwicInfoReady_
checkEq "TWIC latest row shows live issue number" \
    [$dbTree set db_twic_latest Name] "The Week in Chess (TWIC) latest (#1675)"
check "TWIC latest row shows live ISO release date with age" \
    [regexp {^2026-12-14 \([^)]+\)$} [$dbTree set db_twic_latest ReleaseDate]]
checkEq "TWIC latest row shows live game count" [$dbTree set db_twic_latest Games] "7,978"
checkEq "TWIC all row shows #920-#1675" \
    [$dbTree set db_twic_all Name] "The Week in Chess (TWIC) all issues (#920-#1675)"
check "TWIC current_year row shows current year" \
    [regexp {^The Week in Chess \(TWIC\) \d{4}$} [$dbTree set db_twic_current_year Name]]
set allDbIso 1
foreach dbRow [$dbTree children {}] {
    if {![regexp {^[0-9]{4}-[0-9]{2}-[0-9]{2} \([^)]+\)$} [$dbTree set $dbRow ReleaseDate]]} {
        set allDbIso 0
    }
}
check "Every database row displays YYYY-MM-DD (timeago) release date" $allDbIso
checkEq "Databases table has aligned Engine + DB columns" \
    [$dbTree cget -columns] {Name ReleaseDate Owner Size Games Players Method Source}
checkEq "Studies table has aligned columns (Name/ReleaseDate/Owner/Source)" \
    [$endTree cget -columns] {Name ReleaseDate Owner Source}
checkEq "Endgames populated with 9 verified studies" [llength [$endTree children {}]] 9
check "Openings populated" [expr {[llength [$openTree children {}]] >= 6}]
check "Middlegames populated" [expr {[llength [$midTree children {}]] >= 6}]
checkEq "Game Collections populated with 10 player collections" [llength [$gcTree children {}]] 10
checkEq "Tournament Games populated with 11 tournament studies" [llength [$trnTree children {}]] 11

# Test Show available only toggle hides unavailable engines on Linux
set allLocalCount [llength [$localTree children {}]]
set ::downloadmgr::showAvailOnly(engines_local) 1
::downloadmgr::populateLocalEngines_
set availLocalCount [llength [$localTree children {}]]
check "Show available only hides unavailable Linux engines (Obsidian/Caissa/Berserk)" \
    [expr {$availLocalCount < $allLocalCount && ![$localTree exists eng_local_obsidian]}]
set ::downloadmgr::showAvailOnly(engines_local) 0
::downloadmgr::populateLocalEngines_

# Test chronological ReleaseDate sorting and heading sort arrow indicators
::downloadmgr::sortTree_ $localTree ReleaseDate
check "ReleaseDate heading shows ascending arrow" [string match "*\u25b2" [$localTree heading ReleaseDate -text]]
checkEq "Oldest engine sorted first ascending (Maia 2021-01-14)" [lindex [$localTree children {}] 0] "eng_local_maia"
::downloadmgr::sortTree_ $localTree ReleaseDate
check "ReleaseDate heading shows descending arrow on second click" [string match "*\u25bc" [$localTree heading ReleaseDate -text]]
checkEq "Newest engine sorted first descending (Gaia 2026-12-04)" [lindex [$localTree children {}] 0] "eng_local_gaia"

# Regression: hidden-tab <<TreeviewSelect>> after refreshAll must not overwrite
# the active tab's Details panel (Stockfish must remain shown on Engines > Local).
check "Active tab details show Stockfish, not hidden tab study" \
    [string match "Stockfish*" $::downloadmgr::detailTitle]

# Test filtering on Openings by source (Listudy vs Lichess)
set ::downloadmgr::sourceFilter(openings) "Listudy"
::downloadmgr::populateStudies_ openings
set listudyOnly [llength [$openTree children {}]]
set ::downloadmgr::sourceFilter(openings) "Lichess"
::downloadmgr::populateStudies_ openings
set lichessOnly [llength [$openTree children {}]]
set ::downloadmgr::sourceFilter(openings) "All"
::downloadmgr::populateStudies_ openings
set allOpenings [llength [$openTree children {}]]
check "Openings has both Listudy and Lichess entries" \
    [expr {$listudyOnly > 0 && $lichessOnly > 0 && $allOpenings == $listudyOnly + $lichessOnly}]

# Regression: pressing Return while focused in a filter entry must NOT trigger installSelected.
set ::installCalls 0
rename ::downloadmgr::installSelected ::downloadmgr::installSelected_orig
proc ::downloadmgr::installSelected {} { incr ::installCalls }
focus -force $w.nb.engines.sub.local.bar.entry
update
::downloadmgr::onReturn_
checkEq "Return in Local filter entry does not trigger installSelected" $::installCalls 0
::downloadmgr::open other
update
check "Selecting Other (Lucas Chess) tab shows archive engine in Details" \
    [expr {$::downloadmgr::detailTitle ne "" && [string match "*Lucas Chess R6*" $::downloadmgr::detailMeta]}]
focus -force $w.nb.engines.sub.lucas.bar.entry
update
::downloadmgr::onReturn_
checkEq "Return in Other (Lucas Chess) filter entry does not trigger installSelected" $::installCalls 0
rename ::downloadmgr::installSelected ""
rename ::downloadmgr::installSelected_orig ::downloadmgr::installSelected

# Test adding a Cloud engine updates status and engine list
::downloadmgr::open cloud
update
$cloudTree selection set eng_cloud_chessdb
::downloadmgr::onTreeSelect_ engines_cloud $cloudTree
checkEq "Cloud selection sets action button to DmAdd" [$w.actions.install cget -text] "DmAdd"
::downloadmgr::installSelected
update
checkEq "ChessDB added to ::engines(list)" [llength $::engines(list)] 1
checkEq "ChessDB status updated to DmStatusAdded" [$cloudTree set eng_cloud_chessdb Status] "DmStatusAdded"
check "Open Engine Window button enabled for added cloud engine" \
    [expr {![$w.detail.head.openeng instate disabled]}]
check "Remove button enabled for added cloud engine" \
    [expr {![$w.actions.remove instate disabled]}]
set ::msgReply "yes"
::downloadmgr::removeSelected
update
checkEq "Remove button removes ChessDB from ::engines(list)" [llength $::engines(list)] 0
checkEq "ChessDB status reverted to DmStatusAvailable" [$cloudTree set eng_cloud_chessdb Status] "DmStatusAvailable"
set ::msgReply "ok"

# Test progress bar determinate/indeterminate updates
::downloadmgr::setProgress "Working..." -1
checkEq "indeterminate progress mode" [$w.progress cget -mode] "indeterminate"
::downloadmgr::setProgress "Halfway" 0.5
checkEq "determinate progress mode" [$w.progress cget -mode] "determinate"
checkEq "determinate progress value" [$w.progress cget -value] 0.5

::downloadmgr::closeDialog
check "dialog destroyed cleanly" [expr {![winfo exists $w]}]
file delete -force $::scidUserDir

# ------------------------------------------- Configure Engines buttons --
# The chooser is lifted out of enginelist.tcl: sourcing the file reads the
# user's engine list. Its helpers are stubbed to plain Tk widgets.
puts "\nConfigure Engines buttons"
set src [readText [file join $root tcl tools enginelist.tcl]]
set from [string first "proc ::enginelist::choose " $src]
set chooseText ""
foreach line [split [string range $src $from end] "\n"] {
    append chooseText $line "\n"
    if {[info complete $chooseText]} { break }
}
namespace eval ::win {}
proc ::win::createDialog {w} { toplevel $w }
proc ::setTitle {w t} { wm title $w $t }
proc dialogbutton {w args} { ttk::button $w {*}$args }
proc packbuttons {side args} { pack {*}$args -side $side }
namespace eval ::enginelist {}
proc ::enginelist::sort {} {}
foreach k {Close Delete... EngineDuplicate... EngineEdit... EngineNew... EngineShortcutKeys...} {
    set ::tr($k) $k
}
eval $chooseText
::enginelist::choose
update idletasks
set elButtons [lmap b [winfo children .enginelist.buttons] {winfo name $b}]
check "Configure Engines has a Download Manager button" [expr {"downloads" in $elButtons}] $elButtons
check "and no separate Lucas Chess button" [expr {"lucaschess" ni $elButtons}] $elButtons
destroy .enginelist

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
