#!/usr/bin/env tclsh
# Copyright (C) 2026 Tommaso Bergamasco
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Opening Builder core: expansion, cutoffs, transpositions, the moves written.
#
#   tclsh tests/tcl/opening_builder_core.tcl
#
# The positions are synthetic: a provider answers from a table written here,
# so every number a check expects can be worked out by hand.

set fails 0
set checks 0
proc check {name cond} {
    global fails checks
    incr checks
    if {![uplevel 1 [list expr $cond]]} { incr fails; puts "FAIL $name" }
}
proc checkEq {name got want} {
    global fails checks
    incr checks
    if {$got ne $want} { incr fails; puts "FAIL $name -- got '$got' want '$want'" }
}
proc near {a b {eps 1e-9}} { return [expr {abs($a - $b) < $eps}] }

set root [file normalize [file join [file dirname [info script]] .. ..]]
source [file join $root tcl utils chessboard.tcl]
source [file join $root tcl tools comment_facts.tcl]
source [file join $root tcl tools opening_builder_core.tcl]

# ------------------------------------------------------- synthetic provider ----
# DB(<set>,<path>) is a list of {san games w d l ?fen? ?perf? ?elo? ?uci?}; a missing
# "theory" row falls back to the "all" row, other sets are empty. A synthetic FEN names its position by the
# path (underscores), so two paths transpose only when a row gives the same
# fen explicitly.
proc fenOf {path} {
    set ply [llength $path]
    set side [expr {$ply % 2 ? "b" : "w"}]
    set name [expr {$ply ? [join $path _] : "root"}]
    return "$name $side - - 0 [expr {$ply / 2 + 1}]"
}
proc prov {op args} {
    global DB calls
    switch -- $op {
        moves {
            lassign $args path set
            incr calls(moves)
            lappend ::asked "moves [join $path { }]"
            set k "$set,[join $path { }]"
            if {![info exists DB($k)] && $set eq "theory"} { set k "all,[join $path { }]" }
            if {![info exists DB($k)]} { return {} }
            set out {}
            foreach r $DB($k) {
                lassign $r san g w d l fen perf elo uci
                if {$fen eq ""} { set fen [fenOf [concat $path [list $san]]] }
                if {$perf eq ""} { set perf 2400 }
                if {$elo eq ""} { set elo 2400 }
                lappend out [dict create san $san uci $uci fen $fen games $g \
                    w $w d $d l $l elo $elo perf $perf]
            }
            return $out
        }
        line {
            lassign $args path n
            set fens {}
            for {set i 0} {$i < $n} {incr i} {
                set best ""
                foreach m [prov moves $path all] {
                    if {$best eq "" || [dict get $m games] > [dict get $best games]} { set best $m }
                }
                if {$best eq ""} break
                lappend fens [dict get $best fen]
                lappend path [dict get $best san]
            }
            return $fens
        }
        book {
            lassign $args path
            set k "book,[join $path { }]"
            if {![info exists DB($k)]} { return {} }
            set out {}
            foreach r $DB($k) {
                lassign $r san nag colour weight kind fen
                if {$kind eq ""} { set kind obr }
                if {$fen eq ""} { set fen [fenOf [concat $path [list $san]]] }
                lappend out [dict create san $san nag $nag colour $colour \
                    weight $weight kind $kind fen $fen]
            }
            return $out
        }
        model {
            set k "model,[join [lindex $args 0] { }]"
            if {![info exists DB($k)]} { return {} }
            return $DB($k)
        }
        forget { lappend ::asked "forget [join [lindex $args 0] { }]" ; return }
        prefetch {
            foreach log {::evalLog ::asked} { lappend $log "prefetch [::obuilder::fenKey [lindex $args 0]]" }
            return
        }
        eval {
            set k [::obuilder::fenKey [lindex $args 0]]
            lappend ::evalLog "eval $k"
            if {$::evalDownMode} { return down }
            if {[info exists DB(eval,$k)]} { return [dict create pvs $DB(eval,$k) depth $::evalDepth] }
            return ""
        }
        play {
            lassign $args fen uci
            if {![info exists DB(play,$uci)]} { return "" }
            return $DB(play,$uci)
        }
        progress { lappend ::shares [dict get [lindex $args 0] done] ; return $::keepGoing }
    }
    error "unknown op $op"
}
set keepGoing 1
set evalDownMode 0
set evalDepth 40
set evalLog {}
proc reset {} { global DB calls ; array unset DB ; array set calls {moves 0} ; set ::evalLog {} ; set ::asked {} ; set ::shares {} }
proc row {set path rows} { set ::DB($set,$path) $rows }

proc build {over {fen ""}} {
    if {$fen eq ""} { set fen [fenOf {}] }
    set p [::obuilder::params tournament $over]
    return [::obuilder::build prov $p $fen 1000]
}
# The node at a path of SAN moves, or "".
proc nodeAt {res path} {
    dict for {id n} [dict get $res nodes] {
        if {[dict get $n path] eq $path} { return $n }
    }
    return ""
}
# The kids' SAN, without the one-move references of a style choice (or only
# those, with kind ref).
proc kidsSan {res path {kind ""}} {
    set n [nodeAt $res $path]
    if {$n eq ""} { return "<none>" }
    set out {}
    foreach k [::obuilder::sortedKids [dict get $res nodes] [dict get $n id]] {
        if {([dict get [dict get $res nodes] $k kind] eq "ref") != ($kind eq "ref")} continue
        lappend out [dict get [dict get [dict get $res nodes] $k] san]
    }
    return $out
}

# ---------------------------------------------------------------- params ----
set p [::obuilder::params quick]
checkEq "a preset fills the cutoff" [dict get $p pCutoff] 0.1
checkEq "... and keeps the defaults" [dict get $p maxReplies] 8
checkEq "a changed field wins over the preset" [dict get [::obuilder::params club {minGames 2}] minGames] 2
foreach {over want} {
    {oppElo 1600} 1600   {oppElo 2200} 2200   {oppElo 2800} 2400
    {oppElo 0} 2400      {oppElo 1600 theoryElo 2500} 2500
} {
    foreach l [::obuilder::levels] {
        checkEq "my moves with $over, $l" [::obuilder::myElo [::obuilder::params $l $over]] $want
    }
}
check "an unknown level is refused" {[catch {::obuilder::params bogus}]}
checkEq "the levels, smallest file first" [::obuilder::levels] {quick club tournament encyclopedic}

checkEq "the key drops the clocks" [::obuilder::fenKey "a b c d 3 9"] "a b c d"
checkEq "the mover's score for White" [::obuilder::moverScore {games 10 w 6 d 2 l 2} w] 0.7
checkEq "... and for Black" [::obuilder::moverScore {games 10 w 6 d 2 l 2} b] 0.3
checkEq "no games, no score" [::obuilder::moverScore {games 0 w 0 d 0 l 0} w] ""

# ---------------------------------------------------- expansion and cutoff ----
# White repertoire. 1.e4 is my move; Black's replies share 1000 games.
reset
row all {} {{e4 900 0 0 0} {d4 500 0 0 0}}
row all e4 {{e5 600 0 0 0} {c5 300 0 0 0} {e6 90 0 0 0} {a6 10 0 0 0}}
row all {e4 e5} {{Nf3 500 0 0 0}}
row all {e4 c5} {{Nf3 250 0 0 0}}
row all {e4 e6} {{d4 80 0 0 0}}
set r [build {pCutoff 0.08 minGames 5 minGamesMine 5}]
checkEq "my move is the most played" [kidsSan $r {}] e4
checkEq "replies above the cutoff, most probable first" [kidsSan $r e4] {e5 c5 e6}
check "p of a reply is its share" {[near [dict get [nodeAt $r {e4 e6}] p] 0.09]}
checkEq "my move keeps p" [dict get [nodeAt $r {e4 e5 Nf3}] p] 0.6
checkEq "every line ends with my move" [list [kidsSan $r {e4 e5}] [kidsSan $r {e4 c5}] [kidsSan $r {e4 e6}]] {Nf3 Nf3 d4}
checkEq "a line ends where the replies stop" [kidsSan $r {e4 e5 Nf3}] {}
checkEq "the build ran to the end" [dict get $r status] done
checkEq "summary" [::obuilder::summary $r] {lines 3 nodes 7 depth 3}
check "the bar goes from 0 to the end and leaves room for the evaluations of the 3 lines" {
    [lindex $shares 0] == 0 && [near [lindex $shares end-3] 0.7] &&
    [near [lindex $shares end-2] 0.8] && [near [lindex $shares end-1] 0.9] && [near [lindex $shares end] 1]}
check "a position is given back once its replies are expanded" {
    [lsearch $asked "forget e4"] > [lsearch $asked "moves e4 e6"] &&
    [lsearch $asked "moves e4 e6"] > [lsearch $asked "moves e4 c5"]}
check "... and a line's end once its closing move is known" {"forget e4 e6 d4" in $asked}
check "... when its evaluation is asked for, while other lines still grow" {
    [lsearch $asked "prefetch [::obuilder::fenKey [fenOf {e4 e5 Nf3}]]"] < [lsearch $asked "moves e4 c5"]}

set shares {}
build {pCutoff 0.08 minGames 5 minGamesMine 5 cloudEval 0}
checkEq "without them the bar ends with the lines" [lindex $shares end] 1.0

# The cutoff is relative to the root and multiplies down the line.
reset
row all {} {{e4 900 0 0 0}}
row all e4 {{e5 500 0 0 0} {c5 500 0 0 0}}
row all {e4 e5} {{Nf3 500 0 0 0}}
row all {e4 e5 Nf3} {{Nc6 300 0 0 0} {d6 200 0 0 0}}
row all {e4 e5 Nf3 Nc6} {{Bb5 200 0 0 0}}
row all {e4 e5 Nf3 d6} {{d4 100 0 0 0}}
row all {e4 c5} {{Nf3 400 0 0 0}}
set r [build {pCutoff 0.25 minGames 5 minGamesMine 5}]
checkEq "0.5 x 0.6 passes 0.25" [kidsSan $r {e4 e5 Nf3}] Nc6
check "... with p 0.3" {[near [dict get [nodeAt $r {e4 e5 Nf3 Nc6}] p] 0.3]}
checkEq "0.5 x 0.4 does not" [nodeAt $r {e4 e5 Nf3 d6}] ""

# Below the cutoff a line goes on with the most played reply (extendMain),
# until minGames stops it; it never branches there.
reset
row all {} {{e4 900 0 0 0}}
row all e4 {{e5 500 0 0 0} {c5 500 0 0 0}}
row all {e4 e5} {{Nf3 500 0 0 0}}
row all {e4 e5 Nf3} {{Nc6 300 0 0 0} {d6 200 0 0 0}}
row all {e4 e5 Nf3 Nc6} {{Bb5 200 0 0 0}}
row all {e4 e5 Nf3 Nc6 Bb5} {{a6 4 0 0 0}}
row all {e4 c5} {{Nf3 400 0 0 0}}
set r [build {pCutoff 0.4 minGames 5 minGamesMine 5}]
checkEq "the most played reply continues below the cutoff" [kidsSan $r {e4 e5 Nf3}] Nc6
check "... keeping its own p" {[near [dict get [nodeAt $r {e4 e5 Nf3 Nc6}] p] 0.3]}
checkEq "... and my move after it" [kidsSan $r {e4 e5 Nf3 Nc6}] Bb5
checkEq "minGames ends it" [kidsSan $r {e4 e5 Nf3 Nc6 Bb5}] {}
set r [build {pCutoff 0.4 minGames 5 minGamesMine 5 extendMain 0}]
checkEq "without extendMain the line stops at the cutoff" [kidsSan $r {e4 e5 Nf3}] {}

# minGames: a reply that is common but rests on too few games stops.
reset
row all {} {{e4 900 0 0 0}}
row all e4 {{e5 3 0 0 0} {c5 1 0 0 0}}
set r [build {pCutoff 0.01 minGames 5 minGamesMine 5}]
checkEq "a reply under minGames is left out" [kidsSan $r e4] {}

# My move needs minGamesMine games in the theory set; else the reference set.
reset
row theory {} {{e4 2 0 0 0} {d4 1 0 0 0}}
row all {} {{d4 900 0 0 0} {e4 800 0 0 0}}
set r [build {pCutoff 0.01 minGames 5 minGamesMine 5 maxPly 1}]
checkEq "too little theory falls back to the reference games" [kidsSan $r {}] d4
reset
row theory {} {{e4 20 0 0 0} {d4 10 0 0 0}}
row all {} {{d4 900 0 0 0} {e4 800 0 0 0}}
set r [build {pCutoff 0.01 minGames 5 minGamesMine 5 maxPly 1}]
checkEq "theory picks my move over the reference count" [kidsSan $r {}] e4
checkEq "... and the child counts the reference games" [dict get [nodeAt $r e4] games] 800

# maxReplies caps the replies of one node.
reset
row all {} {{e4 900 0 0 0}}
row all e4 {{a 300 0 0 0} {b 300 0 0 0} {c 200 0 0 0} {d 200 0 0 0}}
set r [build {pCutoff 0.01 minGames 5 maxReplies 2 maxPly 2}]
checkEq "maxReplies keeps the most played" [kidsSan $r e4] {a b}

# Alternatives for my side start at p x altFactor.
reset
row all {} {{e4 900 0 0 0} {d4 600 0 0 0} {c4 100 0 0 0}}
set r [build {pCutoff 0.01 minGames 5 minGamesMine 5 myAlternatives 1 altFactor 0.3 maxPly 1}]
checkEq "one alternative, after the main move" [kidsSan $r {}] {e4 d4}
checkEq "its p is p x altFactor" [dict get [nodeAt $r d4] p] 0.3
set r [build {pCutoff 0.5 minGames 5 minGamesMine 5 myAlternatives 1 altFactor 0.3 maxPly 1}]
checkEq "an alternative under the cutoff is left out" [kidsSan $r {}] e4

# --------------------------------------------- best-first and the line cap ----
# Two branches; with room for two lines the most probable ones stay, wherever
# they are in the tree.
reset
row all {} {{e4 900 0 0 0}}
row all e4 {{e5 700 0 0 0} {c5 300 0 0 0}}
row all {e4 e5} {{Nf3 600 0 0 0}}
row all {e4 e5 Nf3} {{Nc6 450 0 0 0} {d6 250 0 0 0}}
row all {e4 c5} {{Nf3 300 0 0 0}}
set r [build {pCutoff 0.01 minGames 5 minGamesMine 5 maxLines 2}]
set s [::obuilder::summary $r]
checkEq "maxLines caps the leaves" [dict get $s lines] 2
checkEq "the most probable lines survive (0.45 and 0.3 beat 0.25)" \
    [list [kidsSan $r e4] [kidsSan $r {e4 e5 Nf3}]] {{e5 c5} Nc6}

# maxPly stops the line, and a line stopped on my turn still gets my move.
reset
row all {} {{e4 900 0 0 0}}
row all e4 {{e5 700 0 0 0}}
row all {e4 e5} {{Nf3 600 0 0 0}}
row all {e4 e5 Nf3} {{Nc6 450 0 0 0}}
row all {e4 e5 Nf3 Nc6} {{Bb5 400 0 0 0}}
set r [build {pCutoff 0.01 minGames 5 minGamesMine 5 maxPly 2}]
checkEq "stopped at maxPly, then my move closes the line" [kidsSan $r {e4 e5}] Nf3
checkEq "the closing move is marked final" [dict get [nodeAt $r {e4 e5 Nf3}] kind] final

# Black repertoire: the root is White's choice.
reset
row all {} {{e4 600 0 0 0} {d4 400 0 0 0}}
row all e4 {{c5 500 0 0 0}}
row all d4 {{Nf6 300 0 0 0}}
set r [build {color b pCutoff 0.1 minGames 5 minGamesMine 5 maxPly 2}]
checkEq "Black: the root's replies are White's moves" [kidsSan $r {}] {e4 d4}
checkEq "Black: my answers" [list [kidsSan $r e4] [kidsSan $r d4]] {c5 Nf6}

# ---------------------------------------------------------- transpositions ----
# 1.d4 Nf6 2.c4 e6 and 1.c4 e6 2.d4 Nf6 reach the same position (Black
# repertoire, so both orders are White's).
set X "X w - - 0 3"
reset
row all {} {{d4 600 0 0 0} {c4 400 0 0 0}}
row all d4 {{Nf6 500 0 0 0}}
row all {d4 Nf6} {{c4 400 0 0 0} {Nf3 100 0 0 0}}
row all {d4 Nf6 c4} [list [list e6 300 0 0 0 $X]]
row all c4 {{e6 300 0 0 0}}
row all {c4 e6} [list [list d4 200 0 0 0 $X]]
set DB(all,d4\ Nf6\ c4\ e6) {{d5 150 0 0 0} {b6 50 0 0 0}}
set r [build {color b pCutoff 0.1 minGames 5 minGamesMine 5}]
set t [nodeAt $r {c4 e6 d4}]
checkEq "the second road is a transposition" [dict get $t kind] transpos
checkEq "it points at the first road's node" \
    [dict get [dict get [dict get $r nodes] [dict get $t target]] path] {d4 Nf6 c4 e6}
checkEq "the transposition stops the line" [dict get $t kids] {}
check "p is summed at the node: 0.6 x 0.8 + 0.4" \
    {[near [dict get [nodeAt $r {d4 Nf6 c4 e6}] p] 0.88]}
checkEq "both replies of the joined node pass" \
    [kidsSan $r {d4 Nf6 c4 e6}] {d5 b6}
checkEq "games are summed too" [dict get [nodeAt $r {d4 Nf6 c4 e6}] games] 500

# The second road is what lets b6 in at a higher cutoff: 0.88 x 0.25 passes
# 0.15, the first road's 0.48 x 0.25 does not.
set r [build {color b pCutoff 0.15 minGames 5 minGamesMine 5}]
checkEq "with the summed p (0.22) b6 passes 0.15" [kidsSan $r {d4 Nf6 c4 e6}] {d5 b6}
reset
row all {} {{d4 600 0 0 0} {c4 400 0 0 0}}
row all d4 {{Nf6 500 0 0 0}}
row all {d4 Nf6} {{c4 400 0 0 0} {Nf3 100 0 0 0}}
row all {d4 Nf6 c4} [list [list e6 300 0 0 0 $X]]
set DB(all,d4\ Nf6\ c4\ e6) {{d5 150 0 0 0} {b6 50 0 0 0}}
set r [build {color b pCutoff 0.15 minGames 5 minGamesMine 5}]
checkEq "one road only: b6 (0.12) does not" [kidsSan $r {d4 Nf6 c4 e6}] d5

# --------------------------------------------------------------- writing ----
# What ::obuilder::write sends to its sink, on one line: the moves, "<" for
# each step back, {comments} and $nags.
proc written {result {labels {}}} {
    set ::sent {}
    ::obuilder::write $result {apply {{op {arg ""}} {
        lappend ::sent [switch -- $op {
            move { set arg }
            back { string cat < }
            nag { string cat \$ $arg }
            comment { string cat \{ $arg \} }
        }]
    }}} $labels
    return [join $::sent " "]
}
reset
row all {} {{e4 900 0 0 0}}
row all e4 {{e5 600 360 120 120} {c5 400 0 0 0}}
row all {e4 e5} {{Nf3 500 0 0 0}}
row all {e4 c5} {{Nf3 300 0 0 0}}
set r [build {pCutoff 0.1 minGames 5 minGamesMine 5 replyStats 0}]
checkEq "the most probable line is written first, then its sibling" [written $r] \
    {e4 e5 Nf3 < < c5 Nf3 < < <}
checkEq "the Event tag reads colour/style/level" \
    [::obuilder::eventTag [dict get $r params]] {White/Main lines/Tournament}

# Statistic comments.
reset
row all {} {{e4 900 0 0 0}}
row all e4 {{e5 600 360 120 120} {c5 400 0 0 0}}
row current e4 {{e5 156 50 50 56} {c5 40 10 10 20} {d5 4 1 1 2}}
row all {e4 e5} {{Nf3 600 0 0 0}}
row all {e4 e5 Nf3} {{Nc6 500 0 0 0}}
set over {pCutoff 0.1 minGames 5 minGamesMine 5 maxPly 4 cloudEval 0}
set r [build $over]
set out [written $r {games {%s partite}}]
check "the shares among all the games are written where the replies branch" \
    {[string first "e4 \{e5 60%, c5 40% (1000 partite)\} e5" $out] >= 0}
checkEq "... only there" [regexp -all {%} $out] 2
set out [written [build [dict merge $over {replyStats 0}]]]
checkEq "without the option the notation is clean" [string first "\{" $out] -1
row current e4 {{e5 40 10 10 20} {c5 160 50 50 60}}
check "today's likeliest reply is the main line, and its share the Tree's" \
    {[string first "e4 \{c5 40% (recently ahead of e5), e5 60% (1000 games)\} c5" [written [build $over]]] >= 0}

# Two roads into PP: A x B y (p 0.26) and B y A x (p 0.432). The second is
# more probable, so the build develops PP there, inside a variation; the
# result has it on the main line, A, and the variation points to it.
proc twoRoads {} {
    reset
    row all {} {{e4 1000 400 300 300}}
    row all e4 {{A 520 200 160 160} {B 480 180 150 150}}
    row all {e4 A} {{x 520 200 160 160}}
    row all {e4 A x} {{B 260 90 80 90} {z 260 90 80 90}}
    row all {e4 A x B} {{y 260 90 80 90 {PP b - - 0 4}}}
    row all {e4 B} {{y 480 180 150 150}}
    row all {e4 B y} {{A 432 150 132 150} {w 48 16 16 16}}
    row all {e4 B y A} {{x 432 150 132 150 {PP b - - 0 4}}}
}
set over {pCutoff 0.2 minGames 5 minGamesMine 5 maxPly 7 cloudEval 0}
twoRoads
row all {e4 B y A x} {{c 260 90 80 90} {d 172 60 52 60}}
row all {e4 B y A x c} {{m 260 90 80 90}}
row all {e4 B y A x d} {{n 172 60 52 60}}
set r [build $over]
checkEq "the main line develops the shared position" [kidsSan $r {e4 A x B y}] {c d}
checkEq "... down to its last move" [kidsSan $r {e4 A x B y c}] m
check "... with the p of both roads" {[near [dict get [nodeAt $r {e4 A x B y}] p] 0.692]}
set t [nodeAt $r {e4 B y A x}]
checkEq "the variation only points to it" [list [dict get $t kind] [dict get $t kids] \
    [dict get $t target]] [list transpos {} [dict get [nodeAt $r {e4 A x B y}] id]]
check "... and has its own p back" {[near [dict get $t p] 0.432]}
checkEq "the plies follow the new road" [dict get [nodeAt $r {e4 A x B y c m}] ply] 7
# A third road that pointed to the first place follows the moves to the new one.
twoRoads
row all e4 {{A 520 200 160 160} {B 480 180 150 150} {C 400 150 120 130}}
row all {e4 C} {{q 400 150 120 130 {PP b - - 0 4}}}
set r [build $over]
checkEq "every other road points to the main line" \
    [lmap path {{e4 B y A x} {e4 C q}} { dict get [nodeAt $r $path] target }] \
    [lrepeat 2 [dict get [nodeAt $r {e4 A x B y}] id]]
# The position is the end of the line: its model game goes with it.
twoRoads
row model {e4 B y A x} {{white W welo 2600 black B belo 2500 date 2020.01.01 result 1-0 moves 30}}
set r [build $over]
checkEq "the model game is on the main line" [dict get [nodeAt $r {e4 A x B y}] comment] \
    {{W 2600 - B 2500, 2020 1-0 (30)}}
checkEq "... and not where the position is only named" [dict get [nodeAt $r {e4 B y A x}] comment] {}

# The transposition comment names the line it joins.
reset
row all {} {{d4 600 0 0 0} {c4 400 0 0 0}}
row all d4 {{Nf6 500 0 0 0}}
row all {d4 Nf6} {{c4 400 0 0 0}}
row all {d4 Nf6 c4} [list [list e6 300 0 0 0 $X]]
row all c4 {{e6 300 0 0 0}}
row all {c4 e6} [list [list d4 200 0 0 0 $X]]
set DB(all,d4\ Nf6\ c4\ e6) {{Nc3 150 0 0 0}}
set DB(all,d4\ Nf6\ c4\ e6\ Nc3) {{Bb4 100 0 0 0}}
set r [build {color b pCutoff 0.1 minGames 5 minGamesMine 5}]
set out [written $r]
check "the transposition comment shows where the line goes on" \
    {[string first "d4 \{-> 3.Nc3 Bb4\}" $out] >= 0}

# ---------------------------------------------------------------- styles ----
# A real position, so that the material along a line can be counted.
proc fenAfter {fen ucis} {
    set pos [::chessboard::fromFen $fen]
    foreach u $ucis { set pos [::chessboard::makeMove $pos $u] }
    return [::chessboard::toFen $pos]
}
# Registers a chain of single moves (the most played continuation) from
# `path`, each row {san uci}, with real FENs from `fen`.
proc chain {path fen moves} {
    foreach mv $moves {
        lassign $mv san uci
        set fen [fenAfter $fen [list $uci]]
        row all $path [list [list $san 100 40 20 40 $fen]]
        lappend path $san
    }
}
set START "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"
proc pick {style rows {more {}}} {
    reset
    row theory {} $rows
    row all {} $rows
    uplevel 1 $more
    set r [build [dict merge [list style $style pCutoff 0.01 minGames 5 minGamesMine 5 maxPly 1] {}]]
    return [list [kidsSan $r {}] [dict get $r notes]]
}

checkEq "the style names are known" [::obuilder::styleList] {main trending sidelines sharp gambits solid}

# Main lines: the most played move that scores enough.
checkEq "main: the most played" [lindex [pick main {{e4 800 400 200 200} {d4 200 100 50 50}}] 0] e4
checkEq "main: a move under minScore is passed over" \
    [lindex [pick main {{e4 800 100 100 600} {d4 200 100 50 50}}] 0] d4

# Trending: the highest share among the recent theory games.
checkEq "trending: the recent favourite" \
    [pick trending {{e4 800 400 200 200} {d4 200 100 50 50}} {row recent {} {{d4 30 0 0 0} {e4 10 0 0 0}}}] \
    {d4 {}}
checkEq "trending: no recent games falls back, and says so" \
    [pick trending {{e4 800 400 200 200} {d4 200 100 50 50}}] {e4 {{StyleFallback 1}}}

# Sidelines: 2-15 % of the games, at least as good as the main move.
set rows {{e4 800 360 160 280 "" 2400} {d4 150 70 28 52 "" 2400} {b3 50 30 10 10 "" 2450}}
checkEq "sidelines: the side line that scores better (bayesian) and performs as well" \
    [lindex [pick sidelines $rows] 0] b3
set rows {{e4 800 360 160 280 "" 2400} {d4 150 70 28 52 "" 2400} {b3 50 30 10 10 "" 2300}}
checkEq "sidelines: a weaker performance is not enough" [lindex [pick sidelines $rows] 0] d4
set rows {{e4 800 360 160 280 "" 2400} {d4 150 40 28 82 "" 2400} {b3 50 10 10 30 "" 2450}}
checkEq "sidelines: nothing as good falls back to the main move" \
    [pick sidelines $rows] {e4 {{StyleFallback 1}}}
set k [::obuilder::bayesScore {games 50 w 30 d 10 l 10} w 0.5 50]
check "the bayesian score shrinks to the prior" {[near $k 0.6]}

# Sharp: decisive results, a score that holds.
checkEq "sharp: fewer draws" [lindex [pick sharp {{e4 800 300 400 100} {d4 200 100 20 80}}] 0] d4
checkEq "sharp: but not with a losing score" [lindex [pick sharp {{e4 800 300 400 100} {d4 200 60 20 120}}] 0] e4

# Gambits: 1.e4 e5 2.Nf3 Nc6 3.Bc4 Bc5 4.b4 Bxb4 5.c3 leaves White a pawn down.
set G [fenAfter $START {e2e4 e7e5 g1f3 b8c6 f1c4 f8c5}]
proc gambitRows {G evansScore} {
    reset
    set c3 [fenAfter $G c2c3]
    set b4 [fenAfter $G b2b4]
    row theory {} [list [list c3 600 300 150 150 $c3] [list b4 100 [expr {int(100 * $evansScore)}] 0 [expr {100 - int(100 * $evansScore)}] $b4]]
    row all {} [list [list c3 600 300 150 150 $c3] [list b4 100 50 0 50 $b4]]
    chain c3 $c3 {{Nf6 g8f6} {d3 d2d3} {d6 d7d6}}
    chain b4 $b4 {{Bxb4 c5b4} {c3 c2c3} {Ba5 b4a5}}
}
gambitRows $G 0.5
set r [build {style gambits pCutoff 0.01 minGames 5 minGamesMine 5 maxPly 1} $G]
checkEq "gambits: the move that gives a pawn" [kidsSan $r {}] b4
gambitRows $G 0.3
set r [build {style gambits pCutoff 0.01 minGames 5 minGamesMine 5 maxPly 1} $G]
checkEq "gambits: not when it scores too little" [kidsSan $r {}] c3
checkEq "... and the fallback is noted" [dict get $r notes] {{StyleFallback 1}}

# Solid: 1.e4 e5 2.Nf3 Nc6 3.Bb5 a6 4.Bxc6 dxc6 trades a bishop for a knight.
set R [fenAfter $START {e2e4 e7e5 g1f3 b8c6 f1b5 a7a6}]
reset
set ba4 [fenAfter $R b5a4]
set bxc6 [fenAfter $R b5c6]
row theory {} [list [list Ba4 800 320 240 240 $ba4] [list Bxc6 150 45 60 45 $bxc6]]
row all {} [list [list Ba4 800 320 240 240 $ba4] [list Bxc6 150 45 60 45 $bxc6]]
chain Ba4 $ba4 {{Nf6 g8f6} {O-O e1g1} {Be7 f8e7}}
chain Bxc6 $bxc6 {{dxc6 d7c6} {O-O e1g1} {f6 f7f6}}
set r [build {style solid pCutoff 0.01 minGames 5 minGamesMine 5 maxPly 1} $R]
checkEq "solid: the exchange line with more draws" [kidsSan $r {}] Bxc6
set r [build {style main pCutoff 0.01 minGames 5 minGamesMine 5 maxPly 1} $R]
checkEq "main lines would play Ba4" [kidsSan $r {}] Ba4
checkEq "... and Main lines have no references" [kidsSan $r {} ref] {}

# A style's own pick says so, and the main move follows as a reference.
set r [build {style solid pCutoff 0.01 minGames 5 minGamesMine 5 maxPly 1} $R]
set nodes [dict get $r nodes]
proc commentAt {r path} {
    set n [nodeAt $r $path]
    return [join [::obuilder::nodeComments [dict get $r nodes] [dict get $n id] [dict get $r params] {}] "; "]
}
checkEq "the style's pick is commented" [commentAt $r Bxc6] {Style: Solid}
checkEq "the main move is a reference" [kidsSan $r {} ref] Ba4
checkEq "... with its score and games" [commentAt $r Ba4] {Main lines: 55%, 800 games}
checkEq "... and it is not grown" [kidsSan $r Ba4] {}
checkEq "references are not lines" [dict get [::obuilder::summary $r] lines] 1
check "the reference is written after it, as a variation" \
    {[string first "< Ba4 \{Main lines: 55%, 800 games\} <" [written $r]] >= 0}
set r [build {style solid pCutoff 0.01 minGames 5 minGamesMine 5 maxPly 1} $R]
check "a translated label is used" \
    {[string first "\{Solido\}" [written $r {styled Solido}]] >= 0}

# The engine's best, when it is neither the pick nor the main move.
reset
set rows {{e4 800 300 400 100} {d4 200 100 20 80} {c4 100 40 30 30 "" 2400 2400 c2c4}}
row theory {} $rows
row all {} $rows
set DB(eval,[::obuilder::fenKey [fenOf {}]]) {{c2c4 80} {e2e4 30}}
set over {style sharp pCutoff 0.01 minGames 5 minGamesMine 5 maxPly 1}
set r [build $over]
checkEq "sharp picks d4, main and best follow" [list [kidsSan $r {}] [kidsSan $r {} ref]] {d4 {e4 c4}}
checkEq "the engine's best is commented" [commentAt $r c4] \
    {Engine's best: +0.8, 0.5 ahead of the next move at depth 40}
set evalDepth 20
checkEq "not from a shallow evaluation" [kidsSan [build $over] {} ref] e4
set evalDepth 40
set DB(eval,[::obuilder::fenKey [fenOf {}]]) {{c2c4 50} {e2e4 30}}
checkEq "not when the second line is close" [kidsSan [build $over] {} ref] e4

# The best over the board: its players beat their rating by otbMargin more
# than the others' players, over otbGames games.
reset
set rows {{e4 800 300 400 100} {d4 200 100 20 80} {c4 100 40 30 30 "" 2550 2400}}
row theory {} $rows
row all {} $rows
set r [build [dict merge $over {cloudEval 0}]]
checkEq "the OTB best follows" [kidsSan $r {} ref] {e4 c4}
checkEq "... with its gain and games" [commentAt $r c4] \
    {Best over the board: scores 20% more than the players' ratings predict, compared with the other moves (100 games)}
checkEq "not over too few games" [kidsSan [build [dict merge $over {cloudEval 0 otbGames 101}]] {} ref] e4
checkEq "not by a small margin" [kidsSan [build [dict merge $over {cloudEval 0 otbMargin 151}]] {} ref] e4

checkEq "opposite wings" [::obuilder::oppositeCastling "2kr3r/8/8/8/8/8/8/6K1 w - - 0 1"] 1
checkEq "same wing" [::obuilder::oppositeCastling "6k1/8/8/8/8/8/8/6K1 w - - 0 1"] 0

# ------------------------------------------------------------------ book ----
proc pickBook {style rows book {kind obr}} {
    reset
    row theory {} $rows
    row all {} $rows
    set ::DB(book,) [lmap b $book { linsert $b 4 $kind }]
    set r [build [list style $style pCutoff 0.01 minGames 5 minGamesMine 5 maxPly 1 book x.$kind]]
    return [kidsSan $r {}]
}
set rows {{e4 800 360 160 280 "" 2400} {d4 150 70 28 52 "" 2400} {b3 50 30 10 10 "" 2450}}
checkEq "a red book move is never chosen" [pickBook main $rows {{e4 0 red 10} {d4 0 green 5}}] d4
checkEq "nor a ?! move" [pickBook main $rows {{e4 6 green 10} {d4 0 green 5}}] d4
checkEq "a book without the position changes nothing" [pickBook main $rows {}] e4
checkEq "sidelines: an OBR book that has the position decides (b3 not green)" \
    [pickBook sidelines $rows {{e4 0 green 10} {d4 5 blue 5} {b3 0 "" 1}}] d4
checkEq "sidelines: ... and a green side line wins" \
    [pickBook sidelines $rows {{e4 0 green 10} {d4 0 "" 5} {b3 0 green 1}}] b3
checkEq "sidelines: a Polyglot book does not judge, the bayesian score decides" \
    [pickBook sidelines $rows {{e4 0 "" 10} {d4 0 "" 5}} bin] b3

# The book closes a line the database cannot.
reset
row all {} {{e4 900 0 0 0}}
row all e4 {{e5 600 0 0 0}}
set DB(book,e4\ e5) {{Nf3 0 green 50} {Bc4 0 green 80} {Qh5 2 red 99}}
set r [build {pCutoff 0.1 minGames 5 minGamesMine 5 book x.obr}]
checkEq "the closing move comes from the book: green, then by weight" [kidsSan $r {e4 e5}] Bc4
set out [written $r {book "book move"}]
check "... and says so" {[string first "Bc4 \{book move\}" $out] >= 0}
set DB(book,e4\ e5) {{Bc4 0 "" 80} {d4 0 blue 99} {Nf3 0 green 50} {Nc3 0 green 40}}
checkEq "... whatever order the book has them in" \
    [kidsSan [build {pCutoff 0.1 minGames 5 minGamesMine 5 book x.obr}] {e4 e5}] Nf3
set DB(book,e4\ e5) {{Qh5 2 red 99}}
checkEq "a line does not end with a move the book marks as bad" \
    [kidsSan [build {pCutoff 0.1 minGames 5 minGamesMine 5 book x.obr}] {e4 e5}] {}
set r [build {pCutoff 0.1 minGames 5 minGamesMine 5}]
checkEq "without a book the line ends on the reply" [kidsSan $r {e4 e5}] {}

# ------------------------------------------------------------ model game ----
proc g {w we b be date res moves} {
    return [dict create white $w welo $we black $b belo $be date $date \
        result $res moves $moves]
}
# The name of White in the game picked for `color` among rows of g's arguments.
proc picked {color args} {
    set m [::obuilder::pickModel [lmap r $args { g {*}$r }] $color]
    return [expr {$m eq "" ? "" : [dict get $m white]}]
}
set draw {A 2700 B 2700 2020.01.01 1/2-1/2 30}
set won {C 2500 D 2500 2021.01.01 1-0 40}
set lost {E 2800 F 2800 2024.01.01 0-1 50}
checkEq "a win is preferred to a stronger draw" [picked w $draw $won $lost] C
checkEq "for Black, Black's win" [picked b $draw $won $lost] E
checkEq "... also to a more recent one between much stronger players" \
    [picked w {A 2750 B 2750 2026.01.01 1/2-1/2 50} {C 2450 D 2450 2015.01.01 1-0 40}] C
checkEq "no win: the draw" [picked w $draw $lost] A
checkEq "never a loss" [picked w $lost] ""
checkEq "a draw of masters is preferred to a beginner's win" \
    [picked w $draw {G 1500 H 1480 2021.01.01 1-0 40}] A
checkEq "of two alike the most recent" \
    [picked w {A 2600 B 2600 2023.05.01 1-0 30} {C 2600 D 2600 2023.06.01 1-0 40}] C
checkEq "a recent game is preferred to a stronger old one" \
    [picked w {A 2700 B 2650 1984.01.01 1-0 40} {C 2500 D 2480 2022.01.01 1-0 40}] C
checkEq "... unless the players are much weaker" \
    [picked w {A 2700 B 2650 1984.01.01 1-0 40} {C 1900 D 1900 2022.01.01 1-0 40}] A
checkEq "my side's player counts more than the opponent" \
    [picked w {A 2500 B 2600 2020.01.01 1-0 40} {C 2600 D 2500 2020.01.01 1-0 40}] C
checkEq "... for Black too" \
    [picked b {A 2500 B 2600 2020.01.01 0-1 40} {C 2600 D 2500 2020.01.01 0-1 40}] A
checkEq "a much stronger player's win shows less than one between equals" \
    [picked w {A 2800 B 2300 2020.01.01 1-0 40} {C 2600 D 2590 2020.01.01 1-0 40}] C
checkEq "an opponent without a rating, as in a simultaneous display, is a weak one" \
    [picked w {A 2851 B 0 2020.01.01 1-0 40} {C 2400 D 2400 2020.01.01 1-0 40}] C
checkEq "without ratings the date still decides" \
    [picked w {A 0 B 0 1930.01.01 1-0 40} {C 0 D "" 1960.??.?? 1-0 40} {E 0 F 0 ????.??.?? 0-1 40}] C
checkEq "an unknown date is an old one" \
    [picked w {A 2600 B 2600 ????.??.?? 1-0 40} {C 2500 D 2500 2020.01.01 1-0 40}] C
checkEq "a game over in the opening shows nothing" \
    [picked w {A 2600 B 2600 2020.01.01 1-0 12} {C 2500 D 2500 2020.01.01 1-0 40}] C
checkEq "the model game's text" [::obuilder::modelText [g Carlsen 2837 So 2745 2025.03.01 1-0 75]] \
    "Carlsen 2837 - So 2745, 2025 1-0 (75)"
checkEq "... without Elo" [::obuilder::modelText [g X 0 Y "" 2025.??.?? 1/2-1/2 0]] "X - Y, 2025 1/2-1/2"

reset
row all {} {{e4 900 0 0 0}}
row all e4 {{e5 600 0 0 0}}
row all {e4 e5} {{Nf3 500 0 0 0}}
set DB(model,e4\ e5\ Nf3) [list [g Kasparov 2800 Karpov 2750 1990.01.01 1-0 41]]
set r [build {pCutoff 0.1 minGames 5 minGamesMine 5}]
set out [written $r]
check "the model game closes the line" {[string first "Nf3 \{Kasparov 2800 - Karpov 2750, 1990 1-0 (41)\}" $out] >= 0}
set r [build {pCutoff 0.1 minGames 5 minGamesMine 5 modelGames 0}]
check "... unless switched off" {[string first Kasparov [written $r]] < 0}

# ------------------------------------------------------- cloud evaluation ----
set p [::obuilder::params tournament]
set ::obuilder::P $p
checkEq "equal" [::obuilder::evalNag 20] 10
checkEq "a slight edge for White" [::obuilder::evalNag 60] 14
checkEq "a clear edge for Black" [::obuilder::evalNag -160] 17
checkEq "winning for White" [::obuilder::evalNag 300] 18

# Sidelines with an evaluation: within evalMargin of the best line wins,
# whatever the bayesian score says.
proc pickEval {style rows pvs {more {}}} {
    reset
    row theory {} $rows
    row all {} $rows
    set ::DB(eval,[::obuilder::fenKey [fenOf {}]]) $pvs
    uplevel 1 $more
    set r [build [list style $style pCutoff 0.01 minGames 5 minGamesMine 5 maxPly 1]]
    return [kidsSan $r {}]
}
proc urow {san uci g w d l {perf 2400}} { return [list $san $g $w $d $l "" $perf] }
set rows {{e4 800 360 160 280 "" 2400} {d4 150 40 28 82 "" 2400} {b3 50 10 10 30 "" 2300}}
# The synthetic moves carry no UCI, so the evaluation of the position after
# each move is used: minus the opponent's best line there.
proc evalAfter {san cp} { set ::DB(eval,[::obuilder::fenKey [fenOf [list $san]]]) [list [list x $cp]] }
checkEq "sidelines: a move the evaluation finds as good is taken" \
    [pickEval sidelines $rows {{e2e4 30}} { evalAfter d4 -10 ; evalAfter b3 100 }] d4
checkEq "sidelines: one 0.6 worse is not" \
    [pickEval sidelines $rows {{e2e4 30}} { evalAfter d4 30 ; evalAfter b3 100 }] e4

# Gambits: not when the evaluation says it is worse than gambitEval.
gambitRows $G 0.5
set ::DB(eval,[::obuilder::fenKey [fenAfter $G b2b4]]) {{c5b4 150}}
set r [build {style gambits pCutoff 0.01 minGames 5 minGamesMine 5 maxPly 1} $G]
checkEq "gambits: an unsound gambit is refused" [kidsSan $r {}] c3
set ::DB(eval,[::obuilder::fenKey [fenAfter $G b2b4]]) {{c5b4 40}}
set r [build {style gambits pCutoff 0.01 minGames 5 minGamesMine 5 maxPly 1} $G]
checkEq "gambits: a sound one is kept" [kidsSan $r {}] b4

# End of line: an evaluation NAG for the position the line ends in, and a
# closing move from the evaluation where nothing else has one.
reset
row all {} {{e4 900 0 0 0}}
row all e4 {{e5 600 0 0 0}}
set ::DB(eval,[::obuilder::fenKey [fenOf {e4 e5}]]) {{g1f3 40}}
set ::DB(play,g1f3) [list Nf3 [fenOf {e4 e5 Nf3}]]
set ::DB(eval,[::obuilder::fenKey [fenOf {e4 e5 Nf3}]]) {{b8c6 -60}}
set r [build {pCutoff 0.1 minGames 5 minGamesMine 5}]
checkEq "the closing move comes from the evaluation" [kidsSan $r {e4 e5}] Nf3
set out [written $r {eval "engine"}]
check "... marked, with the line's evaluation NAG (+0.6 for White: \$14)" \
    {[string first "Nf3 \$14 \{engine\}" $out] >= 0}
check "every leaf was prefetched before the NAGs were read" \
    {[lsearch $::evalLog "prefetch [::obuilder::fenKey [fenOf {e4 e5 Nf3}]]"] >= 0}
set evalLog {}
set r [build {pCutoff 0.1 minGames 5 minGamesMine 5 cloudEval 0}]
checkEq "with the evaluation off nothing is asked" [list [kidsSan $r {e4 e5}] $::evalLog] [list {} {}]

# A line that ends in a transposition: the symbol of the shared position, also
# when that is developed elsewhere and has no symbol there.
twoRoads
row all {e4 B y A x} {{c 260 90 80 90}}
row all {e4 B y A x c} {{m 260 90 80 90}}
set ::DB(eval,[::obuilder::fenKey {PP b - - 0 4}]) {{x -160}}
set r [build {pCutoff 0.2 minGames 5 minGamesMine 5 maxPly 7}]
checkEq "a line that ends in a transposition has its evaluation" \
    [list [dict get [nodeAt $r {e4 B y A x}] kind] [dict get [nodeAt $r {e4 B y A x}] nags]] {transpos 16}
checkEq "... and the line that goes on from there does not" [dict get [nodeAt $r {e4 A x B y}] nags] {}
set stops 0
rename prov provGoing
proc prov {op args} {
    if {$op eq "progress" && [dict get [lindex $args 0] done] > 0.7 && [incr ::stops]} { return 0 }
    return [provGoing $op {*}$args]
}
checkEq "Cancel works during the last evaluations" \
    [list [dict get [build {pCutoff 0.2 minGames 5 minGamesMine 5 maxPly 7}] status] $stops] {cancelled 1}
rename prov {}
rename provGoing prov

set evalDownMode 1
set r [build {pCutoff 0.1 minGames 5 minGamesMine 5}]
set evalDownMode 0
checkEq "no answer from the service: the build ends, and says so" \
    [list [dict get $r status] [dict get $r notes]] {done EvalDown}

# ------------------------------------------------------ which games count ----
# X is common among all the games and rare among the recent ones of the
# expected opponents ("current"); Y is the other way round.
reset
row all {} {{e4 1000 400 300 300}}
row all e4 {{e5 600 200 200 200} {X 300 100 100 100} {Y 100 40 20 40}}
row current e4 {{e5 200 80 40 80} {Y 200 80 40 80}}
set over {pCutoff 0.15 minGames 5 minGamesMine 5 maxLines 10 cloudEval 0 rareShare 0}
set r [build $over]
checkEq "the current games decide which replies enter" [kidsSan $r e4] {e5 Y}
check "... and their p, with all the games as 50 more" \
    {[near [dict get [nodeAt $r {e4 Y}] p] [expr {(200 + 50 * 0.1) / 450}]]}
row current e4 {{Y 2 1 0 1}}
checkEq "a couple of them only corrects the whole database" [kidsSan [build $over] e4] {e5 X}
row current e4 {{Y 10 4 2 4}}
checkEq "... and a dozen can bring in what is catching on" [kidsSan [build $over] e4] {e5 X Y}
unset DB(current,e4)
checkEq "without current games all of them count" [kidsSan [build $over] e4] {e5 X}
# Below the threshold the line goes on with the reply played most now.
row current e4 {{Y 600 200 200 200} {e5 400 100 200 100}}
checkEq "the line goes on with today's main reply" \
    [kidsSan [build [dict merge $over {pCutoff 0.7}]] e4] Y

# ------------------------------------------------------ critical replies ----
# 1.e4 and then X, a reply below the threshold (5% of all games, 2 of the
# 47 current ones) but above critFloor * pCutoff.
set START "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"
proc critBase {x {mine {{Nf3 30 15 10 5} {d4 20 4 6 10}}}} {
    reset
    row all {} {{e4 1000 400 300 300}}
    row all e4 [list {e5 600 200 200 200} {c5 300 100 100 100} $x]
    row current e4 {{e5 20 7 7 6} {c5 25 8 8 9} {X 2 1 0 1}}
    row all {e4 X} $mine
}
set cover {pCutoff 0.1 minGames 5 minGamesMine 5 maxLines 10 criticals 1 cloudEval 1}
proc critComment {r} {
    set n [nodeAt $r {e4 X}]
    if {$n eq ""} { return <none> }
    return [join [::obuilder::nodeComments [dict get $r nodes] [dict get $n id] [dict get $r params] \
        {}] "; "]
}

critBase {X 50 10 10 30 {} 1700 1500}
set r [build $cover]
checkEq "a trap enters below the threshold" [kidsSan $r e4] {e5 c5 X}
checkEq "a trap is marked" [critComment $r] {Tricky: its players score 200 Elo above their rating}
checkEq "the trap's answer is my best scoring move" [kidsSan $r {e4 X}] Nf3
row all e4 {{e5 600 200 200 200} {c5 300 100 100 100} {X 50 10 10 30 "" 2600} {Y 45 10 10 25 "" 2600} {Z 40 10 10 20 "" 2600}}
foreach m {Y Z} { set DB(all,e4\ $m) $DB(all,e4\ X) }
unset DB(current,e4)
checkEq "at most critPerNode of them at a position, the likeliest" [kidsSan [build $cover] e4] {e5 c5 X Y}
checkEq "... and maxCriticals in the file" [kidsSan [build [dict merge $cover {maxCriticals 1}]] e4] {e5 c5 X}
checkEq "a critical line is short" [kidsSan $r {e4 X Nf3}] {}
set r [build [dict merge $cover {criticals 0}]]
checkEq "critical replies can be turned off" [kidsSan $r e4] {e5 c5}

critBase {X 50 10 10 30 {} 1500 1500} {{d4 30 6 6 18} {Nf3 20 14 2 4}}
set r [build $cover]
checkEq "the natural answer fails" [critComment $r] {Tricky: the natural d4 scores 30%, Nf3 75%}
checkEq "a better answer is given" [kidsSan $r {e4 X}] Nf3
foreach {label mine} {
    "a low score alone is not tricky: Black's main lines have one" {{d4 30 6 6 18} {Nf3 20 5 4 11}}
    "a better answer alone is not either, when the natural one does well" {{d4 30 17 6 7} {Nf3 20 18 0 2}}
    "... nor is a better answer with few games" {{d4 30 6 6 18} {Nf3 10 8 0 2}}
    "... nor a natural answer with few games" {{d4 12 2 2 8} {Nf3 10 8 0 2}}
} {
    critBase {X 50 10 10 30 {} 1500 1500} $mine
    checkEq $label [kidsSan [build $cover] e4] {e5 c5}
}

critBase {X 50 10 10 30 {} 1500 1500}
set xkey [::obuilder::fenKey [fenOf {e4 X}]]
set DB(eval,$xkey) {{g1f3 50 {g1f3 g8f6}} {d2d4 -250}}
set DB(play,g1f3) [list Nf3 [fenOf {e4 X Nf3}]]
set r [build $cover]
checkEq "only one move holds" [critComment $r] {Tricky: only Nf3 holds}
checkEq "the only move is the answer" [kidsSan $r {e4 X}] Nf3
critBase {X 50 10 10 30 {} 1500 1500}
set DB(eval,$xkey) {{g1f3 50 {g1f3 g8f6}} {d2d4 -150}}
set DB(play,g1f3) [list Nf3 [fenOf {e4 X Nf3}]]
set r [build $cover]
checkEq "a small gap is no only move" [kidsSan $r e4] {e5 c5}
critBase {X 50 10 10 30 {} 1500 1500 d8f3}
set DB(eval,$xkey) {{g1f3 50 {g1f3 g8f6}} {d2d4 -250}}
set DB(play,g1f3) [list Nf3 [fenOf {e4 X Nf3}]]
checkEq "a recapture is no only move" [kidsSan [build $cover] e4] {e5 c5}

# A mistake: real FENs, so that material and hanging pieces can be read.
# The win is quick (a rook after three plies) and not a hanging piece.
set XFEN $START
set FEN1 "rnbqkbnr/pppppppp/8/8/8/P7/1PPPPPPP/RNBQKBNR b KQkq - 0 1"
set FEN2 "rnbqkbnr/1ppppppp/p7/8/8/P7/1PPPPPPP/RNBQKBNR w KQkq - 0 2"
set FEN3 "rnbqkbn1/1ppppppp/p7/8/8/PP6/2PPPPPP/RNBQKBNR b KQq - 0 2"
proc errorBase {} {
    critBase [list X 50 10 10 30 $::XFEN 1500 1500]
    set ::DB(eval,[::obuilder::fenKey $::XFEN]) {{a2a3 300 {a2a3 a7a6 b2b3}} {g1f3 280}}
    set ::DB(play,a2a3) [list a3 $::FEN1]
    set ::DB(play,a7a6) [list a6 $::FEN2]
    set ::DB(play,b2b3) [list b3 $::FEN3]
}
errorBase
set r [build $cover]
checkEq "a non-trivial quick win is kept" [critComment $r] {Mistake: punish it (+3.0)}
checkEq "... and the mistake is marked as a worse move" [dict get [nodeAt $r {e4 X}] nags] 143
checkEq "the line runs to the clear advantage" [kidsSan $r {e4 X a3 a6}] b3
checkEq "and stops there" [kidsSan $r {e4 X a3 a6 b3}] {}
# Its moves have no shares: the comment on the replies must not look for them.
check "and can be written" {[string match "*X*a3 a6 b3*" [written $r]]}
errorBase
set DB(eval,[::obuilder::fenKey $XFEN]) {{a2a3 300 {a2a3 a7a6 b2b4}} {g1f3 280}}
set DB(play,b2b4) [list b4 "rnbqkbnr/1ppppppp/p7/8/1P6/P7/2PPPPPP/RNBQKBNR b KQkq - 0 2"]
set r [build $cover]
checkEq "a slow advantage is left out" [kidsSan $r e4] {e5 c5}
# A mate is quick only within quickPlies: in 2 the line runs to it, in 20 it
# is a slow advantage like any other.
errorBase
set DB(eval,[::obuilder::fenKey $XFEN]) {{a2a3 99800 {a2a3 a7a6 b2b3}} {g1f3 99000}}
set r [build $cover]
checkEq "a quick mate is worth punishing" [critComment $r] {Mistake: punish it (#2)}
checkEq "... down to the mate" [kidsSan $r {e4 X a3 a6}] b3
errorBase
set DB(eval,[::obuilder::fenKey $XFEN]) {{a2a3 98000 {a2a3 a7a6 b2b4}} {g1f3 97900}}
set DB(play,b2b4) [list b4 "rnbqkbnr/1ppppppp/p7/8/1P6/P7/2PPPPPP/RNBQKBNR b KQkq - 0 2"]
checkEq "a mate in 20 is not quick" [kidsSan [build $cover] e4] {e5 c5}
checkEq "a mate for Black, from White's view" [::obuilder::evalText 99700 b] "#-3"
# A trivial one: the queen on h4 hangs to the knight.
set HFEN "rnb1kbnr/pppppppp/8/8/7q/5N2/PPPPPPPP/RNBQKB1R w KQkq - 0 1"
critBase [list X 50 10 10 30 $HFEN 1500 1500]
set DB(eval,[::obuilder::fenKey $HFEN]) {{f3h4 900 {f3h4}} {d2d4 850}}
set DB(play,f3h4) [list Nxh4 "rnb1kbnr/pppppppp/8/8/7N/8/PPPPPPPP/RNBQKB1R b KQkq - 0 1"]
set r [build $cover]
checkEq "a trivial win is left out" [kidsSan $r e4] {e5 c5}
# The same, sharp: few games and decisive results.
critBase [list X 20 10 0 10 $HFEN 1500 1500]
set DB(eval,[::obuilder::fenKey $HFEN]) {{f3h4 900 {f3h4}} {d2d4 850}}
set DB(play,f3h4) [list Nxh4 "rnb1kbnr/pppppppp/8/8/7N/8/PPPPPPPP/RNBQKB1R b KQkq - 0 1"]
set r [build [dict merge $cover {pCutoff 0.05}]]
checkEq "a sharp position after the refutation is kept" [lindex [split [critComment $r] :] 0] Mistake

# ----------------------------------------------- moves the book marks as bad ----
# Never my move where another will do: as first choice, as an alternative, as
# the last move of a line.
set over {pCutoff 0.01 minGames 5 minGamesMine 5 maxPly 3 cloudEval 0 book x.obr}
reset
row all {} {{e4 600 100 100 400} {d4 300 50 50 200}}
row book {} {{e4 4 red 1}}
checkEq "a low score does not bring a bad move back" [kidsSan [build $over] {}] d4
row all {} {{d4 600 300 200 100} {e4 300 150 100 50}}
checkEq "nor do the alternatives" [kidsSan [build [dict merge $over {myAlternatives 1}]] {}] d4
reset
row all {} {{e4 900 400 300 200}}
row all e4 {{e5 900 300 300 300}}
row all {e4 e5} {{Nf3 600 300 200 100} {Bc4 300 150 100 50} {a3 1 1 0 0}}
set over [dict merge $over {maxPly 2}]
row book {e4 e5} {{Nf3 4 red 1}}
checkEq "nor does the last move of a line" [kidsSan [build $over] {e4 e5}] Bc4
row book {e4 e5} {{Nf3 4 red 1} {Bc4 4 red 1} {d4 0 green 1}}
checkEq "... which is the book's before one played once" [kidsSan [build $over] {e4 e5}] d4
row book {e4 e5} {{Nf3 4 red 1} {Bc4 4 red 1}}
checkEq "with nothing else the most played one ends the line" [kidsSan [build $over] {e4 e5}] Nf3

# ------------------------------------------------- common, but not for you ----
# X is 8 % of all the games and 1 of 400 of these opponents' recent ones.
proc rareBase {{x 1}} {
    reset
    row all {} {{e4 1000 400 300 300}}
    row all e4 {{e5 600 200 200 200} {c5 320 110 100 110} {X 80 20 20 40}}
    row current e4 [list {e5 240 80 80 80} [list c5 [expr {160 - $x}] 50 50 59] [list X $x 0 0 $x]]
    row all {e4 X} {{d4 50 20 10 20} {Nf3 30 10 10 10}}
    row all {e4 X d4} {{a6 50 20 10 20}}
}
set rare {pCutoff 0.05 minGames 5 minGamesMine 5 criticals 0 cloudEval 0}
rareBase
set r [build $rare]
checkEq "a common reply these opponents do not play is shown" [kidsSan $r e4] {e5 c5 X}
checkEq "... with my most played answer" [kidsSan $r {e4 X}] d4
checkEq "... and no more" [kidsSan $r {e4 X d4}] {}
checkEq "... and says why it is left out" \
    [::obuilder::nodeComments [dict get $r nodes] [dict get [nodeAt $r {e4 X}] id] [dict get $r params] {}] \
    {{Rare at your level: 0.2% of recent games at 2000-2400, 8.0% of all games}}
check "... and is not among the replies to prepare" {![string match "*X 8%*" [written $r]] && [string match "*e5 60%, c5 32%*" [written $r]]}
rareBase 0
checkEq "... never met is 0 %" [lindex [dict get [nodeAt [build $rare] {e4 X}] comment] 0] {say rareLevel 0.0 2000 2400 8.0}
rareBase
checkEq "with every opponent it is only rare now" \
    [lindex [dict get [nodeAt [build [dict merge $rare {oppElo 0}]] {e4 X}] comment] 0] {say rareNow 0.2 8.0}
checkEq "it can be turned off" [kidsSan [build [dict merge $rare {rareShare 0}]] e4] {e5 c5}
checkEq "a reply uncommon in the whole base is not shown" [kidsSan [build [dict merge $rare {rareShare 0.1}]] e4] {e5 c5}
checkEq "nor one that would not enter anyway" [kidsSan [build [dict merge $rare {pCutoff 0.1}]] e4] {e5 c5}
checkEq "nor one missing from too few recent games" [kidsSan [build [dict merge $rare {rareGames 40}]] e4] {e5 c5}
rareBase 12
checkEq "nor one these opponents do play at times" [kidsSan [build $rare] e4] {e5 c5}
rareBase
set DB(model,e4\ X\ d4) [list [g A 2500 B 2500 2024.01.01 1-0 30]]
checkEq "it gets no model game" [dict get [nodeAt [build $rare] {e4 X d4}] comment] {}
check "its games are given back" {"forget e4 X" in $::asked}
rareBase
row all e4 {{e5 600 200 200 200} {c5 320 110 100 110} {X 80 20 20 40 "" 2600}}
set r [build [dict merge $rare {criticals 1 critFloor 0.1}]]
checkEq "a tricky one is shown once" [kidsSan $r e4] {e5 c5 X}
checkEq "... as tricky" [critComment $r] {Tricky: its players score 200 Elo above their rating}
rareBase
row all e4 {{e5 920 320 300 300} {X 80 20 20 40}}
row current e4 {{e5 399 130 130 139} {X 1 0 0 1}}
set r [build $rare]
checkEq "beside a single reply too" [kidsSan $r e4] {e5 X}
check "... which needs no shares" {![string match "*e5 92%*" [written $r]]}
rareBase
row all e4 {{X 800 200 200 400} {e5 200 60 60 80}}
row current e4 {{e5 200 60 60 80} {c5 200 60 60 80}}
checkEq "a line that ends does not go on with one" [kidsSan [build [dict merge $rare {pCutoff 0.75 extendMain 0}]] e4] {}

# ---------------------------------------------------- games to continue ----
# Below the threshold a line goes on only while the next reply has
# minGamesMine games.
reset
row all {} {{e4 1000 400 300 300}}
row all e4 {{e5 1000 300 400 300}}
row all {e4 e5} {{Nf3 1000 400 300 300}}
row all {e4 e5 Nf3} {{Nc6 40 10 20 10} {Nf6 4 1 2 1}}
row all {e4 e5 Nf3 Nc6} {{Bb5 40 10 20 10}}
row all {e4 e5 Nf3 Nc6 Bb5} {{a6 12 3 6 3}}
set over {pCutoff 0.95 minGames 3 minGamesMine 3 maxPly 10 cloudEval 0}
checkEq "a line runs on while replies have games" [kidsSan [build $over] {e4 e5 Nf3 Nc6 Bb5}] a6
checkEq "... and stops below minGamesMine" [kidsSan [build [dict merge $over {minGamesMine 20}]] {e4 e5 Nf3 Nc6 Bb5}] {}
checkEq "... where it still has enough" [kidsSan [build [dict merge $over {minGamesMine 20}]] {e4 e5 Nf3}] Nc6
set over [dict merge $over {pCutoff 0.01 minGames 20}]
checkEq "a second reply needs minGames games, the most played does not" \
    [list [kidsSan [build $over] {e4 e5 Nf3}] [kidsSan [build $over] {e4 e5 Nf3 Nc6 Bb5}] \
    [kidsSan [build [dict merge $over {minGames 4}]] {e4 e5 Nf3}]] {Nc6 a6 {Nc6 Nf6}}

# extendFloor: every reply is a coin toss, so p halves at each. From the
# common c5 (p 0.8) the line runs longer than from the rare e5 (p 0.2).
reset
row all {} {{e4 1000 400 300 300}}
row all e4 {{c5 800 300 200 300} {e5 200 60 80 60}}
foreach first {c5 e5} {
    set path [list e4 $first]
    foreach {mine a b} {Nf3 d6 Nc6 d4 a6 b6 Be2 h6 g6 O-O Rb8 Rg8 Re1 Kh8 Kf8} {
        row all $path [list [list $mine 100 40 20 40]]
        lappend path $mine
        row all $path [list [list $a 100 40 20 40] [list $b 100 40 20 40]]
        lappend path $a
    }
}
proc lineLen {r first} {
    set n 0
    dict for {id x} [dict get $r nodes] {
        if {[lindex [dict get $x path] 1] eq $first && [dict get $x ply] > $n} { set n [dict get $x ply] }
    }
    return $n
}
set over {pCutoff 0.15 minGames 3 minGamesMine 3 maxPly 12 maxLines 2 cloudEval 0}
set r [build [dict merge $over {extendFloor 0.25}]]
checkEq "a line stops once p is under the floor" [list [lineLen $r c5] [lineLen $r e5]] {11 7}
set r [build [dict merge $over {extendFloor 0}]]
checkEq "without a floor both run to the maximum depth" [list [lineLen $r c5] [lineLen $r e5]] {12 12}

# -------------------------------------------- replies strong players avoid ----
# c5 has 30% of all the games. $143 when the strong opponents play it a
# tenth as often or less; neither a low score nor a book's mark does it.
proc avoidedNags {strong {c5 {c5 300 100 100 100}} {over {}}} {
    reset
    row all {} {{e4 1000 400 300 300}}
    row all e4 [list {e5 700 250 200 250} $c5]
    row strong e4 $strong
    row book e4 {{e5 0 green 1} {c5 2 "" 1}}
    set r [build [dict merge {pCutoff 0.01 minGames 5 minGamesMine 5 maxPly 2 cloudEval 0} $over]]
    return [dict get [nodeAt $r {e4 c5}] nags]
}
checkEq "a reply strong players avoid is marked" [avoidedNags {{e5 197} {c5 3}}] 143
checkEq "... also when none of them plays it" [avoidedNags {{e5 200}}] 143
checkEq "one they play less often is not" [avoidedNags {{e5 190} {c5 10}}] {}
checkEq "a low score is no reason" [avoidedNags {{e5 140} {c5 60}} {c5 300 200 50 50 "" 2200 2400}] {}
checkEq "too few strong games say nothing" [avoidedNags {{e5 60}}] {}
checkEq "no strong games say nothing" [avoidedNags {}] {}
checkEq "a reply the book marks ? is not marked for that" \
    [avoidedNags {{e5 140} {c5 60}} {c5 300 100 100 100} {book x.obr}] {}

# ---------------------------------------------------------------- cancel ----
reset
row all {} {{e4 900 0 0 0}}
row all e4 {{e5 600 0 0 0}}
set keepGoing 0
set r [build {pCutoff 0.1 minGames 5}]
set keepGoing 1
checkEq "cancel stops the build" [dict get $r status] cancelled
checkEq "nothing was asked of the database" $calls(moves) 0
# Pressed while the last evaluation is awaited: nobody asks after that one.
trace add execution ::obuilder::addEvalNags leave {apply {{args} { set ::keepGoing 0 }}}
set r [build {pCutoff 0.1 minGames 5}]
trace remove execution ::obuilder::addEvalNags leave {apply {{args} { set ::keepGoing 0 }}}
set keepGoing 1
checkEq "... also at the very end" [dict get $r status] cancelled

puts "$checks checks, $fails failures"
exit [expr {$fails > 0}]
