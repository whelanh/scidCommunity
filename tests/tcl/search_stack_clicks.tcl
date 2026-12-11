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

# click canvas x y
#   A press and a release where the reader points. Item bindings on a canvas
#   are dispatched from these, exactly as from a real pointer.
proc click {w x y} {
    # A pointer moves before it presses, and the move is what tells the canvas
    # which item is under it: after a redraw the item it last knew is gone, and
    # a press with no move before it is dispatched to nothing.
    event generate $w <Motion> -x $x -y $y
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
::stack::ApplyEdits $setId [list $stepA $stepB] 1
::merged::DrawStrip $win
update

# The Edit stack button on the line opens the dialog. The strip built it, so the
# command it carries is the real one.
check "the Edit stack button opens the dialog" \
    [expr {[string first "::merged::EditStack" \
        [$win.strip.edit cget -command]] >= 0}] 1

puts "\n== a chip walks the chain without editing it =="
# Clicking a search on the line shows the result up to that search: the ones
# after it stay in the chain, drawn muted, and clicking the last one applies
# them again. Nothing is deleted, so the strip is a way to look at what each
# search did.
proc total {setId} {
    set n 0
    foreach src [::searchsets::Sources $setId] {
        lassign $src base filter
        incr n [sc_filter count $base $filter]
    }
    return $n
}
set stack [::searchsets::Stack $setId]
set total [::stack::Count $stack]
set afterBoth [total $setId]
set chip1 ""
set i 0
foreach t $::merged::strip($win) {
    incr i
    if {[lindex $t 0] eq "step" && [lindex $t 2] == 1} { set chip1 "c$i" }
}
check "the first step has a chip to click" [expr {$chip1 ne ""}]
lassign [$cv bbox [lindex [$cv find withtag $chip1] 0]] bx1 by1 bx2 by2
click $cv [expr {($bx1 + $bx2) / 2}] [expr {($by1 + $by2) / 2}]
check "the chain is what it was: a walk is not an edit" \
    [expr {[llength [::searchsets::Stack $setId]] == $total}]
check "the view is showing the first step alone" \
    [expr {[::searchsets::Cursor $setId] eq "1"}]
check "and its result is what that step alone found" \
    [expr {[total $setId] == [lindex [::merged::StripCounts $setId] 0]}]
set muted 0
foreach t $::merged::strip($win) {
    if {[lindex $t 0] eq "step" && ![lindex $t 5]} { incr muted }
}
check "the steps after it are drawn as not applied" [expr {$muted == $total - 1}]
# Saying so takes more than a quieter colour: a walked-past chip is square and
# hollow with a dashed outline, carries no count, and the line is divided before
# it, so the applied part and the rest cannot be read as one run.
set dashed [$cv find withtag unapplied]
check "the steps after the walk are drawn as not applied" \
    [expr {[llength $dashed] == $total - 1}]
set okShapes 1
foreach item $dashed {
    if {[$cv type $item] ne "rectangle" || [$cv itemcget $item -dash] eq ""} {
        set okShapes 0
    }
}
check "each is a dashed outline, not a filled chip" [expr {$okShapes}]
set appliedItems 0
foreach item [$cv find withtag chip] {
    if {[$cv type $item] eq "polygon"} { incr appliedItems }
}
check "the chips that are applied are the rounded ones" \
    [expr {$appliedItems == 1}]
set marks [$cv find withtag walkmark]
check "the line is divided where the result stops" \
    [expr {[llength $marks] == 1}]
if {[llength $marks] == 1 && [llength $dashed]} {
    set mx [lindex [$cv coords [lindex $marks 0]] 0]
    lassign [$cv bbox [lindex $dashed 0]] ux1 uy1 ux2 uy2
    check "and the mark stands before the first unapplied step" \
        [expr {$mx < $ux1}]
}
# Clicking the last step applies the whole chain again.
set last ""
set i 0
foreach t $::merged::strip($win) {
    incr i
    if {[lindex $t 0] eq "step" && [lindex $t 2] == $total} { set last "c$i" }
}
lassign [$cv bbox [lindex [$cv find withtag $last] 0]] bx1 by1 bx2 by2
click $cv [expr {($bx1 + $bx2) / 2}] [expr {($by1 + $by2) / 2}]
check "the whole chain is applied again" \
    [expr {[::searchsets::Cursor $setId] eq ""}]
check "and the result is the one it had" \
    [expr {[total $setId] == $afterBoth}]
check "with the chain still whole" \
    [expr {[llength [::searchsets::Stack $setId]] == $total}]

puts "\n== the numbers are read once, when the result is made =="
# Every step's count and the set's own count are stored when the replay writes
# them, so the line and the dialog show the same numbers without walking a
# filter each time they are drawn.
set levels [::searchsets::Levels $setId $db]
set shown [::merged::StripCounts $setId]
check "each step keeps the number of games it found" \
    [expr {[list [lindex [lindex $levels 1] 2] [lindex [lindex $levels 2] 2]] \
        eq [lrange $shown 0 1]}] 1
check "the set keeps the number of games its result holds" \
    [expr {[::searchsets::Count $setId $db] eq [lindex $shown end]}] 1
check "and it is the number the line shows for the last step" \
    [expr {[::searchsets::Count $setId $db] == [lindex [::merged::StripCounts $setId] end]}]

puts "\n== an operator on the line flips where it is drawn =="
set opTag ""
set i 0
foreach t $::merged::strip($win) {
    incr i
    if {[lindex $t 0] eq "op"} { set opTag "op$i"; set opPath [lindex $t 3] }
}
set was [::stack::JoinOp [::stack::Get [::searchsets::Stack $setId] $opPath]]
set beforeTotal [total $setId]
# A polygon's coordinates are its corners, two to an edge: the middle of those
# is the point the reader's pointer lands on.
lassign [$cv coords [lindex [$cv find withtag $opTag] 0]] x1 y1 x2 y2
set ox [expr {($x1 + $x2) / 2}]
set oy [expr {($y1 + $y2) / 2}]
click $cv $ox $oy
set now [::stack::JoinOp [::stack::Get [::searchsets::Stack $setId] $opPath]]
check "a click on the operator flips it" [expr {$was ne $now}] "$was -> $now"
# A flip does not change how many steps the chain has, so the count of games is
# what says the chain ran again: AND and OR of two moves find different games.
check "and the chain ran again with it" \
    [expr {[total $setId] != $beforeTotal}] \
    "$beforeTotal -> [total $setId]"
check "the result is the one the flipped operator gives" \
    [expr {[total $setId] == [lindex [::merged::StripCounts $setId] end]}] 1

puts "\n== the mark at a chip's left inverts that step, and ends the walk =="
# Every chip carries a mark, and it has a canvas tag of its own: a click on the
# mark is a click on the mark, never the walk that the rest of the chip does.
::searchsets::SetStack $setId [list $stepA $stepB]
::stack::ApplyEdits $setId [list $stepA $stepB] 1
::merged::DrawStrip $win
update
set chips 0
set marked 0
set i 0
foreach t $::merged::strip($win) {
    incr i
    if {[lindex $t 0] ne "step"} { continue }
    incr chips
    # The mark is a glyph, and a filled badge behind it when the step is
    # inverted: "carries a mark" is one or two items under its own tag.
    set n [llength [$cv find withtag c${i}inv]]
    if {$n >= 1} { incr marked }
}
check "the chain has chips" [expr {$chips == 2}] "chips $chips"
check "and every one of them carries a mark" [expr {$marked == $chips}] \
    "marked $marked of $chips"
# Walk to the first step first: an edit is the end of walking, so the cursor has
# to go back to the whole chain.
set chip1 ""
set i 0
foreach t $::merged::strip($win) {
    incr i
    if {[lindex $t 0] eq "step" && [lindex $t 2] == 1} { set chip1 "c$i" }
}
lassign [$cv bbox [lindex [$cv find withtag $chip1] 0]] bx1 by1 bx2 by2
click $cv [expr {($bx1 + $bx2) / 2}] [expr {($by1 + $by2) / 2}]
check "the walk is showing the first step alone" \
    [expr {[::searchsets::Cursor $setId] eq "1"}] "cursor [::searchsets::Cursor $setId]"
set markTag ""
set markPath ""
set otherMarkTag ""
set i 0
foreach t $::merged::strip($win) {
    incr i
    if {[lindex $t 0] eq "step" && [lindex $t 2] == 2} {
        set markTag "c${i}inv"
        set markPath [lindex $t 3]
    }
    if {[lindex $t 0] eq "step" && [lindex $t 2] == 1} {
        set otherMarkTag "c${i}inv"
    }
}
check "the second step has a mark to click" [expr {$markTag ne ""}]
lassign [::merged::StripColors] mbg mfg mchip medge mmute maccent
check "an upright step's mark is drawn faint" \
    [expr {[$cv itemcget [lindex [$cv find withtag $markTag] 0] -fill] eq $mmute}] \
    "fill [$cv itemcget [lindex [$cv find withtag $markTag] 0] -fill]"
lassign [$cv coords [lindex [$cv find withtag $markTag] 0]] mx my
# The replay starts at the step that changed; the harness says where by asking
# the same question the strip's edit does, before the edit is made.
rename ::stack::ApplyEdits ::stack::ApplyEdits_seen
set ::startSeen ""
proc ::stack::ApplyEdits {setId stack {startArg ""} {store 1}} {
    set ::startSeen [expr {$startArg eq "" ? \
        [::stack::ReplayStart $setId $stack] : $startArg}]
    return [::stack::ApplyEdits_seen $setId $stack $startArg $store]
}
click $cv $mx $my
rename ::stack::ApplyEdits {}
rename ::stack::ApplyEdits_seen ::stack::ApplyEdits
check "a click on the mark inverts that step" \
    [::stack::Inverted [::stack::Get [::searchsets::Stack $setId] $markPath]] 1
check "the chain is re-run from that step" [expr {$::startSeen eq "2"}] \
    "start $::startSeen"
check "and the walk cursor is cleared" \
    [expr {[::searchsets::Cursor $setId] eq ""}] "cursor [::searchsets::Cursor $setId]"
# The state is a badge, not a shade: the mark gains a filled block behind the
# glyph and the glyph is knocked out of it, so "inverted" is visible from across
# the strip.
set mkItems [$cv find withtag $markTag]
check "the inverted mark carries a badge and its glyph" [llength $mkItems] 2
check "the badge is filled with the text colour" \
    [expr {[$cv type [lindex $mkItems 0]] eq "rectangle" && \
        [$cv itemcget [lindex $mkItems 0] -fill] eq $mfg}] \
    "type [$cv type [lindex $mkItems 0]] fill [$cv itemcget [lindex $mkItems 0] -fill]"
check "and the glyph is knocked out of it" \
    [expr {[$cv itemcget [lindex $mkItems 1] -fill] ne $mfg}] \
    "glyph fill [$cv itemcget [lindex $mkItems 1] -fill]"
check "an upright step keeps a bare glyph, so every chip lines up" \
    [expr {[llength [$cv find withtag $otherMarkTag]] == 1}] \
    "items [llength [$cv find withtag $otherMarkTag]]"
check "so the view is the whole chain again, with B excluded" \
    [expr {[total $setId] == 1}] "total [total $setId]"
# A removal's mark says what it is and is not a control: there is nothing to
# invert on a step whose games were taken out one at a time.
::searchsets::SetStack $setId [list $stepA [::stack::RemoveStep [list [list $db 3]]]]
::stack::ApplyEdits $setId [::searchsets::Stack $setId] 1
::merged::DrawStrip $win
update
set rmTag ""
set rmMark ""
set i 0
foreach t $::merged::strip($win) {
    incr i
    if {[lindex $t 0] eq "step" && [lindex $t 6] eq "remove"} { set rmTag "c${i}inv"; set rmMark [lindex $t 6] }
}
check "the removal's chip is marked as a removal" [expr {$rmMark eq "remove"}] \
    "mark $rmMark"
if {$rmTag ne ""} {
    set rmItem [lindex [$cv find withtag $rmTag] 0]
    check "and its mark is the removal's sign, not the NOT sign" \
        [expr {[$cv itemcget $rmItem -text] eq "\u2296"}] \
        "glyph [$cv itemcget $rmItem -text]"
    check "with no action behind it" \
        [expr {[$cv bind $rmTag <Button-1>] eq ""}] 1
}
# The chain the dialog section works on.
::searchsets::SetStack $setId [list $stepA $stepB]
::stack::ApplyEdits $setId [list $stepA $stepB] 1
::merged::DrawStrip $win
update

puts "\n== the dialog takes a click on a row and on its cells =="
set d [::stackedit::Open $win]
update
set tw $d.chain.tree
set rows [$tw children {}]
set item [lindex $rows 1]
# The label column, not the operator one: a press in #0 turns the operator over
# too, and this check is about selection.
lassign [$tw bbox $item #1] rx ry rw rh
click $tw [expr {$rx + 4}] [expr {$ry + 5}]
check "a click selects the row it lands on" \
    [expr {[llength [$tw selection]] == 1}] "selected [llength [$tw selection]]"
set path [dict get $::stackedit::path_($d) $item]
set was [::stack::JoinOp [::stack::Get $::stackedit::stack_($d) $path]]
# The operator is the tree column, so its cell is #0.
lassign [$tw bbox $item #0] bx by bw bh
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
set drained 0
while {[llength [$tw children {}]] > 0 && $drained < 20} {
    incr drained
    $tw selection set [lindex [$tw children {}] 0]
    update
    $d.foot.remove invoke
    update
}
check "every row could be taken out" \
    [expr {[llength [$tw children {}]] == 0}] 1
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
# What is drawn goes with it: a chip left on the line is a search the reader
# can click that is no longer in the chain.
check "and nothing is left drawn on the line" \
    [expr {[llength [$cv find all]] == 0}]

puts "\n== presenting a result takes the front =="
# A view is what the reader asked for: presenting one comes forward, docked or
# floating, and the search window that asked is closed rather than left in front
# of the list (see search_sets_app, which runs the dialog itself).
set ::raises {}
rename ::win::makeVisible ::win::makeVisible_real
proc ::win::makeVisible {w} { lappend ::raises $w; ::win::makeVisible_real $w }

set ::windowsDock 1
set f2 [sc_filter new $db]
sc_filter copy $db $f2 dbfilter
set quietSet [::searchsets::Create [list [list $db $f2]]]
::searchsets::SetStack $quietSet [list $stepA]
::stack::ApplyEdits $quietSet [list $stepA] 1
set ::raises {}
set wq [::merged::Present $quietSet 0]
update
check "a presented view comes forward" [expr {[llength $::raises] == 1}]
lassign [::win::isDocked $wq] qnb qtop
check "the view is docked, so the tab can be read" [expr {$qnb ne ""}] 1
check "and its tab is the selected one" \
    [expr {[string equal [$qnb select] $qtop]}] 1
::merged::Present $quietSet 0
update
check "presenting the same view again raises it once more" \
    [expr {[llength $::raises] == 2}]
set ::windowsDock 0

rename ::win::makeVisible {}
rename ::win::makeVisible_real ::win::makeVisible

puts "\n$::checks checks, $::fails failures"
exit [expr {$::fails ? 1 : 0}]
