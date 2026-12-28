# Copyright (C) 2008-2009 Pascal Georges
# Copyright (C) 2013-2018 Fulvio Benini
#
# This file is part of Scid (Shane's Chess Information Database).
#
# Scid is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation.
#
# Scid is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with Scid.  If not, see <http://www.gnu.org/licenses/>.

namespace eval ::win {}

# Creates a docked/undocked window.
proc ::win::createWindow { {w} {title} {default_geometry ""} } {
	if { [winfo exists $w] } {
		return 0
	}

	# TEMP: window-open timing probe (development only; remove before the PR).
	set _timingT0 [clock milliseconds]

	# Set default width and height values, if they do not exists
	if {![info exists ::winGeometry($w)]} {
		set ::winGeometry($w) $default_geometry
	}

	# Create the window
	frame $w
	# TEMP: window-open timing probe (development only; remove before the PR).
	::win::timingProbeStart $w $_timingT0
	::win::manageWindow $w $title

	# Remember where the window is while it is open, so it comes back there
	# whether it is closed from its own close button, destroyed by the program or
	# simply still open when the options are written at exit. Only an undocked
	# window has a position of its own; a docked one is a tab.
	bind $w <Configure> [list ::win::rememberGeometry $w]

	# TEMP: window-open timing probe (development only; remove before the PR).
	::win::timingProbeBuilt $w
	return 1
}

# TEMP: window-open timing probe, development only - remove before the PR.
# Times click -> window built -> toplevel mapped -> first idle after the map ->
# next idle turn, and appends lines to $scidLogDir/win-timing.log, e.g.
#   bookWin build=4ms show=4ms draw=827ms idle=2
#   bookWin pending={...}
#   bookWin post=12ms
#   bookWin mark open=831ms
# `mark` lines come from the marks an open path records with
# ::win::timingProbeMark (elapsed from the open started); `idle` is how many
# after-idle handlers were already queued when the window mapped (they run
# ahead of the first paint); `post` is the next idle turn, where a rescheduling
# idle chain (a list loading the next page of rows) shows up.
# Development-only instrumentation: no option, preference or translation key,
# unconditionally on while this probe is on the branch.
proc ::win::timingProbeStart {w t0} {
	set ::win::timing_($w) [dict create t0 $t0 built "" map "" drawn "" pending {}]
	set ::win::timing_t0($w) $t0
	# The probe listens on a bind tag of its own rather than on the widget-path
	# <Map> binding: a window that binds <Map> itself later (the stack dialog,
	# the review progress pane) replaces the widget-path binding, while the tag
	# stays in the widget's bindtags and still delivers the map.
	set tag WinTimingProbe
	if {[bind $tag <Map>] eq ""} {
		bind $tag <Map> [list ::win::timingProbeMapped %W]
		bind $tag <Destroy> [list ::win::timingProbeForget %W]
	}
	if {[lsearch -exact [bindtags $w] $tag] < 0} {
		bindtags $w [linsert [bindtags $w] 0 $tag]
	}
}
# TEMP: forgets a window's timing when it is destroyed.
proc ::win::timingProbeForget {w} {
	unset -nocomplain ::win::timing_($w)
	unset -nocomplain ::win::timing_t0($w)
}
# TEMP: records how long creating the window took.
proc ::win::timingProbeBuilt {w} {
	if {![info exists ::win::timing_($w)]} { return }
	if {[dict get $::win::timing_($w) built] ne ""} { return }
	dict set ::win::timing_($w) built [clock milliseconds]
}
# TEMP: records a timestamp mark in the window's open path as its own log line.
# Logged at once, and from the open's own start time rather than from the map,
# because an open path that runs `update` can drain the idle queue (and the
# probe's draw line) before the mark is reached.
proc ::win::timingProbeMark {w phase} {
	if {![info exists ::win::timing_t0($w)]} { return }
	set name [string trimleft $w .]
	if {$name eq ""} { set name "." }
	set ms [expr {[clock milliseconds] - $::win::timing_t0($w)}]
	catch {
		set fh [open [file join $::scidLogDir win-timing.log] a]
		puts $fh "$name mark $phase=${ms}ms"
		close $fh
	}
}
# TEMP: records when the toplevel itself mapped.
proc ::win::timingProbeMapped {w} {
	if {![winfo exists $w]} { return }
	if {![info exists ::win::timing_($w)]} { return }
	set d $::win::timing_($w)
	if {[dict get $d map] ne ""} { return }
	set pending {}
	catch {
		foreach id [after info] {
			set what [after info $id]
			if {[lindex $what 1] ne "idle"} { continue }
			set script [lindex $what 0]
			if {[string first timingProbe $script] >= 0} { continue }
			regsub -all {\s+} $script " " script
			if {[string length $script] > 70} {
				set script "[string range $script 0 67]..."
			}
			lappend pending $script
		}
	}
	dict set d map [clock milliseconds]
	dict set d pending $pending
	set ::win::timing_($w) $d
	after idle [list ::win::timingProbeDrawn $w]
}
# TEMP: records the first idle pass after the map and writes the log line.
proc ::win::timingProbeDrawn {w} {
	if {![info exists ::win::timing_($w)]} { return }
	set d $::win::timing_($w)
	if {[dict get $d drawn] ne "" || [dict get $d map] eq ""} { return }
	set now [clock milliseconds]
	dict set d drawn $now
	set ::win::timing_($w) $d
	set t0 [dict get $d t0]
	set tmap [dict get $d map]
	set name [string trimleft $w .]
	if {$name eq ""} { set name "." }
	set tbuild [dict get $d built]
	set build [expr {$tbuild ne "" ? $tbuild - $t0 : $now - $t0}]
	set pending [dict get $d pending]
	catch {
		set fh [open [file join $::scidLogDir win-timing.log] a]
		puts $fh "$name build=${build}ms show=[expr {$tmap - $t0}]ms draw=[expr {$now - $tmap}]ms idle=[llength $pending]"
		if {[llength $pending]} {
			puts $fh "$name pending={$pending}"
		}
		close $fh
	}
	after idle [list ::win::timingProbePost $w $now]
}
# TEMP: records the next idle turn after the first and closes the window's timing.
proc ::win::timingProbePost {w tfirst} {
	if {![info exists ::win::timing_($w)]} { return }
	set name [string trimleft $w .]
	if {$name eq ""} { set name "." }
	set post [expr {[clock milliseconds] - $tfirst}]
	catch {
		set fh [open [file join $::scidLogDir win-timing.log] a]
		puts $fh "$name post=${post}ms"
		close $fh
	}
	unset ::win::timing_($w)
}

# ::win::rememberGeometry w
#   Records the window's current geometry in memory. The options file is written
#   at exit (or by Options -> Save options), which is what makes the position
#   survive a restart without a disk write per resize.
proc ::win::rememberGeometry {w} {
	if {![winfo exists $w]} { return }
	# A restore is on its way: what the window measures now is its natural size,
	# and remembering that would replace the default or saved geometry the restore
	# is about to apply.
	if {[info exists ::win::restorePending($w)]} { return }
	# isDocked answers a list, and any list is not "": the notebook it names is
	# the first element, and only an empty one means the window is not a tab.
	if {[lindex [::win::isDocked $w] 0] ne ""} { return }
	if {[catch {wm geometry $w} geom]} { return }
	if {$geom eq ""} { return }
	if {![::win::saneGeometry $geom]} { return }
	set ::winGeometry($w) $geom
}

# ::win::saneGeometry geom
#   Whether a geometry is worth remembering: a window reports one before it has
#   been laid out (1x1), and remembering that would bring it back as a dot.
proc ::win::saneGeometry {geom} {
	if {![regexp {^([0-9]+)x([0-9]+)} $geom -> gw gh]} { return 1 }
	return [expr {$gw > 1 && $gh > 1}]
}

# ::win::clampGeometry geom
#   A stored geometry clamped to the screen: a size no larger than it, and a
#   position that keeps the whole window on it. A window saved at a place the
#   screen no longer reaches - a monitor that has been unplugged, a desktop that
#   is now smaller - must not open somewhere it cannot be seen or grabbed.
#
#   Tk 8.6 has no query for the virtual desktop, so a second monitor's negative
#   coordinates are clamped onto the primary screen as well.
proc ::win::clampGeometry {geom} {
	if {![regexp {^([0-9]+)x([0-9]+)([+-][0-9]+)([+-][0-9]+)$} $geom -> w h xs ys]} {
		return $geom
	}
	set sw [winfo screenwidth .]
	set sh [winfo screenheight .]
	if {$sw < 1 || $sh < 1} { return $geom }
	set w [expr {$w > $sw ? $sw : $w}]
	set h [expr {$h > $sh ? $sh : $h}]
	set x [scan $xs %d]
	set y [scan $ys %d]
	set maxx [expr {$sw - $w}]
	set maxy [expr {$sh - $h}]
	if {$x > $maxx} { set x $maxx }
	if {$y > $maxy} { set y $maxy }
	if {$x < 0} { set x 0 }
	if {$y < 0} { set y 0 }
	return "${w}x${h}+$x+$y"
}

# Close a window, independently of its docked state.
# If the window is undocked the window geometry is saved.
proc ::win::closeWindow {w} {
	lassign [::win::isDocked $w] docked_nb w
	if {$docked_nb ne ""} {
		::docking::remove_tab $w $docked_nb
		lappend ::docking::prev_nb [list $docked_nb $w]
		set ::docking::prev_nb [lsort -unique -index 1 $::docking::prev_nb]
	} else {
		::win::saveWinGeometry $w
	}
	destroy $w
}

# Returns a list containing the names of the opened windows:
# (function definition moved below)


# if undocked window : sets the title of the toplevel window.
# if docked : sets the name of the tab.
# TODO: ::win::setTitle
proc setTitle { w title } {
	lassign [::win::isDocked $w] docked_nb w
	if {$docked_nb ne ""} {
		# in docked mode trim down title to spare space
		if {[string equal -length 15 $title "scidCommunity: "]} {
			set title [string range $title 15 end]
		} elseif {[string equal -length 16 $title "ScidCommunity - "]} {
			set title [string range $title 16 end]
		}
		# Writing the tab text is not free: the notebook re-measures the whole
		# tab strip, ~20ms here. The position-change chain asks for the same
		# title on every ply, so write it only when it would actually change.
		if {![catch {$docked_nb tab $w -text} current] && $current eq $title} {
			return
		}
		$docked_nb tab $w -text $title
	} else {
		if {![catch {wm title $w} current] && $current eq $title} {
			return
		}
		wm title $w $title
	}
}

# Return a list containing the name of the menu (or "" if a menu do not exists)
# and the unadultered window's name (no fdock)
# param w: the window's name (with or without fdock)
proc ::win::getMenu {w} {
	lassign [::win::isDocked $w] docked_nb wnd
	if {[string equal -length 6 $wnd ".fdock"]} {
		set w [string replace $wnd 1 5]
	}
	if {[info exists ::win::menu_($wnd)]} {
		return [list $::win::menu_($wnd) $w]
	}
	return [list "" $w]
}

# The label of the entry that docks an undocked window back. It is text because
# Windows does not show an image in a menubar.
set ::win::dockLabel "\u2b13"

# Whether the menubar $m starts with the entry that docks its window back.
proc ::win::hasDockEntry {m} {
	return [expr {![catch {$m entrycget 0 -label} label] && $label eq $::win::dockLabel}]
}

# Moves the ::MenuLabels records of the menubar $m by $by entries: they name an
# entry by its index, and the dock entry comes and goes in front of the others.
proc ::win::shiftMenuLabels {m by} {
	set records [array get ::MenuLabels "$m,*"]
	array unset ::MenuLabels "$m,*"
	foreach {key label} $records {
		set idx [expr {[lindex [split $key ","] 1] + $by}]
		if {$idx >= 0} { set ::MenuLabels($m,$idx) $label }
	}
}

# Puts the entry that docks $wnd back at the start of its menubar $m.
proc ::win::addDockEntry {wnd m} {
	if {[::win::hasDockEntry $m]} { return }
	set cmd [list ::win::dockWindow $wnd]
	if {$::macOS} {
		# The menubar of macOS shows only the entries that open a menu.
		# Its label is set when it opens, in the language of that moment.
		menu $m.dock -tearoff 0 \
			-postcommand "[list $m.dock] entryconfigure 0 -label \[::tr Dock\]"
		$m.dock add command -label [::tr Dock] -command $cmd
		$m insert 0 cascade -label $::win::dockLabel -menu $m.dock
	} else {
		$m insert 0 command -label $::win::dockLabel -command $cmd
	}
	::win::shiftMenuLabels $m 1
}

proc ::win::removeDockEntry {m} {
	if {![::win::hasDockEntry $m]} { return }
	$m delete 0
	destroy $m.dock
	::win::shiftMenuLabels $m -1
}

# Adds the gear of an undocked window without a menu, if it has one, to the
# menubar made for its dock entry.
proc ::win::addGearEntry {wnd m} {
	if {![info exists ::win::gearCommand_($wnd)]} { return }
	if {$::macOS} { set m $m.dock }
	$m add command -label "\u2699" -command $::win::gearCommand_($wnd)
}

# if undocked window : sets the menu of the toplevel window. A window undocked
#                      with ::win::undockWindow also gets the dock entry in it.
# if docked : displays a gear (menu) and a close icon in the tab.
# param w: the window's name (without fdock)
# TODO: ::win::setMenu
proc setMenu {w m} {
	lassign [::win::isDocked $w] docked_nb wnd
	if {$docked_nb ne ""} {
		$docked_nb tab $wnd -image [::docking::tabMenuImage] -compound left
	} elseif {[info exists ::docking::notebook_name($wnd)]} {
		::win::addDockEntry $wnd $m
		$w configure -menu $m
		# A window that opens undocked had no menu yet when it was undocked.
		destroy $w.dockmenu
	} else {
		$w configure -menu $m
	}
	set ::win::menu_($wnd) $m
}

# Gives a window without a menu the gear of the windows that have one: a click
# on it runs $cmd. An undocked window has it next to the dock entry.
# param w: the window's name (without fdock)
proc ::win::setGearCommand {w cmd} {
	lassign [::win::isDocked $w] docked_nb wnd
	set ::win::gearCommand_($wnd) $cmd
	if {$docked_nb ne ""} {
		$docked_nb tab $wnd -image [::docking::tabMenuImage] -compound left
	} elseif {[winfo exists $w.dockmenu]} {
		::win::addGearEntry $wnd $w.dockmenu
	}
}

# Save the geometry of an undocked toplevel window.
proc ::win::saveWinGeometry {w} {
	lassign [::win::isDocked $w] docked_nb
	if {$docked_nb eq ""} {
		update idletasks
		if {[wm state $w] == "zoomed"} {
			set ::winGeometry($w) "zoomed"
		} else {
			set ::winGeometry($w) [wm geometry $w]
		}
	}
}

# Restore the geometry of an undocked toplevel window.
# return true if a stored geometry was available.
#
#   The "a restore is on its way" flag stays up until the size is on the window.
#   Applying a geometry flushes idle work - the window maps - and the <Configure>
#   that follows would otherwise be remembered as the window's own size, which
#   replaces the size being restored with the window's natural one.
proc ::win::restoreWinGeometry {w} {
	if {![winfo exists $w]} {
		unset -nocomplain ::win::restorePending($w)
		return 0
	}
	set res 0
	try {
		set res [::win::applyStoredGeometry $w]
	} finally {
		unset -nocomplain ::win::restorePending($w)
	}
	return $res
}

# ::win::applyStoredGeometry w
#   Puts the remembered geometry of `w` on it, if there is one this build can
#   use, and makes sure the window is at least as big as its content.
proc ::win::applyStoredGeometry {w} {
	# A docked window is a tab of the main window and has no place of its own.
	lassign [::win::isDocked $w] docked_nb
	if {$docked_nb ne ""} { return 0 }
	if {[info exists ::winGeometry($w)]} {
		if {![::win::saneGeometry $::winGeometry($w)]} { return 0 }
		if {$::winGeometry($w) == "zoomed"} {
			if { $::windowsOS || $::macOS } {
				wm state $w zoomed
			} else {
				wm attributes $w -zoomed
			}
		} else {
			set stored [::win::clampGeometry $::winGeometry($w)]
			wm geometry $w $stored
			# Measured against the size that was asked for: the window may not
			# be laid out yet, and what it measures now is a dot.
			::win::growToContent $w $stored
		}
		return 1
	}
	# Nothing stored: the window opens at the size its content asks for, which
	# is also the floor a restored size has to meet.
	::win::growToContent $w
	return 0
}

# ::win::contentSize w
#   The size the window's own controls ask for, no larger than the screen.
proc ::win::contentSize {w} {
	update idletasks
	set nw [winfo reqwidth $w]
	set nh [winfo reqheight $w]
	set sw [winfo screenwidth .]
	set sh [winfo screenheight .]
	if {$sw > 1 && $nw > $sw} { set nw $sw }
	if {$sh > 1 && $nh > $sh} { set nh $sh }
	return [list $nw $nh]
}

# ::win::growToContent w
#   Makes a window big enough for its content, never smaller. A geometry saved
#   when the window had fewer controls must not hide the ones it has now: the
#   size grows to what the content asks for.
proc ::win::growToContent {w {base ""} {tries 10}} {
	if {![winfo exists $w]} { return }
	lassign [::win::contentSize $w] nw nh
	if {$base ne "" && [regexp {^([0-9]+)x([0-9]+)} $base -> cw ch]} {
		# The size the window was asked for. A window that has not been laid out
		# yet measures 1x1, and that is a dot, not a size to grow from.
	} else {
		set cw [winfo width $w]
		set ch [winfo height $w]
		if {$cw <= 1 || $ch <= 1} {
			if {$tries > 0} {
				after 30 [list ::win::growToContent $w {} [expr {$tries - 1}]]
			}
			return
		}
	}
	if {$nw <= $cw && $nh <= $ch} { return }
	set ww [expr {$nw > $cw ? $nw : $cw}]
	set wh [expr {$nh > $ch ? $nh : $ch}]
	catch { wm geometry $w ${ww}x${wh}+[winfo x $w]+[winfo y $w] }
}

# ::win::resetAllGeometry
#   Forget every saved position and size, and put the windows that are open back
#   to the size their content asks for. Windows that are closed pick their
#   default up the next time they open. This is the way out of a window whose
#   controls no longer fit: nothing else in the program lets the reader say
#   "start over" for every window at once.
proc ::win::resetAllGeometry {} {
	set open {}
	foreach wnd [array names ::winGeometry] {
		if {[winfo exists $wnd]} { lappend open $wnd }
		set ::winGeometry($wnd) ""
	}
	foreach wnd $open {
		lassign [::win::isDocked $wnd] docked_nb top
		if {$docked_nb ne ""} { continue }
		if {![winfo exists $top]} { continue }
		lassign [::win::contentSize $top] nw nh
		catch { wm geometry $top ${nw}x${nh} }
		after idle [list ::win::growToContent $top]
	}
	return
}

# Return a list containing:
# - the name of the notebook containing the window ("" if undocked)
# - the name of the top parent window
proc ::win::isDocked {wnd} {
	# Get the window at the top of the hierarchy (not the toplevel). A toplevel
	# is its own window: a dialog whose path is nested under another window's
	# name - .engineWin1.reviewSettings - is not that window, even when the
	# window it is named under is docked.
	if {![winfo exists $wnd] || [winfo toplevel $wnd] ne $wnd} {
		regexp {[.]\w*} "$wnd" wnd
	}
	set f ".fdock[string range $wnd 1 end]"
	if {[winfo exists $f]} { set wnd $f }

	set docked_nb [ ::docking::find_tbn $wnd ]
	return [list $docked_nb $wnd]
}

# Undock a toplevel window
proc ::win::undockWindow { wnd srctab {title ""} } {
	# The default widgets' bindtags is an empty list that's dynamically
	# resolved to window's name, window's class, window's toplevel and all.
	# Setting the bindtags we get the same docked/undocked event propagation.
	set children $wnd
	while {$children ne ""} {
		set tmp {}
		foreach elem $children {
			lappend tmp {*}[winfo children $elem]
			bindtags $elem [bindtags $elem]
		}
		set children $tmp
	}

	if {$srctab ne "" } {
		set old_options [::docking::remove_tab $wnd $srctab]
		set title "scidCommunity: [dict get $old_options -text]"
	}

	wm manage $wnd
	wm title $wnd $title
	wm protocol $wnd WM_DELETE_WINDOW "::win::closeWindow $wnd"

	# Remember the source notebook. From here on ::setMenu adds the dock entry.
	set ::docking::notebook_name($wnd) $srctab

	lassign [::win::getMenu $wnd] menu wmenu
	if {$menu ne ""} {
		#HACK: In Linux (tk8.6.8) without "update idletasks"
		#      sometimes the menu is not shown.
		update idletasks
		::setMenu $wmenu $menu
	} else {
		# The window has no menu, or not yet: make one for the dock entry. It is
		# a child of $wmenu because $wnd may be a container, which cannot have
		# children.
		set menu $wmenu.dockmenu
		destroy $menu
		menu $menu -tearoff 0
		::win::addDockEntry $wnd $menu
		::win::addGearEntry $wnd $menu
		$wmenu configure -menu $menu
	}

	#HACK: In Linux (tk8.6.8) without "after idle after 1"
	#      sometimes the geometry is not restored correctly.
	set ::win::restorePending($wnd) 1
	after idle after 1 "::win::restoreWinGeometry $wnd"
}

# Dock a toplevel window
proc ::win::dockWindow {wnd} {
	::win::saveWinGeometry $wnd
	# in docked mode trim down title to spare space
	set title [wm title $wnd]
	if {[string equal -length 15 $title "scidCommunity: "]} {
		set title [string range $title 15 end]
	}

	lassign [::win::getMenu $wnd] menu wmenu
	$wmenu configure -menu {}

	# Temporarily unbind <Destroy> on the embedded toplevel to prevent
	# wm forget from cascading into window-specific destroy handlers
	if {[string equal -length 6 $wnd ".fdock"]} {
		set toplevel [string replace $wnd 1 5]
		if {[winfo exists $toplevel]} {
			set savedDestroy [bind $toplevel <Destroy>]
			bind $toplevel <Destroy> {}
		}
	}

	wm forget $wnd

	# Remove the dock entry added by undockWindow
	if {$menu eq ""} {
		destroy $wmenu.dockmenu
	} else {
		::win::removeDockEntry $menu
	}

	if {[winfo exists $::docking::notebook_name($wnd)]} {
		set dsttab $::docking::notebook_name($wnd)
	} else {
		set dsttab [::docking::choose_notebook $wnd]
	}
	unset -nocomplain ::docking::notebook_name($wnd)
	::docking::insert_tab $wnd $dsttab end \
		[list -text $title -image tb_close -compound left]

	# Restore <Destroy> binding
	if {[info exists savedDestroy]} {
		bind $toplevel <Destroy> $savedDestroy
	}

	update
	if {$menu ne ""} { ::setMenu $wmenu $menu }
	if {[info exists ::win::gearCommand_($wnd)]} {
		::win::setGearCommand $wmenu $::win::gearCommand_($wnd)
	}
}

# Toggle the docked/undocked status of a window
# param wnd: the (child) widget
proc ::win::toggleDocked {wnd} {
	lassign [::win::isDocked $wnd] docked_nb wnd

	# Check if the window can be docked/undocked
	if {[winfo class $wnd] ne "Frame"} {
		return
	}

	if {$docked_nb ne ""} {
		::win::undockWindow $wnd $docked_nb
	} else {
		::win::dockWindow $wnd
	}
}

proc ::win::manageWindow {wnd title} {
	unset -nocomplain ::win::menu_($wnd)
	unset -nocomplain ::win::gearCommand_($wnd)
	unset -nocomplain ::docking::notebook_name($wnd)

	if { [info exists ::docking::layout_dest_notebook]} {
		set dsttab $::docking::layout_dest_notebook
		set docked [expr { $dsttab ne "undocked" }]
	} else  {
		set docked $::windowsDock
	}
	if {$docked} {
		if {![info exists dsttab]} {
			set dsttab [::docking::choose_notebook $wnd]
		}
		::docking::insert_tab $wnd $dsttab end \
			[list -text $title -image tb_close -compound left]
	} else {
		::win::undockWindow $wnd "" $title
	}
}

# createDialog
#   Standard initialize a toplevel window with unique attributes
#   y is used for windows with menu. They do not need a border on the top and call with y=0
#
#   -remember 1 gives the dialog the geometry memory a window has: it comes back
#   where and at the size it was left. A dialog that sizes itself after its
#   content (most of them) does not ask for it - a size that was right for one
#   question is not right for the next - so it is off unless the caller says so.
proc ::win::createDialog {w {y 10} args} {
	array set o {-remember 0}
	array set o $args
	# TEMP: window-open timing probe (development only; remove before the PR).
	set _timingT0 [clock milliseconds]
	toplevel $w -padx 10 -pady $y
	::win::timingProbeStart $w $_timingT0
	::applyThemeColor_background $w

	# Give window managers enough metadata to handle Scid dialogs as dialogs.
	# Some tiling WMs use these hints to decide whether a window should float.
	catch { wm transient $w . }
	catch { wm group $w . }
	catch { wm attributes $w -type dialog }

	if {$o(-remember)} {
		# The dialog is where it is left, like a window: remembered as it is
		# moved and restored clamped to the screen, so a position from a
		# monitor that is gone does not hide it.
		set ::win::restorePending($w) 1
		bind $w <Configure> [list ::win::rememberGeometry $w]
		after idle [list ::win::restoreWinGeometry $w]
	}

	if {[isHyprlandSession]} {
		after idle [list centerWindowHyprland $w]
	}
	# TEMP: window-open timing probe (development only; remove before the PR).
	::win::timingProbeBuilt $w
}

# Make sure that a window is visible
proc ::win::makeVisible { wnd } {
	lassign [::win::isDocked $wnd] wnd_nb wnd_top
	if {$wnd_nb ne ""} {
		$wnd_nb select $wnd_top
		set wnd_top [winfo toplevel $wnd_top]
	}
	::raise $wnd_top
	wm deiconify $wnd_top
}

################################################################################
#
#     DockingFramework
#
#     Code is inspired by
#     http://wiki.tcl.tk/21846
#     which is published under BSD license
#
################################################################################

# Returns a list containing the names of the opened windows:
proc ::win::getWindows {} {
	set res {}
	foreach undocked [array names ::docking::notebook_name] {
		if {[winfo exists $undocked]} {
			 lappend res $undocked
		}
	}
	foreach noteb [array names ::docking::tbs] {
        if {![winfo exists $noteb]} { continue }
		foreach docked [$noteb tabs] {
			 lappend res $docked
		}
	}
	return $res
}

namespace eval docking {
  # associates notebook to paned window
  variable tbs
  variable prev_nb {}
  # pixels between the close icon and the gear of tabMenuImage
  variable tabMenuGap 2
}

# The tab image of a docked window with a menu or a gear command: the close
# icon, where every other tab has it, then the gear.
proc ::docking::tabMenuImage {} {
	if {"tb_tabmenuclose" ni [image names]} {
		image create photo tb_tabmenuclose
		::docking::fillTabMenuImage_
	}
	return tb_tabmenuclose
}

# The gear (12 px, ::icon::tb_tabgear) is light in dark themes: the theme
# code reloads the icons and then sets ::_iconsLoaded, so the image is
# rebuilt from the new gear after every theme change.
proc ::docking::fillTabMenuImage_ {args} {
	if {"tb_tabmenuclose" ni [image names]} { return }
	set gear ::icon::tb_tabgear
	set closeW [image width tb_close]
	set h [image height tb_close]
	tb_tabmenuclose blank
	tb_tabmenuclose configure -height $h \
		-width [expr {$closeW + $::docking::tabMenuGap + [image width $gear]}]
	tb_tabmenuclose copy tb_close -to 0 0
	# 1 px below centre: the gear's weight sits high in its box, unlike the X.
	tb_tabmenuclose copy $gear -to [expr {$closeW + $::docking::tabMenuGap}] \
		[expr {($h - [image height $gear]) / 2 + 1}]
}
trace add variable ::_iconsLoaded write ::docking::fillTabMenuImage_

################################################################################
# find notebook, corresponding to path
proc ::docking::find_tbn {path} {
  foreach tb [array names ::docking::tbs] {
    if {![winfo exists $tb]} { continue }
    if {[lsearch -exact [$tb tabs] $path]>=0} {
      return $tb
    }
  }
  return {}
}

################################################################################
# always keep .pw paned window
proc ::docking::_cleanup_tabs {srctab} {
  variable tbs

  # if srctab is empty, then remove it
  if {[llength [$srctab tabs]]==0} {
    set pw $tbs($srctab)
    unset tbs($srctab)
    catch {destroy $srctab}
    #set pw $tbs($srctab)
    #unset tbs($srctab)

    while {[llength [$pw panes]]==0} {
      set parent [winfo parent $pw]

      if {$pw == ".pw"} {
        break
      }
      catch {destroy $pw}
      set pw $parent
    }

  }
}
################################################################################
################################################################################
################################################################################


# The coefficients for the selections of the container Notebook
# have been calculated doing a linear regression of this matrix:
# board   tabs    tabs^2   similar  sim^2   sim^3   area     fitness
# 0       0       0        0        0       0       0,9      120900
# 0       0       0        0        0       0       0,5      120500
# 0       0       0        0        0       0       0,1      120100
# 0       5       25       5        25      125     0,9      99900
# 0       5       25       5        25      125     0,5      99500
# 0       5       25       5        25      125     0,1      99100
# 0       3       9        3        9       27      0,9      93900
# 0       3       9        3        9       27      0,5      93500
# 0       3       9        3        9       27      0,1      93100
# 0       2       4        2        4       8       0,9      87900
# 0       2       4        2        4       8       0,5      87500
# 0       2       4        2        4       8       0,1      87100
# 0       4       16       3        9       27      0,9      81900
# 0       4       16       3        9       27      0,5      81500
# 0       4       16       3        9       27      0,1      81100
# 0       3       9        2        4       8       0,9      75900
# 0       3       9        2        4       8       0,5      75500
# 0       3       9        2        4       8       0,1      75100
# 0       2       4        1        1       1       0,9      69900
# 0       2       4        1        1       1       0,5      69500
# 0       2       4        1        1       1       0,1      69100
# 0       3       9        1        1       1       0,9      63900
# 0       3       9        1        1       1       0,5      63500
# 0       3       9        1        1       1       0,1      63100
# 0       2       4        1        1       1       0,9      57900
# 0       2       4        1        1       1       0,5      57500
# 0       2       4        1        1       1       0,1      57100
# 0       1       1        0        0       0       0,9      39900
# 0       1       1        0        0       0       0,5      39500
# 0       1       1        0        0       0       0,1      39100
# 0       3       9        0        0       0       0,9      33900
# 0       3       9        0        0       0       0,5      33500
# 0       3       9        0        0       0       0,1      33100
# 1       2       4        1        1       1       0,9      9900
# 1       2       4        1        1       1       0,5      9500
# 1       2       4        1        1       1       0,1      9100
# 1       1       1        0        0       0       0,9      7900
# 1       1       1        0        0       0       0,5      7500
# 1       1       1        0        0       0       0,1      7100
# 1       2       4        0        0       0       0,9      5900
# 1       2       4        0        0       0       0,5      5500
# 1       2       4        0        0       0       0,1      5100
# Improving the matrix and recalculating can improve the select algorithm
proc ::docking::choose_notebook { path } {
    lassign [lsearch -index 1 -inline $::docking::prev_nb $path] prev_dest
    if {[winfo exists $prev_dest]} { return $prev_dest }

    set dsttab {}
    set best_fitting ""
    foreach tb [array names ::docking::tbs] {
      if {[winfo class $tb] != "TNotebook"} { continue }

      set tabs [$tb tabs]

      # Features
      set feat(0) 1
      set coeff(0) "105622.84"
      # number of boards
      set feat(1) [llength [lsearch -all -regexp $tabs ".*main"]]
      set coeff(1) "-48019.31"
      # number of tabs
      set feat(2) [llength $tabs]
      set coeff(2) "-51266.84"
      # number of tabs^2
      set feat(3) [expr { $feat(2) * $feat(2) }]
      set coeff(3) "8661.97"
      # number of similar windows
      set name_striptrailnum [regsub {\d*$} $path ""]
      set feat(4) [llength [lsearch -all -regexp $tabs ".*$name_striptrailnum.*"]]
      set coeff(4) "40000.0"
      # number of similar windows^2
      set feat(5) [expr { $feat(4) * $feat(4) }]
      set coeff(5) "3000.0"
      # number of similar windows^3
      set feat(6) [expr { $feat(4) * $feat(4) * $feat(4) }]
      set coeff(6) "300.0"
      # ratio between the area of the notebook and the screen
      set feat(7) [expr { double([winfo width $tb] * [winfo height $tb]) }]
      set feat(7) [expr { $feat(7) / ([winfo screenwidth $tb] * [winfo screenheight $tb]) }]
      set coeff(7) "1000"

      set fit 0;
      for {set i 0} {$i < [array size feat]} {incr i} {
        set fit [expr { $fit + $feat($i) * $coeff($i)}]
      }

      if {$best_fitting == "" || $fit > $best_fitting} {
        set best_fitting $fit
        set dsttab $tb
      }
    }
    return $dsttab
}

# Insert a window into a notebook
proc ::docking::insert_tab {wnd dest_noteb {dest_pos "end"} {options ""}} {
	$dest_noteb insert $dest_pos $wnd {*}$options
	$dest_noteb select $wnd
	raise $wnd
}

# Remove a window from a notebook
proc ::docking::remove_tab {wnd src_noteb} {
	set options [$src_noteb tab $wnd]
	$src_noteb forget $wnd
	::docking::_cleanup_tabs $src_noteb
	return $options
}

proc ::docking::generate_unique_path_ { prefix } {
	set tmp 0
	while {[winfo exists $prefix$tmp]} {
		incr tmp
	}
	return "$prefix$tmp"
}

# Move a window between two different notebooks
proc ::docking::move_tab_ {wnd src_noteb dest_noteb {dest_pos "end"} } {
	set options [::docking::remove_tab $wnd $src_noteb]
	if {[string length $dest_noteb] == 1} {
		set idx [::docking::orient_pw_ $src_noteb $dest_noteb]
		if {$dest_noteb eq "s" || $dest_noteb eq "e"} {
			incr idx
		}
		set pw $::docking::tbs($src_noteb)
		set dest_noteb [::docking::generate_unique_path_ $pw.tb]
		::docking::create_notebook_ $dest_noteb
		::docking::insert_notebook_ $pw $idx $dest_noteb
	}
	::docking::insert_tab $wnd $dest_noteb $dest_pos $options
}

# Given a notebook, orient its paned window so that a new notebook can be added
# in the wanted direction. Return the idx of the notebook.
proc ::docking::orient_pw_ {tbn anchor} {
	variable tbs

	if {$anchor=="w" || $anchor=="e"} {
		set orient "horizontal"
	} else {
		set orient "vertical"
	}

	set pw $tbs($tbn)
	set idx [lsearch -exact [$pw panes] $tbn]

	if {[$pw cget -orient] ne $orient} {
		# create new paned window
		set old_pw $pw
		set pw [::docking::generate_unique_path_ $pw.pw]
		ttk::panedwindow $pw -orient $orient
		lower $pw
		# move old notebook
		$old_pw forget $tbn
		::docking::insert_notebook_ $pw end $tbn
		::docking::insert_pane_ $old_pw $idx $pw
		set idx 0
	}
	return $idx
}

# Insert a new pane into a paned window
proc ::docking::insert_pane_ {pw idx wnd} {
	if {$idx ne "end" && $idx >= [llength [$pw panes]]} {
		set idx "end"
	}
	$pw insert $idx $wnd -weight 1
}

# Insert a notebook into a paned window
proc ::docking::insert_notebook_ {pw idx noteb} {
	::docking::insert_pane_ $pw $idx $noteb
	set ::docking::tbs($noteb) $pw
}

# Create a new notebook
proc ::docking::create_notebook_ {path} {
	set noteb [ttk::notebook $path -width 1 -height 1]
	bind $noteb <B1-Motion> {
		if {[info exists ::docking::motion_]} { continue }
		set ::docking::motion_ [::docking::identify_tab_ %W %x %y]
		if {[lindex $::docking::motion_ 0] eq ""} {
			# Do nothing if motion started outside a tab
			continue
		}
		if {[lindex $::docking::motion_ 1]} {
			# Not a motion event if it starts and ends over the icon
			unset ::docking::motion_
		} else {
			%W configure -cursor hand2
		}
	}
	bind $noteb <ButtonRelease-1> {
		if {[info exists ::docking::motion_]} {
			%W configure -cursor {}
			::docking::manage_motion_ %W %X %Y
		} else {
			::docking::manage_click_ %W %X %Y %x %y
		}
	}
	bind $noteb <ButtonRelease-$::MB3> {
		::docking::manage_rightclick_ %W %X %Y %x %y
	}
	return $noteb
}

# Given the x y coords relative to a notebook, returns a list containing the
# index of the tab (or ""), true if the point given is over the tab's image,
# and which half of the gear-and-close image it is over ("menu" or "close";
# "" for any other image).
proc ::docking::identify_tab_ {noteb localX localY} {
	set isIcon 0
	set part ""
	set tab [$noteb identify tab $localX $localY]
	if {$tab ne ""} {
		set icon [$noteb tab $tab -image]
		if {$icon ne ""} {
			# x from where the icon starts; the padding before it counts as icon.
			set x [expr {$localX - [::docking::iconStart_ $noteb $tab $localX $localY]}]
			if {$x < [image width $icon]} {
				set isIcon 1
				if {$icon eq "tb_tabmenuclose"} {
					set closeEnd [expr {[image width tb_close] + $::docking::tabMenuGap / 2}]
					set part [expr {$x < $closeEnd ? "close" : "menu"}]
				}
			}
		}
	}
	return [list $tab $isIcon $part]
}

# Where the icon of a tab starts, as an x of the notebook: the left end of the
# tab's label element, which holds it. Themes pad tabs differently (measured:
# 2 px in the Scid themes, 4-6 in default, vista and winnative, 8 in clam,
# which identifies the label as its focus ring); 4 if neither is found.
proc ::docking::iconStart_ {noteb tab localX localY} {
	set left $localX
	while {$left > 0 && [$noteb identify tab [expr {$left - 1}] $localY] eq $tab} {
		incr left -1
	}
	set focus ""
	for {set x $left} {$x <= $localX} {incr x} {
		set element [$noteb identify element $x $localY]
		if {[string match *label $element]} { return $x }
		if {$focus eq "" && [string match *focus $element]} { set focus $x }
	}
	if {$focus ne ""} { return $focus }
	return [expr {$left + 4}]
}

# Relocate tabs in response to drag events.
proc ::docking::manage_motion_ {src_noteb x y} {
	lassign $::docking::motion_ src_tab
	unset ::docking::motion_
	if {$src_tab eq ""} { return }

	set wnd [lindex [$src_noteb tabs] $src_tab]
	set dest_noteb [winfo containing $x $y]
	if {$dest_noteb eq ""} {
		::win::undockWindow $wnd $src_noteb
		return
	}
	if {![info exists ::docking::tbs($dest_noteb)]} {
		return
	}

	set localX [expr $x-[winfo rootx $dest_noteb]]
	set localY [expr $y-[winfo rooty $dest_noteb]]
	set dest_pos [$dest_noteb identify tab $localX $localY]
	if {$dest_pos eq ""} { set dest_pos "end" }

	if {$src_noteb eq $dest_noteb} {
		$dest_noteb insert $dest_pos $wnd
	} else {
		::docking::move_tab_ $wnd $src_noteb $dest_noteb $dest_pos
	}
}

# Special handling of a left click on a tab's icon: the gear shows the
# window's menu or runs its gear command, the close icon closes the window.
proc ::docking::manage_click_ {noteb x y localX localY} {
	lassign [::docking::identify_tab_ $noteb $localX $localY] tab isIcon part
	if {$tab eq "" || ! $isIcon} { return }

	set wnd [lindex [$noteb tabs] $tab]
	lassign [::win::getMenu $wnd] menu
	if {$menu ne "" && $part ne "close"} {
		# On Windows the selected menu command runs inside the native modal
		# loop of "$menu post": if the command destroys its own window (and
		# with it $menu, e.g. File/Close), tk_popup fails while unwinding.
		# Ignore the error in that case, re-raise it otherwise.
		if {[catch {tk_popup $menu $x $y} err] && [winfo exists $menu]} {
			error $err
		}
	} elseif {$part eq "menu" && [info exists ::win::gearCommand_($wnd)]} {
		uplevel #0 $::win::gearCommand_($wnd)
	} else {
		::win::closeWindow $wnd
	}
}

# Right click on a tab label: show a windows management menu.
proc ::docking::manage_rightclick_ {noteb x y localX localY} {
	lassign [::docking::identify_tab_ $noteb $localX $localY] tab isIcon
	if {$tab eq "" || $isIcon} { return }

	$noteb select $tab

	set noteb_tabs [$noteb tabs]
	set state [expr { [llength $noteb_tabs] > 1 ? "normal" : "disabled" }]
	set wnd [lindex $noteb_tabs $tab]

	set m .ctxtMenu
	if { [winfo exists $m] } { destroy $m }
	menu $m -tearoff 0
	$m add command -label [ ::tr DockTop ] -state $state \
		-command "::docking::move_tab_ $wnd $noteb n"
	$m add command -label [ ::tr DockBottom ] -state $state \
		-command "::docking::move_tab_ $wnd $noteb s"
	$m add command -label [ ::tr DockLeft ] -state $state \
		-command "::docking::move_tab_ $wnd $noteb w"
	$m add command -label [ ::tr DockRight ] -state $state \
		-command "::docking::move_tab_ $wnd $noteb e"
	# Main board can not be closed
	$m add separator
	$m add command -label [ ::tr Undock ] -command "::win::undockWindow $wnd $noteb"
	if { $wnd != ".main" } {
		$m add command -label [ ::tr Close ] -command "::win::closeWindow $wnd"
	}
	tk_popup $m $x $y
}

################################################################################
# Layout management
################################################################################

################################################################################
# saves layout (bail out if some windows cannot be restored like FICS)
proc ::docking::layout_save { slot } {
  #TODo: Save FICS window

  # on Windows the geometry is false if the window was maximized (x and y offsets are the ones before the maximization)
  set geometry [wm geometry .]
  set ::docking::layout_list($slot) [list [list "MainWindowGeometry" $geometry] ]
  if {[wm state .] == "zoomed"} {
    if { [scan $geometry "%dx%d+%d+%d" w h x y] == 4 } {
      set geometry "${w}x${h}+0+0"
      set ::docking::layout_list($slot) [list [list "MainWindowGeometry" $geometry "zoomed"] ]
    }
  }

  lappend ::docking::layout_list($slot) [ layout_save_pw .pw ]

  # Append undocked windows
  foreach wnd [array names ::docking::notebook_name] {
    if {[winfo exists $wnd]} {
      lappend ::docking::layout_list($slot) [list [list "Toplevel" $wnd]]
    }
  }
}

################################################################################
# Seeds layout slot 1, the layout startup restores, with the arrangement just
# saved into "auto".
#
# An empty slot 1 makes ::docking::layout_restore fall back to "auto", and
# "auto" is rewritten from whatever the session closed with, so a profile that
# has never run Options -> Save layout follows the last session's arrangement
# forever. Writing the same arrangement into slot 1 on the first clean exit ends
# that drift without changing the restore path. A slot 1 that already holds a
# layout is the user's own and is never touched.
#
# Returns 1 when slot 1 was seeded, so the caller can tell the user once.
proc ::docking::layout_seed_slot1 {{exit 1}} {
  # Only the exit path seeds: options.write also runs from Options -> Save
  # options, the Lichess token save and the ICCF connect, and a mid-session
  # save would pin slot 1 to the arrangement of that moment instead of the
  # one the session closes with.
  if {!$exit} {
    return 0
  }
  if {[info exists ::docking::layout_list(1)] && $::docking::layout_list(1) ne ""} {
    return 0
  }
  if {![info exists ::docking::layout_list(auto)] || $::docking::layout_list(auto) eq ""} {
    return 0
  }
  set ::docking::layout_list(1) $::docking::layout_list(auto)
  return 1
}

################################################################################
# True while a seed's notice has not been shown yet. It is read at startup and
# the marker is cleared by ::docking::layout_seed_notice_shown once the line is
# on screen: clearing it here would lose the notice when the application exits
# inside the delay before the line is drawn, because the exit save would then
# persist a marker that says "already shown".
proc ::docking::layout_seed_notice_due {} {
  return [expr {[info exists ::docking::layout_seed_notice]
      && $::docking::layout_seed_notice ? 1 : 0}]
}

# The notice has been drawn: the next start has nothing to say. The marker is
# written to the options file here rather than left for the exit save, which
# Options -> Auto Save can turn off: an exit that skips it would otherwise
# leave "say it" on disk and repeat the line at every start.
proc ::docking::layout_seed_notice_shown {} {
  set ::docking::layout_seed_notice 0
  if {[llength [info commands options.writeVar]]} {
    catch { options.writeVar ::docking::layout_seed_notice }
  }
}

################################################################################
proc ::docking::layout_save_pw {pw} {
  set ret {}

  # record sash position for each panes
  set sashpos {}
  for {set i 0} {$i < [ expr [llength [$pw panes]] -1]} {incr i} {
    lappend sashpos [$pw sashpos $i]
  }
  lappend ret [list $pw [$pw cget -orient ] $sashpos ]

  foreach p [$pw panes] {
    if {[winfo class $p] == "TNotebook"} {
      set wins [$p tabs]
      # Keep only the first glistWin in each pane
      set glistWins [lsearch -all -regexp $wins "\.(fdock)?glistWin\[0-9\]+"]
      set i [llength $glistWins]
      while {$i > 1} {
        incr i -1
        set remove [lindex $glistWins $i]
        set wins [lreplace $wins $remove $remove]
      }
      lappend ret [list "TNotebook" $p $wins ]

    } elseif {[winfo class $p] == "TPanedwindow"} {
      lappend ret [ list "TPanedwindow" [layout_save_pw $p] ]
    }
  }

  return $ret
}

################################################################################
# The windows a saved layout may restore. One table, so the restore dispatch and
# the filter that decides what a saved layout may still draw cannot disagree:
# ::docking::create_window opens a name the table lists and does nothing for one
# it does not.
#
# A layout saved by an older build names windows this one no longer has - the
# Analysis window was the last of them (#436, #437 §5). Those names are not in
# the table, so ::docking::layoutRestorableWindows drops them,
# ::docking::layoutPrune drops a notebook left with no windows, and the parent's
# sash list is trimmed to the panes that remain.

proc ::docking::windowKinds {} {
  return {
    {\.(fdock)?main}                main
    {\.(fdock)?pgnWin}              pgn
    {\.(fdock)?baseWin}             base
    {\.(fdock)?bookWin}             book
    {\.(fdock)?ecograph}            eco
    {\.(fdock)?commentWin}          comment
    {\.(fdock)?reviewProgress}      progress
    {\.(fdock)?oprepWin}            oprep
    {\.(fdock)?plist}               plist
    {\.(fdock)?tourney}             tourney
    {\.(fdock)?tgraph}              tgraph
    {\.(fdock)?glistWin([0-9]+)}    glist
    {\.(fdock)?treeWin([0-9]+)}     tree
    {\.(fdock)?engineWin([0-9]+)}   engine
    {\.(fdock)?crosstableWin}       crosstable
  }
}

# The arm of ::docking::create_window that owns this widget path, and the number
# the path carries for the arms that have one: {kind n}, or "" for a window this
# build does not have.
proc ::docking::windowKind {wnd} {
  foreach {pattern kind} [::docking::windowKinds] {
    if {![regexp $pattern $wnd]} { continue }
    set n ""
    regexp {([0-9]+)$} $wnd -> n
    return [list $kind $n]
  }
  return ""
}

# Windows a saved layout may still restore.
proc ::docking::layoutRestorableWindows {wnds} {
  set out {}
  foreach wnd $wnds {
    if {[::docking::windowKind $wnd] eq ""} { continue }
    lappend out $wnd
  }
  return $out
}

# Prune one saved paned window. Children that lose all their windows are
# dropped, and the parent's sash list is trimmed to the panes that remain: a
# sash position belongs to the boundary after a pane, and a legacy layout saved
# one for the Analysis notebook too. Returns {data paneCount}; paneCount 0 means
# the caller can leave the whole container out.
proc ::docking::layoutPrune {data} {
  lassign [lindex $data 0] pw orient sashpos
  set children {}
  set panes 0
  foreach elt [lrange $data 1 end] {
    set type [lindex $elt 0]
    if {$type eq "TNotebook"} {
      set wnds [::docking::layoutRestorableWindows [lindex $elt 2]]
      if {![llength $wnds]} { continue }
      lappend children [list TNotebook [lindex $elt 1] $wnds]
      incr panes
    } elseif {$type eq "TPanedwindow"} {
      lassign [::docking::layoutPrune [lindex $elt 1]] sub subPanes
      if {!$subPanes} { continue }
      lappend children [list TPanedwindow $sub]
      incr panes
    } else {
      lappend children $elt
      incr panes
    }
  }
  set keep [expr {$panes > 1 ? $panes - 1 : 0}]
  if {$keep > 0} {
    set sashpos [lrange $sashpos 0 [expr {$keep - 1}]]
  } else {
    set sashpos {}
  }
  return [list [concat [list [list $pw $orient $sashpos]] $children] $panes]
}

# restores paned windows and internal notebooks
proc ::docking::layout_restore_pw { data } {
  foreach elt $data {
    lassign $elt type pathName
    if {$type == "Toplevel"} {
      lappend ::docking::restore_wnds [list "undocked" $pathName ]

    } elseif {$type == "TPanedwindow"} {
      layout_restore_pw [lindex $elt 1]

    } elseif {$type == "TNotebook"} {
      ::docking::create_notebook_ $pathName
      ::docking::insert_notebook_ $pw end $pathName
      foreach wnd [lindex $elt 2] {
        lappend ::docking::restore_wnds [list $pathName $wnd]
      }

    } else {
      lassign $elt pw orient sash_positions
      if {$sash_positions ne ""} {
        lappend ::docking::restore_sashpos [ list $pw $sash_positions ]
      }
      # build a new pw
      ttk::panedwindow $pw -orient $orient
      set parent [string range $pw 0 [expr [string last "." $pw ]-1 ] ]
      if { $parent eq "" } {
        pack $pw -fill both -expand true
      } else {
        ::docking::insert_pane_ $parent end $pw
      }
    }
  }
}

proc ::docking::create_window {wnd} {
      lassign [::docking::windowKind $wnd] kind n
      if {$kind eq ""} { return }
      switch -- $kind {
      main {
        if {$::docking::layout_dest_notebook ne "undocked"} {
          ::docking::insert_tab .main $::docking::layout_dest_notebook end [list -text $::tr(Board) -compound none]
        } else {
          ::win::undockWindow .main "" $::tr(Board)
        }
      }
      pgn                             { ::pgn::OpenClose }
      base                            { ::windows::switcher::Open }
      book                            { ::book::open }
      eco                             { ::windows::eco::OpenClose }
      comment                         { ::makeCommentWin }
      progress                        { ::reviewprogress::ui::open }
      oprep                           { ::optable::makeReportWin }
      plist                           { ::plist::Open }
      tourney                         { ::tourney::Open }
      tgraph                          { ::tools::graphs::time::Open }
      glist                           { ::windows::gamelist::Open }
      tree                            { ::tree::make $n }
      engine                          { ::enginewin::Open $n }
      crosstable                      { ::crosstab::Open }
      }
}

proc ::docking::layout_restore { slot } {
  # if no layout recorded, retry with the last used
  if { $::docking::layout_list($slot) == {} } {
    if { $slot != "auto" } { ::docking::layout_restore "auto" }
    return
  }

  # closeAll
  foreach wnd [::win::getWindows] {
    ::win::closeWindow $wnd
  }
  foreach wnd [winfo children .] {
    if { [winfo class $wnd] ne "Menu" } {
      destroy $wnd
    }
  }

  # Parse geometry, sashpos and windows; create paned windows and notebooks
  set restore_geometry {}
  set ::docking::restore_sashpos {}
  set ::docking::restore_wnds {}
  foreach data $::docking::layout_list($slot) {
    if {[lindex $data 0] eq "MainWindowGeometry"} {
      lappend restore_geometry [list "." [lindex $data 1] [lindex $data 2]]
    } elseif {[lindex $data 0 0] eq "Toplevel"} {
      ::docking::layout_restore_pw $data
    } else {
      lassign [::docking::layoutPrune $data] pruned panes
      if {$panes} { ::docking::layout_restore_pw $pruned }
    }
  }

  # Restore geometry
  foreach geom $restore_geometry {
    lassign $geom wnd size_pos zoomed
    wm geometry $wnd $size_pos
    if {$zoomed eq "zoomed"} {
      if { $::windowsOS || $::macOS } {
        wm state $wnd zoomed
      } else {
        wm attributes $wnd -zoomed
      }
    }
  }

  # Restore paned windows' sash positions
  foreach sashpos $::docking::restore_sashpos {
    # It is necessary to process all the events beforehand because
    # "sashpos" will query the panedwindow's available space.
    update idletasks

    lassign $sashpos pw sash
    set i 0
    foreach pos $sash {
      $pw sashpos $i $pos
      incr i
    }
  }
  unset -nocomplain ::docking::restore_sashpos

  # Create .main beforehand because some other windows depend on it
  # TODO: remove the dependencies

  # Find .main in the layout to place it directly in its final state,
  # avoiding a redundant dock-then-undock round-trip that rebuilds the
  # widget tree (expensive when the board is saved as undocked).
  set _main_nb ""
  set _main_idx -1
  for {set i 0} {$i < [llength $::docking::restore_wnds]} {incr i} {
    set _pair [lindex $::docking::restore_wnds $i]
    lassign $_pair _nb _candidate
    if {[string match ".main" $_candidate] || [string match ".fdockmain" $_candidate]} {
      set _main_nb $_nb
      set _main_idx $i
      break
    }
  }
  if {$_main_idx != -1} {
    set ::docking::restore_wnds [lreplace $::docking::restore_wnds $_main_idx $_main_idx]
  }

  # Place .main before populating so updateTitle (called by CreateMainBoard)
  # can reach it: dock into the target notebook, or make a toplevel if undocked.
  frame .main
  if {$_main_nb eq "undocked"} {
    wm manage .main
    wm title .main "scidCommunity: $::tr(Board)"
    wm protocol .main WM_DELETE_WINDOW "::win::closeWindow .main"
  } elseif {$_main_nb ne ""} {
    ::docking::insert_tab .main $_main_nb end [list -text $::tr(Board) -compound none]
  } else {
    set ::docking::layout_dest_notebook [::docking::choose_notebook $wnd]
    ::win::manageWindow .main $::tr(Board)
  }
  ::CreateMainBoard .main

  # For undocked layouts, finish setup (dock entry, bindtags) now that all
  # children exist. wm manage is idempotent so the toplevel stays a toplevel.
  if {$_main_nb eq "undocked"} {
    ::win::undockWindow .main "" $::tr(Board)
  }

  # Restore windows
  foreach pair $::docking::restore_wnds {
    lassign $pair ::docking::layout_dest_notebook wnd
    ::docking::create_window $wnd
  }

  # Single final update to process all pending layout/rendering at once
  update

  unset -nocomplain ::docking::layout_dest_notebook
  unset -nocomplain ::docking::restore_wnds

  ::win::makeVisible .main.board
  ::focus .main.board
}
