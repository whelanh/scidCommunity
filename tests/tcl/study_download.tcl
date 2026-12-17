#!/usr/bin/env tclsh
# Copyright (C) 2026 scidCommunity contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# study_download.tcl -- Offline tests for Lichess Study & Listudy parsers/catalog.
#
#   tclsh tests/tcl/study_download.tcl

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
source [file join $root tcl tools study_download.tcl]

puts "curated catalog integrity"
foreach cat {endgames openings middlegames game_collections tournaments} {
    set items [::studydl::catalog $cat]
    check "$cat has curated studies" [expr {[llength $items] >= 6}] "got [llength $items]"
    foreach item $items {
        check "entry [dict get $item id] has valid source" \
            [expr {[dict get $item source] in {lichess listudy}}]
        check "entry [dict get $item id] has non-empty title, ref, and releaseDate" \
            [expr {[dict get $item title] ne "" && [dict get $item ref] ne "" && [dict get $item releaseDate] ne ""}]
    }
}
set allIds [lmap e [::studydl::catalog] {dict get $e id}]
checkEq "all curated study IDs are unique" [llength $allIds] [llength [lsort -unique $allIds]]
foreach broken {lich_JwYNgfhV lich_FR3DAkft lich_2mGk5RiE lich_xs_8AFXz} {
    check "removed broken endgame study $broken" [expr {$broken ni $allIds}]
}
check "endgames has 9 verified public studies" [expr {[llength [::studydl::catalog endgames]] == 9}]
check "game_collections has 10 verified player collections" [expr {[llength [::studydl::catalog game_collections]] == 10}]
check "tournaments has 11 verified tournament studies" [expr {[llength [::studydl::catalog tournaments]] == 11}]

puts "\nLichess & Listudy URL / ID detection"
checkEq "Lichess full URL" [::studydl::parseLichessId "https://lichess.org/study/ZkCxh0nB"] "ZkCxh0nB"
checkEq "Lichess chapter URL" [::studydl::parseLichessId "https://lichess.org/study/ZkCxh0nB/AG5rPwvf"] "ZkCxh0nB"
checkEq "Lichess API PGN URL" [::studydl::parseLichessId "https://lichess.org/api/study/ZkCxh0nB.pgn"] "ZkCxh0nB"
checkEq "Lichess bare 8-char ID" [::studydl::parseLichessId "xs_8AFXz"] "xs_8AFXz"
checkEq "invalid Lichess ID rejected" [::studydl::parseLichessId "not-a-study-id!!"] ""

checkEq "Listudy EN URL" [::studydl::parseListudySlug "https://listudy.org/en/studies/3bwkcd-ruy-lopez"] "3bwkcd-ruy-lopez"
checkEq "Listudy DE URL" [::studydl::parseListudySlug "https://listudy.org/de/studies/4gr5df-london-system-repertoire"] "4gr5df-london-system-repertoire"
checkEq "Listudy search URL rejected" [::studydl::parseListudySlug "https://listudy.org/en/studies/search"] ""
checkEq "Listudy bare slug" [::studydl::parseListudySlug "4l04wl-caro-kann-black"] "4l04wl-caro-kann-black"

checkEq "detect Lichess URL" [::studydl::detectSourceAndRef "https://lichess.org/study/vMmllPNw"] {lichess vMmllPNw}
checkEq "detect Listudy URL" [::studydl::detectSourceAndRef "https://listudy.org/en/studies/3bwkcd-ruy-lopez"] {listudy 3bwkcd-ruy-lopez}
checkEq "detect invalid input" [::studydl::detectSourceAndRef "https://example.com/foo"] {{} {}}

puts "\nLichess user NDJSON parser"
set ndjson "{\"id\":\"iCORwmvf\",\"name\":\"FIDE World Chess Championship 2026 | Annotations\",\"updatedAt\":1796984681498}\n{\"id\":\"LF4x850G\",\"name\":\"World \\\"Champ\\\" 2024\",\"updatedAt\":1796223183064}\n"
set userStudies [::studydl::parseLichessUserNdjson $ndjson]
checkEq "parsed 2 user studies" [llength $userStudies] 2
checkEq "first ID" [dict get [lindex $userStudies 0] id] "iCORwmvf"
checkEq "second unescaped title" [dict get [lindex $userStudies 1] name] {World "Champ" 2024}

puts "\nListudy HTML embedded PGN extraction"
set listudyHtml {<html><head><meta name="description" content="From Lichess study https://lichess.org/study/ZkCxh0nB" /></head><body><script>
var pgn = clean_pgn(`[Event \&quot;Ruy Lopez: Intro\&quot;]\n[Site \&quot;https://lichess.org/study/ZkCxh0nB/AG5rPwvf\&quot;]\n[Result \&quot;*\&quot;]\n\n1. e4 e5 { Don\&#39;t miss 2.Nf3 } { [%cal Gg1f3] } 2. Nf3 Nc6 3. Bb5 a6 4. Ba4 Nf6 5. 0-0 Be7 *`);
</script></body></html>}
set ex [::studydl::extractListudyPgn $listudyHtml]
set pgn [dict get $ex pgn]
check "extracted non-empty PGN" [expr {$pgn ne ""}]
check "decoded quotes in Event tag" [string match {*[Event "Ruy Lopez: Intro"]*} $pgn]
check "decoded apostrophe in comment" [string match {*Don't miss 2.Nf3*} $pgn]
check {preserved [%cal] arrow annotation} [string match {*%cal Gg1f3*} $pgn]
check "normalized 0-0 castling to O-O" [string match {*5. O-O Be7*} $pgn]
checkEq "captured linked Lichess fallback ID" [dict get $ex lichessId] "ZkCxh0nB"

set fallbackHtml {<html><body><p>Source: https://lichess.org/study/A4EBp7Ds</p></body></html>}
set ex2 [::studydl::extractListudyPgn $fallbackHtml]
checkEq "missing embedded PGN leaves pgn empty" [dict get $ex2 pgn] ""
checkEq "still extracts Lichess fallback ID" [dict get $ex2 lichessId] "A4EBp7Ds"

puts "\nfilename sanitization"
checkEq "strips special chars and appends .si5" \
    [::studydl::sanitizeFilename "FIDE World Championship: 2026 / Part #1!"] \
    "FIDE World Championship 2026 Part 1.si5"
checkEq "empty title defaults to Study.si5" [::studydl::sanitizeFilename "!!!"] "Study.si5"

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
