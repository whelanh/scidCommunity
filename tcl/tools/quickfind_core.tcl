### quickfind_core.tcl: Quick Find parser, scorer, ranker, state, and providers.
### Part of scidCommunity.
### SPDX-License-Identifier: GPL-2.0-or-later
###
### Pure Tcl so it can be sourced and exercised under bare tclsh without Tk or
### C++ sc_* commands present.

namespace eval ::quickfind {
    variable compactLimit 10
    variable compactPerCategoryCap 4
    variable historyLimit 12
    variable frecencyMaxEntries 200
    variable playerFetchLimit 8
    variable pageRows 5
    variable suggestedLimit 6

    variable categories {cmd win db chess play pref help}

    variable history {}
    variable frecency [dict create]
    variable stateLoaded 0

    variable ecoCache {}
    variable ecoCacheLoaded 0
}

# Falls back to $fallback when the translation table has not loaded $tag yet
# (bare tclsh harnesses, or an untranslated key).
proc ::quickfind::trOr {tag fallback args} {
    set text ""
    if {[info exists ::tr($tag)] && $::tr($tag) ne ""} {
        set text $::tr($tag)
    } elseif {[llength [info commands ::tr]]} {
        if {![catch {::tr $tag} candidate] && $candidate ne "" && $candidate ne $tag} {
            set text $candidate
        }
    }
    if {$text eq ""} {
        set text $fallback
    }
    if {[llength $args] > 0} {
        if {[catch {format $text {*}$args} formatted]} {
            return $text
        }
        return $formatted
    }
    return $text
}

proc ::quickfind::categoryLabel {cat} {
    switch -- $cat {
        all   { return [trOr QuickFindCatAll "All"] }
        cmd   { return [trOr QuickFindCatCmd "Commands"] }
        win   { return [trOr QuickFindCatWin "Windows"] }
        db    { return [trOr QuickFindCatDb "Databases"] }
        chess { return [trOr QuickFindCatChess "Games & ECO"] }
        play  { return [trOr QuickFindCatPlay "Play & Engines"] }
        pref  { return [trOr QuickFindCatPref "Preferences"] }
        help  { return [trOr QuickFindCatHelp "Help"] }
        default { return $cat }
    }
}

proc ::quickfind::categoryTitle {cat} {
    switch -- $cat {
        cmd   { return [trOr QuickFindSecCmd "Commands & Menus"] }
        win   { return [trOr QuickFindSecWin "Windows & Panes"] }
        db    { return [trOr QuickFindSecDb "Databases, Files & Bookmarks"] }
        chess { return [trOr QuickFindSecChess "Games, Players & Openings (ECO)"] }
        play  { return [trOr QuickFindSecPlay "Engines, Play & Training"] }
        pref  { return [trOr QuickFindSecPref "Preferences"] }
        help  { return [trOr QuickFindSecHelp "Help"] }
        default { return $cat }
    }
}

proc ::quickfind::prefixSpecs {} {
    return [list \
        [dict create prefix ">"       label [trOr QuickFindPrefixCmd "> Commands"]      category cmd   subtype ""] \
        [dict create prefix "win:"    label [trOr QuickFindPrefixWin "win: Windows"]    category win   subtype ""] \
        [dict create prefix "db:"     label [trOr QuickFindPrefixDb "db: Databases"]    category db    subtype ""] \
        [dict create prefix "eco:"    label [trOr QuickFindPrefixEco "eco: Openings"]   category chess subtype eco] \
        [dict create prefix "player:" label [trOr QuickFindPrefixPlayer "player: Players"] category chess subtype player] \
        [dict create prefix "game:"   label [trOr QuickFindPrefixGame "game: Games"]    category chess subtype game] \
        [dict create prefix "eng:"    label [trOr QuickFindPrefixEng "eng: Engines"]    category play  subtype engine] \
        [dict create prefix "pref:"   label [trOr QuickFindPrefixPref "pref: Preferences"] category pref subtype ""] \
        [dict create prefix "?"       label [trOr QuickFindPrefixHelp "? Help"]         category help  subtype ""]]
}

proc ::quickfind::invalidateIndex {} {
    variable ecoCache
    variable ecoCacheLoaded
    set ecoCache {}
    set ecoCacheLoaded 0
}

# Tokenizes via regexp rather than Tcl list splitting so unbalanced braces,
# brackets, or quotes in user input never raise a list parse error.
proc ::quickfind::parseQuery {raw} {
    set trimmed [string trim $raw]
    set prefix ""
    set category ""
    set subtype ""
    set rest $trimmed

    if {[string index $trimmed 0] eq ">"} {
        set prefix ">"
        set category "cmd"
        set rest [string trim [string range $trimmed 1 end]]
    } elseif {[string index $trimmed 0] eq "?"} {
        set prefix "?"
        set category "help"
        set rest [string trim [string range $trimmed 1 end]]
    } elseif {[regexp -nocase {^(cmd|win|db|game|player|eco|eng|play|pref|help):(.*)$} $trimmed -> p tail]} {
        set pLow [string tolower $p]
        set prefix "${pLow}:"
        set rest [string trim $tail]
        switch -- $pLow {
            cmd    { set category "cmd" }
            win    { set category "win" }
            db     { set category "db" }
            game   { set category "chess"; set subtype "game" }
            player { set category "chess"; set subtype "player" }
            eco    { set category "chess"; set subtype "eco" }
            eng    { set category "play"; set subtype "engine" }
            play   { set category "play" }
            pref   { set category "pref" }
            help   { set category "help" }
        }
    }

    set tokens {}
    foreach tok [regexp -all -inline {\S+} [string tolower $rest]] {
        lappend tokens $tok
    }

    return [dict create \
        prefix   $prefix \
        category $category \
        subtype  $subtype \
        query    $rest \
        tokens   $tokens]
}

proc ::quickfind::wordStarts_ {lowerText} {
    set starts {}
    foreach pair [regexp -all -inline -indices {[[:alnum:]]+} $lowerText] {
        lappend starts [lindex $pair 0]
    }
    return $starts
}

proc ::quickfind::matchInitials_ {token wordStarts lowerText} {
    set tlen [string length $token]
    if {$tlen < 2 || [llength $wordStarts] < $tlen} {
        return [list 0 0 {}]
    }
    set nWords [llength $wordStarts]
    # Try contiguous word runs first so "ob" prefers adjacent words over
    # scattered initials.
    for {set startIdx 0} {$startIdx <= $nWords - $tlen} {incr startIdx} {
        set ok 1
        set spans {}
        for {set j 0} {$j < $tlen} {incr j} {
            set wpos [lindex $wordStarts [expr {$startIdx + $j}]]
            if {[string index $lowerText $wpos] ne [string index $token $j]} {
                set ok 0
                break
            }
            lappend spans [list $wpos [expr {$wpos + 1}]]
        }
        if {$ok} {
            return [list 1 [expr {$startIdx == 0 ? 2 : 1}] $spans]
        }
    }
    # Greedy ordered initials across non-adjacent words.
    set ti 0
    set spans {}
    foreach wpos $wordStarts {
        if {[string index $lowerText $wpos] eq [string index $token $ti]} {
            lappend spans [list $wpos [expr {$wpos + 1}]]
            incr ti
            if {$ti == $tlen} {
                return [list 1 0 $spans]
            }
        }
    }
    return [list 0 0 {}]
}

proc ::quickfind::mergeSpans_ {spans} {
    if {[llength $spans] <= 1} {
        return $spans
    }
    set sorted [lsort -command {apply {{a b} {
        set c [expr {[lindex $a 0] - [lindex $b 0]}]
        if {$c != 0} { return $c }
        return [expr {[lindex $a 1] - [lindex $b 1]}]
    }}} $spans]
    set merged {}
    lassign [lindex $sorted 0] curS curE
    foreach sp [lrange $sorted 1 end] {
        lassign $sp s e
        if {$s <= $curE} {
            if {$e > $curE} { set curE $e }
        } else {
            lappend merged [list $curS $curE]
            set curS $s
            set curE $e
        }
    }
    lappend merged [list $curS $curE]
    return $merged
}

proc ::quickfind::frecencyBonus_ {id frecencyDict} {
    if {$id eq "" || ![dict exists $frecencyDict $id]} {
        return 0
    }
    set uses [dict get $frecencyDict $id]
    if {![string is integer -strict $uses] || $uses <= 0} {
        return 0
    }
    set bonus [expr {$uses * 45}]
    if {$bonus > 450} { set bonus 450 }
    return $bonus
}

# Scores an item across title, subtitle, keywords, and shortcut. Every token
# must match at least one field. Spans are half-open [start, end) character
# offsets in title for UI highlighting.
proc ::quickfind::scoreItem {item tokens frecencyDict} {
    set id       [expr {[dict exists $item id]       ? [dict get $item id]       : ""}]
    set title    [expr {[dict exists $item title]    ? [dict get $item title]    : ""}]
    set subtitle [expr {[dict exists $item subtitle] ? [dict get $item subtitle] : ""}]
    set keywords [expr {[dict exists $item keywords] ? [dict get $item keywords] : ""}]
    set shortcut [expr {[dict exists $item shortcut] ? [dict get $item shortcut] : ""}]
    set disabled [expr {[dict exists $item disabled] ? [dict get $item disabled] : ""}]

    set frecBonus [frecencyBonus_ $id $frecencyDict]
    set disPenalty [expr {$disabled ne "" ? 35 : 0}]

    if {[llength $tokens] == 0} {
        set base [expr {200 + $frecBonus - $disPenalty}]
        return [dict create matched 1 score $base spans {}]
    }

    set titleLow [string tolower $title]
    set subLow   [string tolower $subtitle]
    set kwLow    [string tolower $keywords]
    set scLow    [string tolower $shortcut]
    set scNorm   [string map {"control-" "ctrl+"} $scLow]
    set titleLen [string length $titleLow]
    set wordStarts [wordStarts_ $titleLow]

    set rawSpans {}
    set allInTitle 1
    set allWordBoundary 1
    set anyTitleWord0 0
    set anyInitials 0
    set bestInitialsKind 0
    set anyTitleSubstr 0
    set earliestPos $titleLen
    set matchedShortcut 0
    set exactShortcut 0
    set matchedSubtitle 0

    foreach tok $tokens {
        set tokLen [string length $tok]
        set tokNorm [string map {"control-" "ctrl+"} $tok]

        # Check word-boundary prefix in title first.
        set wbHit -1
        foreach wpos $wordStarts {
            if {[string equal -length $tokLen $tok [string range $titleLow $wpos end]]} {
                set wbHit $wpos
                break
            }
        }
        if {$wbHit >= 0} {
            lappend rawSpans [list $wbHit [expr {$wbHit + $tokLen}]]
            if {$wbHit == 0} { set anyTitleWord0 1 }
            if {$wbHit < $earliestPos} { set earliestPos $wbHit }
            continue
        }

        set allWordBoundary 0

        # Check acronym / initials in title before general substring so short
        # abbreviations ("pve", "qf") score at the initials tier.
        lassign [matchInitials_ $tok $wordStarts $titleLow] initOk initKind initSpans
        set subPos [string first $tok $titleLow]

        if {$initOk && ($subPos < 0 || $initKind >= 1)} {
            set anyInitials 1
            if {$initKind > $bestInitialsKind} { set bestInitialsKind $initKind }
            lappend rawSpans {*}$initSpans
            set firstInit [lindex $initSpans 0 0]
            if {$firstInit < $earliestPos} { set earliestPos $firstInit }
            continue
        }

        if {$subPos >= 0} {
            set anyTitleSubstr 1
            lappend rawSpans [list $subPos [expr {$subPos + $tokLen}]]
            if {$subPos < $earliestPos} { set earliestPos $subPos }
            continue
        }

        if {$initOk} {
            set anyInitials 1
            lappend rawSpans {*}$initSpans
            continue
        }

        set allInTitle 0

        if {$scLow ne "" && ([string first $tok $scLow] >= 0 || [string first $tokNorm $scNorm] >= 0)} {
            set matchedShortcut 1
            if {$tok eq $scLow || $tokNorm eq $scNorm} { set exactShortcut 1 }
            continue
        }
        if {$subLow ne "" && [string first $tok $subLow] >= 0} {
            set matchedSubtitle 1
            continue
        }
        if {$kwLow ne "" && [string first $tok $kwLow] >= 0} {
            continue
        }

        return [dict create matched 0 score 0 spans {}]
    }

    set joined [join $tokens " "]
    set joinedLen [string length $joined]
    set brevity [expr {$titleLen < 180 ? (180 - $titleLen) : 0}]

    if {$titleLow eq $joined} {
        set tierScore 10000
        set rawSpans [list [list 0 $titleLen]]
    } elseif {[string equal -length $joinedLen $joined $titleLow]} {
        set tierScore [expr {8000 + $brevity}]
        set rawSpans [list [list 0 $joinedLen]]
    } elseif {$allInTitle && $allWordBoundary && !$anyInitials && !$anyTitleSubstr} {
        set tierScore [expr {6000 + ($anyTitleWord0 ? 250 : 0) + $brevity}]
    } elseif {$allInTitle && $anyInitials && !$anyTitleSubstr} {
        set tierScore [expr {4500 + $bestInitialsKind * 120 + ($brevity / 2)}]
    } elseif {$allInTitle} {
        set posBonus [expr {$earliestPos < 100 ? (100 - $earliestPos) : 0}]
        set tierScore [expr {3000 + $posBonus + ($brevity / 3)}]
    } elseif {[llength $rawSpans] > 0} {
        # Multi-token match split across title and secondary fields.
        set tierScore [expr {2100 + ($anyTitleWord0 ? 150 : 0)}]
    } elseif {$exactShortcut} {
        set tierScore 1600
    } elseif {$matchedShortcut} {
        set tierScore 1400
    } elseif {$matchedSubtitle} {
        set tierScore 1200
    } else {
        set tierScore 1000
    }

    set finalScore [expr {$tierScore + $frecBonus - $disPenalty}]
    return [dict create \
        matched 1 \
        score   $finalScore \
        spans   [mergeSpans_ $rawSpans]]
}

proc ::quickfind::catOrder_ {cat} {
    variable categories
    set idx [lsearch -exact $categories $cat]
    return [expr {$idx >= 0 ? $idx : 99}]
}

proc ::quickfind::compareScoredItems_ {a b} {
    set sa [dict get $a score]
    set sb [dict get $b score]
    if {$sa != $sb} {
        return [expr {$sb > $sa ? 1 : -1}]
    }
    set ca [catOrder_ [dict get $a category]]
    set cb [catOrder_ [dict get $b category]]
    if {$ca != $cb} {
        return [expr {$ca - $cb}]
    }
    set cmp [string compare -nocase [dict get $a title] [dict get $b title]]
    if {$cmp != 0} {
        return $cmp
    }
    set ida [expr {[dict exists $a id] ? [dict get $a id] : ""}]
    set idb [expr {[dict exists $b id] ? [dict get $b id] : ""}]
    return [string compare $ida $idb]
}

# Ranks matching items, enforces per-category anti-flooding in compact mode so
# one large category cannot monopolize all $limit slots when other categories
# also match, and orders groups so the top-ranked item's category is first.
proc ::quickfind::rankAndSlice {items rawQuery {opts {}}} {
    variable compactLimit
    variable compactPerCategoryCap
    variable categories
    variable frecency

    set optCat   [expr {[dict exists $opts category] ? [dict get $opts category] : "all"}]
    if {$optCat eq ""} { set optCat "all" }
    set expanded [expr {[dict exists $opts expanded] && [dict get $opts expanded] ? 1 : 0}]
    set limit    [expr {[dict exists $opts limit]    ? [dict get $opts limit]    : $compactLimit}]
    if {![string is integer -strict $limit] || $limit < 1} {
        set limit $compactLimit
    }
    set frecDict [expr {[dict exists $opts frecency] ? [dict get $opts frecency] : $frecency}]

    set parsed [parseQuery $rawQuery]
    set pCat   [dict get $parsed category]
    set pSub   [dict get $parsed subtype]
    set tokens [dict get $parsed tokens]

    set catCounts [dict create all 0]
    foreach c $categories {
        dict set catCounts $c 0
    }

    set prefixMatched {}
    foreach item $items {
        set icat [expr {[dict exists $item category] ? [dict get $item category] : "cmd"}]
        set isub [expr {[dict exists $item subtype]  ? [dict get $item subtype]  : ""}]
        if {$pCat ne "" && $icat ne $pCat} { continue }
        if {$pSub ne "" && $isub ne $pSub} { continue }

        set res [scoreItem $item $tokens $frecDict]
        if {![dict get $res matched]} { continue }

        dict incr catCounts all 1
        if {[dict exists $catCounts $icat]} {
            dict incr catCounts $icat 1
        } else {
            dict set catCounts $icat 1
        }

        dict set item score [dict get $res score]
        dict set item spans [dict get $res spans]
        lappend prefixMatched $item
    }

    if {$optCat ne "all"} {
        set filtered {}
        foreach item $prefixMatched {
            if {[dict get $item category] eq $optCat} {
                lappend filtered $item
            }
        }
    } else {
        set filtered $prefixMatched
    }

    set sorted [lsort -command ::quickfind::compareScoredItems_ $filtered]
    set total [llength $sorted]

    if {$total == 0} {
        return [dict create \
            total     0 \
            shown     {} \
            groups    {} \
            hasMore   0 \
            moreCount 0 \
            catCounts $catCounts]
    }

    if {$expanded || $total <= $limit} {
        set picked $sorted
    } else {
        set picked {}
        array set perCat {}
        array set tookIdx {}
        set nSorted [llength $sorted]
        for {set i 0} {$i < $nSorted && [llength $picked] < $limit} {incr i} {
            set it [lindex $sorted $i]
            set c [dict get $it category]
            set cur [expr {[info exists perCat($c)] ? $perCat($c) : 0}]
            if {$cur < $compactPerCategoryCap} {
                set perCat($c) [expr {$cur + 1}]
                set tookIdx($i) 1
                lappend picked $it
            }
        }
        if {[llength $picked] < $limit} {
            for {set i 0} {$i < $nSorted && [llength $picked] < $limit} {incr i} {
                if {![info exists tookIdx($i)]} {
                    lappend picked [lindex $sorted $i]
                }
            }
            set picked [lsort -command ::quickfind::compareScoredItems_ $picked]
        }
    }

    # Group shown items by category, placing the #1 highest-scored item's
    # category first so index 0 in the flat visual order is always the top hit.
    set topCat [dict get [lindex $picked 0] category]
    array set byCat {}
    set seenExtraCats {}
    foreach it $picked {
        set c [dict get $it category]
        lappend byCat($c) $it
        if {$c ni $categories && $c ni $seenExtraCats} {
            lappend seenExtraCats $c
        }
    }

    set orderedCats [list $topCat]
    foreach c [concat $categories $seenExtraCats] {
        if {$c ne $topCat && [info exists byCat($c)]} {
            lappend orderedCats $c
        }
    }

    set groups {}
    set shown {}
    foreach c $orderedCats {
        if {![info exists byCat($c)]} { continue }
        lappend groups [list $c $byCat($c)]
        lappend shown {*}$byCat($c)
    }

    set shownCount [llength $shown]
    set moreCount [expr {!$expanded && $total > $shownCount ? ($total - $shownCount) : 0}]
    set hasMore [expr {$moreCount > 0 ? 1 : 0}]

    return [dict create \
        total     $total \
        shown     $shown \
        groups    $groups \
        hasMore   $hasMore \
        moreCount $moreCount \
        catCounts $catCounts]
}

proc ::quickfind::moveSelection {count current key viewMode cols} {
    variable pageRows
    if {![string is integer -strict $count] || $count <= 0} {
        return -1
    }
    set isGrid [expr {$viewMode eq "grid" && [string is integer -strict $cols] && $cols >= 2}]
    if {!$isGrid} {
        set cols 1
    }
    if {![string is integer -strict $current] || $current < 0} {
        if {$key eq "End"} {
            return [expr {$count - 1}]
        }
        return 0
    }
    if {$current >= $count} {
        set current [expr {$count - 1}]
    }

    switch -- $key {
        Home {
            set next 0
        }
        End {
            set next [expr {$count - 1}]
        }
        Prior {
            set next [expr {$current - ($pageRows * $cols)}]
        }
        Next {
            set next [expr {$current + ($pageRows * $cols)}]
        }
        Up {
            set step [expr {$isGrid ? $cols : 1}]
            set next [expr {$current - $step}]
        }
        Down {
            set step [expr {$isGrid ? $cols : 1}]
            set next [expr {$current + $step}]
        }
        Left {
            set next [expr {$isGrid ? ($current - 1) : $current}]
        }
        Right {
            set next [expr {$isGrid ? ($current + 1) : $current}]
        }
        default {
            set next $current
        }
    }

    if {$next < 0} { set next 0 }
    if {$next >= $count} { set next [expr {$count - 1}] }
    return $next
}

proc ::quickfind::stateFile {} {
    if {[llength [info commands ::scidConfigFile]]} {
        if {![catch {::scidConfigFile quickfind} path] && $path ne ""} {
            return $path
        }
    }
    if {[info exists ::scidConfigDir] && $::scidConfigDir ne ""} {
        return [file nativename [file join $::scidConfigDir "quickfind.dat"]]
    }
    return ""
}

# Parses persisted history and frecency strictly as Tcl lists without eval or
# source so malformed or untrusted file content can never execute code.
proc ::quickfind::loadState {{path ""}} {
    variable history
    variable frecency
    variable historyLimit
    variable frecencyMaxEntries
    variable stateLoaded

    if {$path eq ""} {
        set path [stateFile]
    }
    set stateLoaded 1
    if {$path eq "" || ![file readable $path]} {
        return 0
    }
    if {[catch {
        set fh [open $path r]
        fconfigure $fh -encoding utf-8
        set raw [read $fh]
        close $fh
    }]} {
        return 0
    }

    set bodyLines {}
    foreach line [split $raw "\n"] {
        set trimmed [string trimleft $line]
        if {$trimmed eq "" || [string index $trimmed 0] eq "#"} {
            continue
        }
        lappend bodyLines $line
    }
    set body [join $bodyLines "\n"]
    if {![string is list $body]} {
        return 0
    }
    if {[catch {llength $body} len] || ($len % 2) != 0} {
        return 0
    }

    set newHist {}
    set newFrec [dict create]

    foreach {k v} $body {
        if {$k eq "history" && [string is list $v]} {
            foreach q $v {
                set qt [string trim $q]
                if {$qt ne "" && $qt ni $newHist} {
                    lappend newHist $qt
                    if {[llength $newHist] >= $historyLimit} { break }
                }
            }
        } elseif {$k eq "frecency" && [string is list $v] && ([llength $v] % 2) == 0} {
            set pairs {}
            foreach {id cnt} $v {
                if {$id ne "" && [string is integer -strict $cnt] && $cnt > 0} {
                    lappend pairs [list $id $cnt]
                }
            }
            if {[llength $pairs] > $frecencyMaxEntries} {
                set pairs [lrange [lsort -integer -decreasing -index 1 $pairs] 0 [expr {$frecencyMaxEntries - 1}]]
            }
            foreach pair $pairs {
                lassign $pair id cnt
                dict set newFrec $id $cnt
            }
        }
    }

    set history $newHist
    set frecency $newFrec
    return 1
}

proc ::quickfind::saveState {{path ""}} {
    variable history
    variable frecency

    if {$path eq ""} {
        set path [stateFile]
    }
    if {$path eq ""} {
        return 0
    }
    set dir [file dirname $path]
    if {![file isdirectory $dir]} {
        if {[catch {file mkdir $dir}]} { return 0 }
    }

    set tmp "${path}.tmp[pid]"
    if {[catch {
        set fh [open $tmp w]
        fconfigure $fh -encoding utf-8 -translation lf
        puts $fh "# scidCommunity Quick Find state (list data, not evaluated)"
        puts $fh [list history $history frecency $frecency]
        close $fh
        file rename -force -- $tmp $path
    }]} {
        catch {close $fh}
        catch {file delete -force -- $tmp}
        return 0
    }
    return 1
}

proc ::quickfind::ensureStateLoaded {} {
    variable stateLoaded
    if {!$stateLoaded} {
        loadState
    }
}

proc ::quickfind::recordHistory {query} {
    variable history
    variable historyLimit
    ensureStateLoaded

    set q [string trim $query]
    if {$q eq ""} {
        return $history
    }
    set next [list $q]
    foreach item $history {
        if {$item ne $q} {
            lappend next $item
            if {[llength $next] >= $historyLimit} { break }
        }
    }
    set history $next
    saveState
    return $history
}

proc ::quickfind::clearHistory {} {
    variable history
    ensureStateLoaded
    set history {}
    saveState
    return $history
}

proc ::quickfind::recordUse {itemId} {
    variable frecency
    variable frecencyMaxEntries
    ensureStateLoaded

    if {$itemId eq ""} {
        return 0
    }
    set cur [expr {[dict exists $frecency $itemId] ? [dict get $frecency $itemId] : 0}]
    incr cur
    dict set frecency $itemId $cur

    if {[dict size $frecency] > $frecencyMaxEntries} {
        set pairs {}
        dict for {k v} $frecency {
            lappend pairs [list $k $v]
        }
        set pairs [lrange [lsort -integer -decreasing -index 1 $pairs] 0 [expr {$frecencyMaxEntries - 1}]]
        set pruned [dict create]
        foreach pair $pairs {
            lassign $pair k v
            dict set pruned $k $v
        }
        set frecency $pruned
    }
    saveState
    return $cur
}

# Runs a menu entry unless it is disabled now. path lists the cascade entries
# leading to it as {menu index} pairs: disabling a cascade leaves the entries
# under it enabled, and the menu itself would not let the user reach them.
proc ::quickfind::invokeMenuEntry {m idx {path {}}} {
    if {![llength [info commands winfo]] || ![winfo exists $m]} {
        return 0
    }
    foreach step $path {
        lassign $step pm pidx
        catch { ::updateMenuStates $pm }
        if {![catch {$pm entrycget $pidx -state} st] && $st eq "disabled"} {
            return 0
        }
    }
    catch { ::updateMenuStates $m }
    if {![catch {$m entrycget $idx -state} st] && $st eq "disabled"} {
        return 0
    }
    $m invoke $idx
    return 1
}

proc ::quickfind::disabledMenuReason_ {m tag} {
    if {[info exists ::playMode] && [string match ".menu.play*" $m]} {
        return [trOr QuickFindReasonPlayMode "Play mode"]
    }
    if {$tag eq "WindowsWebStop"} {
        return [trOr QuickFindReasonNotRunning "Not running"]
    }
    set isClip [expr {[info exists ::curr_db] && [info exists ::clipbase_db] && $::curr_db == $::clipbase_db}]
    if {$isClip && $tag in {FileClose LoadatStartup}} {
        return [trOr QuickFindReasonClipbase "Clipbase"]
    }
    set isRO 0
    if {[info exists ::curr_db] && [llength [info commands sc_base]]} {
        catch { set isRO [sc_base isReadOnly $::curr_db] }
    }
    if {$isRO && ([string match ".menu.db*" $m] ||
                  [string match "FileMaint*" $tag] ||
                  $tag in {GameReplace GameDelete Cleaner StripTags AddEloRatings})} {
        return [trOr QuickFindReasonReadOnly "Read-only"]
    }
    set gnum -1
    if {[llength [info commands sc_game]]} {
        catch { set gnum [sc_game number] }
    }
    if {$gnum == 0 && $tag in {GameReload GameReplace GameDelete FileBookmarksAdd FileBookmarksFile}} {
        return [trOr QuickFindReasonNoGame "No game loaded"]
    }
    set ng -1
    if {[info exists ::curr_db] && [llength [info commands sc_base]]} {
        catch { set ng [sc_base numGames $::curr_db] }
    }
    if {$ng == 0 && ([string match ".menu.game*" $m] || $tag in {CopyAllGames ToolsExpFilter})} {
        return [trOr QuickFindReasonEmptyDb "Empty database"]
    }
    return [trOr QuickFindReasonUnavailable "Unavailable"]
}

proc ::quickfind::menuEntryHelp_ {m idx endIdx tagOutVar} {
    upvar 1 $tagOutVar tag
    set tag ""
    if {[info exists ::MenuLabels($m,$idx)]} {
        set tag $::MenuLabels($m,$idx)
    } elseif {$idx == $endIdx && [info exists ::MenuLabels($m,end)]} {
        set tag $::MenuLabels($m,end)
    }
    set lang [expr {[info exists ::language] ? $::language : "E"}]
    if {$tag ne ""} {
        if {[info exists ::helpMessage($lang,$tag)]} {
            return [string trim $::helpMessage($lang,$tag)]
        }
        if {[info exists ::helpMessage(E,$tag)]} {
            return [string trim $::helpMessage(E,$tag)]
        }
    }
    if {[info exists ::helpMessage($m,$idx)]} {
        set hm $::helpMessage($m,$idx)
        if {[info exists ::helpMessage($lang,$hm)]} {
            return [string trim $::helpMessage($lang,$hm)]
        }
        if {[info exists ::helpMessage(E,$hm)]} {
            return [string trim $::helpMessage(E,$hm)]
        }
        return [string trim $hm]
    }
    return ""
}

# Appends an item to outVar for every entry of menu m and its submenus. path is
# as in invokeMenuEntry; parentDisabled is the reason a cascade above is
# disabled, or "".
proc ::quickfind::walkMenu_ {m crumbs outVar {path {}} {parentDisabled ""}} {
    upvar 1 $outVar out
    if {![winfo exists $m] || $m eq ".menu.options.language"} {
        return
    }
    catch { ::updateMenuStates $m }
    if {[catch {$m index end} endIdx] || $endIdx eq "none"} {
        return
    }
    set hasDock [expr {[llength [info commands ::win::hasDockEntry]] && [::win::hasDockEntry $m]}]

    for {set i 0} {$i <= $endIdx} {incr i} {
        if {$hasDock && $i == 0} { continue }
        if {[catch {$m type $i} type]} { continue }
        if {$type eq "separator" || $type eq "tearoff"} { continue }

        set label ""
        catch { set label [string trim [$m entrycget $i -label]] }
        if {$label eq ""} { continue }

        if {$type eq "cascade"} {
            set sub ""
            catch { set sub [$m entrycget $i -menu] }
            if {$sub eq "" || $sub eq ".menu.options.language"} { continue }
            set subDisabled $parentDisabled
            if {$subDisabled eq "" && ![catch {$m entrycget $i -state} st] && $st eq "disabled"} {
                set tag ""
                menuEntryHelp_ $m $i $endIdx tag
                set subDisabled [disabledMenuReason_ $m $tag]
            }
            walkMenu_ $sub [concat $crumbs [list $label]] out \
                [concat $path [list [list $m $i]]] $subDisabled
            continue
        }

        set tag ""
        set helpTxt [menuEntryHelp_ $m $i $endIdx tag]
        # Skip Quick Find's own menu entry so invoking it inside itself does not
        # loop pointlessly.
        if {$tag eq "SearchQuickFind"} { continue }

        set acc ""
        catch { set acc [string trim [$m entrycget $i -accelerator]] }
        set st "normal"
        catch { set st [$m entrycget $i -state] }

        set disabledReason $parentDisabled
        if {$st eq "disabled"} {
            set disabledReason [disabledMenuReason_ $m $tag]
        }

        set isOpen 0
        if {$type eq "checkbutton"} {
            set varName ""
            if {![catch {$m entrycget $i -variable} varName] && $varName ne ""} {
                if {![string match "::*" $varName]} { set varName "::$varName" }
                if {[info exists $varName] && [string is true -strict [set $varName]]} {
                    set isOpen 1
                }
            }
        }

        set pathTrail [concat $crumbs [list $label]]
        set breadcrumb [join $pathTrail " > "]
        set itemId [expr {$tag ne "" ? "menu:$m:$tag" : "menu:$m:$label"}]

        lappend out [dict create \
            id       $itemId \
            category "cmd" \
            subtype  "" \
            title    $label \
            subtitle $breadcrumb \
            keywords [string trim "$breadcrumb $tag $helpTxt"] \
            shortcut $acc \
            command  [list ::quickfind::invokeMenuEntry $m $i $path] \
            disabled $disabledReason \
            open     $isOpen]
    }
}

proc ::quickfind::collectMenus {{rootMenu .menu}} {
    if {![llength [info commands winfo]] || ![winfo exists $rootMenu]} {
        return {}
    }
    set items {}
    walkMenu_ $rootMenu {} items
    return $items
}

proc ::quickfind::findLiveWindow {pattern} {
    if {![llength [info commands winfo]] || ![winfo exists .]} {
        return ""
    }
    set bare [string range $pattern 1 end]
    if {[string first "*" $pattern] < 0} {
        if {[winfo exists $pattern]} { return $pattern }
        if {[winfo exists ".fdock$bare"]} { return ".fdock$bare" }
        if {$pattern eq ".mergedWin" && [info exists ::merged::views]} {
            if {![catch {dict keys $::merged::views} mkeys]} {
                foreach mk $mkeys {
                    set vw [dict get $::merged::views $mk]
                    if {[winfo exists $vw]} { return $vw }
                }
            }
        }
        return ""
    }
    set candidates [winfo children .]
    if {[array exists ::docking::tbs]} {
        foreach nb [array names ::docking::tbs] {
            if {[winfo exists $nb]} {
                catch { lappend candidates {*}[$nb tabs] }
            }
        }
    }
    foreach cand $candidates {
        if {[string match $pattern $cand] || [string match ".fdock$bare" $cand]} {
            if {[winfo exists $cand]} { return $cand }
        }
    }
    return ""
}

proc ::quickfind::isWindowOpen_ {pattern stateVar} {
    set live [findLiveWindow $pattern]
    if {$live ne ""} {
        return 1
    }
    if {$stateVar ne "" && [info exists $stateVar]} {
        set val [set $stateVar]
        if {[string is true -strict $val] && $val != 0} {
            return 1
        }
    }
    return 0
}

proc ::quickfind::focusBoard_ {} {
    if {[llength [info commands ::win::makeVisible]] && [findLiveWindow .main] ne ""} {
        catch { ::win::makeVisible .main }
    }
    if {[llength [info commands winfo]] && [winfo exists .main.board]} {
        catch { focus .main.board }
    }
}

proc ::quickfind::openOrFocusWindow {pattern openCmd} {
    set live [findLiveWindow $pattern]
    if {$live ne ""} {
        if {[llength [info commands ::win::makeVisible]]} {
            catch { ::win::makeVisible $live }
        } elseif {[llength [info commands winfo]]} {
            catch {
                set top [winfo toplevel $live]
                wm deiconify $top
                raise $top
            }
        }
        if {$pattern eq ".main" && [llength [info commands winfo]] && [winfo exists .main.board]} {
            catch { focus .main.board }
        } elseif {[llength [info commands winfo]]} {
            catch { focus $live }
        }
        return 1
    }
    uplevel #0 $openCmd
    return 1
}

proc ::quickfind::collectWindows {} {
    set specs [list \
        [list "board"      ".main"            ""                              Board                      "Board"                  ""             [list ::quickfind::focusBoard_]                  "main chessboard"] \
        [list "gamelist"   ".glistWin*"       ""                              WindowsGList               "Game List"              "Ctrl+L"       [list ::windows::gamelist::Open]                 "games list filter"] \
        [list "merged"     ".mergedWin"       ""                              MergedListTitle            "Merged Game List"       "Ctrl+Shift+L" [list ::merged::Open]                            "merged multi database list"] \
        [list "switcher"   ".baseWin"         "::baseWin"                     WindowsSwitcher            "Database Switcher"      "Ctrl+D"       [list ::windows::switcher::Open]                 "bases switcher databases"] \
        [list "pgn"        ".pgnWin"          "::pgnWin"                      WindowsPGN                 "PGN Window"             "Ctrl+P"       [list ::pgn::OpenClose]                          "notation moves pgn"] \
        [list "comment"    ".commentWin"      "::windows::commenteditor::isOpen" WindowsComment          "Comment Editor"         "Ctrl+E"       [list ::makeCommentWin]                          "comments annotations nag"] \
        [list "tree"       ".treeWin*"        "::treeWin"                     WindowsTree                "Tree Window"            "Ctrl+T"       [list ::tree::make]                              "opening tree explorer"] \
        [list "book"       ".bookWin"         "::book::isOpen"                WindowsBook                "Book Window"            "F6"           [list ::book::open]                              "polyglot obr opening book"] \
        [list "engine"     ".engineWin*"      ""                              ToolsEngineWindow          "Engine Window"          "F2"           [list ::enginewin::Open]                         "uci analysis stockfish engine"] \
        [list "crosstab"   ".crosstableWin"   ""                              ToolsCross                 "Crosstable"             "Ctrl+Shift+X" [list ::crosstab::Open]                          "tournament standings crosstable"] \
        [list "eco"        ".ecograph"        "::windows::eco::isOpen"        WindowsECO                 "ECO Browser"            "Ctrl+Shift+E" [list ::windows::eco::OpenClose]                 "eco openings classification"] \
        [list "plist"      ".plist"           "::plistWin"                    WindowsPList               "Player Finder"          "Ctrl+Shift+P" [list ::plist::Open]                             "players search finder"] \
        [list "tourney"    ".tourney"         "::tourneyWin"                  WindowsTmt                 "Tournament Finder"      "Ctrl+Shift+T" [list ::tourney::Open]                           "tournaments events finder"] \
        [list "stats"      ".statsWin"        "::windows::stats::isOpen"      WindowsStats               "Statistics Window"      "Ctrl+I"       [list ::windows::stats::Open]                    "filter statistics"] \
        [list "tgraph"     ".tgraph"          ""                              WindowsGraph               "Analysis Graph"         ""             [list ::tools::graphs::time::Open]               "time evaluation score graph"] \
        [list "fgraph"     ".fgraph"          "::filterGraph"                 ToolsFilterGraph           "Rel. Filter Graph"      "Ctrl+Shift+G" [list ::tools::graphs::filter::Open]             "relative filter graph"] \
        [list "afgraph"    ".afgraph"         "::absfilterGraph"              ToolsAbsFilterGraph        "Abs. Filter Graph"      "Ctrl+Shift+J" [list ::tools::graphs::absfilter::Open]          "absolute filter graph"] \
        [list "rgraph"     ".rgraph"          ""                              ToolsRating                "Rating Graph"           ""             [list ::tools::graphs::rating::Refresh both]     "elo rating history graph"] \
        [list "tablebase"  ".tbWin"           "::tablebase::window::isOpen"   TablebaseWindow            "Tablebase Window"       "Ctrl+="       [list ::tablebase::window::Open]                 "endgame tablebase syzygy"] \
        [list "board3d"    ".game3dWin"       "::windows::game3d::isOpen"     Board3D                    "3D Board"               "F12"          [list ::windows::game3d::toggle]                 "3d chessboard"] \
        [list "present"    ".presentWin"      "::windows::present::isOpen"    WindowsPresentationBoard   "Presentation Board"     "Ctrl+Shift+W" [list ::windows::present::toggle]                "projector presentation board"] \
        [list "reviewprog" ".reviewProgress"  ""                              ReviewProgressTitle        "Review Progress"        ""             [list ::reviewprogress::ui::open]                "game review progress pane"]]

    set winLabel [trOr Windows "Windows"]
    set items {}
    foreach spec $specs {
        lassign $spec key pattern stateVar trTag fallback shortcut openCmd kw
        set title [string trimright [trOr $trTag $fallback] "."]
        set isOpen [isWindowOpen_ $pattern $stateVar]
        set sub [expr {$isOpen
            ? "$winLabel · [trOr QuickFindFocusWindow {Focus or show}]"
            : "$winLabel · [trOr QuickFindOpenWindow {Open window}]"}]
        lappend items [dict create \
            id       "win:$key" \
            category "win" \
            subtype  "" \
            title    $title \
            subtitle $sub \
            keywords "$kw $pattern" \
            shortcut $shortcut \
            command  [list ::quickfind::openOrFocusWindow $pattern $openCmd] \
            disabled "" \
            open     $isOpen]
    }
    return $items
}

proc ::quickfind::collectDatabases {} {
    set items {}
    array set openFiles {}

    if {[llength [info commands sc_base]] && ![catch {sc_base list} slots]} {
        foreach slot $slots {
            set isClip [expr {[info exists ::clipbase_db] && $slot == $::clipbase_db}]
            set fname ""
            catch { set fname [sc_base filename $slot] }
            if {!$isClip && $fname ne ""} {
                set openFiles([file normalize $fname]) 1
            }
            if {$isClip} {
                set bname [trOr clipbase "Clipbase"]
            } elseif {[llength [info commands ::file::BaseName]] && ![catch {::file::BaseName $slot} bn] && $bn ne ""} {
                set bname $bn
            } elseif {$fname ne ""} {
                set bname [file tail $fname]
            } else {
                set bname "Slot $slot"
            }

            set ng 0
            catch { set ng [sc_base numGames $slot] }
            set isCurr [expr {[info exists ::curr_db] && $slot == $::curr_db}]
            set sub "[trOr Database Database] $slot · $ng [trOr games games]"
            if {$isCurr} {
                append sub " · [trOr QuickFindActive Active]"
            }
            set acc [expr {[string is integer -strict $slot] && $slot >= 1 && $slot <= 9 ? "Ctrl+$slot" : ""}]

            lappend items [dict create \
                id       "db:slot:$slot" \
                category "db" \
                subtype  "open" \
                title    $bname \
                subtitle $sub \
                keywords "database slot $slot $bname $fname" \
                shortcut $acc \
                command  [list ::file::SwitchToBase $slot] \
                disabled "" \
                open     1]
        }
    }

    if {[info exists ::recentFiles(data)] && [string is list $::recentFiles(data)]} {
        foreach f $::recentFiles(data) {
            if {$f eq ""} { continue }
            set norm [file normalize $f]
            if {[info exists openFiles($norm)]} { continue }
            set tail [file tail $f]
            lappend items [dict create \
                id       "db:recent:$f" \
                category "db" \
                subtype  "recent" \
                title    $tail \
                subtitle "[trOr OptionsRecent {Recent File}] · $f" \
                keywords "recent database file $tail $f" \
                shortcut "" \
                command  [list ::recentFiles::load $f] \
                disabled "" \
                open     0]
        }
    }

    if {[info exists ::bookmarks(data)] && [string is list $::bookmarks(data)]} {
        set bIdx 0
        foreach b $::bookmarks(data) {
            if {$b eq ""} { continue }
            if {[llength [info commands ::bookmarks::isfolder]]} {
                set isFolder [::bookmarks::isfolder $b]
            } else {
                set isFolder [expr {[lindex $b 0] eq "f"}]
            }
            if {$isFolder} { continue }
            if {[llength [info commands ::bookmarks::Text]]} {
                set bText [::bookmarks::Text $b]
            } else {
                set bText [lindex $b 1]
            }
            set bText [string trim $bText]
            if {$bText eq ""} { continue }
            incr bIdx
            lappend items [dict create \
                id       "db:bookmark:$bIdx:$bText" \
                category "db" \
                subtype  "bookmark" \
                title    $bText \
                subtitle [trOr FileBookmarks "Bookmarks"] \
                keywords "bookmark game $bText" \
                shortcut "" \
                command  [list ::bookmarks::Go $b] \
                disabled "" \
                open     0]
        }
    }

    return $items
}

# Filters the current database via ::windows::gamelist::AweSearch and shows the
# result in a Game List, or falls back to the ECO Browser when the current
# database has no games.
proc ::quickfind::filterByAwe {txt} {
    set ng 0
    if {[info exists ::curr_db] && [llength [info commands sc_base]]} {
        catch { set ng [sc_base numGames $::curr_db] }
    }
    if {$ng <= 0} {
        if {[llength [info commands ::windows::eco::Refresh]]} {
            ::windows::eco::Refresh $txt
            openOrFocusWindow .ecograph {}
        }
        return 0
    }
    ::windows::gamelist::AweSearch $::curr_db dbfilter $txt
    ::notify::filter $::curr_db dbfilter
    # A list already showing this filter has the result; without the filter
    # argument Open would give a second list a new filter holding every game.
    if {[info exists ::windows::gamelist::wins]} {
        foreach w $::windows::gamelist::wins {
            if {$::gamelistBase($w) == $::curr_db && $::gamelistFilter($w) eq "dbfilter"} {
                ::win::makeVisible $w
                return 1
            }
        }
    }
    ::windows::gamelist::Open $::curr_db dbfilter
    return 1
}

# Populates the ECO opening dictionary lazily from sc_eco summary (adapted from
# ::search::tagvalues::ecoNames_ in tcl/search/tagvalues.tcl:207-220).
proc ::quickfind::ensureEcoCache_ {} {
    variable ecoCache
    variable ecoCacheLoaded
    if {$ecoCacheLoaded} {
        return
    }
    set ecoCache {}
    set ecoCacheLoaded 1
    if {![llength [info commands sc_eco]]} {
        return
    }
    set seen [dict create]
    foreach letter {A B C D E} {
        for {set i 0} {$i < 10} {incr i} {
            if {[catch {sc_eco summary $letter$i 0} summary]} {
                continue
            }
            foreach line [split $summary "\n"] {
                if {[regexp {^([A-E]\d\d)\w*\s+\[([^\]]*)\]} $line -> code name]} {
                    if {![dict exists $seen $code]} {
                        dict set seen $code 1
                        lappend ecoCache $code [string trim $name]
                    }
                } elseif {[regexp {^([A-E]\d\d)\w*\s+(.+)$} $line -> code name]} {
                    if {![dict exists $seen $code]} {
                        dict set seen $code 1
                        lappend ecoCache $code [string trim $name "\" "]
                    }
                }
            }
        }
    }
}

proc ::quickfind::collectChessSync {query} {
    variable ecoCache
    ensureEcoCache_

    set parsed [parseQuery $query]
    set cleanQuery [dict get $parsed query]
    set pSub [dict get $parsed subtype]

    set items {}

    set ng 0
    if {[info exists ::curr_db] && [llength [info commands sc_base]]} {
        catch { set ng [sc_base numGames $::curr_db] }
    }

    if {$cleanQuery ne "" && $ng > 0 && ($pSub eq "" || $pSub eq "game")} {
        set actionTitle [trOr QuickFindSearchGamesFmt "Search Games in Current Database: %s" $cleanQuery]
        lappend items [dict create \
            id       "chess:awesearch" \
            category "chess" \
            subtype  "game" \
            title    $actionTitle \
            subtitle [trOr QuickFindSearchGamesSub "Filter current database & open Game List"] \
            keywords "search games filter header $cleanQuery" \
            shortcut "" \
            command  [list ::quickfind::filterByAwe $cleanQuery] \
            disabled "" \
            open     0]
    }

    if {$pSub eq "" || $pSub eq "eco"} {
        foreach {code name} $ecoCache {
            set title [expr {$name ne "" ? "$code — $name" : $code}]
            lappend items [dict create \
                id       "eco:$code" \
                category "chess" \
                subtype  "eco" \
                title    $title \
                subtitle [trOr WindowsECO "ECO Browser"] \
                keywords "eco opening $code $name" \
                shortcut "" \
                command  [list ::quickfind::filterByAwe $code] \
                disabled "" \
                open     0]
        }
    }

    return $items
}

# Looks up top matching players via sc_name plist (adapted from
# tcl/windows/pfinder.tcl:137,209 — sort key must be lowercase "games").
proc ::quickfind::collectPlayers {query} {
    variable playerFetchLimit
    set parsed [parseQuery $query]
    set pCat [dict get $parsed category]
    set pSub [dict get $parsed subtype]
    set cleanQuery [dict get $parsed query]

    if {$pCat ne "" && $pCat ne "chess"} {
        return {}
    }
    if {$pSub ne "" && $pSub ne "player"} {
        return {}
    }
    if {[string length $cleanQuery] < 2} {
        return {}
    }
    if {![info exists ::curr_db] || ![llength [info commands sc_base]] || ![llength [info commands sc_name]]} {
        return {}
    }
    set ng 0
    catch { set ng [sc_base numGames $::curr_db] }
    if {$ng <= 0} {
        return {}
    }
    if {[catch {sc_name plist -name $cleanQuery -size $playerFetchLimit -sort games -years 0} pdata]} {
        return {}
    }

    set items {}
    foreach player $pdata {
        set pGames [lindex $player 0]
        set pElo   [string trim [lindex $player 3]]
        set pName  [string trim [lindex $player 4]]
        if {$pName eq ""} { continue }
        set sub "[trOr Player Player] · $pGames [trOr games games]"
        if {$pElo ne "" && $pElo ne "0"} {
            append sub " · Elo $pElo"
        }
        lappend items [dict create \
            id       "player:$pName" \
            category "chess" \
            subtype  "player" \
            title    $pName \
            subtitle $sub \
            keywords "player $pName $cleanQuery" \
            shortcut "" \
            command  [list ::pinfo::playerInfo $pName] \
            disabled "" \
            open     0]
    }
    return $items
}

# Collects configured UCI engines from $::engines(list) (UCI flag in
# tcl/tools/sergame.tcl:122) alongside training and play modes.
proc ::quickfind::collectPlay {} {
    set items {}

    if {[info exists ::engines(list)] && [string is list $::engines(list)]} {
        foreach e $::engines(list) {
            if {[lindex $e 7] != 1} { continue }
            set name [string trim [lindex $e 0]]
            if {$name eq ""} { continue }
            set acc ""
            if {[llength [info commands ::enginecfg::shortcutOf]] &&
                [llength [info commands ::enginecfg::shortcutLabel]]} {
                catch {
                    set slot [::enginecfg::shortcutOf $name]
                    if {$slot ne ""} {
                        set acc [::enginecfg::shortcutLabel $slot]
                    }
                }
            }
            lappend items [dict create \
                id       "play:engine:$name" \
                category "play" \
                subtype  "engine" \
                title    $name \
                subtitle [trOr QuickFindUciEngine "UCI Engine · Start analysis"] \
                keywords "uci engine analysis $name" \
                shortcut $acc \
                command  [list ::enginewin::Open "" $name] \
                disabled "" \
                open     0]
        }
    }

    set playDisabled [expr {[info exists ::playMode] ? [trOr QuickFindReasonPlayMode "Play mode"] : ""}]
    set modes [list \
        [list "woodpecker" Woodpecker          "Woodpecker Method"   [list ::woodpecker::ui::open]   "tactics cycle puzzles woodpecker"] \
        [list "puzzles"    LichessPuzzles      "Lichess Puzzles"     [list ::lichess_puzzles::start] "lichess tactics puzzles online"] \
        [list "sergame"    ToolsPlayVsEngine   "Play versus Engine"  [list ::sergame::config]        "play vs engine computer game"] \
        [list "openings"   ToolsTrainOpenings  "Openings"            [list ::opening::config]        "opening trainer repertoire"] \
        [list "tactics"    ToolsTrainTactics   "Tactics"             [list ::tactics::config]        "tactics trainer mate"] \
        [list "fics"       ToolsTrainFics      "Play on FICS"        [list ::fics::config]           "fics internet freechess online"] \
        [list "iccf"       ToolsTrainICCF      "Play on ICCF"        [list ::iccf::config]           "iccf correspondence chess"]]

    set playSec [trOr Play "Play"]
    foreach mode $modes {
        lassign $mode key trTag fallback cmd kw
        lappend items [dict create \
            id       "play:mode:$key" \
            category "play" \
            subtype  "" \
            title    [trOr $trTag $fallback] \
            subtitle $playSec \
            keywords $kw \
            shortcut "" \
            command  $cmd \
            disabled $playDisabled \
            open     0]
    }

    return $items
}

# Collects the Preferences window, its pages and the settings on them, from
# ::preferences::settings. Activating one opens its page and points it out.
proc ::quickfind::collectPreferences {} {
    set items {}
    set prefsTitle [string trimright [trOr ConfigureScid "Preferences"] "."]
    lappend items [dict create \
        id       "pref:open" \
        category "pref" \
        subtype  "" \
        title    $prefsTitle \
        subtitle [trOr Options "Options"] \
        keywords "preferences settings options configure" \
        shortcut "" \
        command  [list ::preferences::Open toggle] \
        disabled "" \
        open     0]

    if {![llength [info commands ::preferences::settings]]} {
        return $items
    }
    foreach {page pageWords settings} [::preferences::settings] {
        set pageTitle [string trimright [trOr $page $page] " .:"]
        # "Misc." is an abbreviation: its dot is part of the name.
        if {$page eq "OptionsMisc"} { set pageTitle [trOr $page $page] }
        lappend items [dict create \
            id       "pref:$page" \
            category "pref" \
            subtype  "" \
            title    $pageTitle \
            subtitle $prefsTitle \
            keywords "preferences settings options $pageWords" \
            shortcut "" \
            command  [list ::preferences::Show $page] \
            disabled "" \
            open     0]
        foreach {labels words} $settings {
            set names {}
            foreach tag $labels {
                lappend names [string trimright [trOr $tag $tag] " .:"]
            }
            lappend items [dict create \
                id       "pref:$page:[join $labels :]" \
                category "pref" \
                subtype  "" \
                title    [join $names ": "] \
                subtitle "$prefsTitle > $pageTitle" \
                keywords "preferences settings options $words" \
                shortcut "" \
                command  [list ::preferences::Show $page [lindex $labels end]] \
                disabled "" \
                open     0]
        }
    }
    return $items
}

# One item per help topic, titled in the current language. A translated page
# adds a "<language>,<topic>" key beside the English one, and the keys of a
# language used earlier stay, so only the plain keys name topics.
proc ::quickfind::collectHelp {} {
    set items {}
    if {[array exists ::helpTitle]} {
        set helpSec [trOr Help "Help"]
        set lang [expr {[info exists ::language] ? $::language : "E"}]
        foreach topic [lsort -dictionary [array names ::helpTitle]] {
            if {[string first "," $topic] >= 0} { continue }
            set title [string trim $::helpTitle($topic)]
            set words $title
            if {[info exists ::helpTitle($lang,$topic)]} {
                set title [string trim $::helpTitle($lang,$topic)]
            }
            if {$title eq ""} { set title $topic }
            lappend items [dict create \
                id       "help:topic:$topic" \
                category "help" \
                subtype  "" \
                title    $title \
                subtitle "$helpSec · $topic" \
                keywords "help manual topic $topic $words" \
                shortcut [expr {$topic eq "Contents" ? "F1" : ""}] \
                command  [list ::helpWindow $topic] \
                disabled "" \
                open     0]
        }
    }

    return $items
}

proc ::quickfind::collectTier1 {{query ""}} {
    set items {}
    lappend items {*}[collectMenus]
    lappend items {*}[collectWindows]
    lappend items {*}[collectDatabases]
    lappend items {*}[collectChessSync $query]
    lappend items {*}[collectPlay]
    lappend items {*}[collectPreferences]
    lappend items {*}[collectHelp]
    return $items
}

proc ::quickfind::suggestedItems {{allItems {}} {maxCount ""}} {
    variable frecency
    variable suggestedLimit
    ensureStateLoaded
    if {$maxCount eq ""} {
        set maxCount $suggestedLimit
    }

    if {[llength $allItems] == 0} {
        set allItems [collectTier1 ""]
    }
    if {[llength $allItems] == 0} {
        return {}
    }

    array set byId {}
    foreach it $allItems {
        if {[dict exists $it disabled] && [dict get $it disabled] ne ""} {
            continue
        }
        set byId([dict get $it id]) $it
    }

    set out {}
    array set used {}

    if {[dict size $frecency] > 0} {
        set pairs {}
        dict for {id cnt} $frecency {
            if {[info exists byId($id)]} {
                lappend pairs [list $id $cnt]
            }
        }
        foreach pair [lsort -integer -decreasing -index 1 $pairs] {
            lassign $pair id _
            lappend out $byId($id)
            set used($id) 1
            if {[llength $out] >= $maxCount} { return $out }
        }
    }

    foreach prefId {
        win:gamelist
        win:pgn
        win:switcher
        win:engine
        win:eco
        play:mode:puzzles
        play:mode:woodpecker
        pref:open
    } {
        if {[info exists byId($prefId)] && ![info exists used($prefId)]} {
            lappend out $byId($prefId)
            set used($prefId) 1
            if {[llength $out] >= $maxCount} { return $out }
        }
    }

    foreach it $allItems {
        set id [dict get $it id]
        if {[info exists byId($id)] && ![info exists used($id)]} {
            lappend out $it
            set used($id) 1
            if {[llength $out] >= $maxCount} { break }
        }
    }

    return $out
}
