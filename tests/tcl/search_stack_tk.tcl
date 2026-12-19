#!/usr/bin/env wish
# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# search_stack_tk.tcl -- the stack strip and the Edit stack dialog, under Tk.
#
#   wish tests/tcl/search_stack_tk.tcl
#   xvfb-run -a wish tests/tcl/search_stack_tk.tcl
#
# search_stack.tcl (run by the binary) proves what an edit re-runs. This one
# proves the two surfaces: the strip elides the head of a long chain behind
# "… N earlier" and keeps the tail it fits, and the dialog groups and ungroups
# with the expression changing under the reader's eyes. The set is stubbed; the
# model it is drawn from is the real one.

set fails 0
set checks 0
proc check {label cond {detail ""}} {
    incr ::checks
    if {$cond} {
        puts "  ok   $label"
    } else {
        incr ::fails
        if {$detail eq {}} { puts "  FAIL $label" } else { puts "  FAIL $label -- $detail" }
    }
}
proc checkEq {label got want} {
    check $label [expr {$got eq $want}] "got '$got' want '$want'"
}
# busyWait ms: burns wall time without entering the event loop, so a timer set
# just before is due when the loop is entered next.
proc busyWait {ms} {
    set until [expr {[clock milliseconds] + $ms}]
    while {[clock milliseconds] < $until} {}
}

# --------------------------------------------------------------- environment --
set root [file normalize [file join [file dirname [info script]] .. ..]]
proc tr {tag args} {
    switch -- $tag {
        StackEarlier { return "\u2026 %s earlier" }
        StackRemoved { return "%s games" }
        StackNegate  { return "Negate stack" }
        StackRerun   { return "Re-runs %s of %s steps in %s databases." }
        StackFreeTip { return "Nothing to re-run in %s databases." }
        StackNothing { return "Nothing to re-run." }
    }
    return $tag
}
namespace eval ::win {}
proc ::win::createDialog {w {y 10}} { toplevel $w }
proc ::win::closeWindow {w} { destroy $w }
proc ::setTitle {w title} { wm title $w $title }
proc ::options.store {varname {default ""}} {
    if {![info exists $varname]} { set $varname $default }
}
namespace eval ::notify {}
proc ::notify::SearchSetsChanged {} { incr ::notifyCount }
namespace eval ::utils {}
proc ::utils::thousands {n {limit 0}} { return $n }
namespace eval ::file {}
proc ::file::BaseName {base} { return "db$base" }
proc tk_messageBox {args} { lappend ::dialogs $args; return ok }
set ::dialogs {}

namespace eval ::dbselect {}
proc ::dbselect::PathOf {base} { return "<memory:$base>" }
proc ::dbselect::HandleForPath {path} {
    if {[string match "<memory:*>" $path]} { return [string range $path 8 end-1] }
    return 0
}
proc ::dbselect::Summary {selection} { return "databases" }

# A filter store: the strip counts what the set holds, not what a search found.
set ::filters [dict create]
set ::nextFilter 0
proc sc_filter {sub args} {
    switch -- $sub {
        new {
            incr ::nextFilter
            set id "f$::nextFilter"
            dict set ::filters $id 0
            return $id
        }
        release {
            lassign $args base id
            dict unset ::filters $id
            return ""
        }
        copy {
            lassign $args base to from
            dict set ::filters $to [expr {[dict exists $::filters $from] ? [dict get $::filters $from] : 0}]
            return ""
        }
        count {
            lassign $args base id
            if {![dict exists $::filters $id]} { error "no such filter $id" }
            return [dict get $::filters $id]
        }
    }
    return ""
}
font create font_Fixed -family Courier -size 10

source [file join $root tcl searchsets.tcl]
source [file join $root tcl search stack.tcl]
source [file join $root tcl windows merged.tcl]
source [file join $root tcl windows stackedit.tcl]

# ------------------------------------------------------------------- fixture --
# A set of six steps over one database, the shape a long chain has.
set steps {
    {moves {e4 e5} wb 0}
    {moves {Nf3} wb 0}
    {moves {Nc6} wb 0}
    {moves {d4} wb 0}
    {moves {c4} wb 0}
    {moves {e6} wb 0}
}
proc node {op options} {
    return [::stack::Step $op [list $op $options {} 0 0] 0]
}
set stack {}
set i 0
foreach s $steps {
    incr i
    set op [expr {$i == 1 ? "" : "and"}]
    lappend stack [node $op $s]
}
set src [sc_filter new 1]
set setId [::searchsets::Create [list [list 1 $src]] {} "" {}]
::searchsets::SetStack $setId $stack

# A view of that set: the strip frame the window builds, without the list.
toplevel .w
# Room for the head's AND as well as the chain: the line draws a muted AND before
# the first chip, and this chain is the width the line has left.
wm geometry .w 400x200
frame .w.strip
pack .w.strip -fill x -side top
button .w.strip.edit -text "Edit stack..."
pack .w.strip.edit -side right -padx 6 -pady 2
canvas .w.strip.rows -height 26 -highlightthickness 0 -borderwidth 0
pack .w.strip.rows -side left -fill x -expand 1 -padx {0 2}
dict set ::merged::views $setId .w
bind .w.strip <Configure> [list ::merged::FitStrip .w]

puts "\n== a chain longer than the line keeps its tail and counts the rest =="
update
::merged::DrawStrip .w
update
set strip .w.strip
set tokens $::merged::strip(.w)
set chips 0
foreach token $tokens {
    if {[lindex $token 0] eq "step"} { incr chips }
}
checkEq "every step has a chip" $chips 6
checkEq "the line starts with the operator in front of the first step" \
    [lindex $tokens 0 0] "op"
checkEq "and then the step itself" [lindex $tokens 1 1] "Moves: e4 e5"
set cv $strip.rows
check "the tail of the chain is on screen" \
    [expr {[llength [$cv find withtag c[expr {[llength $tokens]}]]] > 0}] 1
check "the head of the chain is elided" \
    [expr {[info exists ::merged::shown_(.w)] && \
        [lindex $::merged::shown_(.w) 0] > 0}] 1
set moreText ""
foreach item [$cv find withtag more] {
    if {[$cv type $item] eq "text"} { set moreText [$cv itemcget $item -text] }
}
checkEq "and the count says how many steps are earlier" \
    [string match "\u2026 * earlier" $moreText] 1
set hidden 0
scan $moreText "\u2026 %d earlier" hidden
check "the count is the steps that are not shown" \
    [expr {$hidden > 0 && $hidden < 6}] 1
check "Edit stack is still on the line" [expr {[winfo ismapped $strip.edit]}] 1

puts "\n== a wider window shows more of the chain =="
wm geometry .w 1400x200
update
::merged::FitStrip .w
update
set wideHidden 0
foreach item [$cv find withtag more] {
    if {[$cv type $item] eq "text"} {
        scan [$cv itemcget $item -text] "\u2026 %d earlier" wideHidden
    }
}
check "a wider line hides no more than a narrow one" [expr {$wideHidden <= $hidden}] 1

puts "\n== clicking the count opens the dialog =="
::merged::EditStack .w
update
set d .mergedStack
check "the Edit stack dialog opened" [winfo exists $d] 1
set tree $d.chain.tree
checkEq "the chain has a row per step" [llength [$tree children {}]] 6
checkEq "the operator is shown first" \
    [$tree item [lindex [$tree children {}] 1] -text] AND
checkEq "and the step it joins comes after it" \
    [lindex [$tree item [lindex [$tree children {}] 1] -values] 0] "Moves: Nf3"
check "the expression is drawn" \
    [expr {[string first "Moves: e4 e5" [$d.side.prev.text get 1.0 end]] == 0}] 1

puts "\n== grouping two rows changes the meaning before Apply =="
set before [$d.side.prev.text get 1.0 end]
set rows [$tree children {}]
$tree selection set [list [lindex $rows 1] [lindex $rows 2]]
update
$d.foot.group invoke
update
set after [$d.side.prev.text get 1.0 end]
check "the expression now has a bracket" \
    [expr {[string first "(" $after] >= 0}] 1
check "and it is not the expression it was" [expr {$after ne $before}] 1
checkEq "the rows moved under a group" [llength [$tree children {}]] 5

puts "\n== ungrouping takes the bracket away and says so =="
set groupRow [lindex [$tree children {}] 1]
$tree selection set $groupRow
update
$d.foot.ungroup invoke
update
set flat [$d.side.prev.text get 1.0 end]
check "the bracket is gone" [expr {[string first "(" $flat] < 0}] 1
check "the flat chain is back" [expr {[llength [$tree children {}]] == 6}] 1
checkEq "the expression is the one it started with" $flat $before

puts "\n== the head's implicit AND is not drawn, and ¬ follows the row =="
# The head is joined with the set's content by the implicit AND, which the row
# does not show: a reader who has not set an operator on the head sees none.
checkEq "the first row shows no operator for the implicit AND" \
    [$tree item [lindex [$tree children {}] 0] -text] ""
set rows [$tree children {}]
$tree selection set [lindex $rows 0]
update
checkEq "a selected head shows its own ¬ box" $::stackedit::inv_($d) 0
# Invert it through the model the dialog edits, then pick it again.
set ::stackedit::stack_($d) [::stack::Replace $::stackedit::stack_($d) {0} \
    [::stack::WithInverted [::stack::Get $::stackedit::stack_($d) {0}] 1]]
::stackedit::Draw $d
update
set rows [$tree children {}]
$tree selection set [lindex $rows 0]
update
checkEq "the box follows an inverted head" $::stackedit::inv_($d) 1
checkEq "and the row carries its mark" \
    [lindex [$tree item [lindex $rows 0] -values] 1] "\u00ac"
# One click turns it off, because the box was already saying it was on.
$d.foot.inv invoke
update
checkEq "one click clears it" \
    [::stack::Inverted [::stack::Get $::stackedit::stack_($d) {0}]] 0
# The redraw keeps the row picked, so the box still says what the row is and a
# second click acts on the same step.
checkEq "and the row is still picked after the redraw" [llength [$tree selection]] 1
$d.foot.inv invoke
update
checkEq "so a second click turns it back on" \
    [::stack::Inverted [::stack::Get $::stackedit::stack_($d) {0}]] 1
checkEq "and the box says so" $::stackedit::inv_($d) 1
$d.foot.inv invoke
update
$tree selection set {}
update
checkEq "with nothing picked the box shows neither" $::stackedit::inv_($d) 0

puts "\n== removing both rows of a bracket takes the bracket too =="
# Group the first two rows so there is a bracket to empty.
set rows [$tree children {}]
$tree selection set [list [lindex $rows 0] [lindex $rows 1]]
update
$d.foot.group invoke
update
set rows [$tree children {}]
set before [::stack::Count $::stackedit::stack_($d)]
set groupRow ""
foreach row [$tree children {}] {
    if {[lsearch -exact [$tree item $row -tags] group] >= 0} {
        set groupRow $row
        break
    }
}
check "the bracket is there to empty" [expr {$groupRow ne ""}] 1
set kids [$tree children $groupRow]
checkEq "and it holds two rows" [llength $kids] 2
$tree selection set $kids
update
$d.foot.remove invoke
update
checkEq "two rows leave the chain, not one" [::stack::Count $::stackedit::stack_($d)] \
    [expr {$before - 2}]
set brackets 0
foreach row [$tree children {}] {
    if {[lsearch -exact [$tree item $row -tags] group] >= 0} { incr brackets }
}
checkEq "and no bracket is left with nothing in it" $brackets 0

puts "\n== counts stop where the rows and the chain part company =="
# A count is read from the chain the set was replayed with. While the dialog is
# showing edits that have not been applied, the numbers can only be trusted up
# to the first step that differs.
set applied [::searchsets::Stack $setId]
set ::stackedit::stack_($d) $applied
checkEq "an untouched chain is settled all the way" \
    [::stackedit::Settled $d] [::stack::Count $applied]
set moved $::stackedit::stack_($d)
set ::stackedit::stack_($d) [::stack::Move $moved {0} {} [expr {[llength $moved] - 1}]]
checkEq "an equal-order swap puts the head step last, so no leading row stays settled" \
    [::stackedit::Settled $d] 0
# A change that alters the evaluation stops the counts at the step it changes.
set ::stackedit::stack_($d) [::stack::Replace $moved {0} \
    [::stack::WithOp [lindex $moved 0] "or"]]
checkEq "turning the head's operator over settles nothing" [::stackedit::Settled $d] 0
# Put it back: the chain is the applied one again.
set ::stackedit::stack_($d) $applied
checkEq "and the chain it was replayed with settles again" \
    [::stackedit::Settled $d] [::stack::Count $applied]

puts "\n== a removal is a row of the chain, not a region of its own =="
# The dialog works on its own copy of the chain; this is that copy. A removal
# is a step like a search: it is a row, with its own operator cell and its own
# count, and the dialog has no whole-chain region any more.
set ::stackedit::stack_($d) [concat [::searchsets::Stack $setId] \
    [list [::stack::RemoveStep {{1 3}}]]]
::stackedit::Draw $d
update
set tree $d.chain.tree
check "the dialog has no whole-chain region" \
    [expr {![winfo exists $d.side.tail]}] 1
checkEq "the removal has a row of the chain" [llength [$tree children {}]] 7
set lastRow [lindex [$tree children {}] end]
checkEq "and the row reads as a removal of that many games" \
    [lindex [$tree item $lastRow -values] 0] "\u2296 1 game"
checkEq "with no NOT mark of its own, because it cannot be inverted" \
    [lindex [$tree item $lastRow -values] 1] ""
lassign [$tree bbox $lastRow inv] rix riy riw rih
check "the removal still has a NOT cell like any step" [expr {$riw > 0}] 1
# Negate stack turns every search step over and leaves the removal exactly as
# it was: its row and its sign are not the chain's to invert.
set removalTextBefore [lindex [$tree item $lastRow -values] 0]
$d.side.neg invoke
update
set lastRowAfter [lindex [$tree children {}] end]
checkEq "Negate leaves the removal row unchanged" \
    [lindex [$tree item $lastRowAfter -values] 0] $removalTextBefore
checkEq "and gives it no NOT mark" \
    [lindex [$tree item $lastRowAfter -values] 1] ""
set marksAfter 0
foreach item [$tree children {}] {
    if {[lindex [$tree item $item -values] 1] eq "\u00ac"} { incr marksAfter }
}
checkEq "while every search row above it is inverted" $marksAfter 6

puts "\n== Negate stack acts on the working chain, and the preview says so =="
# The whole-chain action lives under the expression, not in the footer with the
# row operations, and it edits the chain on screen: the expression changes
# before Apply has run anything.
set ::stackedit::stack_($d) [::searchsets::Stack $setId]
::stackedit::Draw $d
update
check "Negate stack is under the expression" \
    [expr {[winfo exists $d.side.neg] && \
        [winfo rooty $d.side.neg] >= [winfo rooty $d.side.prev]}] 1
checkEq "and it is offered while the chain has steps" \
    [$d.side.neg cget -state] normal
set plainChain [::searchsets::Stack $setId]
set appliedBefore [::searchsets::Stack $setId]
set before [$d.side.prev.text get 1.0 end]
$d.side.neg invoke
update
set after [$d.side.prev.text get 1.0 end]
check "the preview changes without an Apply" [expr {$after ne $before}] 1
check "and it reads as the complement of the chain" \
    [expr {[string first "not (" $after] == 0}] 1
checkEq "the set was not touched" [::searchsets::Stack $setId] $appliedBefore
set inverted 0
foreach item [$tree children {}] {
    if {[lindex [$tree item $item -values] 1] eq "\u00ac"} { incr inverted }
}
checkEq "every row now shows its NOT mark" $inverted 6
$d.side.neg invoke
update
checkEq "pressing it again puts the working chain back" \
    $::stackedit::stack_($d) $plainChain
checkEq "and the preview with it" [$d.side.prev.text get 1.0 end] $before
# A chain with no steps has nothing to turn over.
set ::stackedit::stack_($d) {}
::stackedit::Draw $d
update
checkEq "and it is off when the chain has no steps" [$d.side.neg cget -state] disabled
set ::stackedit::stack_($d) $plainChain
::stackedit::Draw $d
update

puts "\n== the strip is a control surface: operators flip and chips drop =="
# The strip edits the set through the same Apply the dialog uses; the replay is
# the backend's business (search_stack.tcl runs it for real), so it is recorded
# here, not performed.
rename ::stack::ApplyEdits ::stack::ApplyEdits_real
proc ::stack::ApplyEdits {args} { set ::applied $args; return 1 }
# The list itself is drawn from the databases' filters, which this harness does
# not have; it is the model hand-off above that is under test.
rename ::merged::Sync ::merged::Sync_real
proc ::merged::Sync {args} { return }
set ::applied ""
dict set ::merged::views $setId .w
set before2 [::searchsets::Stack $setId]
set firstOpPath [lindex [lsearch -inline -index 0 $::merged::strip(.w) op] 3]
set target [::merged::StripTarget $before2 $firstOpPath]
set beforeOp [::stack::JoinOp [::stack::Get $before2 $target]]
::merged::StripToggleOp .w $firstOpPath
check "flipping an operator on the strip hands a chain to the replay" \
    [expr {$::applied ne ""}] 1
set afterStack [lindex $::applied 1]
check "and it flipped that step's operator" \
    [expr {[::stack::JoinOp [::stack::Get $afterStack $target]] ne $beforeOp}] 1
checkEq "the step is still there" \
    [::stack::Count $afterStack] [::stack::Count [::searchsets::Stack $setId]]
::merged::DrawStrip .w
update

set ::applied ""
set token [lindex [lsearch -all -inline -index 0 $::merged::strip(.w) step] 2]
set chipPath [lindex $token 3]

# The x drawn on a chip is what a click on it must find: the chip underneath is
# the same rectangle, and finding that first opened the dialog instead.
set xTag ""
set i 0
foreach t $::merged::strip(.w) {
    incr i
    if {[lindex $t 0] eq "step" && [lindex $t 3] eq $chipPath} {
        set xTag "c${i}x"
        break
    }
}
set xTags [$cv find withtag $xTag]
check "the chip has an x to click" [expr {[llength $xTags] == 1}] 1
lassign [$cv coords [lindex $xTags 0]] xx xy
set bindScript [$cv bind $xTag <Button-1>]
check "the x carries its own action" \
    [expr {[string first "dropstep" $bindScript] >= 0}] 1
check "and it names the step it drops" \
    [expr {[string first [lindex $chipPath 0] $bindScript] >= 0}] 1
# A chip walks the chain to itself instead of opening the dialog: the dialog is
# behind the Edit stack button, and a click on the line is a way to look at what
# each search did without leaving the list.
# The first chip is the token after the operator the line starts with: tags are
# token indexes, and there is one more token now.
set chipBind [$cv bind c2 <Button-1>]
check "a chip walks the chain to itself" \
    [expr {[string first "walk" $chipBind] >= 0}] 1
# The strip's own button is a stub in this harness (it is built by hand below the
# real one), so its -command proves nothing here: the real wiring is asserted in
# tests/tcl/search_stack_clicks.tcl, where ::merged::DrawStrip built it.
# What a press on them runs is proved with a real window, where a generated
# click reaches the item under the pointer: tests/tcl/search_stack_clicks.tcl.
::merged::StripDropStep .w $chipPath
check "dropping a chip hands the shortened chain to the replay" \
    [expr {$::applied ne ""}] 1
checkEq "and one step is gone" [::stack::Count [lindex $::applied 1]] 5
::searchsets::SetStack $setId $before2
::merged::DrawStrip .w
update

puts "\n== the dialog can remove and move a row =="
set d .mergedStack
if {![winfo exists $d]} { ::stackedit::Open .w }
update
set tree $d.chain.tree
set rows [$tree children {}]
$tree selection set [lindex $rows 1]
update
check "Remove is offered for a selected step" \
    [expr {[$d.foot.remove cget -state] ne "disabled"}] 1
$d.foot.remove invoke
update
checkEq "invoking it takes the row out of the working chain" \
    [llength [$tree children {}]] 5
check "the Delete key is bound to the same" \
    [expr {[string first "RemoveStep" [bind $tree <Delete>]] >= 0}] 1
set rows [$tree children {}]
$tree selection set [lindex $rows 0]
update
check "Move down is offered on the first row" \
    [expr {[$d.foot.down cget -state] ne "disabled"}] 1
set ::stackedit::stack_($d) [::searchsets::Stack $setId]
::stackedit::Draw $d
update
set rows [$tree children {}]
$tree selection set [lindex $rows 0]
update
$d.foot.down invoke
update
checkEq "moving down puts that step second" \
    [lindex [::stack::StepOf [::stack::Get $::stackedit::stack_($d) {1}]] 1] \
    {moves {e4 e5} wb 0}

puts "\n== the dialog's rows carry the cells a click acts on =="
::stackedit::Draw $d
update
set rows [$tree children {}]
set item [lindex $rows 1]
# The operator is the tree column, so its cell is #0 and it comes first.
check "the operator cell has coordinates" \
    [expr {[llength [$tree bbox $item #0]] == 4}] 1
check "so does the NOT cell" [expr {[llength [$tree bbox $item inv]] == 4}] 1
lassign [$tree bbox $item #0] bx by bw bh
checkEq "a click on it finds the row under it" \
    [::stackedit::CellAt $tree [expr {$bx + 4}] [expr {$by + 4}]] \
    [list $item #0]
check "and the operator cell is left of the step" \
    [expr {[lindex [$tree bbox $item #0] 0] < [lindex [$tree bbox $item label] 0]}] 1
lassign [$tree bbox $item inv] ix iy iw ih
checkEq "and so does the NOT cell" \
    [::stackedit::CellAt $tree [expr {$ix + 4}] [expr {$iy + 4}]] \
    [list $item inv]

puts "\n== Apply hands the edit to the model and closes =="
set ::applied ""
$d.foot.apply invoke
update
checkEq "the edit was applied to the set" [lindex $::applied 0] $setId
check "and the dialog closed" [expr {![winfo exists $d]}] 1
rename ::stack::ApplyEdits {}
rename ::stack::ApplyEdits_real ::stack::ApplyEdits
rename ::merged::Sync {}
rename ::merged::Sync_real ::merged::Sync

destroy .w
puts "\n== a selection that is apart can be grouped =="
# Rows one and last of the chain, with the ones between them left out: the dialog
# brings the two together and wraps them, instead of asking the reader to move
# them first. The dialog was rebuilt for this section - the Apply above closed the
# one it was working on - so the chain is read from the set again; sections after
# this one rebuild it again.
set d [::stackedit::Open .w]
update
set tree $d.chain.tree
set ::stackedit::stack_($d) [::searchsets::Stack $setId]
::stackedit::Draw $d
update
set rows [$tree children {}]
set many [llength $rows]
checkEq "the chain has rows to work with" [expr {$many > 2}] 1

# Several rows move as one block: the block and the step it passes trade
# places as a whole, so the block keeps its own order.
set before [::searchsets::Stack $setId]
set firstLeaf [lindex [lindex $before 0] 2]
set secondLeaf [lindex [lindex $before 1] 2]
$tree selection set [list [lindex $rows 0] [lindex $rows 1]]
update
$d.foot.down invoke
update
set moved $::stackedit::stack_($d)
checkEq "the block passes the step below it" \
    [lindex [lindex $moved 0] 2] [lindex [lindex $before 2] 2]
checkEq "the first two are now second and third, in their order" \
    [list [lindex [lindex $moved 1] 2] [lindex [lindex $moved 2] 2]] \
    [list $firstLeaf $secondLeaf]
checkEq "and the block is still selected" [llength [$tree selection]] 2
# A selection that is not one run cannot be a block: the arrows are off, and
# Group is the control that brings the steps together.
set rows [$tree children {}]
$tree selection set [list [lindex $rows 0] [lindex $rows 2]]
update
check "arrows are off for a selection that is apart" \
    [expr {[$d.foot.down cget -state] eq "disabled"}]
check "but it can still be grouped" \
    [expr {[$d.foot.group cget -state] ne "disabled"}]
set ::stackedit::stack_($d) $before
::stackedit::Draw $d
update
set rows [$tree children {}]
$tree selection set [list [lindex $rows 0] [lindex $rows end]]
update
check "Group is offered for a selection that is apart" \
    [expr {[$d.foot.group cget -state] ne "disabled"}]
$d.foot.group invoke
update
set after [$tree children {}]
checkEq "the two rows became one group" [llength $after] [expr {$many - 1}]
check "the group is the first row" \
    [expr {[string equal [$tree item [lindex $after 0] -tags] "group"]}]
check "and it is drawn selected, so Ungroup acts on it" \
    [expr {[lindex [$tree selection] 0] eq [lindex $after 0]}]

puts "\n== RESET is drawn where the chain starts, and nowhere else =="
# The first row is the chain's base and shows no operator; a step that carries
# RESET and is moved down must not go on claiming it.
set resetStack [list [::stack::Step reset [list {} [list moves {e4} wb 0] {} 0 0]] \
    [::stack::Step and [list and {moves {Nf3} wb 0} {} 0 0]]]
set ::stackedit::stack_($d) $resetStack
::stackedit::Draw $d
update
set rows [$tree children {}]
set ops {}
foreach item $rows { lappend ops [$tree item $item -text] }
checkEq "the reset step is first, and the head shows no operator" \
    [lindex $ops 0] ""
check "and no row says RESET" \
    [expr {[lsearch -exact $ops "RESET"] < 0}] 1
$tree selection set [lindex $rows 0]
update
$d.foot.down invoke
update
set ops {}
foreach item [$tree children {}] { lappend ops [$tree item $item -text] }
checkEq "after moving it down, the new first row shows no operator either" \
    [lindex $ops 0] ""
checkEq "and the moved step joins with AND" [lindex $ops 1] "AND"
check "no row says RESET anywhere" \
    [expr {[lsearch -exact $ops "RESET"] < 0}] 1

puts "\n== two brackets are both taken out, and a drag is not a cell click =="
# Breaking a bracket splices its steps into the list around it, so every path
# after it moves: the dialog has to work from the last one, or the second
# bracket is never reached.
set twoGroups [list \
    [::stack::Group [list [::stack::Step "" [list {} [list moves {e4} wb 0] {} 0 0]] \
        [::stack::Step and [list and {moves {Nf3} wb 0} {} 0 0]]]] \
    [::stack::Group [list [::stack::Step or [list or {moves {d4} wb 0} {} 0 0]] \
        [::stack::Step and [list and {moves {c4} wb 0} {} 0 0]]]]]
set ::stackedit::stack_($d) $twoGroups
::stackedit::Draw $d
update
set rows [$tree children {}]
checkEq "the chain has two brackets" [llength $rows] 2
$tree selection set [list [lindex $rows 0] [lindex $rows 1]]
update
$d.foot.ungroup invoke
update
checkEq "ungrouping takes both brackets out" [llength [$tree children {}]] 4
set groups 0
foreach item [$tree children {}] {
    if {[string equal [$tree item $item -tags] "group"]} { incr groups }
}
checkEq "and no bracket is left" $groups 0
# A release is one script: it ends a drag, and acts on a cell only when it did
# not move a row. Two binds on the same sequence would have kept the last.
set rel [bind $tree <ButtonRelease-1>]
check "the release binding ends a drag" \
    [expr {[string first "ReleaseCell" $rel] >= 0}] 1

puts "\n== a redraw puts the keyboard back on the selected row =="
# Draw rebuilds every row, so the item that held the tree's focus is gone. The
# reader's next arrow key must move from the row the selection is on rather
# than do nothing until they click a row again.
set ::stackedit::stack_($d) [::searchsets::Stack $setId]
::stackedit::Draw $d
update
set tree $d.chain.tree
set rows [$tree children {}]
set chosen [lindex $rows 2]
$tree selection set $chosen
$tree focus $chosen
focus -force $tree
update
set chosenPath [dict get $::stackedit::path_($d) $chosen]
::stackedit::Redraw $d [list $chosenPath]
update
checkEq "the keyboard is still in the tree" [focus] $tree
set focusedItem [$tree focus]
checkEq "and the row the selection starts on has the focus" \
    [expr {$focusedItem eq "" ? "" : [dict get $::stackedit::path_($d) $focusedItem]}] \
    $chosenPath
focus -force $d.foot.apply
update
::stackedit::Redraw $d [list $chosenPath]
update
checkEq "a redraw does not take the focus from a button" [focus] $d.foot.apply

namespace eval ::ERROR { variable UserCancel 2 }

puts "\n== an Apply that leaves the dialog open keeps the dialog modal =="
# The replay runs under a progress window that takes the grab and releases it on
# its way out. A Stop or a failure leaves the dialog open, so it has to take its
# grab back once the progress window is gone; a successful Apply closes it.
if {![winfo exists $d]} { set d [::stackedit::Open .w]; update }
set ::applied ""
set ::applyDialog $d
set ::applyMode stop
rename ::stack::ApplyEdits ::stack::ApplyEdits_real
proc ::stack::ApplyEdits {args} {
    set ::applied $args
    catch { grab release $::applyDialog }
    if {$::applyMode eq "stop"} {
        return -code error -errorcode $::ERROR::UserCancel "stopped"
    }
    error "simulated backend failure"
}
checkEq "the dialog held the grab before the replay" [grab current $d] $d
$d.foot.apply invoke
update
check "a Stop leaves the dialog open" [winfo exists $d] 1
checkEq "and the dialog takes its grab back" [grab current $d] $d
set ::applyMode fail
set ::dialogs {}
$d.foot.apply invoke
update
checkEq "a failed Apply reports the error" [llength $::dialogs] 1
checkEq "and leaves the dialog holding the grab" [grab current $d] $d
rename ::stack::ApplyEdits {}
rename ::stack::ApplyEdits_real ::stack::ApplyEdits

puts "\n== a bracket's join is drawn once, before the bracket =="
# The group row carries the join; its first member leaves the operator column
# empty so the same operator is not drawn twice.
if {![winfo exists $d]} { set d [::stackedit::Open .w]; update }
set tree $d.chain.tree
set ::stackedit::stack_($d) [list [::stack::Group [list \
    [::stack::Step or [list or {moves {e4 e5} wb 0} {} 0 0]] \
    [::stack::Step and [list and {moves {Nf3} wb 0} {} 0 0]]]]]
::stackedit::Draw $d
update
set rows [$tree children {}]
set groupRow [lindex $rows 0]
checkEq "the group row carries the group's join" [$tree item $groupRow -text] "OR"
set kids [$tree children $groupRow]
checkEq "the group's first member draws no operator" [$tree item [lindex $kids 0] -text] ""
checkEq "the next member still shows its own operator" [$tree item [lindex $kids 1] -text] "AND"
checkEq "and the group's join is still its first member's in the chain" \
    [::stack::JoinOp [::stack::Get $::stackedit::stack_($d) {0}]] "or"
# A bracket that starts the chain joined with AND is the implicit join, shown
# no more than a head step's own AND is.
set ::stackedit::stack_($d) [list [::stack::Group [list \
    [::stack::Step and [list and {moves {e4 e5} wb 0} {} 0 0]] \
    [::stack::Step and [list and {moves {Nf3} wb 0} {} 0 0]]]]]
::stackedit::Draw $d
update
set groupRow [lindex [$tree children {}] 0]
checkEq "a bracket at the head joined with AND shows no operator" \
    [$tree item $groupRow -text] ""
# The chain's own head keeps an operator the reader set that is not the
# implicit AND: OR there means OR with the whole set.
set ::stackedit::stack_($d) [list \
    [::stack::Step or [list or {moves {e4 e5} wb 0} {} 0 0]] \
    [::stack::Step and [list and {moves {Nf3} wb 0} {} 0 0]]]
::stackedit::Draw $d
update
set rows [$tree children {}]
checkEq "the chain's own head still shows an operator it was given" \
    [$tree item [lindex $rows 0] -text] "OR"
# A bracket that starts another bracket repeats neither join.
set ::stackedit::stack_($d) [list \
    [::stack::Step "" [list "" {moves {d4} wb 0} {} 0 0]] \
    [::stack::Group [list \
        [::stack::Group [list \
            [::stack::Step and [list and {moves {e4 e5} wb 0} {} 0 0]] \
            [::stack::Step or [list or {moves {Nf3} wb 0} {} 0 0]]]]]]]
::stackedit::Draw $d
update
set outerRow [lindex [$tree children {}] 1]
set innerRow [lindex [$tree children $outerRow] 0]
checkEq "the outer bracket shows its join" [$tree item $outerRow -text] "AND"
checkEq "and the bracket starting inside it shows none" \
    [$tree item $innerRow -text] ""

puts "\n== an equal-order swap reads as nothing to re-run =="
set orStack [list \
    [::stack::Step "" [list "" {moves {e4 e5} wb 0} {} 0 0]] \
    [::stack::Step or [list or {moves {Nf3} wb 0} {} 0 0]] \
    [::stack::Step or [list or {moves {Nc6} wb 0} {} 0 0]]]
::searchsets::SetStack $setId $orStack
# The applied levels the counts are read from: the swapped chain keeps the
# first row's level, the final one and nothing in between.
set levels [list [list db dbfilter] [list own fx1 4] [list own fx2 7] \
    [list own fx3 9]]
::searchsets::SetLevels $setId 1 $levels
dict set ::filters $src 9
::searchsets::SetSources $setId [list [list 1 $src]]
set ::stackedit::stack_($d) [::stack::Move $orStack {2} {} 1]
::stackedit::Draw $d
update
checkEq "swapping the last two OR steps needs no replay" \
    [::stack::ReplayStart $setId $::stackedit::stack_($d)] 0
check "and the preview says nothing to re-run" \
    [expr {[string first "Nothing to re-run." [$d.side.prev.text get 1.0 end]] >= 0}] 1
checkEq "and only the leading row the swap left in place stays settled" \
    [::stackedit::Settled $d] 1
# The row the swap left where it was keeps its number, the row the swap made in
# the middle says nothing (its prefix is not the chain the set ran), and the
# last row carries the chain's result, which the swap does not change.
::stackedit::Draw $d
for {set i 0} {$i < 4} {incr i} { update }
set labels {}
foreach row [$tree children {}] {
    lappend labels [lindex [$tree item $row -values] 0]
}
checkEq "the swapped chain keeps the untouched row's count, leaves the moved row blank and ends on the result's count" $labels \
    [list "Moves: e4 e5  (4)" "Moves: Nc6" "Moves: Nf3  (9)"]
# A mixed swap still says what it re-runs.
set mixedStack [list \
    [::stack::Step "" [list "" {moves {e4 e5} wb 0} {} 0 0]] \
    [::stack::Step and [list and {moves {Nf3} wb 0} {} 0 0]] \
    [::stack::Step or [list or {moves {Nc6} wb 0} {} 0 0]]]
::searchsets::SetStack $setId $mixedStack
set ::stackedit::stack_($d) [::stack::Move $mixedStack {2} {} 1]
::stackedit::Draw $d
update
check "swapping an AND and an OR step still re-runs" \
    [expr {[string first "Re-runs" [$d.side.prev.text get 1.0 end]] >= 0}] 1

puts "\n== Apply on an equal-order swap keeps the dragged order =="
# The replay is suppressed, not the edit: pressing Apply writes the order the
# reader dragged to the set, and a reopened dialog shows that order.
set orChain [list \
    [::stack::Step "" [list "" {moves {e4 e5} wb 0} {} 0 0]] \
    [::stack::Step or [list or {moves {Nf3} wb 0} {} 0 0]] \
    [::stack::Step or [list or {moves {Nc6} wb 0} {} 0 0]]]
set orSwap [::stack::Move $orChain {2} {} 1]
::searchsets::SetStack $setId $orChain
set lv1 [sc_filter new 1]
set lv2 [sc_filter new 1]
set lv3 [sc_filter new 1]
dict set ::filters $lv1 4
dict set ::filters $lv2 7
dict set ::filters $lv3 9
::searchsets::SetLevels $setId 1 [list [list db dbfilter] \
    [list own $lv1 4] [list own $lv2 7] [list own $lv3 9]]
::searchsets::SetSources $setId [list [list 1 $lv3]]
set ::stackedit::stack_($d) $orSwap
::stackedit::Draw $d
update
$d.foot.apply invoke
update
checkEq "Apply on an equal-order swap stores the dragged order" \
    [::searchsets::Stack $setId] $orSwap
check "and the dialog closed" [expr {![winfo exists $d]}] 1
set d [::stackedit::Open .w]
update
set tree $d.chain.tree
for {set i 0} {$i < 4} {incr i} { update }
checkEq "a reopened dialog shows the swapped order" \
    $::stackedit::stack_($d) $orSwap
set labels {}
foreach row [$tree children {}] {
    lappend labels [lindex [$tree item $row -values] 0]
}
check "and its rows read in the swapped order" \
    [expr {[string match "Moves: Nc6*" [lindex $labels 1]] &&
        [string match "Moves: Nf3*" [lindex $labels 2]]}] 1

puts "\n== a drag shows what it is moving and where it lands, and is never a click =="
proc leafOps {stack} {
    set out {}
    foreach node [::stack::Leaves $stack] { lappend out [::stack::JoinOp $node] }
    return $out
}
set dragStack [list \
    [::stack::Step "" [list "" {moves {e4 e5} wb 0} {} 0 0]] \
    [::stack::Step and [list and {moves {Nf3} wb 0} {} 0 0]] \
    [::stack::Step and [list and {moves {Nc6} wb 0} {} 0 0]]]
::searchsets::SetStack $setId $dragStack
set ::stackedit::stack_($d) $dragStack
::stackedit::Draw $d
update
set rows [$tree children {}]
check "the motion binding is on the tree" \
    [expr {[string first "Motion" [bind $tree <B1-Motion>]] >= 0}] 1
check "and the pointer leaving the tree clears the drag" \
    [expr {[string first "Leave" [bind $tree <Leave>]] >= 0}] 1
# A plain click on the operator cell flips it: press and release at one point.
set rowA [lindex $rows 0]
set rowB [lindex $rows 1]
lassign [$tree bbox $rowA #0] ax ay aw ah
lassign [$tree bbox $rowB #0] bx by bw bh
set opsBefore [leafOps $::stackedit::stack_($d)]
event generate $tree <ButtonPress-1> -x [expr {$ax + 4}] -y [expr {$ay + 4}]
event generate $tree <ButtonRelease-1> -x [expr {$ax + 4}] -y [expr {$ay + 4}]
update
check "a plain click still turns the operator over" \
    [expr {[leafOps $::stackedit::stack_($d)] ne $opsBefore}] 1
# A movement under the threshold is still a click.
set rows [$tree children {}]
set rowA [lindex $rows 0]
lassign [$tree bbox $rowA #0] ax ay aw ah
set opsBefore [leafOps $::stackedit::stack_($d)]
event generate $tree <ButtonPress-1> -x [expr {$ax + 4}] -y [expr {$ay + 4}]
event generate $tree <B1-Motion> -x [expr {$ax + 5}] -y [expr {$ay + 4}]
update
check "a movement under the threshold shows no drag tag" \
    [expr {[lsearch -exact [$tree item $rowA -tags] drag] < 0}] 1
check "and no drop indicator" [expr {![winfo exists $tree.drop]}] 1
event generate $tree <ButtonRelease-1> -x [expr {$ax + 5}] -y [expr {$ay + 4}]
update
check "and still counts as a click" \
    [expr {[leafOps $::stackedit::stack_($d)] ne $opsBefore}] 1
# A real drag past the threshold marks the row and shows where it will land.
set rows [$tree children {}]
set rowA [lindex $rows 0]
set rowC [lindex $rows 2]
lassign [$tree bbox $rowA #0] ax ay aw ah
lassign [$tree bbox $rowC #0] cx cy cw ch
set opsBefore [leafOps $::stackedit::stack_($d)]
set dropY [expr {$cy + $ch - 3}]
event generate $tree <ButtonPress-1> -x [expr {$ax + 4}] -y [expr {$ay + 4}]
event generate $tree <B1-Motion> -x [expr {$cx + 4}] -y $dropY
update
check "the row being dragged carries the drag tag" \
    [expr {[lsearch -exact [$tree item $rowA -tags] drag] >= 0}] 1
check "and the drop indicator is shown" \
    [expr {[winfo exists $tree.drop] && [winfo ismapped $tree.drop]}] 1
set placeY ""
catch {
    array set placeOpts [place info $tree.drop]
    if {[info exists placeOpts(-y)]} { set placeY $placeOpts(-y) }
}
check "at the bottom edge of the row it would land on" \
    [expr {$placeY ne "" && abs($placeY - ($cy + $ch - 2)) <= 4}] \
    "y '$placeY' want near [expr {$cy + $ch - 2}]"
event generate $tree <ButtonRelease-1> -x [expr {$cx + 4}] -y $dropY
update
checkEq "the drag moved the row to the bottom" \
    [lindex [::stack::StepOf [lindex [::stack::Leaves $::stackedit::stack_($d)] 0]] 1] \
    {moves {Nf3} wb 0}
check "the drag tag is gone after release" \
    [expr {[lsearch -exact [$tree item [lindex [$tree children {}] end] -tags] drag] < 0}] 1
check "and so is the drop indicator" [expr {![winfo exists $tree.drop]}] 1
# Releasing over another row's operator cell after motion is not a click.
set ::stackedit::stack_($d) $dragStack
::stackedit::Draw $d
update
set rows [$tree children {}]
set rowA [lindex $rows 0]
set rowB [lindex $rows 1]
lassign [$tree bbox $rowA #0] ax ay aw ah
lassign [$tree bbox $rowB #0] bx by bw bh
set opsBefore [leafOps $dragStack]
event generate $tree <ButtonPress-1> -x [expr {$ax + 4}] -y [expr {$ay + 4}]
event generate $tree <B1-Motion> -x [expr {$bx + 4}] -y [expr {$by + 4}]
event generate $tree <ButtonRelease-1> -x [expr {$bx + 4}] -y [expr {$by + 4}]
update
checkEq "a drag released over another row's operator cell flips nothing" \
    [leafOps $::stackedit::stack_($d)] $opsBefore
# A drop refused because it would cross a bracket boundary is not a click either.
set grouped [list \
    [::stack::Step "" [list "" {moves {e4 e5} wb 0} {} 0 0]] \
    [::stack::Group [list \
        [::stack::Step and [list and {moves {Nf3} wb 0} {} 0 0]] \
        [::stack::Step and [list and {moves {Nc6} wb 0} {} 0 0]]]]]
set ::stackedit::stack_($d) $grouped
::searchsets::SetStack $setId $grouped
::stackedit::Draw $d
update
set rows [$tree children {}]
set outer [lindex $rows 0]
set child [lindex [$tree children [lindex $rows 1]] 0]
lassign [$tree bbox $outer #0] ax ay aw ah
lassign [$tree bbox $child #0] cx cy cw ch
set opsBefore [leafOps $grouped]
event generate $tree <ButtonPress-1> -x [expr {$ax + 4}] -y [expr {$ay + 4}]
event generate $tree <B1-Motion> -x [expr {$cx + 4}] -y [expr {$cy + 4}]
event generate $tree <ButtonRelease-1> -x [expr {$cx + 4}] -y [expr {$cy + 4}]
update
checkEq "a drop refused across a bracket boundary still flips nothing" \
    [leafOps $::stackedit::stack_($d)] $opsBefore
# Releasing back over the pressed cell after motion is not a click either.
set ::stackedit::stack_($d) $dragStack
::stackedit::Draw $d
update
set rows [$tree children {}]
set rowA [lindex $rows 0]
lassign [$tree bbox $rowA #0] ax ay aw ah
set opsBefore [leafOps $dragStack]
event generate $tree <ButtonPress-1> -x [expr {$ax + 4}] -y [expr {$ay + 4}]
event generate $tree <B1-Motion> -x [expr {$ax + 4}] -y [expr {$ay + 14}]
event generate $tree <ButtonRelease-1> -x [expr {$ax + 4}] -y [expr {$ay + 4}]
update
checkEq "a release back over the pressed cell after motion flips nothing" \
    [leafOps $::stackedit::stack_($d)] $opsBefore
# Leaving the tree removes the cues, and the release that follows is no click.
set rows [$tree children {}]
set rowA [lindex $rows 0]
set rowB [lindex $rows 1]
lassign [$tree bbox $rowA #0] ax ay aw ah
lassign [$tree bbox $rowB #0] bx by bw bh
set opsBefore [leafOps $::stackedit::stack_($d)]
event generate $tree <ButtonPress-1> -x [expr {$ax + 4}] -y [expr {$ay + 4}]
event generate $tree <B1-Motion> -x [expr {$bx + 4}] -y [expr {$by + 4}]
update
check "the drag cues are up before the pointer leaves" \
    [expr {[lsearch -exact [$tree item $rowA -tags] drag] >= 0 && [winfo exists $tree.drop]}] 1
event generate $tree <Leave>
update
check "leaving removes the drag tag" \
    [expr {[lsearch -exact [$tree item $rowA -tags] drag] < 0}] 1
check "and the drop indicator" [expr {![winfo exists $tree.drop]}] 1
event generate $tree <ButtonRelease-1> -x [expr {$ax + 4}] -y [expr {$ay + 4}]
update
checkEq "and the release after leaving flips nothing" \
    [leafOps $::stackedit::stack_($d)] $opsBefore
# A press and a release on two rows without crossing the threshold is a click
# on the release cell, not a drop: the row order stays as it was.
set ::stackedit::stack_($d) $dragStack
::searchsets::SetStack $setId $dragStack
::stackedit::Draw $d
update
set rows [$tree children {}]
set rowA [lindex $rows 0]
set rowB [lindex $rows 1]
lassign [$tree bbox $rowA #0] ax ay aw ah
lassign [$tree bbox $rowB #0] bx by bw bh
set stepsBefore {}
foreach node [::stack::Leaves $::stackedit::stack_($d)] {
    lappend stepsBefore [::stack::StepOf $node]
}
set opsBefore [leafOps $::stackedit::stack_($d)]
event generate $tree <ButtonPress-1> -x [expr {$ax + 4}] -y [expr {$ay + $ah - 1}]
event generate $tree <ButtonRelease-1> -x [expr {$ax + 4}] -y [expr {$by}]
update
set stepsAfter {}
foreach node [::stack::Leaves $::stackedit::stack_($d)] {
    lappend stepsAfter [::stack::StepOf $node]
}
checkEq "a release one row down under the drag threshold keeps the row order" \
    $stepsAfter $stepsBefore
check "and acts on the cell under the release point instead" \
    [expr {[leafOps $::stackedit::stack_($d)] ne $opsBefore}] 1
# A drag that lands the row back where it was moved nothing: the tree is not
# redrawn (the item ids stand) and the row order is unchanged.
set ::stackedit::stack_($d) $dragStack
::searchsets::SetStack $setId $dragStack
::stackedit::Draw $d
update
set rows [$tree children {}]
set rowA [lindex $rows 0]
set rowB [lindex $rows 1]
lassign [$tree bbox $rowA #0] ax ay aw ah
lassign [$tree bbox $rowB #0] bx by bw bh
set stepsBefore {}
foreach node [::stack::Leaves $::stackedit::stack_($d)] {
    lappend stepsBefore [::stack::StepOf $node]
}
event generate $tree <ButtonPress-1> -x [expr {$ax + 4}] -y [expr {$ay + 4}]
event generate $tree <B1-Motion> -x [expr {$ax + 4}] -y [expr {$by + 2}]
event generate $tree <ButtonRelease-1> -x [expr {$ax + 4}] -y [expr {$by + 2}]
update
set stepsAfter {}
foreach node [::stack::Leaves $::stackedit::stack_($d)] {
    lappend stepsAfter [::stack::StepOf $node]
}
checkEq "a drop onto the upper half of the next row leaves the order as it was" \
    $stepsAfter $stepsBefore
# A redraw would clear the selection the press made on the pressed row.
checkEq "and a drop that moved nothing is not redrawn: the selection stays on the pressed row" \
    [$tree selection] $rowA
# The indicator for a drop below an expanded bracket stands below its last
# child, not below the bracket's header.
set grouped [list \
    [::stack::Step "" [list "" {moves {e4 e5} wb 0} {} 0 0]] \
    [::stack::Group [list \
        [::stack::Step and [list and {moves {Nf3} wb 0} {} 0 0]] \
        [::stack::Step and [list and {moves {Nc6} wb 0} {} 0 0]]]]]
set ::stackedit::stack_($d) $grouped
::searchsets::SetStack $setId $grouped
::stackedit::Draw $d
update
set rows [$tree children {}]
set outer [lindex $rows 0]
set header [lindex $rows 1]
set lastChild [lindex [$tree children $header] end]
lassign [$tree bbox $outer #0] ax ay aw ah
lassign [$tree bbox $header #0] hx hy hw hh
lassign [$tree bbox $lastChild #0] cx cy cw ch
event generate $tree <ButtonPress-1> -x [expr {$ax + 4}] -y [expr {$ay + 4}]
event generate $tree <B1-Motion> -x [expr {$hx + 4}] -y [expr {$hy + $hh / 2 + 2}]
update
set placeY ""
catch {
    array set placeOpts [place info $tree.drop]
    if {[info exists placeOpts(-y)]} { set placeY $placeOpts(-y) }
}
check "dropping below an expanded bracket draws the indicator under its last child" \
    [expr {$placeY ne "" && abs($placeY - ($cy + $ch - 2)) <= 4}] \
    "y '$placeY' want near [expr {$cy + $ch - 2}] under the last child"
event generate $tree <ButtonRelease-1> -x [expr {$hx + 4}] -y [expr {$hy + $hh / 2 + 2}]
update
# A collapsed bracket hides its children: they are still rows of the chain, but
# they have no box, and the drop below the visible list must not be measured
# against a hidden row.
set ::stackedit::stack_($d) $grouped
::searchsets::SetStack $setId $grouped
::stackedit::Draw $d
update
set rows [$tree children {}]
set outer [lindex $rows 0]
set header [lindex $rows 1]
$tree item $header -open 0
update
lassign [$tree bbox $outer #0] ax ay aw ah
lassign [$tree bbox $header #0] hx hy hw hh
set belowY [expr {$hy + $hh + 8}]
checkEq "the drop target below a collapsed bracket is the end of its list" \
    [lindex [::stackedit::DropTarget $d [expr {$ax + 4}] $belowY $outer] 0] 1
event generate $tree <ButtonPress-1> -x [expr {$ax + 4}] -y [expr {$ay + 4}]
event generate $tree <B1-Motion> -x [expr {$ax + 4}] -y $belowY
update
check "and the indicator stands on the collapsed bracket's header" \
    [expr {[winfo exists $tree.drop] && [winfo ismapped $tree.drop]}] 1
event generate $tree <ButtonRelease-1> -x [expr {$ax + 4}] -y $belowY
update
checkEq "so releasing there moves the row after the bracket" \
    [lindex [::stack::StepOf [lindex [::stack::Leaves $::stackedit::stack_($d)] 0]] 1] \
    {moves {Nf3} wb 0}

puts "\n== the row style follows the theme's colours, not only its name =="
# A theme can be re-made under the same name with other colours; the style is
# keyed on the colours it derived, so the next call writes the new ones.
rename ::merged::StripColors ::merged::StripColors_real
proc ::merged::StripColors {} {
    return [list "#ffffff" "#000000" $::tstChip "#808080" "#666666" $::tstAccent]
}
set ::tstChip "#112233"
set ::tstAccent "#445566"
::stackedit::Style
set firstBg [ttk::style lookup StackRow.Treeview -background]
set firstSel [ttk::style lookup StackRow.Treeview -selectbackground]
checkEq "the row style takes the theme's list colour" $firstBg $::tstChip
checkEq "and its selection colour" $firstSel $::tstAccent
set ::tstChip "#778899"
set ::tstAccent "#aabbcc"
::stackedit::Style
checkEq "a colour change under the same theme name rewrites the background" \
    [ttk::style lookup StackRow.Treeview -background] $::tstChip
checkEq "and the selection colour" \
    [ttk::style lookup StackRow.Treeview -selectbackground] $::tstAccent
rename ::merged::StripColors {}
rename ::merged::StripColors_real ::merged::StripColors
::stackedit::Style

puts "\n== the dialog opens without draining a pending idle chain =="
# The app keeps rescheduling idle work (game list rows, merged sync). Opening
# the dialog ran update idletasks, which ran the whole backlog before a widget
# was built: the click waited for every chunk. Each chunk here burns 10 ms and
# re-arms itself the way the app's idle chains do.
if {[winfo exists $d]} { destroy $d }
set ::idleChunksLeft 0
proc idleChunk {} {
    if {$::idleChunksLeft <= 0} { return }
    incr ::idleChunksLeft -1
    set until [expr {[clock milliseconds] + 10}]
    while {[clock milliseconds] < $until} {}
    if {$::idleChunksLeft > 0} { after idle idleChunk }
    set ::idleChainDone [expr {$::idleChunksLeft <= 0}]
    return
}
set fastChain [list \
    [::stack::Step "" [list "" {moves {e4 e5} wb 0} {} 0 0]] \
    [::stack::Step and [list and {moves {Nf3} wb 0} {} 0 0]] \
    [::stack::Step and [list and {moves {Nc6} wb 0} {} 0 0]]]
::searchsets::SetStack $setId $fastChain
set ::idleChunksLeft 25
set ::idleChainDone 0
after idle idleChunk
set openStart [clock milliseconds]
set d [::stackedit::Open .w]
set openMs [expr {[clock milliseconds] - $openStart}]
check "opening the dialog does not drain the idle queue" \
    [expr {$openMs < 50}] "took ${openMs} ms"
check "and the pending chain was not touched" \
    [expr {$::idleChunksLeft == 25}] "left $::idleChunksLeft"
check "and the dialog is built" [winfo exists .mergedStack] 1
checkEq "and the dialog holds its grab as soon as it opens" [grab current $d] $d
# The rows are drawn on a timer, ahead of the pending idle work. Tk drains a
# rescheduling idle chain in one pass once it starts, so the test records how
# many chunks were left when Draw ran rather than waiting on another timer.
set ::drawChunks -1
set ::drawGen -1
rename ::stackedit::Draw ::stackedit::Draw_real
proc ::stackedit::Draw {d} {
    set ::drawChunks $::idleChunksLeft
    ::stackedit::Draw_real $d
    # The new draw starts its own count queue: the previous dialog's timers
    # still run and must not be taken for a count arriving on this draw.
    set ::drawGen $::stackedit::gen_($d)
    set ::countChunks -1
    return
}
set ::countChunks -1
rename ::stackedit::CountNext ::stackedit::CountNext_real
proc ::stackedit::CountNext {args} {
    lassign $args d leaf gen
    if {$::countChunks < 0 && $gen == $::drawGen &&
        [info exists ::stackedit::gen_($d)] && $::stackedit::gen_($d) == $gen} {
        set ::countChunks $::idleChunksLeft
    }
    return [::stackedit::CountNext_real {*}$args]
}
set ::mappedDone 0
after 1 [list set ::mappedDone 1]
vwait ::mappedDone
checkEq "the dialog is mapped while the idle chain is still pending" \
    [winfo viewable $d] 1
check "and the map did not drain the pending chain" \
    [expr {$::idleChunksLeft > 0}] "left $::idleChunksLeft"
if {$::drawChunks < 0} {
    busyWait 5
    vwait ::drawChunks
}
check "the rows are drawn while the idle chain is still pending" \
    [expr {$::drawChunks > 0}] "chunks left at Draw: $::drawChunks"
set rowCount [llength [$d.chain.tree children {}]]
checkEq "and it is the whole chain" $rowCount [::stack::Count $fastChain]
# The first count is read on its own timer, still ahead of the idle chain.
if {$::countChunks < 0} {
    busyWait 5
    vwait ::countChunks
}
check "the counts start arriving before the chain finishes" \
    [expr {[llength $::stackedit::counts_($d)] > 0 && $::countChunks > 0}] \
    "counts [llength $::stackedit::counts_($d)] chunks $::countChunks"
# Let the chain finish before moving on.
while {!$::idleChainDone} { update }
checkEq "the chain finished without disturbing the dialog" \
    [llength [$d.chain.tree children {}]] $rowCount
checkEq "and the dialog took its grab once mapped" [grab current $d] $d
rename ::stackedit::Draw {}
rename ::stackedit::Draw_real ::stackedit::Draw
rename ::stackedit::CountNext {}
rename ::stackedit::CountNext_real ::stackedit::CountNext

puts "\n$::checks checks, $::fails failures"
exit [expr {$::fails ? 1 : 0}]
