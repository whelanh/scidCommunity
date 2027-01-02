### opening_builder.tcl: Opening Builder - the provider that answers from a database.
### Copyright (C) 2026 Tommaso Bergamasco
### SPDX-License-Identifier: GPL-2.0-or-later
###
### ::obuilder::build (opening_builder_core.tcl) asks its provider for the
### moves of a node; this file answers from a Scid database with sc_filter:
### the games that reach a node are the parent's games AND a board search of
### the node's position, so each search runs on a filter that shrinks down
### the line. Design: docs/opening-builder.md.
###
### State lives in the array S for one build at a time:
###   S(base)          the database
###   S(rootFen)       the root position
###   S(f,<path>)      the filter of the node at <path> (a SAN list)
###   S(m,<set>,<path>) the cached answer of `moves`
###   S(lru)           the paths whose filters are held, oldest first
###   S(g,<path>)      the cached answer of `model`
###   S(sets)          set name -> global filter (theory, recent, current, strong)
###   S(book)          obr | bin when a book is open in BOOK_SLOT
###   S(b,<path>)      the cached answer of `book`
### A node's filter goes when the core forgets the node, and the oldest ones
### past MAX_FILTERS, because each holds a byte per game of the database;
### ::obuilder::tree::finish releases the rest.

namespace eval ::obuilder::tree {
    variable S
    # Node filters held at once besides the root's; the rest are rebuilt from
    # the nearest held ancestor when asked for again.
    variable MAX_FILTERS 48
    variable progressCmd ""
    # How many wins and how many draws the core chooses a model game from.
    variable MODEL_GAMES 100
    # The book slot the builder opens its book in, apart from the Book
    # window's and the annotator's (see the list in tcl/windows/book.tcl).
    variable BOOK_SLOT 6
    # Lichess cloud evaluation: lines asked for, how long to wait for an
    # answer, the pause between requests (one is in flight at a time).
    variable EVAL_MPV 5
    variable EVAL_TIMEOUT_MS 15000
    variable EVAL_GAP_MS 250
    # EV(<key>) the answer for a FEN key: {pvs ...}, "" (Lichess has none)
    # or down; kept across builds, except down. evQueue: FENs to fetch;
    # evBusy: a request is in flight; evResting: the pause after an answer is
    # not over; evDown: the service did not answer
    # in this build, so nothing more is asked.
    variable EV
    variable evQueue {}
    variable evBusy 0
    variable evResting 0
    variable evDown 0
    variable evTick 0
}

# Opens a build on database `base` from position `rootFen`.
#   params    the core's parameters (color, theoryElo, trendYears, oppElo)
#   today     the current year, for the sets of recent games (passed in for
#             the tests)
proc ::obuilder::tree::begin {base rootFen params {today ""}} {
    variable S
    finish
    set S(base) $base
    set S(rootFen) $rootFen
    set S(lru) {}
    set S(sets) [dict create]
    set S(params) $params
    variable evDown
    variable evQueue
    set evDown 0
    set evQueue {}
    if {$today eq ""} { set today [clock format [clock seconds] -format %Y] }
    set f [sc_filter new $base]
    # Held before it is searched, like the sets: finish releases it if the
    # search is cancelled.
    set S(f,) $f
    searchPosition $f {}
    set side [dict get $params color]
    set elo [::obuilder::myElo $params]
    set tf [headerFilter theory [list -[expr {$side eq "w" ? "welo" : "belo"}] "$elo [sc_info limit elo]"]]
    set years [expr {[dict exists $params trendYears] ? [dict get $params trendYears] : 5}]
    set rf [sc_filter new $base]
    dict set S(sets) recent $rf
    sc_filter copy $base $rf $tf
    set dates [list -date "[expr {$today - $years + 1}].01.01 $today.12.31"]
    sc_filter search $base $rf header -filter AND {*}$dates
    # The replies are weighed on what opponents of about oppElo play now;
    # oppElo 0 is every opponent, unrated ones included.
    set crit $dates
    set opp [expr {$side eq "w" ? "belo" : "welo"}]
    set elo [dict get $params oppElo]
    if {$elo > 0} {
        set span [dict get $params oppSpan]
        lappend crit -$opp "[expr {max(1, $elo - $span)}] [expr {$elo + $span}]"
    }
    headerFilter current $crit
    headerFilter strong [list -$opp "[dict get $params strongElo] [sc_info limit elo]"]
    if {[dict exists $params book] && [dict get $params book] ne ""} {
        openBook [dict get $params book]
    }
}

# ------------------------------------------------------ cloud evaluation --

proc ::obuilder::tree::prefetch {fen} {
    variable EV
    variable evQueue
    variable evDown
    set key [::obuilder::fenKey $fen]
    if {$evDown || [info exists EV($key)] || $fen in $evQueue} { return }
    lappend evQueue $fen
    pump
}

# Sends the next queued request, unless one is in flight or has just been
# answered: ::obuilder::tree::rested then sends it.
proc ::obuilder::tree::pump {} {
    variable evQueue
    variable evBusy
    variable evResting
    variable EVAL_MPV
    if {$evBusy || $evResting || ![llength $evQueue]} { return }
    set fen [lindex $evQueue 0]
    set evQueue [lrange $evQueue 1 end]
    set evBusy 1
    if {[catch {
        ::lichess_eval::cloudEvalAsync $fen standard $EVAL_MPV \
            [list ::obuilder::tree::arrived $fen] obuilder
    }]} {
        arrived $fen 0 "" "no transport"
    }
}

# The answer for `fen` (see ::lichess_eval::cloudEvalAsync for ok/data):
# an evaluation, Lichess' "no evaluation" (cached as ""), or no answer -
# a failed transport or an error body such as 429 - after which this build
# asks nothing more, which is also how Lichess' rate limit is respected.
proc ::obuilder::tree::arrived {fen ok data {err ""}} {
    variable EV
    variable evBusy
    variable evDown
    variable evQueue
    variable evTick
    variable evResting
    variable EVAL_GAP_MS
    set evBusy 0
    set evResting 1
    after $EVAL_GAP_MS ::obuilder::tree::rested
    set key [::obuilder::fenKey $fen]
    set kind [expr {$ok ? [::reviewcloud::classify $data] : "bad"}]
    switch -- $kind {
        eval { set EV($key) [toEval [::reviewcloud::parse $data $fen] $fen] }
        none { set EV($key) "" }
        default {
            set evDown 1
            set evQueue {}
            if {![info exists EV($key)]} { set EV($key) down }
        }
    }
    incr evTick
}

# The pause after an answer is over.
proc ::obuilder::tree::rested {} {
    variable evResting 0
    pump
}

# A parsed reply (::reviewcloud::parse: White's view) as the core's
# evaluation: {pvs {{uci cp pv} ...} depth d} with cp for the side to move.
proc ::obuilder::tree::toEval {parsed fen} {
    if {$parsed eq ""} { return "" }
    set flip [expr {[dict get $parsed stm] eq "b" ? -1 : 1}]
    set pvs {}
    foreach pv [dict get $parsed pvs] {
        lassign $pv moves cp mate
        if {$cp eq ""} { set cp [::movelabels::mateToCp $mate] }
        lappend pvs [list [lindex $moves 0] [expr {$flip * $cp}] $moves]
    }
    return [dict create pvs $pvs depth [dict get $parsed depth]]
}

# The evaluation of `fen`, waiting for it (up to EVAL_TIMEOUT_MS) if it is
# not there yet; down when the service did not answer.
proc ::obuilder::tree::evalFen {fen} {
    variable EV
    variable evQueue
    variable evDown
    variable EVAL_TIMEOUT_MS
    set key [::obuilder::fenKey $fen]
    if {[info exists EV($key)] && $EV($key) ne "down"} { return $EV($key) }
    if {$evDown} { return down }
    unset -nocomplain EV($key)
    # Asked for now: to the front of the queue.
    set i [lsearch -exact $evQueue $fen]
    if {$i >= 0} { set evQueue [lreplace $evQueue $i $i] }
    set evQueue [linsert $evQueue 0 $fen]
    pump
    set timer [after $EVAL_TIMEOUT_MS [list ::obuilder::tree::timedOut $key]]
    # Another request going down empties the queue: stop waiting then too.
    while {![info exists EV($key)] && !$evDown} { vwait ::obuilder::tree::evTick }
    after cancel $timer
    if {![info exists EV($key)]} { return down }
    return $EV($key)
}

proc ::obuilder::tree::timedOut {key} {
    variable EV
    variable evDown
    variable evQueue
    variable evTick
    set evDown 1
    set evQueue {}
    if {![info exists EV($key)]} { set EV($key) down }
    incr evTick
}

# {san fen} of the UCI move `uci` from `fen`, or "" when it is not legal.
proc ::obuilder::tree::play {fen uci} {
    sc_game push
    set code [catch {
        sc_game startBoard $fen
        sc_move addSan $uci
        list [sc_game info previousMoveNT] [sc_pos fen]
    } res]
    sc_game pop
    if {$code} { return "" }
    return $res
}

proc ::obuilder::tree::openBook {file} {
    variable S
    variable BOOK_SLOT
    sc_book load $file $BOOK_SLOT
    set S(book) [expr {[string tolower [file extension $file]] eq ".obr" ? "obr" : "bin"}]
}

# The book's moves at `path` for the core (see opening_builder_core.tcl).
proc ::obuilder::tree::book {path} {
    variable S
    variable BOOK_SLOT
    if {![info exists S(book)]} { return {} }
    if {[info exists S(b,$path)]} { return $S(b,$path) }
    set out {}
    atPath $path {
        if {$S(book) eq "obr"} {
            set rows {}
            if {![catch { sc_book obrmoves $BOOK_SLOT } data] && [llength $data] == 3} {
                set rows [lindex $data 2]
            }
            foreach r $rows {
                lassign $r san nag flags hasStats score games w d l elo perf rec
                set colour [::book::obrColour $rec $nag]
                if {$colour ni {green blue red}} { set colour "" }
                lappend out [list $san $nag $colour $games]
            }
        } else {
            set moves {}
            catch { lassign [sc_book moves $BOOK_SLOT] moves }
            # Polyglot weights come as shares: "51%".
            foreach {san weight} $moves {
                if {$san ne ""} { lappend out [list $san 0 "" [string trimright $weight %]] }
            }
        }
        set res {}
        foreach r $out {
            lassign $r san nag colour weight
            set fen ""
            if {![catch { sc_move addSan $san }]} {
                set fen [sc_pos fen]
                sc_move back
            }
            lappend res [dict create san $san nag $nag colour $colour \
                weight $weight kind $S(book) fen $fen]
        }
        set out $res
    }
    set S(b,$path) $out
    return $out
}

# The set `name`: a new filter of the games that match header criteria `crit`.
proc ::obuilder::tree::headerFilter {name crit} {
    variable S
    set f [sc_filter new $S(base)]
    dict set S(sets) $name $f
    sc_filter search $S(base) $f header -filter RESET {*}$crit
    return $f
}

proc ::obuilder::tree::finish {} {
    variable S
    variable BOOK_SLOT
    # What is still queued is asked for nobody.
    variable evQueue {}
    if {![info exists S(base)]} { return }
    if {[info exists S(book)]} { catch { sc_book close $BOOK_SLOT } }
    foreach k [array names S f,*] { catch { sc_filter release $S(base) $S($k) } }
    if {[info exists S(sets)]} {
        dict for {name f} $S(sets) { catch { sc_filter release $S(base) $f } }
    }
    array unset S
}

proc ::obuilder::tree::isOpen {} {
    variable S
    return [info exists S(base)]
}

# Plays `path` from the root on a scratch game, runs `script` there and puts
# the user's game back, also on error. sc_game push holds one slot per base,
# so nothing that can pump events may run inside.
proc ::obuilder::tree::atPath {path script} {
    variable S
    sc_game push
    set code [catch {
        sc_game startBoard $S(rootFen)
        foreach san $path { sc_move addSan $san }
        uplevel 1 $script
    } res opts]
    sc_game pop
    return -options $opts $res
}

# Narrows filter f, already holding the parent's games, to the games that
# reach the position at `path`. The search is given the position and not run
# inside atPath: its progress bar pumps events.
proc ::obuilder::tree::searchPosition {f path} {
    variable S
    if {![llength $path]} {
        sc_filter reset $S(base) $f full
    }
    set fen [atPath $path { sc_pos fen }]
    sc_filter search $S(base) $f board Exact 0 0 $fen -filter AND
}

# The filter of the node at `path`, from the nearest ancestor held.
proc ::obuilder::tree::filterFor {path} {
    variable S
    variable MAX_FILTERS
    if {[info exists S(f,$path)]} {
        touch $path
        return $S(f,$path)
    }
    set parent [filterFor [lrange $path 0 end-1]]
    set f [sc_filter new $S(base)]
    if {[catch {
        sc_filter copy $S(base) $f $parent
        searchPosition $f $path
    } err opts]} {
        sc_filter release $S(base) $f
        return -options $opts $err
    }
    set S(f,$path) $f
    touch $path
    while {[llength $S(lru)] > $MAX_FILTERS} { forget [lindex $S(lru) 0] }
    return $f
}

# Releases the filter of the node at `path`, if it is held.
proc ::obuilder::tree::forget {path} {
    variable S
    if {![llength $path] || ![info exists S(f,$path)]} { return }
    set i [lsearch -exact $S(lru) $path]
    set S(lru) [lreplace $S(lru) $i $i]
    sc_filter release $S(base) $S(f,$path)
    unset S(f,$path)
}

proc ::obuilder::tree::touch {path} {
    variable S
    if {![llength $path]} { return }
    set i [lsearch -exact $S(lru) $path]
    if {$i >= 0} { set S(lru) [lreplace $S(lru) $i $i] }
    lappend S(lru) $path
}

# Games in the node at `path`.
proc ::obuilder::tree::count {path} {
    variable S
    return [sc_filter count $S(base) [filterFor $path]]
}

# The tree statistics of filter f as the core's move dicts, with the FEN
# and UCI of each move worked out at `path`.
proc ::obuilder::tree::statsOf {f path} {
    variable S
    set rows [sc_filter treestats $S(base) $f]
    set out {}
    atPath $path {
        set fen0 [sc_pos fen]
        foreach r $rows {
            lassign $r san games w d l elo perf
            if {$san eq {[end]}} continue
            set uci ""
            catch { set uci [sc_game SANtoUCI $san] }
            if {[catch { sc_move addSan $san }]} continue
            set fen [sc_pos fen]
            sc_move back
            lappend out [dict create san $san uci $uci fen $fen games $games \
                w $w d $d l $l elo $elo perf $perf]
        }
    }
    return $out
}

proc ::obuilder::tree::moves {path set} {
    variable S
    if {[info exists S(m,$set,$path)]} { return $S(m,$set,$path) }
    set f [filterFor $path]
    if {$set eq "all"} {
        set res [statsOf $f $path]
    } else {
        if {![dict exists $S(sets) $set]} { error "unknown set \"$set\"" }
        set tmp [sc_filter new $S(base)]
        set code [catch {
            sc_filter copy $S(base) $tmp $f
            sc_filter and $S(base) $tmp [dict get $S(sets) $set]
            statsOf $tmp $path
        } res opts]
        sc_filter release $S(base) $tmp
        if {$code} { return -options $opts $res }
    }
    set S(m,$set,$path) $res
    return $res
}

# The FENs of up to n plies of the most played continuation from `path`.
# The filters it needed on the way are not kept: most candidates are not
# chosen, and they would push out those of the open lines.
proc ::obuilder::tree::line {path n} {
    variable S
    set held $S(lru)
    set fens {}
    for {set i 0} {$i < $n} {incr i} {
        set best ""
        foreach m [moves $path all] {
            if {$best eq "" || [dict get $m games] > [dict get $best games]} { set best $m }
        }
        if {$best eq ""} break
        lappend fens [dict get $best fen]
        lappend path [dict get $best san]
    }
    foreach p $S(lru) { if {$p ni $held} { forget $p } }
    return $fens
}

# Candidates for the model game of the node at `path`: the MODEL_GAMES
# strongest wins of my side and as many draws (highest average Elo, then the
# most recent), as dicts {white welo black belo date result moves}.
proc ::obuilder::tree::model {path} {
    variable S
    variable MODEL_GAMES
    if {[info exists S(g,$path)]} { return $S(g,$path) }
    set f [filterFor $path]
    set win [expr {[dict get $S(params) color] eq "w" ? "1" : "0"}]
    set out {}
    foreach res [list $win =] {
        set tmp [sc_filter new $S(base)]
        set code [catch {
            sc_filter copy $S(base) $tmp $f
            sc_filter search $S(base) $tmp header -filter AND -result $res
            set rows {}
            if {[sc_filter count $S(base) $tmp]} {
                set rows [sc_base gameslist $S(base) 0 $MODEL_GAMES $tmp R-d-]
            }
            foreach {id info deleted} $rows {
                lassign $info gnum result moves white welo black belo date
                # The list writes a draw "=-=".
                if {$result eq "=-="} { set result 1/2-1/2 }
                lappend out [dict create white $white welo [string trim $welo ()] \
                    black $black belo [string trim $belo ()] date $date \
                    result $result moves $moves]
            }
        } err opts]
        sc_filter release $S(base) $tmp
        if {$code} { return -options $opts $err }
    }
    set S(g,$path) $out
    return $out
}

# The provider command the core calls (see opening_builder_core.tcl).
proc ::obuilder::tree::provider {op args} {
    variable progressCmd
    switch -- $op {
        moves { return [moves {*}$args] }
        line { return [line {*}$args] }
        book { return [book {*}$args] }
        model { return [model {*}$args] }
        forget { return [forget {*}$args] }
        prefetch { return [prefetch {*}$args] }
        eval { return [evalFen {*}$args] }
        play { return [play {*}$args] }
        progress {
            if {$progressCmd eq ""} { return 1 }
            return [{*}$progressCmd {*}$args]
        }
    }
    error "unknown provider operation \"$op\""
}

# Builds a skeleton from the board position of the current game on
# database `base` and returns the core's result. Of the game it reads that
# position alone, not the moves after it, and it does not change it.
#   params   the core's parameters
#   progress command prefix called with the core's progress dict; returns 0
#            to cancel
proc ::obuilder::tree::run {base params {progress ""}} {
    variable progressCmd
    set rootFen [sc_pos fen]
    set progressCmd $progress
    set code [catch {
        begin $base $rootFen $params
        ::obuilder::build ::obuilder::tree::provider $params $rootFen [count {}]
    } res opts]
    finish
    set progressCmd ""
    return -options $opts $res
}

# --------------------------------------------------------- the open game ----

# Adds a result of `run` to the current game, at the position it was built
# from, which stays the current one. Moves and comments the game has are
# kept and not repeated; nothing is removed, moved or promoted.
# Not "sc_game merge": where a line transposes, that may add the moves at
# another place of the game that has the position.
proc ::obuilder::tree::writeGame {result {labels {}}} {
    variable inVar {}
    ::obuilder::write $result ::obuilder::tree::sink $labels
}

# The sink of ::obuilder::write. `inVar` holds, for each move still open,
# whether it is the first of a variation.
proc ::obuilder::tree::sink {op {arg ""}} {
    variable inVar
    switch -- $op {
        move {
            set uci [sc_game SANtoUCI $arg]
            set var 0
            if {[sc_pos isAt vend]} {
                sc_move addSan $arg
            } elseif {[sc_game info nextMoveUCI] eq $uci} {
                sc_move forward
            } else {
                set var 1
                set i [lsearch -exact [sc_var list UCI] $uci]
                if {$i >= 0} {
                    sc_var moveInto $i
                } else {
                    sc_var create
                    sc_move addSan $arg
                }
            }
            lappend inVar $var
        }
        back {
            sc_move back
            if {[lindex $inVar end]} { sc_var exit }
            set inVar [lrange $inVar 0 end-1]
        }
        nag {
            # A move with symbols keeps those it has: a second evaluation
            # would replace the user's.
            if {[sc_pos getNags] eq "0"} { sc_pos addNag "\$$arg" }
        }
        comment {
            set old [sc_pos getComment]
            # Contained in the note counts as written, as when games are merged
            # (src/gamemerge.h, mergeComments).
            if {[string first $arg $old] >= 0} { return }
            if {$old ne ""} { set arg "$old; $arg" }
            sc_pos setComment $arg
        }
    }
}
