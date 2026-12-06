###
### windows/stackedit.tcl: the Edit stack dialog.
###
### Two regions, because the model has two: the chain, which can be dragged,
### grouped, given operators and inverted, and what is applied to the whole
### chain, which is fixed and only removable. On the right, the expression as it
### will be evaluated and what an Apply would re-run.
###
### The dialog works on a copy. Nothing is searched until Apply: Ungroup draws
### the flattened expression first, so a change of meaning is visible before the
### re-run starts.

namespace eval ::stackedit {
    # Per dialog: the set it edits, its working chain and tail, the item -> path
    # map of the tree, and the item ids.
    variable set_
    variable stack_
    variable tail_
    variable path_
    variable next_
}

# ::stackedit::Open win
#   Opens the dialog on the view's set. A view that is not the result of a
#   search has no chain, and says so.
proc ::stackedit::Open {win} {
    set id [::merged::SetOf $win]
    if {$id eq "" || [::searchsets::Get $id] eq ""} {
        tk_messageBox -parent $win -icon info -title scidCommunity \
            -message [::tr MergedNoSet]
        return ""
    }
    set d .mergedStack
    if {[winfo exists $d]} { destroy $d }
    ::win::createDialog $d
    wm title $d "scidCommunity: [::tr StackTitle]"
    set ::stackedit::set_($d) $id
    set ::stackedit::stack_($d) [::searchsets::Stack $id]
    set ::stackedit::tail_($d) [::searchsets::Tail $id]
    set ::stackedit::next_($d) 0

    ttk::label $d.head -text [::searchsets::Name $id] -anchor w
    grid $d.head -row 0 -column 0 -columnspan 2 -sticky we -padx 8 -pady {6 2}

    ttk::labelframe $d.chain -text [::tr StackChain]
    ttk::treeview $d.chain.tree -show "tree headings" -selectmode extended \
        -height 9 -columns {op inv}
    $d.chain.tree heading #0 -text [::tr StackStep]
    $d.chain.tree heading op -text [::tr StackOperator]
    $d.chain.tree heading inv -text "\u00ac"
    $d.chain.tree column #0 -width 280 -stretch 1
    $d.chain.tree column op -width 60 -anchor center -stretch 0
    $d.chain.tree column inv -width 34 -anchor center -stretch 0
    ttk::scrollbar $d.chain.ys -orient vertical -command [list $d.chain.tree yview]
    $d.chain.tree configure -yscrollcommand [list $d.chain.ys set]
    grid $d.chain.tree -row 0 -column 0 -sticky nsew
    grid $d.chain.ys -row 0 -column 1 -sticky ns
    grid rowconfigure $d.chain 0 -weight 1
    grid columnconfigure $d.chain 0 -weight 1

    ttk::labelframe $d.tail -text [::tr StackWholeChain]
    grid $d.tail -row 0 -column 1 -rowspan 2 -sticky nsew -padx {0 8}

    ttk::labelframe $d.prev -text [::tr StackEvaluates]
    text $d.prev.text -width 40 -height 14 -wrap word -bd 0 \
        -state disabled -font font_Fixed -background white
    grid $d.prev.text -row 0 -column 0 -sticky nsew -padx 4 -pady 4
    grid rowconfigure $d.prev 0 -weight 1
    grid columnconfigure $d.prev 0 -weight 1
    grid $d.prev -row 2 -column 1 -sticky nsew -padx {0 8}

    ttk::frame $d.foot
    ttk::button $d.foot.group -text [::tr StackGroup] -command [list ::stackedit::Group $d]
    ttk::button $d.foot.ungroup -text [::tr StackUngroup] \
        -command [list ::stackedit::Ungroup $d]
    ttk::menubutton $d.foot.op -text [::tr StackOperator] -direction above
    menu $d.foot.op.menu -tearoff 0
    $d.foot.op configure -menu $d.foot.op.menu
    foreach op {and or} {
        $d.foot.op.menu add command -label [string toupper $op] \
            -command [list ::stackedit::SetOp $d $op]
    }
    ttk::checkbutton $d.foot.inv -text "\u00ac [::tr StackMatchInverted]" \
        -variable ::stackedit::inv_($d) -command [list ::stackedit::ToggleInvert $d]
    ttk::button $d.foot.cancel -text [::tr Cancel] -command [list destroy $d]
    ttk::button $d.foot.apply -text [::tr StackApply] \
        -command [list ::stackedit::Apply $d]
    pack $d.foot.group $d.foot.ungroup $d.foot.op $d.foot.inv -side left -padx 3
    pack $d.foot.apply $d.foot.cancel -side right -padx 3

    grid $d.chain -row 1 -column 0 -sticky nsew -padx {8 4}
    grid $d.foot -row 3 -column 0 -columnspan 2 -sticky we -padx 8 -pady 6
    grid rowconfigure $d 1 -weight 1
    grid columnconfigure $d 0 -weight 1
    grid columnconfigure $d 1 -weight 1

    bind $d <Escape> [list destroy $d]
    bind $d.chain.tree <ButtonPress-1> [list ::stackedit::Press $d %y]
    bind $d.chain.tree <ButtonRelease-1> [list ::stackedit::Release $d %y]
    bind $d.chain.tree <<TreeviewSelect>> [list ::stackedit::Selected $d]
    $d.chain.tree tag configure group -foreground #007070

    ::stackedit::Draw $d
    grab $d
    return $d
}

# ::stackedit::Draw d
#   Draws the working chain and tail. Item ids change with every draw, so the
#   path map is rebuilt with them.
proc ::stackedit::Draw {d} {
    set tree $d.chain.tree
    if {![winfo exists $tree]} { return }
    $tree delete [$tree children {}]
    set ::stackedit::path_($d) [dict create]
    set ::stackedit::next_($d) 0
    set ::stackedit::leaves_($d) 0
    set counts {}
    catch { set counts [::merged::StripCounts $::stackedit::set_($d)] }
    set ::stackedit::counts_($d) $counts
    ::stackedit::DrawNodes $d $tree {} $::stackedit::stack_($d) {}
    ::stackedit::DrawTail $d
    ::stackedit::DrawPreview $d
    ::stackedit::DrawFoot $d
    return
}

# ::stackedit::DrawNodes d tree parent nodes pathPrefix
proc ::stackedit::DrawNodes {d tree parent nodes pathPrefix} {
    set i 0
    foreach node $nodes {
        set path [concat $pathPrefix [list $i]]
        set item "n[incr ::stackedit::next_($d)]"
        set op [string toupper [::stack::JoinOp $node]]
        if {[::stack::IsGroup $node]} {
            $tree insert $parent end -id $item -open 1 -tags group \
                -text [::tr StackGroup] -values [list $op ""]
            ::stackedit::DrawNodes $d $tree $item [::stack::Members $node] $path
        } else {
            incr ::stackedit::leaves_($d)
            set label [::stack::Label [::stack::StepOf $node]]
            set mark ""
            if {[::stack::Inverted $node]} { set mark "\u00ac" }
            set count [lindex $::stackedit::counts_($d) \
                [expr {$::stackedit::leaves_($d) - 1}]]
            if {$count ne ""} { append label "  ($count)" }
            set opText $op
            if {!$i} { set opText "\u2014" }
            $tree insert $parent end -id $item -text $label \
                -values [list $opText $mark]
        }
        dict set ::stackedit::path_($d) $item $path
        incr i
    }
}

# ::stackedit::DrawTail d
#   The fixed region: what is applied to the whole chain, each row removable.
proc ::stackedit::DrawTail {d} {
    foreach child [winfo children $d.tail] { destroy $child }
    set r 0
    set tail $::stackedit::tail_($d)
    if {[::stack::HasInvert $tail]} {
        ttk::label $d.tail.i -text [format "\u00ac %s" [::tr StackInvert]] -anchor w
        ttk::label $d.tail.ih -text [::tr StackInvertHint] -anchor w
        ttk::button $d.tail.ib -text [::tr StackRemove] \
            -command [list ::stackedit::RemoveTail $d invert]
        grid $d.tail.i -row $r -column 0 -sticky w -padx 4
        grid $d.tail.ih -row [expr {$r + 1}] -column 0 -sticky w -padx 4
        grid $d.tail.ib -row $r -column 1 -sticky e -padx 4
        incr r 2
    }
    set removed [::stack::TailRemoved $tail]
    if {[llength $removed]} {
        ttk::label $d.tail.r -anchor w \
            -text [format "\u2296 %s" [::stack::RemovedText [llength $removed]]]
        ttk::button $d.tail.rb -text [::tr StackRemove] \
            -command [list ::stackedit::RemoveTail $d remove]
        grid $d.tail.r -row $r -column 0 -sticky w -padx 4 -pady {4 0}
        grid $d.tail.rb -row $r -column 1 -sticky e -padx 4 -pady {4 0}
        incr r
    }
    if {$r == 0} {
        ttk::label $d.tail.none -text [::tr StackNone] -anchor w
        grid $d.tail.none -row 0 -column 0 -columnspan 2 -sticky w -padx 4
    }
    grid columnconfigure $d.tail 0 -weight 1
    return
}

# ::stackedit::DrawPreview d
#   The expression as it will be evaluated, then what Apply would re-run.
proc ::stackedit::DrawPreview {d} {
    set w $d.prev.text
    set text [::stack::Expr $::stackedit::stack_($d) $::stackedit::tail_($d)]
    append text "\n\n[::stackedit::Cost $d]"
    $w configure -state normal
    $w delete 1.0 end
    $w insert end $text
    $w configure -state disabled
    return
}

# ::stackedit::Cost d
#   What an Apply would do, in steps rather than seconds: no estimate of a
#   search is honest, so none is given.
proc ::stackedit::Cost {d} {
    set id $::stackedit::set_($d)
    set start 0
    catch {
        set start [::stack::ReplayStart $id $::stackedit::stack_($d) \
            $::stackedit::tail_($d)]
    }
    set total [::stack::Count $::stackedit::stack_($d)]
    set bases [llength [::searchsets::Bases $id]]
    if {$start == 0} { return [::tr StackNothing] }
    if {$start > $total} {
        return [format [::tr StackFreeTip] $bases]
    }
    return [format [::tr StackRerun] [expr {$total - $start + 1}] $total $bases]
}

# ::stackedit::DrawFoot d
#   The footer follows what is selected: Group wants two consecutive rows,
#   Ungroup a group, and the operator and ¬ only steps.
proc ::stackedit::DrawFoot {d} {
    if {![winfo exists $d.foot]} { return }
    set paths [::stackedit::SelectedPaths $d]
    set groups 0
    set steps 0
    foreach path $paths {
        set node [::stack::Get $::stackedit::stack_($d) $path]
        if {[::stack::IsGroup $node]} {
            incr groups
        } elseif {$node ne ""} {
            incr steps
        }
    }
    $d.foot.group configure -state [expr {[llength $paths] >= 2 ? "normal" : "disabled"}]
    $d.foot.ungroup configure -state [expr {$groups ? "normal" : "disabled"}]
    $d.foot.op configure -state [expr {$steps ? "normal" : "disabled"}]
    $d.foot.inv configure -state [expr {$steps ? "normal" : "disabled"}]
}

# ::stackedit::Selected d
proc ::stackedit::Selected {d} {
    ::stackedit::DrawFoot $d
}

# ::stackedit::SelectedPaths d
#   The paths of the selected rows, in the order the chain holds them.
proc ::stackedit::SelectedPaths {d} {
    set tree $d.chain.tree
    set out {}
    foreach item [$tree selection] {
        if {[dict exists $::stackedit::path_($d) $item]} {
            lappend out [dict get $::stackedit::path_($d) $item]
        }
    }
    return [lsort -command ::stackedit::ComparePaths $out]
}

# ::stackedit::ComparePaths a b
#   Chain order, with a group's rows before the rows that follow it.
proc ::stackedit::ComparePaths {a b} {
    for {set i 0} {$i < [llength $a] && $i < [llength $b]} {incr i} {
        set x [lindex $a $i]
        set y [lindex $b $i]
        if {$x != $y} { return [expr {$x < $y ? -1 : 1}] }
    }
    return [expr {[llength $a] - [llength $b]}]
}

# ::stackedit::Press d y
#   Records the row a drag starts on. The selection itself is the treeview's.
proc ::stackedit::Press {d y} {
    set item [$d.chain.tree identify row $y]
    set ::stackedit::drag_($d) $item
}

# ::stackedit::Release d y
#   A drag that ends on another row of the same list reorders the chain; it
#   carries the operator and the ¬ with the row. A drop the model refuses (into
#   a group's child list, or onto itself) changes nothing.
proc ::stackedit::Release {d y} {
    set from [expr {[info exists ::stackedit::drag_($d)] ? $::stackedit::drag_($d) : ""}]
    unset -nocomplain ::stackedit::drag_($d)
    if {$from eq ""} { return }
    set item [$d.chain.tree identify row $y]
    if {$item eq "" || $item eq $from} { return }
    set fromPath [dict get $::stackedit::path_($d) $from]
    set toPath [dict get $::stackedit::path_($d) $item]
    set parent [::stack::ParentPath $toPath]
    if {[::stack::ParentPath $fromPath] ne $parent} { return }
    set siblings [expr {[llength $parent] ? [::stack::Members \
        [::stack::Get $::stackedit::stack_($d) $parent]] : $::stackedit::stack_($d)}]
    set index [lsearch -exact $siblings [::stack::Get $::stackedit::stack_($d) $toPath]]
    set out [::stack::Move $::stackedit::stack_($d) $fromPath $parent $index]
    if {$out eq ""} { return }
    set ::stackedit::stack_($d) $out
    ::stackedit::Draw $d
}

# ::stackedit::Group d
proc ::stackedit::Group {d} {
    set paths [::stackedit::SelectedPaths $d]
    if {[llength $paths] < 2} { return }
    lassign [::stack::GroupAt $::stackedit::stack_($d) $paths] out ok
    if {!$ok} {
        tk_messageBox -parent $d -icon info -type ok -title scidCommunity \
            -message [::tr StackGroupNeeds]
        return
    }
    set ::stackedit::stack_($d) $out
    ::stackedit::Draw $d
}

# ::stackedit::Ungroup d
#   Breaks every selected group. The expression shows the flattened meaning
#   before Apply, which is the point of drawing it.
proc ::stackedit::Ungroup {d} {
    set paths [::stackedit::SelectedPaths $d]
    set stack $::stackedit::stack_($d)
    set changed 0
    # Deepest last, so breaking an outer group does not move the inner paths.
    foreach path [lsort -command ::stackedit::ComparePaths $paths] {
        lassign [::stack::UngroupAt $stack $path] out ok
        if {$ok} {
            set stack $out
            set changed 1
        }
    }
    if {!$changed} { return }
    set ::stackedit::stack_($d) $stack
    ::stackedit::Draw $d
}

# ::stackedit::SetOp d op
#   The selected steps join with `op`. An element keeps the operator it is given
#   even at the top, where it runs as AND until it moves down.
proc ::stackedit::SetOp {d op} {
    set stack $::stackedit::stack_($d)
    foreach path [::stackedit::SelectedPaths $d] {
        set node [::stack::Get $stack $path]
        if {$node eq "" || [::stack::IsGroup $node]} { continue }
        set stack [::stack::Replace $stack $path [::stack::WithOp $node $op]]
    }
    set ::stackedit::stack_($d) $stack
    ::stackedit::Draw $d
}

# ::stackedit::ToggleInvert d
#   The checkbutton is a toggle for every selected step: it sets them from what
#   its own state says.
proc ::stackedit::ToggleInvert {d} {
    variable inv_
    set value [expr {[info exists inv_($d)] && $inv_($d) ? 1 : 0}]
    set stack $::stackedit::stack_($d)
    foreach path [::stackedit::SelectedPaths $d] {
        set node [::stack::Get $stack $path]
        if {$node eq "" || [::stack::IsGroup $node]} { continue }
        set stack [::stack::Replace $stack $path [::stack::WithInverted $node $value]]
    }
    set ::stackedit::stack_($d) $stack
    ::stackedit::Draw $d
}

# ::stackedit::RemoveTail d kind
proc ::stackedit::RemoveTail {d kind} {
    set ::stackedit::tail_($d) [::stack::RemoveTailNode $::stackedit::tail_($d) $kind]
    ::stackedit::Draw $d
}

# ::merged::EditStack win
#   The strip's "Edit stack…" and the count that hides the head of a long chain
#   both open the dialog on the view's set.
proc ::merged::EditStack {win} {
    ::stackedit::Open $win
}

# ::stackedit::Apply d
#   Writes the working chain and tail to the set and replays what changed. The
#   dialog closes only when the replay finished; a Stop leaves the set with the
#   chain the reader asked for and the databases it managed to bring to it.
proc ::stackedit::Apply {d} {
    set id $::stackedit::set_($d)
    # A Stop leaves the set with the chain and as many databases brought to it
    # as managed to run; Apply again replays the whole chain, because the steps
    # before the failure may be the ones that are missing.
    set force [expr {[info exists ::stackedit::force_($d)]}]
    set code [catch {
        if {$force} {
            ::stack::ApplyEdits $id $::stackedit::stack_($d) $::stackedit::tail_($d) 1
        } else {
            ::stack::ApplyEdits $id $::stackedit::stack_($d) $::stackedit::tail_($d)
        }
    } msg opts]
    if {$code != 0} {
        set ::stackedit::force_($d) 1
        if {[dict exists $opts -errorcode] &&
            [dict get $opts -errorcode] eq $::ERROR::UserCancel} {
            return
        }
        tk_messageBox -parent $d -icon error -type ok -title scidCommunity \
            -message $msg
        return
    }
    unset -nocomplain ::stackedit::force_($d)
    destroy $d
    return
}
