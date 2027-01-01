#
# Copyright (C) 2019 Uwe Klimmek, Fulvio Benini
#
# This file is part of Scid (Shane's Chess Information Database).
# Scid is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation.

### Preference setup window

namespace eval ::preferences {}

# ::preferences::Style
#   The highlight-last-move sample label's font, written once per theme: on
#   load and again on a theme change, guarded on the theme already written so a
#   window open never reconfigures it. Configuring a style while windows are on
#   screen makes ttk invalidate every widget and repaint the app.
proc ::preferences::Style {} {
  set theme ""
  catch { set theme [ttk::style theme use] }
  if {[info exists ::preferences::styled_] && $::preferences::styled_ eq $theme} {
    return
  }
  catch {font create ::preferences::hlFont -size 14 -weight bold}
  catch {ttk::style configure HighlightLastMove.TLabel -font ::preferences::hlFont}
  set ::preferences::styled_ $theme
}
catch { ::preferences::Style }

# Fixed font for the numbers combobox popdown in ::preferences::internationalization.
# The popdown is a Listbox, or a Menu on macOS with Tk 9.
# Priority 100 (above the default "interactive") keeps these specific rules from
# being overridden by the broad *Menu*Font rule that configure_menus re-adds when
# the theme changes.
option add *preferences*n.number*Listbox.font font_Fixed 100
option add *preferences*n.number*Menu.font font_Fixed 100

### Switch to a new selected preferences dialog from the list
proc ::preferences::replaceConfig { nr w } {
  if {$nr eq ""} { return }
  if {[info exists ::preferences::aktConfig]} {
    grid forget $::preferences::aktConfig
  }
  set page $w.f.$nr
  # A page's widgets are built the first time it is shown: building every page
  # when the window opens made opening it take noticeably longer.
  ::preferences::buildPage $page
  set ::preferences::aktConfig $page
  grid $page -row 0 -column 1 -sticky news -pady "5 0" -padx "5 0"
  $w xview moveto 0
  $w yview moveto 0
}

# ::preferences::buildPage page
#   Builds the widgets of page frame `page` with the builder ::preferences::Open
#   recorded for it, once. The global namespace is the builders' own: they are
#   entered here from the list's selection binding.
proc ::preferences::buildPage { page } {
  if {[info exists ::preferences::pageBuilt($page)]} { return }
  if {![info exists ::preferences::pageInit($page)]} { return }
  set ::preferences::pageBuilt($page) 1
  uplevel #0 [concat $::preferences::pageInit($page) [list $page]]
}

proc ::preferences::moves { t } {
    global autoplayDelay tempdelay

    catch { ::preferences::Style }

    set tempdelay [expr {int($autoplayDelay / 1000.0)}]
    ttk::frame $t.ani
    ttk::label $t.ani.al -text [tr OptionsMovesAnimate]
    ttk::label $t.ani.ms -text "ms"
    ttk::combobox $t.ani.animate -width 4 -textvar animateDelay -values {0 100 150 200 250 300 400 500 600 800 1000}
    pack $t.ani.al $t.ani.animate $t.ani.ms -side left -anchor w -padx "0 5"
    ttk::checkbutton $t.omc -variable  moveEntry(Coord) -text [tr OptionsMovesCoord]
    ttk::checkbutton $t.omk -variable  moveEntry(AutoExpand) -text [tr OptionsMovesKey]
    ttk::checkbutton $t.oms -variable  suggestMoves -text [tr OptionsMovesSuggest]
    ttk::checkbutton $t.osv -variable  showVarPopup -text [tr OptionsShowVarPopup]
    ttk::frame $t.rep
    ttk::label $t.rep.l -text "[tr OptionsRepetitionAlert]:"
    ttk::frame $t.rep.choices
    ttk::radiobutton $t.rep.choices.off -variable ::pgn::repetitionAlert -value off \
        -text [tr OptionsRepetitionOff] \
        -command {::pgn::hideRepetitionNotice; updateStatusBar}
    ttk::radiobutton $t.rep.choices.banner -variable ::pgn::repetitionAlert -value banner \
        -text [tr OptionsRepetitionBanner] \
        -command {::pgn::hideRepetitionNotice; updateStatusBar}
    ttk::radiobutton $t.rep.choices.dialog -variable ::pgn::repetitionAlert -value dialog \
        -text [tr OptionsRepetitionDialog] \
        -command {::pgn::hideRepetitionNotice; updateStatusBar}
    ttk::checkbutton $t.osp -variable ::pgn::moveNumberSpaces -text [tr OptionsMovesSpace]
    ttk::checkbutton $t.emn -variable ::enginewin_moveNumbers -text [tr OptionsMovesEngineMoveNumbers]
    ttk::checkbutton $t.lichess -variable ::lichessFormat -text [tr OptionsMovesLichess]
    ttk::checkbutton $t.god -variable glossOfDanger -text [tr OptionsMovesGlossOfDanger] -command updateBoard

    ttk::frame $t.tree
    ttk::label $t.tree.label -text "[tr OptionsMovesTreeDepth]:"
    ttk::spinbox $t.tree.depth -width 4 -textvariable tree(moveDepth) -from 1 -to 4 -increment 1 \
        -validate key -validatecommand { return [string is digit %S] }
    pack $t.tree.label $t.tree.depth -side left -padx "0 5" -anchor w

    ttk::frame $t.pvlen
    ttk::label $t.pvlen.label -text "[tr OptionsMovesEnginePvLength]:"
    ttk::spinbox $t.pvlen.sp -width 4 -textvariable ::enginePvDisplayLength -from 1 -to 50 -increment 1 \
        -validate all -validatecommand { regexp {^(?:[1-9]|[1-4][0-9]|50)$} %P }
    ttk::label $t.pvlen.moves -text [tr moves]
    ttk::checkbutton $t.hist -variable ::enginewin_history \
        -text [tr OptionsMovesEngineHistory] \
        -command {catch {::enginewin::historyChanged}}
    pack $t.pvlen.label $t.pvlen.sp $t.pvlen.moves -side left -padx "0 5" -anchor w

    ttk::frame $t.auto
    ttk::label $t.auto.label -text "[tr OptionsMovesDelay]\n$::tr(AnnotateTime:)"
    ttk::spinbox $t.auto.spDelay -width 4 -textvariable tempdelay -from 1 -to 999 -increment 1 \
        -validate all -validatecommand { ::preferences::validateautoplay }

    ttk::frame $t.high -borderwidth 1 -relief groove
    ttk::label $t.high.lbl -text [tr OptionsMovesHighlightLastMove] -style HighlightLastMove.TLabel
    ttk::checkbutton $t.high.hlm -variable ::highlightLastMove -text [tr OptionsMovesHighlightLastMoveDisplay] -command "updateBoard"
    ttk::checkbutton $t.high.arrow -variable ::arrowLastMove -text [tr OptionsMovesHighlightLastMoveArrow] -command "updateBoard"
    ttk::frame $t.high.widthrow
    ttk::label $t.high.widthrow.tl -text [tr OptionsMovesHighlightLastMoveWidth]
    ttk::spinbox $t.high.widthrow.thick -width 2 -textvariable ::highlightLastMoveWidth -from 1 -to 5 -increment 1 \
        -validate key -validatecommand { return [string is digit %S] } -command "updateBoard"
    ttk::button $t.high.widthrow.color -text $::tr(ColorMarker) -command chooseHighlightColor
    ttk::checkbutton $t.marksn -variable ::highlightLastMoveNag -text [tr OptionsMovesHighlightLastMoveNag] -command "updateBoard"
    ttk::checkbutton $t.markev -variable ::highlightLastMoveEval -text [tr OptionsMovesHighlightLastMoveEval] -command "updateBoard"
    ttk::frame $t.vararrows
    ttk::checkbutton $t.vararrows.sva -variable showVarArrows -text [tr OptionsMovesShowVarArrows] -command updateBoard
    ttk::checkbutton $t.vararrows.eva -variable showEngineVariationArrows -text [tr OptionsMovesShowEngineVariationArrows] -command updateBoard
    pack $t.ani.al $t.ani.animate $t.ani.ms -side left -anchor w -padx "0 5"
    pack $t.rep.l -side top -anchor w
    pack $t.rep.choices.off $t.rep.choices.banner $t.rep.choices.dialog \
        -side left -anchor w -padx "0 10"
    pack $t.rep.choices -side top -anchor w -padx "15 0"
    pack $t.ani $t.omc $t.omk $t.oms $t.osv $t.rep $t.osp $t.emn $t.auto $t.lichess $t.god $t.tree -side top -anchor w
    pack $t.auto.label $t.auto.spDelay -side left -padx "0 10" -anchor w
    pack $t.high -side top -anchor w -fill x -pady "5 0"
    pack $t.high.lbl -side top -anchor w
    pack $t.high.hlm -side top -anchor w
    pack $t.high.arrow -side top -anchor w
    pack $t.high.widthrow -side top -anchor w
    pack $t.high.widthrow.tl $t.high.widthrow.thick $t.high.widthrow.color -side left -padx "0 5" -anchor w
    pack $t.marksn -side top -anchor w
    pack $t.markev -side top -anchor w
    pack $t.vararrows.sva -side top -anchor w
    pack $t.vararrows.eva -side top -anchor w
    pack $t.vararrows -side top -anchor w -pady "2 0"
    pack $t.pvlen -side top -anchor w -pady "2 0"
    pack $t.hist -side top -anchor w -pady "2 0"
}

# Only 1..10 are meaningful; an empty field has to be allowed while editing or
# the spinbox cannot be cleared and retyped.
proc ::preferences::validateWheelRows {new} {
    if {$new eq ""} { return 1 }
    if {![string is integer -strict $new]} { return 0 }
    return [expr {$new >= 1 && $new <= 10}]
}

proc ::preferences::gamelist { t } {
    # Show what the scroll code will actually use, even when the stored value was
    # hand-edited to something invalid.
    set ::glistWheelRows [glist.wheelRows]
    ttk::label $t.wlbl -text [tr OptionsGlistWheelRows] -anchor w
    pack $t.wlbl -anchor w
    ttk::spinbox $t.wspeed -from 1 -to 10 -increment 1 -width 4 \
        -textvariable ::glistWheelRows \
        -validate key -validatecommand {::preferences::validateWheelRows %P}
    # Leaving the field with nothing in it snaps back to the value in use, so the
    # number on screen and the number scrolling uses never disagree.
    bind $t.wspeed <FocusOut> {set ::glistWheelRows [glist.wheelRows]}
    pack $t.wspeed -anchor w -pady {2 0}
}

# PGN tag ordering for export/display. The Seven Tag Roster is fixed per the
# PGN spec; this dialog orders the remaining tags, where "Others" is the
# catch-all placeholder for every non-standard tag.
proc ::preferences::tagOrderLabel {key} {
    switch -- $key {
        WhiteElo  { return [tr OptionsTagOrderWhite] }
        BlackElo  { return [tr OptionsTagOrderBlack] }
        ECO       { return "ECO" }
        EventDate { return "EventDate" }
        ScidFlags { return "ScidFlags" }
        Others    { return [tr OptionsTagOrderOthers] }
        default   { return $key }
    }
}

proc ::preferences::tagOrderPopulate {lb} {
    $lb delete 0 end
    foreach key $::pgn::tagOrder {
        $lb insert end [::preferences::tagOrderLabel $key]
    }
}

proc ::preferences::tagOrderMove {delta lb} {
    set sel [$lb curselection]
    if {[llength $sel] != 1} { return }
    set i [lindex $sel 0]
    set j [expr {$i + $delta}]
    if {$j < 0 || $j >= [llength $::pgn::tagOrder]} { return }
    set order $::pgn::tagOrder
    set tmp [lindex $order $j]
    lset order $j [lindex $order $i]
    lset order $i $tmp
    set ::pgn::tagOrder $order
    ::preferences::tagOrderPopulate $lb
    $lb selection set $j
    ::pgn::applyTagOrder
}

# The line-ending choice writes the same stored value as the Export dialog's
# combobox; a variable trace in options.tcl hands it to the PGN writers.
proc ::preferences::eolChanged {cb} {
    set ::exportFlags(eol) [lindex {native crlf lf} [$cb current]]
}

# Show the stored line ending. The Export dialog writes the same value, so the
# page follows it while both are open.
proc ::preferences::syncEolDisplay {args} {
    set labels [list [tr OptionsExportEolNative] "CRLF" "LF"]
    set idx [lsearch -exact {native crlf lf} $::exportFlags(eol)]
    if {$idx < 0} { set idx 0 }
    set ::preferences::eolDisplay [lindex $labels $idx]
}

proc ::preferences::pgnExport { t } {
    ttk::label $t.intro -text [tr OptionsTagOrderIntro] -wraplength 380 -anchor w -justify left
    pack $t.intro -side top -anchor w -pady "2 0"

    ttk::label $t.str -text [tr OptionsTagOrderStr] -anchor w
    pack $t.str -side top -anchor w -pady "8 0"

    ttk::frame $t.listf
    listbox $t.listf.lb -height 6 -exportselection 0 -width 24
    ttk::frame $t.listf.btns
    ttk::button $t.listf.btns.up -text [tr Up] -command "::preferences::tagOrderMove -1 $t.listf.lb"
    ttk::button $t.listf.btns.dn -text [tr Down] -command "::preferences::tagOrderMove 1 $t.listf.lb"
    pack $t.listf.btns.up $t.listf.btns.dn -side top -pady 2 -fill x
    pack $t.listf.lb -side left -fill both -expand yes
    pack $t.listf.btns -side left -padx "5 0" -anchor n
    pack $t.listf -side top -anchor w -fill x -pady "5 0"

    ttk::checkbutton $t.sort -variable ::pgn::sortOtherTags -text [tr OptionsTagOrderSort] \
        -command ::pgn::applyTagOrder
    pack $t.sort -side top -anchor w -pady "8 0"

    # Line endings for PGN files. The same stored value is edited by the
    # Export dialog's combobox, and holds for a PGN database being compacted.
    ttk::frame $t.eol
    ttk::label $t.eol.l -text "[tr OptionsExportEol]:"
    set eolLabels [list [tr OptionsExportEolNative] "CRLF" "LF"]
    catch {trace remove variable ::exportFlags(eol) write ::preferences::syncEolDisplay}
    trace add variable ::exportFlags(eol) write ::preferences::syncEolDisplay
    ::preferences::syncEolDisplay
    ttk::combobox $t.eol.c -state readonly -width 8 -values $eolLabels \
        -textvariable ::preferences::eolDisplay
    bind $t.eol.c <<ComboboxSelected>> [list ::preferences::eolChanged $t.eol.c]
    pack $t.eol.l $t.eol.c -side left -padx "0 5"
    pack $t.eol -side top -anchor w -pady "8 0"

    ::preferences::tagOrderPopulate $t.listf.lb
}

# Only 4..20 are meaningful. An empty field or a prefix that can still become
# one of those values ("1", "2") is allowed while editing so the spinbox can be
# cleared and retyped; applyEvalBarRange stores only a complete value in range
# and puts the stored number back otherwise.
proc ::preferences::validateEvalBarRange {new} {
    if {$new eq ""} { return 1 }
    return [regexp {^(?:[4-9]|1|2|1[0-9]|20)$} $new]
}
proc ::preferences::evalBarRangeChanged {args} {
    set new $::preferences::evalBarRangeDisplay
    if {[string is integer -strict $new] && $new >= 4 && $new <= 20} {
        ::board::setEvalBarRange $new
    }
}
proc ::preferences::applyEvalBarRange {} {
    set new $::preferences::evalBarRangeDisplay
    if {[string is integer -strict $new] && $new >= 4 && $new <= 20} {
        ::board::setEvalBarRange $new
        set ::preferences::evalBarRangeDisplay $::board::evalBarRange
    } else {
        set ::preferences::evalBarRangeDisplay $::board::evalBarRange
    }
}
proc ::preferences::analysis { t } {
    if {![info exists ::board::evalBarRange]} { set ::board::evalBarRange 4 }
    set ::preferences::evalBarRangeDisplay $::board::evalBarRange
    catch { trace remove variable ::preferences::evalBarRangeDisplay write ::preferences::evalBarRangeChanged }
    trace add variable ::preferences::evalBarRangeDisplay write ::preferences::evalBarRangeChanged
    ttk::label $t.rangeLabel -text "[tr OptionsEvalBarRange]:" -anchor w
    ttk::spinbox $t.range -from 4 -to 20 -increment 1 -width 4 \
        -textvariable ::preferences::evalBarRangeDisplay \
        -validate key -validatecommand {::preferences::validateEvalBarRange %P} \
        -command {::preferences::applyEvalBarRange}
    bind $t.range <FocusOut> {::preferences::applyEvalBarRange}
    pack $t.rangeLabel -anchor w
    pack $t.range -anchor w -pady {2 0}
}

# The Search page: whether search windows stay above the main window, and
# whether a search window closes itself after a search that presented a result.
proc ::preferences::search { t } {
    ttk::checkbutton $t.keepAbove -variable ::search::keepAbove \
        -text [tr OptionsSearchKeepAbove] -command ::search::keepAboveApply
    ttk::checkbutton $t.closeAfter -variable ::search::closeAfterSearch \
        -text [tr OptionsSearchCloseAfter]
    pack $t.keepAbove -side top -anchor w
    pack $t.closeAfter -side top -anchor w -pady {4 0}
}

# The Misc page: currently only the Quick Find bar placement choice.
proc ::preferences::misc { t } {
    namespace eval ::quickfind {}
    if {![info exists ::quickfind::barInOwnRow]} {
        set ::quickfind::barInOwnRow 0
    }
    ttk::checkbutton $t.qfOwnRow -variable ::quickfind::barInOwnRow \
        -text [tr OptionsQuickFindOwnRow] \
        -command ::quickfind::ui::applyBarPlacement
    ttk::label $t.qfOwnRowDesc -text [tr OptionsQuickFindOwnRowDesc] \
        -wraplength 380 -anchor w -justify left -font font_Small
    pack $t.qfOwnRow -side top -anchor w
    pack $t.qfOwnRowDesc -side top -anchor w -padx {20 0} -pady {2 0}
}

proc ::preferences::updateScrollBar { w } {
  set l [winfo reqwidth $w.f]
  set h [winfo reqheight $w.f]
  $w configure -scrollregion [list 0 0 $l $h] -width $l -height $h
}

proc ::preferences::Open { {toggle ""} } {
  set w .preferences
  if {! [::win::createWindow $w "$::menuLabel($::language,ConfigureScid)"]} {
    ::win::makeVisible $w
    return
  }

  ttk::frame $w.options
  ttk::treeview $w.options.list -columns {0} -show {} -selectmode browse
  autoscrollBars y $w.options $w.options.list
  bind $w.options.list <<TreeviewSelect>> "::preferences::replaceConfig \[%W selection\] $w.c"

  ttk::frame $w.config
  canvas $w.c -highlightthickness 0
  ::applyThemeColor_background $w.c
  autoscrollBars both $w.config $w.c
  ttk::frame $w.c.f
  bind $w.c.f <Configure> "::preferences::updateScrollBar $w.c"
  $w.c create window 0 0 -window $w.c.f -anchor nw
  grid columnconfigure $w.c.f 1 -weight 1

  grid $w.options -row 0 -column 0 -sticky news
  grid $w.config -row 0 -column 1 -sticky news
  grid rowconfigure $w 0 -weight 1
  grid columnconfigure $w 1 -weight 1

  ### Add all preference dialogs to this list. Add for every dialog: textlabel proc
  set idx 0
  set configList {}
  lappend configList [tr OptionsBoard] chooseBoardColors
  lappend configList [tr OptionsAnalysis] ::preferences::analysis
  lappend configList [tr OptionsFonts] ::preferences::fonts
  lappend configList [tr OptionsToolbar] ConfigToolbar
  lappend configList [tr OptionsInternationalization] ::preferences::internationalization
  lappend configList [tr OptionsRecent] ::recentFiles::configure
  lappend configList [tr OptionsSounds] ::utils::sound::OptionsDialog
  lappend configList [tr OptionsMoves] ::preferences::moves
  lappend configList [tr OptionsGamelist] ::preferences::gamelist
  lappend configList [tr OptionsSearch] ::preferences::search
  lappend configList [tr OptionsPGNExport] ::preferences::pgnExport
  lappend configList [tr ConfigureInformant] configInformant
  lappend configList [tr OptionsFICS] configFICS
  lappend configList [tr OptionsMisc] ::preferences::misc
  set maxlen 0
  ### create the page frames; each page's widgets are built when it is first shown
  unset -nocomplain ::preferences::pageInit
  unset -nocomplain ::preferences::pageBuilt
  foreach {m init} $configList {
    $w.options.list insert {} end -id $idx -values [list $m]
    set mlen [font measure font_Regular $m]
    if { $maxlen < $mlen } { set maxlen $mlen }
    ttk::frame $w.c.f.$idx
    set ::preferences::pageInit($w.c.f.$idx) $init
    incr idx
  }
  $w.options.list column 0 -width [incr maxlen 12]
  $w.options.list configure -height $idx

  unset -nocomplain ::preferences::aktConfig
  $w.options.list selection set 0
  # Show the first page now rather than waiting for its selection event: the
  # window must not open on an empty page.
  ::preferences::replaceConfig 0 $w.c
  focus $w.options
}

### wrapper function: checking for valid file or directory and changed value then calling the setter function
proc ::preferences::checkFileDir { widget command type oldvalue} {
    global spellCheckFile

    set filename [$widget get]
    if {$filename ne "" && ![file $type $filename]} {
        $widget configure -style Error.TEntry
        return
    }
    $widget configure -style TEntry
    if {[info exists $oldvalue] && $filename eq [set $oldvalue]} {
        return
    }
    grab [winfo toplevel $widget]
    $command "$filename"
}

proc ::preferences::resources {} {
    set w .resDialog
    if { [winfo exists $w] } return

    win::createDialog $w
    ::setTitle $w "scidCommunity Resources"

    # Resource configuration: {varName labelKey validationType browseCmd validateCmd}
    set resourceConfig {
        {::ThemePackageFile          OptionsThemeDir        isfile      getThemePkgFile                       readThemePkgFile}
        {::spellCheckFile            OptionsSpell           isfile      getSpellCheckFile                     readSpellCheckFile}
        {::ecoFile                   OptionsECO             isfile      getECOFile                            readECOFile}
        {::scidBooksDir              OptionsBooksDir        isdirectory getBooksDir                           setBooksDir}
        {::scidBasesDir              OptionsTacticsBasesDir isdirectory getTacticsBasesDir                    setTacticsBasesDir}
        {::woodpecker::dataDir       WoodpeckerDataDir      isdirectory ::woodpecker::ui::chooseDataDir       ::woodpecker::ui::setDataDir}
        {::scidPhotoDir              OptionsPhotosDir       isdirectory getPhotoDir                           setPhotoDir}
        {::utils::sound::soundFolder SoundsFolder           isdirectory ::utils::sound::GetDialogChooseFolder ::utils::sound::OptionsDialogChooseFolder}
    }

    set row 0
    foreach config $resourceConfig {
        lassign $config varName labelKey valType browseCmd validateCmd
        createResourceEntry $w $row $varName $labelKey $valType $browseCmd $validateCmd
        incr row
    }

    ttk::label $w.folderHelp -text $::tr(SoundsFolderHelp)
    pack $w.folderHelp -side top -anchor w

    wm protocol $w WM_DELETE_WINDOW [list apply {{w} {
        if {[grab current $w] eq $w} {
            destroy $w
        }
    }} $w]
    wm resizable $w 1 0
    grab $w
}

proc ::preferences::createResourceEntry {w row varName labelKey valType browseCmd validateCmd} {
    ttk::label $w.label$row -text "[tr $labelKey]:"
    ttk::frame $w.entry$row
    set entry $w.entry$row.path

    set currentValue ""
    if {[info exists $varName]} {
        set currentValue [set $varName]
    }

    ttk::entry $entry -width 80
    $entry insert end $currentValue

    ttk::button $w.entry$row.browse -text "..." \
        -command [list $browseCmd $entry]

    # Debounce: avoid validating incomplete paths during typing
    set validateCall [list ::preferences::checkFileDir $entry $validateCmd $valType $varName]
    bind $entry <KeyRelease> [list apply {{cmd} {
        after cancel $cmd
        after 200 $cmd
    }} $validateCall]

    pack $w.label$row $w.entry$row -anchor w -fill x
    pack $w.entry$row.browse -side right -padx 2
    pack $entry -side left -padx 2 -fill x -expand yes
}

proc ::preferences::validateautoplay { } {
    global autoplayDelay tempdelay
    if { ! [string is digit $tempdelay] } {
        set tempdelay 1
        return 0
    }
    if { $tempdelay != "" } {
        set autoplayDelay [expr {int($tempdelay * 1000)}]
    }
    if {$autoplayDelay < 0.1} { set autoplayDelay 0.1 }
    return 1
}

proc ::preferences::numbers { w } {
    global locale
    set numeric {".,"   ". "   ",."   ", "   "."   ","}
    set locale(numeric) [lindex $numeric [$w current]]
    updateLocale
}

# preferences dialog for internationalization settings
proc ::preferences::internationalization { w } {
    global locale

    ttk::checkbutton $w.tp -variable ::translatePieces -text [tr OptionsMovesTranslatePieces] \
        -command "setLanguage; ::notify::PosChanged pgnonly; ::notify::refreshSlowLater"
    set numList { }
    set pre ""
    foreach numeric {".,"   ". "   ",."   ", "   "."   ","} {
        set decimal [string index $numeric 0]
        set thousands [string index $numeric 1]
        if { [string length $numeric] < 2 } { set pre " " }
        lappend numList "${pre}12${thousands}345${decimal}67"
        if { $numeric == $locale(numeric) } { set ::newNumbers "12${thousands}345${decimal}67" }
    }
    ttk::frame $w.n
    ttk::label $w.n.nlb -text [tr OptionsNumbers]
    ttk::combobox $w.n.number -width 9 -textvar ::newNumbers -values $numList -state readonly -font font_Fixed
    bind $w.n.number <<ComboboxSelected>> "::preferences::numbers $w.n.number"
    pack $w.n.nlb $w.n.number -side left -padx "0 5"
    pack $w.n $w.tp  -side top -anchor w
}

# preferences dialog for fonts
proc ::preferences::fonts { w } {
    global locale

    set idx 0
    foreach font { Regular Menu Small Tiny Fixed } {
        set f [string tolower $font]
        ttk::label $w.lb$f -font font_$font -text "[tr OptionsFonts$font]: AaBbCcDdEe 01234"
        ttk::button $w.font$f  -text "..." -command [list apply {{name} {
            set new_options [FontDialog font_$name $::fontOptions($name)]
            if {$new_options != ""} {
                set ::fontOptions($name) $new_options
            }
        }} $font]
        grid $w.lb$f -row $idx -column 0 -sticky w -pady 5
        grid $w.font$f -row $idx -column 1 -sticky w -padx 5 -pady 5
        incr idx
    }
}
