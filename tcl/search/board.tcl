# Copyright (C) 2018-2019 Fulvio Benini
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

namespace eval ::search {}

# Create a search window using a common framework.
# It manages the database, the filter and the and/or/reset combination of the
# results with the previous filter's values.
# @param create_subwnd: a function that creates all the specific widgets of a
#                       search window. Should return a valid command that when
#                       evaluated returns a list of the search's options.
# ::search::Open
#   allDatabases: offer "All open databases" in the database selector. The
#   search it runs must be one the backend can apply to a database other than
#   the current one (sc_filter search); CQL, material and comment searches take
#   a base and a filter from the dispatcher, so they qualify.
proc ::search::Open {ref_base ref_filter title create_subwnd {allDatabases 0}} {
	set w ".wnd_$title"
	if {[winfo exists $w]} { destroy $w }
	# A search window is where the reader left it: same size, same place.
	::win::createDialog $w 10 -remember 1
	# Remove the transient/dialog hints so that tiling window managers (e.g. Niri)
	# treat this as a normal peer window: no forced float above the main window,
	# and a full title bar with close button is shown.
	catch { wm transient $w {} }
	catch { wm attributes $w -type normal }
	::setTitle $w [::tr $title]

	# A window opened over a filter of its own - a game list's board search - keeps
	# that database and that filter; a window opened over the database itself
	# follows the view the reader is working in.
	::search::addTargetFrame $w -base $ref_base -all $allDatabases \
		-ownBase [expr {$ref_filter ne "" && $ref_filter ne "dbfilter"}]
	grid $w.refdb -sticky news
	set ::search::filter_($w) $ref_filter

	# Put the search options on a vertically scrollable canvas. Some search
	# windows (notably Header Search with its "Find Games With" flags grid)
	# can grow taller than the screen; scrolling keeps the bottom buttons
	# reachable instead of having them pushed off-screen.
	grid [ttk::frame $w.optbox] -sticky news
	grid rowconfigure $w 1 -weight 1
	autoscrollBars y $w.optbox [canvas $w.optbox.canvas -highlightthickness 0 -borderwidth 0]
	::applyThemeColor_background $w.optbox.canvas
	ttk::frame $w.options
	$w.optbox.canvas create window 0 0 -window $w.options -anchor nw -tags optwin
	bind $w.options <Configure> [list ::search::updateScroll_ $w]
	bind $w.optbox.canvas <Configure> [list ::search::updateScroll_ $w]
	set options_cmd [$create_subwnd $w.options]

	grid $w.filterOp -sticky news -pady 8

	grid [ttk::frame $w.buttons] -sticky news
	
	# The Header search's fields can be saved and recalled by name. The other
	# search windows have no such fields, so they get no save control at all
	# rather than a button that is permanently disabled.
	if {$title eq "HeaderSearch"} {
		ttk::menubutton $w.buttons.presets -text [::tr Presets] -menu $w.buttons.presets.m
		menu $w.buttons.presets.m -tearoff 0
		$w.buttons.presets.m add command -label [::tr Save] -command [list ::search::header::prompt_save_preset]
		$w.buttons.presets.m add separator
		::search::header::rebuild_presets_menu $w
		set save_widget $w.buttons.presets
	} else {
		set save_widget ""
	}
	
	ttk::button $w.buttons.reset_values -text [::tr Defaults] \
		-command "set ::search::filterOp_($w) reset; set ::search::invert_($w) 0; $options_cmd reset"
	# The result is a view when the search is over several databases, and a game
	# list of its own when it is over one: "view" is the word the selector and the
	# stack use for either, so the button says what it makes. Inverting is the
	# operator frame's ¬ Invert toggle, not a button here: it applies to whichever
	# of these two runs next.
	ttk::button $w.buttons.search_new -text "[tr Search] ([tr GlistNewSort] [tr DBSelectSet])" \
		-command [list ::search::runAll_ $w $options_cmd -newFilter 1]
	ttk::button $w.buttons.search -text [::tr Search] -underline 0 \
		-command [list ::search::runAll_ $w $options_cmd]
	if {$save_widget eq ""} {
		grid $w.buttons.reset_values $w.buttons.search_new $w.buttons.search -sticky w -padx "0 5"
	} else {
		grid $save_widget $w.buttons.reset_values $w.buttons.search_new $w.buttons.search -sticky w -padx "0 5"
	}
	grid columnconfigure $w.buttons [expr {$save_widget eq "" ? 1 : 2}] -weight 1

	::search::addProgressFrame $w $w.progressbar $w.buttons.stop -width 300 \
		-hide [list $save_widget $w.buttons.reset_values $w.buttons.search_new $w.buttons.search]
	grid $w.buttons.stop -row 0 -column 0
	grid $w.progressbar -in $w.buttons -row 0 -column 1 -columnspan 4
	::search::progress_ $w hide

	bind $w <Return> "$w.buttons.search invoke"
	bind $w <Alt-s> "$w.buttons.search invoke"
	bind $w <<NotifyFilter>> [list apply {{w} {
		lassign %d dbase filter
		if {[lsearch -exact $::search::dbase_($w) $dbase] != -1 && $filter eq $::search::filter_($w)} {
			::search::refresh_ $w
		}
	}} $w]

	::search::refresh_ $w
	::search::updateScroll_ $w
}

# ::search::updateScroll_
#
#   Keeps the scrollable search-options canvas in sync with its content. The
#   canvas is sized to the options' natural width and, when it fits, to their
#   natural height. If the dialog would be taller than the screen the canvas is
#   capped so the whole dialog (including the buttons below it) stays visible
#   and the excess options are reached by scrolling.
proc ::search::updateScroll_ {w} {
	if {![winfo exists $w.options] || ![winfo exists $w.optbox.canvas]} { return }
	set c $w.optbox.canvas
	set cw [winfo reqwidth $w.options]
	set ch [winfo reqheight $w.options]
	if {$cw < 1} { set cw 1 }
	if {$ch < 1} { set ch 1 }
	$c configure -scrollregion [list 0 0 $cw $ch]

	# The screen-fit calculation needs every fixed widget to be laid out; the
	# configuration callbacks during construction may fire before that.
	foreach part {refdb filterOp buttons} {
		if {![winfo exists $w.$part]} { return }
	}

	# Height taken up by everything that is not the scrollable canvas
	# (including the toplevel padding and the inter-row spacing).
	set non_canvas [expr {[winfo reqheight $w] - [winfo reqheight $c]}]
	if {$non_canvas < 40} {
		# The toplevel's requested size has not been recomputed yet; fall
		# back to measuring the fixed widgets directly.
		set non_canvas 60
		foreach part {refdb filterOp buttons} {
			incr non_canvas [winfo reqheight $w.$part]
		}
	}
	set avail [expr {[winfo vrootheight $w] - $non_canvas - 40}]
	if {$avail < 120} { set avail 120 }
	if {$ch > $avail} { set ch $avail }
	$c configure -width $cw -height $ch
}

proc ::search::CloseAll {} {
	foreach {w} [array names ::search::dbase_] {
		destroy $w
	}
}

proc ::search::DatabaseModified {dbase} {
	foreach {w w_base} [array get ::search::dbase_] {
		if {[lsearch -exact $w_base $dbase] != -1} {
			::search::refresh_ $w
		}
	}
}

proc ::search::refresh_ {w} {
	if {[info exists ::search::describe_($w)]} {
		uplevel #0 $::search::describe_($w)
		return
	}
	if {![info exists ::search::labelWidget_($w)]} { return }
	set label $::search::labelWidget_($w)
	if {![winfo exists $label]} { return }
	if {[llength $::search::dbase_($w)] != 1} {
		$label configure -text [::tr FilterOperation]
		return
	}
	if {[catch {
		lassign [sc_filter sizes [lindex $::search::dbase_($w) 0] $::search::filter_($w)] filterSz gameSz
	}]} {
		destroy $w
		return
	}
	set n_games [::windows::gamelist::formatFilterText $filterSz $gameSz]
	$label configure -text "[::tr FilterOperation] ($n_games)"
}

proc ::search::use_dbfilter_ { unused1 w {unused2 ""} } {
	set ::search::filter_($w) dbfilter
	# A window without a "new filter" button (the Material and Comments
	# dialogs) has nothing to enable here.
	if {[winfo exists $w.buttons.search_new]} {
		# A new-filter search never needs a single database to go to: on one it
		# opens a game list of its own, on several it makes a set, and a set has
		# a view of its own. Only a target with nothing in it has no result to
		# show. The question is the selection, not the open databases: a target
		# of one closed file has no open members at all.
		$w.buttons.search_new state [expr {
			[llength [::search::targetPaths_ $w]] ? "!disabled" : "disabled"}]
	}
}

# search_one_ also returns the result string of the search backend (the
# CQL statistics line, for instance), so a window can report it.
proc ::search::search_one_ {w dbase src_filter src_op options ignore_color_hack invert_search new_filter {native_op 0}} {
	if {$invert_search} {
		set temp_filter [sc_filter new $dbase]
		
		# do_search_ with 'reset' computes the exact pure match into temp_filter
		set err [catch {::search::do_search_ $dbase $temp_filter "reset" $options $w} res]
		if {$err} {
			sc_filter release $dbase $temp_filter
			return [list "" 1 $res $::errorCode]
		}

		if {$ignore_color_hack ne ""} {
			set filter_hack [sc_filter new $dbase]
			set err [catch {::search::do_search_ $dbase $filter_hack "reset" $ignore_color_hack $w} hackres]
			if {$err} {
				sc_filter release $dbase $filter_hack
				sc_filter release $dbase $temp_filter
				return [list "" 1 $hackres $::errorCode]
			}
			sc_filter or $dbase $temp_filter $filter_hack
			sc_filter release $dbase $filter_hack
		}

		# Invert the pure match
		sc_filter negate $dbase $temp_filter

		# Now combine temp_filter with src_filter into dest_filter
		if {$new_filter} {
			set dest_filter [sc_filter new $dbase]
		} else {
			set dest_filter [sc_filter compose $dbase $src_filter ""]
		}

		switch $src_op {
			reset {
				sc_filter copy $dbase $dest_filter $temp_filter
			}
			and {
				sc_filter copy $dbase $dest_filter $src_filter
				sc_filter and $dbase $dest_filter $temp_filter
			}
			or {
				sc_filter copy $dbase $dest_filter $src_filter
				sc_filter or $dbase $dest_filter $temp_filter
			}
		}

		sc_filter release $dbase $temp_filter

	} else {
		if {$new_filter} {
			set dest_filter [sc_filter new $dbase]
		} else {
			set dest_filter [sc_filter compose $dbase $src_filter ""]
		}
		if {$dest_filter ne $src_filter && $src_op ne "reset"} {
			sc_filter copy $dbase $dest_filter $src_filter
		}

		if {$ignore_color_hack ne ""} {
			set filter_hack [sc_filter new $dbase]
			sc_filter copy $dbase $filter_hack $dest_filter
		}

		set err [catch {::search::do_search_ $dbase $dest_filter $src_op $options $w $native_op} res]

		if {!$err && $ignore_color_hack ne ""} {
			set err [catch {::search::do_search_ $dbase $filter_hack $src_op $ignore_color_hack $w} hackres]
			if {!$err} {
				sc_filter or $dbase $dest_filter $filter_hack
			}
		}
		if {$ignore_color_hack ne ""} {
			sc_filter release $dbase $filter_hack
		}
	}

	return [list $dest_filter $err $res [expr {$err ? $::errorCode : ""}]]
}

proc ::search::do_search_ {dbase filter filter_op options w {native_op 0}} {
  if {$native_op} {
    # The backend applies the operation itself, so nothing is staged here: a
    # search the user stops leaves only the games it actually examined.
    set opArg $filter_op
  } else {
    switch $filter_op {
      reset {
        sc_filter reset $dbase $filter full
      }
      and {
      }
      or {
        set or_filter [sc_filter new $dbase]
        sc_filter copy $dbase $or_filter $filter
        sc_filter negate $dbase $filter
      }
    }
    set opArg AND
  }

  # Only the header search passes -tag_pair records, and the other searches
  # pass free text: a CQL query may contain a brace that is not a Tcl list, so
  # the extraction is attempted and left alone if the options are not lists.
  set tag_pairs {}
  if {![catch {lsearch -all -inline -index 0 -exact $options "-tag_pair"} found]} {
    if {[llength $found] > 0} {
      set tag_pairs $found
      set options [lsearch -all -inline -not -index 0 -exact $options "-tag_pair"]
    }
  }
  set passes [list [list {*}$options -filter $opArg]]
  foreach elem $tag_pairs {
    lassign $elem -> tagName tagValue
    lappend passes [list tags $tagName $tagValue]
  }
  try {
    foreach pass $passes {
      # Each backend call registers its own progress callback. Preserve Stop
      # across passes, including backends that return success after a late Stop.
      progressBarContinue $::search::barWidget_($w) \
          $::search::barWidth_($w) 21 0
      if {!$::progressCanvas(cancel)} {
        set res [sc_filter search $dbase $filter {*}$pass]
      }
      if {$::progressCanvas(cancel) || ![winfo exists $w]} {
        # Carry the backend's own report: it says the result it left behind is
        # incomplete, which a window that keeps that result has to show.
        set partial ""
        if {[info exists res]} { set partial $res }
        return -code error -errorcode $::ERROR::UserCancel $partial
      }
    }
  } finally {
    # Restore the members the filter held before an OR search on every exit.
    # A Stop raised after a late-successful pass would otherwise publish a
    # partial filter that has lost them.
    if {[info exists or_filter]} {
      sc_filter or $dbase $filter $or_filter
      sc_filter release $dbase $or_filter
    }
  }
  # What the backend said about the search (the CQL statistics line, for
  # instance), for a window that wants to report it.
  if {![info exists res]} { set res "" }
  return $res
}

# ::search::board
#   Opens the search window for the current board position.
#
proc ::search::board {{ref_base ""} {ref_filter "dbfilter"}} {
	::search::Open $ref_base $ref_filter BoardSearch ::search::boardCreateFrame 1
}

proc ::search::boardCreateFrame {w} {
	if {![info exists ::search::boardOptType_]} {
		::search::boardOptions reset
	}

	ttk::labelframe $w.pos -text [::tr SearchType]
	grid $w.pos -sticky news -pady 6
	grid columnconfigure $w 0 -weight 1

	ttk::radiobutton $w.pos.exact -textvar ::tr(SearchBoardExact)  -variable ::search::boardOptType_ -value Exact
	ttk::radiobutton $w.pos.pawns -textvar ::tr(SearchBoardPawns)  -variable ::search::boardOptType_ -value Pawns
	ttk::radiobutton $w.pos.files -textvar ::tr(SearchBoardFiles)  -variable ::search::boardOptType_ -value Fyles
	ttk::radiobutton $w.pos.material -textvar ::tr(SearchBoardAny) -variable ::search::boardOptType_ -value Material
	grid $w.pos.exact -sticky w
	grid $w.pos.pawns -sticky w
	grid $w.pos.files -sticky w
	grid $w.pos.material -sticky w

	ttk::checkbutton $w.vars -text [::tr LookInVars] -variable ::search::boardOptInVars_ -onvalue 1 -offvalue 0
	grid $w.vars -sticky w

	ttk::checkbutton $w.flip -text [::tr IgnoreColors] -variable ::search::boardOptIgnoreCol_ -onvalue 1 -offvalue 0
	grid $w.flip -sticky w

	return "::search::boardOptions"
}

proc ::search::boardOptions {{cmd ""}} {
	if {$cmd eq "reset"} {
		set ::search::boardOptType_ Exact
		set ::search::boardOptInVars_ 0
		set ::search::boardOptIgnoreCol_ 0
		return
	}

	# The three choices belong to the Board window, which may not have been
	# built yet: a caller with no window searches exact, main line, colours as
	# they are.
	if {![info exists ::search::boardOptType_]} { ::search::boardOptions reset }

	set options {board}
	lappend options $::search::boardOptType_
	lappend options $::search::boardOptInVars_
	lappend options $::search::boardOptIgnoreCol_
	# The position this search is made on, recorded with the step so that a
	# view replaying it searches the same position even after the main window
	# has moved on to another game. Empty when no game is loaded: the backend
	# then falls back to the current position.
	set fen ""
	catch { set fen [sc_pos fen] }
	lappend options $fen
	return [list $options]
}

# ::search::moves
#   Opens the search window for a sequence of moves: the games whose main line
#   contains the moves, in order, from a position where the chosen side is to
#   move. "?" matches any single move, and the query may be pasted as notation
#   ("1. e4 e5 2. Nf3") -- the move numbers are stripped.
#
proc ::search::moves {{ref_base ""} {ref_filter "dbfilter"}} {
	::search::Open $ref_base $ref_filter SearchMoves ::search::movesCreateFrame 1
}

proc ::search::movesCreateFrame {w} {
	if {![info exists ::search::movesOptText_]} {
		::search::movesOptions reset
	}

	ttk::labelframe $w.moves -text [::tr Moves]
	grid $w.moves -sticky news -pady 6
	grid columnconfigure $w.moves 0 -weight 1
	ttk::entry $w.moves.text -textvariable ::search::movesOptText_
	grid $w.moves.text -sticky news -padx 4 -pady 4
	ttk::label $w.moves.hint -text [::tr MovesSearchHint] -justify left \
		-wraplength 380
	grid $w.moves.hint -sticky w -padx 4 -pady "0 4"

	ttk::labelframe $w.side -text [::tr SideToMove]
	grid $w.side -sticky news -pady 6
	ttk::radiobutton $w.side.white -text [::tr White] \
		-variable ::search::movesOptSide_ -value w
	ttk::radiobutton $w.side.black -text [::tr Black] \
		-variable ::search::movesOptSide_ -value b
	ttk::radiobutton $w.side.both -text [::tr Both] \
		-variable ::search::movesOptSide_ -value wb
	grid $w.side.white $w.side.black $w.side.both -sticky w -padx 4

	ttk::checkbutton $w.mate -text [::tr LastMoveIsMate] \
		-variable ::search::movesOptMate_ -onvalue 1 -offvalue 0
	grid $w.mate -sticky w

	return "::search::movesOptions"
}

proc ::search::movesOptions {{cmd ""}} {
	if {$cmd eq "reset"} {
		set ::search::movesOptText_ ""
		set ::search::movesOptSide_ wb
		set ::search::movesOptMate_ 0
		return
	}

	# Accept a pasted line of notation: drop the move numbers ("1." "2..."),
	# the comments ("{...}" and "; to end of line"), the evaluation NAGs ("$1")
	# and the result token ("1-0", "*"), which are not moves and would otherwise
	# make the search find nothing.
	set text [regsub -all {\{[^\}]*\}} $::search::movesOptText_ ""]
	set text [regsub -all {\;[^\n]*} $text ""]
	set moves {}
	foreach token [regexp -all -inline {\S+} [string trim $text]] {
		regsub {^\d+\.+} $token {} token
		if {$token eq "" || $token eq "*" || [regexp {^\d+(?:/\d+)?-\d+(?:/\d+)?$|^\$\d+$} $token]} {
			continue
		}
		lappend moves $token
	}

	set options [list moves $moves $::search::movesOptSide_ $::search::movesOptMate_]
	return [list $options]
}
