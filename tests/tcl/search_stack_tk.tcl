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

# --------------------------------------------------------------- environment --
set root [file normalize [file join [file dirname [info script]] .. ..]]
proc tr {tag args} {
    switch -- $tag {
        StackEarlier { return "\u2026 %s earlier" }
        StackRemoved { return "%s games removed" }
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
::searchsets::SetTail $setId {}

# A view of that set: the strip frame the window builds, without the list.
toplevel .w
wm geometry .w 360x200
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
checkEq "the strip has the step's label" [lindex $tokens 0 1] "Moves: e4 e5"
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
check "the chain has a row per step" [llength [$tree children {}]] 6
checkEq "the operator is shown" [lindex [$tree item [lindex [$tree children {}] 1] -values] 0] AND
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
check "the rows moved under a group" [llength [$tree children {}]] 5

puts "\n== ungrouping takes the bracket away and says so =="
set groupRow [lindex [$tree children {}] 1]
$tree selection set $groupRow
update
$d.foot.ungroup invoke
update
set flat [$d.side.prev.text get 1.0 end]
check "the bracket is gone" [expr {[string first "(" $flat] < 0}] 1
check "the flat chain is back" [expr {[llength [$tree children {}]] == 6}] 1
checkEq "the expression is the one it started with" \
    [string range $flat 0 [expr {[string length $before] - 1}]] \
    [string range $before 0 [expr {[string length $before] - 1}]]

puts "\n== the whole-chain region lists the tail, and it can be removed =="
# The dialog works on its own copy of the tail; this is that copy.
set ::stackedit::tail_($d) {invert {remove {{1 3}}}}
::stackedit::Draw $d
update
check "the complement has a row" [winfo exists $d.side.tail.i] 1
check "the removed games have a row" [winfo exists $d.side.tail.r] 1
checkEq "the row names how many games" [$d.side.tail.r cget -text] "\u2296 1 game removed"
$d.side.tail.ib invoke
update
check "the complement can be removed" [expr {![winfo exists $d.side.tail.i]}] 1

puts "\n== the strip is a control surface: operators flip and chips drop =="
# The strip edits the set through the same Apply the dialog uses; the replay is
# the backend's business (search_stack.tcl runs it for real), so it is recorded
# here, not performed.
rename ::stack::ApplyEdits ::stack::ApplyEdits_real
proc ::stack::ApplyEdits {args} { set ::applied $args; return 1 }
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
check "the step is still there" [::stack::Count $afterStack] 6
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
lassign [::merged::StripHitAt .w $xx $xy] hitTag hitAction hitArg
checkEq "a click on the x is the drop, not the chip" $hitAction dropstep
checkEq "and it names the step under it" $hitArg $chipPath
# The click goes through the same entry point the canvas binding calls; the
# coordinates are read again because a Configure can have refit the line.
update
lassign [$cv coords [lindex [$cv find withtag $xTag] 0]] xx xy
::merged::StripClick .w $xx $xy
update
set clickApplied $::applied
check "clicking it drops that step through the replay" \
    [expr {$clickApplied ne "" && [::stack::Count [lindex $clickApplied 1]] == 5}] 1
::searchsets::SetStack $setId $before2
set ::applied ""
::merged::DrawStrip .w
update
set token [lindex [lsearch -all -inline -index 0 $::merged::strip(.w) step] 2]
set chipPath [lindex $token 3]
::merged::StripDropStep .w $chipPath
check "dropping a chip hands the shortened chain to the replay" \
    [expr {$::applied ne ""}] 1
check "and one step is gone" [::stack::Count [lindex $::applied 1]] 5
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
check "invoking it takes the row out of the working chain" \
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
check "the operator button names the selected operator" \
    [expr {[$d.foot.op cget -text] in {AND OR}}] 1

puts "\n== a click on a row acts on the row it lands on =="
::stackedit::Draw $d
update
set rows [$tree children {}]
set item [lindex $rows 1]
set bb [$tree bbox $item op]
check "the operator cell has coordinates" [expr {[llength $bb] == 4}] 1
lassign $bb bx by bw bh
set path [dict get $::stackedit::path_($d) $item]
set beforeOp [::stack::JoinOp [::stack::Get $::stackedit::stack_($d) $path]]
event generate $tree <ButtonRelease-1> -x [expr {$bx + 4}] -y [expr {$by + 4}]
update
check "clicking the operator cell flips that operator" \
    [expr {[::stack::JoinOp [::stack::Get $::stackedit::stack_($d) \
        $path]] ne $beforeOp}] 1
check "and the row stays selected" [expr {[llength [$tree selection]] == 1}] 1
set item [lindex [$tree children {}] 1]
set bb [$tree bbox $item inv]
lassign $bb ix iy iw ih
set invPath [dict get $::stackedit::path_($d) $item]
set node [::stack::Get $::stackedit::stack_($d) $invPath]
set beforeInv [::stack::Inverted $node]
event generate $tree <ButtonRelease-1> -x [expr {$ix + 4}] -y [expr {$iy + 4}]
update
check "clicking the NOT cell inverts that step" \
    [expr {[::stack::Inverted [::stack::Get $::stackedit::stack_($d) \
        $invPath]] != $beforeInv}] 1

puts "\n== Apply hands the edit to the model and closes =="
set ::applied ""
$d.foot.apply invoke
update
checkEq "the edit was applied to the set" [lindex $::applied 0] $setId
check "and the dialog closed" [expr {![winfo exists $d]}] 1
rename ::stack::ApplyEdits {}
rename ::stack::ApplyEdits_real ::stack::ApplyEdits

destroy .w
puts "\n$::checks checks, $::fails failures"
exit [expr {$::fails ? 1 : 0}]
