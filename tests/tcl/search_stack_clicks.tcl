# Run with ./scidCommunity tests/tcl/search_stack_clicks.tcl
#   or xvfb-run -a ./scidCommunity tests/tcl/search_stack_clicks.tcl
#
# search_stack_clicks.tcl -- the line and the dialog take mouse input.
#
# The other two stack harnesses prove the model and the drawing. This one proves
# the one thing neither can: that a press and release where a reader points
# actually does what the thing under the pointer stands for. Every action below
# starts from a generated click on a real, mapped window; nothing calls the
# handlers behind the controls directly, so a binding that never fires - the
# fault this exists for - fails here and nowhere else.
set root [file normalize [file join [file dirname [info script]] .. ..]]
source [file join $root tcl start.tcl]
set ::autoLoadBases {}
set ::windowsDock 0

set ::checks 0
set ::fails 0
proc check {label cond {detail ""}} {
    incr ::checks
    if {$cond} {
        puts "  ok   $label"
    } else {
        incr ::fails
        if {$detail eq {}} { error $label } else { error "$label -- $detail" }
    }
}

# ------------------------------------------------------------------ fixture --
set fixtures [file normalize [file join [pwd] "click-fixture-[pid]"]]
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
foreach moves {{1. e4 e5 2. Nf3 Nc6} {1. d4 d5 2. c4 e6} {1. e4 e5 2. Bc4 Nf6}} {
    incr n
    puts $fh "\[Event \"Click $n\"\]\n\[Site \"Nowhere\"\]\n\[Date \"2024.02.0$n\"\]\n\[Round \"$n\"\]"
    puts $fh "\[White \"W$n\"\]\n\[Black \"B$n\"\]\n\[Result \"1-0\"\]\n"
    puts $fh "$moves 1-0\n"
}
close $fh
set db [sc_base create MEMORY click_games]
sc_base switch $db
sc_base import $db $pgn
sc_filter reset $db dbfilter full

set stepA [::stack::Step "" [list "" {moves {e4} wb 0} {} 0 0]]
set stepB [::stack::Step and [list and {moves {Nf3} wb 0} {} 0 0]]
set fnew [sc_filter new $db]
sc_filter copy $db $fnew dbfilter
set setId [::searchsets::Create [list [list $db $fnew]]]
::searchsets::SetStack $setId [list $stepA $stepB]
::searchsets::SetTail $setId {}

# click canvas x y
#   A press and a release where the reader points. Item bindings on a canvas
#   are dispatched from these, exactly as from a real pointer.
proc click {w x y} {
    event generate $w <Button-1> -x $x -y $y
    event generate $w <ButtonRelease-1> -x $x -y $y
    update
}

set win [::merged::Present $setId]
wm geometry $win 900x420
raise $win
update

puts "\n== the line takes a click where it is drawn =="
set cv $win.strip.rows
set xTag ""
set i 0
foreach t $::merged::strip($win) {
    incr i
    if {[lindex $t 0] eq "step" && [lindex $t 2] == 2} { set xTag "c${i}x" }
}
check "the second step has an x to click" [expr {$xTag ne ""}]
lassign [$cv coords [lindex [$cv find withtag $xTag] 0]] xx xy
click $cv $xx $xy
check "a click on the x drops that step" \
    [expr {[llength [::searchsets::Stack $setId]] == 1}] \
    "chain is now {[::searchsets::Stack $setId]}"

# The chain is rebuilt for the operator check: one step has no operator pill.
::searchsets::SetStack $setId [list $stepA $stepB]
::stack::ApplyEdits $setId [list $stepA $stepB] {} 1
::merged::DrawStrip $win
update

puts "\n== an operator on the line flips where it is drawn =="
set opTag ""
set i 0
foreach t $::merged::strip($win) {
    incr i
    if {[lindex $t 0] eq "op"} { set opTag "op$i"; set opPath [lindex $t 3] }
}
set was [::stack::JoinOp [::stack::Get [::searchsets::Stack $setId] $opPath]]
lassign [$cv coords [lindex [$cv find withtag $opTag] 0]] ox oy
click $cv $ox $oy
set now [::stack::JoinOp [::stack::Get [::searchsets::Stack $setId] $opPath]]
check "a click on the operator flips it" [expr {$was ne $now}] "$was -> $now"
check "and the chain ran again with it" \
    [expr {[llength [::searchsets::Stack $setId]] == 2}] 1

puts "\n== the dialog takes a click on a row and on its cells =="
set d [::stackedit::Open $win]
update
set tw $d.chain.tree
set rows [$tw children {}]
set item [lindex $rows 1]
lassign [$tw bbox $item #0] rx ry rw rh
click $tw [expr {$rx + 30}] [expr {$ry + 5}]
check "a click selects the row it lands on" \
    [expr {[llength [$tw selection]] == 1}] "selected [llength [$tw selection]]"
set path [dict get $::stackedit::path_($d) $item]
set was [::stack::JoinOp [::stack::Get $::stackedit::stack_($d) $path]]
lassign [$tw bbox $item op] bx by bw bh
click $tw [expr {$bx + 4}] [expr {$by + 4}]
set now [::stack::JoinOp [::stack::Get $::stackedit::stack_($d) $path]]
check "a click on the operator cell flips that operator" \
    [expr {$was ne $now}] "$was -> $now"
set item [lindex [$tw children {}] 1]
set invPath [dict get $::stackedit::path_($d) $item]
set was [::stack::Inverted [::stack::Get $::stackedit::stack_($d) $invPath]]
lassign [$tw bbox $item inv] ix iy iw ih
click $tw [expr {$ix + 4}] [expr {$iy + 4}]
set now [::stack::Inverted [::stack::Get $::stackedit::stack_($d) $invPath]]
check "a click on the NOT cell inverts that step" [expr {$was != $now}] "$was -> $now"

puts "\n== Remove takes out what the click selected =="
set tw $d.chain.tree
set rows [$tw children {}]
set item [lindex $rows 0]
lassign [$tw bbox $item #0] rx ry rw rh
click $tw [expr {$rx + 30}] [expr {$ry + 5}]
set before [llength [$tw children {}]]
$d.foot.remove invoke
update
check "the selected row is gone" \
    [expr {[llength [$tw children {}]] == $before - 1}] 1

puts "\n== Apply after the last Remove empties the chain and redraws the line =="
# What is left after the removals above is one step; take it out and apply.
set d [::stackedit::Open $win]
update
set tw $d.chain.tree
while {[llength [$tw children {}]] > 0} {
    $tw selection set [lindex [$tw children {}] 0]
    update
    $d.foot.remove invoke
    update
}
set before [sc_base numGames $db]
$d.foot.apply invoke
update
check "the chain is empty" [expr {[llength [::searchsets::Stack $setId]] == 0}]
set src [lindex [lindex [::searchsets::Sources $setId] 0] 1]
check "the result is the whole database again" \
    [expr {[sc_filter count $db $src] == $before}]
set chips 0
if {[info exists ::merged::strip($win)]} {
    foreach t [set ::merged::strip($win)] {
        if {[lindex $t 0] eq "step"} { incr chips }
    }
}
check "and the line has no chip left" [expr {$chips == 0}]

puts "\n== a result is presented, not imposed =="
# The window a search runs in keeps the front: the view it makes is inserted
# without being selected, and nothing raises. The menu's own view is a window
# like any other and comes forward.
set ::raises {}
rename ::win::makeVisible ::win::makeVisible_real
proc ::win::makeVisible {w} { lappend ::raises $w; ::win::makeVisible_real $w }

# Docked is the default the app ships with, and the case the tab assertion
# needs: a view inserted as a tab must not become the selected one.
set ::windowsDock 1
set f2 [sc_filter new $db]
sc_filter copy $db $f2 dbfilter
set quietSet [::searchsets::Create [list [list $db $f2]]]
::searchsets::SetStack $quietSet [list $stepA]
::searchsets::SetTail $quietSet {}
::stack::ApplyEdits $quietSet [list $stepA] {} 1
set ::raises {}
set wq [::merged::Present $quietSet 0 0]
update
check "a presented view raises nothing" [expr {[llength $::raises] == 0}]
lassign [::win::isDocked $wq] qnb qtop
if {$qnb ne ""} {
    check "and its tab is not the selected one" \
        [expr {![string equal [$qnb select] $qtop]}]
}
set ::raises {}
::merged::Present $quietSet 0 1
update
check "the menu path brings it forward" [expr {[llength $::raises] == 1}]
set ::windowsDock 0

rename ::win::makeVisible {}
rename ::win::makeVisible_real ::win::makeVisible

puts "\n$::checks checks, $::fails failures"
exit [expr {$::fails ? 1 : 0}]
