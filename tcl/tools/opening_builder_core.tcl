### opening_builder_core.tcl: Opening Builder - a repertoire skeleton from a position.
### Copyright (C) 2026 Tommaso Bergamasco
### SPDX-License-Identifier: GPL-2.0-or-later
###
### Pure Tcl: no Tk and no sc_* commands, so the same code runs in the
### application and in tests/tcl/opening_builder_core.tcl. Every fact about
### positions comes from a provider, a command prefix called as
###   {*}$provider <op> ?arg ...?
### The application's provider is ::obuilder::tree (opening_builder.tcl); the
### harness passes a synthetic one. Design and formulas: docs/opening-builder.md.
###
### Vocabulary
###   root      the position the skeleton starts from; p(root) = 1
###   mine      the side the repertoire is for (params color: w | b)
###   p         the share of games from the root that reach a node, counting
###             only the opponent's choices: my moves keep p, a reply multiplies
###             it by its weight among the replies (::obuilder::weights)
###   path      the SAN moves from the root to a node; the provider's address
###   key       the first four FEN fields: positions that transpose share it
###
### Styles pick my move among the candidates (docs/opening-builder.md,
### "Styles"); the opponent's replies always follow the probabilities.
###
### Provider operations used here
###   moves <path> <set>   the moves played from the node, a list of dicts
###                        {san uci fen games w d l elo perf}; w d l are
###                        White wins, draws, Black wins. <set> is "all" (the
###                        reference games), "theory" (games where my side is
###                        strong, which picks my moves), "recent" (theory
###                        games of the last years), "current" (games of
###                        the last years whose opponent is rated around
###                        oppElo, which weigh the replies) or "strong"
###                        (games whose opponent has at least strongElo)
###   book <path>          the book's moves at the node, a list of dicts
###                        {san nag colour weight kind}: colour green, blue,
###                        red or "" (OBR, docs/obr_format.md section 9),
###                        kind obr or bin; {} when the book lacks the
###                        position. Asked only when params book is set.
###   model <path>         candidate model games of the node, a list of dicts
###                        {white welo black belo date result moves}
###   prefetch <fen>       start fetching the evaluation of a position
###   eval <fen>           the evaluation: {pvs {{uci cp ?pv?} ...} ?depth d?}
###                        best first, cp for the side to move, pv the line's
###                        UCI moves from uci on; "" when there is none;
###                        "down" when the service did not answer
###   play <fen> <uci>     {san fen} of a move, "" if it is not legal
###   line <path> <n>      the FENs of up to n plies of the most played
###                        continuation from the node (for the material a
###                        style looks at)
###   forget <path>        nothing more will be asked below the node soon: what
###                        is held for it can go
###   progress <dict>      called before each expansion with nodes, lines and
###                        done, the share of the work done so far (0-1);
###                        returns 0 to cancel
###
### Nodes live in the array T of the namespace for the duration of one build
### (one build at a time); ::obuilder::build returns them as a dict.

namespace eval ::obuilder {
    variable T
    variable queue {}
    variable keys
    variable lines 0
    # Nodes expanded so far, for ::obuilder::workDone.
    variable expanded 0
    variable prov ""
    variable P
    # Nodes where the style found no move and Main lines was used.
    variable fallbacks 0
    # Evaluations by FEN key for one build; evalDown is set once the
    # service did not answer.
    variable E
    variable evalDown 0

    # Tuned with the calibration dumps (docs/opening-builder.md,
    # "Calibration"): Quick prep on ChessBase's Easy surveys, Tournament on
    # repertoire files deeper than ChessBase's Tournament surveys. Club is about
    # the geometric mean of the two, Encyclopedic a quarter of Tournament; both
    # are provisional. minGames is the floor for a reply that branches off a
    # line, minGamesMine for my own candidate moves and for a line to go on.
    variable PRESETS {
        quick        {pCutoff 0.1   minGames 20 minGamesMine 20 maxPly 8  maxLines 3}
        club         {pCutoff 0.025 minGames 10 minGamesMine 10 maxPly 16 maxLines 15}
        tournament   {pCutoff 0.008 minGames 10 minGamesMine 3  maxPly 30 maxLines 60}
        encyclopedic {pCutoff 0.002 minGames 3  minGamesMine 3  maxPly 40 maxLines 120}
    }
    variable DEFAULTS {
        color w level tournament style main
        maxReplies 8 myAlternatives 0 altFactor 0.3 trendYears 5
        oppElo 2200 oppSpan 200 theoryElo 0 theoryMax 2400
        replyStats 1
        minScore 0.30 styleCands 3 lookPlies 4
        sideMin 0.02 sideMax 0.15 bayesK 50
        sharpScore 0.45 gambitScore 0.42 solidScore 0.48
        book "" modelGames 1
        cloudEval 1 evalMargin 30 gambitEval -70 evalNags {0.5 1.5 2.5} evalPart 0.3
        extendMain 1 extendFloor 0.5
        criticals 1
        rareShare 0.05 rareRatio 0.33 rareGames 20
        critFloor 0.25 critCands 3 critPerNode 2 maxCriticals 10
        critGames 20 trapPerf 150 strongElo 2400 avoidRatio 0.1 avoidGames 20 otbGames 50 otbMargin 60
        refDepth 30 refGap 40 naturalScore 0.5 naturalGap 0.15 onlyGap 25
        errorCp 200 quickPlies 6 quickGain 2 sharpGames 30 sharpDecisive 0.7
    }
    # Critical replies added so far in this build.
    variable criticals 0
    # NAGs a book uses against a move (? ?? ?!) and for it (! !! !?).
    variable BAD_NAGS {2 4 6}
    variable GOOD_NAGS {1 3 5}
    # The comments written as {say <key> <arg> ...}: the format of the key in
    # the caller's labels, else this English one.
    variable SAY {
        games {%s games}
        ahead {recently ahead of %s}
        critTrap {Tricky: its players score %s Elo above their rating}
        critNatural {Tricky: the natural %s scores %s%%, %s %s%%}
        critOnly {Tricky: only %s holds}
        critError {Mistake: punish it (%s)}
        rareLevel {Rare at your level: %s%% of recent games at %s-%s, %s%% of all games}
        rareNow {Now rare: %s%% of recent games, %s%% of all games}
        styled {Style: %s}
        refMain {Main lines: %s%%, %s games}
        refBest {Engine's best: %s, %s ahead of the next move at depth %s}
        refOtb {Best over the board: scores %s%% more than the players' ratings predict, compared with the other moves (%s games)}
    }
    # Names written into the Event tag, the way ChessBase spells its surveys.
    variable LEVEL_NAMES {quick {Quick prep} club Club tournament Tournament encyclopedic Encyclopedic}
    variable STYLE_NAMES {
        main {Main lines} trending Trending sidelines Sidelines
        sharp Sharp gambits Gambits solid Solid
    }
}

# The parameters of a level, merged over the defaults and then over `over`
# (keys the dialog changed). An unknown level is an error.
proc ::obuilder::params {level {over {}}} {
    variable PRESETS
    variable DEFAULTS
    if {![dict exists $PRESETS $level]} { error "unknown level \"$level\"" }
    return [dict merge $DEFAULTS [dict get $PRESETS $level] [dict create level $level] $over]
}

# The least Elo of my side in the games my moves are picked from: theoryElo,
# or with 0 my opponents'. Not above theoryMax: too few games are left there,
# and the moves would come from everybody's games instead.
proc ::obuilder::myElo {params} {
    set elo [dict get $params theoryElo]
    if {$elo > 0} { return $elo }
    set opp [dict get $params oppElo]
    set max [dict get $params theoryMax]
    return [expr {$opp > 0 ? min($opp, $max) : $max}]
}

# The styles that pick my moves, in the order the dialog shows them.
proc ::obuilder::styleList {} {
    variable STYLE_NAMES
    return [dict keys $STYLE_NAMES]
}

proc ::obuilder::levels {} {
    variable PRESETS
    return [dict keys $PRESETS]
}

proc ::obuilder::fenKey {fen} {
    return [join [lrange [split [string trim $fen]] 0 3] " "]
}

proc ::obuilder::fenSide {fen} {
    return [lindex [split [string trim $fen]] 1]
}

# The share of the points the mover of a move scored: wins plus half the
# draws over the games. `side` is the mover (w | b). "" with no games.
proc ::obuilder::moverScore {m side} {
    set g [dict get $m games]
    if {$g <= 0} { return "" }
    set won [expr {$side eq "w" ? [dict get $m w] : [dict get $m l]}]
    return [expr {($won + 0.5 * [dict get $m d]) / double($g)}]
}

proc ::obuilder::call {args} {
    variable prov
    return [{*}$prov {*}$args]
}

# The moves of a node from one set, with "[end]" rows dropped.
proc ::obuilder::movesOf {id set} {
    variable T
    return [movesAt [dict get $T($id) path] $set]
}

# The moves at `path`, for a position not in the tree yet.
proc ::obuilder::movesAt {path set} {
    set out {}
    foreach m [call moves $path $set] {
        if {[dict get $m san] eq {[end]}} continue
        lappend out $m
    }
    return $out
}

proc ::obuilder::newNode {parent m p q kind} {
    variable T
    set id [array size T]
    set pn $T($parent)
    set path [dict get $pn path]
    lappend path [dict get $m san]
    set fen [dict get $m fen]
    set games [dict get $m games]
    set T($id) [dict create id $id parent $parent san [dict get $m san] \
        uci [expr {[dict exists $m uci] ? [dict get $m uci] : ""}] \
        fen $fen key [fenKey $fen] stm [fenSide $fen] path $path \
        ply [expr {[dict get $pn ply] + 1}] p $p q $q games $games \
        move $m mover [dict get $pn stm] kind $kind kids {} expanded 0 \
        comment {} nags {} target "" counted 0 shares {} \
        cont [expr {$kind eq "cont" || ([dict exists $pn cont] && [dict get $pn cont])}]]
    dict lappend T($parent) kids $id
    return $id
}

proc ::obuilder::enqueue {id} {
    variable queue
    if {$id ni $queue} { lappend queue $id }
}

# The queued node with the highest p, removed from the queue. p can grow
# after a node was queued (a transposition adds to it), so the order is
# decided when the node is taken, not when it is queued.
proc ::obuilder::dequeue {} {
    variable queue
    variable T
    set best -1
    set bestP -1.0
    set i 0
    set at 0
    foreach id $queue {
        set p [dict get $T($id) p]
        if {$p > $bestP} { set bestP $p ; set best $id ; set at $i }
        incr i
    }
    set queue [lreplace $queue $at $at]
    return $best
}

proc ::obuilder::isAncestor {a id} {
    variable T
    while {$id ne ""} {
        if {$id == $a} { return 1 }
        set id [dict get $T($id) parent]
    }
    return 0
}

# Adds dp to a node's p and to everything below it that inherits it, and
# queues what may now pass the cutoff: an unexpanded node, or an expanded
# opponent node whose further replies may now qualify.
proc ::obuilder::propagate {id dp} {
    variable T
    variable P
    dict set T($id) p [expr {[dict get $T($id) p] + $dp}]
    set n $T($id)
    if {![dict get $n expanded]} {
        if {[dict get $n kind] ne "transpos"} { enqueue $id }
        return
    }
    if {[dict get $n stm] ne [dict get $P color]} { enqueue $id }
    foreach k [dict get $n kids] {
        if {[dict get $T($k) kind] eq "transpos"} continue
        propagate $k [expr {$dp * [dict get $T($k) q]}]
    }
}

# Adds a child for move m. A position already in the tree makes the child a
# transposition: the line stops there, and its p and games go to the node
# that holds the position (unless that node is an ancestor: a repetition).
proc ::obuilder::addChild {parent m p q kind} {
    variable T
    variable keys
    set key [fenKey [dict get $m fen]]
    if {[info exists keys($key)]} {
        set id [newNode $parent $m $p $q transpos]
        set to $keys($key)
        dict set T($id) target $to
        if {![isAncestor $to $parent]} {
            dict set T($to) games [expr {[dict get $T($to) games] + [dict get $m games]}]
            propagate $to $p
        }
        return $id
    }
    set id [newNode $parent $m $p $q $kind]
    set keys($key) $id
    enqueue $id
    variable P
    if {[dict get $T($id) stm] eq [dict get $P color] && [dict get $P style] in {sidelines gambits}} {
        prefetch [dict get $m fen]
    }
    return $id
}

# My candidate moves at a node, best first: the theory set when it has moves
# with enough games, else the reference set.
proc ::obuilder::myCandidates {id} {
    variable P
    set out {}
    foreach m [movesOf $id theory] {
        if {[dict get $m games] >= [dict get $P minGamesMine]} { lappend out $m }
    }
    if {![llength $out]} {
        foreach m [movesOf $id all] {
            if {[dict get $m games] >= [dict get $P minGamesMine]} { lappend out $m }
        }
    }
    return [lsort -integer -decreasing -command ::obuilder::byGames $out]
}

proc ::obuilder::byGames {a b} {
    return [expr {[dict get $a games] - [dict get $b games]}]
}

# The move rows of set `set` indexed by SAN.
proc ::obuilder::bySan {id set} {
    set out [dict create]
    foreach m [movesOf $id $set] { dict set out [dict get $m san] $m }
    return $out
}

# ---------------------------------------------------------------- styles ----

# The share of draws among a move's games.
proc ::obuilder::drawRate {m} {
    set g [dict get $m games]
    if {$g <= 0} { return 0.0 }
    return [expr {[dict get $m d] / double($g)}]
}

# The mover's score shrunk towards `prior` by k imaginary games: a move with
# few games cannot beat a well-tested one on luck.
proc ::obuilder::bayesScore {m side prior k} {
    set g [dict get $m games]
    set won [expr {$side eq "w" ? [dict get $m w] : [dict get $m l]}]
    return [expr {($won + 0.5 * [dict get $m d] + $k * $prior) / double($g + $k)}]
}

# Material after a candidate, from the FENs of the most played continuation:
# {myBefore theirBefore myAfter theirAfter} for my side `side`, or "" when a
# FEN cannot be read (the synthetic positions of the tests).
proc ::obuilder::materialSwing {fenBefore fens side} {
    if {![llength $fens]} { return "" }
    if {[catch {
        lassign [::chessboard::material [::chessboard::fromFen $fenBefore]] w0 b0
        lassign [::chessboard::material [::chessboard::fromFen [lindex $fens end]]] w1 b1
    }]} { return "" }
    if {$side eq "w"} { return [list $w0 $b0 $w1 $b1] }
    return [list $b0 $w0 $b1 $w1]
}

# Kings on opposite wings (files a-c against f-h) in a FEN, 0 when not or
# when the FEN cannot be read.
proc ::obuilder::oppositeCastling {fen} {
    if {[catch {
        set pos [::chessboard::fromFen $fen]
        set wk [::chessboard::fileOf [::chessboard::kingSquare $pos w]]
        set bk [::chessboard::fileOf [::chessboard::kingSquare $pos b]]
    }]} { return 0 }
    return [expr {($wk <= 2 && $bk >= 5) || ($wk >= 5 && $bk <= 2)}]
}

# The FENs of the continuation after my candidate m at node id.
proc ::obuilder::lineAfter {id m} {
    variable T
    variable P
    set path [dict get $T($id) path]
    lappend path [dict get $m san]
    return [concat [list [dict get $m fen]] [call line $path [expr {[dict get $P lookPlies] - 1}]]]
}

# The book's moves at node id, cached on the node: a dict SAN -> row.
proc ::obuilder::bookAt {id} {
    variable T
    variable P
    if {[dict get $P book] eq ""} { return {} }
    if {[dict exists $T($id) book]} { return [dict get $T($id) book] }
    set out [dict create]
    foreach r [call book [dict get $T($id) path]] { dict set out [dict get $r san] $r }
    dict set T($id) book $out
    return $out
}

# Facts a candidate is judged on that are not in its statistics: the extra
# keys are added to the move dict (book: the book's row, or {} when the book
# has the position but not the move, or "" when it lacks the position).
proc ::obuilder::withFacts {id m total} {
    variable T
    variable P
    set side [dict get $T($id) stm]
    set bk [bookAt $id]
    if {![dict size $bk]} {
        dict set m book ""
    } elseif {[dict exists $bk [dict get $m san]]} {
        dict set m book [dict get $bk [dict get $m san]]
    } else {
        dict set m book {}
    }
    dict set m share [expr {$total > 0 ? [dict get $m games] / double($total) : 0.0}]
    dict set m score [moverScore $m $side]
    dict set m draws [drawRate $m]
    return $m
}

proc ::obuilder::withLine {id m} {
    variable T
    set fens [lineAfter $id $m]
    dict set m swing [materialSwing [dict get $T($id) fen] $fens [dict get $T($id) stm]]
    dict set m opposite [expr {[llength $fens] ? [oppositeCastling [lindex $fens end]] : 0}]
    return $m
}

# A candidate every style may pick: enough of a score, and no mark against
# it from a book or an evaluation (see ::obuilder::refused).
proc ::obuilder::acceptable {m} {
    variable P
    set s [dict get $m score]
    if {$s eq "" || $s < [dict get $P minScore]} { return 0 }
    return [expr {![refused $m]}]
}

# A book's red mark or a ? / ?? / ?! NAG on the move.
proc ::obuilder::refused {m} {
    variable BAD_NAGS
    if {![dict exists $m book]} { return 0 }
    set b [dict get $m book]
    if {![llength $b]} { return 0 }
    return [expr {[dict get $b colour] eq "red" || [dict get $b nag] in $BAD_NAGS}]
}

# Whether a side line is at least as good as the main move, by the best
# evidence there is. The cloud evaluation first: within evalMargin of the
# best line. Then an OBR book that has the position decides: green, or
# a ! / !! / !? NAG. Otherwise the bayesian score and the performance. A
# Polyglot book has no say: a move it lacks may only be newer than the book.
proc ::obuilder::sideQuality {id m main side prior} {
    variable P
    variable GOOD_NAGS
    set best [bestEval $id]
    if {$best ne ""} {
        set cp [evalOfMove $id $m]
        if {$cp ne ""} { return [expr {$cp >= $best - [dict get $P evalMargin]}] }
    }
    set bk [bookAt $id]
    if {[dict size $bk] && [dict get [lindex [dict values $bk] 0] kind] eq "obr"} {
        set b [dict get $m book]
        if {![llength $b]} { return 0 }
        return [expr {[dict get $b colour] eq "green" || [dict get $b nag] in $GOOD_NAGS}]
    }
    set k [dict get $P bayesK]
    if {[bayesScore $m $side $prior $k] < [bayesScore $main $side $prior $k]} { return 0 }
    return [expr {[dict get $m perf] >= [dict get $main perf]}]
}

# My candidates at node id ordered for the style: the style's pick first,
# then the others by games. A style that finds nothing falls back to Main
# lines and counts the node in `fallbacks`.
proc ::obuilder::chooseMine {id cands} {
    variable T
    variable P
    variable fallbacks
    if {![llength $cands]} { return {} }
    set style [dict get $P style]
    set side [dict get $T($id) stm]
    set total 0
    foreach m $cands { incr total [dict get $m games] }
    set cands [lmap m $cands { withFacts $id $m $total }]
    set ok [lmap m $cands { expr {[acceptable $m] ? $m : [continue]} }]
    if {![llength $ok]} { set ok [lmap m $cands { expr {[refused $m] ? [continue] : $m} }] }
    if {![llength $ok]} { set ok $cands }
    set main [lindex $ok 0]
    set pick ""
    switch -- $style {
        main { set pick $main }
        trending {
            set recent [bySan $id recent]
            set rt 0
            dict for {san r} $recent { incr rt [dict get $r games] }
            set best -1.0
            foreach m $ok {
                set san [dict get $m san]
                if {![dict exists $recent $san] || $rt <= 0} continue
                set g [dict get [dict get $recent $san] games]
                if {$g < [dict get $P minGamesMine]} continue
                set q [expr {$g / double($rt)}]
                if {$q > $best} { set best $q ; set pick $m }
            }
        }
        sidelines {
            set prior 0.0
            foreach m $ok { set prior [expr {$prior + [dict get $m score] * [dict get $m share]}] }
            set k [dict get $P bayesK]
            set best -1.0
            foreach m [lrange $ok 1 end] {
                set sh [dict get $m share]
                if {$sh < [dict get $P sideMin] || $sh > [dict get $P sideMax]} continue
                if {![sideQuality $id $m $main $side $prior]} continue
                set b [bayesScore $m $side $prior $k]
                if {$b > $best} { set best $b ; set pick $m }
            }
        }
        sharp {
            set best -1.0
            foreach m [lrange $ok 0 [expr {[dict get $P styleCands] - 1}]] {
                if {[dict get $m score] < [dict get $P sharpScore]} continue
                set m [withLine $id $m]
                set v [expr {1.0 - [dict get $m draws] + 0.1 * [dict get $m opposite]}]
                if {$v > $best} { set best $v ; set pick $m }
            }
        }
        gambits {
            foreach m [lrange $ok 0 [expr {[dict get $P styleCands] - 1}]] {
                if {[dict get $m score] < [dict get $P gambitScore]} continue
                set m [withLine $id $m]
                set sw [dict get $m swing]
                if {$sw eq ""} continue
                lassign $sw my0 th0 my1 th1
                if {($my1 - $th1) - ($my0 - $th0) > -1} continue
                if {![evalAllows $id $m]} continue
                set pick $m
                break
            }
        }
        solid {
            set best -1.0
            foreach m [lrange $ok 0 [expr {[dict get $P styleCands] - 1}]] {
                if {[dict get $m score] < [dict get $P solidScore]} continue
                set m [withLine $id $m]
                set sw [dict get $m swing]
                if {$sw eq ""} continue
                lassign $sw my0 th0 my1 th1
                # Exchanges: the material of two minor pieces left the board,
                # whichever side lost it.
                if {($my0 + $th0) - ($my1 + $th1) < 6} continue
                if {[dict get $m draws] > $best} { set best [dict get $m draws] ; set pick $m }
            }
        }
        default { error "unknown style \"$style\"" }
    }
    if {$pick eq ""} {
        if {$style ne "main"} { incr fallbacks }
        set pick $main
    } elseif {[dict get $pick san] ne [dict get $main san]} {
        dict set pick styled [dict get $main san]
    }
    set out [list $pick]
    foreach m $cands {
        if {[dict get $m san] ne [dict get $pick san]} { lappend out $m }
    }
    return $out
}

# Whether the evaluation lets a gambit through: not worse than gambitEval
# for me. No evaluation: yes.
proc ::obuilder::evalAllows {id m} {
    variable P
    set cp [evalOfMove $id $m]
    if {$cp eq ""} { return 1 }
    return [expr {$cp >= [dict get $P gambitEval]}]
}

proc ::obuilder::expandMine {id} {
    variable T
    variable P
    variable lines
    set cands [chooseMine $id [myCandidates $id]]
    if {![llength $cands]} { return }
    set p [dict get $T($id) p]
    # The child's games are those of the reference set: they decide whether
    # the opponent's node has enough games to go on.
    set all [bySan $id all]
    set i 0
    foreach m $cands {
        set san [dict get $m san]
        if {[dict exists $all $san]} { set m [dict merge $m [dict get $all $san]] }
        if {$i == 0} {
            addChild $id $m $p 1.0 normal
        } else {
            if {$i > [dict get $P myAlternatives]} break
            if {[refused $m]} continue
            set f [dict get $P altFactor]
            if {$p * $f < [dict get $P pCutoff] || $lines >= [dict get $P maxLines]} break
            addChild $id $m [expr {$p * $f}] $f normal
            incr lines
        }
        incr i
    }
    if {[dict exists [lindex $cands 0] styled]} { addRefs $id $cands }
}

# Where the style picked a move other than the main one: the comment says
# so, and one-move variations follow (kind ref, not grown), unless they are
# already in the file: the main move; the move whose players beat their
# rating by otbMargin more than the other candidates' players, over otbGames
# games; the engine's best, only from an evaluation at least refDepth deep
# that puts it refGap ahead of the second line (opening evaluations mislead).
proc ::obuilder::addRefs {id cands} {
    variable T
    variable P
    variable STYLE_NAMES
    set pick [lindex $cands 0]
    set have [lmap k [dict get $T($id) kids] { dict get $T($k) san }]
    set k [lindex [dict get $T($id) kids] [lsearch -exact $have [dict get $pick san]]]
    dict lappend T($k) comment [list say styled [dict get $STYLE_NAMES [dict get $P style]]]
    set main [dict get $pick styled]
    set otb [otbBest $cands]
    set ev [evalAt [dict get $T($id) fen]]
    set bestUci ""
    if {$ev ne "" && [llength [dict get $ev pvs]] >= 2 && [dict exists $ev depth] &&
        [dict get $ev depth] >= [dict get $P refDepth]} {
        lassign [lindex [dict get $ev pvs] 0] uci1 cp1
        set gap [expr {$cp1 - [lindex [dict get $ev pvs] 1 1]}]
        if {$gap >= [dict get $P refGap]} { set bestUci $uci1 }
    }
    foreach m $cands {
        set san [dict get $m san]
        if {$san in $have} continue
        set cs {}
        if {$san eq $main && [dict get $m score] ne ""} {
            lappend cs [list say refMain [pct [dict get $m score]] [dict get $m games]]
        }
        if {$otb ne "" && $san eq [lindex $otb 0]} {
            # The Elo margin as the share of points it is worth from an even game.
            set gain [expr {round(100 / (1 + pow(10, -[lindex $otb 1] / 400.0)) - 50)}]
            lappend cs [list say refOtb $gain [dict get $m games]]
        }
        if {$bestUci ne "" && [dict get $m uci] eq $bestUci} {
            lappend cs [list say refBest [evalText $cp1 [dict get $T($id) stm]] \
                [format %.1f [expr {$gap / 100.0}]] [dict get $ev depth]]
        }
        if {![llength $cs]} continue
        set r [newNode $id $m 0.0 0.0 ref]
        dict set T($r) expanded 1
        foreach c $cs { dict lappend T($r) comment $c }
    }
}

# The candidate whose players beat their rating (perf - avgElo) by at least
# otbMargin more than the other candidates' players, over otbGames games:
# {san margin}, or "".
proc ::obuilder::otbBest {cands} {
    variable P
    set best ""
    foreach m $cands {
        if {[dict get $m games] < [dict get $P otbGames]} continue
        set d [gainOverOthers $m $cands [dict get $P otbGames]]
        if {$d eq "" || $d < [dict get $P otbMargin]} continue
        if {$best eq "" || $d > [lindex $best 1]} { set best [list [dict get $m san] [expr {round($d)}]] }
    }
    return $best
}

# How much more move m's players beat their rating (perf - avgElo) than the
# players of the other moves in `moves` with at least `floor` games, weighted
# by games; "" when it cannot be told. Against the siblings, not zero:
# Black's players score below their rating on almost every move. The floor
# keeps a rare sibling's lucky score out of the mean.
proc ::obuilder::gainOverOthers {m moves floor} {
    if {[dict get $m elo] <= 0 || [dict get $m perf] <= 0} { return "" }
    set sum 0.0
    set n 0
    foreach o $moves {
        if {[dict get $o san] eq [dict get $m san] || [dict get $o games] < $floor ||
            [dict get $o elo] <= 0 || [dict get $o perf] <= 0} continue
        set sum [expr {$sum + ([dict get $o perf] - [dict get $o elo]) * [dict get $o games]}]
        incr n [dict get $o games]
    }
    if {!$n} { return "" }
    return [expr {[dict get $m perf] - [dict get $m elo] - $sum / $n}]
}

# The moves to mate a score in centipawns stands for (::movelabels::mateToCp),
# negative when the side to move is mated; 0 when it is no mate.
proc ::obuilder::mateIn {cp} {
    if {abs($cp) < 10000} { return 0 }
    return [expr {($cp > 0 ? 1 : -1) * (100000 - abs($cp)) / 100}]
}

# A score in centipawns for side `stm`, written in pawns from White's view, a
# mate as #3 or #-3.
proc ::obuilder::evalText {cp stm} {
    set mate [mateIn $cp]
    if {$mate} { return "#[expr {$stm eq "w" ? $mate : -$mate}]" }
    return [format %+.1f [expr {($stm eq "w" ? $cp : -$cp) / 100.0}]]
}

# An opponent's reply that strong players avoid ($143): among the opponents
# of at least strongElo its share is at most avoidRatio of its share among
# all the games (`share`), where that share would have given avoidGames
# games. Not its score: weak players choose it, and lose as their rating
# says. Asked of the replies above the threshold only, not of those a line
# goes on with. Not the book: an engine book's red or ? marks the moves it
# will not play, main lines among them (Hiarcs 15: 5...d6 in the Giuoco
# Pianissimo).
proc ::obuilder::avoided {id m share} {
    variable P
    if {[dict get $m games] < [dict get $P avoidGames]} { return 0 }
    set n 0
    set g 0
    foreach s [movesOf $id strong] {
        incr n [dict get $s games]
        if {[dict get $s san] eq [dict get $m san]} { set g [dict get $s games] }
    }
    set expected [expr {$share * $n}]
    return [expr {$expected >= [dict get $P avoidGames] && $g <= [dict get $P avoidRatio] * $expected}]
}

# How likely each reply is against these opponents today: its share among the
# current games, drawn towards its share `all` among all of them as if these
# were bayesK more games. Many current games decide alone: what is no longer
# played, or not by these opponents, goes out and what is catching on comes in.
# A few only correct the whole database, so that a move played once does not
# count for much (docs/opening-builder.md, "Which games count").
proc ::obuilder::weights {id all} {
    variable P
    lassign [sharesIn $id current] now n
    set k [expr {double([dict get $P bayesK])}]
    set out [dict create]
    dict for {san q} $all {
        set g [expr {[dict exists $now $san] ? $n * [dict get $now $san] : 0}]
        dict set out $san [expr {($g + $k * $q) / ($n + $k)}]
    }
    return $out
}

# Adds the opponent's replies at node id. The node keeps the share of each in
# all the games, for the comment: the numbers the Tree window shows.
proc ::obuilder::expandTheirs {id} {
    variable T
    variable P
    variable lines
    set n $T($id)
    set p [dict get $n p]
    set replies [lsort -integer -decreasing -command ::obuilder::byGames [movesOf $id all]]
    if {![llength $replies]} { return }
    lassign [sharesIn $id all] all counted
    set shares [weights $id $all]
    dict set T($id) counted $counted
    dict set T($id) shares $all
    set replies [lmap r [lsort -real -decreasing -index 1 \
        [lmap m $replies { list $m [dict get $shares [dict get $m san]] }]] { lindex $r 0 }]
    set have {}
    foreach k [dict get $n kids] { lappend have [dict get $T($k) san] }
    set room [expr {[dict get $P maxLines] - $lines + ([llength $have] ? 0 : 1)}]
    set added 0
    set below {}
    foreach m $replies {
        set san [dict get $m san]
        if {$san in $have} continue
        set q [dict get $shares $san]
        # The most played reply is the line itself: it goes on with fewer games.
        set least [expr {$added || [llength $have] ? [dict get $P minGames] : [dict get $P minGamesMine]}]
        if {$p * $q < [dict get $P pCutoff] || [dict get $m games] < $least ||
            [llength $have] + $added >= [dict get $P maxReplies] || $added >= $room} {
            lappend below [list $m $q]
            continue
        }
        set k [addChild $id $m [expr {$p * $q}] $q normal]
        if {[avoided $id $m [dict get $all $san]]} { dict lappend T($k) nags 143 }
        incr added
    }
    if {$added} { incr lines [expr {[llength $have] ? $added : $added - 1}] }
    # A line no reply branches from goes on with the most played reply, below
    # the threshold, until maxPly stops it, the reply has fewer than minGamesMine
    # games, or its p falls under extendFloor times the threshold: the
    # threshold decides where the file branches, the floor how long a line
    # runs, shorter the rarer it was to begin with.
    if {!$added && ![llength $have] && [dict get $P extendMain]} {
        set m [lindex $replies 0]
        set q [dict get $shares [dict get $m san]]
        if {[dict get $m games] >= [dict get $P minGamesMine] &&
            $p * $q >= [dict get $P extendFloor] * [dict get $P pCutoff]} {
            addChild $id $m [expr {$p * $q}] $q cont
        }
    }
    if {[dict get $P criticals]} { addCriticals $id $below }
    if {[dict get $P rareShare] > 0} { addRare $id $all $below }
}

# Replies left out that a look at the whole database would miss: common there
# (rareShare), enough to enter by that share, but at most rareRatio times as
# common among these opponents today, over games enough to tell (rareGames of
# the reply expected). Each is shown with my answer and the two shares, and
# not grown (docs/opening-builder.md, "Common, but not among your opponents").
proc ::obuilder::addRare {id all below} {
    variable T
    variable P
    lassign [sharesIn $id current] now n
    set have [lmap k [dict get $T($id) kids] { dict get $T($k) san }]
    if {![llength $have]} { return }
    set p [dict get $T($id) p]
    foreach b $below {
        lassign $b m q
        set san [dict get $m san]
        set share [dict get $all $san]
        set nowShare [expr {[dict exists $now $san] ? [dict get $now $san] : 0.0}]
        if {$san in $have || $share < [dict get $P rareShare] ||
            $p * $share < [dict get $P pCutoff] || $n * $share < [dict get $P rareGames] ||
            $nowShare > [dict get $P rareRatio] * $share} continue
        set k [newNode $id $m [expr {$p * $q}] $q rare]
        dict set T($k) expanded 1
        set elo [dict get $P oppElo]
        set span [dict get $P oppSpan]
        # With a decimal, as the Tree window shows them.
        set nowPct [format %.1f [expr {100.0 * $nowShare}]]
        set allPct [format %.1f [expr {100.0 * $share}]]
        dict lappend T($k) comment [expr {$elo > 0
            ? [list say rareLevel $nowPct [expr {max(1, $elo - $span)}] [expr {$elo + $span}] $allPct]
            : [list say rareNow $nowPct $allPct]}]
        # finishLines adds my answer: asked now, it is in the cache then.
        finalMove $k
        call forget [dict get $T($k) path]
    }
}

# The share of each reply at node id among the games of `set`, and how many
# games those are: {{san share ...} games}.
proc ::obuilder::sharesIn {id set} {
    set moves [movesOf $id $set]
    set n 0
    foreach m $moves { incr n [dict get $m games] }
    set out [dict create]
    foreach m $moves { dict set out [dict get $m san] [expr {[dict get $m games] / double(max(1, $n))}] }
    return [list $out $n]
}

# ------------------------------------------------------ critical replies ----

# Replies below the threshold that deserve a short marked line
# (docs/opening-builder.md, "Critical replies"). `below` holds {move share}
# of the replies left out.
proc ::obuilder::addCriticals {id below} {
    variable T
    variable P
    variable keys
    variable criticals
    set p [dict get $T($id) p]
    set floor [expr {[dict get $P pCutoff] * [dict get $P critFloor]}]
    set cands {}
    foreach b [lsort -real -decreasing -index 1 $below] {
        lassign $b m q
        if {$p * $q < $floor || [dict get $m games] < [dict get $P minGames]} continue
        if {[info exists keys([fenKey [dict get $m fen]])]} continue
        lappend cands $b
        if {[llength $cands] >= [dict get $P critCands]} break
    }
    foreach b $cands { prefetch [dict get [lindex $b 0] fen] }
    set added 0
    foreach b $cands {
        if {$added >= [dict get $P critPerNode] || $criticals >= [dict get $P maxCriticals]} break
        lassign $b m q
        set c [criticalOf $id $m]
        if {$c eq ""} continue
        addCritical $id $m [expr {$p * $q}] $c
        incr added
        incr criticals
    }
    # Their games are done with: kept, they would push out the open lines'.
    foreach b $cands {
        call forget [concat [dict get $T($id) path] [list [dict get [lindex $b 0] san]]]
    }
}

# The kind of a critical reply m at opponent node id, as
# {kind detail answer pv}: answer is my move (a move dict, or "" for the
# closing move rule), pv the UCI moves that follow it in the line. "" when
# the reply is not critical. The checks without the engine come first.
proc ::obuilder::criticalOf {id m} {
    variable T
    variable P
    # 1. A trap: who plays it scores well above their rating.
    if {[dict get $m games] >= [dict get $P critGames] &&
        [dict get $m elo] > 0 && [dict get $m perf] > 0} {
        set gain [expr {round([dict get $m perf] - [dict get $m elo])}]
        if {$gain >= [dict get $P trapPerf]} {
            return [list trap $gain [bestScoring $id $m] {}]
        }
    }
    # 2. My natural answer, the one played most, scores less than half and
    # well below another. A low score alone is not enough: Black's main lines
    # score 45%.
    set path [dict get $T($id) path]
    lappend path [dict get $m san]
    set mine [lsort -integer -decreasing -command ::obuilder::byGames [movesAt $path all]]
    set nat [lindex $mine 0]
    set better [bestScoring $id $m]
    if {$better ne "" && [dict get $nat games] >= [dict get $P critGames]} {
        set s [moverScore $nat [dict get $P color]]
        set b [moverScore $better [dict get $P color]]
        if {$s < [dict get $P naturalScore] && $b - $s >= [dict get $P naturalGap]} {
            return [list natural [list [dict get $nat san] [pct $s] [dict get $better san] [pct $b]] $better {}]
        }
    }
    set ev [evalAt [dict get $m fen]]
    if {$ev eq "" || ![llength [dict get $ev pvs]]} { return "" }
    set pvs [dict get $ev pvs]
    lassign [lindex $pvs 0] uci cp pv
    # 3. Only one move holds: the win% gap to the second line. Not a
    # recapture on the square the reply moved to: nobody needs told.
    set recapture [expr {[dict get $m uci] ne "" && [string range $uci 2 3] eq [string range [dict get $m uci] 2 3]}]
    if {[llength $pvs] >= 2 && !$recapture && [onlyMove $ev]} {
        set r [call play [dict get $m fen] $uci]
        if {$r ne ""} {
            return [list only [lindex $r 0] [evalAnswer $m $uci $r] {}]
        }
    }
    # 4. A mistake to punish, if punishing it is worth the space.
    if {$cp >= [dict get $P errorCp]} {
        set quick [quickWin [dict get $m fen] [concat [list $uci] [lrange $pv 1 end]]]
        set worth 0
        if {$quick ne "" && ![obviousMove $m $uci $mine]} { set worth 1 }
        if {!$worth && [sharpAfter $m $pv]} { set worth 1 ; set quick 1 }
        if {$worth} {
            set r [call play [dict get $m fen] $uci]
            if {$r ne ""} {
                set rest [lrange [concat [list $uci] [lrange $pv 1 end]] 1 [expr {$quick - 1}]]
                return [list error [evalText $cp [dict get $P color]] [evalAnswer $m $uci $r] $rest]
            }
        }
    }
    return ""
}

# My move after reply m with the best score among those with enough games,
# as a move dict, or "".
proc ::obuilder::bestScoring {id m} {
    variable T
    variable P
    set path [dict get $T($id) path]
    lappend path [dict get $m san]
    set best ""
    set bestS -1
    foreach c [movesAt $path all] {
        if {[dict get $c games] < [dict get $P critGames]} continue
        set s [moverScore $c [dict get $P color]]
        if {$s ne "" && $s > $bestS} { set best $c ; set bestS $s }
    }
    return $best
}

proc ::obuilder::evalAnswer {m uci played} {
    lassign $played san fen
    return [dict create san $san uci $uci fen $fen games 0 w 0 d 0 l 0 \
        elo 0 perf 0 source eval]
}

# Lichess' win% of a score for the side to move (lila, WinPercent.scala).
proc ::obuilder::winPct {cp} {
    if {$cp > 10000} { set cp 10000 }
    if {$cp < -10000} { set cp -10000 }
    return [expr {50 + 50 * (2 / (1 + exp(-0.00368208 * $cp)) - 1)}]
}

# Whether the best line of evaluation ev leads the second by onlyGap win%.
proc ::obuilder::onlyMove {ev} {
    variable P
    set pvs [dict get $ev pvs]
    if {[llength $pvs] < 2} { return 0 }
    set gap [expr {[winPct [lindex $pvs 0 1]] - [winPct [lindex $pvs 1 1]]}]
    return [expr {$gap >= [dict get $P onlyGap]}]
}

# The plies of `ucis` from `fen` (my move first) after which I am
# quickGain points of material up or the line mates, counted to end on my
# move, within quickPlies; "" when the advantage does not come that soon.
proc ::obuilder::quickWin {fen ucis} {
    variable P
    variable T
    set me [dict get $P color]
    set ev [evalAt $fen]
    if {$ev ne ""} {
        set mate [mateIn [lindex [dict get $ev pvs] 0 1]]
        if {$mate > 0 && 2 * $mate - 1 <= [dict get $P quickPlies]} { return [expr {2 * $mate - 1}] }
    }
    if {[catch { lassign [::chessboard::material [::chessboard::fromFen $fen]] w0 b0 }]} { return "" }
    set base [expr {$me eq "w" ? $w0 - $b0 : $b0 - $w0}]
    set cur $fen
    set k 0
    foreach uci [lrange $ucis 0 [expr {[dict get $P quickPlies] - 1}]] {
        set r [call play $cur $uci]
        if {$r eq ""} { return "" }
        set cur [lindex $r 1]
        incr k
        if {[catch { lassign [::chessboard::material [::chessboard::fromFen $cur]] w1 b1 }]} { return "" }
        set now [expr {$me eq "w" ? $w1 - $b1 : $b1 - $w1}]
        if {$now - $base >= [dict get $P quickGain]} {
            # Lines end with my move: one more ply after the opponent's.
            if {$k % 2 == 0} {
                if {$k < [llength $ucis]} { incr k } else { return "" }
            }
            return $k
        }
    }
    return ""
}

# Whether my winning move `uci` after reply m is one nobody needs told:
# it takes a piece left hanging (::facts::hangingPieces), or it is already
# the answer played most, scoring at least 70%.
proc ::obuilder::obviousMove {m uci mine} {
    variable P
    set to [string range $uci 2 3]
    set them [expr {[dict get $P color] eq "w" ? "b" : "w"}]
    if {![catch { ::facts::hangingPieces [dict get $m fen] $them } hang]} {
        foreach h $hang { if {[lindex $h 1] eq $to} { return 1 } }
    }
    set top [lindex $mine 0]
    if {$top ne "" && [dict exists $top uci] && [dict get $top uci] eq $uci} {
        set s [moverScore $top [dict get $P color]]
        if {$s ne "" && $s >= 0.70} { return 1 }
    }
    return 0
}

# Whether the position stays sharp after the refutation: another only
# move two plies down the best line, or few games with decisive results.
proc ::obuilder::sharpAfter {m pv} {
    variable P
    set g [dict get $m games]
    if {$g > 0 && $g <= [dict get $P sharpGames] &&
        ([dict get $m w] + [dict get $m l]) / double($g) >= [dict get $P sharpDecisive]} {
        return 1
    }
    if {[llength $pv] < 3} { return 0 }
    set fen [dict get $m fen]
    foreach uci [lrange $pv 0 1] {
        set r [call play $fen $uci]
        if {$r eq ""} { return 0 }
        set fen [lindex $r 1]
    }
    set ev [evalAt $fen]
    if {$ev eq ""} { return 0 }
    return [onlyMove $ev]
}

# Adds critical reply m below node id with its short line: my answer and,
# for a mistake, the moves of the best line up to the clear advantage.
# The line is not grown further; the closing move rule ends it when the
# answer is not known.
proc ::obuilder::addCritical {id m p c} {
    variable T
    variable keys
    lassign $c kind detail answer rest
    set k [newNode $id $m $p [expr {$p / max([dict get $T($id) p], 1e-12)}] critical]
    set keys([fenKey [dict get $m fen]]) $k
    dict set T($k) expanded 1
    dict lappend T($k) comment [list say crit[string totitle $kind] {*}$detail]
    if {$kind eq "error"} { dict lappend T($k) nags 143 }
    if {$answer eq ""} { return }
    set at [newNode $k $answer $p 1.0 final]
    dict set T($at) expanded 1
    set fen [dict get $answer fen]
    foreach uci $rest {
        set r [call play $fen $uci]
        if {$r eq ""} break
        set at [newNode $at [evalAnswer {} $uci $r] $p 1.0 final]
        dict set T($at) expanded 1
        set fen [lindex $r 1]
    }
}

proc ::obuilder::expand {id} {
    variable T
    variable P
    set n $T($id)
    if {[dict get $n kind] eq "transpos"} { return }
    set reExpand [dict get $n expanded]
    dict set T($id) expanded 1
    if {[dict get $n ply] >= [dict get $P maxPly]} { return }
    if {$id != 0 && [dict get $n games] < [dict get $P minGamesMine]} { return }
    if {[dict get $n p] < [dict get $P pCutoff] && ![dict get $n cont]} {
        # Not expanded after all: a transposition may raise p later.
        dict set T($id) expanded $reExpand
        return
    }
    if {[dict get $n stm] eq [dict get $P color]} {
        if {!$reExpand} { expandMine $id }
    } else {
        expandTheirs $id
    }
}

# -------------------------------------------------------- cloud evaluation ----

# The evaluation of `fen` as {pvs {{uci cp} ...} best first, cp in
# centipawns for the side to move}, or "" when there is none. Asked of the
# provider once per position; with cloudEval off nothing is asked.
proc ::obuilder::evalAt {fen} {
    variable P
    variable E
    variable evalDown
    if {![dict get $P cloudEval]} { return "" }
    set key [fenKey $fen]
    if {[info exists E($key)]} { return $E($key) }
    set r [call eval $fen]
    if {$r eq "down"} {
        set evalDown 1
        set r ""
    }
    set E($key) $r
    return $r
}

# Starts the provider on the evaluation of `fen` while the database is
# searched; ::obuilder::evalAt then waits for it, if it has not arrived.
proc ::obuilder::prefetch {fen} {
    variable P
    variable E
    if {![dict get $P cloudEval]} { return }
    if {[info exists E([fenKey $fen])]} { return }
    call prefetch $fen
}

# The evaluation of my candidate m at node id, for me, in centipawns: its
# line in the node's evaluation, else minus the best line of the position
# after it. "" when neither is known.
proc ::obuilder::evalOfMove {id m} {
    variable T
    set ev [evalAt [dict get $T($id) fen]]
    if {$ev ne ""} {
        foreach pv [dict get $ev pvs] {
            if {[lindex $pv 0] eq [dict get $m uci] && [dict get $m uci] ne ""} { return [lindex $pv 1] }
        }
    }
    set after [evalAt [dict get $m fen]]
    if {$after eq "" || ![llength [dict get $after pvs]]} { return "" }
    return [expr {-[lindex [dict get $after pvs] 0 1]}]
}

# The best line's score at node id for the side to move, or "".
proc ::obuilder::bestEval {id} {
    variable T
    set ev [evalAt [dict get $T($id) fen]]
    if {$ev eq "" || ![llength [dict get $ev pvs]]} { return "" }
    return [lindex [dict get $ev pvs] 0 1]
}

# The evaluation NAG of a score from White's point of view, on the
# thresholds in params evalNags {equal clear winning} (pawns; the dialog
# passes the Informant values of the options).
proc ::obuilder::evalNag {cpWhite} {
    variable P
    lassign [dict get $P evalNags] eq clear win
    set x [expr {$cpWhite / 100.0}]
    if {$x >= $win} { return 18 }
    if {$x >= $clear} { return 16 }
    if {$x >= $eq} { return 14 }
    if {$x <= -$win} { return 19 }
    if {$x <= -$clear} { return 17 }
    if {$x <= -$eq} { return 15 }
    return 10
}

# An evaluation NAG after the last move of every line, from the position the
# line ends in. A line that ends in a transposition too: the same position has
# the same evaluation, whatever the moves to it. Returns 0 if cancelled.
proc ::obuilder::addEvalNags {} {
    variable T
    variable P
    if {![dict get $P cloudEval]} { return 1 }
    set leaves {}
    foreach id [lsort -integer [array names T]] {
        if {$id == 0 || [llength [dict get $T($id) kids]]} continue
        lappend leaves $id
        prefetch [dict get $T($id) fen]
    }
    set i 0
    foreach id $leaves {
        if {[cancelled [expr {$i / double([llength $leaves])}]]} { return 0 }
        incr i
        set ev [evalAt [dict get $T($id) fen]]
        if {$ev eq "" || ![llength [dict get $ev pvs]]} continue
        set cp [lindex [dict get $ev pvs] 0 1]
        if {[dict get $T($id) stm] eq "b"} { set cp [expr {-$cp}] }
        dict lappend T($id) nags [evalNag $cp]
    }
    return 1
}

# A closing move from the evaluation, where neither the database nor the
# book has one: the best line's first move, as the provider plays it.
proc ::obuilder::evalMove {id} {
    variable T
    set ev [evalAt [dict get $T($id) fen]]
    if {$ev eq "" || ![llength [dict get $ev pvs]]} { return "" }
    set uci [lindex [dict get $ev pvs] 0 0]
    set r [call play [dict get $T($id) fen] $uci]
    if {$r eq ""} { return "" }
    lassign $r san fen
    return [dict create san $san uci $uci fen $fen games 0 w 0 d 0 l 0 \
        elo 0 perf 0 source eval]
}

# The model game among `games`: the best one by modelScore, then the most
# recent, never one my side `color` lost. "" when there is none.
proc ::obuilder::pickModel {games color} {
    set best ""
    set bestKey ""
    foreach g $games {
        if {[dict get $g result] eq ($color eq "w" ? "0-1" : "1-0")} continue
        set key [list [modelScore $g $color] [dict get $g date]]
        if {$best eq "" || [lindex $key 0] > [lindex $bestKey 0] ||
            ([lindex $key 0] == [lindex $bestKey 0] && [string compare [lindex $key 1] [lindex $bestKey 1]] > 0)} {
            set best $g
            set bestKey $key
        }
    }
    return $best
}

# How good a game is to learn my side's play from, in Elo points: half the Elo
# of my side's player and half the average of the two, ten points for each
# year; less for one that ends before the middlegame, much less for a draw
# (docs/opening-builder.md, "Model games"). An opponent much
# weaker than the winner shows little: my side's Elo counts up to 200 points
# above theirs. A player without a rating, as in simultaneous displays, counts
# as 2000.
proc ::obuilder::modelScore {g color} {
    foreach {var key} {white welo black belo} {
        set elo [dict get $g $key]
        set $var [expr {[string is integer -strict $elo] && $elo > 0 ? $elo : 2000}]
    }
    lassign [expr {$color eq "w" ? [list $white $black] : [list $black $white]}] mine theirs
    set mine [expr {min($mine, $theirs + 200)}]
    set year [string range [dict get $g date] 0 3]
    if {![string is integer -strict $year]} { set year 1980 }
    set score [expr {0.75 * $mine + 0.25 * $theirs + 10 * ($year - 2000)}]
    if {[dict get $g result] eq "1/2-1/2"} { set score [expr {$score - 600}] }
    if {[dict get $g moves] < 20} { set score [expr {$score - 200}] }
    return $score
}

# "Carlsen 2837 - So 2745, 2025 1-0 (75)": players, Elo when known, year,
# result and moves.
proc ::obuilder::modelText {g} {
    set side {}
    foreach {who elo} {white welo black belo} {
        set t [dict get $g $who]
        set e [dict get $g $elo]
        if {[string is integer -strict $e] && $e > 0} { append t " $e" }
        lappend side $t
    }
    set year [string range [dict get $g date] 0 3]
    set out [join $side " - "]
    if {[string is integer -strict $year]} { append out ", $year" }
    append out " [dict get $g result]"
    if {[string is integer -strict [dict get $g moves]] && [dict get $g moves] > 0} {
        append out " ([dict get $g moves])"
    }
    return $out
}

# A model game at the end of every line, from the last node of the line
# that has games (a closing move from the book has none).
proc ::obuilder::addModels {} {
    variable T
    variable P
    foreach id [lsort -integer [array names T]] {
        set n $T($id)
        if {$id == 0 || [llength [dict get $n kids]] || [dict get $n kind] in {transpos ref}} continue
        if {[dict get $T([dict get $n parent]) kind] eq "rare"} continue
        set at $id
        while {$at != 0 && [dict get $T($at) games] <= 0} { set at [dict get $T($at) parent] }
        if {$at == 0} continue
        set g [pickModel [call model [dict get $T($at) path]] [dict get $P color]]
        if {$g ne ""} { dict lappend T($id) comment [modelText $g] }
    }
}

# Every line ends with my move: a leaf where it is my turn gets the move my
# side plays most there, from the theory set or else the reference set.
proc ::obuilder::finishLines {} {
    variable T
    variable P
    foreach id [lsort -integer [array names T]] {
        set n $T($id)
        if {[llength [dict get $n kids]] || [dict get $n kind] eq "transpos"} continue
        if {[dict get $n stm] ne [dict get $P color]} continue
        set m [finalMove $id]
        if {$m eq ""} continue
        set k [newNode $id $m [dict get $n p] 1.0 final]
        if {[dict exists $m source] && [dict get $m source] in {book eval}} {
            dict lappend T($k) comment [dict get $m source]
        }
        dict set T($id) expanded 1
    }
}

# My closing move at a leaf: the most played in the theory set, else in the
# reference set, else the book's best move (green first, then by weight)
# that it does not mark against, else the cloud evaluation's best move. A move
# the book marks against ends a line only when there is nothing else; one that
# takes its place needs minGamesMine games.
proc ::obuilder::finalMove {id} {
    variable P
    set bk [bookAt $id]
    set most ""
    foreach set {theory all} {
        foreach m [lsort -integer -decreasing -command ::obuilder::byGames [movesOf $id $set]] {
            set san [dict get $m san]
            set bad [expr {[dict exists $bk $san] && [refused [dict create book [dict get $bk $san]]]}]
            if {!$bad && ($most eq "" || [dict get $m games] >= [dict get $P minGamesMine])} { return $m }
            if {$most eq ""} { set most $m }
        }
    }
    set best ""
    set bestKey ""
    dict for {san r} [bookAt $id] {
        if {[refused [dict create book $r]]} continue
        if {![dict exists $r fen] || [dict get $r fen] eq ""} continue
        set key [list [expr {[dict get $r colour] eq "green"}] [dict get $r weight]]
        if {$best eq "" || [lindex $key 0] > [lindex $bestKey 0] ||
            ([lindex $key 0] == [lindex $bestKey 0] && [lindex $key 1] > [lindex $bestKey 1])} {
            set best $r
            set bestKey $key
        }
    }
    if {$best eq ""} {
        set m [evalMove $id]
        if {$m eq ""} { set m $most }
        return $m
    }
    return [dict create san [dict get $best san] uci "" fen [dict get $best fen] \
        games 0 w 0 d 0 l 0 elo 0 perf 0 source book]
}

# After node id was expanded: a line that ends here is asked its closing
# facts now, while the provider still holds its games (finishLines and
# addModels then get them from its cache) and the evaluation can arrive during
# the next searches; the positions with nothing left to expand below are given
# back.
proc ::obuilder::leave {id} {
    variable T
    variable P
    if {![llength [dict get $T($id) kids]] && $id != 0} {
        set path [dict get $T($id) path]
        set fen [dict get $T($id) fen]
        if {[dict get $T($id) stm] eq [dict get $P color]} {
            set m [finalMove $id]
            if {$m ne "" && [dict get $m games] > 0} {
                lappend path [dict get $m san]
                set fen [dict get $m fen]
            }
        }
        prefetch $fen
        if {[dict get $P modelGames]} { call model $path }
        call forget $path
    }
    foreach at [list $id [dict get $T($id) parent]] {
        if {$at in {"" 0}} continue
        set open 0
        foreach k [dict get $T($at) kids] {
            if {![dict get $T($k) expanded] && [dict get $T($k) kind] ni {transpos ref}} { set open 1 }
        }
        if {!$open} { call forget [dict get $T($at) path] }
    }
}

# Reports the progress; 1 when the build is to stop. `closing` is the share of
# the lines' last evaluations that is done, once the tree is complete. They
# take the last evalPart of the bar.
proc ::obuilder::cancelled {{closing 0}} {
    variable T
    variable P
    variable lines
    set last [expr {[dict get $P cloudEval] ? [dict get $P evalPart] : 0}]
    set done [expr {[workDone] * (1 - $last) + $closing * $last}]
    return [expr {![call progress [dict create nodes [array size T] lines $lines done $done]]}]
}

# The share of the tree done so far, 0 to 1: the nodes expanded against
# those plus the ones the open lines still have to go through. How many
# plies a line has left is estimated from what may end it: its games, maxPly
# or its p (docs/opening-builder.md, "Progress").
proc ::obuilder::workDone {} {
    variable T
    variable P
    variable queue
    variable expanded
    set floor [expr {max(1e-9, [dict get $P extendFloor] * [dict get $P pCutoff])}]
    set left 0.0
    foreach id $queue {
        set n $T($id)
        set byGames [expr {log(max(1.0, [dict get $n games] / double(max(1, [dict get $P minGamesMine]))))}]
        set byP [expr {4 * log(max(1.0, [dict get $n p] / $floor))}]
        set left [expr {$left + 1 + min($byGames, $byP, max(0, [dict get $P maxPly] - [dict get $n ply]))}]
    }
    return [expr {$expanded / max(1.0, $expanded + $left)}]
}

# Builds the skeleton from the root position. Returns a dict
#   status  done | cancelled
#   nodes   id -> node dict (id 0 is the root)
#   params  the parameters used
#   notes   {key args} for the dialog: StyleFallback <nodes>, EvalDown
# A cancelled build returns what it had, without asking the database for
# the closing moves.
proc ::obuilder::build {provider params rootFen {rootGames 0}} {
    variable T
    variable queue
    variable keys
    variable lines
    variable prov
    variable P
    variable fallbacks
    variable E
    variable evalDown
    variable criticals
    variable expanded
    set criticals 0
    set expanded 0
    array unset T
    array unset keys
    array unset E
    set queue {}
    set fallbacks 0
    set evalDown 0
    set lines 1
    set prov $provider
    set P $params
    set T(0) [dict create id 0 parent "" san "" uci "" fen $rootFen \
        key [fenKey $rootFen] stm [fenSide $rootFen] path {} ply 0 p 1.0 q 1.0 \
        games $rootGames move {} mover "" kind root kids {} expanded 0 \
        comment {} nags {} target "" cont 0 counted 0 shares {}]
    set keys([fenKey $rootFen]) 0
    enqueue 0
    set status done
    while {[llength $queue]} {
        if {[cancelled]} { set status cancelled ; break }
        set id [dequeue]
        expand $id
        leave $id
        incr expanded
    }
    if {$status eq "done"} {
        finishLines
        if {[cancelled]} { set status cancelled } elseif {[dict get $P modelGames]} { addModels }
    }
    set seen [dict create]
    settle 0 seen
    # Asked once more: Cancel may come during the last wait.
    if {$status eq "done" && (![addEvalNags] || [cancelled 1])} { set status cancelled }
    set nodes [dict create]
    foreach id [lsort -integer [array names T]] { dict set nodes $id $T($id) }
    set notes {}
    if {$fallbacks} { lappend notes [list StyleFallback $fallbacks] }
    if {$evalDown} { lappend notes [list EvalDown] }
    return [dict create status $status nodes $nodes params $P notes $notes]
}

# ---------------------------------------------------------- transpositions ----

# Gives each position's moves to the place a reader meets first, main line
# before variations; the other roads point there, as in ChessBase's surveys.
# The build develops a position on the road it found first, which may be a
# variation of a line that ends in the pointer. `seenVar` names a dict of
# the node ids passed so far. Runs last: afterwards a node's path is no
# longer the road its statistics were counted on.
proc ::obuilder::settle {id seenVar} {
    variable T
    upvar 1 $seenVar seen
    if {[dict get $T($id) kind] eq "transpos"} {
        set to [dict get $T($id) target]
        if {[dict exists $seen $to]} { return }
        takeOver $id $to
    }
    dict set seen $id 1
    set nodes [dict create $id $T($id)]
    foreach k [dict get $T($id) kids] { dict set nodes $k $T($k) }
    foreach k [sortedKids $nodes $id] { settle $k seen }
}

# Makes the transposition `id` the developed node of its position, and the
# node `from` that held it a transposition to `id`. What was said of the
# position moves over (the model game); what was said of the move that reached
# it stays (the {say ...} comments, the symbols).
proc ::obuilder::takeOver {id from} {
    variable T
    foreach f {kids expanded cont p games counted shares} { dict set T($id) $f [dict get $T($from) $f] }
    set kind [dict get $T($from) kind]
    dict set T($id) kind [expr {$kind eq "critical" ? "normal" : $kind}]
    dict set T($id) target ""
    set keep {}
    foreach c [dict get $T($from) comment] {
        if {[lindex $c 0] eq "say"} { lappend keep $c } else { dict lappend T($id) comment $c }
    }
    dict set T($from) comment $keep
    dict set T($from) kids {}
    dict set T($from) kind transpos
    dict set T($from) p [expr {[dict get $T([dict get $T($from) parent]) p] * [dict get $T($from) q]}]
    foreach t [array names T] {
        if {[dict get $T($t) target] eq $from} { dict set T($t) target $id }
    }
    dict set T($from) target $id
    foreach k [dict get $T($id) kids] { dict set T($k) parent $id }
    # The moves below now follow another road: its path, length and numbers.
    set shift [expr {[lindex [moveNo [dict get $T($id) fen]] 0] - [lindex [moveNo [dict get $T($from) fen]] 0]}]
    set todo [dict get $T($id) kids]
    while {[llength $todo]} {
        set todo [lassign $todo k]
        set up $T([dict get $T($k) parent])
        dict set T($k) path [concat [dict get $up path] [list [dict get $T($k) san]]]
        dict set T($k) ply [expr {[dict get $up ply] + 1}]
        if {$shift} {
            set fen [split [string trim [dict get $T($k) fen]]]
            if {[string is integer -strict [lindex $fen 5]]} {
                dict set T($k) fen [join [lreplace $fen 5 5 [expr {[lindex $fen 5] + $shift}]]]
            }
        }
        lappend todo {*}[dict get $T($k) kids]
    }
}

# --------------------------------------------------------------- writing ----

# The kids of a node in the order they are written: the largest share at the
# node first. Not by p, which in a developed position also holds what the
# other roads into it bring.
proc ::obuilder::sortedKids {nodes id} {
    set kids [dict get [dict get $nodes $id] kids]
    set rows {}
    foreach k $kids { lappend rows [list $k [dict get [dict get $nodes $k] q]] }
    set out {}
    foreach r [lsort -real -decreasing -index 1 $rows] { lappend out [lindex $r 0] }
    return $out
}

# The move number and side of the move played from `fen`.
proc ::obuilder::moveNo {fen} {
    set f [split [string trim $fen]]
    set no [lindex $f 5]
    if {![string is integer -strict $no]} { set no 1 }
    return [list $no [lindex $f 1]]
}

# Up to `plies` moves of a node's main line, numbered, for the comment of a
# transposition that points at it.
proc ::obuilder::mainLineText {nodes id plies} {
    set out {}
    set needNo 1
    while {$plies > 0} {
        set kids [sortedKids $nodes $id]
        if {![llength $kids]} break
        set id [lindex $kids 0]
        set n [dict get $nodes $id]
        set parentFen [dict get [dict get $nodes [dict get $n parent]] fen]
        lassign [moveNo $parentFen] no side
        if {$side eq "w"} {
            lappend out "$no.[dict get $n san]"
        } elseif {$needNo} {
            lappend out "$no...[dict get $n san]"
        } else {
            lappend out [dict get $n san]
        }
        set needNo 0
        incr plies -1
    }
    return [join $out " "]
}

# A share as a percentage, with a decimal below 1 %.
proc ::obuilder::pct {x} { return [format [expr {$x < 0.01 ? "%.1f" : "%.0f"}] [expr {100.0 * $x}]] }

# The replies in the file at an opponent node where they branch, with their
# shares among all the games: "Nf6 52%, Bc5 43% (52919 games)". They are listed
# as the lines are, the likeliest today first; one listed before a reply with a
# higher share says so, "c5 40% (recently ahead of e5), e5 60%". "" at the
# other nodes.
proc ::obuilder::replyText {nodes id params labels} {
    set n [dict get $nodes $id]
    if {[dict get $n stm] eq [dict get $params color] || [llength [dict get $n kids]] < 2} { return "" }
    set shown {}
    foreach k [sortedKids $nodes $id] {
        # A rare one gives its share in its own comment.
        if {[dict get [dict get $nodes $k] kind] eq "rare"} continue
        set san [dict get [dict get $nodes $k] san]
        set q [dict get [dict get $n shares] $san]
        lappend shown $san [pct $q]
    }
    if {[llength $shown] < 4} { return "" }
    set row {}
    while {[llength $shown]} {
        set shown [lassign $shown san share]
        set passed {}
        foreach {other higher} $shown { if {$higher > $share} { lappend passed $other } }
        set text "$san $share%"
        if {[llength $passed]} { append text " ([said [list say ahead [join $passed {, }]] $labels])" }
        lappend row $text
    }
    return "[join $row {, }] ([said [list say games [dict get $n counted]] $labels])"
}

# A {say <key> <arg> ...} comment in the words of `labels`, else in English.
proc ::obuilder::said {c labels} {
    variable SAY
    set key [lindex $c 1]
    set fmt [expr {[dict exists $labels $key] ? [dict get $labels $key] : [dict get $SAY $key]}]
    return [format $fmt {*}[lrange $c 2 end]]
}

# The comments written after a node's move, a list. `labels` translates their
# words (book, eval) and the {say ...} formats.
proc ::obuilder::nodeComments {nodes id params labels} {
    set n [dict get $nodes $id]
    set parts {}
    if {[dict get $n kind] eq "transpos"} {
        set text [mainLineText $nodes [dict get $n target] 4]
        lappend parts [string trim "-> $text"]
    }
    if {[dict get $params replyStats]} {
        set text [replyText $nodes $id $params $labels]
        if {$text ne ""} { lappend parts $text }
    }
    # A comment word with a translation in `labels` (book) is written as such.
    foreach c [dict get $n comment] {
        if {[lindex $c 0] eq "say"} {
            lappend parts [said $c $labels]
            continue
        }
        if {[dict exists $labels $c]} { set c [dict get $labels $c] }
        lappend parts $c
    }
    return $parts
}

# Writes a result of ::obuilder::build into a game, from the position the
# build started at, as if its moves were entered by hand: the most probable
# line first, its siblings as variations. `sink` is a command prefix:
#   move <san>     go to the position after this move, adding what is missing
#   back           return to the position before the last move still open
#   nag <n>        annotate the move just reached
#   comment <text> one comment of that move
# `labels` translates the comments (see nodeComments).
proc ::obuilder::write {result sink {labels {}}} {
    set nodes [dict get $result nodes]
    writeNode $nodes 0 [dict get $result params] $sink $labels
}

proc ::obuilder::writeNode {nodes id params sink labels} {
    foreach nag [dict get [dict get $nodes $id] nags] { {*}$sink nag $nag }
    foreach c [nodeComments $nodes $id $params $labels] { {*}$sink comment $c }
    foreach k [sortedKids $nodes $id] {
        {*}$sink move [dict get [dict get $nodes $k] san]
        writeNode $nodes $k $params $sink $labels
        {*}$sink back
    }
}

proc ::obuilder::eventTag {params} {
    variable LEVEL_NAMES
    variable STYLE_NAMES
    set color [expr {[dict get $params color] eq "w" ? "White" : "Black"}]
    set level [dict get $params level]
    if {[dict exists $LEVEL_NAMES $level]} { set level [dict get $LEVEL_NAMES $level] }
    set style [dict get $params style]
    if {[dict exists $STYLE_NAMES $style]} { set style [dict get $STYLE_NAMES $style] }
    return "$color/$style/$level"
}

# Counts of a result, for the dialog's summary and the comparison scripts:
# lines (leaves), nodes (moves), depth (the longest line in plies).
proc ::obuilder::summary {result} {
    set nodes [dict get $result nodes]
    set leaves 0
    set depth 0
    dict for {id n} $nodes {
        if {$id == 0 || [dict get $n kind] eq "ref"} continue
        if {![llength [dict get $n kids]]} {
            incr leaves
            if {[dict get $n ply] > $depth} { set depth [dict get $n ply] }
        }
    }
    return [dict create lines $leaves nodes [expr {[dict size $nodes] - 1}] depth $depth]
}
