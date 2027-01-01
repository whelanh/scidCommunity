
############################################################
### TREE window
### (C) 2007 Pascal Georges : multiple Tree windows support

namespace eval ::tree {
  set trainingBase 0
  set trainingMove 0
  set trainingReplyBase 0
  set userMovePending 0
  array set cachesize {}
  set scoreHighlight_MinGames 15
  set scoreHighlight_WhiteExpectedScoreBonus 3.8 ; # on average white achieves a score of 53.8
  set scoreHighlight_Margin 3.0 ; # if +/- this value, something special happened
}

################################################################################
proc ::tree::menuCopyToSelection { baseNumber } {
  ::utils::setClipboardText [.treeWin$baseNumber.f.tl get 1.0 end]
}
################################################################################
proc ::tree::make { { baseNumber -1 } {locked 0} } {
  global tree highcolor geometry helpMessage

  if {$baseNumber == -1} {set baseNumber [sc_base current]}

  if {[winfo exists .treeWin$baseNumber]} {
    ::tree::closeTree $baseNumber
    return
  }

  if {$baseNumber == [sc_base current]} { set ::treeWin 1 }
  set w .treeWin$baseNumber

  ::createToplevel .treeWin$baseNumber

  # Set the tree window title now:
  ::setTitle $w "scidCommunity: [tr TreeWindowTitle] $baseNumber"
  set ::treeWin$baseNumber 1
  set tree(training$baseNumber) 0
  set tree(autorefresh$baseNumber) 1
  set tree(locked$baseNumber) $locked
  set tree(base$baseNumber) $baseNumber
  set tree(status$baseNumber) ""
  set tree(stale$baseNumber) 0
  # Whether a refresh has drawn this window's rows; see ::tree::openFill.
  set tree(filled$baseNumber) 0
  # Set by the reader's Stop: the deferred first fill must not search again.
  set tree(stopped$baseNumber) 0
  set tree(order$baseNumber) "frequency"
  set tree(allgames$baseNumber) 1
  set tree(movedepth$baseNumber) $tree(moveDepth)
  if { ! [info exists tree(nagsAutopopulate$baseNumber)] } {
    set tree(nagsAutopopulate$baseNumber) 0
  }

  bind $w <Destroy> "::tree::closeTree $baseNumber"

  # Bind left button to close ctxt menu:
  bind $w <ButtonPress-1> "::tree::hideCtxtMenu $baseNumber"

  menu $w.menu
  ::setMenu $w $w.menu
  $w.menu add cascade -label TreeFile -menu $w.menu.file
  $w.menu add cascade -label TreeMask -menu $w.menu.mask
  $w.menu add cascade -label TreeSort -menu $w.menu.sort
  $w.menu add cascade -label TreeOpt  -menu $w.menu.opt
  $w.menu add cascade -label TreeHelp -menu $w.menu.helpmenu
  foreach i {file mask sort opt helpmenu} {
    menu $w.menu.$i -tearoff 0
  }

  menu $w.menu.file.size
  foreach i { 250 500 1000 2000 5000 10000 } {
    $w.menu.file.size add radiobutton -label "$i" -value $i -variable ::tree::cachesize($baseNumber) -command "::tree::setCacheSize $baseNumber $i"
  }

  $w.menu.file add cascade -menu $w.menu.file.size -label TreeFileSetCacheSize
  set helpMessage($w.menu.file,2) TreeFileSetCacheSize

  $w.menu.file add command -label TreeFileGraph -command "::tree::graph $baseNumber 1"
  set tree(graphMenu$baseNumber) [$w.menu.file index end]
  $w.menu.file entryconfigure $tree(graphMenu$baseNumber) -state disabled
  set helpMessage($w.menu.file,5) TreeFileGraph
  $w.menu.file add command -label TreeFileCopy -command "::tree::menuCopyToSelection $baseNumber"
  set helpMessage($w.menu.file,7) TreeFileCopy
  $w.menu.file add command -label TreeFileClose -command "::tree::closeTree $baseNumber"
  set helpMessage($w.menu.file,9) TreeFileClose

  $w.menu.mask add command -label TreeMaskNew -command "::tree::mask::new"
  set helpMessage($w.menu.mask,0) TreeMaskNew
  $w.menu.mask add command -label TreeMaskOpen -command "::tree::mask::open"
  set helpMessage($w.menu.mask,1) TreeMaskOpen

  menu $w.menu.mask.recent
  foreach f $::tree::mask::recentMask {
    $w.menu.mask.recent add command -label $f -command [list ::tree::mask::open $f]
  }
  $w.menu.mask add cascade -label TreeMaskOpenRecent -menu $w.menu.mask.recent
  set helpMessage($w.menu.mask,2) TreeMaskOpenRecent

  $w.menu.mask add command -label TreeMaskSave -command "::tree::mask::save"
  set helpMessage($w.menu.mask,3) TreeMaskSave
  $w.menu.mask add command -label TreeMaskClose -command "::tree::mask::close"
  set helpMessage($w.menu.mask,4) TreeMaskClose
  $w.menu.mask add command -label TreeMaskFillWithGame -command "::tree::mask::fillWithGame"
  set helpMessage($w.menu.mask,5) TreeMaskFillWithGame
  $w.menu.mask add command -label TreeMaskFillWithBase -command "::tree::mask::fillWithBase"
  set helpMessage($w.menu.mask,6) TreeMaskFillWithBase

  $w.menu.mask add command -label TreeMaskSearch -command "::tree::mask::searchMask $baseNumber"
  set helpMessage($w.menu.mask,7) TreeMaskSearch
  $w.menu.mask add command -label TreeMaskInfo -command "::tree::mask::infoMask"
  set helpMessage($w.menu.mask,8) TreeMaskInfo
  $w.menu.mask add command -label TreeMaskDisplay -command "::tree::mask::displayMask"
  set helpMessage($w.menu.mask,9) TreeMaskDisplay

  foreach label {Alpha ECO Freq Score} value {alpha eco frequency score} {
    $w.menu.sort add radiobutton -label TreeSort$label \
        -variable tree(order$baseNumber) -value $value -command " ::tree::refresh $baseNumber "
  }

  $w.menu.opt add checkbutton -label TreeOptLock -variable tree(locked$baseNumber) -command "::tree::toggleLock $baseNumber"
  set helpMessage($w.menu.opt,0) TreeOptLock

  $w.menu.opt add checkbutton -label TreeOptTraining -variable tree(training$baseNumber) -command "::tree::toggleTraining $baseNumber"
  set helpMessage($w.menu.opt,1) TreeOptTraining

  $w.menu.opt add checkbutton -label Annotations -variable tree(nagsAutopopulate$baseNumber) -command "::tree::refresh $baseNumber"

  $w.menu.opt add checkbutton -label TreeOptAutoLoadMask -variable ::tree::mask::autoLoadMask
  set helpMessage($w.menu.opt,3) TreeOptAutoLoadMask

  $w.menu.helpmenu add command -label TreeHelpTree -accelerator F1 -command {helpWindow Tree}
  $w.menu.helpmenu add command -label TreeHelpIndex -command {helpWindow Index}

  translateMenuLabels $w.menu

  autoscrollText y $w.f $w.f.tl Treeview
  $w.f.tl configure -wrap none -exportselection 1 -font font_Fixed
  #define default tags
  $w.f.tl tag configure bluefg -foreground DodgerBlue3
  # A database annotation shown beside a mask move, set apart from the mask's own.
  $w.f.tl tag configure dbnag -foreground gray50
  $w.f.tl tag configure greenfg -foreground SeaGreen
  $w.f.tl tag configure redfg -foreground red
  # Ensure color tags have highest priority
  $w.f.tl tag raise greenfg
  $w.f.tl tag raise redfg

  selection handle $w.f.tl "::tree::copyToSelection $baseNumber"

  ttk::frame $w.statusframe
  pack $w.statusframe -side bottom -fill x
  grid rowconfigure $w.statusframe 0 -weight 1
  grid columnconfigure $w.statusframe 0 -weight 1
  ttk::label $w.status -anchor w -font font_Small -relief sunken
  grid $w.status -in $w.statusframe -column 0 -row 0 -sticky nsew
  canvas $w.progress -height 0 -bg white -relief solid -border 1
  $w.progress create rectangle 0 0 0 0 -fill blue -outline blue -tags bar

  # The bar scrolls when the window is narrow; a thin scrollbar below it shows
  # that something is cut.
  set bar [scrollPanel $w.buttons $w.buttonssb horizontal]
  pack $w.buttons -side bottom -fill x
  pack $w.f -side top -expand 1 -fill both

  ttk::button $w.buttons.best -image tb_list -style Pad0.Small.TButton -command "::tree::best $baseNumber"
  ttk::button $w.buttons.graph -image tb_bargraph -style Pad0.Small.TButton -state disabled -command "::tree::graph $baseNumber 1"
  # add a button to start/stop tree refresh
  ttk::button $w.buttons.bStartStop -image tb_search_on -style Pad0.Small.TButton -command "::tree::toggleRefresh $baseNumber" ;# -relief flat

  ttk::checkbutton $w.buttons.allgames -textvar ::tr(allGames) -variable tree(allgames$baseNumber) -command "::tree::refresh $baseNumber"
  ttk::checkbutton $w.buttons.training -textvar ::tr(Training) -variable tree(training$baseNumber) -command "::tree::toggleTraining $baseNumber"
  ttk::checkbutton $w.buttons.annotations -textvar ::tr(Annotations) -variable tree(nagsAutopopulate$baseNumber) -command "::tree::refresh $baseNumber"

  # Add move depth selector
  ttk::label $w.buttons.depthlabel -textvar ::tr(TreeDepth)
  ttk::spinbox $w.buttons.depth -from 1 -to 4 -width 3 \
      -textvariable tree(movedepth$baseNumber) -command "::tree::refresh $baseNumber"
  bind $w.buttons.depth <Return> "::tree::refresh $baseNumber"

  foreach {b t} { best TreeFileBest graph TreeFileGraph allgames TreeOptLock  training TreeOptTraining bStartStop TreeOptStartStop depth TreeOptDepth depthlabel TreeOptDepth annotations Annotations } {
    set helpMessage($w.buttons.$b) $t
  }

  dialogbutton $w.buttons.stop -textvar ::tr(Stop)

  pack $w.buttons.best $w.buttons.graph $w.buttons.bStartStop $w.buttons.allgames $w.buttons.training \
      $w.buttons.annotations \
      -in $bar -side left -padx 3 -pady 2
  pack $w.buttons.depthlabel -in $bar -side left -padx "15 3" -pady 2
  pack $w.buttons.depth -in $bar -side left -padx "0 3" -pady 2
  packbuttons right $w.buttons.stop -in $bar
  $w.buttons.stop configure -state disabled

  wm minsize $w 40 5
  ::createToplevelFinalize $w

  # A mask is shared by every tree window, so only the first tree window
  # opens it; the others keep the mask that is already open. ::tree::openFill
  # does that once the window is on screen.
  set ::tree::cachesize($baseNumber) [lindex [sc_tree cacheinfo $baseNumber] 0]
  # The tab's title and the status line name the database before the tree fills.
  ::tree::status "" $baseNumber
  # The filter search and the move stats the first refresh runs take seconds
  # on a large database; run them once the window is on screen, so it is not
  # held unmapped while they run.
  ::win::afterShown $w [list ::tree::openFill $baseNumber]
}
################################################################################
# ::tree::openFill baseNumber
#   Fills a tree window that has just opened: opens the last-used mask when the
#   reader asked for that, otherwise runs the first refresh. Scheduled by
#   ::tree::make once the window is shown. A window another refresh already
#   filled in the meantime (the position changed while it opened) is left as
#   that refresh drew it.
proc ::tree::openFill { baseNumber } {
  if {![winfo exists .treeWin$baseNumber]} { return }
  # The reader stopped the fill: leave the window as Stop left it (empty and
  # inert) until the reader refreshes it.
  if {$::tree(stopped$baseNumber)} { return }
  # A refresh under way when this window mapped (a position change started
  # one) does not know the window: it listed the windows before this one
  # existed, so its searches will not fill it. Wait for it rather than
  # interrupting it, then decide again: by then it may have refreshed the
  # window, and a window that is still empty gets its fill.
  if {[info exists ::treeFilterUpdating_]} {
    after 50 [list ::tree::openFill $baseNumber]
    return
  }
  if {$::tree::mask::autoLoadMask && $::tree::mask::maskFile eq ""} {
    set lastMask [lindex $::tree::mask::recentMask 0]
    set loaded 0
    if {$lastMask ne ""} {
      # "autoLoad" makes a missing or damaged file non-fatal: the tree window
      # still opens, without a mask.
      set loaded [::tree::mask::open $lastMask autoLoad]
    }
    if {!$loaded && !$::tree(filled$baseNumber)} {
      ::tree::refresh $baseNumber
    }
    return
  }
  if {!$::tree(filled$baseNumber)} {
    ::tree::refresh $baseNumber
  }
}
################################################################################
proc ::tree::hideCtxtMenu { baseNumber } {
  set w .treeWin$baseNumber.f.tl.ctxtMenu
  if {[winfo exists $w]} {
    destroy $w
    focus .treeWin$baseNumber
  }
}
################################################################################
proc ::tree::selectCallback { baseNumber move } {
  # After a cancelled refresh the displayed moves belong to the previous
  # position; acting on them would play a move of the wrong position.
  if {$::tree(stale$baseNumber)} { return }
  if {$::tree(autorefresh$baseNumber)} {
    tree::select $move $baseNumber
  }
}

# The position has changed: until ::tree::dorefresh the displayed moves belong
# to the previous one and must not be played.
proc ::tree::markStale {} {
  foreach baseNumber [sc_base list] {
    if {[winfo exists .treeWin$baseNumber] && $::tree(autorefresh$baseNumber)} {
      set ::tree(stale$baseNumber) 1
    }
  }
}

################################################################################
# close the corresponding base if it is flagged as locked
proc ::tree::closeTree {baseNumber} {
  global tree
  ::tree::mask::close

  ::tree::hideCtxtMenu $baseNumber
    #  .treeWin$baseNumber.buttons.stop invoke

  set ::geometry(treeWin$baseNumber) [wm geometry .treeWin$baseNumber]
  focus .

  if {[winfo exists .treeGraph$baseNumber]} { destroy .treeGraph$baseNumber }
  destroy .treeBest$baseNumber
  destroy .treeWin$baseNumber
  if {$::tree(locked$baseNumber)} { ::file::Close $baseNumber }
  set curr_base [sc_base current]
  set ::treeWin [winfo exists .treeWin$curr_base]
}
################################################################################
proc ::tree::toggleTraining { baseNumber } {
  global tree

  # Training is exclusive: turning it on for one tree turns it off everywhere
  # else. Every open database is a tree, not just the first nine shortcut slots.
  foreach i [sc_base list] {
    if {! [winfo exists .treeWin$baseNumber] || $i == $baseNumber } { continue }
    set tree(training$i) 0
  }

  set ::tree::trainingBase 0
  set ::tree::trainingReplyBase 0
  set ::tree::userMovePending 0
  if {$tree(training$baseNumber)} {
    set ::tree::trainingBase $baseNumber
    # The Engine Window's Play from here also answers the reader's move. Only
    # one of the two may be on, so switching Training on stops it.
    if {[llength [info commands ::enginewin::playStop]]} {
      foreach id [array names ::enginewin::engState] {
        catch { ::enginewin::playStop $id }
      }
    }
  }
  ::tree::refresh $baseNumber
}

################################################################################
proc ::tree::doTraining { { n 0 } } {
  global tree
  # The reply is the tree's own: the move frequencies decide it. The old
  # Analysis Engine automove override was removed so training no longer
  # depends on that window.
  if {! [winfo exists .treeWin$::tree::trainingBase]} { return 1 }
  if { $::tree::trainingBase == 0 } { return 1 }

  # Before issuing a training move, annotate player's move
  if { $::tree::mask::maskFile != ""  } {
    set move_done [sc_game info previousMoveNT]
    if {$move_done != ""} {
      sc_move back
      set fen [ ::tree::mask::toShortFen [sc_pos fen] ]
      sc_move forward
      if { [info exists ::tree::mask::mask($fen)] } {
        set moves [ lindex $::tree::mask::mask($fen) 0 ]

        # if move out of Mask, and there exists moves in Mask, set a warning
        if { ! [ ::tree::mask::moveExists $move_done $fen ] } {
          if {[llength $moves] != 0} {
            set txt ""
            foreach elt $moves {
              append txt "[::trans [lindex $elt 0]][::tree::mask::nagText [lindex $elt 1]] "
            }
            sc_pos setComment "[sc_pos getComment] Mask : $txt"
          }
        }

        # if move was bad, set a warning
        set nag_played [::tree::mask::moveMark [::tree::mask::getNag $move_done $fen]]
        set nag_order { "??" " ?" "?!" $::tree::mask::emptyNag "!?" " !" "!!"}
        set txt ""
        foreach elt $moves {
          set n [::tree::mask::moveMark [lindex $elt 1]]
          if { [lsearch $nag_order $nag_played] < [lsearch $nag_order $n]} {
            append txt "[::trans [lindex $elt 0]][::tree::mask::nagText [lindex $elt 1]] "
          }
        }
        if {$txt != ""} {
          sc_pos addNag [string trim $nag_played]
          sc_pos setComment "[sc_pos getComment] Mask : $txt"
        }

        # if move was on an exclude line, set a warning (img = tb_cross)
        if { [::tree::mask::getImage $move_done 0] ==  "tb_cross" || \
              [::tree::mask::getImage $move_done 1] == "tb_cross"} {
          sc_pos setComment "[sc_pos getComment] Mask : excluded line"
        }
      }
    }
  }

  set moves [sc_filter treestats $::tree::trainingBase "tree"]
  set tot_freq 0
  foreach move $moves {
      lassign $move san freq
      if { $san ne {[end]} } { incr tot_freq $freq }
  }
  set random_move [expr {int( rand()*$tot_freq )}]
  set freq_move 0
  foreach move $moves {
      lassign $move san freq
      if { $san ne {[end]} } {
          incr freq_move $freq
          if {$random_move <= $freq_move } {
              set ::tree::trainingMove 1
              set result [addSanMove $san]
              set ::tree::trainingMove 0
              # The automatic reply itself may be the last move of the line.
              # Flag it for the refresh of the position it leads to: the tree
              # filter has not been updated yet at this point.
              if {$result} {
                set ::tree::trainingReplyBase $::tree::trainingBase
                return 1
              }
              # A move was selected but could not be played (e.g. a promotion
              # dialog was cancelled): do not treat it as the end of the line.
              return 2
          }
      }
  }

  # No reply available: either the line ends here (the move was found in the
  # database) or the move is not in the database at all. The caller reports
  # which one it is; automove may call this without a user move.
  return 0
}

################################################################################
# ::tree::trainingHasMoves
#   Returns true if the unrestricted "tree" filter has a continuation from the
#   current position. This is the filter doTraining uses; the displayed tree
#   may instead be composed with dbfilter when "all games" is off.
################################################################################
proc ::tree::trainingHasMoves { baseNumber } {
  foreach move [sc_filter treestats $baseNumber "tree"] {
    lassign $move san freq
    if { $san ne {[end]} && $freq > 0 } { return 1 }
  }
  return 0
}

################################################################################
# ::tree::trainingFeedback
#   Called in training mode when no automatic reply can be played. A move that
#   is in the database leaves games in the "tree" filter, so the line simply
#   ends there; a move that is not in the database leaves the filter empty.
################################################################################
proc ::tree::trainingFeedback { baseNumber } {
  set w .treeWin$baseNumber
  if {! [winfo exists $w]} { return }

  if {[sc_filter count $baseNumber "tree"] > 0} {
    set msg [tr TreeTrainingEndOfLine]
    if {$baseNumber == [sc_base current]
        && ! [catch {sc_game info result} res]
        && $res ne "*"} {
      if {$res eq "=-="} { set res "1/2-1/2" }
      append msg " ($res)"
    }
    set tag greenfg
  } else {
    set msg [tr TreeTrainingMoveNotInBase]
    set tag redfg
  }

  set msg "[tr Training]: $msg"
  $w.f.tl insert end "\n$msg\n" $tag
  $w.f.tl see end
  ::tree::status "  $msg" $baseNumber
}

################################################################################
proc ::tree::toggleLock { baseNumber } {
  ::tree::refresh $baseNumber
}

################################################################################
proc ::tree::select { move baseNumber } {
  global tree

  if {! [winfo exists .treeWin$baseNumber]} { return }

  # Handle move sequences: split by spaces and apply each move
  set moveList [split $move " "]
  foreach singleMove $moveList {
    if {$singleMove != ""} {
      addSanMove $singleMove
    }
  }
}

################################################################################

# Share of the tree window's progress bar used by the position search; the
# move stats, usually the slower step, fill the rest.
set ::tree::searchShare 0.3

# Returns the list of databases whose tree filter needs to be updated when
# the position of the main board changes.
# It must also disable commands that depend on the current position.
proc ::tree::listTreeBases {{base ""}} {
    if { $base == "" } {
        set base [sc_base list]
    }
    set bases {}
    foreach baseNumber $base {
        set w .treeWin$baseNumber
        if { [winfo exists $w] && $::tree(autorefresh$baseNumber) } {
            # A fresh refresh, asked for by the reader or a position change,
            # clears an earlier Stop.
            set ::tree(stopped$baseNumber) 0
            $w.buttons.best configure -state disabled
            ::tree::setGraphState $w $baseNumber 0
            $w.buttons.bStartStop configure -state disabled
            $w.buttons.training configure -state disabled
            $w.buttons.allgames configure -state disabled
            $w.buttons.stop configure -state normal
            $w.progress coords bar 0 0 0 0
            grid $w.progress -in $w.statusframe -column 0 -row 0 -sticky nsew
            # One bar for both steps: the search fills its first part and
            # the move stats (::tree::dorefresh) the rest.
            set progress "$w.progress [lindex [grid bbox $w.statusframe] 2] 100 $::tree::searchShare"
            $w.buttons.stop configure -command "
                ::cancelUpdateTreeFilter [list $progress]
                ::tree::restoreButtons $w $baseNumber
            "

            set filter "tree"
            if { $::tree(allgames$baseNumber) == 0 } {
                set filter [sc_filter compose $baseNumber "dbfilter" "tree"]
            }

            lappend bases [list $baseNumber $filter $progress]
        }
    }
    return $bases
}

proc ::tree::restoreButtons {w baseNumber} {
    grid forget $w.progress
    $w.buttons.best configure -state normal
    # Graph plots the rows of the last fill: it stays unavailable until the
    # window has filled once.
    if {$::tree(filled$baseNumber)} {
        ::tree::setGraphState $w $baseNumber 1
    }
    $w.buttons.bStartStop configure -state normal
    $w.buttons.training configure -state normal
    $w.buttons.allgames configure -state normal
    $w.buttons.stop configure -state disabled -command {}
}

# Enable or disable both Graph controls: the button and the File > Graph entry.
proc ::tree::setGraphState {w baseNumber enabled} {
    set state [expr {$enabled ? "normal" : "disabled"}]
    $w.buttons.graph configure -state $state
    $w.menu.file entryconfigure $::tree(graphMenu$baseNumber) -state $state
}

# Clear the training flags a cancelled refresh would otherwise leave behind.
# Only the base that owns the pending state is touched: userMovePending is
# set on a human move, before trainingReplyBase is known, so it is cleared
# for the training base independently of it.
proc ::tree::cancelPendingTraining { baseNumber } {
  if { $::tree::trainingReplyBase == $baseNumber } {
    set ::tree::trainingReplyBase 0
  }
  if { $::tree::trainingBase != 0 && $baseNumber == $::tree::trainingBase } {
    set ::tree::userMovePending 0
  }
}

proc ::tree::refresh { { baseNumber "" }} {
    if { $baseNumber != "" && [lsearch -exact [sc_base list] $baseNumber] == -1 } {
        displayLines $baseNumber "Error: the file is not open."
        return
    }
    ::updateTreeFilter $baseNumber
}

################################################################################
proc ::tree::dorefresh { baseNumber {filter "tree"}} {
  global tree treeWin
  set w .treeWin$baseNumber

  if {![winfo exists $w]} { return }
  if { ! $tree(autorefresh$baseNumber) } { return }
  if {$filter ne "tree"
    && ($tree(allgames$baseNumber) || $filter ne "dbfilter") } { return }

  if { $tree(allgames$baseNumber) == 0 } {
    set filter [sc_filter compose $baseNumber "dbfilter" "tree"]
  }
  # Continue the bar the search started: the stats fill its remaining part.
  # Outside ::updateTreeFilter there is no bar, and the stats run unguided.
  if {[info exists ::treeFilterUpdating_]} {
    progressBarContinue $w.progress [lindex [grid bbox $w.statusframe] 2] 100 \
        $::tree::searchShare
    # ::cancelUpdateTreeFilter only cancels the bar when this window is the
    # last pending entry. The search for this base has already finished, so
    # let Stop cancel the stats directly even when another window (a game
    # list with a position mask) is also waiting for the same base.
    $w.buttons.stop configure -command "::progressBarCancel"
  }
  set err [ catch { sc_tree stats $baseNumber $filter $tree(training$baseNumber) \
                                  $tree(order$baseNumber) $tree(movedepth$baseNumber) } moves]
  # The window may have been closed while the stats ran (its progress bar
  # going away is what interrupted them): there is nothing left to update.
  if {![winfo exists $w]} {
    ::tree::cancelPendingTraining $baseNumber
    return
  }
  if { $err } {
    set tree(status$baseNumber) ""
    if { $::errorCode == $::ERROR::UserCancel } {
      # If updateTreeFilter cleared its guard, the position changed while the
      # stats were running and a fresh refresh is due; schedule it and leave
      # the tree alone.
      if {[info exists ::treeFilterUpdating_] &&
          [llength $::treeFilterUpdating_] == 0} {
        # The position changed while the stats ran. Keep the retained rows
        # inert: ::updateTreeFilter schedules the refresh once notify returns.
        set tree(stale$baseNumber) 1
        return
      }
      # Otherwise the user pressed Stop. Keep the previous tree rather than
      # replacing it with an error, but mark it stale: it describes the
      # previous position and its moves must not be applied to the current
      # one.
      set tree(stale$baseNumber) 1
      # Keep the stop sticky: the deferred first fill must not start a new
      # search after it.
      set tree(stopped$baseNumber) 1
      # The cancelled refresh will not evaluate the training reply, so drop
      # the flags instead of letting an unrelated position consume them.
      ::tree::cancelPendingTraining $baseNumber
      ::tree::restoreButtons $w $baseNumber
      ::tree::setGraphState $w $baseNumber 0
      return
    }
    set moves [ERROR::getErrorMsg]
  }
  set tree(stale$baseNumber) 0
  catch {$w.f.tl itemconfigure 0 -foreground darkBlue}

  # Extract evaluation NAGs from games into the autoNag array. The mask is the
  # user's own work: displayLines shows these beside it, nothing writes to it.
  if { !$err && $tree(nagsAutopopulate$baseNumber) == 1 } {
    # Clear stale auto NAGs from the previous position
    foreach key [array names ::tree::autoNag "$baseNumber,*"] {
      unset ::tree::autoNag($key)
    }
    # Clear stale NAG histograms (used by "Find games with annotation")
    foreach key [array names tree "nagHist$baseNumber,*"] {
      unset tree($key)
    }
    unset -nocomplain tree(nagsError$baseNumber)
    unset -nocomplain tree(lastFen$baseNumber)
    if { [catch {
      set nagsData [sc_tree nags $baseNumber $filter 0]
      # Remember the position these data refer to
      if { $baseNumber == [sc_base current] } {
        set tree(lastFen$baseNumber) [sc_pos fen]
      }
      foreach entry $nagsData {
        set moveSAN [lindex $entry 0]
        set tree(nagHist$baseNumber,$moveSAN) [lrange $entry 1 end]
        set bestNag ""
        set bestCount 0
        foreach {nag count} [lrange $entry 1 end] {
          if { $count > $bestCount } {
            set bestNag $nag
            set bestCount $count
          }
        }
        if { $bestNag != "" } {
          set ::tree::autoNag($baseNumber,$moveSAN) $bestNag
        }
      }
    } errMsg ] } {
      set tree(nagsError$baseNumber) $errMsg
    }
  }

  ::tree::restoreButtons $w $baseNumber
  ::tree::status "" $baseNumber
  if { [info exists tree(nagsError$baseNumber)] } {
    ::tree::status "[tr Annotations]: $tree(nagsError$baseNumber)" $baseNumber
  }
  displayLines $baseNumber $moves
  set ::tree(filled$baseNumber) 1
  ::tree::setGraphState $w $baseNumber 1

  if {[winfo exists .treeGraph$baseNumber]} { ::tree::graph $baseNumber }

  # The training reply may have been the last move of the line. This refresh
  # is the first one whose "tree" filter describes the position it led to, so
  # this is where that can be detected. Consume the flag on the training
  # base's own refresh (other bases may refresh first).
  if {$::tree::trainingReplyBase == $baseNumber} {
    set ::tree::trainingReplyBase 0
    if {$tree(allgames$baseNumber)} {
      # The displayed stats already come from the unrestricted "tree" filter;
      # sc_tree stats returns only the title row (no newline) when there are
      # no moves.
      set hasMoves [expr {[string first "\n" $moves] != -1}]
    } else {
      # The display composes dbfilter with "tree", but training ignores
      # dbfilter. Ask the filter that doTraining actually uses, otherwise a
      # continuation outside dbfilter looks like the end of the line.
      set hasMoves [::tree::trainingHasMoves $baseNumber]
    }
    if {! $hasMoves} {
      ::tree::trainingFeedback $baseNumber
    }
  }

  # Reply to the move the user just made. trainingColor used to be latched
  # when Training was switched on, so the reply stopped as soon as the next
  # problem had the other side to move; userMovePending already says the move
  # was the user's, and training moves do not set it. Only the training base's
  # refresh may consume it: other tree windows refresh first and would use a
  # tree filter that still refers to the previous position.
  if {$::tree::trainingBase != 0
      && $baseNumber == $::tree::trainingBase
      && $::tree::userMovePending} {
    set ::tree::userMovePending 0
    if {! [::tree::doTraining]} {
      ::tree::trainingFeedback $baseNumber
    }
  }
}

################################################################################
# ::tree::getMoveNags
#   Returns the list {nag count ...} of the annotations recorded (during the
#   last tree refresh with the Annotations option enabled) for <move> in the
#   displayed position, or {} if unknown.
################################################################################
proc ::tree::getMoveNags { baseNumber move } {
  global tree
  if { [info exists tree(nagHist$baseNumber,$move)] } {
    return $tree(nagHist$baseNumber,$move)
  }
  return {}
}

################################################################################
# ::tree::contextMenu
#   Right-button menu on a move of the Tree window: offers to build the list
#   of the games where this move was played, in the displayed position, with
#   one of the recorded annotations.
################################################################################
proc ::tree::contextMenu { win baseNumber move x y xc yc } {
  global tree
  update idletasks

  set mctxt $win.ctxtMenu
  if { [winfo exists $mctxt] } {
    destroy $mctxt
  }

  set raw {}
  # The search needs a position snapshot from the last refresh; it is only
  # available when this base was the current one at that time
  if { [info exists tree(lastFen$baseNumber)] } {
    set raw [::tree::getMoveNags $baseNumber $move]
  }
  set hists {}
  foreach {nag count} $raw {
    lappend hists [list $count $nag]
  }
  set hists [lsort -integer -decreasing -index 0 $hists]

  menu $mctxt
  if { [llength $hists] == 0 } {
    $mctxt add command -label "[tr TreeFindGames]" -state disabled
  } else {
    menu $mctxt.find
    $mctxt add cascade -label "[tr TreeFindGames]:" -menu $mctxt.find
    foreach elt $hists {
      lassign $elt count nag
      $mctxt.find add command -label "$nag  ($count)" \
          -command "::tree::findAnnotatedGames $baseNumber [list $move] [list $nag]"
    }
    $mctxt.find add separator
    $mctxt.find add command -label "[tr TreeFindAnyAnn]" \
        -command "::tree::findAnnotatedGames $baseNumber [list $move] any"
  }
  $mctxt post [winfo pointerx .] [winfo pointery .]
}

################################################################################
# ::tree::gameHasNag
#   Scans the main line of a game (as returned by [sc_base getGame]) and
#   returns 1 if, immediately after reaching the position <fenPrefix> (the
#   first four FEN fields), the move <move> was played with the annotation
#   <nag> ("any" and "none" are also accepted).
#
#   Note: this does not rely on the ply stored in the search filter, since
#   that value has a different meaning depending on whether the position
#   searched for was the one before or after <move>.
################################################################################
proc ::tree::gameHasNag { positions fenPrefix move nag } {
  set prevFen ""
  foreach p $positions {
    if { [lindex $p 0] != 0 } { continue } ;# skip variations
    if { $prevFen ne ""
         && [join [lrange [split $prevFen " "] 0 3] " "] eq $fenPrefix
         && [lindex $p 5] eq $move } {
      set nags [lindex $p 3]
      switch -- $nag {
        any  { if { $nags ne "" } { return 1 } }
        none { if { $nags eq "" } { return 1 } }
        default {
          foreach n [split $nags " "] {
            if { $n eq $nag } { return 1 }
          }
        }
      }
    }
    set prevFen [lindex $p 2]
  }
  return 0
}

################################################################################
# ::tree::findAnnotatedGames
#   Builds the list of the games where, in the position displayed by the Tree
#   window, the move <move> was played with the annotation <nag> and opens it
#   in a game list window.
#
#   To keep the scan small, the move is first played on a scratch copy of the
#   current game (push/addSan/pop) and a native position search is run on the
#   resulting position: only the few games that actually played this move are
#   then decoded to check their annotations.
################################################################################
proc ::tree::findAnnotatedGames { baseNumber move nag } {
  global tree
  if { [info exists ::tree::nagSearchBusy] && $::tree::nagSearchBusy } { return }

  if { ! [info exists tree(lastFen$baseNumber)] } { return }
  set fenPrefix [join [lrange [split $tree(lastFen$baseNumber) " "] 0 3] " "]

  # The scratch navigation and the position search below operate on the
  # current base and its current game
  if { $baseNumber != [sc_base current] } {
    tk_messageBox -title scidCommunity -icon warning -type ok \
        -message [tr TreeFindStalePos]
    return
  }
  # If the board has moved on since the last tree refresh, ask to go back
  if { [join [lrange [split [sc_pos fen] " "] 0 3] " "] ne $fenPrefix } {
    tk_messageBox -title scidCommunity -icon warning -type ok \
        -message [tr TreeFindStalePos]
    return
  }

  # Candidates: games that reached the position AFTER this move.
  # The annotations are verified afterwards by scanning each candidate game
  # for the move played from the displayed position.
  set cand ""
  set nCand 0
  if { [catch { sc_game push copyfast }] } {
    ERROR::MessageBox
    return
  }
  set innerErr [catch {
    sc_move addSan $move
    set cand [sc_filter new $baseNumber]
    sc_filter reset $baseNumber $cand full
    sc_filter search $baseNumber $cand board Exact 0 0 -filter AND
    if { $tree(allgames$baseNumber) == 0 } {
      sc_filter and $baseNumber $cand dbfilter
    }
    set nCand [sc_filter count $baseNumber $cand]
  }]
  # Always restore the current game (pop also restores its altered flag)
  sc_game pop

  if { $innerErr || $nCand == 0 } {
    if { $cand ne "" } { catch { sc_filter release $baseNumber $cand } }
    ::tree::status "" $baseNumber
    if { $innerErr && $::errorCode != $::ERROR::UserCancel } {
      ERROR::MessageBox
    }
    return
  }

  # Working copy of the filter; non-matching games will be removed from it
  set res [sc_filter new $baseNumber]
  sc_filter copy $baseNumber $res $cand

  set ::tree::nagSearchBusy 1
  set scanned 0
  set err [catch {
    foreach {idx line deleted} [sc_base gameslist $baseNumber 0 $nCand $cand N+] {
      set gnum [lindex [split $idx "_"] 0]
      incr scanned
      if { ($scanned % 100) == 0 } {
        ::tree::status "[tr TreeFindGames]: $scanned / $nCand" $baseNumber
        update idletasks
      }
      if { ! [::tree::gameHasNag [sc_base getGame $baseNumber $gnum] \
                  $fenPrefix $move $nag] } {
        sc_filter remove $baseNumber $res $gnum
      }
    }
  }]
  set ::tree::nagSearchBusy 0

  catch { sc_filter release $baseNumber $cand }

  ::tree::status "" $baseNumber
  if { $err } {
    catch { sc_filter release $baseNumber $res }
    if { $::errorCode != $::ERROR::UserCancel } { ERROR::MessageBox }
    return
  }

  # Open (or update) the game list window showing the result
  set lw .treeNagList$baseNumber
  set nagTxt [expr { $nag eq "any" ? "" : $nag }]
  set ::gamelistTitle($lw) "[tr TreeFindGames]: $move$nagTxt"
  if { [lsearch -exact $::windows::gamelist::wins $lw] != -1 } {
    ::windows::gamelist::SetBase $lw $baseNumber $res
    ::win::makeVisible $lw
  } else {
    if { ! [::win::createWindow $lw ""] } {
      catch { sc_filter release $baseNumber $res }
      return
    }
    ::windows::gamelist::createWin_ $lw $baseNumber $res
  }
}

################################################################################
#
################################################################################
proc ::tree::displayLines { baseNumber moves } {
  global ::tree::mask::maskFile tree

  ::tree::mask::setCacheFenIndex

  set lMoves {}
  set w .treeWin$baseNumber
  set showAutoNagCol 0

  $w.f.tl configure -state normal

  set moves [split $moves "\n"]

  # for the graph display
  set ::tree::treeData$baseNumber $moves
  # The text shows the move column only as wide as the longest move; the
  # parsing below (score colour, clicked move) keeps reading the raw lines.
  set shown [lindex [::tree::compactLines $moves] 0]

  set len [llength $moves]
  $w.f.tl delete 1.0 end

  foreach t [$w.f.tl tag names] {
    if { [ string match "tagclick*" $t ] || [ string match "tagtooltip*" $t ] } {
      $w.f.tl tag delete $t
    }
  }
  # Remove all color tag ranges (but keep the tag definitions)
  $w.f.tl tag remove greenfg 1.0 end
  $w.f.tl tag remove redfg 1.0 end

  # Position comment
  set hasPositionComment 0
  if { $maskFile != "" } {
    set posComment [::tree::mask::getPositionComment]
    if {$posComment != ""} {
      set hasPositionComment 1
      set firstLine [ lindex [split $posComment "\n"] 0 ]
      $w.f.tl insert end "$firstLine\n" [ list bluefg tagtooltip_poscomment ]
      ::utils::tooltip::Set $w.f.tl -tag tagtooltip_poscomment $posComment
      $w.f.tl tag bind tagtooltip_poscomment <Double-Button-1> "::tree::mask::addComment"
    }
  }

  # Determine if we have any auto NAGs for this display (mask-less mode)
  if { $maskFile == "" && $tree(nagsAutopopulate$baseNumber) == 1 } {
    for { set i 1 } { $i < [expr $len - 3 ] } { incr i } {
      set line [lindex $moves $i]
      if {$line == ""} { continue }
      set move [lindex $line 1]
      set move [::untrans $move]
      set lookMove [lindex [split $move " "] 0]
      if { [info exists ::tree::autoNag($baseNumber,$lookMove)] } {
        set showAutoNagCol 1
        break
      }
    }
  }

  # Pick the best empty spacer image (the theme's icon if loaded, else the GIF)
  set autoNagImg "tb_empty"
  if { [lsearch [image names] "::icon::tb_empty"] != -1 } { set autoNagImg "::icon::tb_empty" }

  # A move can carry several NAGs, so the mask's NAG column is as wide as the
  # longest entry of this position: a mask move's symbols, or the database
  # annotation shown on a row where the mask has no symbol for the column.
  set nagWidth 2
  array set dbNag {}
  if { $maskFile != "" } {
    foreach m [::tree::mask::getAllMoves] {
      set nagWidth [expr { max($nagWidth, [string length [::tree::mask::nagText [lindex $m 1]]]) }]
    }
  }
  if { $maskFile != "" && $tree(nagsAutopopulate$baseNumber) == 1 } {
    for { set i 1 } { $i < [expr $len - 3 ] } { incr i } {
      set lookMove [lindex [::untrans [lindex $moves $i 1]] 0]
      if { [info exists ::tree::autoNag($baseNumber,$lookMove)]
           && [::tree::mask::nagText [::tree::mask::getNag $lookMove]] eq "" } {
        set dbNag($i) [::board::_nagDisplay $::tree::autoNag($baseNumber,$lookMove)]
        set nagWidth [expr { max($nagWidth, [string length $dbNag($i)]) }]
      }
    }
  }
  set maskPad [string repeat " " [expr { $nagWidth + 2 }]]

  # Display the first line
  if { $maskFile != "" || $showAutoNagCol } {
    $w.f.tl image create end -image $autoNagImg -align center
    $w.f.tl image create end -image $autoNagImg -align center
    if { $maskFile != "" } {
      $w.f.tl insert end $maskPad
      $w.f.tl tag bind tagclick0 <ButtonPress-$::MB3> "::tree::mask::contextMenu $w.f.tl dummy %x %y %X %Y ; break"
    } else {
      $w.f.tl insert end "     "
    }
  }
  $w.f.tl insert end "[lindex $shown 0]\n" tagclick0

  for { set i 1 } { $i < [expr $len - 3 ] } { incr i } {
    set line [lindex $moves $i]
    if {$line == ""} { continue }
    set move [lindex $line 1]
    set move [::untrans $move]
    lappend lMoves $move
    set colorScore [::tree::getColorScore $line]
    if { $move == "\[end\]" } { set colorScore "" }

    set tagfg ""

    if { $maskFile != "" && $i > 0 && $i < [expr $len - 3] } {
      if { [::tree::mask::moveExists $move] } {
        set tagfg "bluefg"
      }
    }
    if { $maskFile != "" } {
      if { $i > 0 && $i < [expr $len - 3] && $move != "\[end\]" } {
        # images
        foreach j { 0 1 } {
          set img [::tree::mask::getImage $move $j]
          $w.f.tl image create end -image $img -align center
        }
        # color tag
        $w.f.tl tag configure color$i -background [::tree::mask::shownColor [::tree::mask::getColor $move]]
        $w.f.tl insert end "  " color$i
        # NAG tag
        if { [info exists dbNag($i)] } {
          $w.f.tl insert end [format %${nagWidth}s $dbNag($i)] dbnag
        } else {
          $w.f.tl insert end [::tree::mask::nagCell $move $nagWidth]
        }
      } else  {
        $w.f.tl image create end -image tb_empty -align center
        $w.f.tl image create end -image tb_empty -align center
        $w.f.tl insert end "  [string repeat " " $nagWidth]"
      }
    } elseif { $showAutoNagCol } {
      $w.f.tl image create end -image $autoNagImg -align center
      $w.f.tl image create end -image $autoNagImg -align center
      $w.f.tl insert end "  "
      set autoNag ""
      if { $i > 0 && $i < [expr $len - 3] && $move != "\[end\]" } {
        set lookMove [lindex [split $move " "] 0]
        if { [info exists ::tree::autoNag($baseNumber,$lookMove)] } {
          # The Annotations column shows evaluations too.
          set autoNag [join [::tree::mask::nagSymbols $::tree::autoNag($baseNumber,$lookMove)] ""]
        }
      }
      if { $autoNag == "" } {
        set autoNag "   "
      } else {
        set autoNag [string range "$autoNag   " 0 2]
      }
      $w.f.tl insert end $autoNag
    }
    # Move and stats
    set lineStart [$w.f.tl index "end - 1 chars"]
    $w.f.tl insert end [lindex $shown $i] [list $tagfg tagtooltip$i]
    set lineEnd [$w.f.tl index "end - 1 chars"]
    # Calculate character positions within the line for coloring
    # Score is at positions 51-58 (7 chars: "  53.6%") of a line as sc_tree
    # prints it, as far right or left as the line shown has its games colon
    if {$colorScore != ""} {
      set o [::tree::rowShift [lindex $shown $i]]
      if {$o eq ""} { set o 0 }
      set scoreStart [$w.f.tl index "$lineStart + [expr {51 + $o}] chars"]
      set scoreEnd [$w.f.tl index "$lineStart + [expr {58 + $o}] chars"]
      $w.f.tl tag add $colorScore $scoreStart $scoreEnd
    }
    if {$move != "" && $move != "---" && $move != "\[end\]" && $i != [expr $len -2] && $i != 0} {
      $w.f.tl tag bind tagclick$i <Button-1> "[list ::tree::selectCallback $baseNumber $move ] ; break"
    }

    if { $maskFile != "" } {
      # Move comment
      set comment [::tree::mask::getComment $move]
      if {$comment != ""} {
        set firstLine [::tree::mask::commentLine [::tree::mask::getNag $move] $comment]
        $w.f.tl insert end " $firstLine" tagtooltip$i
        ::utils::tooltip::Set $w.f.tl -tag tagtooltip$i $comment
        $w.f.tl tag bind tagtooltip$i <Double-Button-1> "::tree::mask::addComment $move"
      }
    }

    if { $maskFile != "" } {
      # Bind right button to popup a contextual menu:
      $w.f.tl tag bind tagclick$i <ButtonPress-$::MB3> "::tree::mask::contextMenu $w.f.tl $move %x %y %X %Y ; break"
    } elseif { $tree(nagsAutopopulate$baseNumber) == 1
               && $move != "" && $move != "---" && $move != "\[end\]" } {
      # Bind right button to search games by annotation:
      set lookMove [lindex [split $move " "] 0]
      $w.f.tl tag bind tagclick$i <ButtonPress-$::MB3> \
          "::tree::contextMenu $w.f.tl $baseNumber [list $lookMove] %x %y %X %Y ; break"
    }
    $w.f.tl tag add tagclick$i [expr $i +1 + $hasPositionComment].0 [expr $i + 1 + $hasPositionComment].end

    $w.f.tl insert end "\n"

  } ;# end for loop

  # Display the last lines (total)
  for { set i [expr $len - 3 ] } { $i < [expr $len - 1 ] } { incr i } {
    if { $maskFile != "" || $showAutoNagCol } {
      set img [expr { $maskFile != "" ? "tb_empty" : $autoNagImg }]
      $w.f.tl image create end -image $img -align center
      $w.f.tl image create end -image $img -align center
      if { $maskFile != "" } {
        $w.f.tl insert end $maskPad
      } else {
        $w.f.tl insert end "     "
      }
    }
    $w.f.tl insert end "[lindex $shown $i]\n"
  }

  # Add moves present in Mask and not in Tree
  set idx $len
  if { $maskFile != "" } {
    set movesMask [::tree::mask::getAllMoves]
    foreach m $movesMask {
      if {  [ scan [$w.f.tl index end] "%d.%d" currentLine dummy] != 2 } {
        puts "ERROR scan index end [$w.f.tl index end]"
      }
      # move nag color move_anno
      if {[::tree::mask::moveIndex $lMoves [lindex $m 0]] != -1 || [lindex $m 0] == "null"} {
        continue
      }

      $w.f.tl tag bind tagclick$idx <Button-1> "[list ::tree::selectCallback $baseNumber [lindex $m 0] ] ; break"
      # images
      foreach j {4 5} {
        if {[lindex $m $j] == ""} {
          $w.f.tl image create end -image tb_empty -align center
        } else  {
          $w.f.tl image create end -image [lindex $m $j] -align center
        }
      }

      # color tag
      $w.f.tl tag configure color$idx -background [::tree::mask::shownColor [lindex $m 2]]
      $w.f.tl insert end "  " color$idx
      # NAG tag
      $w.f.tl insert end [::tree::mask::nagCell [lindex $m 0] $nagWidth]
      # move
      $w.f.tl insert end " [::trans [lindex $m 0] ]" bluefg
      # comment
      set comment [lindex $m 3]
      set firstLine [::tree::mask::commentLine [lindex $m 1] $comment]
      if {$firstLine != ""} {
        $w.f.tl insert end " $firstLine" tagtooltip$idx
        ::utils::tooltip::Set $w.f.tl -tag tagtooltip$idx $comment
        $w.f.tl tag bind tagtooltip$idx <Double-Button-1> "::tree::mask::addComment [lindex $m 0]"
      }
      $w.f.tl insert end "\n"

      # Bind right button to popup a contextual menu:
      $w.f.tl tag bind tagclick$idx <ButtonPress-$::MB3> "::tree::mask::contextMenu $w.f.tl  [lindex $m 0] %x %y %X %Y ; break"
      $w.f.tl tag add tagclick$idx [ expr $currentLine -1].0 [ expr $currentLine -1].end
      incr idx
    }
  }

  # Keep text widget in normal state to allow tag colors to show
  # But make it read-only by unbinding edit keys
  foreach key {<Key> <BackSpace> <Delete>} {
    bind $w.f.tl $key {break}
  }
  # $w.f.tl configure -state disabled
}
################################################################################
# returns a list with (ngames freq success eloavg perf avLen win) or
# {} if there was a problem during parsing
# The columns are those of sc_tree stats (src/tkscid.cpp sc_tree_stats):
#  1: e4                        B00a      162: 54.0%   50.6%  2220  2202     3  2009   29%      35.80%
# games 36-42, freq 44-49, score 51-56, Elo 60-63, perf 66-69, avLen 72-75,
# all of them ::tree::rowShift columns further right in a row pushed right
################################################################################
proc ::tree::getLineValues { l } {
  set ret {}
  set o [::tree::rowShift $l]
  if {$o eq ""} { return {} }
  if {[scan [string range $l [expr {35 + $o}] [expr {43 + $o}]] "%d:" ngames] != 1} {
    return {}
  } else  {
    lappend ret $ngames
  }

  if {[scan [string range $l [expr {44 + $o}] [expr {49 + $o}]] "%f%%" freq] != 1} {
    return {}
  } else  {
    lappend ret $freq
  }

  if {[scan [string range $l [expr {51 + $o}] [expr {56 + $o}]] "%f%%" success] != 1} {
    return {}
  } else  {
    lappend ret $success
  }

  if {[scan [string range $l [expr {58 + $o}] [expr {63 + $o}]] "%d" eloavg] != 1} {
    return {}
  } else  {
    lappend ret $eloavg
  }

  if {[scan [string range $l [expr {64 + $o}] [expr {69 + $o}]] "%d" perf] != 1} {
    return {}
  } else  {
    lappend ret $perf
  }

  if {[scan [string range $l [expr {70 + $o}] [expr {75 + $o}]] "%d" avLen] != 1} {
    set avLen 0
  }
  lappend ret $avLen

  # Win column is 9 chars at the end
  set win [string range $l end-8 end]
  regsub -all {%} $win "" win
  regsub -all { } $win "" win
  regsub -all {,} $win . win
  if {[string is double -strict $win]} {
      lappend ret $win
  } else {
      lappend ret 0.0
  }

  return $ret
}
################################################################################
# returns the color to use for score (red, green) or ""
################################################################################
proc ::tree::getColorScore { line } {
  set data [::tree::getLineValues $line]
  if { $data == {} } { return "" }
  set ngames [lindex $data 0]
  set freq [lindex $data 1]
  set success [lindex $data 2]
  set eloavg [lindex $data 3]
  set perf [lindex $data 4]
  if { $ngames < $::tree::scoreHighlight_MinGames } {
    return ""
  }
  set wavg [ expr 50 + $::tree::scoreHighlight_WhiteExpectedScoreBonus ]
  set bavg [ expr 50 - $::tree::scoreHighlight_WhiteExpectedScoreBonus ]
  if { [sc_pos side] == "white" && $success > [ expr $wavg + $::tree::scoreHighlight_Margin ] || \
        [sc_pos side] == "black" && $success < [ expr $wavg - $::tree::scoreHighlight_Margin ] } {
    return greenfg
  }
  if { [sc_pos side] == "white" && $success < [ expr $wavg - $::tree::scoreHighlight_Margin ] || \
        [sc_pos side] == "black" && $success > [ expr $wavg + $::tree::scoreHighlight_Margin ] } {
    return redfg
  }
  return ""
}

################################################################################
proc ::tree::status { msg baseNumber } {
  global tree

  set w .treeWin$baseNumber
  if { $tree(status$baseNumber) == "" } {
    catch {sc_base filename $baseNumber} tree(status$baseNumber)
    set tree(status$baseNumber) [file tail $tree(status$baseNumber)]
    ::setTitle $w "scidCommunity: [tr TreeWindowTitle] $baseNumber: $tree(status$baseNumber)"
  }

  if {$msg != ""} {
    set status $msg
  } else {
    set status "  $::tr(Database) $baseNumber: $tree(status$baseNumber)"
    if {$tree(locked$baseNumber)} { append status " ($::tr(TreeLocked))" }
    if {! $tree(allgames$baseNumber)} {
      append status "   $::tr(Filter)"
      append status ": [::windows::gamelist::filterText "" $baseNumber]"
    }
    # Show how long the last refresh took when it was noticeable, so a slow
    # tree can be diagnosed without a profiler.
    if {![catch {sc_tree timing $baseNumber} timing]} {
      lassign $timing searchMs statsMs cacheHit
      if {$searchMs + $statsMs >= 250} {
        append status "   $::tr(TreeTimingSearch) [format %.1f [expr {$searchMs / 1000.0}]]s"
        append status " / $::tr(TreeTimingStats) [format %.1f [expr {$statsMs / 1000.0}]]s"
        if {$cacheHit} { append status " (cache)" }
      }
    }
  }
  $w.status configure -text $status
}

################################################################################
set tree(standardLines) {
  {}
  {1.c4}
  {1.c4 c5}
  {1.c4 c5 2.Nf3}
  {1.c4 e5}
  {1.c4 Nf6}
  {1.c4 Nf6 2.Nc3}
  {1.d4}
  {1.d4 d5}
  {1.d4 d5 2.c4}
  {1.d4 d5 2.c4 c6}
  {1.d4 d5 2.c4 c6 3.Nf3}
  {1.d4 d5 2.c4 c6 3.Nf3 Nf6}
  {1.d4 d5 2.c4 c6 3.Nf3 Nf6 4.Nc3}
  {1.d4 d5 2.c4 c6 3.Nf3 Nf6 4.Nc3 dxc4}
  {1.d4 d5 2.c4 c6 3.Nf3 Nf6 4.Nc3 e6}
  {1.d4 d5 2.c4 c6 3.Nf3 Nf6 4.Nc3 e6 5.e3}
  {1.d4 d5 2.c4 e6}
  {1.d4 d5 2.c4 e6 3.Nc3}
  {1.d4 d5 2.c4 e6 3.Nc3 Nf6}
  {1.d4 d5 2.c4 e6 3.Nf3}
  {1.d4 d5 2.c4 dxc4}
  {1.d4 d5 2.c4 dxc4 3.Nf3}
  {1.d4 d5 2.c4 dxc4 3.Nf3 Nf6}
  {1.d4 d5 2.Nf3}
  {1.d4 d5 2.Nf3 Nf6}
  {1.d4 d5 2.Nf3 Nf6 3.c4}
  {1.d4 d6}
  {1.d4 d6 2.c4}
  {1.d4 Nf6}
  {1.d4 Nf6 2.c4}
  {1.d4 Nf6 2.c4 c5}
  {1.d4 Nf6 2.c4 d6}
  {1.d4 Nf6 2.c4 e6}
  {1.d4 Nf6 2.c4 e6 3.Nc3}
  {1.d4 Nf6 2.c4 e6 3.Nc3 Bb4}
  {1.d4 Nf6 2.c4 e6 3.Nf3}
  {1.d4 Nf6 2.c4 g6}
  {1.d4 Nf6 2.c4 g6 3.Nc3}
  {1.d4 Nf6 2.c4 g6 3.Nc3 Bg7}
  {1.d4 Nf6 2.c4 g6 3.Nc3 Bg7 4.e4}
  {1.d4 Nf6 2.c4 g6 3.Nc3 Bg7 4.e4 d6}
  {1.d4 Nf6 2.c4 g6 3.Nc3 Bg7 4.e4 d6 5.Nf3}
  {1.d4 Nf6 2.c4 g6 3.Nc3 Bg7 4.e4 d6 5.Nf3 O-O}
  {1.d4 Nf6 2.c4 g6 3.Nc3 Bg7 4.e4 d6 5.Nf3 O-O 6.Be2}
  {1.d4 Nf6 2.c4 g6 3.Nf3}
  {1.d4 Nf6 2.Bg5}
  {1.d4 Nf6 2.Bg5 Ne4}
  {1.d4 Nf6 2.Nf3}
  {1.d4 Nf6 2.Nf3 e6}
  {1.d4 Nf6 2.Nf3 g6}
  {1.e4}
  {1.e4 c5}
  {1.e4 c5 2.c3}
  {1.e4 c5 2.c3 d5}
  {1.e4 c5 2.c3 Nf6}
  {1.e4 c5 2.Nc3}
  {1.e4 c5 2.Nc3 Nc6}
  {1.e4 c5 2.Nf3}
  {1.e4 c5 2.Nf3 d6}
  {1.e4 c5 2.Nf3 d6 3.d4}
  {1.e4 c5 2.Nf3 d6 3.d4 cxd4}
  {1.e4 c5 2.Nf3 d6 3.d4 cxd4 4.Nxd4}
  {1.e4 c5 2.Nf3 d6 3.d4 cxd4 4.Nxd4 Nf6}
  {1.e4 c5 2.Nf3 d6 3.d4 cxd4 4.Nxd4 Nf6 5.Nc3}
  {1.e4 c5 2.Nf3 d6 3.d4 cxd4 4.Nxd4 Nf6 5.Nc3 a6}
  {1.e4 c5 2.Nf3 d6 3.d4 cxd4 4.Nxd4 Nf6 5.Nc3 e6}
  {1.e4 c5 2.Nf3 d6 3.d4 cxd4 4.Nxd4 Nf6 5.Nc3 g6}
  {1.e4 c5 2.Nf3 d6 3.d4 cxd4 4.Nxd4 Nf6 5.Nc3 Nc6}
  {1.e4 c5 2.Nf3 d6 3.Bb5+}
  {1.e4 c5 2.Nf3 e6}
  {1.e4 c5 2.Nf3 Nc6}
  {1.e4 c5 2.Nf3 Nc6 3.d4}
  {1.e4 c5 2.Nf3 Nc6 3.Bb5}
  {1.e4 c6}
  {1.e4 c6 2.d4}
  {1.e4 c6 2.d4 d5}
  {1.e4 c6 2.d4 d5 3.e5}
  {1.e4 c6 2.d4 d5 3.Nc3}
  {1.e4 c6 2.d4 d5 3.Nd2}
  {1.e4 d5}
  {1.e4 d6}
  {1.e4 d6 2.d4}
  {1.e4 d6 2.d4 Nf6}
  {1.e4 d6 2.d4 Nf6 3.Nc3}
  {1.e4 e5}
  {1.e4 e5 2.Nf3}
  {1.e4 e5 2.Nf3 Nc6}
  {1.e4 e5 2.Nf3 Nc6 3.d4}
  {1.e4 e5 2.Nf3 Nc6 3.Bb5}
  {1.e4 e5 2.Nf3 Nc6 3.Bb5 a6}
  {1.e4 e5 2.Nf3 Nc6 3.Bb5 a6 4.Ba4}
  {1.e4 e5 2.Nf3 Nc6 3.Bb5 a6 4.Ba4 Nf6}
  {1.e4 e5 2.Nf3 Nc6 3.Bb5 a6 4.Ba4 Nf6 5.O-O}
  {1.e4 e5 2.Nf3 Nc6 3.Bc4}
  {1.e4 e5 2.Nf3 Nf6}
  {1.e4 e6}
  {1.e4 e6 2.d4}
  {1.e4 e6 2.d4 d5}
  {1.e4 e6 2.d4 d5 3.Nc3}
  {1.e4 e6 2.d4 d5 3.Nc3 Bb4}
  {1.e4 e6 2.d4 d5 3.Nc3 Nf6}
  {1.e4 e6 2.d4 d5 3.Nd2}
  {1.e4 e6 2.d4 d5 3.Nd2 c5}
  {1.e4 e6 2.d4 d5 3.Nd2 Nf6}
  {1.e4 Nf6}
  {1.e4 Nf6 2.e5}
  {1.e4 Nf6 2.e5 Nd5}
  {1.Nf3}
  {1.Nf3 Nf6}
}
# if there is a treecache file source it, otherwise use hard coded
# values above
catch {safeLoadConfig [scidConfigFile treecache]}


################################################################################
# ::tree::best
#   Open/Close the window of best (highest-rated) tree games.
#
proc ::tree::best { baseNumber } {
  set w .treeBest$baseNumber
  if {[winfo exists $w]} {
    destroy $w
  } else {
    .treeWin$baseNumber.buttons.best state pressed
    set filter "tree"
    if { $::tree(allgames$baseNumber) == 0 } {
      set filter [sc_filter compose $::tree(base$baseNumber) "dbfilter" "tree"]
    }
    ::windows::gamelist::OpenTreeBest $::tree(base$baseNumber) $w $filter
    bind $w <Destroy> "+.treeWin$baseNumber.buttons.best state !pressed"
  }
}

################################################################################
# ::tree::graphRedraw
#   Redraws the tree graph window.
#
proc ::tree::graphRedraw { baseNumber } {
  .treeGraph$baseNumber.c itemconfigure text -width [expr {[winfo width .treeGraph$baseNumber.c] - 50}]
  .treeGraph$baseNumber.c coords text [expr {[winfo width .treeGraph$baseNumber.c] / 2}] 10
  ::utils::graph::configure tree$baseNumber -height [expr {[winfo height .treeGraph$baseNumber.c] - 100}]
  ::utils::graph::configure tree$baseNumber -width [expr {[winfo width .treeGraph$baseNumber.c] - 50}]
  ::utils::graph::redraw tree$baseNumber
}

################################################################################
# ::tree::graph
#   Updates the tree graph window, creating it if necessary.
#   bpress: the button/menu was selected => bring window to front
#
proc ::tree::graph { baseNumber {bpress 0}} {
  set w .treeGraph$baseNumber
  if {! [winfo exists .treeWin$baseNumber]} { return }
  # Before the first fill there are no rows to plot.
  if {!$::tree(filled$baseNumber)} { return }
  # The graph plots ::tree::treeData, which still holds the previous position
  # after a cancelled refresh; its title comes from the current position.
  if {$::tree(stale$baseNumber)} { return }
  if {! [winfo exists $w]} {
    toplevel $w
    setWinLocation $w
    bind $w <Escape> "destroy $w"
    bind $w <F1> {helpWindow Tree Graph}

    menu $w.menu
    ::setMenu $w $w.menu
    $w.menu add cascade -label GraphFile -menu $w.menu.file
    menu $w.menu.file
    $w.menu.file add command -label GraphFileColor -command "::tools::graphs::Save color $w.c"
    $w.menu.file add command -label GraphFileGrey -command "::tools::graphs::Save gray $w.c"
    $w.menu.file add separator
    $w.menu.file add command -label GraphFileClose -command "destroy $w"

    canvas $w.c -width 500 -height 300 -selectforeground [ttk::style lookup . -foreground] -background [ttk::style lookup . -background]
    pack $w.c -side top -fill both -expand yes
    $w.c create text 25 10 -tag text -justify center -width 1 -font font_Regular -anchor n
    update
    bind $w <Configure> "::tree::graphRedraw $baseNumber"
    bind $w.c <Button-1> "::tree::graph $baseNumber"
    ::setTitle $w "scidCommunity: Tree Graph $baseNumber: [file tail [sc_base filename $baseNumber]]"
    # wm minsize $w 300 200
    ::tree::configGraphMenus "" $baseNumber
  } elseif {$bpress == 1} {
    focus $w
    raise $w
  }

  $w.c configure -background [ttk::style lookup . -background]
  $w.c itemconfigure text -fill [ttk::style lookup . -foreground] -width [expr {[winfo width $w.c] - 50}]
  $w.c coords text [expr {[winfo width $w.c] / 2}] 10
  set height [expr {[winfo height $w.c] - 100}]
  set width [expr {[winfo width $w.c] - 50}]
  ::utils::graph::create tree$baseNumber -width $width -height $height -xtop 25 -ytop 60 \
      -xmin 0.5 -xtick 1 -ytick 5 -font font_Small -canvas $w.c

  set data {}
  set xlabels {}
  set othersCount 0
  set numOthers 0
  set othersName "..."
  set count 0
  set othersScore 0.0
  set mean 50.0
  set totalGames 0
  set treeData [subst $[subst {::tree::treeData$baseNumber} ] ]
  # [.treeWin$baseNumber.f.tl get 0 end]

  set numTreeLines [llength $treeData]
  set totalLineIndex [expr $numTreeLines - 2]

  for {set i 0} {$i < [llength $treeData]} {incr i} {
    # Extract info from each line of the tree window:
    # Note we convert "," decimal char back to "." where necessary.
    set line [lindex $treeData $i]
    # columns are further right in a row pushed right by a long move string
    set o [::tree::rowShift $line]
    if {$o eq ""} { set o 0 }
    set mNum [string trim [string range $line  0  1]]
    set freq [string trim [string range $line [expr {35 + $o}] [expr {42 + $o}]]]
    set fpct [string trim [string range $line [expr {44 + $o}] [expr {49 + $o}]]]
    regsub -all {%} $fpct "" fpct
    regsub -all {,} $fpct . fpct
    set move [string trim [string range $line  4 [expr {28 + $o}]]]
    set score [string trim [string range $line [expr {52 + $o}] [expr {57 + $o}]]]
    regsub -all {%} $score "" score
    regsub -all {,} $score . score
    if {$score > 99.9} { set score 99.9 }
    # Check if this line is "TOTAL:" line:
    if {$i == $totalLineIndex} {
      set mean $score
      set totalGames $freq
    }
    # Add info for this move to the graph if necessary:
    if {[string index $line 2] == ":"  &&  [string compare "<end>" $move]} {
      if {$fpct < 1.0  ||  $freq < 5  ||  $i > 5} {
        incr othersCount $freq
        incr numOthers
        set othersScore [expr {$othersScore + (double($freq) * $score)}]
        set m $move
        if {$numOthers > 1} { set m "..." }
      } else {
        incr count
        lappend data $count
        lappend data $score
        lappend xlabels [list $count "$move ([expr round($score)]%)\n$freq: [expr round($fpct)]%"]
      }
    }
  }

  # Add extra bar for other moves if necessary:
  if {$numOthers > 0  &&  $totalGames > 0} {
    incr count
    set fpct [expr {double($othersCount) * 100.0 / double($totalGames)}]
    set sc [expr {round($othersScore / double($othersCount))}]
    set othersName "$m ($sc%)\n$othersCount: [expr round($fpct)]%"
    lappend data $count
    lappend data [expr {$othersScore / double($othersCount)}]
    lappend xlabels [list $count $othersName]
  }

  # Plot fake bounds data so graph at least shows range 40-65:
  ::utils::graph::data tree$baseNumber bounds -points 0 -lines 0 -bars 0 -coords {1 41 1 64}

  # Replot the graph:
  ::utils::graph::data tree$baseNumber data -color red -points 0 -lines 0 -bars 1 \
      -barwidth 0.75 -outline black -coords $data
  ::utils::graph::configure tree$baseNumber -xlabels $xlabels -xmax [expr {$count + 0.5}] \
      -hline [list {gray80 1 each 5} {gray50 1 each 10} {black 2 at 50} \
      {black 1 at 55} [list red 2 at $mean]] \
      -brect [list [list 0.5 55 [expr {$count + 0.5}] 50 LightSkyBlue1]]

  ::utils::graph::redraw tree$baseNumber
  set moves ""
  catch {set moves [sc_game firstMoves -1]}
  if {[string length $moves] == 0} { set moves $::tr(StartPos) }
  set title "$moves ([::utils::thousands $totalGames] $::tr(games))"
  $w.c itemconfigure text -text $title
}

################################################################################
proc ::tree::configGraphMenus { lang baseNumber } {
  if {! [winfo exists .treeGraph$baseNumber]} { return }
  if {$lang == ""} { set lang $::language }
  set m .treeGraph$baseNumber.menu
  foreach idx {0} tag {File} {
    configMenuText $m $idx Graph$tag $lang
  }
  foreach idx {0 1 3} tag {Color Grey Close} {
    configMenuText $m.file $idx GraphFile$tag $lang
  }
}

# ################################################################################
proc ::tree::toggleRefresh { baseNumber } {
  global tree
  set b .treeWin$baseNumber.buttons.bStartStop
  # Only clear the pending end-of-line check when this is the base it belongs
  # to. Toggling refresh in another Tree window must not hide the training
  # base's feedback.
  if {$::tree::trainingReplyBase == $baseNumber} {
    set ::tree::trainingReplyBase 0
  }

  if {$tree(autorefresh$baseNumber)} {
    $b configure -image tb_search_off
    set tree(autorefresh$baseNumber) 0
  } else  {
    $b configure -image tb_search_on
    set tree(autorefresh$baseNumber) 1
    ::tree::refresh $baseNumber
  }
}
################################################################################
#
################################################################################
proc ::tree::setCacheSize { base size } {
  sc_tree cachesize $base $size
}
################################################################################
#
################################################################################


################################################################################
#
#                                 Mask namespace
#
#  All function calls with move in english
#  Images are 17x17
################################################################################
namespace eval ::tree::mask {

  # mask(fen) contains data for a position <fen> : ( moves, comment )
  # where moves is ( move nag color move_anno img1 img2 )
  array set mask {}
  set maskSerialized {}
  set maskFile ""
  set defaultColor white
  set emptyNag "  "
  set textComment ""
  set cacheFenIndex -1
  set dirty 0 ; # if Mask data has changed
  # Mask Search
  set searchMask_usenag 0
  set searchMask_usemarker0 0
  set searchMask_usemarker1 0
  set searchMask_usecolor 0
  set searchMask_usemovecomment 0
  set searchMask_useposcomment 0
  set displayMask_showNag 1
  set displayMask_showComment 1

  array set marker2image { Include tb_tick Exclude tb_cross MainLine tb_mainline Bookmark tb_bkm \
        White tb_white Black tb_black \
        NewLine tb_new ToBeVerified tb_rfilter ToTrain tb_msearch Dubious tb_help_small ToRemove tb_cut }
  set maxRecent 10
}
################################################################################
# safeReadMaskFile - safely read and validate a mask file
# Returns 1 on success, 0 on failure
# This proc validates the file format without using "source" to prevent
# arbitrary code execution from malicious .stm files
################################################################################
proc ::tree::mask::safeReadMaskFile {filename} {
  global ::tree::mask::maskSerialized

  # Read file contents
  if {[catch {
    set fd [::open $filename r]
    fconfigure $fd -encoding utf-8
    set content [read $fd]
    ::close $fd
  } err]} {
    return 0
  }

  # Trim whitespace
  set content [string trim $content]

  # Validate file format: must start with "set ::tree::mask::maskSerialized"
  set prefix "set ::tree::mask::maskSerialized "
  if {![string equal -length [string length $prefix] $content $prefix]} {
    return 0
  }

  # Extract everything after the prefix - this handles multi-line content
  set listData [string range $content [string length $prefix] end]
  set listData [string trim $listData]

  # Validate that the list data is well-formed by attempting to parse it
  # as a Tcl list. This ensures balanced braces and valid list structure.
  # Tcl's llength handles multi-line brace-delimited content correctly.
  if {[catch {llength $listData}]} {
    return 0
  }

  # The save function uses [list [array get ...]] which wraps data in braces,
  # so llength returns 1. We need to extract the inner data for validation.
  if {[catch {set innerData [lindex $listData 0]}]} {
    return 0
  }

  # Validate the inner data structure
  # Check a sample of entries for performance (first 100 pairs)
  if {[catch {
    set len [llength $innerData]
    # Must have even number of elements (key-value pairs)
    if {$len % 2 != 0} {
      error "Invalid mask data structure"
    }
    # Validate a sample of key-value pairs (up to 100)
    set maxCheck [expr {min($len, 200)}]
    for {set i 0} {$i < $maxCheck} {incr i 2} {
      set key [lindex $innerData $i]
      set value [lindex $innerData [expr {$i + 1}]]
      # Key should be a non-empty string (FEN position identifier)
      if {$key eq ""} {
        error "Empty key in mask data"
      }
      # Value should be a list with 2 elements (moves list, comment)
      if {[catch {llength $value} valLen] || $valLen != 2} {
        error "Invalid mask value structure for key: $key"
      }
    }
  } err]} {
    return 0
  }

  # All validations passed, set the data
  # Use innerData (without the extra outer braces from [list ...]) for compatibility
  # with the existing code that does: array set mask $maskSerialized
  set ::tree::mask::maskSerialized $innerData
  return 1
}

################################################################################
#
################################################################################
proc ::tree::mask::open { {filename ""} {mode ""} } {
  global ::tree::mask::maskSerialized ::tree::mask::mask ::tree::mask::recentMask

  if {$filename == ""} {
    set types {
      {{Tree Mask Files}       {.stm}        }
    }
    set filename [tk_getOpenFile -initialdir $::initialDir(stm) -filetypes $types -defaultextension ".stm"]
	 set ::initialDir(stm) [file dirname $filename]
  }

  if {$filename != ""} {
    ::tree::mask::askForSave
    array unset ::tree::mask::mask
    array set ::tree::mask::mask {}
    if {![::tree::mask::safeReadMaskFile $filename]} {
      set ::tree::mask::maskFile ""
      set ::tree::mask::dirty 0
      # An automatic open must not stop a tree window from opening.
      if {$mode ne "autoLoad"} {
        tk_messageBox -title "scidCommunity" -icon error -type ok \
            -message "Invalid or corrupted mask file: [file tail $filename]"
      }
      return 0
    }
    array set mask $maskSerialized
    set maskSerialized {}
    set ::tree::mask::maskFile $filename
    set ::tree::mask::dirty 0
    ::tree::refresh
    ::tree::mask::addRecent $filename
    return 1
  }
  return 0
}

################################################################################
# addRecent - remember a mask as the most recently used one.
# The list is saved in the options file; the first entry is also what the
# "Auto-load last mask" tree option opens.
################################################################################
proc ::tree::mask::addRecent {filename} {
  global ::tree::mask::recentMask

  # Move a mask that is already listed to the front, so that the first entry
  # is always the mask used last.
  set pos [lsearch -exact $recentMask $filename]
  if {$pos != -1} {
    set recentMask [lreplace $recentMask $pos $pos]
  }
  set recentMask [linsert $recentMask 0 $filename]
  if {[llength $recentMask] > $::tree::mask::maxRecent} {
    set recentMask [lreplace $recentMask $::tree::mask::maxRecent end]
  }

  # update recent masks menu entry
  foreach baseNumber [sc_base list] {
    set w .treeWin$baseNumber
    if {[winfo exists $w]} {
      $w.menu.mask.recent delete 0 end
      foreach f $recentMask {
        $w.menu.mask.recent add command -label $f -command [list ::tree::mask::open $f]
      }
    }
  }
}
################################################################################
#
################################################################################
proc ::tree::mask::askForSave {} {
  if {$::tree::mask::dirty} {
    set answer [tk_messageBox -title scidCommunity -icon warning -type yesno \
        -message "[ tr DoYouWantToSaveFirst ]\n$::tree::mask::maskFile ?"]
    if {$answer == "yes"} {
      ::tree::mask::save
    }
  }
}
################################################################################
#
################################################################################
proc ::tree::mask::new {} {

  set types {
    {{Tree Mask Files}       {.stm}        }
  }
  set filename [tk_getSaveFile -filetypes $types -defaultextension ".stm"]

  if {$filename != ""} {
    if {[file extension $filename] != ".stm" } {
      append filename ".stm"
    }
    ::tree::mask::askForSave
    set ::tree::mask::dirty 0
    set ::tree::mask::maskFile $filename
    array unset ::tree::mask::mask
    array set ::tree::mask::mask {}
    ::tree::refresh
  }
}
################################################################################
#
################################################################################
proc ::tree::mask::close {} {
  if { $::tree::mask::maskFile == "" } {
    return
  }
  ::tree::mask::askForSave
  set ::tree::mask::dirty 0
  array unset ::tree::mask::mask
  array set ::tree::mask::mask {}
  set ::tree::mask::maskFile ""
  ::tree::refresh
}
################################################################################
#
################################################################################
proc ::tree::mask::save {} {
  set f [ ::open $::tree::mask::maskFile w ]
  # safeReadMaskFile reads UTF-8, whatever the system encoding is.
  fconfigure $f -encoding utf-8
  puts $f "set ::tree::mask::maskSerialized [list [array get ::tree::mask::mask]]"
  ::close $f
  set ::tree::mask::dirty 0
}
################################################################################
#
################################################################################
proc ::tree::mask::contextMenu {win move x y xc yc} {
  update idletasks

  set mctxt $win.ctxtMenu
  if { [winfo exists $mctxt] } {
    destroy $mctxt
  }

  if {$move == "dummy"} {
    set state "disabled"
  } else  {
    set state "normal"
  }
  menu $mctxt
  $mctxt add command -label [tr AddToMask] -command "::tree::mask::addToMask $move" -state $state
  $mctxt add command -label [tr RemoveFromMask] -command "::tree::mask::removeFromMask $move" -state $state
  $mctxt add separator

  menu $mctxt.nag
  $mctxt add cascade -label [tr Nag] -menu $mctxt.nag -state $state

  # The six move marks are stored as their symbol, the others as the "$n" a
  # game gives.
  foreach nag [ list "!!" " !" "!?" "?!" " ?" "??" {$8} {$142} {$144} {$146} [::tr "None"]  ] {
    $mctxt.nag add command -label [::board::_nagDisplay $nag] \
        -command "::tree::mask::setNag [list $move $nag]" -state $state
  }

  foreach j { 0 1 } {
    menu $mctxt.image$j
    $mctxt add cascade -label "[tr Marker] [expr $j +1]" -menu $mctxt.image$j -state $state
    foreach e { Include Exclude MainLine Bookmark White Black NewLine ToBeVerified ToTrain Dubious ToRemove } {
      set i  $::tree::mask::marker2image($e)
      $mctxt.image$j add command -label [ tr $e ] -image $i -compound left -command "::tree::mask::setImage $move $i $j"
    }
    $mctxt.image$j add command -label [tr NoMarker] -command "::tree::mask::setImage $move {} $j"
  }
  menu $mctxt.color
  $mctxt add cascade -label [tr ColorMarker] -menu $mctxt.color  -state $state
  foreach c { "White" "Green" "Yellow" "Blue" "Red"} {
    $mctxt.color add command -label [ tr "${c}Mark" ] -background $c -command "::tree::mask::setColor $move $c"
  }

  $mctxt add separator
  $mctxt add command -label [ tr CommentMove] -command "::tree::mask::addComment $move" -state $state
  $mctxt add command -label [ tr CommentPosition] -command "::tree::mask::addComment"

  $mctxt add separator
  set lMatchMoves [sc_pos moves]
  if {[llength $lMatchMoves ] > 16} {
    # split the moves in several menus
    for {set idxMenu 0} { $idxMenu <= [expr int([llength $lMatchMoves ] / 16) ]} {incr idxMenu} {
      menu $mctxt.matchmoves$idxMenu
      $mctxt add cascade -label "[ tr AddThisMoveToMask ] ([expr $idxMenu + 1 ])" -menu $mctxt.matchmoves$idxMenu
      for {set i 0} {$i < 16} {incr i} {
        if {[expr $i + $idxMenu * 16 +1] > [llength $lMatchMoves ] } {
          break
        }
        set m [lindex $lMatchMoves [expr $i + $idxMenu * 16]]
        if {$m == "OK"} { set m "O-O" }
        if {$m == "OQ"} { set m "O-O-O" }
        $mctxt.matchmoves$idxMenu add command -label [::trans $m] -command "::tree::mask::addToMask $m"
      }
    }
  } else  {
    menu $mctxt.matchmoves
    $mctxt add cascade -label [ tr AddThisMoveToMask ] -menu $mctxt.matchmoves
    foreach m [sc_pos moves] {
      $mctxt.matchmoves add command -label [::trans $m] -command "::tree::mask::addToMask $m"
    }
  }

  $mctxt post [winfo pointerx .] [winfo pointery .]
}
################################################################################
# Index in <moves> of the entry for <move>, or -1. An entry is a move's name, or
# a list that starts with it, as the mask stores it. The whole name must match:
# "O-O" is not "O-O-O". A trailing "+" or "#" is ignored, since tree rows and
# game moves can write one mating move differently.
################################################################################
proc ::tree::mask::moveIndex { moves move } {
  set want [string trimright $move "+#"]
  set idx 0
  foreach entry $moves {
    if {[string trimright [lindex $entry 0] "+#"] eq $want} { return $idx }
    incr idx
  }
  return -1
}
################################################################################
#
################################################################################
proc ::tree::mask::addToMask { move {fen ""} } {
  global ::tree::mask::mask

  if {$fen == ""} { set fen $::tree::mask::cacheFenIndex }

  if {![info exists mask($fen)]} {
    set mask($fen) { {} {} }
  }
  set moves [ lindex $mask($fen) 0 ]
  if {[::tree::mask::moveIndex $moves $move] == -1} {
    set ::tree::mask::dirty 1
    lappend moves [list $move {} $::tree::mask::defaultColor {} {} {}]
    set newpos [lreplace $mask($fen) 0 0 $moves]
    set mask($fen) $newpos
    ::tree::refresh
  }
}
################################################################################
#
################################################################################
proc ::tree::mask::removeFromMask { move {fen ""} } {
  global ::tree::mask::mask

  if {$fen == ""} { set fen $::tree::mask::cacheFenIndex }

  if {![info exists mask($fen)]} {
    return
  }
  set ::tree::mask::dirty 1

  set moves [ lindex $mask($fen) 0 ]
  set idxm [::tree::mask::moveIndex $moves $move]
  if { $idxm != -1} {
    set moves [lreplace $moves $idxm $idxm]
    lset mask($fen) 0 $moves
    ::tree::refresh
  }

  # if the position has no move left and no comment, unset it
  if { [llength [lindex $mask($fen) 0] ] == 0 && [lindex $mask($fen) 1] == "" } {
    array unset mask $fen
  }
}
################################################################################
# returns 1 if the move is already in mask
################################################################################
proc ::tree::mask::moveExists { move {fen ""} } {
  global ::tree::mask::mask

  if {$fen == ""} { set fen $::tree::mask::cacheFenIndex }

  if {![info exists mask($fen)] || $move == "\[end\]" } {
    return 0
  }
  set moves [ lindex $mask($fen) 0 ]
  if {[::tree::mask::moveIndex $moves $move] == -1} {
    return 0
  }
  return 1
}
################################################################################
# return the list of moves with their data
################################################################################
proc ::tree::mask::getAllMoves {} {
  global ::tree::mask::mask
  if {![info exists mask($::tree::mask::cacheFenIndex)]} {
    return ""
  }
  set moves [ lindex $mask($::tree::mask::cacheFenIndex) 0 ]
  return $moves
}
################################################################################
#
################################################################################
proc ::tree::mask::getColor { move {fen ""}} {
  global ::tree::mask::mask

  if {$fen == ""} { set fen $::tree::mask::cacheFenIndex }

  if {![info exists mask($fen)]} {
    return $::tree::mask::defaultColor
  }

  set moves [ lindex $mask($fen) 0 ]
  set idxm [::tree::mask::moveIndex $moves $move]
  if { $idxm == -1} {
    return $::tree::mask::defaultColor
  }
  set col [ lindex $moves $idxm 2 ]

  return $col
}
################################################################################
#
################################################################################
################################################################################
# The background of a move's colour cell: none for the "white" every move gets
# by default, so the cell takes the tree's own background in any theme. The
# "White" colour marker (capital W, from the context menu) stays white.
################################################################################
proc ::tree::mask::shownColor { color } {
  if {$color eq $::tree::mask::defaultColor} { return "" }
  return $color
}
################################################################################
#
################################################################################
proc ::tree::mask::setColor { move color {fen ""}} {
  global ::tree::mask::mask

  if {$fen == ""} { set fen $::tree::mask::cacheFenIndex }

  if {![info exists mask($fen)]} {
    tk_messageBox -title "scidCommunity" -type ok -icon warning -message [ tr AddMoveToMaskFirst ]
    return
  }
  set ::tree::mask::dirty 1
  set moves [ lindex $mask($fen) 0 ]
  set idxm [::tree::mask::moveIndex $moves $move]
  if { $idxm == -1} {
    tk_messageBox -title "scidCommunity" -type ok -icon warning -message [ tr AddMoveToMaskFirst ]
    return
  }
  set newmove [lreplace [lindex $moves $idxm] 2 2 $color ]
  set moves [lreplace $moves $idxm $idxm $newmove ]
  set mask($fen) [ lreplace $mask($fen) 0 0 $moves ]
  ::tree::refresh
}
# A mask move keeps its NAGs in one string, separated by spaces, spelled as
# sc_base getGame or the context menu gave them ("!", "$144"). This returns
# them as a list.
proc ::tree::mask::nagTokens { nag } {
  return [regexp -all -inline {\S+} $nag]
}

# True for a NAG that judges the move rather than the position.
proc ::tree::mask::isMoveNag { token } {
  return [expr { [::nagCode $token] in {1 2 3 4 5 6 7 8 142 143 144 146} }]
}

# The symbols of a list of NAG tokens.
proc ::tree::mask::nagSymbols { tokens } {
  return [lmap token $tokens { ::board::_nagDisplay $token }]
}

# What a mask shows of a NAG string: the symbols that judge the move.
proc ::tree::mask::nagText { nag } {
  set tokens [lmap token [nagTokens $nag] {
    if { ![isMoveNag $token] } { continue }
    set token
  }]
  return [join [nagSymbols $tokens] ""]
}

# The first line of a move comment, behind the stored symbols that the NAG
# column leaves out. Display only.
proc ::tree::mask::commentLine { nag comment } {
  set line [lindex [split $comment "\n"] 0]
  set rest [lmap token [nagTokens $nag] {
    if { [isMoveNag $token] } { continue }
    set token
  }]
  if { ![llength $rest] } { return $line }
  return [string trim "[join [nagSymbols $rest]] $line"]
}

# The NAG column of a move, right aligned in <width> characters.
proc ::tree::mask::nagCell { move width } {
  return [format %${width}s [nagText [getNag $move]]]
}

# The move mark (!, ??, ...) among the NAGs, padded to the two characters
# training compares; emptyNag when there is none.
proc ::tree::mask::moveMark { nag } {
  foreach token [nagTokens $nag] {
    set code [::nagCode $token]
    if { $code ne "" && $code >= 1 && $code <= 6 } {
      return [format %2s [::board::_nagDisplay $token]]
    }
  }
  return $::tree::mask::emptyNag
}

# Adds the NAGs of a game move to the ones the mask move has. As Game::AddNag
# does, a move mark (! to ?!) replaces a move mark.
# Returns the new NAG string and the list of replaced NAGs.
proc ::tree::mask::mergeNags { old new } {
  set classOf { apply {{token} {
    set code [::nagCode $token]
    if { $code eq "" } { return $token }
    if { $code >= 1 && $code <= 6 } { return move }
    return $code
  }} }
  set merged [nagTokens $new]
  set classes [lmap token $merged { {*}$classOf $token }]
  set replaced {}
  foreach token [nagTokens $old] {
    set i [lsearch -exact $classes [{*}$classOf $token]]
    if { $i < 0 } {
      # A kept move mark stays in front, where the game would have it.
      set at [expr { [{*}$classOf $token] eq "move" ? 0 : [llength $merged] }]
      set merged [linsert $merged $at $token]
      set classes [linsert $classes $at [{*}$classOf $token]]
    } elseif { [::nagCode $token] ne [::nagCode [lindex $merged $i]] } {
      lappend replaced $token
    }
  }
  return [list [join $merged] $replaced]
}

################################################################################
# defaults to "  " (2 spaces)
################################################################################
proc ::tree::mask::getNag { move { fen "" }} {
  global ::tree::mask::mask ::tree::mask::emptyNag

  if {$fen == ""} { set fen $::tree::mask::cacheFenIndex }

  if {![info exists mask($fen)]} {
    return $emptyNag
  }
  set moves [ lindex $mask($fen) 0 ]
  set idxm [::tree::mask::moveIndex $moves $move]
  if { $idxm == -1} {
    return $emptyNag
  }
  set nag [ lindex $moves $idxm 1 ]
  if {$nag == ""} {
    set nag $emptyNag
  }
  if { [string length $nag] == 1} { set nag " $nag" }
  return $nag
}
################################################################################
#
################################################################################
proc ::tree::mask::setNag { move nag {fen ""} {refresh 1} } {
  global ::tree::mask::mask

  if { $nag == [::tr "None"] } {
    set nag ""
  }

  if {$fen == ""} { set fen $::tree::mask::cacheFenIndex }

  if {![info exists mask($fen)]} {
    tk_messageBox -title "scidCommunity" -type ok -icon warning -message [ tr AddMoveToMaskFirst ]
    return
  }
  set ::tree::mask::dirty 1
  set moves [ lindex $mask($fen) 0 ]
  set idxm [::tree::mask::moveIndex $moves $move]
  if { $idxm == -1} {
    tk_messageBox -title "scidCommunity" -type ok -icon warning -message [ tr AddMoveToMaskFirst ]
    return
  }
  set newmove [lreplace [lindex $moves $idxm] 1 1 $nag ]
  set moves [lreplace $moves $idxm $idxm $newmove ]
  set mask($fen) [ lreplace $mask($fen) 0 0 $moves ]
  if {$refresh} { ::tree::refresh }
}
################################################################################
#
################################################################################
proc ::tree::mask::getComment { move { fen "" } } {
  global ::tree::mask::mask

  if {$fen == ""} { set fen $::tree::mask::cacheFenIndex }

  if {![info exists mask($fen)] || $move == "" || $move == "\[end\]" } {
    return ""
  }

  set moves [ lindex $mask($fen) 0 ]
  set idxm [::tree::mask::moveIndex $moves $move]
  if { $idxm == -1} {
    return ""
  }
  set comment [ lindex $moves $idxm 3 ]
  if {$comment == ""} {
    set comment "  "
  }
  return $comment
}
################################################################################
#
################################################################################
proc ::tree::mask::setComment { move comment { fen "" } } {
  global ::tree::mask::mask

  if {$fen == ""} { set fen $::tree::mask::cacheFenIndex }

  set comment [string trim $comment]

  if {![info exists mask($fen)]} {
    tk_messageBox -title "scidCommunity" -type ok -icon warning -message [ tr AddMoveToMaskFirst ]
    return
  }
  set ::tree::mask::dirty 1
  set moves [ lindex $mask($fen) 0 ]
  set idxm [::tree::mask::moveIndex $moves $move]
  if { $idxm == -1} {
    tk_messageBox -title "scidCommunity" -type ok -icon warning -message [ tr AddMoveToMaskFirst ]
    return
  }
  set newmove [lreplace [lindex $moves $idxm] 3 3 $comment ]
  set moves [lreplace $moves $idxm $idxm $newmove ]
  set mask($fen) [ lreplace $mask($fen) 0 0 $moves ]
}
################################################################################
#
################################################################################
proc ::tree::mask::getPositionComment {{fen ""}} {
  global ::tree::mask::mask

  if {$fen == ""} { set fen $::tree::mask::cacheFenIndex }

  if { ! [ info exists mask($fen) ] } {
    return ""
  }

  set comment [ lindex $mask($fen) 1 ]
  set comment [ string trim $comment ]

  return $comment
}
################################################################################
#
################################################################################
proc ::tree::mask::setPositionComment { comment {fen ""} } {
  global ::tree::mask::mask

  if {$fen == ""} { set fen $::tree::mask::cacheFenIndex }
  set comment [ string trim $comment ]
  set ::tree::mask::dirty 1
  # add position automatically
  if {![info exists mask($fen)]} {
    set mask($fen) { {} {} }
  }

  set newpos [ lreplace $mask($fen) 1 1 $comment ]
  set mask($fen) $newpos
}
################################################################################
#
################################################################################
proc ::tree::mask::setImage { move img nmr } {
  global ::tree::mask::mask
  set fen $::tree::mask::cacheFenIndex
  if {![info exists mask($fen)]} {
    tk_messageBox -title "scidCommunity" -type ok -icon warning -message [ tr AddMoveToMaskFirst ]
    return
  }
  set ::tree::mask::dirty 1
  set moves [ lindex $mask($fen) 0 ]
  set idxm [::tree::mask::moveIndex $moves $move]
  if { $idxm == -1} {
    tk_messageBox -title "scidCommunity" -type ok -icon warning -message [ tr AddMoveToMaskFirst ]
    return
  }
  set loc [expr 4 + $nmr]
  set newmove [lreplace [lindex $moves $idxm] $loc $loc $img ]
  set moves [lreplace $moves $idxm $idxm $newmove ]
  set mask($fen) [ lreplace $mask($fen) 0 0 $moves ]

  ::tree::refresh
}
################################################################################
# nmr = 0 or 1 (two images per line)
################################################################################
proc ::tree::mask::getImage { move nmr } {
  global ::tree::mask::mask

  set fen $::tree::mask::cacheFenIndex
  if {![info exists mask($fen)]} {
    return tb_empty
  }
  set moves [ lindex $mask($fen) 0 ]
  set idxm [::tree::mask::moveIndex $moves $move]
  if { $idxm == -1} {
    return tb_empty
  }
  set loc [expr 4 + $nmr]
  set img [lindex $moves $idxm $loc]
  if {$img == ""} { set img tb_empty }
  if {[string match "::tree::mask::image*" $img]} {
    set type [string range $img 19 end]
    if {[info exists ::tree::mask::marker2image($type)]} {
        set img $::tree::mask::marker2image($type)
    } else {
        set img tb_empty
    }
  }
  return $img
}

################################################################################
# if move is null, this is a position comment
################################################################################
proc ::tree::mask::addComment { { move "" } } {

  # first check the move is present in Mask
  if { $move != "" } {
    if { ![::tree::mask::moveExists $move] } {
      tk_messageBox -title "scidCommunity" -type ok -icon warning -message [ tr AddMoveToMaskFirst ]
      return
    }
  }
  set w .treeMaskAddComment
  toplevel .treeMaskAddComment
  if {$move == ""} {
    set oldComment [::tree::mask::getPositionComment]
    ::setTitle $w [::tr CommentPosition]
  } else  {
    set oldComment [::tree::mask::getComment $move ]
    ::setTitle $w [::tr CommentMove]
  }
  set oldComment [ string trim $oldComment ]
  autoscrollText y $w.f $w.f.e Treeview
  $w.f.e configure -width 40 -height 5 -wrap word -state normal -setgrid 1
  $w.f.e insert end $oldComment
  ttk::button $w.ok -text OK -command "::tree::mask::updateComment $move ; destroy $w ; ::tree::refresh"
  pack  $w.f  -side top -expand 1 -fill both
  pack  $w.ok -side bottom -fill x
  focus $w.f.e
}
################################################################################
#
################################################################################
proc ::tree::mask::updateComment { { move "" } } {
  set e .treeMaskAddComment.f.e
  set newComment [$e get 1.0 end]
  set newComment [ string trim $newComment ]
  set ::tree::mask::dirty 1
  if {$move == ""} {
    ::tree::mask::setPositionComment $newComment
  } else  {
    ::tree::mask::setComment $move $newComment
  }
  ::tree::refresh
}
################################################################################
#
################################################################################
proc ::tree::mask::fillWithBase {} {
  if {$::tree::mask::maskFile == ""} {
    tk_messageBox -title "scidCommunity" -type ok -icon warning -message [ tr OpenAMaskFileFirst]
    return
  }

  set n [sc_base numGames $::curr_db]
  progressWindow "scidCommunity" "[tr TreeMaskFillWithBase]" $::tr(Stop)
  for {set gnum 1} { $gnum <= $n} {incr gnum} {
    if {[catch { updateProgressWindow $gnum $n }]} { break }
    ::tree::mask::fillWithGame $::curr_db $gnum 0
  }
  closeProgressWindow
  ::notify::PosChanged
}
################################################################################
#
################################################################################
proc ::tree::mask::fillWithGame { {base ""} {gnum ""} {refresh 1} } {
  if {$::tree::mask::maskFile == ""} {
    tk_messageBox -title "scidCommunity" -type ok -icon warning -message [ tr OpenAMaskFileFirst]
    return
  }

  if {$base == ""} {
    set base [sc_base current]
    set gnum [sc_game number]
  }

  set lastRAVd 0
  set lastRAVn 0
  set iFEN(0) 0
  set iFENvar(0) 0
  set game [sc_base getGame $base $gnum]
  set n [llength $game]
  for {set i 0} { $i < $n} {incr i} {
    # Quick assign
    foreach {RAVd RAVn FEN NAGs comment lastMoveSAN lastMoveUCI} [lindex $game $i] {}

    if { $RAVd > $lastRAVd || ($RAVd == $lastRAVd && $RAVn != $lastRAVn) } {
      # New variation
      set parent [expr { $RAVd - 1 }]
      set iFEN($RAVd) $iFENrav($parent)
    }

    set fromFEN [lindex [lindex $game $iFEN($RAVd)] 2]
    ::tree::mask::feedMask "$fromFEN" "$lastMoveSAN" "$NAGs" "$comment"

    set lastRAVd $RAVd
    set lastRAVn $RAVn
    set iFENrav($RAVd) $iFEN($RAVd)
    set iFEN($RAVd) $i
  }

  set ::tree::mask::dirty 1
  if {$refresh} { ::notify::PosChanged }
}
################################################################################
# Take current position information and fill the mask (move, nag, comments, etc)
################################################################################
proc ::tree::mask::feedMask { fen move nag comment } {
  global ::tree::mask::mask

  set fen [toShortFen $fen]

  if {$move == ""} {
    set move "null"
  }

  # add move if not in mask
  if { ![moveExists $move $fen]} {
    if {![info exists mask($fen)]} {
      set mask($fen) { {} {} }
    }
    set moves [ lindex $mask($fen) 0 ]
    if {[::tree::mask::moveIndex $moves $move] == -1} {
      lappend moves [list $move {} $::tree::mask::defaultColor {} {} {}]
      set newpos [lreplace $mask($fen) 0 0 $moves]
      set mask($fen) $newpos
    }
  }

  if {$move == "null"} {
    set comment "$comment [getPositionComment]"
    setPositionComment $comment $fen
    return
  }

  # NAG: the ones that judge the move go in the NAG field, the others in the
  # move comment, as symbols.
  if {$nag == 0} { set nag "" }
  set moveNags {}
  set otherNags {}
  foreach token [nagTokens $nag] {
    if {[isMoveNag $token]} {
      lappend moveNags $token
    } else {
      lappend otherNags $token
    }
  }
  # Not the ones the NAG field already holds: commentLine shows those.
  set stored [nagSymbols [nagTokens [getNag $move $fen]]]
  set otherNags [lmap token $otherNags {
    if {[::board::_nagDisplay $token] in $stored} { continue }
    set token
  }]
  if {[llength $otherNags]} {
    # A refill must not repeat them, also where an older version wrote them
    # as the "$n" the game gives.
    set have "\n[getComment $move $fen]\n"
    set body [string trim "[join [nagSymbols $otherNags]] $comment"]
    set old [string trim "$nag $comment"]
    set comment $body
    foreach text [list $body $old] {
      if {[string first "\n$text\n" $have] >= 0 ||
          [string first "(?!?) $text\n" $have] >= 0} {
        set comment ""
      }
    }
  }
  if {[llength $moveNags]} {
    lassign [mergeNags [getNag $move $fen] [join $moveNags]] merged replaced
    if {[llength $replaced]} {
      set comment "<[nagText $replaced]>(?!?) $comment"
    }
    setNag $move $merged $fen 0
  }

  # append comment
  set oldComment [getComment $move $fen]
  if { $oldComment != "" && $oldComment != $comment } {
    set comment "$oldComment\n$comment"
  }
  setComment $move $comment $fen
}
################################################################################
#  trim the fen to keep position data only
################################################################################
proc ::tree::mask::toShortFen {fen} {
  set ret [lreplace $fen end-1 end]
  return $ret
}
################################################################################
#
################################################################################
proc ::tree::mask::setCacheFenIndex {} {
  set ::tree::mask::cacheFenIndex [ toShortFen [sc_pos fen] ]
}
################################################################################
#
################################################################################
proc ::tree::mask::infoMask {} {
  global ::tree::mask::mask

  set npos [array size mask]
  # set nmoves 0
  set nmoves [lindex [ split [array statistics mask] "\n" ] end ]
  # foreach pos $mask {
  # incr nmoves [llength [lindex $pos 1]]
  # }
  tk_messageBox -title "Mask info" -type ok -icon info -message "Mask : $::tree::mask::maskFile\n[tr Positions] : $npos\n[tr Moves] : $nmoves"
}
################################################################################
# Dumps mask content in a tree view widget
# The current position is the reference base
################################################################################
proc ::tree::mask::displayMask {} {
  global ::tree::mask::mask

  set w .displaymask
  if { [winfo exists $w] } {
    focus $w
    return
  }
  toplevel $w
  wm title $w [::tr DisplayMask]
  setWinLocation $w
  setWinSize $w

  ttk::frame $w.f
  pack $w.f -fill both -expand 1

  ttk::frame $w.fcb
  pack $w.fcb -fill x
  ttk::button $w.fcb.bupdate -text [::tr "Update"] -command ::tree::mask::updateDisplayMask
  ttk::checkbutton $w.fcb.nag -text [::tr "Nag"] -variable ::tree::mask::displayMask_showNag -command ::tree::mask::updateDisplayMask
  ttk::checkbutton $w.fcb.comment -text [::tr "Comments"] -variable ::tree::mask::displayMask_showComment -command ::tree::mask::updateDisplayMask
  pack $w.fcb.bupdate $w.fcb.nag $w.fcb.comment -side right -padx 5 -pady "2 5"

  ttk::treeview $w.f.tree -yscrollcommand "$w.f.ybar set" -xscrollcommand "$w.f.xbar set" -show tree -selectmode browse
  # workaround for a bug in treeview (xscrollbar does not get view size)
  $w.f.tree column #0 -minwidth 1200
  ttk::scrollbar $w.f.xbar -command "$w.f.tree xview" -orient horizontal
  ttk::scrollbar $w.f.ybar -command "$w.f.tree yview"

  pack $w.f.xbar -side bottom -fill x
  pack $w.f.ybar -side right -fill y
  pack $w.f.tree -side left -expand 1 -fill both

  updateDisplayMask

  bind $w <Escape> { destroy  .displaymask }
  bind $w <Configure>  {
    recordWinSize .displaymask
  }

  $w.f.tree tag bind dblClickTree <Double-Button-1> {::tree::mask::maskTreeUnfold }
}
################################################################################
#
################################################################################
proc ::tree::mask::updateDisplayMask {} {
  global ::tree::mask::mask

  set tree  .displaymask.f.tree
  $tree delete [ $tree children {} ]
  set fen [toShortFen [sc_pos fen] ]
  # use clipbase to enter a dummy game
  set currentbase [sc_base current]
  sc_base switch $::clipbase_db
  sc_game push copyfast

  if {[catch {sc_game startBoard $fen} err]} {
    puts "sc_game startBoard $fen => $err"
  }
  if { [info exists mask($fen) ] } {
    set moves [lindex $mask($fen) 0]
    ::tree::mask::populateDisplayMask $moves {} $fen {} [lindex $mask($fen) 1]
  }
  sc_game pop
  sc_base switch $currentbase
}
################################################################################
# creates a new image whose name is name1_name2, and concatenates two images.
# parameters are the markers, not the images names
################################################################################
proc ::tree::mask::createImage {marker1 marker2} {

  if {[lsearch [image names] "$marker1$marker2" ] != -1} {
    return
  }
  set img1 $::tree::mask::marker2image($marker1)
  set img2 $::tree::mask::marker2image($marker2)
  set w1 [image width $img1]
  set w2 [image width $img2]
  set h1 [image height $img1]
  set h2 [image height $img2]
  set margin 2
  image create photo $marker1$marker2 -height $h1 -width [expr $w1 + $w2 + $margin]
  $marker1$marker2 copy $img1 -from 0 0 -to 0 0
  $marker1$marker2 copy $img2 -from 0 0 -to [expr $w1 +$margin] 0
}
################################################################################
#
################################################################################
proc  ::tree::mask::maskTreeUnfold {} {
  set t .displaymask.f.tree

  proc unfold {id} {
    set t .displaymask.f.tree
    foreach c [$t children $id] {
      $t item $c -open true
      unfold $c
    }
  }

  set id [$t selection]
  unfold $id
}
################################################################################
# returns the first line of multi-line string (separated with \n)
################################################################################
proc ::tree::mask::trimToFirstLine {s} {
  set s [ lindex [ split $s "\n" ] 0 ]
  return $s
}
################################################################################
#
################################################################################
proc ::tree::mask::populateDisplayMask { moves parent fen fenSeen posComment} {
  global ::tree::mask::mask

  set posComment [ trimToFirstLine $posComment ]

  if { $posComment != ""} {
    set posComment "\[$posComment\] "
  }

  set tree .displaymask.f.tree

  foreach m $moves {
    set move [lindex $m 0]
    if {$move == "null"} { continue }
    set img ""
    if {[lindex $m 4] != "" && [lindex $m 5] == ""} {
      set img [lindex $m 4]
    }
    if {[lindex $m 4] == "" && [lindex $m 5] != ""} {
      set img [lindex $m 5]
    }
    if {[lindex $m 4] != "" && [lindex $m 5] != ""} {
      set l [array get ::tree::mask::marker2image]
      set idx [ lsearch $l [lindex $m 4] ]
      set mark1 [lindex $l [expr $idx -1 ] ]
      set idx [ lsearch $l [lindex $m 5] ]
      set mark2 [lindex $l [expr $idx -1 ] ]
      createImage $mark1 $mark2
      set img $mark1$mark2
    }

    set nag ""
    if { $::tree::mask::displayMask_showNag } {
      set nag [::tree::mask::nagText [lindex $m 1]]
    }

    set move_comment [commentLine \
        [expr { $::tree::mask::displayMask_showNag ? [lindex $m 1] : "" }] \
        [expr { $::tree::mask::displayMask_showComment ? [lindex $m 3] : "" }]]
    if { $move_comment != "" } { set move_comment " $move_comment" }
    if { ! $::tree::mask::displayMask_showComment} {
      set posComment ""
    }
    set id [ $tree insert $parent end -text "$posComment[::trans $move][set nag]$move_comment" -image $img -tags dblClickTree ]
    if {[catch {sc_game startBoard $fen} err]} {
      puts "ERROR sc_game startBoard $fen => $err"
    }
    sc_move addSan $move

    set newfen [toShortFen [sc_pos fen] ]
    if {[lsearch $fenSeen $newfen] != -1} { return }
    if { [info exists mask($newfen) ] } {
      set newmoves [lindex $mask($newfen) 0]

      while { [llength $newmoves] == 1 } {
        lappend fenSeen $newfen
        sc_move addSan [ lindex $newmoves { 0 0 } ]
        set newfen [toShortFen [sc_pos fen] ]
        if {[lsearch $fenSeen $newfen] != -1} { return }
        lappend fenSeen $newfen
        set move_comment [commentLine \
            [expr { $::tree::mask::displayMask_showNag ? [lindex $newmoves 0 1] : "" }] \
            [expr { $::tree::mask::displayMask_showComment ? [lindex $newmoves 0 3] : "" }]]
        if { $move_comment != "" } { set move_comment " $move_comment" }

        if {[lindex $newmoves 1] != "" && $::tree::mask::displayMask_showComment } {
          set pos_comment " \[[lindex $newmoves 1]\]"
          set pos_comment [ trimToFirstLine $pos_comment ]
        } else  {
          set pos_comment ""
        }
        set nag ""
        if { $::tree::mask::displayMask_showNag } {
          set nag [::tree::mask::nagText [ lindex $newmoves { 0 1 }  ]]
        }
        $tree item $id -text "[ $tree item $id -text ] $pos_comment[::trans [ lindex $newmoves { 0 0 }  ] ][ set nag  ]$move_comment"
        if { ! [info exists mask($newfen) ] } {
          break
        }
        set newmoves [lindex $mask($newfen) 0]
      }

      if { [info exists mask($newfen) ] } {
        set newmoves [lindex $mask($newfen) 0]
        ::tree::mask::populateDisplayMask $newmoves $id $newfen $fenSeen [lindex $mask($newfen) 1]
      }
    }
  }

}
################################################################################
#
################################################################################
proc ::tree::mask::searchMask { baseNumber } {

  set w .searchmask
  if { [winfo exists $w] } {
    focus $w
    return
  }
  toplevel $w
  wm title $w [::tr SearchMask]
  ttk::frame $w.f1
  autoscrollText y $w.f2 $w.f2.text Treeview
  pack $w.f1 -side top -fill both -expand 1 -anchor e
  pack $w.f2 -side top -fill both -expand 1 -anchor e

  # NAG selection
  ttk::checkbutton $w.f1.nagl -text [tr Nag] -variable ::tree::mask::searchMask_usenag
  menu $w.f1.nagmenu
  ttk::menubutton $w.f1.nag -textvariable ::tree::mask::searchMask_nag -menu $w.f1.nagmenu -style pad0.TMenubutton
  set ::tree::mask::searchMask_nag  [::tr "None"]
  # The symbols the mask's menu stores, and "~", which older masks hold.
  foreach nag [ list "!!" " !" "!?" "?!" " ?" "??" {$8} {$142} {$144} {$146} " ~" [::tr "None"]  ] {
    set label [::board::_nagDisplay $nag]
    $w.f1.nagmenu add command -label $label \
        -command [list set ::tree::mask::searchMask_nag [string trim $label]]
  }
  grid $w.f1.nagl -column 0 -row 0 -sticky w -padx 10
  grid $w.f1.nag -column 0 -row 1 -sticky w -padx 10

  # Markers 1 & 2
  foreach j { 0 1 } {
    ttk::checkbutton $w.f1.ml$j -text "[tr Marker] [expr $j +1]" -variable ::tree::mask::searchMask_usemarker$j
    menu $w.f1.menum$j
    ttk::menubutton $w.f1.m$j -textvariable ::tree::mask::searchMask_trm$j -menu $w.f1.menum$j -style pad0.TMenubutton
    set ::tree::mask::searchMask_trm$j [tr "Include"]
    set ::tree::mask::searchMask_m$j $::tree::mask::marker2image(Include)
    foreach e { Include Exclude MainLine Bookmark White Black NewLine ToBeVerified ToTrain Dubious ToRemove } {
      set i $::tree::mask::marker2image($e)
      $w.f1.menum$j add command -label [ tr $e ] -image $i -compound left \
          -command "set ::tree::mask::searchMask_trm$j \"[tr $e ]\" ; set ::tree::mask::searchMask_m$j $i"
    }
      grid $w.f1.ml$j -column [expr 1 + $j] -row 0 -sticky w -padx [expr $j*10]
    grid $w.f1.m$j -column [expr 1 + $j] -row 1 -sticky w -padx [expr $j*10]
  }

  # Color
  ttk::checkbutton $w.f1.colorl -text [tr ColorMarker] -variable ::tree::mask::searchMask_usecolor
  menu $w.f1.colormenu
  ttk::menubutton $w.f1.color -textvariable ::tree::mask::searchMask_trcolor -menu $w.f1.colormenu  -style pad0.TMenubutton
  set ::tree::mask::searchMask_trcolor  [::tr "White"]
  set ::tree::mask::searchMask_color "White"
  foreach c { "White" "Green" "Yellow" "Blue" "Red"} {
    $w.f1.colormenu add command -label [ tr "${c}Mark" ] \
        -command "set ::tree::mask::searchMask_trcolor [ tr ${c}Mark ] ; set ::tree::mask::searchMask_color $c"
  }
  grid $w.f1.colorl -column 3 -row 0 -sticky w
  grid $w.f1.color -column 3 -row 1 -sticky w

  # Move annotation
  ttk::checkbutton $w.f1.movecommentl -text "Move comment" -variable ::tree::mask::searchMask_usemovecomment
  ttk::entry $w.f1.movecomment -textvariable ::tree::mask::searchMask_movecomment -width 12
  grid $w.f1.movecommentl -column 4 -row 0 -sticky w -padx 10
  grid $w.f1.movecomment -column 4 -row 1 -sticky w -padx 10

  # Position annotation
  ttk::checkbutton $w.f1.poscommentl -text "Position comment" -variable ::tree::mask::searchMask_useposcomment
  ttk::entry $w.f1.poscomment -textvariable ::tree::mask::searchMask_poscomment -width 12
  grid $w.f1.poscommentl -column 5 -row 0 -sticky w
  grid $w.f1.poscomment -column 5 -row 1 -sticky w

  ttk::button $w.f1.search -text [tr "Search"] -command " ::tree::mask::performSearch $baseNumber "
  grid $w.f1.search -column 5 -row 2 -sticky e -pady "2 5" -padx "0 5"

  # display search result
  $w.f2.text configure -height 40 -state normal

  setWinLocation $w
  setWinSize $w

  bind $w.f2.text <ButtonPress-1> " ::tree::mask::searchClick %x %y %W $baseNumber "
  bind $w <Escape> { destroy  .searchmask }
  bind $w <Configure> "recordWinSize $w"

}
################################################################################
#
################################################################################
proc  ::tree::mask::performSearch  { baseNumber } {
  global ::tree::mask::mask
  set t .searchmask.f2.text
  # contains the search result (FEN)
  set res {}

  set pos_count 0
  set move_count 0
  set pos_total 0
  set move_total 0

  $t delete 1.0 end

  # Display FEN + moves and comments. Clicking on a line starts filtering current base
  foreach fen [array names mask] {
    incr pos_total

    # Position comment
    set poscomment [ lindex $mask($fen) 1 ]
    if { $::tree::mask::searchMask_useposcomment  } {
      if { [string match -nocase "*$::tree::mask::searchMask_poscomment*"  $poscomment] } {
        lappend res "$fen $poscomment"
        incr pos_count
      } else  {
        continue
      }
    }

    set moves [ lindex $mask($fen) 0 ]
    foreach m $moves {
      incr move_total

      # NAG
      if { $::tree::mask::searchMask_usenag } {
        set nag $::tree::mask::searchMask_nag
        if { $nag == [::tr "None"] } {  set nag ""  }
        set have [lmap token [::tree::mask::nagTokens [lindex $m 1]] { ::board::_nagDisplay $token }]
        if { $nag eq "" ? [llength $have] : $nag ni $have } {
          continue
        }
      }

      # Markers 1 & 2
      if { $::tree::mask::searchMask_usemarker0 } {
        if { $::tree::mask::searchMask_m0 != [lindex $m 4] } {
          continue
        }
      }
      if { $::tree::mask::searchMask_usemarker1 } {
        if { $::tree::mask::searchMask_m1 != [lindex $m 5] } {
          continue
        }
      }

      # Color
      if { $::tree::mask::searchMask_usecolor } {
        if { [ string compare -nocase $::tree::mask::searchMask_color [lindex $m 2] ] != 0 } {
          continue
        }
      }

      # Move annotation
      set movecomment [lindex $m 3]
      if { $::tree::mask::searchMask_usemovecomment } {
        if {  ! [string match -nocase "*$::tree::mask::searchMask_movecomment*"  $movecomment]  } {
          continue
        }
      }

      lappend res "$fen [::trans [lindex $m 0]] $movecomment"
      incr move_count
    }
  }

  # output the result
  foreach l $res {
    $t insert end "$l\n"
  }
  wm title .searchmask "[::tr SearchMask] [::tr Positions] $pos_count / $pos_total - [::tr moves] $move_count / $move_total"
}
################################################################################
#
################################################################################
proc  ::tree::mask::searchClick {x y win baseNumber} {
  set idx [ $win index @$x,$y ]
  if { [ scan $idx "%d.%d" l c ] != 2 } {
    # should never happen
    return
  }
  set elt [$win get $l.0 $l.end]

  if {[llength $elt] < 4} {
    return
  }

  set fen [ lrange $elt 0 3 ]

  # load the position in a temporary game (in clipbase), update the Trees then switch to Tree's base
  sc_base switch $::clipbase_db
  sc_game push copyfast

  if {[catch {sc_game startBoard $fen} err]} {
    puts "sc_game startBoard $fen => $err"
  } else  {
    # TODO : call sc_search board maybe wiser ?
    ::tree::refresh
    # updateBoard -pgn
  }

  sc_game pop

  sc_base switch $baseNumber
  # ::file::SwitchToBase $baseNumber
  if {[sc_filter first != 0]} {
    ::game::Load [sc_filter first]
  } else  {
    updateBoard -pgn
  }

  # updateBoard -pgn

}
################################################################################
#
################################################################################
