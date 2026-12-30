###
### search/header.tcl: Header Search routines for Scid.
###

namespace eval ::search::header {}

# Store custom search layouts
# ::searchHeader_Layouts: A list of layout names
# ::searchHeader_Data: An array mapping layout names to their serialized data
if {![info exists ::searchHeader_Layouts]} {
  set ::searchHeader_Layouts {}
}
if {![info exists ::searchHeader_Data]} {
  array set ::searchHeader_Data {}
}
::options.store ::searchHeader_Layouts
::options.store ::searchHeader_Data

set sTitleList [list gm im fm none wgm wim wfm w]
foreach i $sTitleList {
  set sTitles(w:$i) 1
  set sTitles(b:$i) 1
}
set sHeaderFlagList {StdStart Promotions Comments Variations Annotations \
      DeleteFlag WhiteOpFlag BlackOpFlag MiddlegameFlag EndgameFlag \
      NoveltyFlag PawnFlag TacticsFlag KsideFlag QsideFlag \
      BrilliancyFlag BlunderFlag UserFlag }

set sHeaderCustomFlagList {  CustomFlag1 CustomFlag2 CustomFlag3 CustomFlag4 CustomFlag5 CustomFlag6 }

set sHeaderFlagChars {S X _ _ _ D W B M E N P T K Q ! ? U 1 2 3 4 5 6}

set sVariantStd 1
set sVariant960 1

set sPgntext(1) ""
set sPgntext(2) ""
set sPgntext(3) ""

# checkDates:
#    Checks minimum/maximum search dates in header search window and
#    extends them if necessary.
proc checkDates {} {
  global sDateMin sDateMax sEventDateMin sEventDateMax
  if {[string length $sDateMin] == 4} { append sDateMin ".??.??" }
  if {[string length $sDateMax] == 4} { append sDateMax ".12.31" }
  if {[string length $sDateMin] == 7} { append sDateMin ".??" }
  if {[string length $sDateMax] == 7} { append sDateMax ".31" }
  if {[string length $sEventDateMin] == 4} { append sEventDateMin ".??.??" }
  if {[string length $sEventDateMax] == 4} { append sEventDateMax ".12.31" }
  if {[string length $sEventDateMin] == 7} { append sEventDateMin ".??" }
  if {[string length $sEventDateMax] == 7} { append sEventDateMax ".31" }
}

proc ::search::header::defaults {} {
  set ::sWhite "";  set ::sBlack ""
  set ::sEvent ""; set ::sSite "";  set ::sRound ""; set ::sAnnotated 0
  set ::sVariantStd 1; set ::sVariant960 1
  set ::sTagName "Annotator";
  set ::sTagValue "";
  set ::sWhiteEloMin ""; set ::sWhiteEloMax ""
  set ::sBlackEloMin ""; set ::sBlackEloMax ""
  set ::sEloDiffMin ""; set ::sEloDiffMax ""
  set ::sGlMin ""; set ::sGlMax ""
  set ::sEcoMin "";  set ::sEcoMax ""; set ::sEco Yes
  set ::sGnumMin ""; set ::sGnumMax ""
  set ::sDateMin ""; set ::sDateMax ""
  set ::sEventDateMin ""; set ::sEventDateMax ""
  set ::sResWin ""; set ::sResLoss ""; set ::sResDraw ""; set ::sResOther ""
  set ::sIgnoreCol No
  set ::sSideToMoveW "w"
  set ::sSideToMoveB "b"
  foreach flag  [ concat $::sHeaderFlagList $::sHeaderCustomFlagList ] { set ::sHeaderFlags($flag) both }
  foreach i {1 2 3} { set ::sPgntext($i) "" }
  foreach i $::sTitleList {
    set ::sTitles(w:$i) 1
    set ::sTitles(b:$i) 1
  }
}

foreach i {sWhiteEloMin sWhiteEloMax sBlackEloMin sBlackEloMax} {
  trace add variable $i write [list ::utils::validate::Integer [sc_info limit elo] 0]
}
trace add variable sEloDiffMin write [list ::utils::validate::Integer "-[sc_info limit elo]" 0]
trace add variable sEloDiffMax write [list ::utils::validate::Integer "-[sc_info limit elo]" 0]

::search::header::defaults

# The saved header-search filters are called presets in the interface.
#
#   The variables that hold them keep their historical "Layout" names
#   (::searchHeader_Layouts, ::searchHeader_Data, and the $w.buttons.layouts
#   widget path): ::options.store persists a variable by name, so renaming one
#   would discard every preset already saved in a user's preferences file.

# ::search::header::preset_save
#   Store the current header search values under a name.
proc ::search::header::preset_save {name} {
  # List of scalar variables to save
  set scalar_vars {
    sWhite sBlack sEvent sSite sRound sAnnotated
    sDateMin sDateMax sEventDateMin sEventDateMax
    sWhiteEloMin sWhiteEloMax sBlackEloMin sBlackEloMax
    sEloDiffMin sEloDiffMax sGlMin sGlMax
    sGnumMin sGnumMax sEcoMin sEcoMax sEco
    sSideToMoveW sSideToMoveB
    sResWin sResLoss sResDraw sResOther
    sTagName sTagValue sVariantStd sVariant960 sIgnoreCol
  }

  # List of array variables to save
  set array_vars {sPgntext sHeaderFlags sTitles}

  set data [list]

  # Save scalars
  foreach var $scalar_vars {
    if {[info exists ::$var]} {
      lappend data $var [set ::$var]
    }
  }

  # Save arrays
  foreach arr $array_vars {
    if {[array exists ::$arr]} {
      lappend data $arr [array get ::$arr]
    }
  }

  # Store in the global data array
  set ::searchHeader_Data($name) $data

  # Add to the list of presets if not already present
  if {![info exists ::searchHeader_Layouts] || [lsearch -exact $::searchHeader_Layouts $name] == -1} {
    lappend ::searchHeader_Layouts $name
  }
}

# ::search::header::preset_load
#   Restore a preset into the search fields.
#
#   A field the preset does not carry is cleared instead of keeping whatever
#   the dialog held: a preset saved by an older version has no entry for a
#   field added since, and loading it must not blend that older filter into
#   the current one.
proc ::search::header::preset_load {name} {
  if {![info exists ::searchHeader_Data($name)]} { return }

  # Retrieve data
  array set data $::searchHeader_Data($name)

  # A field the preset does not carry falls back to its default, not "" and not
  # the value the dialog still holds: a preset saved by an older version has no
  # entry for a field added since, and loading it must not blend that older
  # filter into the current one. "" is only a neutral default for the text and
  # range fields; sAnnotated/sVariantStd/sVariant960 are read as booleans
  # (`if {$::sAnnotated}`), and sEco as Yes/No, so an empty string would raise
  # or silently flip the search.
  #
  # The arrays are unset before defaults, so a key the preset does not carry is
  # gone (a flag removed since the preset was saved, for one); defaults then
  # repopulates the known keys the search reads without `info exists`
  # (sHeaderFlags, sPgntext, sTitles).
  foreach arr {sPgntext sHeaderFlags sTitles} { array unset ::$arr }
  ::search::header::defaults

  # Restore scalars
  foreach var {
    sWhite sBlack sEvent sSite sRound sAnnotated
    sDateMin sDateMax sEventDateMin sEventDateMax
    sWhiteEloMin sWhiteEloMax sBlackEloMin sBlackEloMax
    sEloDiffMin sEloDiffMax sGlMin sGlMax
    sGnumMin sGnumMax sEcoMin sEcoMax sEco
    sSideToMoveW sSideToMoveB
    sResWin sResLoss sResDraw sResOther
    sTagName sTagValue sVariantStd sVariant960 sIgnoreCol
  } {
    if {[info exists data($var)]} { set ::$var $data($var) }
  }

  # Restore arrays
  foreach arr {sPgntext sHeaderFlags sTitles} {
    if {[info exists data($arr)]} {
      array set ::$arr $data($arr)
    }
  }
}

# ::search::header::preset_delete
#   Forget a preset and take it out of the menu's name list.
proc ::search::header::preset_delete {name} {
  if {[info exists ::searchHeader_Data($name)]} {
    unset ::searchHeader_Data($name)
  }
  if {[info exists ::searchHeader_Layouts]} {
    set idx [lsearch -exact $::searchHeader_Layouts $name]
    if {$idx != -1} {
      set ::searchHeader_Layouts [lreplace $::searchHeader_Layouts $idx $idx]
    }
  }
}

# ::search::header::prompt_save_preset
#   Ask for a name, then save the current search values under it.
proc ::search::header::prompt_save_preset {} {
  set d .searchPresetDialog
  if {[winfo exists $d]} { destroy $d }

  ::win::createDialog $d
  wm resizable $d 0 0
  ::setTitle $d [::tr SavePreset]

  ttk::label $d.label -text [::tr PresetName] -anchor w
  ttk::entry $d.entry -width 30
  pack $d.label -fill x -padx 10 -pady {10 2}
  pack $d.entry -fill x -padx 10

  dialogbutton $d.cancel -text [::tr Cancel] -command [list destroy $d]
  dialogbutton $d.ok -text OK -command [list apply {{d} {
    set name [$d.entry get]
    destroy $d
    if {$name ne ""} {
      ::search::header::preset_save $name
      ::search::header::rebuild_presets_menu
    }
  }} $d]
  ::packdlgbuttons $d.ok $d.cancel

  bind $d.entry <Return> [list $d.ok invoke]
  bind $d <Escape> [list $d.cancel invoke]

  focus $d.entry
  grab $d
  ::tk::PlaceWindow $d widget .
}

# ::search::header::rebuild_presets_menu
#   Rebuild the Presets menu of the Header search window $w, or of every open
#   Header search window when no window is given.
proc ::search::header::rebuild_presets_menu {{w ""}} {
  if {$w ne ""} {
    ::search::header::rebuild_presets_menu_one $w
    return
  }
  foreach child [winfo children .] {
    if {[string match ".wnd_HeaderSearch*" $child]} {
      ::search::header::rebuild_presets_menu_one $child
    }
  }
}

proc ::search::header::rebuild_presets_menu_one {w} {
  set m $w.buttons.presets.m
  if {![winfo exists $m]} { return }

  # Destroy the submenus first, so a rebuilt name cannot collide with the
  # widget the previous build left behind.
  foreach child [winfo children $m] {
    destroy $child
  }

  # Entries 0 and 1 are Save and its separator; everything after is rebuilt.
  $m delete 2 end

  set idx 0
  if {[info exists ::searchHeader_Layouts]} {
    foreach name $::searchHeader_Layouts {
      set submenu [menu $m.p[incr idx] -tearoff 0]
      $submenu add command -label [::tr Load] \
        -command [list ::search::header::preset_load $name]
      $submenu add command -label [::tr Delete] -command [list apply {{name} {
        ::search::header::preset_delete $name
        ::search::header::rebuild_presets_menu
      }} $name]
      $m add cascade -label $name -menu $submenu
    }
  }
}


trace add variable sDateMin write ::utils::validate::Date
trace add variable sDateMax write ::utils::validate::Date
trace add variable sEventDateMin write ::utils::validate::Date
trace add variable sEventDateMax write ::utils::validate::Date


trace add variable sGlMin write {::utils::validate::Integer 9999 0}
trace add variable sGlMax write {::utils::validate::Integer 9999 0}

trace add variable sGnumMin write {::utils::validate::Integer -9999999 0}
trace add variable sGnumMax write {::utils::validate::Integer -9999999 0}

# Forcing ECO entry to be valid ECO codes:
foreach i {sEcoMin sEcoMax} {
  trace add variable $i write {::utils::validate::Regexp {^$|^[A-Ea-e]$|^[A-Ea-e][0-9]$|^[A-Ea-e][0-9][0-9]$|^[A-Ea-e][0-9][0-9][a-z]$|^[A-Ea-e][0-9][0-9][a-z][1-4]$}}
}

set sHeaderFlagFrame 0

# ::search::header
#
#   Opens the window for searching by header information.
#
proc ::search::header {{ref_base ""} {ref_filter "dbfilter"}} {
  ::search::Open $ref_base $ref_filter HeaderSearch ::search::headerCreateFrame 1
}

proc search::headerCreateFrame { w } {
  global sWhite sBlack sEvent sSite sRound sAnnotated sEventDateMin sEventDateMax sIgnoreCol
  global sWhiteEloMin sWhiteEloMax sBlackEloMin sBlackEloMax
  global sEloDiffMin sEloDiffMax sSideToMoveW sSideToMoveB
  global sEco sEcoMin sEcoMax sHeaderFlags sGlMin sGlMax sTitleList sTitles
  global sResWin sResLoss sResDraw sResOther sPgntext

  foreach frame {cWhite cBlack ignore tw tb eventsite eventround date res gl ends eco} {
    ttk::frame $w.$frame
  }

  set regular font_Small
  ttk::labelframe $w.player -text $::tr(Player)
  pack $w.player -side top -fill x -pady 5
  foreach color {White Black} {
    pack $w.c$color -side top -fill x -in $w.player
    ttk::label $w.c$color.lab -textvar ::tr($color:) -width 9 -anchor w
    ttk::combobox $w.c$color.e -textvariable "s$color" -width 40
    # Store the current value BEFORE SetCombobox
    set currentVal [set ::s$color]
    ::utils::history::SetCombobox HeaderSearch$color $w.c$color.e
    # Immediately restore and select the value after SetCombobox
    if {$currentVal ne ""} {
      set values [$w.c$color.e cget -values]
      set idx [lsearch -exact $values $currentVal]
      if {$idx >= 0} {
        $w.c$color.e current $idx
      } else {
        $w.c$color.e set $currentVal
      }
    }

    ttk::label $w.c$color.space
    ttk::label $w.c$color.elo1 -textvar ::tr(Rating:)
    ttk::entry $w.c$color.elomin -textvar s${color}EloMin -width 6 -justify right
    ttk::label $w.c$color.elo2 -text "-"
    ttk::entry $w.c$color.elomax -textvar s${color}EloMax -width 6 -justify right
    pack $w.c$color.lab $w.c$color.e $w.c$color.space -side left
    pack $w.c$color.elomax $w.c$color.elo2 $w.c$color.elomin $w.c$color.elo1 -side right
  }

  pack $w.ignore -side top -fill x -in $w.player
  ttk::checkbutton $w.ignore.yes -variable sIgnoreCol -onvalue Yes -offvalue No -textvar ::tr(IgnoreColors)
  pack $w.ignore.yes -side left
  ttk::label $w.ignore.rdiff -textvar ::tr(RatingDiff:)
  ttk::entry $w.ignore.rdmin -width 6 -textvar sEloDiffMin -justify right
  ttk::label $w.ignore.rdto -text "-"
  ttk::entry $w.ignore.rdmax -width 6 -textvar sEloDiffMax -justify right
  pack $w.ignore.rdmax $w.ignore.rdto $w.ignore.rdmin $w.ignore.rdiff -side right

  pack [ttk::separator $w.sep] -side top -fill x -in $w.player
  set spellstate normal
  if {[lindex [sc_name read] 0] == 0} { set spellstate disabled }
  foreach c {w b} name {White Black} {
    pack $w.t$c -side top -fill x -in $w.player
    ttk::label $w.t$c.label -text "$::tr($name) FIDE:" -width 14 -anchor w
    pack $w.t$c.label -side left
    foreach i $sTitleList {
      set name [string toupper $i]
      if {$i == "none"} { set name "-" }
      ttk::checkbutton $w.t$c.b$i -text $name -variable sTitles($c:$i) -offvalue 0 -onvalue 1 -state $spellstate
      pack $w.t$c.b$i -side left -padx "0 10"
    }
  }

  lower $w.player

  ttk::labelframe $w.tournement -text $::tr(Event)
  pack $w.tournement -side top -fill x -pady 5
  set f $w.eventsite
  pack $f -side top -fill x -in $w.tournement -pady "0 3"
  foreach i {Event Site} {
    ttk::label $f.l$i -textvar ::tr(${i}:)
    ttk::combobox $f.e$i -textvariable s$i -width 30
    # Store the current value BEFORE SetCombobox
    set currentVal [set ::s$i]
    ::utils::history::SetCombobox HeaderSearch$i $f.e$i
    # Immediately restore and select the value after SetCombobox
    if {$currentVal ne ""} {
      set values [$f.e$i cget -values]
      set idx [lsearch -exact $values $currentVal]
      if {$idx >= 0} {
        $f.e$i current $idx
      } else {
        $f.e$i set $currentVal
      }
    }
  }
  pack $f.lEvent $f.eEvent -side left
  pack $f.eSite -side right
  pack $f.lSite -side right -padx "10 0"

  set f $w.eventround
  pack $f -side top -fill x -in $w.tournement
  lower $w.tournement
  ## Setup date of Event
  ttk::label $f.dl1 -text "$::tr(Event)\n$::tr(Date:)"
  ttk::label $f.dl2 -text "-"
  ttk::label $f.dl3 -text " "
  ttk::entry $f.demin -textvariable sEventDateMin -width 10
  ttk::button $f.deminCal -image tb_calendar -style Pad0.Small.TButton -command {
    regsub -all {[.]} $sEventDateMin "-" newdate
    set ndate [::utils::date::chooser $newdate]
    if {[llength $ndate] == 3} {
      set sEventDateMin "[lindex $ndate 0].[lindex $ndate 1].[lindex $ndate 2]"
    }
  }
  ttk::entry $f.demax -textvariable sEventDateMax -width 10
  ttk::button $f.demaxCal -image tb_calendar -style Pad0.Small.TButton -command {
    regsub -all {[.]} $sEventDateMax "-" newdate
    set ndate [::utils::date::chooser $newdate]
    if {[llength $ndate] == 3} {
      set sEventDateMax "[lindex $ndate 0].[lindex $ndate 1].[lindex $ndate 2]"
    }
  }
  bind $f.demin <FocusOut> +checkDates
  bind $f.demax <FocusOut> +checkDates
  ttk::button $f.dlyear -textvar ::tr(YearToToday) -style Pad0.Small.TButton -command {
    set sEventDateMin "[expr [::utils::date::today year]-1].[::utils::date::today month].[::utils::date::today day]"
    set sEventDateMax [::utils::date::today]
  }
  ::utils::tooltip::Set $f.dlyear $::tr(YearToTodayTooltip)

  pack $f.dl1 $f.demin $f.deminCal $f.dl2 $f.demax $f.demaxCal $f.dl3 $f.dlyear -side left

  ttk::label $f.lRound -textvar ::tr(Round:)
  ttk::entry $f.eRound -textvariable sRound -width 10
  pack $f.eRound $f.lRound -side right

  set f $w.date
  pack $f -side top -fill x -in $w.tournement -pady "0 3"
  ## Setup Date of Game
  ttk::label $f.l1 -text "$::tr(game)\n$::tr(Date:)"
  ttk::label $f.l2 -text "-"
  ttk::label $f.l3 -text " "
  ttk::entry $f.emin -textvariable sDateMin -width 10
  ttk::button $f.eminCal -image tb_calendar -style Pad0.Small.TButton -command {
    regsub -all {[.]} $sDateMin "-" newdate
    set ndate [::utils::date::chooser $newdate]
    if {[llength $ndate] == 3} {
      set sDateMin "[lindex $ndate 0].[lindex $ndate 1].[lindex $ndate 2]"
    }
  }
  ttk::entry $f.emax -textvariable sDateMax -width 10
  ttk::button $f.emaxCal -image tb_calendar -style Pad0.Small.TButton -command {
    regsub -all {[.]} $sDateMax "-" newdate
    set ndate [::utils::date::chooser $newdate]
    if {[llength $ndate] == 3} {
      set sDateMax "[lindex $ndate 0].[lindex $ndate 1].[lindex $ndate 2]"
    }
  }
  bind $f.emin <FocusOut> +checkDates
  bind $f.emax <FocusOut> +checkDates
  ttk::button $f.lyear -textvar ::tr(YearToToday) -style Pad0.Small.TButton -command {
    set sDateMin "[expr [::utils::date::today year]-1].[::utils::date::today month].[::utils::date::today day]"
    set sDateMax [::utils::date::today]
  }
  ::utils::tooltip::Set $f.lyear $::tr(YearToTodayTooltip)

  pack $f.l1 $f.emin $f.eminCal $f.l2 $f.emax $f.emaxCal $f.l3 $f.lyear -side left

  ttk::labelframe $w.result -text $::tr(Result)
  pack $w.result -side top -fill x -pady 5
  pack $w.res -side top -fill x -in $w.result
  ttk::label $w.res.l1 -textvar ::tr(Result:)
  ttk::checkbutton $w.res.ewin -text "1-0 " -variable sResWin -offvalue "1" -onvalue ""
  ttk::checkbutton $w.res.edraw -text "1/2-1/2 " -variable sResDraw -offvalue "=" -onvalue ""
  ttk::checkbutton $w.res.eloss -text "0-1 " -variable sResLoss -offvalue "0" -onvalue ""
  ttk::checkbutton $w.res.eother -text "* " -variable sResOther -offvalue "*" -onvalue ""
  pack $w.res.l1 $w.res.ewin $w.res.edraw $w.res.eloss $w.res.eother -side left
  lower $w.result

  ttk::label $w.gl.l1 -textvar ::tr(GameLength:)
  ttk::label $w.gl.l2 -text "-"
  ttk::label $w.gl.l3 -textvar ::tr(HalfMoves)
  ttk::entry $w.gl.emin -textvariable sGlMin -justify right -width 4
  ttk::entry $w.gl.emax -textvariable sGlMax -justify right -width 4
  pack $w.gl -in $w.res -side right -fill x
  pack $w.gl.l1 $w.gl.emin $w.gl.l2 $w.gl.emax $w.gl.l3 -side left

  ttk::label $w.ends.label -textvar ::tr(EndSideToMove)
  ttk::checkbutton $w.ends.white -textvar ::tr(White) -variable sSideToMoveW -offvalue "" -onvalue w
  ttk::checkbutton $w.ends.black -textvar ::tr(Black) -variable sSideToMoveB -offvalue "" -onvalue b
  pack $w.ends.label $w.ends.white $w.ends.black -side left -padx "0 5"
  pack $w.ends -side top -fill x -in $w.result

  ttk::label $w.eco.l1 -textvar ::tr(ECOCode:)
  ttk::label $w.eco.l2 -text "-"
  ttk::label $w.eco.l3 -text " "
  ttk::entry $w.eco.emin -textvariable sEcoMin -width 5
  ttk::entry $w.eco.emax -textvariable sEcoMax -width 5
  ttk::button $w.eco.range -text "..." -style  Pad0.Small.TButton -width 0 \
      -command [list ::search::tagvalues::Open [winfo toplevel $w] eco]
  ttk::checkbutton $w.eco.yes -variable sEco -onvalue Yes -offvalue No -textvar ::tr(GamesWithNoECO)
  pack $w.eco -side top -fill x -pady "5"
  pack $w.eco.l1 $w.eco.emin $w.eco.l2 $w.eco.emax -side left
  pack $w.eco.range -side left -padx "5 10"
  pack $w.eco.l3 $w.eco.yes -side left

  set f [ttk::frame $w.gnum]
  pack $f -side top -fill x -pady "0 5"
  ttk::label $f.l1 -textvar ::tr(GlistGameNumber:)
  ttk::entry $f.emin -textvariable sGnumMin -width 8 -justify right
  ttk::label $f.l2 -text "-" -font $regular
  ttk::entry $f.emax -textvariable sGnumMax -width 8 -justify right
  pack $f.l1 $f.emin $f.l2 $f.emax -side left
  ttk::label $f.l3 -text " "
  ttk::button $f.all -text [::utils::string::Capital $::tr(all)] -style Pad0.Small.TButton -command {set sGnumMin ""; set sGnumMax ""}
  ttk::menubutton $f.first -style pad0.TMenubutton -textvar ::tr(First...) -menu $f.first.m
  ttk::menubutton $f.last -style pad0.TMenubutton -textvar ::tr(Last...) -menu $f.last.m
  menu $f.first.m
  menu $f.last.m
  foreach x {10 50 100 500 1000 5000 10000} {
    $f.first.m add command -label $x \
        -command "set sGnumMin 1; set sGnumMax $x"
    $f.last.m add command -label $x \
        -command "set sGnumMin -$x; set sGnumMax -1"
  }
  pack $f.l3 $f.all $f.first $f.last -side left -padx 2

  pack [set f [ttk::frame $w.variant]] -side top -fill x -pady "0 5"
  ttk::label $w.variant.label -text "[tr Variant]:"
  ttk::checkbutton $w.variant.std -text "standard" -variable sVariantStd -offvalue 0 -onvalue 1
  ttk::checkbutton $w.variant.960 -text "960" -variable sVariant960 -offvalue 0 -onvalue 1
  pack $w.variant.label -side left
  pack $w.variant.std $w.variant.960 -side left -padx "5 0"
  ttk::checkbutton $f.annotated -textvar ::tr(Cmnts) -variable sAnnotated -offvalue 0 -onvalue 1
  pack $f.annotated -side right

  pack [set f [ttk::frame $w.tagpair]] -side top -fill x -pady "0 5"
  ttk::label $f.label1 -text "[tr PgnTag]:"
  ttk::entry $f.tagname -textvariable sTagName -width 20
  ttk::label $f.label2 -text "[tr TagContains]"
  ttk::entry $f.tagvalue -textvariable sTagValue
  pack $f.label1 $f.tagname $f.label2 -side left -padx "0 5"
  ttk::button $f.list -text "..." -style Pad0.Small.TButton -width 0 \
      -command [list ::search::tagvalues::Open [winfo toplevel $w]]
  ::utils::tooltip::Set $f.list [tr TagValuesTip]
  pack $f.list -side right -padx "5 0"
  pack $f.tagvalue -fill x

  set f [ttk::frame $w.pgntext]
  pack $f -side top -fill x
  ttk::label $f.l1 -textvar ::tr(PgnContains:)
  ttk::entry $f.e1 -textvariable sPgntext(1) -width 15
  ttk::label $f.l2 -text "+" -font $regular
  ttk::entry $f.e2 -textvariable sPgntext(2) -width 15
  ttk::label $f.l3 -text "+" -font $regular
  ttk::entry $f.e3 -textvariable sPgntext(3) -width 15
  pack $f.l1 $f.e1 $f.l2 $f.e2 $f.l3 $f.e3 -side left -pady "0 5"

  ttk::button $w.flagslabel -textvar ::tr(FindGamesWith:) -style Pad0.Small.TButton -image tb_menu -compound left -command "
    if {\$::sHeaderFlagFrame} {
      set ::sHeaderFlagFrame 0
      pack forget $w.flags
    } else {
      set ::sHeaderFlagFrame 1
      pack $w.flags -side top -after $w.flagslabel -pady 5 -fill x
    }
  "
  pack $w.flagslabel -side top -fill x -pady "5 5"

  ttk::frame $w.flags
  if {$::sHeaderFlagFrame} {
    pack $w.flags -side top -pady 5 -fill x
  }

  set row 0
  set col 0
  foreach var [concat $::sHeaderFlagList $::sHeaderCustomFlagList] {
    grid [ttk::label $w.flags.l$var -text [::tr $var] -font font_Small] -row $row -column $col -sticky w
    incr col
    grid [ttk::radiobutton $w.flags.yes$var -variable sHeaderFlags($var) -value yes -text $::tr(Yes)] -row $row -column $col
    incr col
    grid [ttk::radiobutton $w.flags.no$var -variable sHeaderFlags($var) -value no -text $::tr(No)] -row $row -column $col
    incr col
    grid [ttk::radiobutton $w.flags.both$var -variable sHeaderFlags($var) -value both -text $::tr(Both)] -row $row -column $col
    incr col -3
    incr row
    if {$row == 12} {
      set col 5
      set row 0
    }
  }
  grid columnconfigure $w.flags 4 -weight 1

  #TODO: ref_base should be used instead of curr_db
  set ::curr_db [sc_base current]
  foreach {tagname tagvalue} [sc_base extra $::curr_db] {
    if { $tagvalue ne "" && [regexp {flag([1-6])} $tagname -> i] } {
      $w.flags.lCustomFlag$i configure -text $tagvalue
    }
  }

  return "::search::headerGetOptions"
}

proc ::search::headerGetOptions {{cmd ""}} {
	if {$cmd eq "reset"} {
		::search::header::defaults
		return
	}

	::utils::history::AddEntry HeaderSearchWhite $::sWhite
	::utils::history::AddEntry HeaderSearchBlack $::sBlack
	::utils::history::AddEntry HeaderSearchEvent $::sEvent
	::utils::history::AddEntry HeaderSearchSite $::sSite

	set options {header}
	::search::headerPlayerOptions options -white -welo -black -belo

	set invert_col 0
	if {$::sIgnoreCol == "Yes" && [llength $options] > 1} { set invert_col 1 }

	::search::getSearchOptions options
	if {! $invert_col } {
		return [list $options]
	}

	set options2 {header}
	::search::headerPlayerOptions options2 -black -belo -white -welo
	::search::getSearchOptions options2
	return [list $options $options2]
}

proc ::search::getRange {var_min var_max cmd_min cmd_max} {
	if {[set $var_min] ne ""} {
		if {[set $var_max] ne ""} {
			return [list [set $var_min] [set $var_max]]
		}
		return [list [set $var_min] [subst $cmd_max]]
	} elseif {[set $var_max] ne ""} {
		return [list [subst $cmd_min] [set $var_max]]
	}
	return {}
}

proc ::search::headerPlayerOptions {dest_list white welo black belo} {
	upvar $dest_list options

	if {$::sWhite ne ""} { lappend options $white $::sWhite }

	if {$::sBlack ne ""} { lappend options $black $::sBlack	}

	set range [::search::getRange ::sWhiteEloMin ::sWhiteEloMax 0 "\[sc_info limit elo\]"]
	if {$range ne ""} { lappend options $welo $range }

	set range [::search::getRange ::sBlackEloMin ::sBlackEloMax 0 "\[sc_info limit elo\]"]
	if {$range ne ""} { lappend options $belo $range }
}

### Read values from header search dialog. Use empty string as "all"
proc ::search::getSearchOptions {dest_list} {
	upvar $dest_list search

	if {$::sTagName ne "" && $::sTagValue ne ""} {
		set value $::sTagValue
		if {[string match {"*"} $value] || [string match {'*'} $value]} {
			set value [string range $value 1 end-1]
		} else {
			if {[string index $value 0] ne "*"} { set value "*$value" }
			if {[string index $value end] ne "*"} { append value "*" }
		}
		set tag_pair [list "-tag_pair" $::sTagName $value]
		if {$::search::tagvalues::written_} { lappend tag_pair written }
		lappend search $tag_pair
	}

	if {$::sEvent ne ""} { lappend search "-event" $::sEvent }

	if {$::sSite ne ""} { lappend search "-site" $::sSite }

	if {$::sRound ne ""} { lappend search "-round" $::sRound }

	set range [::search::getRange ::sGnumMin ::sGnumMax 0 -1]
	if {$range ne ""} { lappend search "-gnum" $range }

	set range [::search::getRange ::sGlMin ::sGlMax 0 999]
	if {$range ne ""} { lappend search "-length" $range }

	set range [::search::getRange ::sDateMin ::sDateMax "1800.01.01" "\[sc_info limit year\].12.31"]
	if {$range ne ""} { lappend search "-date" $range }

	set range [::search::getRange ::sEventDateMin ::sEventDateMax "1800.01.01" "\[sc_info limit year\].12.31"]
	if {$range ne ""} { lappend search "-eventdate" $range }

	set range [::search::getRange ::sEloDiffMin ::sEloDiffMax "-\[sc_info limit elo\]" "\[sc_info limit elo\]"]
	if {$range ne ""} {
		lappend search "-delo" $range
		if {$::sIgnoreCol == "Yes"} {
			lassign $range elo_min elo_max
			lappend search "-delo|" [list [expr -1 * $elo_max] [expr -1 * $elo_min]]
		}
	}

	set range [::search::getRange ::sEcoMin ::sEcoMax A00 E99]
	if {$range ne ""} {
		lappend search "-eco" $range
		if {$::sEco eq "Yes"} { lappend search "-eco|" [list 0 0] }
	}
	if {$::sEco ne "Yes"} { lappend search "-eco!" [list 0 0] }

	set wtitles {}
	set btitles {}
	foreach i $::sTitleList {
	  if $::sTitles(w:$i) { lappend wtitles $i }
	  if $::sTitles(b:$i) { lappend btitles $i }
	}
	if {[llength $wtitles] != 8} { lappend search -wtitles $wtitles }
	if {[llength $btitles] != 8} { lappend search -btitles $btitles }

	if {$::sSideToMoveW eq "" || $::sSideToMoveB eq ""} {
		lappend search -toMove "$::sSideToMoveW$::sSideToMoveB"
	}

	if {$::sAnnotated} {
		lappend search "-n_comments!" "0"
		lappend search "-n_nags!|" "0"
		lappend search "-n_variations!|" "0"
	}

    if {! $::sVariantStd} { lappend search "-variant!" "std"}
    if {! $::sVariant960} { lappend search "-variant!" "960"}

    global sHeaderFlags
    global sResWin sResLoss sResDraw sResOther sPgntext

    set sPgnlist {}
    foreach i {1 2 3} {
      set temp [string trim $sPgntext($i)]
      if {$temp != ""} { lappend sPgnlist $temp }
    }

    set flagsYes ""
    set flagsNo ""
    set idx -1
    foreach i [ concat $::sHeaderFlagList $::sHeaderCustomFlagList ] {
        incr idx
        if {$i == "Comments"} { continue }
        if {$i == "Variations"} { continue }
        if {$i == "Annotations"} { continue }

        if  { $sHeaderFlags($i) == "yes" } {
            append flagsYes [lindex $::sHeaderFlagChars $idx]
        } elseif  { $sHeaderFlags($i) == "no" } {
            append flagsNo [lindex $::sHeaderFlagChars $idx]
        }
    }

    set results ""
    append results $sResWin $sResDraw $sResLoss $sResOther
    foreach { i j} { -result! results -flag flagsYes -flag! flagsNo -pgn sPgnlist} {
	if { [llength [set $j]] > 0 } {
	    lappend search $i [set $j]
	}
    }
    set fCounts(Variations) "-n_variations"
    set fCountsV(Variations) ""
    set fCounts(Comments) "-n_comments"
    set fCountsV(Comments) ""
    set fCounts(Annotations) "-n_nags"
    set fCountsV(Annotations) ""
    foreach i {"Variations" "Comments" "Annotations"} {
        if  { $sHeaderFlags($i) == "yes" } {
             append fCounts($i) "!"
             set fCountsV($i) "0"
	     lappend search $fCounts($i) $fCountsV($i)
        } elseif  { $sHeaderFlags($i) == "no" } {
             set fCountsV($i) "0"
	     lappend search $fCounts($i) $fCountsV($i)
        }
    }
}

###
### End of file: search.tcl

