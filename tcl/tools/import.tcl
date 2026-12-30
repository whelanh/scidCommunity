###
### import.tcl: part of Scid.
### Copyright (C) 2000  Shane Hudson.
###

### Import game window

proc importPgnGame {} {
  if {[winfo exists .importWin]} { return }
  set w .importWin
  win::createDialog $w
  wm title $w "scidCommunity: $::tr(ImportPGN)"
  wm minsize $w 50 5
  ttk::frame $w.b
  pack $w.b -side bottom -fill x
  set pane [::utils::pane::Create $w.pane edit err 580 300 0.8]
  pack $pane -side top -expand true -fill both
  set edit $w.pane.edit
  autoscrollText both $edit.f $edit.text Treeview
  $edit.text configure -height 12 -width 80 -wrap none -setgrid 1 -state normal
  # Override tab-binding for this widget:
  bind $edit.text <Key-Tab> "[bind all <Key-Tab>]; break"
  grid $edit.f -row 0 -column 0 -sticky nesw
  grid rowconfig $edit 0 -weight 1 -minsize 0
  grid columnconfig $edit 0 -weight 1 -minsize 0
  
  # Right-mouse button cut/copy/paste menu:
  menu $edit.text.rmenu -tearoff 0
  $edit.text.rmenu add command -label "Cut" -command "tk_textCut $edit.text"
  $edit.text.rmenu add command -label "Copy" -command "tk_textCopy $edit.text"
  $edit.text.rmenu add command -label "Paste" -command "tk_textPaste $edit.text"
  $edit.text.rmenu add command -label "Select all" -command "$edit.text tag add sel 1.0 end"
  bind $edit.text <ButtonPress-$::MB3> "tk_popup $edit.text.rmenu %X %Y"
  
  autoscrollText y $pane.err.f $pane.err.text Treeview
  $pane.err.text configure -height 4 -width 75 -wrap word -setgrid 1 -state normal
  $pane.err.text insert end $::tr(ImportHelp1)
  $pane.err.text insert end "\n"
  $pane.err.text insert end $::tr(ImportHelp2)
  $pane.err.text configure -state disabled
  pack $pane.err.f -side left -expand true -fill both

  ttk::button $w.b.paste -text "$::tr(PasteCurrentGame) (Alt-P)" -command {
    .importWin.pane.edit.text delete 1.0 end
    setLanguageTemp E
    .importWin.pane.edit.text insert end [sc_game pgn -width 70]
    setLanguageTemp $::language
    .importWin.pane.err.text configure -state normal
    .importWin.pane.err.text delete 1.0 end
    .importWin.pane.err.text configure -state disabled
  }
  ttk::button $w.b.clear -text "$::tr(Clear) (Alt-C)" -command {
    .importWin.pane.edit.text delete 1.0 end
    .importWin.pane.err.text configure -state normal
    .importWin.pane.err.text delete 1.0 end
    .importWin.pane.err.text configure -state disabled
  }
  ttk::button $w.b.ok -text "$::tr(Import) (Alt-I)" -command {
    lassign [importPgnText [.importWin.pane.edit.text get 1.0 end] \
      [sc_base current] 1 .importWin] n result
    if {$n == 0 && $result eq ""} { return }
    if {$result eq ""} {
      set result "[tr Imported] $n [tr [expr {$n == 1 ? "game" : "games"}]] [tr NoPgnErrorsWarnings]"
    }
    .importWin.pane.err.text configure -state normal
    .importWin.pane.err.text delete 1.0 end
    .importWin.pane.err.text insert end $result
    .importWin.pane.err.text configure -state disabled
  }
  ttk::button $w.b.cancel -textvar ::tr(Close) -command {
    destroy .importWin; focus .
  }
  pack $w.b.paste $w.b.clear -side left -padx 5 -pady "15 5"
  packdlgbuttons $w.b.cancel $w.b.ok
  # Paste the current selected text automatically:
  # if {[catch {$w.pane.edit.text insert end [selection get]}]} {
  # ?
  # }
  # Select all of the pasted text:
  $w.pane.edit.text tag add sel 1.0 end
  
  bind $w <F1> { helpWindow Import }
  bind $w <Alt-i> { .importWin.b.ok invoke }
  bind $w <Alt-p> { .importWin.b.paste invoke }
  bind $w <Alt-c> { .importWin.b.clear invoke }
  bind $w <Escape> { .importWin.b.cancel invoke }
  # bind $w.pane.edit.text <Any-KeyRelease> { .importWin.b.ok invoke }
  focus $w.pane.edit.text
}


# Read the games of the PGN <text> with the program's own parser. With <asCurrent>
# a single game becomes the current game, not saved; in every other case the
# games are added to the database <base>, after a question when there are more
# than one. Returns {count message}: the message is for the user to read, and
# count is 0 when nothing was changed (cancelled, if there is no message).
proc importPgnText {text base asCurrent {parent .}} {
  set text [string trimleft $text \ufeff]
  set prev [sc_base current]
  set tmp ""
  set fd [file tempfile fname scidCommunity.pgn]
  # The games are read into a temporary database first. Its files are deleted below.
  set tmpBase [file rootname $fname]
  try {
    fconfigure $fd -encoding utf-8 -translation lf
    puts -nonewline $fd $text
    close $fd
    set tmp [sc_base create SCID5 $tmpBase.si5]
    sc_base switch $prev
    # A shorter text is read before the window could be seen.
    if {[string length $text] > 3000000} {
      progressWindow "scidCommunity" "$::tr(ImportPGN)..." $::tr(Cancel)
    }
    lassign [sc_base import $tmp $fname] total warnings
    closeProgressWindow true
    # A last game without its result is complete all the same.
    regsub -all -line {^.*Unexpected end of input.*\n} $warnings "" warnings
    if {$warnings ne ""} {
      # Text around the games is read as a game that has nothing in it: no
      # moves, names, event, round, site, comments or start position. The
      # parser complains about it: without that, it is a game all the same.
      foreach {id line deleted} [sc_base gameslist $tmp 0 $total dbfilter N+] {
        set found [lmap i {3 5 8 9 10 18} { string trim [lindex $line $i] }]
        if {[lindex $line 2] == 0 && [lindex $line 12] == 0 && [join $found ""] eq ""
              && [string first "(game [lindex $line 0]," $warnings] >= 0} {
          sc_filter remove $tmp dbfilter [lindex $line 0]
        }
      }
    }
    set count [sc_filter count $tmp dbfilter]
    if {$count == 0} { return [list 0 [tr NoPgnGameFound]] }
    if {$warnings ne ""} { set warnings "[tr PgnErrorsWarnings]\n$warnings" }

    set adding [expr {$count > 1 || !$asCurrent}]
    if {$adding} {
      set name [::file::BaseName $base]
      if {[sc_base isReadOnly $base]} { return [list 0 "$name\n\n[tr ErrReadOnly]"] }
      if {$count > 1 && [tk_messageBox -parent $parent -type okcancel -icon question \
            -title "scidCommunity" -message [format [tr AddGamesConfirm] $count $name]] ne "ok"} {
        return {0 ""}
      }
      sc_base copygames $tmp dbfilter $base
    } elseif {$total > 1} {
      set gnum [lindex [sc_base gameslist $tmp 0 1 dbfilter N+] 1 0]
      set text [sc_game pgn -base $tmp -gameNumber $gnum -english 1]
    }
  } on error {msg} {
    if {$::errorCode == $::ERROR::UserCancel} { return {0 ""} }
    # Some games may have been added before the error.
    after idle [list ::notify::DatabaseModified $base]
    return [list 0 [importErrorText $msg]]
  } finally {
    closeProgressWindow true
    catch { close $fd }
    if {$tmp ne ""} { sc_base close $tmp }
    file delete $fname $tmpBase.si5 $tmpBase.sg5 $tmpBase.sn5
  }

  # Only now: a window refreshed earlier would list the temporary database.
  if {$adding} {
    ::notify::DatabaseModified $base
    return [list $count $warnings]
  }
  if {[::game::Clear] eq "cancel"} { return {0 ""} }
  sc_game import $text
  sc_move start
  flipBoardForPlayerNames
  ::notify::GameChanged
  return [list 1 $warnings]
}

# Paste the games on the clipboard: into the database of the game list <glist>,
# or else on the board.
proc importClipboardGame {{glist ""}} {
  set base [expr {$glist eq "" ? [sc_base current] : $::glistBase($glist)}]
  set first [expr {[sc_base numGames $base] + 1}]
  lassign [importPgnText [::utils::getClipboardText] $base [expr {$glist eq ""}]] count msg
  if {$count == 0} {
    if {$msg ne ""} {
      tk_messageBox -type ok -icon info -title "scidCommunity" -message $msg
    }
    return
  }
  # Show the new games in the list, unless its filter leaves them out.
  if {$glist ne "" && [sc_base gamelocation $base $::glistFilter($glist) \
        $::glistSortStr($glist) $first] ne "none"} {
    set ::glistMultiSel($glist) {}
    for {set i 0} {$i < $count} {incr i} {
      lappend ::glistMultiSel($glist) "[expr {$first + $i}]_0"
    }
    glist.findcurrentgame_ $glist $first
    glist.loadvalues_ $glist
  }
  ::pgn::showNotice [expr {$count == 1 ? [tr GamePasted] : [format [tr GamesPasted] $count]}]
  # The log window, because the warnings may be many.
  if {$msg ne ""} {
    importLogWindow .ipgnWin $::tr(ImportPGN)
    .ipgnWin.text configure -state normal
    .ipgnWin.text insert end $msg
    importLogDone .ipgnWin
  }
}

################################################################################
#
################################################################################
proc importMoveList {line} {
  sc_move start
  sc_move addSan $line
  updateBoard -pgn
}
################################################################################
#
################################################################################
proc importMoveListTrans {line} {
  set doImport 0
    if {[llength [sc_game firstMoves 1]] == 0} {
      set doImport 1
    } elseif {[tk_messageBox -message [::tr "OverwriteExistingMoves"] -type yesno -icon question ] == yes} {
      set doImport 1
    }
  if {$doImport} {
    set line [untrans $line]
    sc_move start
    sc_move addSan $line
    updateBoard -pgn
  }
}


# The log lines of an error: the message for ::errorCode, then the Tcl
# message unless it is blank (a refused sc_base open gives only spaces).
proc importErrorText {msg} {
  set msg [string trim $msg]
  return "[ERROR::getErrorMsg]\n[expr {$msg eq "" ? "" : "$msg\n"}]\n"
}

### The log window of a file import: a progress bar, Stop and Close, and the
### text widget $w.text. It stays busy until importLogDone.
proc importLogWindow {w title} {
  if {[winfo exists $w]} { destroy $w }
  win::createDialog $w
  wm title $w "scidCommunity: $title"

  ttk::frame $w.buttons
  canvas $w.progress -width 400 -height 20 -bg white -relief solid -border 1 -highlightthickness 0
  $w.progress create rectangle 0 0 0 0 -fill DodgerBlue3 -outline DodgerBlue3 -tags bar
  $w.progress create text 395 10 -anchor e -font font_Regular -tags time \
    -fill black -text "0:00 / 0:00"

  ttk::button $w.buttons.stop -textvar ::tr(Stop) -command { progressBarCancel}
  ttk::button $w.buttons.close -textvar ::tr(Close) -state disabled -command "
    focus .
    destroy $w
  "
  grid $w.progress $w.buttons.stop $w.buttons.close -in $w.buttons
  grid rowconfigure $w.buttons 0 -weight 1
  grid columnconfigure $w.buttons 0 -weight 1

  autoscrollText both $w.t $w.text TLabel
  $w.text configure -wrap none
  grid $w.t -pady {0 10} -sticky news
  grid $w.buttons -sticky news
  grid rowconfigure $w 0 -weight 1
  grid columnconfigure $w 0 -weight 1

  grab $w.buttons.stop
  # Closing the window while the work runs is Stop: destroying it would leave
  # the work writing to a window that is gone.
  wm protocol $w WM_DELETE_WINDOW [list importLogClose $w]

  busyCursor .
}

proc importLogClose {w} {
  if {[$w.buttons.close cget -state] eq "normal"} {
    $w.buttons.close invoke
  } else {
    progressBarCancel
  }
}

proc importLogDone {w} {
  unbusyCursor .
  $w.text configure -state disabled
  $w.buttons.close configure -state normal
  $w.buttons.stop configure -state disabled
  grab release $w.buttons.stop
}

### Import one file into <base>, writing the outcome to the log window <w>.
#   Returns {code clean}: code is 0 (done), 1 (error) or 3 (interrupted),
#   clean is false when there is something the user should read.
proc importFileToBase {w base fname} {
  $w.text insert end "$::tr(ImportingFrom) [file tail $fname]...\n"
  set ext [string tolower [file extension $fname]]
  $w.text configure -state disabled
  progressBarSet $w.progress 401 21
  set cb2 [expr {$ext in {.2cbh .cbh}}]
  if {$cb2} {
    # shortcut: no duplicate check for a ChessBase database (importGamesNoDup
    # reads PGN only), fine for importing into a new base; add it if asked.
    set err [catch {sc_base import $base $fname} result]
    if {$err == 0} {
      lassign $result nImported warnings
      set result [list $nImported 0 0 $warnings]
    }
  } else {
    set err [catch {sc_base import_nodup $base $fname} result]
  }
  $w.text configure -state normal
  # Stop comes back from sc_base as an error: it must end the whole run.
  if {$err == 1 && $::errorCode == $::ERROR::UserCancel} {
    $w.text insert end "INTERRUPTED\n\n"
    return {3 0}
  }
  if {$err == 1} {
    $w.text insert end [importErrorText $result]
    return {1 0}
  }
  lassign $result nImported nSkipped nUpdated warnings
  set str "[tr Imported] $nImported "
  if {$nImported == 1} { append str [tr game] } else { append str [tr games] }
  if {$nSkipped > 0} {
    append str ", [tr Skipped] $nSkipped "
    if {$nSkipped == 1} { append str [tr DuplicateGame] } else { append str [tr DuplicateGames] }
  }
  if {$nUpdated > 0} {
    append str ", [tr Updated] $nUpdated "
    if {$nUpdated == 1} { append str [tr game] } else { append str [tr games] }
  }
  if {$warnings == ""} {
    append str " [tr [expr {$cb2 ? "NoImportErrorsWarnings" : "NoPgnErrorsWarnings"}]]"
  } elseif {$cb2} {
    # A ChessBase report always comes, with its own section titles.
    append str ".\n$warnings"
  } else {
    append str ".\n[tr [expr {$cb2 ? "ImportErrorsWarnings" : "PgnErrorsWarnings"}]]\n$warnings"
  }
  $w.text insert end "$str\n\n"
  if {$err == 3} {
    $w.text insert end ".\nINTERRUPTED\n"
    return {3 0}
  }
  return [list 0 [expr {$warnings == ""}]]
}

### Import file of Pgn or ChessBase games:
proc importPgnFile {{base} {fnames ""}} {
  if {$fnames == ""} {
    set ftypes [list [list [tr PgnAndChessBase] {.pgn .PGN .2cbh .2CBH .cbh .CBH}]]
    lappend ftypes { "Portable Game Notation files" {".pgn" ".PGN"} }
    lappend ftypes [list [tr ChessBaseDatabases] {.2cbh .2CBH .cbh .CBH}]
    lappend ftypes { "Text files" {".txt" ".TXT"} }
    lappend ftypes { "All files" {"*"} }

    set fnames [tk_getOpenFile -multiple 1 -initialdir $::initialDir(pgn) -filetypes $ftypes -title "$::tr(ImportingIn) [file tail [sc_base filename $base] ]" ]
    if {$fnames == ""} { return }
    set ::initialDir(pgn) [file dirname [lindex $fnames 0]]
    set autoclose 0
  } else {
    set autoclose 1
  }
  
  set w .ipgnWin
  importLogWindow $w "$::tr(ImportingFiles) [file tail [sc_base filename $base] ]"
  foreach fname $fnames {
    lassign [importFileToBase $w $base $fname] err clean
    if {!$clean} { set autoclose 0 }
    if {$err == 3} { break }
  }
  importLogDone $w

  after idle "::notify::DatabaseModified $base"
  if { $autoclose } { destroy $w }
}

### Export the filter of an open database to a new ChessBase database.

### Write the filter of <base> into the new 2CBH database <fname>, writing
#   the outcome to the log window <w>. Returns {code clean} as
#   importFileToBase does.
proc exportBaseToFile {w base fname} {
  $w.text configure -state normal
  $w.text insert end "[tr ExportingTo] [file tail $fname]...\n"
  $w.text configure -state disabled
  progressBarSet $w.progress 401 21
  # sc_base export works on the current database.
  set prev [sc_base current]
  sc_base switch $base
  set err [catch {sc_base export filter 2CBH $fname} result]
  set code $::errorCode
  catch { sc_base switch $prev }
  $w.text configure -state normal
  # Stop has removed the partial database.
  if {$err && $code == $::ERROR::UserCancel} {
    $w.text insert end "INTERRUPTED\n\n"
    return {3 0}
  }
  if {$err} {
    $w.text insert end [importErrorText $result]
    return {1 0}
  }
  lassign $result nExported warnings losses
  set str "[tr Exported] $nExported [tr [expr {$nExported == 1 ? "game" : "games"}]]."
  set clean [expr {$warnings eq ""}]
  if {[dict get $losses tags] || [dict get $losses nags] || [dict get $losses colours]} {
    set clean 0
    append str "\n" [format [tr ExportLeftOut] [dict get $losses tags] \
      [dict get $losses nags] [dict get $losses colours]]
  }
  if {$warnings ne ""} {
    append str "\n[tr ImportErrorsWarnings]\n$warnings"
  }
  $w.text insert end "$str\n\n"
  return [list 0 $clean]
}

# The window choosing the ChessBase format, then the file.
proc exportChessBase {{base ""}} {
  if {$base eq ""} { set base [sc_base current] }
  set name [file tail [sc_base filename $base]]
  set count [sc_filter count $base dbfilter]
  if {$count == 0} {
    tk_messageBox -title "scidCommunity" -type ok -icon info \
      -message "$name [tr CopyErrNoGames]"
    return
  }
  set w .exportChessBaseWin
  if {[winfo exists $w]} { destroy $w }
  win::createDialog $w
  wm title $w "scidCommunity: [tr ExportToChessBase]"

  ttk::frame $w.f -padding 10
  pack $w.f -side top -fill both -expand 1
  ttk::label $w.f.what -text "$name: $count [tr [expr {$count == 1 ? "game" : "games"}]]"
  # Which ChessBase opens the result, before the user exports.
  ttk::label $w.f.note -text [tr ChessBaseExportNote] -wraplength 420
  grid $w.f.what -sticky w
  grid $w.f.note -sticky w -pady {8 0}

  ttk::frame $w.buttons
  pack $w.buttons -side bottom -fill x
  ttk::button $w.buttons.ok -text [tr Export] -default active \
    -command [list exportChessBaseStart $w $base]
  ttk::button $w.buttons.cancel -text [tr Cancel] -command [list destroy $w]
  packdlgbuttons $w.buttons.cancel $w.buttons.ok
  bind $w <Return> [list $w.buttons.ok invoke]
  bind $w <Escape> [list $w.buttons.cancel invoke]
  focus $w.buttons.ok
}

proc exportChessBaseStart {w base} {
  # No overwrite question: an existing database is refused, never replaced.
  set fname [tk_getSaveFile -parent $w -initialdir $::initialDir(base) \
    -initialfile [file rootname [file tail [sc_base filename $base]]] \
    -filetypes [list [list [tr ChessBaseDatabases] {.2cbh}]] \
    -defaultextension .2cbh -confirmoverwrite 0 -title [tr ExportToChessBase]]
  if {$fname eq ""} { return }
  destroy $w
  set log .ipgnWin
  importLogWindow $log [tr ExportToChessBase]
  exportBaseToFile $log $base $fname
  importLogDone $log
}

### Convert a folder of PGN and ChessBase files into Scid databases, or a
### folder of Scid databases into ChessBase databases.

# The files under <dir> with one of the extensions <exts>, each as {path
# relativeDir}. A .cbh beside a .2cbh of the same name is the same database
# in the older format: only the .2cbh is taken.
proc importFolderFiles {dir exts {rel ""}} {
  set found {}
  set files [glob -nocomplain -directory $dir -types f *]
  set lower [lmap f $files { string tolower $f }]
  foreach f $files {
    set ext [string tolower [file extension $f]]
    if {$ext ni $exts} { continue }
    if {$ext eq ".cbh" && "[string tolower [file rootname $f]].2cbh" in $lower} {
      continue
    }
    lappend found [list $f $rel]
  }
  foreach d [glob -nocomplain -directory $dir -types d *] {
    # A link to a parent folder would recurse for ever.
    if {[file type $d] eq "link"} { continue }
    lappend found {*}[importFolderFiles $d $exts [file join $rel [file tail $d]]]
  }
  return $found
}

# What to convert: a list of {sourceFile targetStem}, one database each.
# With <flatten> every database goes into <dest>, otherwise into the same
# subfolder as its source. A name already taken gets _2, _3...; names are
# compared ignoring case, as Windows and macOS do.
proc importFolderPlan {src dest flatten {exts {.pgn .2cbh .cbh}}} {
  set plan {}
  set taken [dict create]
  foreach item [lsort -index 0 [importFolderFiles $src $exts]] {
    lassign $item f rel
    if {$flatten} { set rel "" }
    set stem [file join $dest $rel [file rootname [file tail $f]]]
    set target $stem
    for {set n 2} {[dict exists $taken [string tolower $target]]} {incr n} {
      set target "${stem}_$n"
    }
    dict set taken [string tolower $target] 1
    lappend plan [list $f $target]
  }
  return $plan
}

# Delete <files>, reporting in the log window <w> what cannot be removed (a
# sync client or an antivirus may hold a file) so that the run goes on.
proc importRemoveFiles {w files} {
  foreach f $files {
    if {[catch {file delete -- $f} msg]} {
      $w.text configure -state normal
      $w.text insert end "[tr CannotRemoveFile] $msg\n\n"
    }
  }
}

# Export the SCID5 database <si5> to the new 2CBH database <out>, writing to
# the log window <w>. Returns the code of exportBaseToFile.
proc importFolderExportOne {w si5 out} {
  $w.text configure -state normal
  # shortcut: sc_base open has no read-only mode from Tcl; the export writes
  # nothing to the database, add the mode if a user's .si5 ever changes.
  if {[catch {
    file mkdir [file dirname $out]
    set base [sc_base open SCID5 $si5]
  } msg]} {
    # FileInUse when the database is open: close it and convert again.
    $w.text insert end "$si5\n[importErrorText $msg]"
    return 1
  }
  set err [lindex [exportBaseToFile $w $base $out] 0]
  sc_base close $base
  return $err
}

# Create one database for each planned file: SCID5 from PGN and ChessBase
# files, or with <export> 2CBH from SCID5 databases. A database that is
# already there is left alone, so converting again after Stop resumes the
# work.
proc importFolderRun {src dest flatten {export 0}} {
  set plan [importFolderPlan $src $dest $flatten \
    [expr {$export ? {.si5} : {.pgn .2cbh .cbh}}]]
  set prev [sc_base current]
  set w .ipgnWin
  importLogWindow $w [tr ImportExportFolderTitle]
  set created 0
  set skipped 0
  set failed 0
  foreach item $plan {
    lassign $item f target
    if {$export} {
      set out "$target.2cbh"
      if {[file exists $out]} {
        incr skipped
        $w.text configure -state normal
        $w.text insert end "[file tail $out]: [tr AlreadyExistsSkipped]\n\n"
        continue
      }
      set ::progressCanvas(cancel) 0
      # A failed or stopped export has removed what it wrote.
      set err [importFolderExportOne $w $f $out]
      if {$err == 0} { incr created } elseif {$err == 1} { incr failed }
      update
      if {$err == 3 || $::progressCanvas(cancel)} { break }
      continue
    }
    # The extension is explicit: sc_base would take the ".v2" of a name
    # like "games.v2" as the index file's own extension.
    set si5 "$target.si5"
    if {[file exists $si5]} {
      incr skipped
      $w.text configure -state normal
      $w.text insert end "[file tail $si5]: [tr AlreadyExistsSkipped]\n\n"
      continue
    }
    $w.text configure -state normal
    # What a failed creation or import may remove: only what this run makes.
    set new {}
    foreach part [list $si5 "$target.sg5" "$target.sn5"] {
      if {![file exists $part]} { lappend new $part }
    }
    if {[catch {
      file mkdir [file dirname $target]
      set base [sc_base create SCID5 $si5]
    } msg]} {
      # Refused because the database is there or in use: nothing was made,
      # and a file that appeared meanwhile belongs to someone else.
      set code $::errorCode
      incr failed
      $w.text insert end "$si5\n[importErrorText $msg]"
      if {$code ni [list $::ERROR::Exists $::ERROR::FileInUse]} {
        importRemoveFiles $w $new
      }
      continue
    }
    set ::progressCanvas(cancel) 0
    lassign [importFileToBase $w $base $f] err
    sc_base close $base
    if {$err == 0} {
      incr created
    } else {
      # Do not keep a partial database: the next run would skip it.
      importRemoveFiles $w $new
      if {$err == 1} { incr failed }
    }
    # A small file may import without a progress report, so handle a click
    # on Stop here, before the next file resets the cancel flag.
    update
    if {$err == 3 || $::progressCanvas(cancel)} { break }
  }
  if {[catch { sc_base switch $prev }]} {
    catch { sc_base switch [sc_info clipbase] }
  }
  $w.text configure -state normal
  $w.text insert end "[format [tr ConvertFolderDone] $created $skipped $failed]\n"
  $w.text see end
  importLogDone $w
}

# The window asking what to convert, where to and how.
proc importFolder {} {
  set w .convertFolderWin
  if {[winfo exists $w]} { raise $w; return }
  win::createDialog $w
  wm title $w "scidCommunity: [tr ImportExportFolderTitle]"
  if {![info exists ::importFolderOpt(src)]} {
    array set ::importFolderOpt [list src "" dest "" flatten 0]
  }
  if {![info exists ::importFolderOpt(export)]} { set ::importFolderOpt(export) 0 }

  ttk::frame $w.f -padding 10
  pack $w.f -side top -fill both -expand 1
  set row 0
  # shortcut: export writes 2CBH only; a CBH choice comes with its writer.
  foreach {value label} {0 FolderImport 1 FolderExport} {
    ttk::radiobutton $w.f.d$value -text [tr $label] \
      -variable ::importFolderOpt(export) -value $value \
      -command [list importFolderNote $w]
    grid $w.f.d$value -row $row -columnspan 3 -sticky w -pady {0 4}
    incr row
  }
  foreach {key label initial} {src SourceFolder pgn dest DestinationFolder base} {
    ttk::label $w.f.l$key -text [tr $label]
    ttk::entry $w.f.e$key -textvariable ::importFolderOpt($key) -width 50
    ttk::button $w.f.b$key -text [tr Browse] \
      -command [list importFolderBrowse $w $key $initial]
    grid $w.f.l$key $w.f.e$key $w.f.b$key -row $row -sticky ew -pady 3 -padx 3
    incr row
  }
  foreach {value label} {0 KeepFolderStructure 1 AllInOneFolder} {
    ttk::radiobutton $w.f.r$value -text [tr $label] \
      -variable ::importFolderOpt(flatten) -value $value
    ttk::label $w.f.h$value -text [tr ${label}Help] -wraplength 450
    grid $w.f.r$value -row $row -columnspan 3 -sticky w -pady {8 0}
    grid $w.f.h$value -row [incr row] -columnspan 3 -sticky w -padx {24 0}
    incr row
  }
  ttk::label $w.f.note -wraplength 480
  importFolderNote $w
  grid $w.f.note -row $row -columnspan 3 -sticky w -pady {12 0}
  grid columnconfigure $w.f 1 -weight 1

  ttk::frame $w.buttons
  pack $w.buttons -side bottom -fill x
  ttk::button $w.buttons.ok -text [tr Convert] -default active \
    -command [list importFolderStart $w]
  ttk::button $w.buttons.cancel -text [tr Cancel] -command [list destroy $w]
  packdlgbuttons $w.buttons.cancel $w.buttons.ok
  bind $w <Return> [list $w.buttons.ok invoke]
  bind $w <Escape> [list $w.buttons.cancel invoke]
  focus $w.f.esrc
}

proc importFolderNote {w} {
  $w.f.note configure -text \
    [tr [expr {$::importFolderOpt(export) ? "ExportFolderNote" : "ConvertFolderNote"}]]
}

proc importFolderBrowse {w key initial} {
  set start $::importFolderOpt($key)
  if {$start eq ""} { set start $::initialDir($initial) }
  set dir [tk_chooseDirectory -parent $w -initialdir $start -mustexist 1]
  if {$dir ne ""} { set ::importFolderOpt($key) $dir }
}

proc importFolderStart {w} {
  set src $::importFolderOpt(src)
  set dest $::importFolderOpt(dest)
  # "file isdirectory" is false for an empty name.
  if {![file isdirectory $src] || ![file isdirectory $dest]} {
    tk_messageBox -parent $w -icon warning -type ok \
      -title [tr ImportExportFolderTitle] -message [tr ChooseBothFolders]
    return
  }
  destroy $w
  importFolderRun $src $dest $::importFolderOpt(flatten) $::importFolderOpt(export)
}

### Import a PGN file into a chosen database, skipping duplicate games.
#
#   Prompts the user to pick a destination database (the clipbase or any
#   open, writable database) and imports the PGN file into it. Games that
#   match a game already present (or an earlier game in the same batch) are
#   skipped, or upgrade that game when they are longer; sc_base_import_nodup
#   in src/sc_base.cpp gives the matching rules. If the only matching game is
#   marked for deletion, it is restored instead of importing a duplicate. If
#   the same online game (chess.com Link or Lichess Site URL) is present with
#   a different move list or Result, that game is updated instead of adding
#   a second copy.
#
#   Reports the outcome itself (success summary, import error, or the
#   "no writable database" message) and returns 1 on success, 0 otherwise
#   (cancelled, no writable database, or import failure). It never raises.
#
#   If <strip> is non-empty ("comments", "commentsnonag", "variations" or
#   "all"), the newly imported and updated games have that content stripped as
#   part of the import, using the same routine as the Game List batch strip
#   feature.

# importStripGames:
#   Build the "game_0" list to pass to ::game::StripSelected: appended games
#   plus games that an import updated in place, without duplicates.
proc importStripGames {numBefore numAfter updatedGames} {
  set seen [dict create]
  set games {}
  for {set g [expr {$numBefore + 1}]} {$g <= $numAfter} {incr g} {
    set item "${g}_0"
    if {![dict exists $seen $item]} {
      dict set seen $item 1
      lappend games $item
    }
  }
  foreach g $updatedGames {
    set item "${g}_0"
    if {![dict exists $seen $item]} {
      dict set seen $item 1
      lappend games $item
    }
  }
  return $games
}
proc importPgnNoDup {pgnfile title {strip ""}} {
  set bases {}
  foreach i [sc_base list] {
    if {[sc_base isReadOnly $i]} { continue }
    if {$i == $::clipbase_db} {
      lappend bases [list $i [tr Clipbase]]
    } else {
      lappend bases [list $i "Base $i: [::file::BaseName $i]"]
    }
  }
  if {[llength $bases] == 0} {
    tk_messageBox -icon error -type ok -title $title \
      -message [tr NoWritableDatabases]
    return 0
  }

  set w .importBaseDialog
  if {[winfo exists $w]} { destroy $w }
  toplevel $w
  wm title $w $title
  wm resizable $w 0 0
  setWinLocation $w

  # Default to the current database if it is writable, else the first one.
  set ::importBaseChoice [lindex [lindex $bases 0] 0]
  if {$::curr_db != $::clipbase_db && ![sc_base isReadOnly $::curr_db]} {
    set ::importBaseChoice $::curr_db
  }

  ttk::frame $w.content -padding {10 10}
  ttk::label $w.content.lbl -text [tr ImportInto] -anchor w
  pack $w.content.lbl -side top -anchor w -pady {0 6}
  foreach b $bases {
    lassign $b baseId label
    ttk::radiobutton $w.content.rb$baseId -text $label \
      -variable ::importBaseChoice -value $baseId
    pack $w.content.rb$baseId -side top -anchor w
  }
  pack $w.content -side top -fill both -expand 1

  ttk::frame $w.buttons -padding {10 10}
  ttk::button $w.buttons.ok -text [tr Import] -command "set ::importBaseResult 1; destroy $w"
  ttk::button $w.buttons.cancel -text [tr Cancel] -command "set ::importBaseResult 0; destroy $w"
  pack $w.buttons.ok $w.buttons.cancel -side left -padx 5
  pack $w.buttons -side top -fill x

  set ::importBaseResult 0
  bind $w <Return> "$w.buttons.ok invoke"
  bind $w <Escape> "$w.buttons.cancel invoke"
  grab $w
  tkwait window $w

  if {!$::importBaseResult} { return 0 }
  set base $::importBaseChoice

  # Newly imported games are appended at the end of the database, so the games
  # to strip (if requested) are exactly the contiguous range of game numbers
  # between the count before and after the import.
  set numBefore 0
  if {$strip ne ""} {
    set numBefore [sc_base numGames $base]
  }

  progressWindow "scidCommunity" "$::tr(ImportingIn) [::file::BaseName $base]..." $::tr(Cancel)
  set err [catch {sc_base import_nodup $base $pgnfile} result]
  closeProgressWindow true
  if {$err} {
    # Games added before the error or the cancellation stay in the database.
    after idle "::notify::DatabaseModified $base"
    ERROR::MessageBox
    return 0
  }

  set nImported [lindex $result 0]
  set nSkipped  [lindex $result 1]
  set nUpdated  [lindex $result 2]
  set warnings  [lindex $result 3]
  set updatedGames [lindex $result 4]

  if {$strip ne "" && ($nImported > 0 || $nUpdated > 0)} {
    set numAfter [sc_base numGames $base]
    set games [importStripGames $numBefore $numAfter $updatedGames]
    ::game::StripSelected $base $games $strip 0
  }

  after idle "::notify::DatabaseModified $base"

  set msg "[tr Imported] $nImported "
  if {$nImported == 1} { append msg [tr game] } else { append msg [tr games] }
  append msg " [tr Into] [::file::BaseName $base]."
  if {$nSkipped > 0} {
    if {$nSkipped == 1} {
      append msg "\n\n[tr Skipped] $nSkipped [tr DuplicateGame]."
    } else {
      append msg "\n\n[tr Skipped] $nSkipped [tr DuplicateGames]."
    }
  }
  if {$nUpdated > 0} {
    append msg "\n\n[tr Updated] $nUpdated [tr games]."
  }
  if {$warnings ne ""} {
    append msg "\n\n[tr PgnErrorsWarnings]\n$warnings"
  }
  tk_messageBox -icon info -type ok -title $title -message $msg
  return 1
}

###
### End of file: import.tcl
###

