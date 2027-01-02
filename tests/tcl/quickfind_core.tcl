#!/usr/bin/env tclsh
# Copyright (C) 2026
# SPDX-License-Identifier: GPL-2.0-or-later
#
# quickfind_core.tcl -- pure-Tcl tests for Quick Find parsing, scoring,
# ranking/slicing, 1D/2D navigation, history/frecency persistence, and data
# providers under bare tclsh.
#
#   tclsh tests/tcl/quickfind_core.tcl

set fails 0
set checks 0

proc check {label cond {detail ""}} {
    incr ::checks
    if {$cond} {
        puts "  ok   $label"
    } else {
        incr ::fails
        if {$detail eq ""} {
            puts "  FAIL $label"
        } else {
            puts "  FAIL $label -- $detail"
        }
    }
}

proc checkEq {label got want} {
    check $label [expr {$got eq $want}] "got '$got' want '$want'"
}

set root [file normalize [file join [file dirname [info script]] .. ..]]
source [file join $root tcl tools quickfind_core.tcl]

set tmpBase [expr {[info exists ::env(TMPDIR)] ? $::env(TMPDIR)
                 : [info exists ::env(TEMP)]   ? $::env(TEMP) : "/tmp"}]
set tmpDir [file join $tmpBase "scid_quickfind_core-[pid]-[clock milliseconds]"]
file mkdir $tmpDir
set statePath [file join $tmpDir "quickfind.dat"]
proc scidConfigFile {type} {
    if {$type eq "quickfind"} { return $::statePath }
    return -code error "unexpected config type: $type"
}

# ------------------------------------------------------------------ prefixes --
puts "== prefix & query parsing =="

foreach {raw wantPfx wantCat wantSub wantQuery wantTokens} {
    "cmd: open base"       "cmd:"    "cmd"   ""       "open base"      {open base}
    "> Opening Report"     ">"       "cmd"   ""       "Opening Report" {opening report}
    "win: pgn"             "win:"    "win"   ""       "pgn"            {pgn}
    "db: million"          "db:"     "db"    ""       "million"        {million}
    "game: Carlsen 2024"   "game:"   "chess" "game"   "Carlsen 2024"   {carlsen 2024}
    "player: Kasparov"     "player:" "chess" "player" "Kasparov"       {kasparov}
    "ECO: B90 Najdorf"     "eco:"    "chess" "eco"    "B90 Najdorf"    {b90 najdorf}
    "eng: Stockfish"       "eng:"    "play"  "engine" "Stockfish"      {stockfish}
    "play: puzzles"        "play:"   "play"  ""       "puzzles"        {puzzles}
    "help: CQL"            "help:"   "help"  ""       "CQL"            {cql}
    "? board search"       "?"       "help"  ""       "board search"   {board search}
    "  plain query  "      ""        ""      ""       "plain query"    {plain query}
    "   "                  ""        ""      ""       ""               {}
} {
    set p [::quickfind::parseQuery $raw]
    checkEq "prefix for '$raw'"   [dict get $p prefix]   $wantPfx
    checkEq "category for '$raw'" [dict get $p category] $wantCat
    checkEq "subtype for '$raw'"  [dict get $p subtype]  $wantSub
    checkEq "query for '$raw'"    [dict get $p query]    $wantQuery
    checkEq "tokens for '$raw'"   [dict get $p tokens]   $wantTokens
}

# Unbalanced Tcl metacharacters must never raise a list error or evaluate code.
set metaParsed [::quickfind::parseQuery "> open \u007b \[exit 1\] \"unclosed \$var \\bad"]
checkEq "metacharacter query keeps '>' prefix" [dict get $metaParsed category] "cmd"
check "metacharacter query produces tokens safely" [expr {[llength [dict get $metaParsed tokens]] >= 4}]

# --------------------------------------------------------- scoring & spans --
puts "\n== relevance tiers, highlight spans, frecency, and disabled penalty =="

proc mkItem {id cat title {subtitle ""} {keywords ""} {shortcut ""} {disabled ""}} {
    return [dict create \
        id       $id \
        category $cat \
        subtype  "" \
        title    $title \
        subtitle $subtitle \
        keywords $keywords \
        shortcut $shortcut \
        command  [list set ::invoked $id] \
        disabled $disabled \
        open     0]
}

set itExact   [mkItem i_exact   win "Book"               "Windows" "opening"]
set itPrefix  [mkItem i_prefix  win "Book Window"        "Windows" "opening"]
set itWordBnd [mkItem i_wordbnd cmd "Configure Book"     "Tools"   "tuning"]
set itInitial [mkItem i_initial cmd "Build Opening Overhaul Kit" "Tools" "rep"]
set itSubstr  [mkItem i_substr  cmd "Handbook Viewer"    "Help"    "manual"]
set itSecOnly [mkItem i_seconly cmd "Polyglot Settings"  "Book > Tuning" "polyglot"]

set sExact   [::quickfind::scoreItem $itExact   {book} {}]
set sPrefix  [::quickfind::scoreItem $itPrefix  {book} {}]
set sWordBnd [::quickfind::scoreItem $itWordBnd {book} {}]
set sInitial [::quickfind::scoreItem $itInitial {book} {}]
set sSubstr  [::quickfind::scoreItem $itSubstr  {book} {}]
set sSecOnly [::quickfind::scoreItem $itSecOnly {book} {}]

check "exact > title prefix" \
    [expr {[dict get $sExact score] > [dict get $sPrefix score]}] \
    "[dict get $sExact score] vs [dict get $sPrefix score]"
check "title prefix > word-boundary prefix" \
    [expr {[dict get $sPrefix score] > [dict get $sWordBnd score]}] \
    "[dict get $sPrefix score] vs [dict get $sWordBnd score]"
check "word-boundary prefix > acronym initials" \
    [expr {[dict get $sWordBnd score] > [dict get $sInitial score]}] \
    "[dict get $sWordBnd score] vs [dict get $sInitial score]"
check "acronym initials > title substring" \
    [expr {[dict get $sInitial score] > [dict get $sSubstr score]}] \
    "[dict get $sInitial score] vs [dict get $sSubstr score]"
check "title substring > subtitle/keywords match" \
    [expr {[dict get $sSubstr score] > [dict get $sSecOnly score]}] \
    "[dict get $sSubstr score] vs [dict get $sSecOnly score]"

checkEq "exact title highlight span"   [dict get $sExact spans]   {{0 4}}
checkEq "title prefix highlight span"  [dict get $sPrefix spans]  {{0 4}}
checkEq "word-boundary highlight span" [dict get $sWordBnd spans] {{10 14}}
checkEq "initials highlight spans"     [dict get $sInitial spans] {{0 1} {6 7} {14 15} {23 24}}
checkEq "substring highlight span"     [dict get $sSubstr spans]  {{4 8}}
checkEq "subtitle-only has no title spans" [dict get $sSecOnly spans] {}

# Multi-token across fields & non-match rejection.
set itMulti [mkItem i_multi cmd "Opening Report" "Tools > Opening Report" "statistics" "Ctrl+Shift+O"]
set sMultiOk [::quickfind::scoreItem $itMulti {tools report} {}]
checkEq "multi-token across subtitle and title matches" [dict get $sMultiOk matched] 1
checkEq "title span covers matched title token" [dict get $sMultiOk spans] {{8 14}}

set sMultiMiss [::quickfind::scoreItem $itMulti {opening nonexistent} {}]
checkEq "missing token rejects item" [dict get $sMultiMiss matched] 0

set sShortcut [::quickfind::scoreItem $itMulti {ctrl+shift+o} {}]
checkEq "shortcut token matches" [dict get $sShortcut matched] 1

# Frecency boosts within tier but remains bounded so exact title still wins.
set frec [dict create i_wordbnd 5 i_seconly 100]
set sWordFrec [::quickfind::scoreItem $itWordBnd {book} $frec]
set sWordCold [::quickfind::scoreItem [mkItem i_wordcold cmd " Inspect Book" "Tools"] {book} $frec]
set sSecHot   [::quickfind::scoreItem $itSecOnly {book} $frec]
check "frecency boosts used item above unused same-tier peer" \
    [expr {[dict get $sWordFrec score] > [dict get $sWordCold score]}]
check "bounded frecency never lets subtitle match beat exact title" \
    [expr {[dict get $sExact score] > [dict get $sSecHot score]}]

# Disabled tie-breaker penalty.
set itEnabled  [mkItem i_en  cmd "Compact Database" "Database > Maintenance" "" "" ""]
set itDisabled [mkItem i_dis cmd "Compact Database" "Database > Maintenance" "" "" "Read-only"]
set sEn  [::quickfind::scoreItem $itEnabled  {compact} {}]
set sDis [::quickfind::scoreItem $itDisabled {compact} {}]
check "disabled item receives tie-breaker penalty" \
    [expr {[dict get $sEn score] > [dict get $sDis score]}]

# ------------------------------------------------------- ranking & slicing --
puts "\n== compact top-10 cap, anti-flooding, expanded overview, and category counts =="

set smallPool [list \
    [mkItem s1 cmd  "Alpha Command" "File"] \
    [mkItem s2 win  "Alpha Window"  "Windows"] \
    [mkItem s3 help "Alpha"         "Help"]]
set rSmall [::quickfind::rankAndSlice $smallPool "alpha" {expanded 0}]
checkEq "small pool total"     [dict get $rSmall total]     3
checkEq "small pool shown len" [llength [dict get $rSmall shown]] 3
checkEq "small pool hasMore"   [dict get $rSmall hasMore]   0
checkEq "small pool moreCount" [dict get $rSmall moreCount] 0
# Exact title "Alpha" is in help (last category), yet must be index 0!
checkEq "top-ranked item's category placed first so index 0 is #1" \
    [dict get [lindex [dict get $rSmall shown] 0] id] "s3"
checkEq "first group is top-ranked item's category" \
    [lindex [lindex [dict get $rSmall groups] 0] 0] "help"

# Build a noisy pool: 12 cmd matches (prefix), plus 4 win, 4 chess, 4 play, 2 help = 26 total.
set bigPool {}
for {set i 1} {$i <= 12} {incr i} {
    lappend bigPool [mkItem "cmd_$i" cmd [format "Search Action %02d" $i] "Search"]
}
for {set i 1} {$i <= 4} {incr i} {
    lappend bigPool [mkItem "win_$i" win [format "Search Pane %02d" $i] "Windows"]
}
for {set i 1} {$i <= 4} {incr i} {
    lappend bigPool [dict create {*}[mkItem "eco_$i" chess [format "B9%d — Search Variation" $i] "ECO"] subtype "eco"]
}
for {set i 1} {$i <= 4} {incr i} {
    lappend bigPool [mkItem "play_$i" play [format "Search Engine %02d" $i] "Play"]
}
for {set i 1} {$i <= 2} {incr i} {
    lappend bigPool [mkItem "help_$i" help [format "Search Guide %02d" $i] "Help"]
}

set rCompact [::quickfind::rankAndSlice $bigPool "search" {expanded 0}]
checkEq "compact total is 26"      [dict get $rCompact total] 26
checkEq "compact shown capped at 10" [llength [dict get $rCompact shown]] 10
checkEq "compact hasMore is 1"     [dict get $rCompact hasMore] 1
checkEq "compact moreCount is 16"  [dict get $rCompact moreCount] 16

array unset shownPerCat
foreach it [dict get $rCompact shown] {
    incr shownPerCat([dict get $it category])
}
check "anti-flooding caps noisy cmd category at 4 when other categories match" \
    [expr {[info exists shownPerCat(cmd)] && $shownPerCat(cmd) <= 4}] \
    "cmd got [expr {[info exists shownPerCat(cmd)] ? $shownPerCat(cmd) : 0}]"
check "anti-flooding includes multiple categories in compact top 10" \
    [expr {[array size shownPerCat] >= 3}] \
    "got [array size shownPerCat] categories"

# Backfill check: when only 1 category has 14 matches, compact still fills all 10 slots.
set rSingleCat [::quickfind::rankAndSlice $bigPool "cmd: search" {expanded 0}]
checkEq "single-category prefix total is 12" [dict get $rSingleCat total] 12
checkEq "backfill fills all 10 compact slots when one category matches" \
    [llength [dict get $rSingleCat shown]] 10
checkEq "single-category moreCount is 2" [dict get $rSingleCat moreCount] 2

# Expanded mode check: returns all 26 items.
set rExpanded [::quickfind::rankAndSlice $bigPool "search" {expanded 1}]
checkEq "expanded total is 26"       [dict get $rExpanded total] 26
checkEq "expanded shown has all 26"  [llength [dict get $rExpanded shown]] 26
checkEq "expanded hasMore is 0"      [dict get $rExpanded hasMore] 0
checkEq "expanded moreCount is 0"    [dict get $rExpanded moreCount] 0

# Category counts & pill filtering.
set counts [dict get $rCompact catCounts]
checkEq "catCounts all"   [dict get $counts all]   26
checkEq "catCounts cmd"   [dict get $counts cmd]   12
checkEq "catCounts win"   [dict get $counts win]   4
checkEq "catCounts chess" [dict get $counts chess] 4
checkEq "catCounts play"  [dict get $counts play]  4
checkEq "catCounts help"  [dict get $counts help]  2

set rWinOnly [::quickfind::rankAndSlice $bigPool "search" {category win expanded 0}]
checkEq "category filter win total" [dict get $rWinOnly total] 4
checkEq "category filter win shown" [llength [dict get $rWinOnly shown]] 4
checkEq "catCounts still reports global all count for pills" \
    [dict get [dict get $rWinOnly catCounts] all] 26

# Subtype prefix filtering (eco:).
set rEcoSub [::quickfind::rankAndSlice $bigPool "eco: search" {expanded 0}]
checkEq "eco: prefix filters to chess/eco subtype" [dict get $rEcoSub total] 4

# -------------------------------------------------------------- navigation --
puts "\n== 1D list & 2D grid moveSelection =="

checkEq "empty list returns -1" [::quickfind::moveSelection 0 0 Down list 1] -1

# 1D list mode
checkEq "list Down 0 -> 1"      [::quickfind::moveSelection 8 0 Down  list 1] 1
checkEq "list Up 0 clamps 0"    [::quickfind::moveSelection 8 0 Up    list 1] 0
checkEq "list Down at end clamps" [::quickfind::moveSelection 8 7 Down list 1] 7
checkEq "list Left is no-op"    [::quickfind::moveSelection 8 3 Left  list 1] 3
checkEq "list Right is no-op"   [::quickfind::moveSelection 8 3 Right list 1] 3
checkEq "list Home -> 0"        [::quickfind::moveSelection 8 5 Home  list 1] 0
checkEq "list End -> 7"         [::quickfind::moveSelection 8 2 End   list 1] 7
checkEq "list Next steps page"  [::quickfind::moveSelection 12 1 Next list 1] 6
checkEq "list Prior steps back" [::quickfind::moveSelection 12 6 Prior list 1] 1

# 2D grid mode (cols = 2)
checkEq "grid Right 0 -> 1"     [::quickfind::moveSelection 5 0 Right grid 2] 1
checkEq "grid Left 1 -> 0"      [::quickfind::moveSelection 5 1 Left  grid 2] 0
checkEq "grid Down 0 -> 2"      [::quickfind::moveSelection 5 0 Down  grid 2] 2
checkEq "grid Down 1 -> 3"      [::quickfind::moveSelection 5 1 Down  grid 2] 3
checkEq "grid Down 3 clamps to odd tail 4" [::quickfind::moveSelection 5 3 Down grid 2] 4
checkEq "grid Up 3 -> 1"        [::quickfind::moveSelection 5 3 Up    grid 2] 1
checkEq "grid Up 1 clamps to 0" [::quickfind::moveSelection 5 1 Up    grid 2] 0
checkEq "grid Home -> 0"        [::quickfind::moveSelection 5 4 Home  grid 2] 0
checkEq "grid End -> 4"         [::quickfind::moveSelection 5 0 End   grid 2] 4
checkEq "grid Next steps 2D page" [::quickfind::moveSelection 20 1 Next grid 2] 11
checkEq "grid Prior steps back"   [::quickfind::moveSelection 20 11 Prior grid 2] 1

# ---------------------------------------------------- history & persistence --
puts "\n== history deduplication, MRU cap, and safe file persistence =="

::quickfind::clearHistory
set ::quickfind::frecency [dict create]

for {set i 1} {$i <= 15} {incr i} {
    ::quickfind::recordHistory "query_$i"
}
checkEq "history capped at 12" [llength $::quickfind::history] 12
checkEq "MRU query is first"   [lindex $::quickfind::history 0] "query_15"
checkEq "oldest surviving is query_4" [lindex $::quickfind::history end] "query_4"

# Re-recording an existing entry deduplicates and promotes to index 0.
::quickfind::recordHistory "query_6"
checkEq "dedup keeps length 12" [llength $::quickfind::history] 12
checkEq "re-used query promoted to MRU" [lindex $::quickfind::history 0] "query_6"
checkEq "query_6 appears only once" [llength [lsearch -all -exact $::quickfind::history "query_6"]] 1

::quickfind::recordUse "win:pgn"
::quickfind::recordUse "win:pgn"
::quickfind::recordUse "eco:B90"
check "state file created on disk" [file exists $statePath]

# Wipe in-memory state and reload from disk.
set ::quickfind::history {}
set ::quickfind::frecency [dict create]
checkEq "loadState succeeds" [::quickfind::loadState] 1
checkEq "history round-tripped" [lindex $::quickfind::history 0] "query_6"
checkEq "frecency round-tripped for win:pgn" [dict get $::quickfind::frecency "win:pgn"] 2
checkEq "frecency round-tripped for eco:B90" [dict get $::quickfind::frecency "eco:B90"] 1

::quickfind::clearHistory
checkEq "clearHistory empties list" $::quickfind::history {}
set ::quickfind::history {stale}
::quickfind::loadState
checkEq "clearHistory persisted to disk" $::quickfind::history {}

# Verify safe list parsing never evaluates Tcl commands in state file.
set ::pwned 0
::quickfind::recordHistory {[set ::pwned 1]}
set ::quickfind::history {}
checkEq "loadState reads literal bracketed string without eval" [::quickfind::loadState] 1
checkEq "bracketed string was NEVER evaluated" $::pwned 0
checkEq "literal history entry preserved safely" [lindex $::quickfind::history 0] {[set ::pwned 1]}

set fh [open $statePath w]
puts $fh "corrupt { unbalanced"
close $fh
checkEq "corrupt list rejected cleanly" [::quickfind::loadState] 0

# ----------------------------------------------------------- data providers --
puts "\n== data providers with stubbed C++ / app state =="

set ::clipbase_db 9
set ::curr_db 1
set ::recentFiles(data) [list "/bases/open_base.si5" "/bases/recent_only.pgn"]
set ::bookmarks(data) [list \
    [list "f" "My Folder"] \
    [list "g" "Kasparov - Topalov, Wijk aan Zee 1999" "/bases/open_base.si5" 42 0]]
set ::engines(list) [list \
    [list "Stockfish 18" "/usr/bin/stockfish" {} {} 0 0 {} 1 {}] \
    [list "Legacy XBoard" "/usr/bin/crafty"   {} {} 0 0 {} 0 {}]]
array set ::helpTitle {
    Contents "scidCommunity Help Contents"
    CQL      "Chess Query Language (CQL)"
}

set ::aweCalls {}
set ::ecoOpened 0
namespace eval ::windows::gamelist {}
namespace eval ::windows::eco {}
namespace eval ::notify {}
namespace eval ::file {}
proc ::file::BaseName {slot} { return "Base_$slot" }
proc ::windows::gamelist::AweSearch {base filter txt} {
    lappend ::aweCalls [list $base $filter $txt]
}
proc ::notify::filter {base filter} {}
set ::listOpened {}
proc ::windows::gamelist::Open {{base ""} {filter ""}} { lappend ::listOpened [list $base $filter] }
proc ::windows::eco::Refresh {code} { incr ::ecoOpened; set ::ecoCode $code }

set ::stubNumGames 120
proc sc_base {sub args} {
    switch -- $sub {
        list     { return {1 9} }
        filename { return [expr {[lindex $args 0] == 1 ? "/bases/open_base.si5" : "[clipbase]"}] }
        numGames { return $::stubNumGames }
    }
    return ""
}
proc sc_eco {sub prefix mode} {
    if {$prefix eq "B9"} {
        return "B90 \[Sicilian: Najdorf\]\nB90a \[Sicilian: Najdorf, Adams\]\nB96 \[Sicilian: Najdorf, 6.Bg5\]"
    }
    return ""
}
proc sc_name {sub args} {
    if {$sub eq "plist"} {
        set idx [lsearch -exact $args "-sort"]
        set ::lastPlistSort [expr {$idx >= 0 ? [lindex $args [expr {$idx + 1}]] : ""}]
        return [list \
            [list 312 "2010" "2026" 2882 "Carlsen, Magnus"] \
            [list 95  "1992" "2024" 2795 "Caruana, Fabiano"]]
    }
    return {}
}

::quickfind::invalidateIndex
set dbItems [::quickfind::collectDatabases]
checkEq "databases: 2 open slots + 1 non-open recent + 1 non-folder bookmark" \
    [llength $dbItems] 4
checkEq "open slot 1 has Ctrl+1 shortcut" \
    [dict get [lindex $dbItems 0] shortcut] "Ctrl+1"

set chessItems [::quickfind::collectChessSync "Najdorf"]
checkEq "AweSearch NOT invoked during typing preview" [llength $::aweCalls] 0
check "chess sync includes direct search action + cached ECO openings" \
    [expr {[llength $chessItems] == 3}] "got [llength $chessItems]"
checkEq "direct game search command is proper list" \
    [dict get [lindex $chessItems 0] command] [list ::quickfind::filterByAwe "Najdorf"]

# Activating filterByAwe on non-empty DB vs empty DB.
uplevel #0 [dict get [lindex $chessItems 1] command]
checkEq "activating ECO filters current DB via AweSearch" \
    $::aweCalls [list [list 1 dbfilter B90]]
checkEq "the Game List opens on the filter that was searched" \
    $::listOpened [list [list 1 dbfilter]]
set ::windows::gamelist::wins {.glistWin1}
set ::gamelistBase(.glistWin1) 1
set ::gamelistFilter(.glistWin1) dbfilter
set ::shownWin ""
namespace eval ::win {}
proc ::win::makeVisible {w} { set ::shownWin $w }
::quickfind::filterByAwe "B96"
checkEq "a list already on that filter is shown" $::shownWin .glistWin1
checkEq "and no second list is opened" [llength $::listOpened] 1
set ::stubNumGames 0
::quickfind::filterByAwe "B90"
checkEq "activating ECO on empty DB opens ECO Browser instead" $::ecoOpened 1
checkEq "on the chosen code" $::ecoCode B90
set ::stubNumGames 120

set playerItems [::quickfind::collectPlayers "Car"]
checkEq "sc_name plist uses lowercase 'games' sort" $::lastPlistSort "games"
checkEq "collectPlayers returns 2 player items" [llength $playerItems] 2
checkEq "player command targets ::pinfo::playerInfo" \
    [dict get [lindex $playerItems 0] command] [list ::pinfo::playerInfo "Carlsen, Magnus"]
checkEq "1-char player query skipped" [llength [::quickfind::collectPlayers "C"]] 0

set playItems [::quickfind::collectPlay]
set playTitles [lmap it $playItems {dict get $it title}]
check "UCI engine included in play items" [expr {"Stockfish 18" in $playTitles}]
check "non-UCI engine excluded from play items" [expr {"Legacy XBoard" ni $playTitles}]
checkEq "eng: lists engines only" \
    [lmap it [dict get [::quickfind::rankAndSlice $playItems "eng:"] shown] {dict get $it title}] \
    {{Stockfish 18}}
check "Woodpecker included in play items" [expr {"Woodpecker Method" in $playTitles}]

set helpItems [::quickfind::collectHelp]
checkEq "help items are the 2 help topics" [llength $helpItems] 2
set ::helpTitle(D,Contents) "Hilfe Inhalt"
set ::helpTitle(F,Contents) "Sommaire"
set savedLang [expr {[info exists ::language] ? $::language : ""}]
set ::language D
set helpItems [::quickfind::collectHelp]
checkEq "translated pages add no second item" [llength $helpItems] 2
checkEq "a topic is titled in the current language" \
    [lmap it $helpItems {dict get $it title}] \
    {{Hilfe Inhalt} {Chess Query Language (CQL)}}
checkEq "and opens by its plain name" \
    [dict get [lindex $helpItems 0] command] {::helpWindow Contents}
if {$savedLang eq ""} { unset ::language } else { set ::language $savedLang }

puts "\n== Preferences pages and settings =="
namespace eval ::preferences {}
checkEq "without the preferences module only the window is offered" \
    [llength [::quickfind::collectPreferences]] 1
proc ::preferences::settings {} {
    return {OptionsMoves {entry} {OptionsNag {annotate} {OptionsHigh OptionsWidth} {thickness}}}
}
array set ::tr {OptionsMoves Moves OptionsNag "Show annotation symbols"
    OptionsHigh "Highlight last move:" OptionsWidth Width}
set prefItems [::quickfind::collectPreferences]
checkEq "the window, a page and its settings" [lmap it $prefItems {dict get $it title}] \
    {Preferences Moves {Show annotation symbols} {Highlight last move: Width}}
checkEq "a setting says which page it is on" \
    [dict get [lindex $prefItems 2] subtitle] "Preferences > Moves"
checkEq "and opens that page at itself" [dict get [lindex $prefItems 3] command] \
    {::preferences::Show OptionsMoves OptionsWidth}
set r [::quickfind::rankAndSlice $prefItems "annotate"]
checkEq "a setting is found by its extra words" \
    [lmap it [dict get $r shown] {dict get $it title}] {{Show annotation symbols}}
checkEq "pref: searches preferences only" \
    [dict get [::quickfind::parseQuery "pref: width"] category] pref

# Startup order contract in start.tcl.
set fh [open [file join $root tcl start.tcl] r]
set startSrc [read $fh]
close $fh
set coreAt [string first "tools/quickfind_core.tcl" $startSrc]
set uiAt   [string first "tools/quickfind_ui.tcl"   $startSrc]
set endAt  [string first "\nend.tcl\n"              $startSrc]
check "quickfind_core.tcl is sourced before quickfind_ui.tcl" \
    [expr {$coreAt > 0 && $uiAt > $coreAt}]
check "quickfind_ui.tcl is sourced before end.tcl" \
    [expr {$uiAt > 0 && $endAt > $uiAt}]

file delete -force -- $tmpDir

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
