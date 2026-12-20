# Run with ./scidCommunity tests/tcl/search_stack.tcl
#   or xvfb-run -a ./scidCommunity tests/tcl/search_stack.tcl
#
# search_stack.tcl -- the stack a set's view shows: what an edit re-runs.
#
# The databases are real and so are the searches: every count below is a filter
# the backend produced, and the number of searches a change ran is counted at
# the seam the replay uses (::search::search_one_). A check that says a change
# was free does not take the code's word for it - it counts.
set root [file normalize [file join [file dirname [info script]] .. ..]]
source [file join $root tcl start.tcl]
set ::autoLoadBases {}

set ::checks 0
proc check {label got expected} {
    incr ::checks
    if {$got ne $expected} { error "$label: expected '$expected', got '$got'" }
    puts "  ok   $label"
}
proc checkTrue {label cond {detail ""}} {
    incr ::checks
    if {!$cond} {
        if {$detail eq {}} { error $label }
        error "$label -- $detail"
    }
    puts "  ok   $label"
}

# A search is counted, not assumed. The wrapper records the operation of every
# pass so a check can say WHICH step re-ran.
rename ::search::search_one_ ::search::search_one_real
set ::searches {}
proc ::search::search_one_ {args} {
    lappend ::searches [lindex $args 4]
    return [::search::search_one_real {*}$args]
}
proc resetSearches {} { set ::searches {} }
proc searchedSteps {} { return $::searches }

# ------------------------------------------------------------------ fixture --
set fixtures [file normalize [file join [pwd] "stack-fixture-[pid]"]]
file mkdir $fixtures
rename exit _exit_
proc exit {{code 0}} {
    global fixtures
    catch { file delete -force $fixtures }
    _exit_ $code
}

set pgn [file join $fixtures games.pgn]
set fh [open $pgn w]
set n 0
foreach moves {
    {1. e4 e5 2. Nf3 Nc6}
    {1. d4 d5 2. c4 e6}
    {1. e4 e5 2. Bc4 Nf6}
    {1. d4 d5 2. c4 c6}
    {1. e4 e5 2. Nc3 Nf6}
} {
    incr n
    puts $fh "\[Event \"Stack $n\"\]\n\[Site \"Nowhere\"\]\n\[Date \"2024.01.0$n\"\]\n\[Round \"$n\"\]"
    puts $fh "\[White \"W$n\"\]\n\[Black \"B$n\"\]\n\[Result \"1-0\"\]\n"
    puts $fh "$moves 1-0\n"
}
close $fh

set db [sc_base create MEMORY stack_games]
sc_base switch $db
sc_base import $db $pgn
check "the database holds the five games" [sc_base numGames $db] 5
sc_filter reset $db dbfilter full

# The steps, as a search window records them: {kind options hack invert native}.
set SA [list moves {e4} wb 0]
set SB [list moves {Bc4} wb 0]
set SC [list moves {d4} wb 0]
set SD [list moves {Nf6} wb 0]

proc stepNode {op options {inverted 0}} {
    # A step is {filter-op options hack invert native}; the element's operator
    # and its ¬ are its own, and the replay takes the operator from them.
    return [::stack::Step $op [list $op $options {} $inverted 0] $inverted]
}

# A set whose chain is `nodes`, replayed from the content. This is the path a
# view takes when its stack is edited.
proc makeSet {db nodes} {
    set f [sc_filter new $db]
    sc_filter copy $db $f dbfilter
    set id [::searchsets::Create [list [list $db $f]]]
    ::searchsets::SetStack $id $nodes
    ::stack::ApplyEdits $id $nodes 1
    return $id
}
proc countOf {id} { return [::searchsets::Games $id] }
proc stackOf {id} { return [::searchsets::Stack $id] }

# ------------------------------------------------------------------- basics --
puts "\n== a chain is drawn with its operators and evaluated left to right =="
set s1 [makeSet $db [list [stepNode "" $SA] [stepNode and $SB]]]
check "A and B is the one game they share" [countOf $s1] 1
set s2 [makeSet $db [list [stepNode "" $SA] [stepNode or $SB]]]
check "A or B is A, B being inside it" [countOf $s2] 3
::searchsets::Close $s1
::searchsets::Close $s2

puts "\n== removing the tip is free =="
# A AND B, then remove B: the level under B is the filter A left, still held.
set s3 [makeSet $db [list [stepNode "" $SA] [stepNode and $SB]]]
resetSearches
::stack::ApplyEdits $s3 [list [stepNode "" $SA]]
check "the tip is gone and A is the result" [countOf $s3] 3
check "no search ran to drop it" [llength [searchedSteps]] 0
::searchsets::Close $s3

puts "\n== removing a middle step re-runs what follows it =="
# e4 AND d4 AND e4: the middle step empties the result, so dropping it has to
# bring A back. With it left in, the chain holds nothing.
set s4 [makeSet $db [list [stepNode "" $SA] [stepNode and $SC] [stepNode and $SA]]]
check "the whole chain holds nothing" [countOf $s4] 0
resetSearches
::stack::ApplyEdits $s4 [list [stepNode "" $SA] [stepNode and $SA]]
check "A and A is A, so the answer is A's three games" [countOf $s4] 3
check "exactly one search ran" [llength [searchedSteps]] 1
check "and it was the step that followed, which is e4" \
    [lindex [searchedSteps] 0] "moves e4 wb 0"
::searchsets::Close $s4

puts "\n== flipping an operator re-runs from that step =="
set s5 [makeSet $db [list [stepNode "" $SA] [stepNode and $SB]]]
check "A and B holds one game" [countOf $s5] 1
resetSearches
set flipped [list [stepNode "" $SA] [stepNode or $SB]]
::stack::ApplyEdits $s5 $flipped
check "A or B holds A's three games" [countOf $s5] 3
check "only the flipped step ran" [llength [searchedSteps]] 1

puts "\n== a group is brackets, and grouping changes the meaning =="
# A AND (B OR C) is not (A AND B) OR C: the group is evaluated as a unit.
set plain [list [stepNode "" $SA] [stepNode and $SB] [stepNode or $SC]]
set s6 [makeSet $db $plain]
check "the flat chain is (A and B) or C" [countOf $s6] 3
set grouped [list [stepNode "" $SA] [::stack::Group [list [stepNode and $SB] [stepNode or $SC]]]]
checkTrue "the grouping is accepted" \
    [expr {[lindex [::stack::GroupAt $plain {1 2}] 1] == 1}]
set made [lindex [::stack::GroupAt $plain {1 2}] 0]
check "the grouped stack is what was drawn" $made $grouped
resetSearches
::stack::ApplyEdits $s6 $grouped
check "A and (B or C) is A's game that B or C covers" [countOf $s6] 1
check "the replay started at B, inside the group" [llength [searchedSteps]] 2
check "the expression shows the bracket" \
    [expr {[string first "(" [::stack::Expr $grouped]] >= 0}] 1
checkTrue "and it is a different expression from the flat one" \
    [expr {[::stack::Expr $grouped] ne [::stack::Expr $plain]}]

puts "\n== steps that are apart are brought together to be grouped =="
# Grouping is about what belongs with what: a reader who picks the first and the
# third of three steps has said which two, and the middle one steps aside rather
# than the dialog refusing.
set apart [::stack::GroupAt $plain {0 2}]
check "two steps with one between them can be grouped" [lindex $apart 1] 1
set together [lindex $apart 0]
check "the chain is the two of them and the one that stepped aside" \
    [llength $together] 2
check "the group holds two steps" \
    [llength [::stack::Members [lindex $together 0]]] 2
check "the group is where the first of them was" \
    [::stack::IsGroup [lindex $together 0]] 1
check "it holds them in the order they were in" \
    [::stack::Members [lindex $together 0]] [list [stepNode "" $SA] [stepNode or $SC]]
check "and the step that was between them follows the group" \
    [::stack::IsStep [lindex $together 1]] 1
check "the group has a path in the chain" [lindex $apart 2] {0}

puts "\n== a replay that starts inside a group matches a full one =="
# The group is evaluated as a unit, so a member that changes re-runs the whole
# bracket from its first member - not from the level the step above it left,
# which is a level inside the bracket.
set gchain [list [::stack::Group [list [stepNode "" $SA] [stepNode and $SC]]]]
set gs [makeSet $db $gchain]
check "the grouped chain holds what A and C hold in common" [countOf $gs] 0
set gflip [list [::stack::Group [list [stepNode "" $SA] [stepNode or $SC]]]]
set gstart [::stack::ReplayStart $gs $gflip]
check "the replay of a member starts at the bracket's first member" $gstart 1
::stack::ApplyEdits $gs $gflip
set gfull [makeSet $db $gflip]
check "the replay from inside the group matches a replay of the whole chain" \
    [countOf $gs] [countOf $gfull]
check "and it is not the result the chain had before the flip" \
    [expr {[countOf $gs] != 0}] 1
::searchsets::Close $gfull

puts "\n== a step moves into a group above it =="
# Dragging a step that is above a bracket into that bracket: the target path was
# counted before the step came out, so it names the bracket only if the removal
# is taken into account.
set toGroup [list [stepNode "" $SA] [stepNode and $SB] \
    [::stack::Group [list [stepNode or $SC] [stepNode and $SD]]]]
set into [::stack::Move $toGroup {0} {2} 1]
check "no step is lost moving into a group" \
    [::stack::Count $into] [::stack::Count $toGroup]
check "the step is inside the group" \
    [expr {[llength [::stack::Members [lindex $into [expr {[llength $into] - 1}]]]] == 3}] 1

puts "\n== a move finds its target wherever the node came from =="
# The three shapes a path can need shifting for, and the one it must not.
set A2 [stepNode "" $SA]
set B2 [stepNode and $SB]
set C2 [stepNode or $SC]
set flat3 [list $A2 $B2 [::stack::Group [list $C2 [stepNode and $SD]]]]
check "a sibling above the target shifts it" \
    [expr {[llength [::stack::Members [lindex [::stack::Move $flat3 {0} {2} 1] 1]]] == 3}] 1
# Out of a bracket: the bracket is still there, so nothing above it moved.
set nested [list $A2 [::stack::Group [list $B2 $C2]] [::stack::Group [list [stepNode "" $SD]]]]
set outOf [::stack::Move $nested {1 0} {2} 0]
check "a node leaving a bracket that stays does not shift the target" \
    [::stack::Count $outOf] [::stack::Count $nested]
check "and the node arrives in the bracket it was dropped on" \
    [lindex [::stack::Members [lindex $outOf 2]] 0] $B2
# Out of a bracket that was only holding it: the bracket goes, so the target moves.
set lonely [list $A2 [::stack::Group [list $B2]] [::stack::Group [list [stepNode "" $SD]]]]
set gone [::stack::Move $lonely {1 0} {2} 0]
check "a bracket that goes takes its place with it" [llength $gone] 2
check "and the node arrives in the bracket that is left" \
    [lindex [::stack::Members [lindex $gone 1]] 0] $B2

puts "\n== a step after a group resumes from what the group left =="
# The level a step after a bracket resumes from is the bracket combined with
# what came before it, not the value its last member had inside the bracket.
set after [list [::stack::Group [list [stepNode "" $SA] [stepNode and $SC]]] \
    [stepNode and $SB]]
set as [makeSet $db $after]
set a2 [lindex $after 1]
set changed [list [lindex $after 0] [::stack::WithOp $a2 "or"]]
set startA [::stack::ReplayStart $as $changed]
check "the change is at the step after the group" $startA 3
::stack::ApplyEdits $as $changed
set afull [makeSet $db $changed]
check "and the replay matches a replay of the whole chain" \
    [countOf $as] [countOf $afull]
::searchsets::Close $afull

puts "\n== an equal-order swap of steps joined the same way is free =="
# Evaluation is left-associative; steps of a list joined with the same
# commutative operator can be reordered without changing the result, so the
# replay starts nowhere.
set orPair [makeSet $db [list [stepNode "" $SA] [stepNode or $SB] [stepNode or $SC]]]
set orBefore [countOf $orPair]
set orLevelsBefore [::searchsets::Levels $orPair $db]
set orSwapped [::stack::Move [stackOf $orPair] {2} {} 1]
check "reordering two OR steps is no change" [::stack::ReplayStart $orPair $orSwapped] 0
check "and ChangedLeaf agrees" [::stack::ChangedLeaf [stackOf $orPair] $orSwapped] 0
resetSearches
set orStart [::stack::ApplyEdits $orPair $orSwapped]
check "an Apply of it starts no replay" $orStart 0
check "and runs no search" [llength [searchedSteps]] 0
# The replay is suppressed, not the edit: the chain the reader dragged is what
# the set holds afterwards.
check "the applied chain is the swapped order" [stackOf $orPair] $orSwapped
check "and the result did not move" [countOf $orPair] $orBefore
# e4 is in the same place in both orders, so level 0 (the ground) and level 1
# stay; e4 OR d4 is not the level the old order had at position 2, and the final
# result is the same in both orders.
set orLevels [::searchsets::Levels $orPair $db]
check "the levels list keeps its length" [llength $orLevels] [llength $orLevelsBefore]
check "the ground and the level before the change stay" \
    [lrange $orLevels 0 1] [lrange $orLevelsBefore 0 1]
check "the swapped intermediate level is an unusable marker" \
    [::stack::LevelFilter $db [lindex $orLevels 2]] ""
check "and the final level is the one that was there" \
    [lindex $orLevels 3] [lindex $orLevelsBefore 3]
check "the swapped row has no readable count" [::merged::StepCount $orPair 2] ""
check "and the final row keeps the set's count" [::merged::StepCount $orPair 3] $orBefore
# A step appended after the swapped block resumes from the final level.
set orAppended [concat $orSwapped [list [stepNode or $SD]]]
resetSearches
::stack::ApplyEdits $orPair $orAppended
check "an appended step runs only itself" [llength [searchedSteps]] 1
check "and it is the step that was added" [lindex [searchedSteps] 0] \
    "moves Nf6 wb 0"
set orFresh [makeSet $db $orAppended]
check "the result reads as a chain built that way" [countOf $orPair] [countOf $orFresh]
::searchsets::Close $orFresh
::searchsets::Close $orPair
# An edit that would seed from the neutralised level cannot trust it: the chain
# is replayed from its first step instead.
set orResume [makeSet $db [list [stepNode "" $SA] [stepNode or $SB] [stepNode or $SC]]]
set orResumeSwapped [::stack::Move [stackOf $orResume] {2} {} 1]
::stack::ApplyEdits $orResume $orResumeSwapped
set orEdited [lreplace $orResumeSwapped 2 2 \
    [::stack::WithOp [lindex $orResumeSwapped 2] "and"]]
resetSearches
::stack::ApplyEdits $orResume $orEdited
# The chain replayed from its first step: the marker named no filter to seed from.
check "an edit that seeds from the marker replays whole" \
    [llength [searchedSteps]] 3
set orResumeFresh [makeSet $db $orEdited]
check "and computes what a chain built that way does" \
    [countOf $orResume] [countOf $orResumeFresh]
::searchsets::Close $orResumeFresh
::searchsets::Close $orResume
# A final level that cannot be read is not stored as the result: that database
# is replayed from its first step instead.
set orGone [makeSet $db [list [stepNode "" $SA] [stepNode or $SB] [stepNode or $SC]]]
set orGoneSwapped [::stack::Move [stackOf $orGone] {2} {} 1]
set goneBefore [::searchsets::Levels $orGone $db]
::searchsets::SetLevels $orGone $db [lreplace $goneBefore 3 3 [list none]]
resetSearches
::stack::ApplyEdits $orGone $orGoneSwapped
check "a final level that cannot be read replays the chain" \
    [llength [searchedSteps]] 3
check "and the swapped order is stored" [stackOf $orGone] $orGoneSwapped
set orGoneFresh [makeSet $db $orGoneSwapped]
check "with the result a fresh chain gives" [countOf $orGone] [countOf $orGoneFresh]
set goneLevels [::searchsets::Levels $orGone $db]
set goneReadable 1
foreach entry [lrange $goneLevels 1 end] {
    if {[::stack::LevelFilter $db $entry] eq ""} { set goneReadable 0 }
}
check "and every level of the replay is readable" $goneReadable 1
::searchsets::Close $orGoneFresh
::searchsets::Close $orGone
# The same holds inside a bracket: its members are one list.
set orGroup [makeSet $db [list [stepNode "" $SA] [::stack::Group [list \
    [stepNode and $SB] [stepNode or $SC] [stepNode or $SD]]]]]
set orGroupSwapped [::stack::Move [stackOf $orGroup] {1 2} {1} 1]
check "a swap of two equal OR steps inside a group is no change" \
    [::stack::ReplayStart $orGroup $orGroupSwapped] 0
::searchsets::Close $orGroup
# AND members of one list are interchangeable the same way.
set andPair [makeSet $db [list [stepNode "" $SA] [stepNode and $SB] [stepNode and $SD]]]
set andSwapped [::stack::Move [stackOf $andPair] {2} {} 1]
check "reordering two AND steps is no change" [::stack::ReplayStart $andPair $andSwapped] 0
::searchsets::Close $andPair

puts "\n== a reorder that changes the evaluation is replayed =="
# Mixed joins: (A AND B) OR C is not (A AND C) OR B.
set mixed [makeSet $db [list [stepNode "" $SA] [stepNode and $SB] [stepNode or $SC]]]
set mixedSwapped [::stack::Move [stackOf $mixed] {2} {} 1]
check "swapping an AND step with an OR step replays from the first that differs" \
    [::stack::ReplayStart $mixed $mixedSwapped] 2
::searchsets::Close $mixed
# An inverted step is not interchangeable with an upright one, and moving it
# across a join that is not its own changes the result.
set invChain [makeSet $db [list [stepNode "" $SA] [stepNode and $SB 1] [stepNode or $SC]]]
set invSwapped [::stack::Move [stackOf $invChain] {2} {} 1]
check "a swap that moves an inverted step across a different join replays" \
    [expr {[::stack::ReplayStart $invChain $invSwapped] > 0}] 1
::searchsets::Close $invChain
# A removal is a subtraction in place: it never trades places for free.
set rmChain [makeSet $db [list [stepNode "" $SA] [::stack::RemoveStep [list [list $db 2]]] [stepNode or $SC]]]
set rmSwapped [::stack::Move [stackOf $rmChain] {2} {} 1]
check "a swap that moves a removal replays" \
    [expr {[::stack::ReplayStart $rmChain $rmSwapped] > 0}] 1
::searchsets::Close $rmChain
# Moving a step across a bracket changes the list it belongs to.
set across [makeSet $db [list [::stack::Group [list [stepNode "" $SA] [stepNode or $SB]]] [stepNode or $SC]]]
set acrossNew [list [stepNode or $SC] [::stack::Group [list [stepNode "" $SA] [stepNode or $SB]]]]
check "a swap across a bracket boundary replays" \
    [expr {[::stack::ReplayStart $across $acrossNew] > 0}] 1
::searchsets::Close $across
# The first member of a group is the group's join: swapping it for a step that
# joins differently changes the bracket's operator.
set joinGroup [makeSet $db [list [::stack::Group [list [stepNode or $SA] [stepNode and $SB]]]]]
set joinSwapped [::stack::Move [stackOf $joinGroup] {0 1} {0} 0]
check "a swap that turns a list head's join over replays" \
    [expr {[::stack::ReplayStart $joinGroup $joinSwapped] > 0}] 1
::searchsets::Close $joinGroup

puts "\n== re-run suppression compares what the final chains compute =="
# The question is whether the two chains mean the same thing, not whether they
# look like an adjacent swap: any reorder, regrouping or operator spelling that
# keeps the result stores the edit and runs nothing.
set eq [makeSet $db [list [stepNode "" $SA] [stepNode or $SB] [stepNode or $SC]]]
set eqSwap [::stack::Move [stackOf $eq] {2} {} 1]
check "swapping two OR steps is the same result" \
    [::stack::SameResult [stackOf $eq] $eqSwap] 1
resetSearches
check "so applying the swap starts no replay" [::stack::ApplyEdits $eq $eqSwap] 0
check "it stores the order the edit made" [stackOf $eq] $eqSwap
check "and runs no search" [llength [searchedSteps]] 0
::searchsets::Close $eq
# A AND B and B AND A: the operator rides with the step and the result does not
# move.
set eqAnd [makeSet $db [list [stepNode "" $SA] [stepNode and $SB]]]
set eqAndSwap [::stack::Move [stackOf $eqAnd] {1} {} 0]
check "swapping A AND B is the same result" \
    [::stack::SameResult [stackOf $eqAnd] $eqAndSwap] 1
resetSearches
check "so applying that swap starts no replay" [::stack::ApplyEdits $eqAnd $eqAndSwap] 0
check "and stores the swapped order" [stackOf $eqAnd] $eqAndSwap
check "with no search run" [llength [searchedSteps]] 0
check "and the one game they share still shows" [countOf $eqAnd] 1
::searchsets::Close $eqAnd
# An inverted step moved among joins of the same operator is the same result
# too: OR is commutative with a complement among its members.
set eqInv [makeSet $db [list [stepNode "" $SA] [stepNode or $SB 1] [stepNode or $SC]]]
set eqInvSwap [::stack::Move [stackOf $eqInv] {2} {} 1]
check "moving an inverted OR step is the same result" \
    [::stack::SameResult [stackOf $eqInv] $eqInvSwap] 1
check "and needs no replay" [::stack::ReplayStart $eqInv $eqInvSwap] 0
::searchsets::Close $eqInv
# Spelling out the implicit AND on the head's own operator changes nothing.
check "spelling out the head's implicit AND is the same result" \
    [::stack::SameResult [list [stepNode "" $SA] [stepNode and $SB]] \
        [list [::stack::WithOp [stepNode "" $SA] "and"] [stepNode and $SB]]] 1
# Regrouping equal-associative joins: A AND (B AND D) and A AND B AND D.
set assocGrp [list [stepNode "" $SA] \
    [::stack::Group [list [stepNode and $SB] [stepNode and $SD]]]]
set assocFlat [list [stepNode "" $SA] [stepNode and $SB] [stepNode and $SD]]
check "A AND (B AND D) and A AND B AND D are the same result" \
    [::stack::SameResult $assocGrp $assocFlat] 1
set eqAssoc [makeSet $db $assocGrp]
resetSearches
check "so flattening the AND bracket starts no replay" \
    [::stack::ApplyEdits $eqAssoc $assocFlat] 0
check "it keeps the flattened chain" [stackOf $eqAssoc] $assocFlat
check "runs no search" [llength [searchedSteps]] 0
check "and the result is unchanged" [countOf $eqAssoc] 1
::searchsets::Close $eqAssoc
set assocOrGrp [list [stepNode "" $SA] \
    [::stack::Group [list [stepNode or $SC] [stepNode or $SD]]]]
set assocOrFlat [list [stepNode "" $SA] [stepNode or $SC] [stepNode or $SD]]
check "A OR (C OR D) and A OR C OR D are the same result" \
    [::stack::SameResult $assocOrGrp $assocOrFlat] 1
# A swap of two equal OR steps inside a bracket is the same result too, and
# storing it runs nothing.
set eqGrp [makeSet $db [list [stepNode "" $SA] [::stack::Group [list \
    [stepNode or $SB] [stepNode or $SC]]]]]
set eqGrpSwap [::stack::Move [stackOf $eqGrp] {1 1} {1} 0]
check "swapping two equal OR steps inside a bracket is the same result" \
    [::stack::SameResult [stackOf $eqGrp] $eqGrpSwap] 1
resetSearches
check "so applying that bracket swap starts no replay" \
    [::stack::ApplyEdits $eqGrp $eqGrpSwap] 0
check "it keeps the swapped bracket" [stackOf $eqGrp] $eqGrpSwap
check "and runs no search" [llength [searchedSteps]] 0
::searchsets::Close $eqGrp
# Moving the last member of a trailing bracket out is the same result too, and
# the level the bracket's new last member left inside the old bracket was the
# bracket alone: it no longer is what the chain has up to that step.
set tailA [stepNode "" {moves {Bc4} wb 0}]
set tailB [stepNode and {moves {e4} wb 0}]
set tailC [stepNode and {moves {e5} wb 0}]
set tailD [stepNode and {moves {Nf6} wb 0}]
set tailGrp [makeSet $db [list $tailA \
    [::stack::Group [list $tailB $tailC $tailD]]]]
set tailOut [list $tailA \
    [::stack::Group [list $tailB $tailC]] $tailD]
set lvBefore [::searchsets::Levels $tailGrp $db]
check "inside the old bracket the third leaf's level counted the bracket alone" \
    [lindex $lvBefore 3 2] 3
check "moving the last member out of the bracket is the same result" \
    [::stack::SameResult [stackOf $tailGrp] $tailOut] 1
resetSearches
check "so applying it starts no replay" \
    [::stack::ApplyEdits $tailGrp $tailOut] 0
check "it runs no search" [llength [searchedSteps]] 0
set lvAfter [::searchsets::Levels $tailGrp $db]
check "the level the bracket's new last member left is neutralised" \
    [lindex $lvAfter 3] "none"
check "the result the set keeps is the one the chain computes" \
    [countOf $tailGrp] 1
::searchsets::Close $tailGrp
# A reorder whose final level is gone has nothing to keep: the database is
# replayed from step 1, and both the Edit path's return and the preview's
# helper say so.
set goneSet [makeSet $db [list [stepNode "" $SA] [stepNode or $SB] [stepNode or $SC]]]
set goneSwap [::stack::Move [stackOf $goneSet] {2} {} 1]
check "a reorder with its levels readable has no database to replay" \
    [::stack::ReorderReplayBases $goneSet $goneSwap] ""
set goneLv [::searchsets::Levels $goneSet $db]
lset goneLv 3 [list none]
::searchsets::SetLevels $goneSet $db $goneLv
check "a database whose final level is gone is named by the preview helper" \
    [llength [::stack::ReorderReplayBases $goneSet $goneSwap]] 1
resetSearches
check "so applying the swap replays from step 1 and returns that position" \
    [::stack::ApplyEdits $goneSet $goneSwap] 1
check "and the searches ran again" [expr {[llength [searchedSteps]] > 0}] 1
::searchsets::Close $goneSet
# Dropping the tip runs nothing when the level under it is readable, and the
# return says nothing ran. After a free reorder that level is {none}: the
# preview helper names the database for it, and the drop replays from step 1.
set tipSet [makeSet $db [list [stepNode "" $SA] [stepNode or $SB] [stepNode or $SC]]]
set tipCut [lrange [stackOf $tipSet] 0 1]
resetSearches
check "with every level readable no database is named" \
    [::stack::UnreadableBases $tipSet 2] ""
check "dropping a readable tip returns 0: nothing ran" \
    [::stack::ApplyEdits $tipSet $tipCut] 0
check "and no search ran for it" [llength [searchedSteps]] 0
::searchsets::Close $tipSet
set tipSet [makeSet $db [list [stepNode "" $SA] [stepNode or $SB] [stepNode or $SC]]]
::stack::ApplyEdits $tipSet [::stack::Move [stackOf $tipSet] {2} {} 1]
set tipCut [lrange [stackOf $tipSet] 0 1]
check "after a free reorder the level under the tip is gone" \
    [lindex [::searchsets::Levels $tipSet $db] 2] "none"
check "so the preview helper names the database for that level" \
    [llength [::stack::UnreadableBases $tipSet 2]] 1
resetSearches
check "and dropping the tip replays from step 1" \
    [::stack::ApplyEdits $tipSet $tipCut] 1
::searchsets::Close $tipSet
# A bracket at the head joined with AND is the same as the flat chain.
check "a head bracket joined with AND is the flat chain's result" \
    [::stack::SameResult [list [::stack::Group [list [stepNode "" $SA] \
        [stepNode and $SB]]]] [list [stepNode "" $SA] [stepNode and $SB]]] 1
# What is not the same result still replays: a different search, the head's join
# turned over, and the mixed bracket the owner tried.
check "a chain over different searches is not the same result" \
    [::stack::SameResult [list [stepNode "" $SA] [stepNode and $SB]] \
        [list [stepNode "" $SA] [stepNode and $SC]]] 0
check "turning the head's join over is not the same result" \
    [::stack::SameResult [list [stepNode "" $SA] [stepNode and $SB]] \
        [list [stepNode or $SA] [stepNode and $SB]]] 0
set mixedGrp [list [stepNode "" $SA] [::stack::Group [list \
    [stepNode and $SB] [stepNode or $SC]]]]
set mixedGrpSwap [::stack::Move $mixedGrp {1 1} {1} 0]
check "swapping the members of a mixed bracket changes the result" \
    [::stack::SameResult $mixedGrp $mixedGrpSwap] 0
# Past the atom cap the test does not guess: it falls back to replay.
set nearChain {}
for {set i 1} {$i <= 13} {incr i} {
    lappend nearChain [stepNode [expr {$i == 1 ? "" : "or"}] \
        [list moves [list "n$i"] wb 0]]
}
set nearSwap [::stack::Move $nearChain {12} {} 11]
check "a chain at the atom cap is still compared exactly" \
    [::stack::SameResult $nearChain $nearSwap] 1
set capChain {}
for {set i 1} {$i <= 15} {incr i} {
    lappend capChain [stepNode [expr {$i == 1 ? "" : "or"}] \
        [list moves [list "m$i"] wb 0]]
}
set capSwap [::stack::Move $capChain {14} {} 13]
check "a chain past the atom cap is not declared equivalent" \
    [::stack::SameResult $capChain $capSwap] 0
set capF [sc_filter new $db]
set capSet [::searchsets::Create [list [list $db $capF]]]
::searchsets::SetStack $capSet $capChain
check "so it falls back to replaying from the first differing leaf" \
    [::stack::ReplayStart $capSet $capSwap] 14
::searchsets::Close $capSet

puts "\n== RESET is a directive, and the chain never stores it =="
# RESET says the chain starts here. The first member carries AND whether or not
# one was written, and the first member's operator is not shown, so the row that
# said RESET is not kept: a chain that holds one is a chain built by a caller that
# did not normalize it.
set resetChain [list [stepNode reset $SA] [stepNode and $SB] [stepNode or $SC]]
check "the first step keeps the AND it was given" \
    [::stack::Op [lindex [::stack::Normalize $resetChain] 0]] "and"
check "and no step in the chain carries RESET" \
    [lsearch -exact [lmap node [::stack::Normalize $resetChain] {::stack::Op $node}] reset] -1
check "the first step joins with AND anyway" \
    [::stack::JoinOp [lindex [::stack::Normalize $resetChain] 0]] "and"
set movedDown [::stack::Normalize [::stack::Move $resetChain {0} {} 1]]
check "a step moved off the top joins with AND" \
    [::stack::Op [lindex $movedDown 1]] "and"
check "and the step that is first now starts the chain" \
    [lindex [lindex $movedDown 0] 2 1] $SB
check "with the step that was first behind it" \
    [lindex [lindex $movedDown 1] 2 1] $SA
check "and that step keeps the AND it was given" \
    [::stack::Op [lindex $movedDown 1]] "and"
check "no step in the chain carries RESET once the first one does not" \
    [lsearch -exact [lmap node $movedDown {::stack::Op $node}] reset] -1
# A group's join operator is its first step's, and that is AND or OR, never RESET.
set withReset [::stack::Normalize [list [stepNode "" $SA] \
    [::stack::Group [list [stepNode reset $SB] [stepNode or $SC]]]]]
check "a group led by a reset step joins with AND" \
    [::stack::JoinOp [lindex $withReset 1]] "and"
check "and the bracket joins with AND, not RESET" \
    [lsearch -exact [lmap node [::stack::Members [lindex $withReset 1]] \
        {::stack::JoinOp $node}] reset] -1
# Ungrouping puts a bracket's steps back among their neighbours: the one that
# was the bracket's base is not the chain's base any more.
set ungrouped [lindex [::stack::UngroupAt $withReset {1}] 0]
check "no step joins with RESET after ungrouping either" \
    [lsearch -exact [lmap node $ungrouped {::stack::JoinOp $node}] reset] -1
check "and the chain still holds every step" \
    [::stack::Count $ungrouped] 3

puts "\n== a step moves inside its group without the group going =="
# The group is what keeps a chain a chain: moving a step within it must leave the
# brackets where they are, and must not take the step out with them.
set innerMembers [::stack::Members [lindex $grouped 1]]
set inner [::stack::Move $grouped {1 0} {1} 1]
check "the group is still a group" \
    [expr {[::stack::IsGroup [lindex $inner 1]]}] 1
check "no step was lost" [::stack::Count $inner] [::stack::Count $grouped]
check "the step that was second is now first in the group" \
    [lindex [::stack::Members [lindex $inner 1]] 0] [lindex $innerMembers 1]
set inner2 [::stack::Move $grouped {1 1} {1} 0]
check "moving the other one up keeps the group too" \
    [expr {[::stack::IsGroup [lindex $inner2 1]] && \
        [::stack::Count $inner2] == [::stack::Count $grouped]}] 1
check "and it is the step that was second" \
    [lindex [::stack::Members [lindex $inner2 1]] 0] [lindex $innerMembers 1]
# A step can leave a group of two as well: what is left is one step, and a
# group of one is that step.
set out [::stack::Move $grouped {1 0} {} 0]
check "a step can leave its group for the top of the chain" \
    [::stack::Count $out] [::stack::Count $grouped]
# B went to the top, so A is [lindex $out 1] and the bracket that lost its
# member is the element after it.
check "the bracket that is left holds one step, so it is that step" \
    [expr {![::stack::IsGroup [lindex $out 2]]}] 1
check "and it is the step that was in it" \
    [lindex $out 2] [lindex $innerMembers 1]

puts "\n== ungrouping flattens, and the expression says so before Apply =="
set flattened [lindex [::stack::UngroupAt $grouped {1}] 0]
check "the flattened stack is the chain without brackets" $flattened $plain
check "the flattened expression is the flat one" [::stack::Expr $flattened] [::stack::Expr $plain]
resetSearches
::stack::ApplyEdits $s6 $flattened
check "flattening brings the third game back" [countOf $s6] 3
check "re-running the flattened chain ran B and C" [llength [searchedSteps]] 2
::searchsets::Close $s6

puts "\n== the operator in front of a step is the one the chain applies =="
# Every step is joined with what the chain has so far by the operator in front of
# it, the first step included - where "what the chain has" is the databases. An OR
# there adds the whole set to that search, so the view holds every game: the reader
# set it, the view says so, and nothing second-guesses them.
set s7 [makeSet $db [list [stepNode or $SB]]]
check "an OR in front of the first step adds the set, so everything shows" \
    [countOf $s7] 5
check "and the row carries the OR" [::stack::Op [lindex [stackOf $s7] 0]] or
set two [list [stepNode or $SB] [stepNode and $SA]]
::stack::ApplyEdits $s7 $two
# Nothing is filtered out by the first step: what follows it is the chain.
check "the step after it is what tells the result" [countOf $s7] 3
set andSet [makeSet $db [list [stepNode "" $SB] [stepNode and $SA]]]
check "an AND in front of the same step leaves the one game they share" \
    [countOf $andSet] 1
::searchsets::Close $andSet
set moved [::stack::Move $two {0} {} 1]
check "moving the OR down keeps it" [::stack::Op [lindex $moved 1]] or
set backUp [::stack::Move $moved {1} {} 0]
::stack::ApplyEdits $s7 $backUp
check "moved back to the top it adds the set again" [countOf $s7] 3
::searchsets::Close $s7

puts "\n== a step's own invert rides with it =="
set s8 [makeSet $db [list [stepNode "" $SA] [stepNode and $SB]]]
check "A and B is one game" [countOf $s8] 1
set inverted [list [stepNode "" $SA] [stepNode and $SB 1]]
resetSearches
::stack::ApplyEdits $s8 $inverted
check "A and not B is A's games that are not B" [countOf $s8] 2
check "the inverted step is what ran" [llength [searchedSteps]] 1
set chipText ""
set chipMark ""
set firstMark ""
foreach token [::merged::StripTokens $s8] {
    if {[lindex $token 0] ne "step"} { continue }
    if {[lindex $token 3] eq {1}} {
        set chipText [lindex $token 1]
        set chipMark [lindex $token 6]
    } elseif {[lindex $token 3] eq {0}} {
        set firstMark [lindex $token 6]
    }
}
check "the chip's mark says the step is inverted" $chipMark "inv"
check "and the chip's own text carries no sign" $chipText \
    [::stack::Label [::stack::StepOf [lindex $inverted 1]]]
check "the step that is not inverted carries the faint mark" $firstMark "not"
::searchsets::Close $s8

puts "\n== Negate turns the whole chain over, and twice gives it back =="
# ¬(A ∧ B) = ¬A ∨ ¬B: the joins swap as well as the inverts, or what comes out
# is "matches neither", which is not the complement.
set s9 [makeSet $db [list [stepNode "" $SA] [stepNode and $SB]]]
check "A and B holds the one game they share" [countOf $s9] 1
set plainChain [stackOf $s9]
set negated [::stack::Negate $plainChain]
check "the negated chain inverts both steps" \
    [lmap node $negated {::stack::Inverted $node}] {1 1}
check "and swaps their join" [::stack::Op [lindex $negated 1]] or
# The preview spells inversion in words and hoists it: the complement of a
# chain reads as the complement of the chain, not as sign per step.
check "a single inverted step reads 'not' in front of it" \
    [::stack::Expr $inverted] "Moves: e4 AND not Moves: Bc4"
check "and the negated chain reads as the complement of the chain" \
    [::stack::Expr $negated] "not (Moves: e4 AND Moves: Bc4)"
check "the preview carries no sign at all" \
    [expr {[string first "\u00ac" [::stack::Expr $negated]] < 0}] 1
::stack::ApplyEdits $s9 $negated
check "the negation holds the four games outside A and B" [countOf $s9] 4
check "the whole database less the one game they share" [expr {[countOf $s9] == 5 - 1}] 1
# The involution: the same call on the negated chain gives the chain back.
check "Negate twice restores the chain exactly" [::stack::Negate $negated] $plainChain
::stack::ApplyEdits $s9 [::stack::Negate $negated]
check "and the games come back with it" [countOf $s9] 1
# Inside a bracket too: the bracket's join is its first member's operator.
set br [list [stepNode "" $SA] \
    [::stack::Group [list [stepNode and $SB] [stepNode or $SC]]]]
set brNeg [::stack::Negate $br]
lassign $brNeg head grp
check "the step ahead of the bracket is inverted" [::stack::Inverted $head] 1
check "and keeps the operator it has at the head" [::stack::Op $head] ""
check "the bracket's own join is swapped" \
    [::stack::Op [lindex [::stack::Members $grp] 0]] or
check "so is the join inside it" [::stack::Op [lindex [::stack::Members $grp] 1]] and
check "and every step in it is inverted" \
    [lmap node [::stack::Members $grp] {::stack::Inverted $node}] {1 1}
check "Negate twice restores a bracketed chain" [::stack::Negate $brNeg] $br
# The bracket's complement reads as one "not" over the bracket, not as a sign
# on each of its steps: the hoisted form says the same thing and is the one a
# reader can check against the chain.
check "the negated bracket reads as the complement of the bracket" \
    [::stack::Expr $brNeg] \
    "not (Moves: e4 AND (Moves: Bc4 OR Moves: d4))"
::searchsets::Close $s9

# A step below the head that still carries RESET (or no operator) from where it
# started joins with AND, so negating the chain must make that join OR.
set rn [::stack::Negate [list [stepNode "" $SA] [stepNode reset $SC]]]
check "a stored RESET below the head is negated as the AND it joins with" \
    [::stack::JoinOp [lindex $rn 1]] or

puts "\n== Exclude is a chain step that removes games =="
set s10 [makeSet $db [list [stepNode "" $SA]]]
# The games A holds, taken from its result: game numbers that merely exist in
# the database would not show whether the removal worked on A at all.
set aCount [countOf $s10]
set removed {}
set gnum [sc_filter first]
while {$gnum} {
    lappend removed [list $db $gnum]
    sc_game load $gnum
    set gnum [sc_filter next]
}
# A's result is not the whole database, and the walk found all of it: comparing
# with dbfilter would hold even if the step had matched every game.
# The view's own result, walked: the windows's dbfilter is another filter, and
# walking it would name whatever the last search left rather than what this view
# holds. Copying the view's filter in is what makes the walk read the result.
lassign [lindex [::searchsets::Sources $s10] 0] sbase sfilter
sc_filter copy $db dbfilter $sfilter
set removed {}
set gnum [sc_filter first]
while {$gnum} {
    lappend removed [list $db $gnum]
    sc_game load $gnum
    set gnum [sc_filter next]
}
# A's result is not the whole database, and every game of it was named.
check "A's games came out of its result, and there are some" \
    [expr {[llength $removed] > 0 && [llength $removed] < $n &&
           [llength $removed] == [::searchsets::Count $s10 $db]}] 1
set rm [::stack::RemoveStep $removed]
check "the step names the games it removes" [llength [::stack::RemovedGames $rm]] [llength $removed]
check "and it is a removal, not a search" [::stack::IsRemove $rm] 1
set withRemove [list [stepNode "" $SA] $rm]
resetSearches
::stack::ApplyEdits $s10 $withRemove
check "removing every game A found leaves none" [countOf $s10] 0
check "and no search ran for the removal" [llength [searchedSteps]] 0
check "the removal keeps a count row of its own" \
    [lindex [lindex [::searchsets::Levels $s10 $db] 2] 2] 0
check "the removal reads as a step of the chain" \
    [::stack::Label [::stack::StepOf [lindex [stackOf $s10] 1]]] \
    [::stack::RemoveLabel [llength $removed]]
# Negate leaves a removal exactly as it is: the games were excluded one at a
# time, and there is no surface that would take them back in.
check "Negate leaves the removal byte-identical" \
    [lindex [::stack::Negate [stackOf $s10]] 1] $rm
check "and the removal's join is not turned over" \
    [::stack::Op [lindex [::stack::Negate [stackOf $s10]] 1]] and
# A chain holding a removal is not a complement, so the preview keeps its
# step-by-step wording instead of hoisting a "not" over the whole chain.
check "a chain with a removal is not all inverted" \
    [::stack::AllInverted [::stack::Negate [stackOf $s10]]] 0
check "and the preview keeps the removal where it is" \
    [::stack::Expr [::stack::Negate [stackOf $s10]]] \
    "not Moves: e4 AND [::stack::RemoveLabel [llength $removed]]"

puts "\n== a removal step survives a fork and replays in place =="
set rParent [makeSet $db [list [stepNode "" $SA]]]
# Walk the view's own result, not whatever filter the section before this one left
# in the slot: the games named below have to be the ones the view holds.
sc_filter copy $db dbfilter [lindex [::searchsets::Sources $rParent] 0 1]
set rGames {}
set gnum [sc_filter first]
while {$gnum} {
    lappend rGames [list $db $gnum]
    sc_game load $gnum
    set gnum [sc_filter next]
}
::stack::ApplyEdits $rParent [list [stepNode "" $SA] [::stack::RemoveStep $rGames]] 1
check "the parent removes its own games" [countOf $rParent] 0
set rChildF [sc_filter new $db]
sc_filter copy $db $rChildF [lindex [::searchsets::Sources $rParent] 0 1]
set rChild [::searchsets::Create [list [list $db $rChildF]] {} $rParent \
    [list and $SB {} 0 0]]
check "the fork inherited a removal among its steps" \
    [llength [lsearch -all [lmap node [stackOf $rChild] {::stack::IsRemove $node}] 1]] 1
check "and the removal is the one that was there" [lindex [stackOf $rChild] 1] \
    [::stack::RemoveStep $rGames]
resetSearches
::stack::ApplyEdits $rChild [stackOf $rChild] 1
check "the fork replays it in place, and none of those games comes back" \
    [countOf $rChild] 0
::searchsets::Close $rChild
::searchsets::Close $rParent
::searchsets::Close $s10

puts "\n== a path past the chain names nothing =="
set chain [list [stepNode "" $SA] [stepNode and $SB]]
set pastEnd [list [::stack::Count $chain]]
check "a path past the chain names no node" [::stack::Get $chain $pastEnd] ""
check "so it cannot be grouped" [lindex [::stack::GroupAt $chain [list {0} $pastEnd]] 1] 0
check "nor replaced" [::stack::Replace $chain $pastEnd [stepNode and $SB]] $chain
check "nor moved into the chain" [::stack::Move $chain $pastEnd {} 0] ""
set bracketed [list [::stack::Group [list [stepNode "" $SA] [stepNode and $SB]]] \
    [::stack::Group [list [stepNode or $SC] [stepNode and $SD]]]]
set across [::stack::GroupAt $bracketed [list {0 0} {1 0}]]
checkTrue "a group only wraps siblings: steps in different brackets are refused" \
    [expr {[lindex $across 1] == 0}]
check "and the chain is untouched by the refusal" [lindex $across 0] $bracketed

puts "\n== a fork keeps its recipe when the parent view closes =="
set sParent [makeSet $db [list [stepNode "" $SA]]]
set fchild [sc_filter new $db]
sc_filter copy $db $fchild dbfilter
set child [::searchsets::Create [list [list $db $fchild]] {} $sParent [list and $SB {} 0 0]]
check "the fork carries the parent's chain and its own step" [llength [stackOf $child]] 2
::searchsets::Close $sParent
check "the set the fork was made from is closed" \
    [expr {[dict exists [::searchsets::Get $sParent] sources] ? 1 : 0}] 0
resetSearches
::stack::ApplyEdits $child [stackOf $child] 1
check "and the fork still replays to the games A and B share" [countOf $child] 1
checkTrue "it ran the chain to get there" [expr {[llength [searchedSteps]] >= 1}]
::searchsets::Close $child

puts "\n== a fork of an inverted parent replays to what the search computed =="
# The parent's chain is ¬A, two games. A refine runs inside that result and
# records the parent's chain plus its own step - which is the child's own step,
# upright. A replay therefore computes ¬A ∧ B: the answer the search gave.
# A complement held after the child's step would answer ¬(A ∧ B) instead, four
# games the search never found.
set iParent [makeSet $db [list [stepNode "" $SA 1]]]
check "the inverted parent holds the games e4 is not in" [countOf $iParent] 2
set running [sc_filter new $db]
sc_filter copy $db $running [lindex [::searchsets::Sources $iParent] 0 1]
# The search as the app runs it: through a progress window, which is where the
# backend reports and where a Stop is taken from.
progressWindow scidCommunity [::tr StackReplaying] [::tr Stop]
set pw .progressWin
set ::search::barWidget_($pw) $pw.f.c
set ::search::barWidth_($pw) 401
lassign [::search::search_one_ $pw $db $running and $SB {} 0 0 1] shown err res code
# Counted while the progress window is still up: closing it puts the widget set
# away, and the handle is read in the window's own lifetime.
set shownCount ""
catch { set shownCount [sc_filter count $db $shown] }
closeProgressWindow
catch { unset ::search::barWidget_($pw) }
catch { unset ::search::barWidth_($pw) }
check "the refine ran" $err 0
sc_filter release $db $running
check "the search that made the fork found nothing" $shownCount 0
set iChild [::searchsets::Create [list [list $db $shown]] {} $iParent \
    [list and $SB {} 0 0]]
check "the fork's chain is the inverted step and its own" \
    [lmap node [stackOf $iChild] {::stack::Inverted $node}] {1 0}
::stack::ApplyEdits $iChild [stackOf $iChild] 1
check "and the replay is what that search computed" [countOf $iChild] $shownCount
::searchsets::Close $iChild
::searchsets::Close $iParent

puts "\n== a fork's inherited steps are its own to change =="
# A branch search becomes a view of its own: it can edit what it inherited, and
# the set it branched from goes on holding what it held.
set eParent [makeSet $db [list [stepNode "" $SA]]]
set eChildF [sc_filter new $db]
sc_filter copy $db $eChildF dbfilter
set eChild [::searchsets::Create [list [list $db $eChildF]] {} $eParent \
    [list and $SB {} 0 0]]
resetSearches
::stack::ApplyEdits $eChild [stackOf $eChild] 1
check "the fork replays to what A and B share" [countOf $eChild] 1
# The strip reads one step's number from the level that step left. In a fork the
# early levels are the parent's, held as refs: the third field of such an entry
# is a filter, not a number, and reading it as one is what broke the strip when a
# refined view was drawn.
check "a refined view's strip counts through the level it inherited" \
    [::merged::StepCount $eChild 1] 3
set eParentChain [stackOf $eParent]
set eParentCount [countOf $eParent]
# The inherited step is the first one, so it is index 0 that changes. d4 and Bc4
# share no game, and the chain the fork had found one, so the number moving is
# what shows the inherited step ran again.
set eChildBefore [countOf $eChild]
set eEdited [lreplace [stackOf $eChild] 0 0 [stepNode "" $SC]]
::stack::ApplyEdits $eChild $eEdited 1
check "the fork's inherited step can be changed" [countOf $eChild] 0
check "and it is not the number it had" [expr {$eChildBefore != 0}] 1
check "and the set it came from keeps its own chain" [stackOf $eParent] $eParentChain
check "and the games it held" [countOf $eParent] $eParentCount
::searchsets::Close $eChild
::searchsets::Close $eParent

puts "\n== a fork rewinds to what it was given, whatever the parent does next =="
# The level a fork starts from is its own copy. Editing the parent'"'"'s chain
# afterwards must not move the ground under the fork.
set pParent [makeSet $db [list [stepNode "" $SA]]]
set pChild [sc_filter new $db]
sc_filter copy $db $pChild dbfilter
set fc [::searchsets::Create [list [list $db $pChild]] {} $pParent \
    [list and $SB {} 0 0]]
resetSearches
::stack::ApplyEdits $fc [stackOf $fc] 1
set beforeFork [countOf $fc]
# The parent's first step becomes another search entirely.
::stack::ApplyEdits $pParent [list [stepNode "" $SC]] 1
resetSearches
# Replayed from the fork's second step, so the first one is the ground it was
# given: starting at 1 would search the database afresh and never read it.
::stack::ApplyEdits $fc [stackOf $fc] 2
check "the fork still finds what it found before the parent was edited" \
    [countOf $fc] $beforeFork
check "and the parent's own result did move" \
    [expr {[countOf $pParent] != $beforeFork}] 1
::searchsets::Close $fc
::searchsets::Close $pParent

puts "\n== a board step searches the position it records =="
# A board search reads the position off the main window when it runs. A view
# that replays the step later must find what the step found, so the position
# goes into the step and the backend searches that instead of the board the
# window happens to show.
proc boardCount {db options} {
    set f [sc_filter new $db]
    sc_filter reset $db $f full
    sc_filter search $db $f {*}$options -filter and
    set n [sc_filter count $db $f]
    sc_filter release $db $f
    return $n
}
sc_game load 1
sc_move ply 2
set optsAfterE5 [lindex [::search::boardOptions] 0]
check "the step names the position it was made on" \
    [expr {[llength $optsAfterE5] == 5 && [lindex $optsAfterE5 4] ne ""}] 1
check "searching the position after 1...e5 finds the three games that reach it" \
    [boardCount $db $optsAfterE5] 3
sc_game load 3
sc_move ply 4
check "the same step, replayed from another game, still finds those three" \
    [boardCount $db $optsAfterE5] 3
set optsHere [lindex [::search::boardOptions] 0]
check "while a search made on this game finds only this game" \
    [boardCount $db $optsHere] 1
# A step with no position of its own names an empty one, and the backend searches
# the position in play rather than refusing. The game loaded here is at a ply only
# one game reaches, so the count says which position was searched: the position in
# play gives one game, the starting position would give all five.
set optsNoGame [list board Exact 0 0 ""]
check "a step with no position searches the position in play" \
    [expr {[boardCount $db $optsNoGame] == 1}] 1

puts "\n== an inverted step is the complement of what it finds =="
# What a search hands a set: the step's own result is the set's content. A
# replay that started from that content would AND a step onto itself - and an
# inverted step would find nothing at all.
set seedSet [makeSet $db [list [stepNode "" $SA]]]
set found [countOf $seedSet]
check "the first set holds what its step found" $found 3
set seedFilter [lindex [lindex [::searchsets::Sources $seedSet] 0] 1]
# The database's own filter is the result too: that is what a search leaves
# behind, and what a replay must not start from.
sc_filter copy $db dbfilter $seedFilter
# A set owns the filters it is given, and releasing one it no longer names would
# take the handle out from under the set that still holds it: the second set gets
# a copy of its own.
set sidFilter [sc_filter new $db]
sc_filter copy $db $sidFilter $seedFilter
set sid [::searchsets::Create [list [list $db $sidFilter]]]
::searchsets::SetStack $sid [list [stepNode "" $SA]]
::stack::ApplyEdits $sid [list [stepNode "" $SA]] 1
check "a step replayed on its own result still finds it" [countOf $sid] $found
::stack::ApplyEdits $sid [list [stepNode "" $SA 1]] 1
check "inverted, it finds the rest of the database" \
    [countOf $sid] [expr {5 - $found}]
::searchsets::Close $sid
::searchsets::Close $seedSet

puts "\n== emptying the chain gives the database back =="
set s0 [makeSet $db [list [stepNode "" $SA]]]
check "the chain holds what its step found" [countOf $s0] 3
::stack::ApplyEdits $s0 {} 1
check "with no steps the whole database is the result" [countOf $s0] 5
set src [lindex [::searchsets::Sources $s0] 0]
check "and the result filter is the database, not the last result" \
    [sc_filter count $db [lindex $src 1]] 5
::searchsets::Close $s0

puts "\n== the chain can be read as far as a point =="
# What the strip walks: the first n searches of a chain, with the structure kept
# so the part that is shown evaluates the way the whole chain would up to there.
set two [list [stepNode "" $SA] [stepNode and $SC]]
check "one step of two is that step" \
    [::stack::Count [::stack::Truncate $two 1]] 1
check "two steps of two is both of them" \
    [::stack::Truncate $two 2] $two
check "and none of none is an empty chain" \
    [::stack::Truncate $two 0] {}
set grp [list [::stack::Group [list [stepNode "" $SA] [stepNode and $SC]]] \
    [stepNode or $SD]]
set part [::stack::Truncate $grp 1]
check "a group the cut runs through keeps the members it reached" \
    [::stack::Count $part] 1
check "and a group left with one member is that member" \
    [::stack::IsStep [lindex $part 0]] 1
check "the cut past the group is the whole group and what follows" \
    [expr {[llength [::stack::Truncate $grp 3]] == 2}] 1

puts "\n== the first step re-runs over the ground the view was made from =="
# A view made by a search over a narrowed database remembers the filter the
# search read. Editing the first step must search that again, not whatever the
# database's filter holds by the time the edit is applied.
sc_filter reset $db dbfilter full
sc_filter search $db dbfilter {*}$SA -filter and
set gA [sc_filter new $db]
sc_filter copy $db $gA dbfilter
# The step is d4, which shares no game with the ground: run over the ground it
# finds nothing, run over the whole database it finds two, so the number says
# which filter the replay started from.
set gRes [sc_filter new $db]
sc_filter copy $db $gRes $gA
sc_filter search $db $gRes {*}$SC -filter and
set gdict [dict create $db $gA]
set gs [::searchsets::Create [list [list $db $gRes]] {} "" \
    [list and {moves {d4} wb 0} {} 0 0] $gdict]
# The view has no level for its own step yet: the search already made that result
# and it is the view's source. What it has is the ground the step runs from.
check "the ground is the filter the view was made over" \
    [expr {[llength [::searchsets::Levels $gs $db]] == 1 &&
           [lindex [::searchsets::Levels $gs $db] 0 0] eq "own"}] 1
check "and the view holds what that search found" [countOf $gs] 0
# The database's filter moves on, as it does when the reader searches again.
sc_filter reset $db dbfilter full
resetSearches
::stack::ApplyEdits $gs [stackOf $gs] 1
check "re-running the first step still starts from the ground" [countOf $gs] 0
::searchsets::Close $gs
sc_filter reset $db dbfilter full

puts "\n== a stopped walk changes nothing =="
# The walk is one transaction over every database: a Stop in the middle leaves
# the chain, the levels and the sources exactly as they were.
set sw [makeSet $db [list [stepNode "" $SA] [stepNode and $SB]]]
set beforeChain [stackOf $sw]
set beforeLevels [::searchsets::Levels $sw $db]
set beforeSources [::searchsets::Sources $sw]
rename ::search::search_one_ ::search::search_one_stop
# The first search is allowed to finish, so the stop lands with a level already
# made: that is the state the cleanup has to put back.
set ::searchesDone 0
proc ::search::search_one_ {args} {
    incr ::searchesDone
    if {$::searchesDone > 1} { error "stopped by the reader" "" $::ERROR::UserCancel }
    return [::search::search_one_stop {*}$args]
}
set rc [catch {::stack::ApplyEdits $sw [list [stepNode "" $SA] [stepNode and $SC]] 1} msg opts]
rename ::search::search_one_ {}
rename ::search::search_one_stop ::search::search_one_
check "the stop is reported as a stop" \
    [expr {$rc && [dict get $opts -errorcode] eq $::ERROR::UserCancel}] 1
check "and the run was stopped part way, not before it started" \
    [expr {$::searchesDone > 1}] 1
check "the chain is the one it had" [stackOf $sw] $beforeChain
check "the levels are the ones it had" [::searchsets::Levels $sw $db] $beforeLevels
check "and so are the sources" [::searchsets::Sources $sw] $beforeSources
check "the view still holds what it held" [countOf $sw] 1
::searchsets::Close $sw

puts "\n== a database held in memory is named by a token, not by its slot =="
# A memory database has no file to be named by, and its slot is handed on the moment
# it closes: the key is a token that follows the database, so two views holding it
# agree and a database opened into the slot later does not inherit the removal.
set same [::stack::DbKey $db]
check "a database's key is the same every time it is asked for" \
    [::stack::DbKey $db] $same
rename ::dbselect::PathOf ::dbselect::PathOf_real
proc ::dbselect::PathOf {base} { return "<memory:$base>" }
set tokMem [::stack::DbKey 9]
check "a memory database is keyed by a token, not by its slot" \
    [expr {$tokMem ne "<memory:9>" && [string match "<memory-db:*>" $tokMem]}] 1
check "and two views asking for it get the same token" [::stack::DbKey 9] $tokMem
::stack::BaseClosed 9
set fresh [::stack::DbKey 9]
check "and a database opened into that slot later gets a new one" \
    [expr {$fresh ne $tokMem}] 1
rename ::dbselect::PathOf {}
rename ::dbselect::PathOf_real ::dbselect::PathOf

puts "\n== a removal names its database as well as its games =="
# A slot is reused the moment a database closes. A removal that names only the
# slot can take games out of whichever database is opened there next.
set rPath ""
catch { set rPath [::stack::DbKey $db] }
set rStep [::stack::RemoveStep [list [list $db 3]]]
check "the removal names one game" [llength [::stack::RemovedGames $rStep]] 1
check "and the database it is in, by its own key" \
    [lindex [lindex [::stack::RemovedGames $rStep] 0] 0] $rPath
check "not by the slot it was open in" \
    [expr {[lindex [lindex [::stack::RemovedGames $rStep] 0] 0] ne "<memory:$db>"}] 1
check "and a memory database's key is a token, not its tag" \
    [string match "<memory-db:*>" $rPath] 1

puts "\n== Negate leaves the head alone, even when it is a bracket =="
# The head carries no operator. Negating a bracket that starts the chain must
# not turn its join over - the head has no join, and an OR written there is an
# operator the head cannot hold.
set headGrp [list [::stack::Group [list [stepNode "" $SA] [stepNode or $SB]]]]
set negHead [::stack::Negate $headGrp]
set headMember [lindex [::stack::Members [lindex $negHead 0]] 0]
check "the head member keeps the operator it had" [::stack::Op $headMember] ""
check "and it is inverted" [::stack::Inverted $headMember] 1
set negTwice [::stack::Negate [::stack::Negate $headGrp]]
check "negating twice gives the chain back" [::stack::Expr $negTwice] \
    [::stack::Expr $headGrp]

puts "\n== a fork copies the chain the parent is showing =="
# A parent walked back shows fewer steps than it holds. The search that makes the
# child ran against what the parent showed, so that is the chain the child gets.
set fParent [makeSet $db [list [stepNode "" $SA] [stepNode and $SB]]]
::searchsets::SetCursor $fParent 1
# The walk the reader would have made: the sources follow the cursor, as they do
# when the strip is walked.
::stack::ApplyEdits $fParent [::searchsets::Chain $fParent] [expr {2}] 0
set fSrc [sc_filter new $db]
sc_filter copy $db $fSrc [lindex [::searchsets::Sources $fParent] 0 1]
set fChild [::searchsets::Create [list [list $db $fSrc]] \
    {} $fParent [list and {moves {d4} wb 0} {} 0 0]]
check "the child carries the steps the parent shows, and its own" \
    [::stack::Count [stackOf $fChild]] 2
check "not the ones the parent has walked past" \
    [stackOf $fChild] [concat [::searchsets::Chain $fParent] \
        [list [lindex [stackOf $fChild] end]]]
::searchsets::Close $fChild
::searchsets::Close $fParent

puts "\n== a walk into a bracket shows the bracket joined with what came before =="
# The checkpoint a step inside a bracket leaves is that step alone. Stopping the
# walk on it must show the bracket's first member joined with the chain above it,
# not the member by itself.
# d4 AND (Bc4 OR d4): the whole chain is d4's two games, the walk to Bc4 is
# nothing, and Bc4 alone is one game - so the number says which of the three the
# line is showing.
set wA [stepNode "" $SC]
set wGrp [::stack::Group [list [stepNode "" $SB] [stepNode or $SC]]]
set ws [makeSet $db [list $wA $wGrp]]
check "d4 and (Bc4 or d4) is d4" [countOf $ws] 2
::searchsets::SetCursor $ws 2
resetSearches
# The walked chain holds two leaves, so start 3 is past its end: ApplyEdits takes
# the start-past-the-end path, which presents the level at index newTotal - the
# walked result - not the whole chain's.
::stack::ApplyEdits $ws [::searchsets::Chain $ws] 3 0
check "the walk to Bc4 is d4 and Bc4, which holds nothing" [countOf $ws] 0
::searchsets::Close $ws

puts "\n== a bracket re-runs whole when one of its members changes =="
# The bracket is one unit of evaluation: editing a step inside it re-runs every
# member of the bracket it is in, from the bracket's first member. A replay that
# started at the edited step would keep the bracketed left input it did not
# recompute and join it with the new value.
set innerG [::stack::Group [list [stepNode or $SC] [stepNode and $SA]]]
set outerG [::stack::Group [list [stepNode "" $SB] $innerG]]
set bs [makeSet $db [list [stepNode "" $SA] $outerG]]
set bsWant [countOf $bs]
# The edit is taken from the chain the set holds, so the only thing that differs
# is the step inside the inner bracket.
set bsStored [stackOf $bs]
set bsOuter [lindex $bsStored 1]
set bsInner [lindex [::stack::Members $bsOuter] 1]
set bsNewInner [::stack::Group [list [lindex [::stack::Members $bsInner] 0] \
    [stepNode and $SB]]]
set bsEdit [list [lindex $bsStored 0] \
    [::stack::Group [list [lindex [::stack::Members $bsOuter] 0] $bsNewInner]]]
resetSearches
# No start is given: where the replay begins is what this is about.
::stack::ApplyEdits $bs $bsEdit
check "the whole bracket ran again" [llength [searchedSteps]] 3
set fresh [makeSet $db $bsEdit]
check "and it reads the same as a chain built that way" [countOf $bs] [countOf $fresh]
::searchsets::Close $fresh
::searchsets::Close $bs

puts "\n== a RESET first step replaces the filter instead of narrowing it =="
# IGNORE is the reader starting a new stack: the step does not read what the
# database held. So a set it starts records no ground, and its replay runs over
# the whole database - which is what the search that made it did.
sc_filter reset $db dbfilter full
sc_filter search $db dbfilter {*}$SA -filter and
set igGround [sc_filter new $db]
sc_filter copy $db $igGround dbfilter
set igRes [sc_filter new $db]
sc_filter copy $db $igRes $igGround
set igset [::searchsets::Create [list [list $db $igRes]] {} "" \
    [list reset {moves {d4} wb 0} {} 0 0] [dict create $db $igGround]]
check "a RESET view records no ground of its own" \
    [lindex [::searchsets::Levels $igset $db] 0 0] db
check "and its chain stores no RESET" \
    [lsearch -exact [lmap node [stackOf $igset] {::stack::Op $node}] reset] -1
# d4 is two games of the database and none of the ground, so the number says
# which of the two the replay read.
::stack::ApplyEdits $igset [stackOf $igset] 1
check "and its first step is searched over the database" [countOf $igset] 2
::searchsets::Close $igset
catch { sc_filter release $db $igGround }
sc_filter reset $db dbfilter full

puts "\n== emptying the chain lets the recorded ground go =="
# A narrowed ground - the two d4 games, not the five of the database - so emptying
# the chain can be told apart from rewinding to the ground: the first shows every
# game in the database, the second would show two.
set egGround [sc_filter new $db]
sc_filter reset $db $egGround full
sc_filter search $db $egGround moves {d4} wb 0 -filter and
set egRes [sc_filter new $db]
sc_filter copy $db $egRes $egGround
check "the ground this view is made over is two games, not five" \
    [sc_filter count $db $egGround] 2
set egset [::searchsets::Create [list [list $db $egRes]] {} "" \
    [list and {moves {d4} wb 0} {} 0 0] [dict create $db $egGround]]
::stack::ApplyEdits $egset {}
check "the view has no result of its own left" \
    [llength [::searchsets::Levels $egset $db]] 1
check "and what it holds is the whole-database marker" \
    [lindex [::searchsets::Levels $egset $db] 0 0] db
check "and the ground it held is gone with the chain" \
    [catch { sc_filter count $db $egGround }] 1
check "and the view is every game in the database, not the ground it was made over" \
    [countOf $egset] 5
# The step added after an emptied chain lands at index 1, not 0: a level list one
# place out makes a replay seed from the step it is about to run.
::stack::ApplyEdits $egset \
    [::stack::Insert [stackOf $egset] {} \
        [stepNode and {moves {d4} wb 0}]] 1
set egA [countOf $egset]
check "the first step after an emptied chain is recorded at index 1" \
    [llength [::searchsets::Levels $egset $db]] 2
# An inverted step, so the result says which seed it got: ANDed onto d4's two
# games it is d4's games that do not match e4, seeded from the whole database it
# would be every game that does not match e4 - two different numbers.
::stack::ApplyEdits $egset \
    [::stack::Insert [stackOf $egset] {} \
        [stepNode and {moves {e4} wb 0} 1]] 2
check "a step added after an emptied chain is the ground's, not the previous step's" \
    $egA 2
set egBuilt [makeSet $db [list [stepNode "" {moves {d4} wb 0}] \
    [stepNode and {moves {e4} wb 0} 1]]]
check "and the chain replays as the same chain built that way" \
    [countOf $egset] [countOf $egBuilt]
check "which is not the whole database minus the e4 games" \
    [expr {[countOf $egset] != [expr {5 - [boardCount $db [list board Exact 0 0 ""]]}]}] 1
::searchsets::Close $egBuilt
check "the level list has one entry per step plus the marker" \
    [llength [::searchsets::Levels $egset $db]] 3
::searchsets::Close $egset
sc_filter reset $db dbfilter full

puts "\n== walking down shows the chain up to that step =="
# What the strip does when the reader clicks a step it has walked past: the chain
# cut at that leaf, replayed with a start past its end. The result must be the
# chain up to that leaf - not the whole chain's, which is what a source written
# from the wrong level would show.
set wd [makeSet $db [list [stepNode "" $SA] [stepNode or $SC] [stepNode and $SB]]]
check "the whole chain is A or d4, and Bc4 in it" [countOf $wd] 1
::searchsets::SetCursor $wd 2
::stack::ApplyEdits $wd [::searchsets::Chain $wd] 4 0
check "the walk to the second step is A or d4" [countOf $wd] 5
::searchsets::Close $wd

puts "\n== walking back up out of a nested bracket replays the bracket whole =="
# e4 AND (Bc4 OR (d4 AND Nf6)) is game 3 alone. Walked down to d4 (inside the
# inner bracket) and back up, the replay starts at Nf6: the outer bracket's Bc4
# must come back with it. A replay that started at Nf6 kept the outer bracket's
# running value as the whole database and returned all three e4 games.
set nb [makeSet $db [list [stepNode "" $SA] \
    [::stack::Group [list [stepNode "" $SB] \
        [::stack::Group [list [stepNode or $SC] [stepNode and $SD]]]]]]]
check "the nested chain is game 3 alone" [countOf $nb] 1
::searchsets::SetCursor $nb 3
::stack::ApplyEdits $nb [::searchsets::Chain $nb] 4 0
::searchsets::SetCursor $nb ""
::stack::ApplyEdits $nb [::searchsets::Chain $nb] 4 0
check "walking back up gives the whole chain's result again" [countOf $nb] 1
::searchsets::Close $nb

puts "\n== a view an OR search made replays to what it showed =="
# The operator in front of the first step is the reader's, and it is applied both
# when the search makes the view and when the view is replayed: an OR view shows
# the union with the set's content, and its replay holds the same games.
sc_filter reset $db dbfilter full
sc_filter search $db dbfilter {*}$SA -filter and
set orGround [sc_filter new $db]
sc_filter copy $db $orGround dbfilter
set orRes [sc_filter new $db]
sc_filter copy $db $orRes $orGround
sc_filter search $db $orRes {*}$SC -filter or
set orSet [::searchsets::Create [list [list $db $orRes]] {} "" \
    [list or {moves {d4} wb 0} {} 0 0] [dict create $db $orGround]]
set orBefore [countOf $orSet]
# e4's three games plus d4's two: the union, counted, not merely non-empty.
check "the OR search's view shows the union" $orBefore 5
check "and it is more than the ground" \
    [expr {$orBefore > [sc_filter count $db $orGround]}] 1
resetSearches
::stack::ApplyEdits $orSet [stackOf $orSet] 1
check "a replay of its first step holds the same games" [countOf $orSet] $orBefore
::searchsets::Close $orSet
sc_filter reset $db dbfilter full

sc_filter reset $db dbfilter full

puts "\n== the progress window opens even when its grab has to wait =="
# Under a compositor that maps windows late (Hyprland, through XWayland), a grab
# taken while the button that started a walk is still down fails with "window
# not viewable", and the replay never ran. Here the first grabs fail that way.
catch { closeProgressWindow }
rename grab _realGrab_
set ::grabRefusals 2
proc grab {args} {
    if {[llength $args] == 1 && [incr ::grabRefusals -1] >= 0} {
        error "grab failed: window not viewable" "" {TK GRAB UNVIEWABLE}
    }
    return [_realGrab_ {*}$args]
}
set rc [catch { progressWindow scidCommunity [::tr StackReplaying] [::tr Stop] } err]
check "a refused grab does not stop the progress window" $rc 0
set ::grabWait 0
after 500 { set ::grabWait 1 }
vwait ::grabWait
check "and it takes the grab once the window can have it" \
    [expr {[lsearch -exact [_realGrab_ current] .progressWin] >= 0}] 1
catch { closeProgressWindow }
rename grab {}
rename _realGrab_ grab

puts "\n$::checks checks, 0 failures"
exit 0
