# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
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

# The text widget of the open CQL window (there is at most one: ::search::Open
# destroys a window it is asked to open again). ::search::cqlCreateFrame sets
# it.
set ::search::cqlTextWidget ""

# ::search::cql
#   Opens the search window for a Chess Query Language query: the query typed
#   in the box is run by the CQL engine (sc_filter search ... cql,
#   src/tkscid.cpp) and the games it matches become the filter of the database
#   the window names.
#
#   The window follows the Moves search window (::search::moves in board.tcl):
#   it is built by ::search::Open, so it carries the same database selector,
#   filter-operation radiobuttons, progress bar, Defaults and Search buttons.
#   The selector can name any open database, or all of them, and the query runs
#   in each one against that database's own filter.
#
#   The query is not an sc_filter option list, so the shared run
#   (::search::runAll_) cannot evaluate it as one: the window passes it as
#   "cql <query>" and the operation travels in the backend's -filter option,
#   like every other search.
#
#   Defaults clears the building blocks and the query box and puts the filter
#   operation back to reset, as the other search windows do.
proc ::search::cql {{ref_base ""} {ref_filter "dbfilter"}} {
	::search::Open $ref_base $ref_filter SearchCQL ::search::cqlCreateFrame 1

	set w .wnd_SearchCQL

	# The window is always built fresh, so it starts with no blocks ticked and
	# an empty query even if the last window was closed with a query in it.
	::search::cqlKitReset

	# The operator frame's ¬ Invert toggle would have to negate a CQL match,
	# which the engine cannot do (it only ever adds the games a query matches);
	# a query that wants the complement says so in CQL itself. Its
	# "Search (New View)" means the same search into a game list of its own.
	grid remove $w.filterOp.sep
	grid remove $w.filterOp.invert
	$w.buttons.search configure -command [list ::search::cqlRun_ $w 0]
	$w.buttons.search_new configure -command [list ::search::cqlRun_ $w 1]

	# A query spans several lines, so Return must insert a newline in the box
	# rather than press Search from the toplevel binding ::search::Open set.
	bind $w <Return> {}
	# The break must sit at the top level of the binding script: inside a proc
	# (or apply) body it raises "invoked \"break\" outside of a loop", which Tk
	# routes to bgerror. Its job is to stop the Text class binding inserting a
	# newline.
	bind $w.options.query.text <Control-Return> \
		"[list ::search::cqlRun_ $w 0]; break"

	focus $w.options.query.text
}

# ::search::cqlCreateFrame
#   Builds the window's own widgets: the query box and the line that reports
#   how the last query ended. Returns the command ::search::Open evaluates for
#   the window's options.
proc ::search::cqlCreateFrame {w} {
	grid columnconfigure $w 0 -weight 1

	# The building blocks write the query into the box below. They are the
	# window's main control surface, so they sit above it.
	::search::cqlKitFrame $w

	ttk::labelframe $w.query -text [::tr CQLQuery]
	grid $w.query -row 1 -column 0 -sticky news -pady 6
	grid columnconfigure $w.query 0 -weight 1
	grid rowconfigure $w.query 0 -weight 1

	text $w.query.text -height 10 -width 52 -wrap word -undo 1 \
		-yscrollcommand [list $w.query.ys set]
	ttk::scrollbar $w.query.ys -orient vertical \
		-command [list $w.query.text yview]
	grid $w.query.text -row 0 -column 0 -sticky nsew -padx 4 -pady 4
	grid $w.query.ys -row 0 -column 1 -sticky ns -pady 4

	ttk::label $w.query.hint -text [::tr CQLQueryHint] -justify left \
		-wraplength 380
	grid $w.query.hint -row 1 -column 0 -columnspan 2 -sticky w -padx 4 \
		-pady "0 4"

	ttk::label $w.query.status -text "" -anchor w -wraplength 380
	grid $w.query.status -row 2 -column 0 -columnspan 2 -sticky w -padx 4 \
		-pady "0 4"

	set ::search::cqlTextWidget $w.query.text
	bind $w.query.text <<Modified>> {::search::cqlKitSay; %W edit modified 0}
	return "::search::cqlOptions"
}

# ::search::cqlOptions
#   The window's option list - the query as the engine reads it - and, with
#   "reset" (what the window's Defaults button evaluates), the window's own
#   reset: an empty query box.
proc ::search::cqlOptions {{cmd ""}} {
	if {$cmd eq "reset"} {
		::search::cqlKitReset
		return
	}
	return [list [list cql [::search::cqlQuery]]]
}

# ::search::cqlQuery
#   The query currently in the box, without the surrounding blank space (the
#   Text widget always ends in a newline).
proc ::search::cqlQuery {} {
	if {$::search::cqlTextWidget eq ""
			|| ![winfo exists $::search::cqlTextWidget]} {
		return ""
	}
	return [string trim [$::search::cqlTextWidget get 1.0 end]]
}

# ::search::cqlRun_
#   Runs the query in the box. @new_filter opens the result in a new game list
#   instead of updating the one the database filter belongs to.
#
#   An empty box and a query the engine rejects are both reported: the first in
#   a message box because there is nothing to search, the second with the
#   engine's own message ("error (line N) ..."), never with a Tcl trace.
proc ::search::cqlRun_ {w {new_filter 0}} {
	set status $w.options.query.status
	set query [::search::cqlQuery]

	if {$query eq ""} {
		$status configure -text [::tr CQLQueryEmpty]
		tk_messageBox -parent $w -title [::tr SearchCQL] -type ok -icon info \
			-message [::tr CQLQueryEmpty]
		focus $w.options.query.text
		return
	}

	# The shared run applies the query to the database the window names and
	# publishes a database's result only when its own query succeeded. The
	# window keeps the reporting (-quiet): an engine message belongs in the
	# status line, and the dialog repeats it rather than replacing it.
	set cmd [list ::search::runAll_ $w ::search::cqlOptions -quiet 1 -temp 1 \
	    -nativeOp 1]
	if {$new_filter} { lappend cmd -newFilter 1 }
	set report [eval $cmd]

	# One statistics line per database: the count is per filter, and only the
	# engine knows how many of the games it scanned could not be read. Name the
	# database when more than one was searched. A run that fails or is stopped
	# still reports the databases it finished.
	set lines {}
	foreach entry $report {
		lassign $entry db res
		lassign $res stats skipped
		set line $stats
		if {$skipped > 0} {
			append line "  ([format [::tr CQLUnreadableGames] $skipped])"
		}
		# Name the database whenever the window is set to search more than one:
		# a run that stops after the first still has to say which one it was.
		if {[llength $::search::dbase_($w)] > 1} {
			set line "[::search::databaseName_ $db]: $line"
		}
		lappend lines $line
	}

	if {$::search::error_($w) ne ""} {
		# A Stop carries no message of its own; the databases that finished are
		# still worth reporting.
		if {$::search::error_($w) ne ""} { lappend lines $::search::error_($w) }
		$status configure -text [join $lines "\n"]
		if {$::search::errorCode_($w) ne $::ERROR::UserCancel} {
			tk_messageBox -parent $w -title [::tr SearchCQL] -type ok \
				-icon warning \
				-message "[::tr CQLSearchFailed]\n$::search::error_($w)"
		}
		return
	}
	$status configure -text [join $lines "\n"]
}

# ----------------------------------------------------------------------
# End of file: cql.tcl
# ----------------------------------------------------------------------
