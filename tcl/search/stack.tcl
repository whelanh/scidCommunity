###
### search/stack.tcl: the stack a set's view shows.
###
### A set is the search stack that produced it. The stack is a list of nodes,
### left to right:
###
###   a step   s <operator> <step> <inverted>
###   a group  g <members>
###
### <operator> is "and", "or" or "" (the stack's first element carries none: it
### is ANDed with the set's content implicitly, and its stored operator only
### shows when it moves down). <step> is the search's operation
### {kind options hack invert native}, which is what makes a replay possible;
### the element's own <inverted> is authoritative and overrides the step's
### fourth field - the dialog can toggle it, and it rides with the element.
###
### A step is a search, or it is a removal: kind `remove`, its options the
### games it takes out ({{base gnum} ...}). A removal is a step like any other
### - it has a place in the chain, a level and a count - but it is evaluated in
### place, subtracting its games from what the steps before it found, and the
### backend search is not called for it. A removal is never inverted and its
### join is never turned over: the games were excluded one by one.
###
### A group is brackets and nothing else. Its join operator is the operator of
### its first member, drawn before the opening bracket. Inside the group the
### first member starts from every game and the later members combine with it;
### the group as a unit is then combined with the running result by that first
### member's operator. Flattening `1 AND (2 OR 3)` therefore gives
### `(1 AND 2) OR 3`, which is a different result - which is the point of the
### brackets.
###
### Inversion is a property of a step, never of the chain: a step's ¬
### complements what that step matched before the join, and ::stack::Negate
### turns the whole chain over by inverting every search step and swapping
### every join (De Morgan's dual).
###
### This file is the model and the evaluator; the strip and the Edit stack
### dialog are in windows/merged.tcl and windows/stackedit.tcl.

namespace eval ::stack {
    # The walk state of the replay in progress: the step it is at, the one it
    # started from, the window it reports in, and the level being built. One
    # replay runs at a time; EvalSeq recurses into the same state for a group's
    # members.
    variable st
    # The most atoms ::stack::SameResult enumerates: the ground counts as one
    # atom, each distinct search adds the next; a chain with more is replayed.
    variable AtomCap 14
}

# ---------------------------------------------------------------- nodes --

# ::stack::Step op step inverted
proc ::stack::Step {op step {inverted 0}} {
    return [list s $op $step [expr {$inverted ? 1 : 0}]]
}

# ::stack::Group members
proc ::stack::Group {members} {
    return [list g $members]
}

# ::stack::RemoveLabel n
#   How a removal step names itself: "3 games removed". One game is said in
#   the singular; every count above it uses the translated plural.
proc ::stack::RemoveLabel {n} {
    if {[llength [info commands ::tr]]} {
        if {$n == 1} {
            set one [::tr StackRemovedOne]
            if {$one ne "StackRemovedOne"} { return $one }
        } else {
            set many [::tr StackRemoved]
            if {$many ne "StackRemoved"} { return [format $many $n] }
        }
    }
    if {$n == 1} { return "1 game" }
    return "$n games"
}

proc ::stack::IsGroup {node} { return [expr {[lindex $node 0] eq "g"}] }
proc ::stack::IsStep {node} { return [expr {[lindex $node 0] eq "s"}] }
proc ::stack::Op {node} { return [lindex $node 1] }
proc ::stack::StepOf {node} { return [lindex $node 2] }
proc ::stack::Inverted {node} { return [expr {[lindex $node 3] ? 1 : 0}] }
proc ::stack::Members {node} { return [lindex $node 1] }

# ::stack::RemoveStep games
#   The chain step that takes games out of the result in place: kind `remove`,
#   its options the {{base gnum} ...} it removes. It joins with AND - a removal
#   is a subtraction, and neither an operator turning nor Negate touches it.
#   A step is {filter-op options hack invert native}, which is the shape a
#   search records, so a removal replays like any other step.
proc ::stack::RemoveStep {games} {
    set out {}
    foreach game $games {
        lassign $game gb gnum
        lappend out [list [::stack::DbKey $gb] $gnum]
    }
    return [::stack::Step "and" [list "and" [list remove $out] {} 0 {}] 0]
}

# ::stack::BaseClosed base
#   A memory database closed, so the token that named it in a removal goes: the slot
#   is free, and a database opened into it later is a different database.
proc ::stack::BaseClosed {base} {
    catch { unset ::stack::token_($base) }
    return
}

# ::stack::DbKey base
#   What a removal names a database by. A slot is reused the moment a database
#   closes, so a removal that named the slot would take games out of whichever
#   database was opened there next; and a removal is not tied to the view it was
#   made in, because it can name games in several databases at once. The path is
#   what the database is: an entry for a database that is not open now is simply
#   not applied, and applies again if that database is opened in the view.
proc ::stack::DbKey {base} {
    set path ""
    catch { set path [::dbselect::PathOf $base] }
    # No path means no key. The fallback used to be the slot's name, which is the
    # one thing a removal must never match on: a slot is handed to another database
    # the moment this one closes.
    if {$path eq ""} { return "" }
    # A database held in memory has no name of its own: the tag PathOf makes is its
    # slot. The key is a token made the first time the database is named and dropped
    # when it closes, so every view holding the same database shares it and no
    # database opened into that slot later inherits a removal meant for this one.
    if {[string match "<memory:*>" $path]} {
        if {![info exists ::stack::token_($base)]} {
            incr ::stack::nextToken_
            set ::stack::token_($base) \
                [format "<memory-db:%s>" $::stack::nextToken_]
        }
        return $::stack::token_($base)
    }
    # The selector's own rule: case is folded where the file system folds it, and
    # `Games.si5` and `games.si5` stay two databases where it does not.
    if {[llength [info commands ::dbselect::CanonKey]]} {
        return [::dbselect::CanonKey $path]
    }
    return $path
}

# ::stack::IsRemove node
#   Whether the step is a removal rather than a search.
proc ::stack::IsRemove {node} {
    if {![::stack::IsStep $node]} { return 0 }
    return [expr {[lindex [::stack::StepOf $node] 1 0] eq "remove"}]
}

# ::stack::RemovedGames node
#   The games a removal step takes out: {{base gnum} ...}.
proc ::stack::RemovedGames {node} {
    if {![::stack::IsRemove $node]} { return {} }
    return [lindex [::stack::StepOf $node] 1 1]
}

proc ::stack::WithOp {node op} {
    lassign $node tag a b c
    return [list $tag $op $b $c]
}

proc ::stack::WithInverted {node inverted} {
    lassign $node tag a b c
    return [list $tag $a $b [expr {$inverted ? 1 : 0}]]
}

# ::stack::FirstLeafPath stack
#   The path of the first step in the chain, or "" for an empty stack.
proc ::stack::FirstLeafPath {stack} {
    set i 0
    foreach node $stack {
        if {![::stack::IsGroup $node]} { return [list $i] }
        set inner [::stack::FirstLeafPath [::stack::Members $node]]
        if {$inner ne ""} { return [linsert $inner 0 $i] }
        incr i
    }
    return ""
}

# ::stack::Leaves stack
#   The steps of the chain, in evaluation order (depth first, left to right).
proc ::stack::Leaves {stack} {
    set out {}
    foreach node $stack {
        if {[::stack::IsGroup $node]} {
            lappend out {*}[::stack::Leaves [::stack::Members $node]]
        } else {
            lappend out $node
        }
    }
    return $out
}

# ::stack::LeafPaths stack
#   The path of every step, in evaluation order.
proc ::stack::LeafPaths {stack} {
    set out {}
    set i 0
    foreach node $stack {
        if {[::stack::IsGroup $node]} {
            foreach p [::stack::LeafPaths [::stack::Members $node]] {
                lappend out [linsert $p 0 $i]
            }
        } else {
            lappend out [list $i]
        }
        incr i
    }
    return $out
}

# ::stack::Count stack
#   How many steps the chain holds.
proc ::stack::Count {stack} {
    return [llength [::stack::LeafPaths $stack]]
}

# ::stack::Get stack path
#   The node at a path, or "" when the path names nothing.
proc ::stack::Get {stack path} {
    if {![llength $path]} { return "" }
    set index [lindex $path 0]
    if {$index < 0 || $index >= [llength $stack]} { return "" }
    set node [lindex $stack $index]
    if {[llength $path] == 1} { return $node }
    if {![::stack::IsGroup $node]} { return "" }
    return [::stack::Get [::stack::Members $node] [lrange $path 1 end]]
}

# ::stack::Replace stack path node
proc ::stack::Replace {stack path node} {
    set index [lindex $path 0]
    if {$index < 0 || $index >= [llength $stack]} { return $stack }
    if {[llength $path] == 1} {
        return [lreplace $stack $index $index $node]
    }
    set group [lindex $stack $index]
    if {![::stack::IsGroup $group]} { return $stack }
    set members [::stack::Replace [::stack::Members $group] \
        [lrange $path 1 end] $node]
    return [lreplace $stack $index $index [::stack::Group $members]]
}

# ::stack::Delete stack path
proc ::stack::Delete {stack path} {
    set index [lindex $path 0]
    if {$index < 0 || $index >= [llength $stack]} { return $stack }
    if {[llength $path] == 1} {
        return [lreplace $stack $index $index]
    }
    set group [lindex $stack $index]
    if {![::stack::IsGroup $group]} { return $stack }
    set members [::stack::Delete [::stack::Members $group] [lrange $path 1 end]]
    # A group of one is a group with nothing left to bracket: it unwraps, and a
    # group with no members goes.
    if {[llength $members] == 1 && ![::stack::IsGroup [lindex $members 0]]} {
        return [lreplace $stack $index $index [lindex $members 0]]
    }
    if {![llength $members]} {
        return [lreplace $stack $index $index]
    }
    return [lreplace $stack $index $index [::stack::Group $members]]
}

# ::stack::Insert stack path node
# ::stack::ListAt -- the list of nodes a path of containers reaches
proc ::stack::ListAt {stack path} {
    foreach index $path {
        if {$index >= [llength $stack]} { return {} }
        set stack [lindex $stack $index]
        if {[::stack::IsGroup $stack]} { set stack [::stack::Members $stack] }
    }
    return $stack
}

proc ::stack::Insert {stack path node} {
    if {![llength $path]} { return [lappend stack $node] }
    set index [lindex $path 0]
    if {[llength $path] == 1} {
        if {$index < 0} { set index 0 }
        if {$index > [llength $stack]} { set index [llength $stack] }
        return [linsert $stack $index $node]
    }
    if {$index < 0 || $index >= [llength $stack]} { return $stack }
    set group [lindex $stack $index]
    if {![::stack::IsGroup $group]} { return $stack }
    set members [::stack::Insert [::stack::Members $group] \
        [lrange $path 1 end] $node]
    return [lreplace $stack $index $index [::stack::Group $members]]
}

# ::stack::ParentPath path
proc ::stack::ParentPath {path} {
    return [lrange $path 0 end-1]
}

# ::stack::IndexOf path
proc ::stack::IndexOf {path} {
    return [lindex $path end]
}

# ::stack::LeafOrdinal stack path
#   Where a step sits in evaluation order (1-based), or 0 when it is not a step.
proc ::stack::LeafOrdinal {stack path} {
    set n 0
    foreach p [::stack::LeafPaths $stack] {
        incr n
        if {$p eq $path} { return $n }
    }
    return 0
}

# ::stack::Move stack fromPath toParentPath toIndex
#   Moves a node, operator and invert riding with it. The target index is a
#   position in the parent's children after the node is taken out. Returns ""
#   when the move would put a group inside itself.
proc ::stack::Move {stack fromPath toParentPath toIndex} {
    if {$fromPath eq ""} { return "" }
    # A group cannot be moved into its own subtree.
    if {[llength $toParentPath] >= [llength $fromPath] &&
        [lrange $toParentPath 0 [expr {[llength $fromPath] - 1}]] eq $fromPath} {
        return ""
    }
    set node [::stack::Get $stack $fromPath]
    if {$node eq ""} { return "" }
    # The node is taken out without unwrapping the group it was in: taking it out
    # of a group of two leaves a group of one, and unwrapping that moves the
    # siblings the target path is counted against - which lost the node and the
    # group together. The wrap is unwrapped at the end, once the node is in.
    set out [::stack::DeleteKeep $stack $fromPath]
    # The target path was counted against the tree the node was still in, so it
    # can name a different place once the node is gone. What moves is the list
    # the two paths part company in: that list holds one element fewer when the
    # node came out of it (a bracket left with no members is dropped), and
    # nothing at all when the node came out of something inside it.
    set target $toParentPath
    set depth 0
    while {$depth < [llength $fromPath] && $depth < [llength $toParentPath] &&
        [lindex $fromPath $depth] == [lindex $toParentPath $depth]} {
        incr depth
    }
    if {$depth < [llength $toParentPath] && $depth < [llength $fromPath] &&
        [lindex $fromPath $depth] < [lindex $toParentPath $depth]} {
        set prefix [lrange $fromPath 0 [expr {$depth - 1}]]
        if {$depth == 0} { set prefix {} }
        if {[llength [::stack::ListAt $out $prefix]] <
            [llength [::stack::ListAt $stack $prefix]]} {
            set target [lreplace $toParentPath $depth $depth \
                [expr {[lindex $toParentPath $depth] - 1}]]
        }
    }
    set out [::stack::Insert $out [concat $target [list $toIndex]] $node]
    return [::stack::Normalize $out]
}

# ::stack::GroupAt stack paths
#   Wraps siblings in one group. The steps need not follow each other: ones that
#   are apart are brought together first, at the place of the first of them, in
#   the order they are in. Grouping is about what belongs with what, and a reader
#   who picks two steps out of three has already said which two. Returns
#   {stack ok groupPath}, the path being the group the wrap made.
proc ::stack::GroupAt {stack paths} {
    if {[llength $paths] < 2} { return [list $stack 0] }
    set parent [::stack::ParentPath [lindex $paths 0]]
    set indexes {}
    foreach p $paths {
        if {[::stack::ParentPath $p] ne $parent} { return [list $stack 0] }
        set index [::stack::IndexOf $p]
        if {$index eq "" || [lsearch -exact $indexes $index] >= 0} {
            return [list $stack 0]
        }
        lappend indexes $index
    }
    set parentNode ""
    if {[llength $parent]} {
        set parentNode [::stack::Get $stack $parent]
        if {$parentNode eq "" || ![::stack::IsGroup $parentNode]} {
            return [list $stack 0]
        }
        set siblings [::stack::Members $parentNode]
    } else {
        set siblings $stack
    }
    if {[llength $indexes] > [llength $siblings]} { return [list $stack 0] }
    foreach i $indexes {
        if {$i < 0 || $i >= [llength $siblings]} { return [list $stack 0] }
    }
    set picked [lsort -integer $indexes]
    set first [lindex $picked 0]
    # The steps as they read now, then the siblings without them: the first of
    # them keeps its place, so grouping moves nothing that comes before it.
    set wrapped {}
    foreach i $picked { lappend wrapped [lindex $siblings $i] }
    set rest {}
    for {set i 0} {$i < [llength $siblings]} {incr i} {
        if {[lsearch -exact $picked $i] < 0} { lappend rest [lindex $siblings $i] }
    }
    set group [::stack::Group $wrapped]
    set out [concat [lrange $rest 0 [expr {$first - 1}]] [list $group] \
        [lrange $rest $first end]]
    if {[llength $parent]} {
        set out [::stack::Replace $stack $parent [::stack::Group $out]]
    }
    return [list [::stack::Normalize $out] 1 [concat $parent [list $first]]]
}

# ::stack::UngroupAt stack path
#   Breaks a group: its members take its place, so the first member's operator
#   now joins with the running result where the group did. Returns {stack ok}.
proc ::stack::UngroupAt {stack path} {
    set node [::stack::Get $stack $path]
    if {$node eq "" || ![::stack::IsGroup $node]} { return [list $stack 0] }
    set parent [::stack::ParentPath $path]
    set index [::stack::IndexOf $path]
    if {[llength $parent]} {
        set holder [::stack::Get $stack $parent]
        if {$holder eq ""} { return [list $stack 0] }
        set siblings [::stack::Members $holder]
    } else {
        set siblings $stack
    }
    set out [lreplace $siblings $index $index {*}[::stack::Members $node]]
    if {[llength $parent]} {
        set out [::stack::Replace $stack $parent [::stack::Group $out]]
    }
    # The bracket's first step was its base; once the bracket is gone it joins
    # what comes before it like any other step, and it can only be the base of
    # the chain if it lands at the top of it.
    return [list [::stack::Normalize $out] 1]
}

# ::stack::LeafSignatures stack
#   One entry per step in evaluation order: the step, the groups it sits in
#   (each with its operator and how many members it holds) and whether it starts
#   its own list. Two stacks whose signatures agree at a position evaluate that
#   position the same way, which is what tells a replay where to start. The
#   member count is part of the signature because a bracket's extent decides
#   whose result its last member leaves: A AND (B AND C AND D) and
#   A AND (B AND C) AND D agree on C's own context, yet C ends the bracket - and
#   so the chain - only in the second, so the level C left in the first is not
#   the value C ends with in the second.
proc ::stack::LeafSignatures {stack} {
    return [::stack::SignaturesOf $stack {}]
}

proc ::stack::SignaturesOf {nodes ctx} {
    set out {}
    set i 0
    foreach node $nodes {
        set first [expr {$i == 0}]
        if {[::stack::IsGroup $node]} {
            set members [::stack::Members $node]
            lappend out {*}[::stack::SignaturesOf $members \
                [concat $ctx [list [list [::stack::JoinOp $node] [llength $members]]]]]
        } else {
            lappend out [list $ctx $first $node]
        }
        incr i
    }
    return $out
}

# ::stack::SignatureDiff old new
#   Where two chains' leaf signatures first disagree, and the two lengths:
#   {first n m}. `first` is 1-based, or one past the shorter chain when every
#   shared position holds the same step.
proc ::stack::SignatureDiff {old new} {
    set a [::stack::LeafSignatures $old]
    set b [::stack::LeafSignatures $new]
    set n [llength $a]
    set m [llength $b]
    set common [expr {$n < $m ? $n : $m}]
    for {set i 0} {$i < $common} {incr i} {
        if {![string equal [lindex $a $i] [lindex $b $i]]} {
            return [list [expr {$i + 1}] $n $m]
        }
    }
    return [list [expr {$common + 1}] $n $m]
}

# ::stack::ChangedLeaf old new
#   The evaluation position of the first step that means something different
#   between two stacks, 1-based; 0 when the chain means the same thing. When one
#   chain is a prefix of the other, the answer is the first position the shorter
#   one does not have. A change that leaves the chain computing the same result
#   (a reorder, a regrouping, an operator spelling) is no change and answers 0.
proc ::stack::ChangedLeaf {old new} {
    if {[::stack::SameResult $old $new]} { return 0 }
    lassign [::stack::SignatureDiff $old $new] first n m
    if {$n != $m} { return $first }
    if {$first > $n} { return 0 }
    return $first
}

# ::stack::AtomKey node
#   What identifies a leaf as a search: its operation without the element's own
#   invert flag, which is a NOT on the result rather than part of the search.
proc ::stack::AtomKey {node} {
    lassign [::stack::StepOf $node] kind options hack oldinv native
    return [list $kind $options $hack $native]
}

# ::stack::AtomMask k rows
#   Atom k's truth table over `rows` assignments packed into one integer: bit i
#   is the atom's value under assignment i, where assignment i sets atom k to
#   bit k of i.
proc ::stack::AtomMask {k rows} {
    set half [expr {1 << $k}]
    set m [expr {((1 << $half) - 1) << $half}]
    set p [expr {$half << 1}]
    while {$p < $rows} {
        set m [expr {($m << $p) | $m}]
        incr p $p
    }
    return $m
}

# ::stack::FormulaMask nodes running groupCtx atomOf masks all
#   One node list's Boolean formula as a truth-table mask, mirroring EvalSeq:
#   a removal always subtracts (AND NOT its atom), a group starts from TRUE,
#   and a top-level list starts from the ground atom. `all` has every row set.
proc ::stack::FormulaMask {nodes running groupCtx atomOf masks all} {
    set first 1
    foreach node $nodes {
        if {[::stack::IsGroup $node]} {
            set g [::stack::FormulaMask [::stack::Members $node] $all 1 \
                $atomOf $masks $all]
            if {$first && $groupCtx} {
                set running $g
            } elseif {[::stack::JoinOp $node] eq "or"} {
                set running [expr {$running | $g}]
            } else {
                set running [expr {$running & $g}]
            }
            set first 0
            continue
        }
        set atom [lindex $masks [dict get $atomOf [::stack::AtomKey $node]]]
        set val [expr {[::stack::Inverted $node] ? ($all ^ $atom) : $atom}]
        if {[::stack::IsRemove $node]} {
            # A removal is subtraction wherever it sits and whatever its
            # operator says: the games it names come out of the running result.
            set running [expr {$running & ($all ^ $atom)}]
        } elseif {$first && $groupCtx} {
            # The first member of a group replaces the group's base.
            set running $val
        } elseif {[::stack::JoinOp $node] eq "or"} {
            set running [expr {$running | $val}]
        } else {
            set running [expr {$running & $val}]
        }
        set first 0
    }
    return $running
}

# ::stack::SameResult a b
#   Whether two chains compute the same result. The searches must be the same
#   multiset (an edit that changed a search is a change, not a reorder); given
#   that, both chains are read as Boolean formulas over the ground and one atom
#   per distinct leaf, and compared by enumerating every truth assignment - the
#   answer is exact rather than a rewrite heuristic. More distinct atoms than
#   ::stack::AtomCap cannot be enumerated, and answer "not equivalent" so the
#   caller replays.
#   The result compared is which games the chain matches. A filter also carries
#   for each game the ply of its match, and that value belongs to the search
#   whose evaluation set it (the step that ran last over the game), so a replay
#   of a reordered chain would leave other positions: a chain that answers this
#   test keeps the level it holds, positions included, until a step next runs.
proc ::stack::SameResult {a b} {
    if {$a eq $b} { return 1 }
    set la [::stack::Leaves $a]
    set lb [::stack::Leaves $b]
    if {[llength $la] != [llength $lb]} { return 0 }
    if {![llength $la]} { return 1 }
    set ka [lmap n $la {::stack::AtomKey $n}]
    set kb [lmap n $lb {::stack::AtomKey $n}]
    if {[lsort $ka] ne [lsort $kb]} { return 0 }
    set atoms [lsort -unique $ka]
    # Atom 0 is the ground; the distinct searches follow it.
    set n [expr {[llength $atoms] + 1}]
    if {$n > $::stack::AtomCap} { return 0 }
    set rows [expr {1 << $n}]
    set all [expr {(1 << $rows) - 1}]
    set masks [list [::stack::AtomMask 0 $rows]]
    set atomOf [dict create]
    set i 1
    foreach key $atoms {
        dict set atomOf $key $i
        lappend masks [::stack::AtomMask $i $rows]
        incr i
    }
    set ma [::stack::FormulaMask $a [lindex $masks 0] 0 $atomOf $masks $all]
    set mb [::stack::FormulaMask $b [lindex $masks 0] 0 $atomOf $masks $all]
    return [expr {$ma == $mb}]
}

# --------------------------------------------------------------- negation --

# ::stack::SwapOp op
#   The join the other way round: AND becomes OR and OR becomes AND. What is
#   not a join - "" at the head of a chain, RESET - is not a join to swap.
proc ::stack::SwapOp {op} {
    switch -- $op {
        and { return "or" }
        or  { return "and" }
    }
    return $op
}

# ::stack::Negate stack
#   The complement of what the chain computes, as another chain: De Morgan's
#   dual. Every search step is inverted and every join is swapped, inside
#   brackets as well as outside. A removal step is left exactly as it is - not
#   inverted, its join not swapped - because the games it names were excluded
#   one at a time and there is no surface that would take them back in. A chain
#   with a removal is therefore not complemented exactly; that is the trade.
#   It is an involution: negating twice gives the chain back.
proc ::stack::Negate {stack} {
    if {![::stack::Negatable $stack]} { return $stack }
    return [::stack::NegateNodes $stack 1]
}

# ::stack::Negatable stack
#   Whether the whole chain can be turned over at all. The complement of a chain
#   joined with the set by OR is `not ground AND not step`, and nothing in the
#   model can write `not ground` - an OR in front of the first step adds the whole
#   set, so its complement is not a chain over the same set. The dialog offers the
#   action only when the head is joined with AND, where turning the steps over and
#   swapping the joins is exactly the complement.
proc ::stack::Negatable {stack} {
    set nodes $stack
    if {![llength $nodes]} { return 0 }
    return [expr {[::stack::JoinOp [lindex $nodes 0]] eq "and"}]
}

# ::stack::NegateNodes nodes ?top?
#   One node list turned over. `top` says the list is the chain itself, whose
#   first node is joined with the set by AND - the only head `Negate` accepts, so
#   there is no join at the head to swap. Inside a group the first member's
#   operator IS the bracket's join, so it is swapped.
proc ::stack::NegateNodes {nodes {top 0}} {
    set out {}
    set i 0
    foreach node $nodes {
        if {[::stack::IsGroup $node]} {
            # A bracket that starts the chain is where the chain starts: its
            # first member is the head, and the head carries no operator to turn
            # over. Swapping it would write an OR that the head cannot hold, and
            # the next edit would quietly erase it.
            lappend out [::stack::Group \
                [::stack::NegateNodes [::stack::Members $node] \
                    [expr {$top && $i == 0}]]]
        } elseif {[::stack::IsRemove $node]} {
            lappend out $node
        } else {
            if {$i > 0 || !$top} {
                # The join as it is evaluated, not as it is stored: a step that
                # still carries RESET or nothing from where it was first joins
                # with AND (::stack::JoinOp), so its dual is OR. Swapping the raw
                # value left it AND, and the two complements were ANDed.
                set node [::stack::WithOp $node [::stack::SwapOp [::stack::JoinOp $node]]]
            }
            set node [::stack::WithInverted $node \
                [expr {[::stack::Inverted $node] ? 0 : 1}]]
            lappend out $node
        }
        incr i
    }
    return $out
}

# ------------------------------------------------------------- expression --

# ::stack::Truncate stack n
#   The part of a chain that the first `n` searches reach: steps past it are
#   dropped, and a group the cut runs through keeps the members it reached (a
#   group left with one member is that member). What a view is walking is the
#   chain read through this, so walking never edits what the chain is.
proc ::stack::Truncate {stack n} {
    if {$n <= 0} { return {} }
    set out {}
    foreach node $stack {
        if {$n <= 0} { break }
        if {[::stack::IsGroup $node]} {
            set members [::stack::Members $node]
            set inside [::stack::Count $members]
            if {$inside <= $n} {
                lappend out $node
                incr n -$inside
                continue
            }
            set part [::stack::Truncate $members $n]
            incr n -[::stack::Count $part]
            if {[llength $part] == 1} {
                lappend out [lindex $part 0]
            } elseif {[llength $part]} {
                lappend out [::stack::Group $part]
            }
        } else {
            lappend out $node
            incr n -1
        }
    }
    return $out
}

# ::stack::DeleteKeep stack path
#   Like Delete, but a group left with one member keeps it. A caller that is
#   about to put the node back somewhere needs the paths around the hole to stay
#   where they are; ::stack::Normalize unwraps what is left afterwards.
proc ::stack::DeleteKeep {stack path} {
    set index [lindex $path 0]
    if {$index < 0 || $index >= [llength $stack]} { return $stack }
    if {[llength $path] == 1} { return [lreplace $stack $index $index] }
    set group [lindex $stack $index]
    if {![::stack::IsGroup $group]} { return $stack }
    set members [::stack::DeleteKeep [::stack::Members $group] \
        [lrange $path 1 end]]
    if {![llength $members]} { return [lreplace $stack $index $index] }
    return [lreplace $stack $index $index [::stack::Group $members]]
}

# ::stack::Normalize stack
#   The chain as it has to be to be read and replayed: a group with one member is
#   that member, a group with none is not there, and RESET is where it belongs.
#   RESET is not an operator a step carries about: it says a chain starts here,
#   so it belongs to whatever is first and to nothing else. A step that was first
#   and has been moved down joins with AND until something puts it back on top,
#   which is the operator the rest of the chain uses.
proc ::stack::Normalize {stack} {
    set out {}
    foreach node $stack {
        set first [expr {[llength $out] == 0}]
        if {![::stack::IsGroup $node]} {
            # RESET is a directive, not an operator: it says the chain starts here
            # with the AND the first member carries. It is never stored - the step
            # keeps a real operator, which it shows again if it is moved down and
            # hides while it is first.
            if {[::stack::Op $node] eq "reset"} {
                set node [::stack::WithOp $node "and"]
            }
            lappend out $node
            continue
        }
        set members [::stack::Normalize [::stack::Members $node]]
        if {![llength $members]} { continue }
        if {[llength $members] == 1 && ![::stack::IsGroup [lindex $members 0]]} {
            set only [lindex $members 0]
            if {[::stack::Op $only] eq "reset"} {
                set only [::stack::WithOp $only "and"]
            }
            lappend out $only
            continue
        }
        lappend out [::stack::Group $members]
    }
    return $out
}

# ::stack::LeafOwner stack leaf
#   The top-level element a step belongs to: {index firstLeaf}. A step at the top
#   level is its own owner and is its first leaf; a step inside a group answers
#   with the group, and the leaf the group starts at.
proc ::stack::LeafOwner {stack leaf} {
    set seen 0
    set index 0
    foreach node $stack {
        set count [expr {[::stack::IsGroup $node] ? [::stack::Count [::stack::Members $node]] : 1}]
        if {$leaf <= $seen + $count} {
            return [list $index [expr {$seen + 1}]]
        }
        incr seen $count
        incr index
    }
    return [list "" ""]
}

# ::stack::Label step
#   How a step names itself in the strip, the dialog and the expression. A step
#   is {filter-op options hack invert native}, so the search's kind is the first
#   word of its options.
proc ::stack::Label {step} {
    set options [lindex $step 1]
    if {![llength $options]} { return [trStep Unknown] }
    set kind [lindex $options 0]
    set rest [lrange $options 1 end]
    switch -- $kind {
        moves {
            lassign $rest moves side mate
            set text [trStep Moves]
            if {[llength $moves]} { append text ": [join $moves { }]" }
            switch -- $side {
                w { append text " ([trStep White])" }
                b { append text " ([trStep Black])" }
            }
            return $text
        }
        material { return [trStep Material] }
        header   { return [trStep Header] }
        board    { return [trStep Position] }
        cql      { return [trStep CQL] }
        comments { return [trStep Comments] }
        remove   { return [::stack::RemoveLabel [llength [lindex $rest 0]]] }
        tags {
            lassign $rest name value
            return "[trStep Tags]: $name = $value"
        }
    }
    return [trStep Unknown]
}

proc ::stack::trStep {key} {
    if {[llength [info commands ::tr]]} {
        switch -- $key {
            Moves    { return [::tr Moves] }
            White    { return [::tr White] }
            Black    { return [::tr Black] }
            Material { return [::tr Material] }
            Header   { return [::tr StackHeader] }
            Position { return [::tr StackPosition] }
            CQL      { return [::tr StackCQL] }
            Comments { return [::tr GlistComments] }
            Tags     { return [::tr StackTags] }
        }
    }
    return $key
}

# ::stack::JoinOp node
#   The operator a node joins with what is on its left. A group has none of its
#   own: it is its first member's, which is what is drawn before the bracket.
proc ::stack::JoinOp {node} {
    if {[::stack::IsGroup $node]} {
        set members [::stack::Members $node]
        if {![llength $members]} { return "and" }
        return [::stack::JoinOp [lindex $members 0]]
    }
    set op [::stack::Op $node]
    # RESET is where a chain starts, not how a step joins: a row that still
    # carries it from when it was first joins with AND.
    if {$op eq "reset"} { return "and" }
    return [expr {$op eq "" ? "and" : $op}]
}

# ::stack::Expr stack
#   The chain as it will be evaluated: one string, so a text widget can show it
#   as written. Inversion is spelled out in front of the step it applies to.
proc ::stack::Expr {stack} {
    return [::stack::ExprNodes $stack 1]
}

# ::stack::ExprNodes nodes
#   One node list as an expression. The first node of any list carries no
#   operator: at the top it is ANDed with the set's content, and inside a group
#   it starts the group (its operator is the one drawn before the bracket).
#
#   Inversion is written in words, never with the sign: a step that is inverted
#   reads "not Moves: Bc4". A whole list that is inverted - every search step of
#   it, which is what Negate stack leaves - reads "not (A and B)" instead of
#   "not A or not B": the two say the same thing (De Morgan), and the second one
#   makes the reader work it out. A removal is never inverted, so a chain that
#   holds one is never a complement and keeps its step-by-step wording.
proc ::stack::ExprNodes {nodes {top 0}} {
    # The "not (...)" reading is De Morgan's, and it holds only while the list is
    # joined by AND: with a head joined by OR the chain means
    # `ground OR not first`, which no negation of the rest can say.
    if {[llength $nodes] && [::stack::AllInverted $nodes] &&
        [::stack::Negatable $nodes]} {
        set plain [::stack::ExprNodes [::stack::Unnegate $nodes $top] $top]
        if {[llength $nodes] == 1} { return "not $plain" }
        return "not ($plain)"
    }
    set parts {}
    set i 0
    foreach node $nodes {
        set prefix ""
        # The head's operator is written too when it is not the implicit AND: the
        # line and the dialog both let the reader set it, and it is applied.
        if {$i > 0} {
            append prefix "[string toupper [::stack::JoinOp $node]] "
        } elseif {$top && [string toupper [::stack::JoinOp $node]] ne "AND"} {
            # Only the chain's head prints its own operator here: a group's first
            # member's operator is the bracket's join, and the bracket already
            # wrote it before the "(".
            append prefix "[string toupper [::stack::JoinOp $node]] "
        }
        if {[::stack::IsGroup $node]} {
            set inner [::stack::ExprNodes [::stack::Members $node] 0]
            lappend parts "${prefix}($inner)"
        } else {
            set label [::stack::Label [::stack::StepOf $node]]
            if {[::stack::Inverted $node]} { set label "not $label" }
            lappend parts "$prefix$label"
        }
        incr i
    }
    return [join $parts " "]
}

# ::stack::AllInverted nodes
#   Whether every search step of the list, brackets included, is inverted, and
#   there is at least one of them. A removal is never inverted, so a chain that
#   holds one is not all inverted.
proc ::stack::AllInverted {nodes} {
    set steps 0
    foreach node $nodes {
        if {[::stack::IsGroup $node]} {
            set members [::stack::Members $node]
            if {![llength $members] || ![::stack::AllInverted $members]} {
                return 0
            }
            incr steps [::stack::Count $members]
            continue
        }
        if {[::stack::IsRemove $node] || ![::stack::Inverted $node]} { return 0 }
        incr steps
    }
    return [expr {$steps > 0}]
}

# ::stack::Unnegate nodes
#   The list an inverted list was made from: every step made upright again and
#   every join swapped back. It is the inverse of ::stack::Negate on the steps,
#   so a list that is read as "not (...)" of this one says what it evaluates to.
proc ::stack::Unnegate {nodes {top 0}} {
    set out {}
    set i 0
    foreach node $nodes {
        if {[::stack::IsGroup $node]} {
            # A bracket that starts the chain is joined with the set by its first
            # member's operator - the member NegateNodes left alone - so the flag
            # travels with the recursion.
            lappend out [::stack::Group \
                [::stack::Unnegate [::stack::Members $node] \
                    [expr {$i == 0 && $top}]]]
            incr i
            continue
        }
        # The chain's head is joined with the set by its own operator, which is
        # not a join Negate swapped: putting the chain back leaves it alone. Inside
        # a group the first member's operator is the bracket's join, so it goes back.
        if {$i > 0 || !$top} {
            # The join as it is applied, not the operator as it is stored: a step
            # with no operator of its own joins with AND, and NegateNodes swapped
            # that AND to OR. Swapping the stored "" back would leave "" (AND) and
            # the two would stop being inverses.
            set node [::stack::WithOp $node \
                [::stack::SwapOp [::stack::JoinOp $node]]]
        }
        lappend out [::stack::WithInverted $node 0]
        incr i
    }
    return $out
}

# -------------------------------------------------------------- evaluating --

# ::stack::LevelFilter base entry
#   The filter a level entry names, without changing its ownership: "db" is the
#   database's own filter, "own" a filter this set holds, "set" the filter
#   another set holds in the same database. "" when it no longer exists.
proc ::stack::LevelFilter {base entry} {
    if {![llength $entry]} { return "" }
    switch -- [lindex $entry 0] {
        db  { return [lindex $entry 1] }
        own { return [lindex $entry 1] }
        ref { return [lindex $entry 2] }
        set {
            set id [lindex $entry 1]
            foreach src [::searchsets::Sources $id] {
                if {[lindex $src 0] == $base} { return [lindex $src 1] }
            }
            return ""
        }
    }
    return ""
}

# ::stack::DetachLevel base entry
#   A filter holding what a level entry holds, owned by the caller. "" when the
#   level cannot be read any more (its set was closed), which makes the caller
#   replay from the beginning.
proc ::stack::DetachLevel {base entry} {
    set from [::stack::LevelFilter $base $entry]
    if {$from eq ""} { return "" }
    if {[catch {
        set filter [sc_filter new $base]
        sc_filter copy $base $filter $from
    }]} {
        catch { sc_filter release $base $filter }
        return ""
    }
    return $filter
}

# ::stack::OwnsLevel entry
#   Whether the entry is a filter this set must give back.
# ::stack::OwnsLevel entry
#   Whether the set whose levels hold this entry may release it. A level a set
#   inherited from the set it refines is read here and owned there: releasing it
#   here would take the filter out from under the set that made it.
proc ::stack::OwnsLevel {entry} {
    return [expr {[llength $entry] && [lindex $entry 0] eq "own"}]
}

# ::stack::Combine base op left right
#   left combined with right by op, in a filter of its own. Both inputs stay
#   the caller's.
proc ::stack::Combine {base op left right} {
    set dest [sc_filter new $base]
    sc_filter copy $base $dest $left
    if {$op eq "or"} {
        sc_filter or $base $dest $right
    } else {
        sc_filter and $base $dest $right
    }
    return $dest
}

# ::stack::EvalSeq base nodes running groupCtx
#   Evaluates one node list and returns the filter it ends with, which the
#   caller owns. `running` is what the list starts from and is consumed (released
#   or replaced); groupCtx says the list is a group's members, so its first node
#   starts the group rather than joining the set's content.
proc ::stack::EvalSeq {base nodes running groupCtx} {

    set seqFirst [expr {$::stack::st(leaf) + 1}]
    set first 1
    foreach node $nodes {
        if {[::stack::IsGroup $node]} {
            set members [::stack::Members $node]
            set count [::stack::Count $members]
            # A group entirely before the re-run starts is skipped whole.
            if {$::stack::st(leaf) + $count < $::stack::st(start)} {
                incr ::stack::st(leaf) $count
                set first 0
                continue
            }
            set gbase [sc_filter new $base]
            sc_filter reset $base $gbase full
            # The group's members consume `gbase` the way any list consumes what
            # it starts from: its first step replaces it.
            if {[catch {::stack::EvalSeq $base $members $gbase 1} g opts]} {
                # The nested call consumed `gbase` - it owns what it is given and
                # releases it, on success and on failure - so only what this level
                # still holds is released here.
                catch { sc_filter release $base $running }
                return -options $opts $g
            }
            if {$first && $groupCtx} {
                # The group starts its enclosing group: it is that group's base.
                catch { sc_filter release $base $running }
                set running $g
            } else {
                # A group that starts the chain is joined with it by the operator
                # its first member carries, which is the bracket's own join - the
                # reader can turn that over, so it is not forced to AND.
                set op [::stack::JoinOp $node]
                # A combine that fails must not leave either filter behind: the
                # caller's failure path releases what the replay already held, and
                # these are part of what it held.
                if {[catch {::stack::Combine $base $op $running $g} joined]} {
                    catch { sc_filter release $base $g }
                    catch { sc_filter release $base $running }
                    return -code error $joined
                }
                catch { sc_filter release $base $g }
                catch { sc_filter release $base $running }
                set running $joined
                # A step after the bracket resumes from what the bracket left,
                # which is the bracket combined with what came before it - not
                # the value the bracket's last member had inside it. The level
                # the last member recorded is replaced by the combined one.
                set lv $::stack::st(levels)
                set lastIndex [expr {[llength $lv] - 1}]
                if {$lastIndex >= 0} {
                    set old [lindex $lv $lastIndex]
                    if {[::stack::OwnsLevel $old]} {
                        catch { sc_filter release $base [lindex $old 1] }
                    }
                    lset lv $lastIndex [::stack::LevelEntry $base $running \
                        [expr {[catch {sc_filter count $base $running} cn] ? "" : $cn}]]
                    set ::stack::st(levels) $lv
                }
            }
            set first 0
            continue
        }

        incr ::stack::st(leaf)
        if {$::stack::st(leaf) < $::stack::st(start)} {
            set first 0
            continue
        }
        # The first step re-run starts from the level the previous one left.
        # A step that starts its own list uses the list's own base instead.
        if {$::stack::st(leaf) == $::stack::st(start) && $::stack::st(leaf) > $seqFirst} {
            set resumed [::stack::DetachLevel $base [lindex $::stack::st(levels) end]]
            if {$resumed ne ""} {
                catch { sc_filter release $base $running }
                set running $resumed
            }
        }

        set step [::stack::StepOf $node]
        lassign $step kind options hack oldinv native
        set inv [::stack::Inverted $node]
        # The first step is joined with the set's content by the operator it
        # carries, and the reader sets that operator like any other. OR there adds
        # the set to itself - the step then finds every game - which is the
        # reader's call, not something to be prevented.
        set op [expr {$first && $groupCtx ? "reset" : [::stack::Op $node]}]
        if {$op eq ""} { set op "and" }
        # Only the first step of a list starts from a fresh base. A step that
        # carries RESET from the top of the chain it was moved off must not
        # throw away what came before it.
        if {$op eq "reset" && !$first} { set op "and" }

        if {[llength $::stack::st(w)] && [winfo exists $::stack::st(w)] &&
            [winfo exists $::stack::st(w).f.t]} {
            catch {
                $::stack::st(w).f.t configure -text [format [::tr StackReapplying] \
                    $::stack::st(leaf) $::stack::st(total) [::stack::Label $step]]
            }
        }

        if {[::stack::IsRemove $node]} {
            # A removal is a subtraction in place: the games it names come out
            # of what the steps before it left. The backend search is not
            # called, because there is nothing to search for.
            set dest [sc_filter new $base]
            # A copy that fails must not take the new filter with it: the caller's
            # failure path releases what the replay holds, and this is not one of
            # those yet.
            if {[catch { sc_filter copy $base $dest $running }]} {
                catch { sc_filter release $base $dest }
                set dest ""
            }
            if {$dest eq ""} {
                catch { sc_filter release $base $running }
                return -code error [::tr StackReplaying]
            }
            set key [::stack::DbKey $base]
            foreach game [::stack::RemovedGames $node] {
                lassign $game gb gnum
                # An empty key names nothing: without this every pathless database
                # would answer to a removal recorded on any other.
                if {$key ne "" && $gb eq $key} {
                    catch { sc_filter remove $base $dest $gnum }
                }
            }
            catch { sc_filter release $base $running }
            set running $dest
            set n ""
            catch { set n [sc_filter count $base $running] }
            lappend ::stack::st(levels) [::stack::LevelEntry $base $running $n]
            set first 0
            continue
        }

        if {[catch {::search::search_one_ $::stack::st(w) $base $running $op \
                $options $hack $inv 1 $native} result opts]} {
            catch { sc_filter release $base $running }
            return -options $opts $result
        }
        lassign $result dest err res code
        if {$err || $dest eq ""} {
            catch { sc_filter release $base $running }
            if {$dest ne ""} { catch { sc_filter release $base $dest } }
            # The code travels with the message: a Stop is the reader's own
            # decision, and every caller tells it apart by -errorcode.
            return -code error -errorcode $code $res
        }
        catch { sc_filter release $base $running }
        set running $dest
        # The level keeps the number of games it found: the line and the dialog
        # both show it, and counting a filter one byte at a time is work to do
        # once per replay rather than once per redraw.
        set n ""
        catch { set n [sc_filter count $base $running] }
        lappend ::stack::st(levels) [::stack::LevelEntry $base $running $n]
        set first 0
    }
    return $running
}

# ::stack::LevelEntry base filter ?count?
#   The level entry for a result just found. A copy that failed leaves an entry
#   that reads as gone - it keeps its place and a replay asks for the step again -
#   rather than one that owns an empty filter, which reads as a level with no games.
proc ::stack::LevelEntry {base filter {n ""}} {
    set copy [::stack::copyFilter $base $filter]
    if {$copy eq ""} { return [list gone] }
    return [list own $copy $n]
}

# ::stack::copyFilter base filter
#   A filter of its own holding what `filter` holds.
proc ::stack::copyFilter {base filter} {
    set copy [sc_filter new $base]
    if {[catch { sc_filter copy $base $copy $filter }]} {
        # A level entry names a filter that holds something: a copy that failed is
        # released rather than recorded empty.
        catch { sc_filter release $base $copy }
        return ""
    }
    return $copy
}

# ::stack::Eval setId base ?start? ?w?
#   Replays the set's chain in one database. `start` is the evaluation position
#   of the first step to run (1 for the whole chain). Returns {filter levels
#   start}: the chain's result, owned by the caller, the level entries for the
#   whole chain, and the position the replay actually began at - a seed that
#   could not be read sends it back to step 1. Nothing already stored is
#   released here: the caller publishes what the replay made and releases what
#   it replaced, so a replay that is stopped leaves the set exactly as it was.
proc ::stack::Eval {setId base {start 1} {w ""} {chain ""}} {
    # The chain to evaluate: the one the set holds, cut at its cursor, unless the
    # caller is applying an edit it has not written yet.
    if {$chain eq ""} {
        set stack [::searchsets::Chain $setId]
    } else {
        set stack $chain
    }
    set total [::stack::Count $stack]
    if {$total < 1} {
        set filter [sc_filter new $base]
        sc_filter reset $base $filter full
        return [list $filter [list [list db dbfilter]]]
    }
    if {$start < 1} { set start 1 }
    if {$start > $total} { set start $total }
    set old [::searchsets::Levels $setId $base]

    # Where the running result starts from: the level after the step before the
    # one being re-run. When that step is inside a group the level it left is a
    # level of the group, and a group re-evaluates as a unit - so what the top
    # level runs from is the level before the whole bracketed element, or the
    # whole database when the element starts the chain.
    set seed [expr {$start - 1}]
    lassign [::stack::LeafOwner $stack $start] ownerIndex ownerFirstLeaf
    if {$ownerFirstLeaf ne "" && $ownerFirstLeaf < $start} {
        # The bracket re-runs from its first member, not only from its seed: a
        # start left inside it skipped the members before it, and in a nested
        # bracket the outer one then joined the inner result with the whole
        # database instead of with what its earlier members found.
        set seed [expr {$ownerFirstLeaf - 1}]
        set start $ownerFirstLeaf
    }
    set running ""
    if {$seed > 0} {
        set running [::stack::DetachLevel $base [lindex $old $seed]]
        # A level whose set was closed cannot be read: the chain is replayed
        # from the content instead.
        if {$running eq ""} { set start 1; set seed 0 }
    }
    # Entries 0 .. start-1 stay: the content and every step before the one
    # being changed. The ones being replaced stay in the set until the whole
    # replay has finished: an action that is stopped changes nothing, so
    # nothing it was going to replace may be released while it can still be
    # abandoned.
    set levels [lrange $old 0 [expr {$start - 1}]]
    # Level 0 is the ground the chain starts from. A chain re-run from its first
    # step starts from the filter the view was made over - not from the database's
    # current filter, which is what the replay used to guess and what a later
    # search may have moved.
    if {$start == 1 && ![llength $levels] && [llength $old]} {
        set levels [list [lindex $old 0]]
    }

    set ::stack::st(leaf) 0
    set ::stack::st(start) $start
    set ::stack::st(total) $total
    set ::stack::st(w) $w
    set ::stack::st(levels) $levels

    if {$seed <= 0} {
        set running ""
        if {[llength $levels]} {
            set entry [lindex $levels 0]
            # `{db dbfilter}` is the older marker for "the database itself": a set
            # made before any ground was recorded. Anything else names a filter,
            # and that filter is what the first step is computed over.
            if {[lindex $entry 0] ne "db"} {
                catch { set running [::stack::DetachLevel $base $entry] }
            }
        }
        if {$running eq ""} {
            set running [sc_filter new $base]
            # The chain starts from the whole database. `dbfilter` is whatever the
            # last search left in that slot, and a step replayed on top of its own
            # result is not the step's meaning: an inverted one ANDs its complement
            # onto itself and finds nothing.
            sc_filter reset $base $running full
        }
    }

    set ok 0
    try {
        set filter [::stack::EvalSeq $base $stack $running 0]
        set ok 1
    } finally {
        if {!$ok} {
            # Whatever ran is this set's, and a failed replay leaves nothing.
            foreach entry [lrange $::stack::st(levels) $start end] {
                if {[::stack::OwnsLevel $entry]} {
                    catch { ::searchsets::ReleaseLevel $setId $base [lindex $entry 1] }
                }
            }
            # What this replay created is released; what the set already held
            # is untouched, because the set is not written until the replay has
            # finished.
            set ::stack::st(levels) [lrange $old 0 [expr {$start - 1}]]
        }
    }
    return [list $filter $::stack::st(levels) $start]
}

# ::stack::Run setId base ?start? ?w?
#   The set's chain in one database: the filter the set should hold there,
#   owned by the caller. The level entries are stored on the set as the replay
#   produces them.
proc ::stack::Run {setId base {start 1} {w ""}} {
    set old [::searchsets::Levels $setId $base]
    lassign [::stack::Eval $setId $base $start $w] filter levels
    ::searchsets::SetLevels $setId $base $levels
    # The levels this replay replaced are the set's own, and the set does not name
    # them any more: released here, as the editing path releases them.
    set kept {}
    foreach entry $levels {
        if {[::stack::OwnsLevel $entry]} { lappend kept [lindex $entry 1] }
    }
    foreach entry $old {
        if {![::stack::OwnsLevel $entry]} { continue }
        if {[lsearch -exact $kept [lindex $entry 1]] >= 0} { continue }
        catch { ::searchsets::ReleaseLevel $setId $base [lindex $entry 1] }
    }
    return $filter
}

# ---------------------------------------------------------------- editing --

# ::stack::LeafEndsElement stack leaf
#   Whether the leaf is where an element ends: the last member of a bracket, or a
#   step of its own. A level recorded anywhere else is that member's own filter,
#   not what the chain has produced up to that point, and nothing should present
#   it as the result of walking there.
proc ::stack::LeafEndsElement {stack leaf} {
    set seen 0
    foreach node $stack {
        set count [expr {[::stack::IsGroup $node] ?
            [::stack::Count [::stack::Members $node]] : 1}]
        incr seen $count
        if {$leaf <= $seen} { return [expr {$leaf == $seen}] }
    }
    return 1
}

# ::stack::FirstDifferingLeaf old new
#   The 1-based evaluation position of the first step two chains place
#   differently, comparing each step with its join and its grouping; one past the
#   shorter chain when every shared position holds the same step.
proc ::stack::FirstDifferingLeaf {old new} {
    return [lindex [::stack::SignatureDiff $old $new] 0]
}

# ::stack::NeutraliseLevels levels first total
#   The levels list for a chain whose order changed without a replay: the entries
#   before `first` and the final entry at `total` still hold for the new chain,
#   while every entry between them was an intermediate result of the old order and
#   is wrong for the chain now stored. Each is replaced by a marker that names no
#   filter (::stack::LevelFilter answers ""), so a later resume replays the chain
#   from its first step instead of trusting it.
proc ::stack::NeutraliseLevels {levels first total} {
    set out $levels
    for {set i $first} {$i < $total} {incr i} {
        if {$i < [llength $out]} { lset out $i [list none] }
    }
    return $out
}

# ::stack::ReplayStart setId newStack
#   What an edit costs: 0 when nothing must run, the evaluation position of
#   the first step that must run again, or one past the end when only steps at
#   the tip were dropped (free while the level under them can be read: one a
#   replay-free reorder marked {none} sends the replay back to step 1).
proc ::stack::ReplayStart {setId newStack} {
    set oldStack [::searchsets::Stack $setId]
    set newTotal [::stack::Count $newStack]
    set oldTotal [::stack::Count $oldStack]
    if {$oldStack eq $newStack} { return 0 }
    # Dropping the tip is free: what is left of the chain is a level the set still
    # holds. That is true for any run of steps, not one, as long as the cut lands
    # where an element ends - a cut inside a bracket lands on a member's own
    # filter, which is not the result of the chain up to there.
    if {$newTotal > 0 && $newTotal < $oldTotal &&
        [::stack::LeafEndsElement $oldStack $newTotal] &&
        $newStack eq [::stack::Truncate $oldStack $newTotal]} {
        return [expr {$newTotal + 1}]
    }
    set first [::stack::ChangedLeaf $oldStack $newStack]
    if {$first == 0} { return 0 }
    if {$first < 1 || $first > $newTotal} { set first 1 }
    # A bracket is evaluated as one thing: changing a member changes what the
    # bracket hands back, so the replay starts at the first member of the bracket
    # that holds the change - the outermost one - and not at the changed step. A
    # replay that started inside would keep the bracket's cached left input and
    # join it with the part it did not re-run.
    set outer $first
    while {1} {
        lassign [::stack::LeafOwner $newStack $outer] oi ofirst
        if {$ofirst eq "" || $ofirst >= $outer} { break }
        set outer $ofirst
    }
    return $outer
}

# ::stack::ApplyEdits setId newStack ?start? ?store?
#   Makes the edit the dialog drew. The steps before the first changed one are
#   not searched again; the changed step and everything after it are replayed
#   in every database. A dropped tip is not searched at all, and a reorder or
#   regrouping that computes the same result stores the new chain without
#   searching anything. `start` overrides where the replay begins (what taking
#   the last step off needs). Returns the evaluation position the replay started
#   at, 0 when nothing ran.
proc ::stack::ApplyEdits {setId newStack {startArg ""} {store 1}} {
    # A replay yields to the Tk event loop (progress bar, message boxes), so a
    # second edit started from a binding would reset the state under the first.
    # One runs at a time, and the second is told so rather than being dropped as
    # though nothing had changed.
    if {[info exists ::stack::st(active)]} {
        error "a replay is already running" "" {SCID REPLAY BUSY}
    }
    set ::stack::st(active) 1
    try {
        return [::stack::ApplyEdits_ $setId $newStack $startArg $store]
    } finally {
        unset -nocomplain ::stack::st(active)
    }
}

proc ::stack::ApplyEdits_ {setId newStack {startArg ""} {store 1}} {
    if {$startArg eq ""} {
        set start [::stack::ReplayStart $setId $newStack]
    } else {
        set start $startArg
    }
    if {[::searchsets::Get $setId] eq ""} { return 0 }
    # A reorder that evaluates the same runs nothing, but the order the reader
    # dragged is still stored: the chain changes and no search runs.
    set reorder 0
    if {$start == 0} {
        if {$startArg eq "" && $store &&
            [::searchsets::Stack $setId] ne $newStack &&
            [::stack::SameResult [::searchsets::Stack $setId] $newStack]} {
            set reorder 1
        } else {
            return 0
        }
    }

    # A walk stops on the step it names, and the level that step left is its
    # result only when the step ends an element. Inside a bracket the level a
    # member left is that member alone, not the bracket joined with what came
    # before it - so a cut inside a bracket re-runs that bracket, from its first
    # member, rather than reading the member's checkpoint as the result.
    set newTotal [::stack::Count $newStack]
    if {$start > $newTotal && $startArg ne ""} {
        # Only a walk names a start past the chain's end: a dropped tip returns
        # newTotal + 1 with no start given, and re-running the new tip for it would
        # search every database for a result that is already there.
        set seen 0
        foreach node [::searchsets::Stack $setId] {
            set n [expr {[::stack::IsGroup $node] ?
                [::stack::Count [::stack::Members $node]] : 1}]
            if {$seen + $n > $newTotal} {
                set start [expr {$seen + 1}]
                break
            }
            incr seen $n
        }
    }
    set bases [::searchsets::Bases $setId]
    set newTotal [::stack::Count $newStack]
    if {$reorder} {
        set firstLeaf [::stack::FirstDifferingLeaf \
            [::searchsets::Stack $setId] $newStack]
    }
    # What the set holds now, for every database: the edit is worked out beside
    # it and only written when the whole set has been brought to it.
    set oldLevels [dict create]
    foreach base $bases { dict set oldLevels $base [::searchsets::Levels $setId $base] }

    set newSources {}
    set newLevels [dict create]
    set w ""
    set replayed [expr {$start > 0 && $start <= $newTotal}]
    # What the replay actually ran from: a reorder whose final level is gone
    # replays from step 1, and a seed that cannot be read sends Eval back to
    # step 1, so the edit did not start where `start` says.
    set started [expr {$replayed ? $start : 0}]
    if {$replayed} {
        progressWindow scidCommunity [::tr StackReplaying] [::tr Stop]
        set w .progressWin
        set ::search::barWidget_($w) $w.f.c
        set ::search::barWidth_($w) 401
    }
    try {
        foreach base $bases {
            if {$replayed} {
                if {[winfo exists $w.f.t]} {
                    catch {
                        $w.f.t configure -text [format [::tr StackReplayingBase] \
                            [::file::BaseName $base]]
                    }
                }
                # Eval writes nothing: it hands back the result and the levels
                # it made, and the set keeps what it had until all of them are
                # in hand.
                lassign [::stack::Eval $setId $base $start $w $newStack] \
                    filter levels began
                if {$began < $started} { set started $began }
                dict set newLevels $base $levels
            } else {
                set levels [dict get $oldLevels $base]
                if {$reorder} {
                    set levels [::stack::NeutraliseLevels $levels $firstLeaf \
                        $newTotal]
                }
                set filter ""
                if {$newTotal > 0} {
                    set filter [::stack::DetachLevel $base \
                        [lindex $levels $newTotal]]
                } else {
                    # The chain is empty: the result is the whole database
                    # again, not the level the last step left behind.
                    set filter [sc_filter new $base]
                    sc_filter reset $base $filter full
                }
                if {$filter eq ""} {
                    # The level is gone (its set closed): the chain is replayed.
                    # This database's own levels, before the replay replaced them.
                    set keptLevels $levels
                    set started 1
                    progressWindow scidCommunity [::tr StackReplaying] [::tr Stop]
                    set w .progressWin
                    set ::search::barWidget_($w) $w.f.c
                    set ::search::barWidth_($w) 401
                    lassign [::stack::Eval $setId $base 1 $w $newStack] \
                        filter levels
                    closeProgressWindow
                    if {!$store} {
                        # A walk keeps the checkpoints past its cursor - they are
                        # what an edit beyond the cursor seeds from - and the replay
                        # only hands back the ones it ran.
                        set levels [concat $levels \
                            [lrange $keptLevels [llength $levels] end]]
                    }
                    catch { unset ::search::barWidget_($w) }
                    catch { unset ::search::barWidth_($w) }
                } elseif {$store} {
                    # A set with no steps keeps no results: every level was the
                    # result of a step that is no longer in the chain. Level 0 is
                    # the slot the ground sits in, and it keeps the marker an empty
                    # chain evaluates to - the whole database. Dropping it would put
                    # the step added next at index 0, and every level after it one
                    # place out.
                    if {$newTotal > 0} {
                        set levels [lrange $levels 0 $newTotal]
                    } else {
                        set levels {{db dbfilter}}
                    }
                } else {
                    # A walk keeps the checkpoints past its cursor: they are what a
                    # later edit beyond the cursor seeds from, and dropping them
                    # would make that edit replay the chain again.
                }
                dict set newLevels $base $levels
            }
            lappend newSources [list $base $filter]
        }
    } on error {msg opts} {
        # A stopped or failed walk changes nothing. What it made is released and
        # the set keeps its chain, its levels and its sources, so the view still
        # says what it said before the reader asked for the change.
        foreach src $newSources {
            catch { sc_filter release [lindex $src 0] [lindex $src 1] }
        }
        # Every level this edit made goes, whichever position it was made at: Eval
        # moves a start inside a bracket back to the bracket's first member, and a
        # database whose levels had gone was replayed from the first step. What the
        # set already held is kept.
        foreach base [dict keys $newLevels] {
            set held {}
            foreach entry [dict get $oldLevels $base] {
                if {[::stack::OwnsLevel $entry]} { lappend held [lindex $entry 1] }
            }
            foreach entry [dict get $newLevels $base] {
                if {[::stack::OwnsLevel $entry] &&
                        [lsearch -exact $held [lindex $entry 1]] < 0} {
                    catch { sc_filter release $base [lindex $entry 1] }
                }
            }
        }
        if {$w ne ""} {
            catch { unset ::search::barWidget_($w) }
            catch { unset ::search::barWidth_($w) }
            closeProgressWindow
        }
        return -options $opts $msg
    }
    if {$w ne ""} {
        catch { unset ::search::barWidget_($w) }
        catch { unset ::search::barWidth_($w) }
        closeProgressWindow
    }
    # One publish, in this order: the chain the view carries, then each
    # database's levels, then the sources the view shows. Nothing above this
    # line may leave a half-applied edit behind.
    if {$store} {
        ::searchsets::SetStack $setId $newStack
        ::searchsets::SetCursor $setId ""
    }
    foreach base $bases {
        set kept {}
        foreach entry [dict get $newLevels $base] {
            if {[::stack::OwnsLevel $entry]} { lappend kept [lindex $entry 1] }
        }
        ::searchsets::SetLevels $setId $base [dict get $newLevels $base]
        # Every level the new list does not keep goes, level 0 included: emptying
        # the chain drops the recorded ground with it, and a filter nothing names
        # any more is released rather than left until the database closes. Released
        # after the new levels are in place, so a set that borrowed one of them is
        # given its own copy instead of an entry naming a freed filter.
        foreach entry [dict get $oldLevels $base] {
            if {![::stack::OwnsLevel $entry]} { continue }
            if {[lsearch -exact $kept [lindex $entry 1]] >= 0} { continue }
            catch { ::searchsets::ReleaseLevel $setId $base [lindex $entry 1] }
        }
    }
    ::searchsets::SetSources $setId $newSources
    return $started
}

# ::stack::UnreadableBases setId level
#   The databases whose level `level` names no filter: a replay-free reorder
#   marked it {none}, or the set it was read from closed. An edit that seeds from
#   that level replays those databases from step 1. Only the name is looked up,
#   no filter is copied: the Edit stack dialog asks this on every preview redraw.
proc ::stack::UnreadableBases {setId level} {
    set out {}
    foreach base [::searchsets::Bases $setId] {
        set entry [lindex [::searchsets::Levels $setId $base] $level]
        if {[::stack::LevelFilter $base $entry] eq ""} { lappend out $base }
    }
    return $out
}

# ::stack::ReorderReplayBases setId newStack
#   The databases a replay-free reorder would still have to replay from step 1:
#   those whose final level names no readable filter (its filter was released
#   when the set it belonged to closed). The dialog asks this before promising
#   that nothing will run.
proc ::stack::ReorderReplayBases {setId newStack} {
    set out {}
    set total [::stack::Count $newStack]
    foreach base [::searchsets::Bases $setId] {
        set levels [::searchsets::Levels $setId $base]
        if {$total > 0} {
            set filter [::stack::DetachLevel $base [lindex $levels $total]]
        } else {
            set filter [sc_filter new $base]
            sc_filter reset $base $filter full
        }
        if {$filter eq ""} {
            lappend out $base
        } else {
            catch { sc_filter release $base $filter }
        }
    }
    return $out
}
