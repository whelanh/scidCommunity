###
### search/comments.tcl: Search the comments of games in a filter, one
### database's or every open database's.
###

namespace eval ::search::comments {
    variable win .searchCommentsWin
    variable hits
    array set hits {}
}

# ::search::comments::Open
#   Opens (or raises) the Search Comments window.
#
proc ::search::comments::Open {} {
    variable win

    if {[winfo exists $win]} {
        wm deiconify $win
        raise $win
        focus $win.top.text
        return
    }

    toplevel $win
    wm title $win "scidCommunity: [tr SearchComments]"
    wm minsize $win 640 360
    ::search::keepAboveWindow $win

    ttk::frame $win.top -padding 6
    pack $win.top -side top -fill x
    ttk::label $win.top.label -text "[tr Search]:"
    ttk::entry $win.top.text -width 40
    ttk::button $win.top.search -text [tr Search] \
        -command ::search::comments::Search
    ttk::button $win.top.copy -text "Copy" \
        -command ::search::comments::Copy
    ttk::button $win.top.close -text [tr Close] \
        -command [list destroy $win]
    # The bar and the Stop button every search window shows while it runs.
    ::search::addProgressFrame $win $win.progress $win.top.stop -width 400 \
        -hide [list $win.top.search]

    pack $win.top.label -side left
    pack $win.top.text -side left -fill x -expand 1 -padx 4
    pack $win.top.search -side left
    pack $win.top.stop -side left -padx 4
    pack $win.top.copy -side left -padx 2
    pack $win.top.close -side left -padx 4
    ::utils::tooltip::Set $win.top.copy \
        "Copy Game, White, Black and Move as tab-separated text"

    # Which database to search: one, or all of them. A comment search reads a
    # filter but writes none, so it has no AND/OR/IGNORE row.
    ::search::addTargetFrame $win -all 1 -filterOp 0
    pack $win.refdb -side top -fill x -padx 6 -pady "4 0"
    set ::search::labelWidget_($win) $win.status
    set ::search::describe_($win) ::search::comments::describe
    pack $win.progress -side top -pady 4
    ::search::progress_ $win hide

    ttk::label $win.status -text "" -anchor w -padding {6 0}
    pack $win.status -side top -fill x

    ttk::frame $win.results -padding 6
    pack $win.results -side top -fill both -expand 1
    ttk::treeview $win.results.tv \
        -columns {database game white black move comment} \
        -show headings -selectmode browse
    set tv $win.results.tv
    $tv heading database -text [tr Database]
    $tv column database -width 110 -anchor w
    $tv heading game -text "Game"
    $tv column game -width 55 -anchor w
    $tv heading white -text [tr White]
    $tv column white -width 130 -anchor w
    $tv heading black -text [tr Black]
    $tv column black -width 130 -anchor w
    $tv heading move -text "Move"
    $tv column move -width 90 -anchor w
    $tv heading comment -text [tr Comment]
    $tv column comment -width 330 -anchor w
    ttk::scrollbar $win.results.ys -orient vertical \
        -command [list $win.results.tv yview]
    ttk::scrollbar $win.results.xs -orient horizontal \
        -command [list $win.results.tv xview]
    $win.results.tv configure -yscrollcommand [list $win.results.ys set] \
        -xscrollcommand [list $win.results.xs set]
    grid $win.results.tv -row 0 -column 0 -sticky nsew
    grid $win.results.ys -row 0 -column 1 -sticky ns
    grid $win.results.xs -row 1 -column 0 -sticky ew
    grid rowconfigure $win.results 0 -weight 1
    grid columnconfigure $win.results 0 -weight 1

    bind $win.top.text <Return> ::search::comments::Search
    bind $win.top.text <Escape> [list destroy $win]
    bind $win.results.tv <Double-1> ::search::comments::Jump
    bind $win.results.tv <Return> ::search::comments::Jump
    bind $win.results.tv "<$::COMMAND-c>" ::search::comments::Copy
    bind $win <Escape> [list destroy $win]

    ::search::comments::describe
    focus $win.top.text
}

# ::search::comments::describe
#   Says in the status line what the next search will run on.
proc ::search::comments::describe {} {
    variable win
    set paths [::search::targetPaths_ $win]
    set dbs $::search::dbase_($win)
    if {[llength $paths] == 0} {
        $win.status configure -text [::tr DBSelectNone]
        return
    }
    if {[llength $paths] > 1} {
        # One open plus one closed is still two databases: the search opens the
        # second and searches both, whatever the open-member list says.
        if {[llength $dbs] == [llength $paths]} {
            $win.status configure -text [format [::tr DBSelectSearchMany] [llength $paths]]
        } else {
            $win.status configure -text [::dbselect::Summary $::search::target_($win)]
        }
        return
    }
    if {[llength $dbs] == 0} {
        # A single closed database: it is opened when the search runs.
        $win.status configure -text [::dbselect::Summary $::search::target_($win)]
        return
    }
    set db [lindex $dbs 0]
    if {[catch { lassign [sc_filter sizes $db dbfilter] n }]} {
        $win.status configure -text [::tr DBSelectNone]
        return
    }
    $win.status configure -text \
        "Searching in [::search::databaseName_ $db] ($n games in its filter)."
}

# ::search::comments::options
#   The search as sc_filter search arguments, for the shared run.
proc ::search::comments::options {text} {
    return [list [list comments $text]]
}

# ::search::comments::Search
#   Runs the comment search and fills the result list. Each hit is prefixed
#   with the database it came from, because the same game number may hold a
#   different game in every database.
proc ::search::comments::Search {} {
    variable win
    variable hits

    set text [$win.top.text get]
    if {[string trim $text] eq ""} {
        tk_messageBox -parent $win -title "scidCommunity" -type ok -icon info \
            -message "Enter the text to search for."
        return
    }

    busyCursor .
    lassign [::search::runAllHits_ $win \
        [list ::search::comments::options $text] -width 8] found searched failed
    unbusyCursor .
    # The dialog may have been closed while the search was running.
    if {![winfo exists $win]} { return }
    # Nothing was searched - every file in the selection failed to open, and the
    # dialog already named them. Keeping the rows avoids claiming "0 matching
    # comments" for a run that never looked.
    if {[llength $searched] == 0 && [llength $failed]} {
        ::search::comments::describe
        return
    }
    # A failed or stopped search leaves the rows that are there: a Stop has no
    # message of its own, so the error code is what tells them apart.
    if {$::search::errorCode_($win) ne ""} {
        # The label still carries the progress text of the database the run had
        # reached; put back the one that describes the selection.
        ::search::comments::describe
        return
    }

    array unset hits
    set tv $win.results.tv
    $tv delete [$tv children {}]
    set counts {}
    foreach db $searched { dict set counts $db 0 }
    foreach hit $found {
        lassign $hit db g offset ply counter white black move comment
        dict incr counts $db
        if {$ply == 0} {
            set movetxt "start"
        } else {
            # counter is the absolute half-move count, so games with a FEN
            # start are numbered from the FEN's move number, not from 1.
            set moveno [expr {($counter + 1) / 2}]
            set dots [expr {$counter % 2 ? "." : "..."}]
            set movetxt "$moveno$dots $move"
        }
        set snippet [string map {"\n" " " "\r" " "} $comment]
        if {[string length $snippet] > 120} {
            set snippet "[string range $snippet 0 117]..."
        }
        set iid [$tv insert {} end -values \
            [list $db $g $white $black $movetxt $snippet]]
        set hits($iid) [list $db $g $offset $white $black]
    }

    # One count per database searched: the filter is per database, so a single
    # total would hide which one holds the matches.
    if {[llength $counts] > 1} {
        set lines {}
        dict for {db n} $counts {
            lappend lines "[::search::databaseName_ $db]: $n"
        }
        $win.status configure -text "Matching comments \u2014 [join $lines {, }]."
    } else {
        set n [llength $found]
        $win.status configure -text "$n matching comment[expr {$n == 1 ? {} : {s}}]."
    }
    if {[llength $found] > 0} {
        set first [lindex [$tv children {}] 0]
        $tv selection set $first
        $tv focus $first
        $tv see $first
    }
}


# ::search::comments::Copy
#   Copies the Game, White, Black and Move columns of the selected result,
#   separated by tabs, so they can be pasted into a spreadsheet or another
#   program.
#
proc ::search::comments::Copy {} {
    variable win

    set tv $win.results.tv
    set iid [$tv focus]
    if {$iid eq ""} { set iid [lindex [$tv selection] 0] }
    if {$iid eq ""} { return }

    lassign [$tv item $iid -values] database game white black move
    ::utils::setClipboardText [join [list $game $white $black $move] \t]
    $win.status configure -text \
        "Copied Game, White, Black and Move to the clipboard."
}

# ::search::comments::Jump
#   Loads the game of the selected result and moves to the matching position.
#
proc ::search::comments::Jump {} {
    variable win
    variable hits

    set tv $win.results.tv
    set iid [$tv focus]
    if {$iid eq "" || ![info exists hits($iid)]} { return }
    lassign $hits($iid) db g offset white black

    # The hit belongs to the database it was found in, which need not be the
    # current one. Switch first: loading the game replaces that database's
    # current game, so that is the one an unsaved-edit prompt has to be about.
    set from [sc_base current]
    if {$from ne $db} {
        ::file::SwitchToBase $db 0
        if {[sc_base current] ne $db} {
            tk_messageBox -parent $win -title "scidCommunity" -type ok \
                -icon info \
                -message [tr LichessStudyDbClosed]
            return
        }
    }
    if {[catch { ::game::ConfirmDiscard } answer]} {
        set ::errorInfo $answer
        ERROR::MessageBox
        return
    }
    if {$answer == 0} {
        # The user kept the game they were editing: leave them where they were.
        if {$from ne $db} { ::file::SwitchToBase $from 0 }
        return
    }
    # ConfirmDiscard saved the altered game, to this database or to the
    # clipbase. ::game::Load announces that; loading the hit directly does not.
    if {$answer == 1} { ::notify::DatabaseModified [sc_base current] }
    if {$answer == 2} { ::notify::DatabaseModified $::clipbase_db }
    # A database can renumber its games - clearing the clipbase and refilling
    # it is the easy way - so the slot may hold another game by now, or none at
    # all. Either way it is no longer what the search found there.
    set previous 0
    catch { set previous [sc_game number] }
    if {[catch { sc_game load $g }]
        || [sc_game info white] ne $white || [sc_game info black] ne $black} {
        if {$previous > 0} { catch { sc_game load $previous } }
        tk_messageBox -parent $win -title "scidCommunity" -type ok -icon info \
            -message [tr SearchResultGone]
        return
    }
    if {[catch {
        ::notify::GameChanged
        # PGN offsets address main-line and variation positions alike.
        sc_move pgn $offset
        ::notify::PosChanged -pgn
    } err]} {
        set ::errorInfo $err
        ERROR::MessageBox
    }
}

# ----------------------------------------------------------------------
# End of file: comments.tcl
# ----------------------------------------------------------------------
