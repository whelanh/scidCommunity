###
### windows/stackedit.tcl: the Edit stack dialog.
###
### One region, because the model has one: the chain, which can be dragged,
### grouped, given operators and inverted. Removals are steps of it like the
### searches. On the right, the expression as it will be evaluated and what an
### Apply would re-run.
###
### The dialog works on a copy. Nothing is searched until Apply: Ungroup draws
### the flattened expression first, so a change of meaning is visible before the
### re-run starts.

namespace eval ::stackedit {
    # Per dialog: the set it edits, its working chain, the item -> path map of
    # the tree, and the item ids.
    variable set_
    variable stack_
    variable path_
    variable next_
    # Pixels the pointer may move before a press becomes a drag rather than a
    # click.
    variable dragThreshold 3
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
    # The window is asked for its size before anything is put in it, so the
    # frame is the right size as it maps. An `update idletasks` here would drain
    # every pending idle handler, including the app's rescheduling ones, and the
    # click waited for the whole backlog before a widget was built; the map is
    # requested explicitly at the end instead.
    wm geometry $d 860x560
    wm minsize $d 640 380
    set ::stackedit::set_($d) $id
    set ::stackedit::stack_($d) [::searchsets::Stack $id]
    set ::stackedit::next_($d) 0

    ttk::label $d.head -text [::searchsets::Name $id] -anchor w
    grid $d.head -row 0 -column 0 -columnspan 2 -sticky we -padx 10 -pady {8 2}

    ttk::labelframe $d.chain -text [::tr StackChain]
    # A dedicated style, because the selection has to be visible in the theme
    # the reader is in: a row that does not show as selected makes every
    # control below look dead. Its colours are written when the file is loaded
    # and again on a theme change (::configure_style), not here: configuring a
    # style makes ttk repaint every widget in the app, and on Windows that
    # repaint ran ahead of this dialog and held it off screen for seconds. The
    # call below still catches a theme switched without ::configure_style, and
    # returns at once when the style already matches the theme.
    catch { ::stackedit::Style }
    # The operator comes first: a row reads as its step does - the operator that
    # joins it, then the search it joins, then whether that search is inverted.
    # It is the tree column, because ttk puts that one before the others and the
    # indentation a bracket's members carry lives there.
    ttk::treeview $d.chain.tree -style StackRow.Treeview \
        -show "tree headings" -selectmode extended \
        -height 8 -columns {label inv}
    $d.chain.tree heading #0 -text [::tr StackOperator]
    $d.chain.tree heading label -text [::tr StackStep]
    $d.chain.tree heading inv -text "¬"
    $d.chain.tree column #0 -width 78 -minwidth 64 -stretch 0 -anchor center
    $d.chain.tree column label -width 300 -minwidth 160 -stretch 1
    $d.chain.tree column inv -width 42 -minwidth 34 -stretch 0 -anchor center
    ttk::scrollbar $d.chain.ys -orient vertical -command [list $d.chain.tree yview]
    $d.chain.tree configure -yscrollcommand [list $d.chain.ys set]
    grid $d.chain.tree -row 0 -column 0 -sticky nsew
    grid $d.chain.ys -row 0 -column 1 -sticky ns
    grid rowconfigure $d.chain 0 -weight 1
    grid columnconfigure $d.chain 0 -weight 1

    # The right column holds what is read, not edited: how the chain evaluates.
    ttk::frame $d.side
    ttk::labelframe $d.side.prev -text [::tr StackEvaluates]
    pack $d.side.prev -side top -fill both -expand 1

    # The expression is text, not a widget with a look of its own: it is drawn
    # in the colours of the theme the dialog is in.
    lassign [::merged::StripColors] sbg sfg schip sedge smute saccent
    set fixed font_Fixed
    if {[catch {font actual $fixed}]} { set fixed TkFixedFont }
    text $d.side.prev.text -width 34 -height 7 -wrap word -bd 0 \
        -state disabled -font $fixed -background $schip -foreground $sfg \
        -selectbackground $saccent -padx 6 -pady 4
    grid $d.side.prev.text -row 0 -column 0 -sticky nsew -padx 4 -pady 4
    grid rowconfigure $d.side.prev 0 -weight 1
    grid columnconfigure $d.side.prev 0 -weight 1

    # The whole-chain action sits under the expression it changes, not in the
    # footer with the row operations: it acts on the chain, and the expression
    # shows what it did before anything is applied.
    ttk::button $d.side.neg -text [::tr StackNegate] \
        -command [list ::stackedit::Negate $d]
    pack $d.side.neg -side top -anchor w -padx 4 -pady {0 6}

    ttk::frame $d.foot
    ttk::button $d.foot.group -text [::tr StackGroup] -command [list ::stackedit::Group $d]
    ttk::button $d.foot.ungroup -text [::tr StackUngroup] \
        -command [list ::stackedit::Ungroup $d]
    ttk::menubutton $d.foot.op -text [::tr StackOperator] -direction above \
        -width 9
    menu $d.foot.op.menu -tearoff 0
    $d.foot.op configure -menu $d.foot.op.menu
    foreach op {and or} {
        $d.foot.op.menu add command -label [string toupper $op] \
            -command [list ::stackedit::SetOp $d $op]
    }
    ttk::checkbutton $d.foot.inv -text "\u00ac [::tr StackMatchInverted]" \
        -variable ::stackedit::inv_($d) -command [list ::stackedit::ToggleInvert $d]
    ttk::button $d.foot.up -text "\u2191" -width 3 \
        -command [list ::stackedit::MoveStep $d -1]
    ttk::button $d.foot.down -text "\u2193" -width 3 \
        -command [list ::stackedit::MoveStep $d 1]
    ttk::button $d.foot.remove -text [::tr StackRemove] \
        -command [list ::stackedit::RemoveStep $d]
    ttk::button $d.foot.cancel -text [::tr Cancel] -command [list destroy $d]
    ttk::button $d.foot.apply -text [::tr StackApply] \
        -command [list ::stackedit::Apply $d]
    pack $d.foot.group $d.foot.ungroup $d.foot.op $d.foot.inv \
        $d.foot.up $d.foot.down $d.foot.remove -side left -padx 2 -pady 2
    pack $d.foot.apply $d.foot.cancel -side right -padx 3 -pady 2

    grid $d.chain -row 1 -column 0 -sticky nsew -padx {10 5}
    grid $d.side -row 1 -column 1 -sticky nsew -padx {0 10}
    grid $d.foot -row 2 -column 0 -columnspan 2 -sticky we -padx 8 -pady {4 6}
    grid rowconfigure $d 1 -weight 1
    grid columnconfigure $d 0 -weight 3
    grid columnconfigure $d 1 -weight 2 -minsize 260

    bind $d <Escape> [list destroy $d]
    bind $d.chain.tree <ButtonPress-1> [list ::stackedit::Press $d %x %y]
    bind $d.chain.tree <<TreeviewSelect>> [list ::stackedit::Selected $d]
    # One script on release: the two things a release can mean - the end of a
    # drag, and a click on a cell - and a second bind on the same sequence would
    # have replaced the first and left dragging dead. The cell acts on release so
    # the row is already selected, and never after a drag changed the order.
    bind $d.chain.tree <ButtonRelease-1> [list ::stackedit::ReleaseCell $d %x %y]
    bind $d.chain.tree <B1-Motion> [list ::stackedit::Motion $d %x %y]
    bind $d.chain.tree <Leave> [list ::stackedit::Leave $d]
    bind $d.chain.tree <Delete> [list ::stackedit::RemoveStep $d]
    bind $d.chain.tree <BackSpace> [list ::stackedit::RemoveStep $d]
    $d.chain.tree tag configure group -foreground #2f9e9e
    $d.chain.tree tag configure drag -background $saccent -foreground $sfg
    set ::stackedit::accent_($d) $saccent

    # The window maps with its frame and its rows: `deiconify` and `raise` map
    # the dialog without draining the app's idle backlog the way Tk's idle-pass
    # map would, and the rows are built before Open returns because no
    # scheduling order between a timer and a rescheduling idle chain can be
    # relied on - on one Tk a timer runs first, on another the chain does. The
    # grab is taken as soon as the window is viewable; the Map binding remains
    # the fallback where the window maps later.
    bind $d <Map> [list ::stackedit::Mapped $d %W]
    catch { wm deiconify $d }
    catch { raise $d }
    ::stackedit::TakeGrab $d
    ::stackedit::Draw $d
    return $d
}

# ::stackedit::Mapped d w
#   A `<Map>` binding on the dialog: only the dialog itself mapping counts, not
#   a child widget, and the grab is taken once it is on screen.
proc ::stackedit::Mapped {d w} {
    if {$w ne $d} { return }
    ::stackedit::TakeGrab $d
    return
}

# ::stackedit::TakeGrab d
#   Gives the dialog the modal grab once it is viewable, unless it already holds
#   it. A window that is not viewable yet is left for its Map event; one that is
#   already viewable when the dialog is built takes the grab at once.
proc ::stackedit::TakeGrab {d} {
    if {![winfo exists $d] || ![winfo viewable $d]} { return }
    set cur ""
    catch { set cur [grab current $d] }
    if {$cur eq $d} { return }
    catch { grab $d }
    return
}

# ::stackedit::Style
#   The colours of the row style, worked out from the theme in use and written
#   to the style once per theme and colour set: called when the file is loaded,
#   from ::configure_style on a theme change (a style configured while the app is
#   on screen makes every widget repaint), and from every open, where it returns
#   at once unless the theme or its colours changed. The colours are part of the
#   key because a theme can be re-made under the same name (a desktop theme
#   regenerated, a colour option changed) without the theme name moving.
proc ::stackedit::Style {} {
    set theme ""
    catch { set theme [ttk::style theme use] }
    lassign [::merged::StripColors] rbg rfg rchip redge rmute raccent
    set selbg $raccent
    if {[::merged::ColorDistance $selbg $rchip] < 90} {
        set selbg [::merged::Shade $rchip \
            [expr {[::merged::IsDark $rchip] ? 70 : -70}]]}
    set wanted [list $theme $rchip $rfg $selbg]
    if {[info exists ::stackedit::styled_] && $::stackedit::styled_ eq $wanted} {
        return
    }
    ttk::style configure StackRow.Treeview \
        -background $rchip -foreground $rfg \
        -selectbackground $selbg -selectforeground $rfg \
        -fieldbackground $rchip
    set ::stackedit::styled_ $wanted
    return
}

# ::stackedit::Draw d
#   Draws the working chain. Item ids change with every draw, so the path map is
#   rebuilt with them.
proc ::stackedit::Draw {d} {
    set tree $d.chain.tree
    if {![winfo exists $tree]} { return }
    ::stackedit::ClearDrag $d
    $tree delete [$tree children {}]
    set ::stackedit::path_($d) [dict create]
    set ::stackedit::next_($d) 0
    set ::stackedit::leaves_($d) 0
    # The counts are not asked for here: counting reads a filter per database
    # per step, and on a large database that is time the reader would spend
    # waiting for a dialog that is already drawn. They arrive one at a time
    # after this, and a redraw starts the queue over.
    set ::stackedit::counts_($d) {}
    set ::stackedit::leafItems_($d) {}
    set ::stackedit::labels_($d) [dict create]
    set ::stackedit::marks_($d) [dict create]
    incr ::stackedit::gen_($d)
    ::stackedit::DrawNodes $d $tree {} $::stackedit::stack_($d) {}
    ::stackedit::DrawPreview $d
    ::stackedit::DrawFoot $d
    set gen $::stackedit::gen_($d)
    after 1 [list ::stackedit::CountNext $d 1 $gen]
    return
}

# ::stackedit::Settled d
#   How many leading rows of the working chain still stand exactly where the
#   set's own chain has them: same step, same bracket and same position. A
#   number on a row is a count of the chain up to that step, so it belongs to
#   the row only while the chain up to it is the one the set ran.
proc ::stackedit::Settled {d} {
    set applied ""
    catch { set applied [::searchsets::Chain $::stackedit::set_($d)] }
    set working $::stackedit::stack_($d)
    set total [::stack::Count $working]
    # An applied chain that cannot be read settles nothing: no row has a chain
    # its count could have been read from.
    if {$applied eq ""} { return 0 }
    if {$applied eq $working} { return $total }
    set first 1
    catch { set first [::stack::FirstDifferingLeaf $applied $working] }
    set same [expr {$first - 1}]
    if {$same < 0} { set same 0 }
    if {$same > $total} { set same $total }
    return $same
}

# ::stackedit::CountNext d leaf gen
#   Counts what one step of the chain found and writes it on its row, then asks
#   for the next: a dialog that waits for the whole chain to be counted is the
#   dialog the reader is waiting to see, drawn twice.
proc ::stackedit::CountNext {d leaf gen} {
    if {![winfo exists $d]} { return }
    if {![info exists ::stackedit::gen_($d)] || $::stackedit::gen_($d) != $gen} { return }
    set items $::stackedit::leafItems_($d)
    if {$leaf > [llength $items]} { return }
    set id $::stackedit::set_($d)
    set working $::stackedit::stack_($d)
    set total [::stack::Count $working]
    # A number is the count of the chain up to this row, so it is known where the
    # row stands where the set's chain has it, and - on the last row - for a
    # chain that evaluates to the same result, which is the result the set
    # holds. A row a free reorder created in between means something else now;
    # the number from its old step would be a stranger's count.
    set known [expr {$leaf <= [::stackedit::Settled $d]}]
    if {!$known && $leaf == $total} {
        set applied ""
        catch { set applied [::searchsets::Chain $id] }
        if {$applied ne "" && [::stack::SameResult $applied $working]} {
            set known 1
        }
    }
    set n ""
    if {$known} {
        catch { set n [::merged::StepCount $id $leaf] }
    }
    if {$n ne ""} {
        lappend ::stackedit::counts_($d) $n
        set item [lindex $items [expr {$leaf - 1}]]
        if {[dict exists $::stackedit::labels_($d) $item]} {
            set label [dict get $::stackedit::labels_($d) $item]
            if {[winfo exists $d.chain.tree] && [$d.chain.tree exists $item]} {
                catch {
            set mk ""
            if {[dict exists $::stackedit::marks_($d) $item]} {
                set mk [dict get $::stackedit::marks_($d) $item]
            }
            $d.chain.tree item $item -values [list "$label  ($n)" $mk]
        }
            }
        }
    } else {
        lappend ::stackedit::counts_($d) ""
    }
    after 1 [list ::stackedit::CountNext $d [expr {$leaf + 1}] $gen]
    return
}

# ::stackedit::DrawNodes d tree parent nodes pathPrefix
proc ::stackedit::DrawNodes {d tree parent nodes pathPrefix} {
    set i 0
    foreach node $nodes {
        set path [concat $pathPrefix [list $i]]
        set item "n[incr ::stackedit::next_($d)]"
        set op [string toupper [::stack::JoinOp $node]]
        # The operator column is empty where the operator is not the reader's
        # to see on this row: a group's first member repeats the bracket's join
        # drawn above it, and the chain's head is joined with the set by the
        # implicit AND, which is not shown. A head joined with OR is shown: that
        # operator is the reader's own and means OR with the whole set.
        set opText $op
        if {$i == 0 && ([llength $pathPrefix] || [::stack::JoinOp $node] eq "and")} {
            set opText ""
        }
        if {[::stack::IsGroup $node]} {
            $tree insert $parent end -id $item -open 1 -tags group \
                -text $opText -values [list [::tr StackGroup] ""]
            ::stackedit::DrawNodes $d $tree $item [::stack::Members $node] $path
        } else {
            incr ::stackedit::leaves_($d)
            set label [::stack::Label [::stack::StepOf $node]]
            set mark ""
            if {[::stack::IsRemove $node]} {
                # A removal reads as what it is: games taken out of the chain.
                # It is never inverted, so its row carries the removal's sign
                # instead of a NOT mark.
                set label "\u2296 $label"
            } elseif {[::stack::Inverted $node]} {
                set mark "\u00ac"
            }
            # The row as it reads without its count, kept so the count can be
            # written on it later without working the label out again.
            lappend ::stackedit::leafItems_($d) $item
            dict set ::stackedit::labels_($d) $item $label
            dict set ::stackedit::marks_($d) $item $mark
            set count [lindex $::stackedit::counts_($d) \
                [expr {$::stackedit::leaves_($d) - 1}]]
            if {$count ne ""} { append label "  ($count)" }
            $tree insert $parent end -id $item -text $opText \
                -values [list $label $mark]
        }
        dict set ::stackedit::path_($d) $item $path
        incr i
    }
}

# ::stackedit::DrawPreview d
#   The expression as it will be evaluated, then what Apply would re-run.
proc ::stackedit::DrawPreview {d} {
    set w $d.side.prev.text
    set text [::stack::Expr $::stackedit::stack_($d)]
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
        set start [::stack::ReplayStart $id $::stackedit::stack_($d)]
    }
    set total [::stack::Count $::stackedit::stack_($d)]
    set bases [llength [::searchsets::Bases $id]]
    if {$start == 0} {
        # A chain that evaluates to the same result runs nothing - unless a
        # database's saved result is gone, which sends that database back to
        # step 1: say so rather than promise nothing.
        set working $::stackedit::stack_($d)
        set applied ""
        catch { set applied [::searchsets::Chain $id] }
        if {$applied ne "" && $applied ne $working} {
            set stuck {}
            catch { set stuck [::stack::ReorderReplayBases $id $working] }
            if {[llength $stuck]} {
                return [format [::tr StackRerun] $total $total [llength $stuck]]
            }
        }
        return [::tr StackNothing]
    }
    # A database whose level under the edit cannot be read (a replay-free
    # reorder marked it {none}, or its set closed) replays from step 1.
    set seed [expr {$start > $total ? $total : $start - 1}]
    set stuck {}
    if {$seed > 0} {
        catch { set stuck [::stack::UnreadableBases $id $seed] }
    }
    if {[llength $stuck]} {
        return [format [::tr StackRerun] $total $total [llength $stuck]]
    }
    if {$start > $total} {
        return [format [::tr StackFreeTip] $bases]
    }
    return [format [::tr StackRerun] [expr {$total - $start + 1}] $total $bases]
}

# ::stackedit::DrawFoot d
#   The footer follows what is selected: Group wants rows that stand in the same
#   list (they need not be next to each other),
#   Ungroup a group, and the operator, ¬, Remove and the arrows only steps. A
#   removal is a step for Move and Remove, but it has no join and no ¬: those
#   two controls are off while it is what is selected. The operator button names
#   what the selected steps join with, so the footer says the state rather than
#   the vocabulary.
proc ::stackedit::DrawFoot {d} {
    if {![winfo exists $d.foot]} { return }
    set paths [::stackedit::SelectedPaths $d]
    set groups 0
    set joinable 0
    set ops {}
    set invs {}
    foreach path $paths {
        set node [::stack::Get $::stackedit::stack_($d) $path]
        if {[::stack::IsGroup $node]} {
            incr groups
        } elseif {$node ne ""} {
            # A removal is a subtraction: it has no join to turn over and no
            # match to invert, so the two controls do not speak for it.
            if {![::stack::IsRemove $node]} {
                incr joinable
                lappend invs [::stack::Inverted $node]
                # Every joinable row carries an operator, the chain's head too: it
                # is applied there, so it belongs in the summary. Only a path of
                # one zero is the head - `{0 0}` is a bracket's first member, whose
                # operator is the bracket's join.
                lappend ops [::stack::JoinOp $node]
            }
        }
    }
    $d.foot.group configure -state [expr {[llength $paths] >= 2 ? "normal" : "disabled"}]
    $d.foot.ungroup configure -state [expr {$groups ? "normal" : "disabled"}]
    $d.foot.op configure -state [expr {$joinable ? "normal" : "disabled"}]
    $d.foot.inv configure -state [expr {$joinable ? "normal" : "disabled"}]
    $d.foot.remove configure -state [expr {[llength $paths] ? "normal" : "disabled"}]
    # Negate stack acts on the chain, not on the selection: it is offered
    # whenever the working chain can be turned over - that is, whenever its first
    # step is joined with the set by AND. An OR there adds the whole set, and the
    # complement of that is not a chain over the same set.
    if {[winfo exists $d.side.neg]} {
        $d.side.neg configure -state \
            [expr {[::stack::Negatable $::stackedit::stack_($d)] ? "normal" : "disabled"}]
    }
    # The arrows act on the selection. One row goes wherever there is room; a
    # block of rows goes only while they follow each other, and only if the run
    # has somewhere to go - a row the block has to pass is what it passes.
    set up 0
    set down 0
    if {[llength $paths]} {
        lassign [::stackedit::SelectionBlock $d $paths] parent first last ok
        if {$ok} {
            set siblings [expr {[llength $parent] ? [::stack::Members \
                [::stack::Get $::stackedit::stack_($d) $parent]] \
                : $::stackedit::stack_($d)}]
            if {$first > 0} { set up 1 }
            if {$last < [llength $siblings] - 1} { set down 1 }
        }
    }
    $d.foot.up configure -state [expr {$up ? "normal" : "disabled"}]
    $d.foot.down configure -state [expr {$down ? "normal" : "disabled"}]
    set label [::tr StackOperator]
    if {$joinable && [llength [lsort -unique $ops]] == 1 && $ops ne {}} {
        set label [string toupper [lindex $ops 0]]
    }
    $d.foot.op configure -text $label
    if {$joinable && [llength [lsort -unique $invs]] == 1} {
        set ::stackedit::inv_($d) [lindex $invs 0]
    } else {
        # Nothing selected, or steps that disagree: the box shows neither.
        set ::stackedit::inv_($d) 0
    }
    return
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

# ::stackedit::Redraw d paths
#   Draw rebuilds every row, and a rebuilt tree has no selection: an edit that
#   keeps the chain's shape selects the same rows again, so the footer still
#   reads what it just did (the ¬ box stays ticked) and a second press acts on
#   the same steps.
proc ::stackedit::Redraw {d paths} {
    set tree $d.chain.tree
    set hadFocus [expr {[focus] eq $tree}]
    ::stackedit::Draw $d
    set items {}
    dict for {item p} $::stackedit::path_($d) {
        if {[lsearch -exact $paths $p] >= 0} { lappend items $item }
    }
    if {[llength $items]} {
        catch { $tree selection set $items }
        if {$hadFocus} {
            # Draw deleted the row that had the focus, so the tree has no
            # focused row for the arrow keys to move from. Put it back on the
            # row the selection starts on, with the keyboard still in the tree.
            set first [lindex $items 0]
            set firstPath [dict get $::stackedit::path_($d) $first]
            foreach item [lrange $items 1 end] {
                set p [dict get $::stackedit::path_($d) $item]
                if {[::stackedit::ComparePaths $p $firstPath] < 0} {
                    set first $item
                    set firstPath $p
                }
            }
            catch { focus $tree }
            catch { $tree focus $first }
            catch { $tree see $first }
        }
    }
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

# ::stackedit::Press d x y
#   Records the row a drag starts on and where the press landed. The selection
#   itself is the treeview's.
proc ::stackedit::Press {d x y} {
    ::stackedit::ClearDrag $d
    unset -nocomplain ::stackedit::moving_($d)
    set ::stackedit::press_($d) [list $x $y]
    set ::stackedit::drag_($d) [::stackedit::RowAt $d.chain.tree $x $y]
    return
}

# ::stackedit::DragMoved d x y
#   Whether the pointer is far enough from the press point to make the press a
#   drag. A movement shorter than ::stackedit::dragThreshold is still a click.
proc ::stackedit::DragMoved {d x y} {
    if {![info exists ::stackedit::press_($d)]} { return 0 }
    lassign $::stackedit::press_($d) px py
    return [expr {abs($x - $px) >= $::stackedit::dragThreshold ||
        abs($y - $py) >= $::stackedit::dragThreshold}]
}

# ::stackedit::Motion d x y
#   The pointer moved with the button down. Past the threshold the dragged row
#   carries the drag tag and the drop indicator stands where the row would land:
#   once a press is a drag it stays one, so a release back over the pressed cell
#   is never a click.
proc ::stackedit::Motion {d x y} {
    if {![info exists ::stackedit::drag_($d)]} { return }
    set from $::stackedit::drag_($d)
    if {$from eq "" || ![dict exists $::stackedit::path_($d) $from]} { return }
    if {![::stackedit::DragMoved $d $x $y]} { return }
    set ::stackedit::moving_($d) 1
    ::stackedit::MarkDrag $d $from 1
    ::stackedit::ShowDrop $d $x $y $from
    return
}

# ::stackedit::Leave d
#   The pointer left the tree: the cues go, but the press is still a drag to be
#   ended by the release (or the next press).
proc ::stackedit::Leave {d} {
    ::stackedit::ClearDrag $d
    return
}

# ::stackedit::MarkDrag d item on
#   Adds or removes the drag tag on a row, keeping the tags it already carries.
proc ::stackedit::MarkDrag {d item on} {
    set tree $d.chain.tree
    if {![winfo exists $tree] || ![$tree exists $item]} { return }
    set tags [lsearch -all -inline -not -exact [$tree item $item -tags] drag]
    if {$on} { lappend tags drag }
    $tree item $item -tags $tags
    return
}

# ::stackedit::SubtreeLast tree item
#   The last row drawn under a row, itself when it has no children or its
#   children are folded away: a hidden child has no row on screen.
proc ::stackedit::SubtreeLast {tree item} {
    if {![$tree item $item -open]} { return $item }
    set kids [$tree children $item]
    if {![llength $kids]} { return $item }
    return [::stackedit::SubtreeLast $tree [lindex $kids end]]
}

# ::stackedit::DropTarget d x y from
#   Where a release at x y puts the row `from`: {ok item parent index edge
#   marker}. `index` is the position handed to ::stack::Move, counted after the
#   row is taken out, and `edge` (top or bottom) is the boundary the indicator
#   marks on `marker`. The pointer's half of the target row chooses the edge; a
#   pointer below every row names the place after the last row of the row's list.
proc ::stackedit::DropTarget {d x y from} {
    set tree $d.chain.tree
    set fail {0 "" "" 0 "" ""}
    if {![dict exists $::stackedit::path_($d) $from]} {
        return $fail
    }
    set fromPath [dict get $::stackedit::path_($d) $from]
    set parent [::stack::ParentPath $fromPath]
    set fromIndex [lindex $fromPath end]
    set item [::stackedit::RowAt $tree $x $y]
    if {$item eq ""} {
        # Below every visible row: the geometry comes from the last VISIBLE row,
        # because RowsUnder also lists the children of a collapsed bracket and a
        # hidden row has no box. A chain whose last row sits in a collapsed
        # bracket would otherwise read as "above the last row" and refuse the drop.
        set rows [::stackedit::RowsUnder $tree]
        if {![llength $rows]} { return $fail }
        set lastRow ""
        foreach row [lreverse $rows] {
            if {[llength [$tree bbox $row #0]] == 4} { set lastRow $row; break }
        }
        if {$lastRow eq ""} { return $fail }
        set box [$tree bbox $lastRow #0]
        lassign $box lx ly lw lh
        if {$y < $ly + $lh} { return $fail }
        # Below every row: the boundary after the last sibling of the list the
        # dragged row is in.
        set best -1
        set lastItem ""
        foreach row $rows {
            if {![dict exists $::stackedit::path_($d) $row]} { continue }
            set p [dict get $::stackedit::path_($d) $row]
            if {[::stack::ParentPath $p] ne $parent} { continue }
            set i [lindex $p end]
            if {$i > $best} { set best $i; set lastItem $row }
        }
        if {$lastItem eq ""} { return $fail }
        set boundary [expr {$best + 1}]
        if {$fromIndex < $boundary} {
            set index [expr {$boundary - 1}]
        } else {
            set index $boundary
        }
        return [list 1 $lastItem $parent $index bottom \
            [::stackedit::SubtreeLast $tree $lastItem]]
    }
    if {$item eq $from} { return $fail }
    if {![dict exists $::stackedit::path_($d) $item]} {
        return $fail
    }
    set toPath [dict get $::stackedit::path_($d) $item]
    if {[::stack::ParentPath $toPath] ne $parent} {
        return $fail
    }
    set box [$tree bbox $item #0]
    if {[llength $box] != 4} { return $fail }
    lassign $box bx by bw bh
    if {$y >= $by + $bh / 2} {
        set edge bottom
        set boundary [expr {[lindex $toPath end] + 1}]
        # Below an expanded bracket is below its last child, not below its
        # header: the indicator stands on the row the row would land under.
        set marker [::stackedit::SubtreeLast $tree $item]
    } else {
        set edge top
        set boundary [lindex $toPath end]
        set marker $item
    }
    if {$fromIndex < $boundary} {
        set index [expr {$boundary - 1}]
    } else {
        set index $boundary
    }
    return [list 1 $item $parent $index $edge $marker]
}

# ::stackedit::ShowDrop d x y from
#   Draws the drop indicator as a thin marker at the edge the release would use.
proc ::stackedit::ShowDrop {d x y from} {
    set tree $d.chain.tree
    lassign [::stackedit::DropTarget $d $x $y $from] ok item parent index edge marker
    if {!$ok} {
        ::stackedit::HideIndicator $d
        return
    }
    set box [$tree bbox $marker #0]
    if {[llength $box] != 4} {
        ::stackedit::HideIndicator $d
        return
    }
    lassign $box bx by bw bh
    set x0 $bx
    set x1 [expr {$bx + $bw}]
    set lbox [$tree bbox $marker label]
    if {[llength $lbox] == 4} {
        set x1 [expr {[lindex $lbox 0] + [lindex $lbox 2]}]
    }
    if {$edge eq "top"} {
        set iy $by
    } else {
        set iy [expr {$by + $bh - 2}]
    }
    set ind $tree.drop
    if {![winfo exists $ind]} {
        lassign [::merged::StripColors] tbg tfg tchip tedge tmute taccent
        set colour $taccent
        if {[info exists ::stackedit::accent_($d)]} {
            set colour $::stackedit::accent_($d)
        }
        frame $ind -height 2 -bd 0 -highlightthickness 0 -background $colour
    }
    place $ind -x $x0 -y $iy -width [expr {$x1 - $x0}] -height 2
    return
}

# ::stackedit::HideIndicator d
proc ::stackedit::HideIndicator {d} {
    set ind $d.chain.tree.drop
    if {[winfo exists $ind]} { destroy $ind }
    return
}

# ::stackedit::ClearDrag d
#   Removes the drag tag and the drop indicator.
proc ::stackedit::ClearDrag {d} {
    set tree $d.chain.tree
    if {[winfo exists $tree]} {
        foreach item [::stackedit::RowsUnder $tree] {
            if {[lsearch -exact [$tree item $item -tags] drag] >= 0} {
                ::stackedit::MarkDrag $d $item 0
            }
        }
    }
    ::stackedit::HideIndicator $d
    return
}

# ::stackedit::ReleaseCell d x y
#   What a button release does: finish a drag when there is one, otherwise act on
#   the cell that was pressed. A release that moved a row is not also a click on
#   whatever cell the pointer ended over.
proc ::stackedit::ReleaseCell {d x y} {
    # Release answers 0 for a plain click, 1 for a drop that moved a row and 2
    # for any other drag (refused, or released without placing the row): only
    # the first is a click.
    if {[::stackedit::Release $d $x $y]} { return }
    ::stackedit::ClickCell $d $x $y
}

# ::stackedit::Release d x y
#   Ends a drag, moving the row that was pressed to where it was released; the
#   row carries its operator and its ¬. 0 when there was no drag (a plain click),
#   1 when a row moved, 2 when the drop was refused or was a drag that moved
#   nothing (released back on its own row, or outside a list) - never a click.
proc ::stackedit::Release {d x y} {
    set from ""
    if {[info exists ::stackedit::drag_($d)]} { set from $::stackedit::drag_($d) }
    set moved 0
    if {[info exists ::stackedit::moving_($d)] && $::stackedit::moving_($d)} {
        set moved 1
    } elseif {[::stackedit::DragMoved $d $x $y]} {
        set moved 1
    }
    unset -nocomplain ::stackedit::drag_($d) ::stackedit::press_($d) \
        ::stackedit::moving_($d)
    ::stackedit::ClearDrag $d
    # Under the threshold the press is a click on the cell under the release
    # point, whatever row that is: only a press that became a drag can drop.
    if {!$moved} { return 0 }
    if {$from eq "" || ![dict exists $::stackedit::path_($d) $from]} {
        return 2
    }
    lassign [::stackedit::DropTarget $d $x $y $from] ok item parent index edge marker
    if {!$ok} { return 2 }
    set fromPath [dict get $::stackedit::path_($d) $from]
    set out [::stack::Move $::stackedit::stack_($d) $fromPath $parent $index]
    if {$out eq ""} { return 2 }
    # A drop that puts the row back where it was moved nothing: the tree is not
    # redrawn and the selection stays where the press left it.
    if {$out eq $::stackedit::stack_($d)} { return 2 }
    set ::stackedit::stack_($d) $out
    ::stackedit::Draw $d
    return 1
}

# ::stackedit::Group d
proc ::stackedit::Group {d} {
    set paths [::stackedit::SelectedPaths $d]
    if {[llength $paths] < 2} { return }
    lassign [::stack::GroupAt $::stackedit::stack_($d) $paths] out ok group
    if {!$ok} {
        tk_messageBox -parent $d -icon info -type ok -title scidCommunity \
            -message [::tr StackGroupNeeds]
        return
    }
    set ::stackedit::stack_($d) $out
    ::stackedit::Draw $d
    # The group is what the reader just made: it is drawn selected, so Ungroup,
    # an operator or an arrow acts on it without hunting for its row.
    ::stackedit::SelectPath $d $group
}

# ::stackedit::SelectPath d path
#   Selects the row that stands for `path` in the chain on screen, and shows it.
proc ::stackedit::SelectPath {d path} {
    if {![winfo exists $d.chain.tree]} { return }
    dict for {item p} $::stackedit::path_($d) {
        if {$p eq $path} {
            $d.chain.tree selection set [list $item]
            $d.chain.tree see $item
            return
        }
    }
    return
}

# ::stackedit::Ungroup d
#   Breaks every selected group. The expression shows the flattened meaning
#   before Apply, which is the point of drawing it.
proc ::stackedit::Ungroup {d} {
    set paths [::stackedit::SelectedPaths $d]
    set stack $::stackedit::stack_($d)
    set changed 0
    # Last first: breaking a group splices its members into the list around it,
    # so every path after it moves. Working from the end keeps the paths that are
    # still to be done valid, and takes the inner brackets out before the outer
    # one that holds them.
    foreach path [lsort -decreasing -command ::stackedit::ComparePaths $paths] {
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

# ::stackedit::RowsUnder tree ?parent?
#   Every row of the tree, groups included, in the order the chain holds them.
proc ::stackedit::RowsUnder {tree {parent ""}} {
    set out {}
    foreach item [$tree children $parent] {
        lappend out $item
        lappend out {*}[::stackedit::RowsUnder $tree $item]
    }
    return $out
}

# ::stackedit::RowAt tree x y
#   The row a point lands on, or "". Found from the rows' own geometry, because
#   `identify row` takes one coordinate on some Tk builds and two on others -
#   and a click that names no row is a click that does nothing.
proc ::stackedit::RowAt {tree x y} {
    foreach item [::stackedit::RowsUnder $tree] {
        set box [$tree bbox $item #0]
        if {[llength $box] != 4} { continue }
        lassign $box bx by bw bh
        if {$y >= $by && $y < $by + $bh} { return $item }
        # A row whose tree column is not where the click is: try its cells.
        foreach column [$tree cget -columns] {
            set box [$tree bbox $item $column]
            if {[llength $box] != 4} { continue }
            lassign $box bx by bw bh
            if {$y >= $by && $y < $by + $bh} { return $item }
        }
    }
    return ""
}

# ::stackedit::CellAt tree x y
#   The {item column} a point lands on, or "" for a point on no cell. The cells
#   are found by their own geometry: `identify` differs between Tk builds, and
#   a click that lands on nothing is worse than one extra loop over the rows
#   the dialog is showing.
proc ::stackedit::CellAt {tree x y} {
    foreach item [::stackedit::RowsUnder $tree] {
        foreach column {#0 inv} {
            set box [$tree bbox $item $column]
            if {[llength $box] != 4} { continue }
            lassign $box bx by bw bh
            if {$x >= $bx && $x < $bx + $bw && $y >= $by && $y < $by + $bh} {
                return [list $item $column]
            }
        }
    }
    return {}
}

# ::stackedit::ClickCell d x y
#   A click on the operator cell of a row turns that operator over, and a click
#   on its NOT cell inverts that step. The two columns are controls, so the
#   chain can be edited without going to the footer first. A group has no
#   operator of its own: it joins with its first member's, and that is what a
#   click on its operator cell turns over.
proc ::stackedit::ClickCell {d x y} {
    set tree $d.chain.tree
    lassign [::stackedit::CellAt $tree $x $y] item column
    if {$item eq ""} { return }
    if {![dict exists $::stackedit::path_($d) $item]} { return }
    set path [dict get $::stackedit::path_($d) $item]
    set stack $::stackedit::stack_($d)
    set target [::merged::StripTarget $stack $path]
    set node [::stack::Get $stack $target]
    if {$node eq "" || [::stack::IsGroup $node] || [::stack::IsRemove $node]} { return }
    # The operator cell of a group turns over the operator the group joins with,
    # which is its first member's. Its ¬ cell has nothing of its own to turn: the
    # member it would reach is folded inside the bracket.
    if {$column ne "#0" && [::stack::IsGroup [::stack::Get $stack $path]]} { return }
    # The arrow that folds a bracket is drawn at the left of the first column and
    # takes the press for itself. The release that follows lands in the same row,
    # and the operator label is centred, so the left half of that cell is the
    # arrow and carries nothing to turn.
    if {$column eq "#0" && [llength [$d.chain.tree children $item]]} {
        lassign [$d.chain.tree bbox $item #0] bx by bw bh
        if {[llength [$d.chain.tree bbox $item #0]] == 4 && $x < $bx + $bw / 2} { return }
    }
    if {$column eq "#0"} {
        set op [expr {[::stack::JoinOp $node] eq "or" ? "and" : "or"}]
        set stack [::stack::Replace $stack $target [::stack::WithOp $node $op]]
    } else {
        set inv [expr {[::stack::Inverted $node] ? 0 : 1}]
        set stack [::stack::Replace $stack $target [::stack::WithInverted $node $inv]]
    }
    set ::stackedit::stack_($d) $stack
    ::stackedit::Draw $d
    # The rows were rebuilt: the row that was clicked is the one at `path`.
    dict for {newItem p} $::stackedit::path_($d) {
        if {$p eq $path} {
            $tree selection set [list $newItem]
            $tree see $newItem
            break
        }
    }
    return
}

# ::stackedit::RemoveStep d
#   Takes the selected rows out of the working chain. Deepest and last first,
#   so a path stays valid while the ones before it are removed.
proc ::stackedit::RemoveStep {d} {
    set paths [::stackedit::SelectedPaths $d]
    if {![llength $paths]} { return }
    set stack $::stackedit::stack_($d)
    # A row whose bracket is also selected goes with it: deleting the bracket
    # leaves a path that names whatever moved into its place, and that step was
    # not selected.
    set roots {}
    foreach path $paths {
        if {![::stackedit::UnderAny $path $paths]} { lappend roots $path }
    }
    # Deepest first, and last of a list first, so a path still names the node it
    # was taken for; a bracket that loses a member keeps the place it had until
    # every selected row is out, and is settled then.
    foreach path [lsort -command ::stackedit::ComparePathsDown $roots] {
        if {[::stack::Get $stack $path] eq ""} { continue }
        set stack [::stack::DeleteKeep $stack $path]
    }
    set ::stackedit::stack_($d) [::stack::Normalize $stack]
    ::stackedit::Draw $d
    return
}

# ::stackedit::UnderAny path paths
#   Whether a path stands inside one of the given paths, so removing the rows
#   that name brackets first does not also remove what the reader left alone.
proc ::stackedit::UnderAny {path paths} {
    set p [::stack::ParentPath $path]
    while {[llength $p]} {
        if {[lsearch -exact $paths $p] >= 0} { return 1 }
        set p [::stack::ParentPath $p]
    }
    return 0
}

# ::stackedit::ComparePathsDown a b
#   Chain order, last first.
proc ::stackedit::ComparePathsDown {a b} {
    return [expr {-[::stackedit::ComparePaths $a $b]}]
}

# ::stackedit::MoveStep d delta
#   Moves the selected step one place among its siblings, carrying its operator
#   and its ¬ with it, and keeps it selected where it lands.
# ::stackedit::MoveStep d delta
#   Moves the selection one place among the steps it stands with. Several steps
#   move as one: the ones next to each other cannot be given the same place, so
#   the move is done from the end it is going towards, and a step whose way is
#   taken by another selected one stays where it is - the block moves whole.
proc ::stackedit::MoveStep {d delta} {
    set paths [::stackedit::SelectedPaths $d]
    if {![llength $paths]} { return }
    set stack $::stackedit::stack_($d)
    if {[llength $paths] == 1} {
        set path [lindex $paths 0]
        if {![::stackedit::MoveOne $d $path $delta]} { return }
        ::stackedit::Draw $d
        ::stackedit::SelectPath $d [lreplace $path end end \
            [expr {[lindex $path end] + $delta}]]
        return
    }
    # Several steps move as one block, and only while they follow each other:
    # a block is a run of steps in a list, and a reader who has picked steps
    # from different places is not asking for them to be a block but for them
    # to become one - that is Group, which brings them together.
    lassign [::stackedit::SelectionBlock $d $paths] parent first last ok
    if {!$ok} { return }
    set siblings [expr {[llength $parent] ? [::stack::Members \
        [::stack::Get $stack $parent]] : $stack}]
    if {$delta > 0} {
        if {$last + 1 >= [llength $siblings]} { return }
    } elseif {$first <= 0} {
        return
    }
    # The block and the step it passes trade places as a whole: rotating the
    # three of them keeps the block's own order, which moving each step in turn
    # does not.
    if {$delta > 0} {
        set out [concat [lrange $siblings 0 [expr {$first - 1}]] \
            [list [lindex $siblings [expr {$last + 1}]]] \
            [lrange $siblings $first $last] \
            [lrange $siblings [expr {$last + 2}] end]]
        set newFirst [expr {$first + 1}]
        set newLast [expr {$last + 1}]
    } else {
        set out [concat [lrange $siblings 0 [expr {$first - 2}]] \
            [lrange $siblings $first $last] \
            [list [lindex $siblings [expr {$first - 1}]]] \
            [lrange $siblings [expr {$last + 1}] end]]
        set newFirst [expr {$first - 1}]
        set newLast [expr {$last - 1}]
    }
    if {[llength $parent]} {
        set stack [::stack::Replace $stack $parent [::stack::Group $out]]
    } else {
        set stack $out
    }
    set ::stackedit::stack_($d) $stack
    ::stackedit::Draw $d
    set wants {}
    for {set i $newFirst} {$i <= $newLast} {incr i} {
        lappend wants [concat $parent [list $i]]
    }
    set items {}
    dict for {item p} $::stackedit::path_($d) {
        if {[lsearch -exact $wants $p] >= 0} { lappend items $item }
    }
    if {[llength $items]} {
        $d.chain.tree selection set $items
        $d.chain.tree see [lindex $items 0]
    }
    return
}

# ::stackedit::SelectionBlock d paths
#   The run of rows a selection stands for: {parent first last ok}. `ok` is 0
#   when the selected rows are not one run of siblings, which is when they can
#   be grouped but not moved as a block.
proc ::stackedit::SelectionBlock {d paths} {
    set parent [::stack::ParentPath [lindex $paths 0]]
    foreach path $paths {
        if {[::stack::ParentPath $path] ne $parent} { return [list "" 0 0 0] }
    }
    set indexes [lsort -integer [lmap path $paths {lindex $path end}]]
    set prev [lindex $indexes 0]
    foreach i [lrange $indexes 1 end] {
        if {$i != $prev + 1} { return [list "" 0 0 0] }
        set prev $i
    }
    return [list $parent [lindex $indexes 0] [lindex $indexes end] 1]
}

proc ::stackedit::MoveOne {d path delta} {
    set stack $::stackedit::stack_($d)
    set node [::stack::Get $stack $path]
    if {$node eq ""} { return 0 }
    set parent [::stack::ParentPath $path]
    set idx [lindex $path end]
    set target [expr {$idx + $delta}]
    set siblings [expr {[llength $parent] ? [::stack::Members \
        [::stack::Get $stack $parent]] : $stack}]
    if {$target < 0 || $target >= [llength $siblings]} { return 0 }
    set out [::stack::Move $stack $path $parent $target]
    if {$out eq ""} { return 0 }
    set ::stackedit::stack_($d) $out
    return 1
}

# ::stackedit::SetOp d op
#   The selected steps join with `op`, the first step included: the operator in
#   front of the head is the one the chain applies there.
proc ::stackedit::SetOp {d op} {
    set stack $::stackedit::stack_($d)
    foreach path [::stackedit::SelectedPaths $d] {
        set node [::stack::Get $stack $path]
        if {$node eq "" || [::stack::IsGroup $node] ||
            [::stack::IsRemove $node]} { continue }
        set stack [::stack::Replace $stack $path [::stack::WithOp $node $op]]
    }
    set ::stackedit::stack_($d) $stack
    ::stackedit::Redraw $d [::stackedit::SelectedPaths $d]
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
        if {$node eq "" || [::stack::IsGroup $node] ||
            [::stack::IsRemove $node]} { continue }
        set stack [::stack::Replace $stack $path [::stack::WithInverted $node $value]]
    }
    set ::stackedit::stack_($d) $stack
    ::stackedit::Redraw $d [::stackedit::SelectedPaths $d]
}

# ::stackedit::Negate d
#   Inverts every search step of the working chain and swaps every join - the
#   dialog's whole-chain action. It edits the chain on screen, not the set, so
#   the expression above it shows what the chain now means before Apply runs
#   anything; pressing it again puts the chain back, because it is its own
#   inverse. A removal step is left alone: the games it names were excluded one
#   at a time, and nothing would take them back in.
proc ::stackedit::Negate {d} {
    set stack $::stackedit::stack_($d)
    if {![::stack::Negatable $stack]} { return }
    set ::stackedit::stack_($d) [::stack::Negate $stack]
    ::stackedit::Redraw $d [::stackedit::SelectedPaths $d]
    return
}

# ::merged::EditStack win
#   The strip's "Edit stack…" and the count that hides the head of a long chain
#   both open the dialog on the view's set.
proc ::merged::EditStack {win} {
    ::stackedit::Open $win
}

# ::stackedit::Apply d
#   Writes the working chain to the set and replays what changed. The dialog
#   closes only when the replay finished; a Stop leaves the set exactly as it was,
#   so applying again does the same work rather than resuming a half-applied one.
proc ::stackedit::Apply {d} {
    set id $::stackedit::set_($d)
    # A failed or stopped Apply leaves the set exactly as it was, so applying
    # again re-runs from the first step that differs - the same start any other
    # Apply computes.
    set code [catch {
        ::stack::ApplyEdits $id $::stackedit::stack_($d)
    } msg opts]
    if {$code != 0} {
        set stopped [expr {[dict exists $opts -errorcode] &&
            [dict get $opts -errorcode] eq $::ERROR::UserCancel}]
        if {!$stopped} {
            tk_messageBox -parent $d -icon error -type ok -title scidCommunity \
                -message $msg
        }
        # The replay's progress window took the dialog's grab and released it on
        # its way out. A completed Apply destroys the dialog above; one that was
        # stopped or failed leaves it open, so it takes its grab back.
        if {[winfo exists $d]} { catch { grab $d } }
        return
    }
    destroy $d
    return
}

# The row style is written when the file is loaded, while the main window does
# not exist yet. Configured later, with the app on screen, the style change
# makes ttk repaint every widget before the dialog can paint, which on Windows
# held the dialog off screen for seconds.
catch { ::stackedit::Style }
