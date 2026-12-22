# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# review_progress_ui.tcl -- the review progress pane.
#
# A docked pane, not a window of its own: it is registered with the
# application's docking layer (::docking::create_window in tcl/utils/win.tcl)
# and built into the frame that layer creates, exactly as .commentWin is. The
# dock owns its visibility - a hidden pane is a tab that is not selected - and
# the dock may destroy and rebuild it at any time (tab closed, undock, layout
# restore), so the job ::reviewprogress keeps is the only state. The pane draws
# from that job and from nothing else: no game, no cursor, no clock, no move
# entry. A click on the board does nothing, because ::board::new installs no
# bindings and the canvas is taken out of the focus order - there is no path by
# which this pane can fight the main board for control.
#
# Hidden does not mean paused. The job is published whether or not the tab is
# selected, and <Map> forces a full redraw from the last position, so a reader
# who comes back sees where the run is now rather than where it was.

namespace eval ::reviewprogress::ui {
    variable win .reviewProgress
    # The board's base path, which is what ::board::new and ::board::update
    # take; its canvas is $board.bd.
    variable board $win.stage.board
    # The size a fresh board is built at, before the pane has a measured width
    # to size it by. ::reviewprogress::ui::layout replaces it on the first
    # <Configure>, and the pane keeps the size the space allows from then on.
    variable psize 40
    # The arrangement last applied, as {orientation psize}: a resize that
    # arrives at the same answer is a no-op, which is what keeps a configure
    # storm from resizing - and redrawing - the board on every event.
    variable plan ""
    # How many lines the pane last drew. Only a change re-runs the layout: the
    # lines area is as tall as the lines in it.
    variable lineRows -1
    # The rows last written into the lines widget, as lineParts answered them.
    # A search that repeats a line is not a repaint, and a widget rewritten every
    # tick is a widget that flickers.
    variable shownLines {}
    # What the live reply view last showed, as {live answerLen thinkLen}: the
    # same test for the prose the coach is writing, so a chunk that changed
    # nothing does not rewrite the widget and a growing stream stays cheap to
    # compare.
    variable shownStream ""
    # Whether the live reply view was open at the last draw: opening or closing
    # it changes what the under-the-board layout must reserve.
    variable shownLive 0
    # How much of the live reply the view holds: the newest characters only.
    # A reasoning model can write hundreds of thousands of characters of
    # thinking; a wrapped text widget rewritten at that length costs seconds per
    # repaint (measured: 24k chars ~1 s, 720k ~27 s), which froze the Tk thread
    # mid-request until the app was force-closed. Keeping the tail bounds every
    # repaint to a few milliseconds; the reader watches the newest text anyway.
    variable VIEW_CHARS 6000
    # The pending layout, so a burst of <Configure> events runs one layout.
    variable layoutTimer ""
    # The pending wrapped-lines measurement (fitLinesHeight), run when the
    # geometry manager has given the lines widget its column width.
    variable linesFitTimer ""
}

proc ::reviewprogress::ui::title {} {
    return [tr ReviewProgressTitle]
}

# True while there is a pane to paint. The docking layer destroys the frame
# when the reader closes the tab; a run keeps publishing afterwards and must
# not be surprised by it.
proc ::reviewprogress::ui::exists {} {
    variable win
    variable board
    return [expr {[winfo exists $win] && [winfo exists $board]}]
}

# Build the pane's content into the window the dock made. Called once per
# window: a pane that is closed and reopened gets a fresh frame and is built
# again, then repainted from the job.
proc ::reviewprogress::ui::build {} {
    variable win
    variable board
    variable psize

    if {[winfo exists $board]} { return $win }
    if {![winfo exists $win]} { return "" }
    # A pane closed and reopened gets new widgets, so what the old ones were
    # last laid out and drawn with is forgotten: otherwise layout() sees the same
    # plan and leaves the new board at its first size, and draw() sees the same
    # lines and leaves the new lines widget empty.
    variable plan
    variable lineRows
    variable shownLines
    variable shownStream
    variable shownLive
    set plan ""
    set lineRows -1
    set shownLines {}
    set shownStream ""
    set shownLive 0

    # The ttk widgets inside follow the theme, but the frame the dock creates is
    # a classic Tk widget and keeps Tk's grey. The pane's padding and the strip
    # around Cancel are that frame, so on every dark theme it stayed light grey.
    # Paint it with the theme's background and repaint it when the theme changes.
    catch { ::applyThemeColor_background $win }

    # The stage holds the board and the lines, and decides nothing: which of the
    # two sits where is ::reviewprogress::stagePlan's answer, applied by
    # ::reviewprogress::ui::layout. It is a frame of its own so the rows around
    # it do not move when the arrangement changes - and it is made FIRST,
    # because a widget belongs to the parent it was created in: a board built
    # under the pane and then merely `grid -in` the stage is managed by a master
    # that is not its parent, which draws nothing at all.
    ttk::frame $win.stage
    grid $win.stage -row 1 -column 0 -sticky news -padx 8

    ttk::label $win.header -text [::reviewprogress::ui::title] -anchor w \
        -font font_SmallBold
    ttk::label $win.progress -text "" -anchor w -font font_Small

    # ::board::new takes a path that does NOT exist yet: it refuses a widget
    # that already exists, creates the frame itself with -class Board (which is
    # where the board styling comes from), creates the canvas $w.bd inside it
    # and grids that canvas. Handing it a frame this proc had already made was
    # the bug that kept the old window invisible: the guard returned, $w.bd was
    # never created and the grid raised into a caller's catch.
    ::board::new $board $psize
    # Read-only by construction: no square bindings are installed by
    # ::board::new, and the canvas is neither focusable nor a drop target.
    catch { $board.bd configure -takefocus 0 -cursor "" }
    grid $board -row 0 -column 0

    # The side column holds the engine's lines and, under them while a coach
    # request is open, the reply the model is writing. Its placement is the
    # lines' own: beside the board (or under it in a tall narrow pane) inside
    # the stage, so opening or closing the live view never takes a row away
    # from the stage and the board keeps the size it was given.
    ttk::frame $win.stage.side
    grid columnconfigure $win.stage.side 0 -weight 1
    grid $win.stage.side -row 0 -column 1 -sticky new -padx {8 0}

    # The engine's lines, drawn with the engine window's own recipe: a themed
    # text widget with the score in its `header` tag and the line in `moves`.
    # It is sized to its content here rather than left at the text widget's
    # default 80 columns, which would ask the stage for more width than the
    # lines need. Never editable, never focused, never selected.
    ttk_text $win.stage.lines -height 1 -width 1 -padx 4 -wrap word -takefocus 0 \
        -state disabled
    grid $win.stage.lines -in $win.stage.side -row 0 -column 0 -sticky nw

    # The determinate bar (#422 item 3). Its value is ::reviewui::passFraction
    # of the driver's own counts and nothing else, so the bar and the status
    # line cannot disagree; "" (no total) leaves the bar at zero rather than
    # inventing a percentage.
    ttk::progressbar $win.bar -mode determinate -maximum 1 -value 0

    # The coach's own measure (#422). The search bar is full by the time the
    # model starts, so prose needs a bar of its own; it is hidden until a run
    # reports prose counts, because most runs have no model behind them.
    ttk::label $win.coach -text "" -anchor w -font font_Small
    ttk::progressbar $win.coachbar -mode determinate -maximum 1 -value 0

    # The reply the coach is writing, as it arrives: the model's thinking and
    # then the answer, in a bounded, wrapped, read-only view with a scrollbar.
    # It is a child of the pane (its path is the harnesses' own) shown in the
    # stage's side column under the engine lines, so it is placed like the lines
    # and never shrinks the board. Shown only while a request is open - a run
    # with no prose behind it leaves no empty box on the pane.
    ttk::frame $win.coachview
    ttk_text $win.coachview.text -height 7 -width 1 -wrap word -takefocus 0 \
        -state disabled -yscrollcommand [list $win.coachview.scroll set]
    ttk::scrollbar $win.coachview.scroll -orient vertical \
        -command [list $win.coachview.text yview]
    grid $win.coachview.text -row 0 -column 0 -sticky news
    grid $win.coachview.scroll -row 0 -column 1 -sticky ns
    grid rowconfigure $win.coachview 0 -weight 1
    grid columnconfigure $win.coachview 0 -weight 1

    ttk::button $win.cancel -text [tr Cancel] -state disabled \
        -command ::reviewprogress::ui::cancel

    grid $win.header -row 0 -column 0 -sticky we -padx 8 -pady {8 4}
    grid $win.progress -row 2 -column 0 -sticky we -padx 8 -pady {6 0}
    grid $win.bar -row 3 -column 0 -sticky we -padx 8 -pady {2 8}
    grid $win.coach -row 4 -column 0 -sticky we -padx 8 -pady {6 0}
    grid $win.coachbar -row 5 -column 0 -sticky we -padx 8 -pady {2 8}
    grid $win.cancel -row 7 -column 0 -sticky e -padx 8 -pady {0 8}
    grid remove $win.coach $win.coachbar
    # The stage takes the space: a pane that does not grow with the dock is a
    # board the reader cannot see.
    grid rowconfigure $win 1 -weight 1
    grid columnconfigure $win 0 -weight 1

    # Coming back to a hidden tab: draw the run as it is now.
    bind $win <Map> ::reviewprogress::ui::mapped
    # The dock's paned window and the notebook both resize the pane, and the
    # board is the one widget that has to answer: a board fixed at the size the
    # pane was built at is a board smaller than the space it sits in.
    bind $win.stage <Configure> ::reviewprogress::ui::layoutLater

    ::reviewprogress::setPainter ::reviewprogress::ui::draw
    return $win
}

# A mapped pane is drawn and sized: the tab that comes back may be a different
# size from the one that went away.
proc ::reviewprogress::ui::mapped {} {
    ::reviewprogress::ui::redraw
    ::reviewprogress::ui::layout
    return
}

# One layout per burst of <Configure> events. The geometry questions below are
# cheap, but resizing the board redraws it, and a window manager drags a frame
# in dozens of steps.
proc ::reviewprogress::ui::layoutLater {} {
    variable layoutTimer
    catch { after cancel $layoutTimer }
    set layoutTimer [after 60 ::reviewprogress::ui::layout]
    return
}

# Where the board and the lines go, and how big the board can be.
#
# The pane's two parts want the same space: the board wants a square, the lines
# want a column or a strip. Which arrangement leaves the bigger board is
# ::reviewprogress::stagePlan's arithmetic; this measures the stage, tells it
# what the lines need, and applies the answer. A pane too small for any board
# keeps the one it has - shrinking the board to nothing is not maximising it.
proc ::reviewprogress::ui::layout {} {
    variable win
    variable board
    variable plan
    variable layoutTimer
    set layoutTimer ""
    if {![winfo exists $win]} { return }
    set stage $win.stage
    if {![winfo exists $stage]} { return }
    set w [winfo width $stage]
    set h [winfo height $stage]
    if {$w < 80 || $h < 80} { return }

    # What the lines need: one row per line, the tallest row the font allows,
    # and the width the widget asks for. Asking the widget is not laziness - it
    # has already sized itself to its content, and measuring the strings here
    # would be a second opinion about a question it answered.
    set lines {}
    catch { set lines [::reviewprogress::lineText [::reviewprogress::job]] }
    set rows 3
    if {[llength $lines] > $rows} { set rows [llength $lines] }
    set wrappedRows 0
    catch { set wrappedRows [::reviewprogress::ui::fitLinesHeight] }
    if {$wrappedRows > $rows} { set rows $wrappedRows }
    set lineHeight 12
    catch { set lineHeight [font metrics font_Regular -linespace] }
    set linesH [expr {$rows * $lineHeight + 6}]
    # While a coach request is open the side column also holds the reply view
    # under the lines. In the beside-the-board arrangement that costs the board
    # nothing (the column is as wide as the lines, not as tall as the board);
    # in the under-the-board arrangement it is part of the strip that is not
    # board, so the plan reserves the room for it here rather than letting it
    # push the board out of the stage.
    set liveH 0
    catch {
        set liveJob [::reviewprogress::job]
        if {[dict size $liveJob] && [dict get $liveJob coachLive] \
                && [winfo exists $win.coachview]} {
            set liveH [winfo reqheight $win.coachview]
        }
    }
    if {$liveH > 0} { incr linesH [expr {$liveH + 6}] }
    set linesW 0
    catch { set linesW [winfo reqwidth $win.stage.lines] }
    if {$linesW < 1} { set linesW 240 }
    # A column is a share of the pane, not a second pane: half the width is the
    # most the board plan assumes the lines take before the board is the thing
    # that suffers. It is only the plan's assumption - the column itself takes
    # every pixel the board leaves beside it (place), so the live reply wraps in
    # the whole remaining space and not in the lines' own measure.
    set cap [expr {int($w / 2)}]
    if {$linesW > $cap} { set linesW $cap }
    if {$linesW < 140} { set linesW 140 }

    # What the board's frame adds around its canvas - the rank and file labels,
    # the headroom a tall piece needs - measured from the board itself rather
    # than assumed here.
    set size 40
    catch { set size [::board::size $board] }
    set extraW 0
    set extraH 0
    catch {
        set extraW [expr {[winfo reqwidth $board] - $size * 8}]
        set extraH [expr {[winfo reqheight $board] - $size * 8}]
    }
    if {$extraW < 0} { set extraW 0 }
    if {$extraH < 0} { set extraH 0 }

    # The piece sizes the board may be drawn at. A pane that has no piece set
    # loaded yet - or a harness with no images - has none, and then the board
    # keeps the size it was built at rather than being resized to nothing.
    set sizes {}
    catch { set sizes $::boardSizes }

    set answer [::reviewprogress::stagePlan $w $h \
        [dict create pad 8 linesW $linesW linesH $linesH \
            sizes $sizes extraW $extraW extraH $extraH]]
    set orientation [dict get $answer orientation]
    set wanted [dict get $answer psize]
    if {$wanted <= 0} { set wanted $size }
    set next [list $orientation $wanted $linesW]
    # The same answer as last time is not a resize: applying it again would
    # redraw the board for nothing, and a configure storm would do it endlessly.
    if {$next eq $plan} { return }
    set plan $next
    ::reviewprogress::ui::place $orientation
    if {$wanted != $size} {
        catch { ::board::resize $board $wanted }
    }
    return
}

# ::reviewprogress::ui::fitLinesHeight
#   The engine lines wrap at the column's width (word wrap), so how many rows the
#   widget needs depends on the column it is in, not on how many lines there are:
#   a PV wider than the column wraps onto extra rows and the widget is grown to
#   hold them rather than clipping them at the column edge. Only ever grows, so a
#   wrapped PV is not a reason to resize the pane back and forth. Returns the
#   display rows counted; 0 when there are no lines.
proc ::reviewprogress::ui::fitLinesHeight {} {
    variable win
    if {![winfo exists $win.stage.lines]} { return 0 }
    set logical 0
    set text ""
    catch { set text [string trimright [$win.stage.lines get 1.0 end] "\n"] }
    if {$text ne ""} { set logical [llength [split $text "\n"]] }
    if {$logical < 1} { return 0 }
    set dl $logical
    # The display count is only meaningful once the widget has its column width:
    # before the geometry manager has sized it, the widget still thinks it is one
    # character wide and counts a wrap per character.
    if {[winfo width $win.stage.lines] >= 20} {
        catch {
            set counted [$win.stage.lines count -displaylines 1.0 end-1c]
            if {[string is integer -strict $counted] && $counted > 0} {
                set dl $counted
            }
        }
    }
    if {$dl > [$win.stage.lines cget -height]} {
        $win.stage.lines configure -height $dl
    }
    return $dl
}

# ::reviewprogress::ui::linesFitLater
#   Measure the wrapped engine lines once the event loop has applied the
#   geometry the text was just written into (the widget is sized by idle time,
#   so a count taken synchronously in draw sees its pre-layout width).
proc ::reviewprogress::ui::linesFitLater {} {
    variable linesFitTimer
    catch { after cancel $linesFitTimer }
    set linesFitTimer [after idle ::reviewprogress::ui::linesFitNow]
    return
}

# ::reviewprogress::ui::linesFitNow
#   The idle half of linesFitLater: grow the lines widget to its wrapped rows
#   and re-lay out the pane when that is more rows than it had.
proc ::reviewprogress::ui::linesFitNow {} {
    variable linesFitTimer
    variable lineRows
    set linesFitTimer ""
    set rows 0
    catch { set rows [::reviewprogress::ui::fitLinesHeight] }
    if {$rows > $lineRows} {
        set lineRows $rows
        ::reviewprogress::ui::layout
    }
    return
}

# Put the two parts where the plan says, as one group: the board and then the
# lines, with the slack on the outside. Two things follow from that:
#
#   * the lines sit in the cell right after the board, never against the pane's
#     far edge with a grey gulf in between - which is not "beside the board" in
#     any sense a reader cares about;
#   * the board is aligned to the edge the arrangement reads from: the left when
#     the lines are beside it, the top when they are under it. The pane is read
#     from its top left, and a board floating in the middle of a wide stage with
#     the lines out at the side is a board the eye has to find.
proc ::reviewprogress::ui::place {orientation} {
    variable win
    variable board
    if {![winfo exists $win.stage] || ![winfo exists $win.stage.side]} { return }
    set s $win.stage
    # Every weight is reset first: the arrangement that was applied last must not
    # keep its slack where this one does not want it.
    foreach c {0 1 2 3} { grid columnconfigure $s $c -weight 0 -minsize 0 }
    foreach r {0 1 2 3} { grid rowconfigure $s $r -weight 0 }
    if {$orientation eq "below"} {
        # The side column is under the board: the board clings to the top, the
        # slack is the row beneath them, and the column is weighted so the pair
        # stays centred across the pane.
        grid columnconfigure $s 0 -weight 1
        grid rowconfigure $s 2 -weight 1
        grid $board -row 0 -column 0
        grid $s.side -row 1 -column 0 -sticky ew -pady {6 0}
    } else {
        # The side column is beside the board and takes every pixel the board
        # leaves: the board clings to the left and the column is the weighted
        # one, so the live reply wraps in the whole remaining width instead of a
        # column sized from the engine lines or capped at half the pane. A line
        # wider than the column is clipped by it, never allowed to push the
        # stage past the pane's edge.
        grid rowconfigure $s 0 -weight 1
        grid columnconfigure $s 1 -weight 1
        grid $board -row 0 -column 0
        grid $s.side -row 0 -column 1 -sticky new -padx {8 0}
    }
    return
}

# Open the pane: create it through the dock on first use, then show it where
# the dock put it. This is the whole of "invokable at any time" - the Windows
# menu and the engine window's review status line both call it.
proc ::reviewprogress::ui::open {} {
    variable win

    if {![winfo exists $win]} {
        if {[catch {
            ::win::createWindow $win [::reviewprogress::ui::title] 420x560
        } err]} {
            puts stderr "scidCommunity: the review progress pane could not be created: $err"
            return ""
        }
    }
    if {![winfo exists $win]} { return "" }

    # A build that fails is reported rather than swallowed: the window that
    # never appeared because a catch hid a bad board path is why.
    if {[catch { ::reviewprogress::ui::build } err]} {
        puts stderr "scidCommunity: the review progress pane could not be built: $err"
        return ""
    }
    catch { ::win::makeVisible $win }
    ::reviewprogress::ui::redraw
    return $win
}

# Nothing is running: name the state rather than leaving the last run's header
# over a board that is not being searched.
proc ::reviewprogress::ui::idle {} {
    variable win
    variable board
    variable lineRows
    variable shownLines
    variable shownStream
    variable shownLive
    if {![::reviewprogress::ui::exists]} { return }
    catch { $win.header configure -text [tr ReviewProgressTitle] }
    catch { $win.progress configure -text [tr ReviewProgressIdle] }
    catch { $win.bar configure -value 0 }
    catch { $win.coach configure -text "" }
    catch { $win.coachbar configure -value 0 }
    catch { grid remove $win.coach $win.coachbar $win.coachview }
    catch { $win.cancel configure -state disabled }
    # No run, no live reply: the text is taken off the widget too, so a run that
    # ended leaves nothing of its answer behind for the next one to inherit.
    set shownStream ""
    set shownLive 0
    catch { grid remove $win.coachview }
    catch {
        $win.coachview.text configure -state normal
        $win.coachview.text delete 1.0 end
        $win.coachview.text configure -state disabled
    }
    # No run, no lines: the pane shows the position it is on and nothing about a
    # search that is not happening.
    set shownLines {}
    catch {
        $win.stage.lines configure -state normal
        $win.stage.lines delete 1.0 end
        $win.stage.lines configure -height 1 -state disabled
    }
    if {$lineRows != 0} {
        set lineRows 0
        ::reviewprogress::ui::layout
    }
    set boardString ""
    catch { set boardString [::reviewprogress::positionToBoard [sc_pos fen]] }
    if {$boardString ne ""} {
        # (w, board, animate): the board string is the second argument, not the
        # first. Passing it third put it in the animate slot and the idle board
        # never drew at all.
        catch { ::board::update $board $boardString 0 }
    }
    return
}

# Draw a position on the pane's board. Gloss of Danger is a main-board
# overlay: it asks `sc_pos attacks`, which belongs to the reader's position, not
# this job's. Turn it off for the duration of the draw and put it back.
proc ::reviewprogress::ui::paintBoard {boardString} {
    variable board
    set gloss 0
    catch { set gloss $::glossOfDanger }
    if {$gloss} { catch { set ::glossOfDanger 0 } }
    catch { ::board::update $board $boardString 0 }
    if {$gloss} { catch { set ::glossOfDanger 1 } }
    return
}

# ::reviewprogress::ui::liveTail
#   The newest VIEW_CHARS characters of the live reply: the whole text when it
#   is shorter, else a tail cut on a line break when one falls near the cut,
#   marked with a leading ellipsis. Trimming from the top keeps the end - what
#   the model is thinking or writing now - and keeps the widget small.
proc ::reviewprogress::ui::liveTail {text} {
    variable VIEW_CHARS
    set len [string length $text]
    if {$len <= $VIEW_CHARS} { return $text }
    set cut [expr {$len - $VIEW_CHARS + 1}]
    set nl [string first "\n" $text $cut]
    if {$nl >= 0 && ($nl - $cut) < 200} { set cut [expr {$nl + 1}] }
    return "\u2026[string range $text $cut end]"
}

# The painter ::reviewprogress calls. It reads the job's fields and nothing
# else: the header is the string the run composed at its start, so a run that
# outlives its window's engine choice still says what it was asked to do.
#
# A missing pane is not an error and never a rebuild: the reader closed the
# tab, the run carries on, and opening the pane again reads the job.
proc ::reviewprogress::ui::draw {job} {
    variable win
    variable board
    variable lineRows
    variable shownLines
    if {![::reviewprogress::ui::exists]} { return }
    # A finished run leaves no job. The painter is called with it, so this is
    # where the pane falls back to saying so rather than freezing on the last
    # position of a pass that is over.
    if {![dict size $job]} { ::reviewprogress::ui::idle ; return }
    set header ""
    catch { set header [dict get $job header] }
    if {$header eq ""} { set header [::reviewprogress::ui::title] }
    catch { $win.header configure -text $header }
    catch { $win.progress configure -text [::reviewprogress::progressText $job] }
    # The bar reads the same counts as the line, through the one progress source
    # (#422): ::reviewui::passFraction. A job with no total leaves it at zero.
    set done ""
    set total ""
    catch { set done [dict get $job done] }
    catch { set total [dict get $job total] }
    set fraction ""
    catch { set fraction [::reviewui::passFraction $done $total] }
    if {$fraction eq ""} { set fraction 0 }
    catch { $win.bar configure -value $fraction }

    # The coach's queue, when this run has one. Its line names both measures,
    # exactly as the engine window's status line does, so the pane and the
    # corner cannot disagree.
    set coachDone ""
    set coachTotal ""
    catch { set coachDone [dict get $job coachDone] }
    catch { set coachTotal [dict get $job coachTotal] }
    if {$coachDone ne "" && [string is integer -strict $coachTotal] \
            && $coachTotal >= 1} {
        set searchDone $done
        if {$searchDone eq ""} { set searchDone 0 }
        set searchTotal $total
        if {$searchTotal eq ""} { set searchTotal 0 }
        catch { $win.coach configure -text [format [tr ReviewCoachProgress] \
            $searchDone $searchTotal $coachDone $coachTotal] }
        set coachFraction ""
        catch { set coachFraction [::reviewui::passFraction $coachDone $coachTotal] }
        if {$coachFraction eq ""} { set coachFraction 0 }
        catch { $win.coachbar configure -value $coachFraction }
        catch { grid $win.coach -row 4 -column 0 -sticky we -padx 8 -pady {6 0} }
        catch { grid $win.coachbar -row 5 -column 0 -sticky we -padx 8 -pady {2 8} }
    } else {
        catch { grid remove $win.coach $win.coachbar }
    }

    # The reply the coach is writing, as it arrives. A request opens the view
    # with nothing in it, and the placeholder is what the reader sees while a
    # model is still thinking. The model's thinking comes first, then the answer
    # it is writing: the view is there to show the thinking, and the answer is
    # what the game gets. Both grow in place until the next question's counts
    # clear them or the run ends. The widget is rewritten only when the text
    # changed, and the view follows the end of it - the reader is watching it
    # arrive, not scrolling for it. The view sits in the stage's side column
    # under the engine lines (the placement the lines have), so showing it never
    # takes space from the board.
    variable shownStream
    variable shownLive
    set live 0
    catch { set live [dict get $job coachLive] }
    if {$live} {
        set streamText ""
        catch { set streamText [dict get $job coachText] }
        set streamThink ""
        catch { set streamThink [dict get $job coachThink] }
        # The whole fields grow without bound while a reasoning model thinks:
        # key the repaint on their lengths (cheap) and show only the tail of
        # their joined text (bounded), so no single repaint can freeze the loop.
        set viewKey [list $live [string length $streamText] [string length $streamThink]]
        if {$viewKey ne $shownStream} {
            set shownStream $viewKey
            catch {
                set wv $win.coachview.text
                $wv configure -state normal
                $wv delete 1.0 end
                if {$streamText eq "" && $streamThink eq ""} {
                    $wv insert end [tr ReviewCoachStreamWaiting] placeholder
                } else {
                    set display $streamThink
                    if {$streamText ne ""} {
                        if {$display ne ""} { append display "\n\n" }
                        append display $streamText
                    }
                    $wv insert end [::reviewprogress::ui::liveTail $display]
                }
                $wv configure -state disabled
                $wv see end
            }
        }
        catch {
            grid $win.coachview -in $win.stage.side -row 1 -column 0 \
                -sticky news -pady {6 0}
        }
    } else {
        catch { grid remove $win.coachview }
        if {$shownStream ne ""} {
            set shownStream ""
            catch {
                $win.coachview.text configure -state normal
                $win.coachview.text delete 1.0 end
                $win.coachview.text configure -state disabled
            }
        }
    }
    # The live view reserves room in the under-the-board arrangement only, and a
    # request opening or closing changes that plan: re-layout when it toggles so
    # the board is never left over a strip that grew under it.
    if {[info exists shownLive] && $live != $shownLive} {
        set shownLive $live
        catch { ::reviewprogress::ui::layout }
    }

    # The pane serves every run, so Cancel belongs to the run that owns the
    # board, not to the review driver: a batch, Rapid Annotate or Finish Game
    # has its own stop.
    set cancel ""
    catch { set cancel [dict get $job cancel] }
    catch { $win.cancel configure -state [expr {$cancel eq "" ? "disabled" : "normal"}] }

    set boardString ""
    catch { set boardString [dict get $job board] }
    if {$boardString ne ""} {
        ::reviewprogress::ui::paintBoard $boardString
    } elseif {[dict get $job done] eq ""} {
        # A new run has no position yet. Clear the previous run's board rather
        # than leaving it under the new header; a blank board is honest until
        # the first search arrives.
        ::reviewprogress::ui::paintBoard [string repeat . 64]
    }

    # The lines the engine is considering, from the job alone, written the way
    # the engine window writes its own: depth, the score in the header tag, then
    # the line. The rows stay on the pane until the position the search has moved
    # to reports its own, so a ply is a new board with the last lines still under
    # it rather than a blank box - the engine window's own MultiPV display does
    # exactly this, and a pane that empties at every ply is the blink the reader
    # sees.
    set parts {}
    catch { set parts [::reviewprogress::lineParts $job] }
    # Rewriting rows that have not changed is a repaint nobody asked for: the
    # search repeats a line as it deepens, and a widget rewritten on every tick
    # is a widget that flickers.
    set shownLinesBefore $shownLines
    if {$parts ne $shownLines} {
        set shownLines $parts
        catch {
            $win.stage.lines configure -state normal
            $win.stage.lines delete 1.0 end
            set chars 1
            foreach part $parts {
                lassign $part depth score moves
                $win.stage.lines insert end "$depth  "
                $win.stage.lines insert end $score header
                $win.stage.lines insert end "  $moves\n" moves
                set len [expr {[string length $depth] + [string length $score] \
                    + [string length $moves] + 5}]
                if {$len > $chars} { set chars $len }
            }
            # The widget asks for what the lines need and no more: a text widget
            # left at its default 80 columns would take the width from the board.
            # It only ever grows - a shallower answer with a shorter line is not
            # a reason to resize the pane, and resizing it twice a ply is what the
            # reader sees as the display moving under the board.
            if {[llength $parts] > 0} {
                if {$chars > [$win.stage.lines cget -width]} {
                    $win.stage.lines configure -width $chars
                }
            }
            $win.stage.lines configure -state disabled
        }
    }
    # The lines area is as tall as the lines in it, wrapped: a PV wider than the
    # column wraps onto extra rows and the height follows them (fitLinesHeight),
    # so nothing is clipped at the column edge. The count is taken on idle, once
    # the widget has its column width; a run that needs more rows than it has is
    # the one arrangement change worth a re-layout, and a ply with no answer yet
    # or one fewer line than the last is not.
    if {[llength $parts] > 0 && $parts ne $shownLinesBefore} {
        ::reviewprogress::ui::linesFitLater
    }
    return
}

# Draw the job as it stands. Called when the pane is mapped again: the run kept
# publishing while the tab was hidden, and this is what makes that visible.
proc ::reviewprogress::ui::redraw {} {
    if {![::reviewprogress::ui::exists]} { return }
    set job [::reviewprogress::job]
    if {[dict size $job]} {
        ::reviewprogress::ui::draw $job
    } else {
        ::reviewprogress::ui::idle
    }
    return
}

# The run's Cancel, not the pane's. Closing the tab leaves the run alone; this
# button is the one the reader means when they say stop.
proc ::reviewprogress::ui::cancel {} {
    set job [::reviewprogress::job]
    set cancel ""
    catch { set cancel [dict get $job cancel] }
    if {$cancel ne ""} { catch { {*}$cancel } }
    ::reviewprogress::ui::redraw
    return
}
