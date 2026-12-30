# Copyright (C) 2026 Hugh Whelan
# SPDX-License-Identifier: GPL-2.0-or-later
#
# search/tagvalues.tcl: the values used for a PGN tag (above all Annotator),
# with the number of games of each one and how many of those have a written
# comment, and the same list for the ECO codes. Opened from the Header Search
# window.

namespace eval ::search::tagvalues {
  # Per list window: the tag, the databases it was read from and, for each
  # database, a dict {value {games written}}.
  variable tag_
  variable bases_
  variable counts_
  # The names of the ECO codes, a dict {code name}, per list of ECO codes.
  variable names_
  # The column and direction each kind of list is sorted by.
  variable sort_
  array set sort_ {tag {value -increasing} eco {value -increasing}}
  # The replacement text, and the last one that was filled in automatically.
  variable new_
  variable auto_
  # The number cell where the mouse button went down: {value column}, or "".
  variable pressed_
  # Whether the search being started from a list wants only the games with a
  # written comment. Read by ::search::getSearchOptions.
  variable written_ 0
}

# ::search::tagvalues::kind_ w
#   What the list window w shows: "tag" or "eco". The window may not exist yet:
#   the values are read before it is created.
proc ::search::tagvalues::kind_ {w} {
  return [expr {[string match "*.ecocodes" $w] ? "eco" : "tag"}]
}

# ::search::tagvalues::Open searchWnd ?kind?
#   Lists the values of the tag named in the Header Search window searchWnd, or
#   the ECO codes if kind is "eco", in the databases that window searches.
#   Databases of its target that are not open yet are opened, as a search would
#   do.
proc ::search::tagvalues::Open {searchWnd {kind tag}} {
  variable tag_
  variable bases_
  variable new_
  variable auto_

  set eco [expr {$kind eq "eco"}]
  set tag [expr {$eco ? "ECO" : [string trim $::sTagName]}]
  if {$tag eq ""} { return }
  lassign [::search::resolveTarget_ $searchWnd] bases failed
  ::search::reportOpenFailures_ $searchWnd $failed

  set w $searchWnd.[expr {$eco ? "ecocodes" : "tagvalues"}]
  destroy $w
  set tag_($w) $tag
  set bases_($w) $bases
  set new_($w) ""
  set auto_($w) ""
  if {![::search::tagvalues::read_ $w] || ![winfo exists $searchWnd]} { return }
  if {![dict size [::search::tagvalues::totals_ $w]]} {
    tk_messageBox -parent $searchWnd -type ok -icon info \
        -title [::tr HeaderSearch] -message [format [::tr TagValuesNone] $tag]
    return
  }

  ::win::createDialog $w
  catch { wm transient $w $searchWnd }
  ::setTitle $w [expr {$eco ? [::tr ECOCode] : "[::tr PgnTag]: $tag"}]

  ttk::frame $w.list
  set columns [expr {$eco ? {value name games} : {value games written}}]
  ttk::treeview $w.list.tree -columns $columns -show headings \
      -selectmode extended -height 18
  $w.list.tree column games -width 90 -anchor e -stretch 0
  if {$eco} {
    $w.list.tree column value -width 110 -anchor w -stretch 0
    $w.list.tree column name -width 340 -anchor w
  } else {
    $w.list.tree column value -width 340 -anchor w
    $w.list.tree column written -width 120 -anchor e -stretch 0
  }
  foreach col $columns {
    $w.list.tree heading $col -command [list ::search::tagvalues::sortBy_ $w $col]
  }
  autoscrollBars y $w.list $w.list.tree
  ttk::label $w.total -anchor w

  if {!$eco} {
    ttk::frame $w.replace
    ttk::label $w.replace.with -text "[::tr NameEditReplace] [::tr NameEditWith]:"
    ttk::combobox $w.replace.new -textvariable ::search::tagvalues::new_($w)
    ttk::button $w.replace.do -text [::tr NameEditReplace] \
        -command [list ::search::tagvalues::replace_ $w]
    ::utils::tooltip::Set $w.replace.new [::tr TagValuesReplaceTip]
    pack $w.replace.with -side left
    pack $w.replace.do -side right -padx {5 0}
    pack $w.replace.new -side left -fill x -expand 1 -padx {5 0}
    bind $w.replace.new <Return> [list $w.replace.do invoke]
  }

  ttk::frame $w.buttons
  ttk::button $w.buttons.search -text [::tr Search] \
      -command [list ::search::tagvalues::search_ $w]
  ttk::button $w.buttons.close -text [::tr Close] -command [list destroy $w]
  packdlgbuttons $w.buttons.close $w.buttons.search

  grid $w.list -sticky news
  grid $w.total -sticky we -pady 5
  if {!$eco} { grid $w.replace -sticky we }
  grid $w.buttons -sticky we
  grid rowconfigure $w 0 -weight 1
  grid columnconfigure $w 0 -weight 1

  bind $w.list.tree <<TreeviewSelect>> [list ::search::tagvalues::selected_ $w]
  bind $w.list.tree <Double-ButtonRelease-1> [list apply {{w x y} {
    # The first click on a number has already searched.
    if {[$w.list.tree identify region $x $y] eq "cell" &&
        [$w.list.tree column [$w.list.tree identify column $x $y] -id] in {value name}} {
      ::search::tagvalues::search_ $w
    }
  }} $w %x %y]
  bind $w.list.tree <ButtonPress-1> [list apply {{w x y} {
    set ::search::tagvalues::pressed_($w) [::search::tagvalues::numberAt_ $w $x $y]
  }} $w %x %y]
  # Ctrl (Command on a Mac) and Shift only extend the selection, wherever the
  # row is clicked.
  foreach event {<<ToggleSelection>> <Shift-ButtonPress-1>} {
    bind $w.list.tree $event [list set ::search::tagvalues::pressed_($w) ""]
  }
  bind $w.list.tree <ButtonRelease-1> [list ::search::tagvalues::clicked_ $w %x %y]
  bind $w.list.tree <Motion> [list apply {{w x y} {
    set cursor [expr {[::search::tagvalues::numberAt_ $w $x $y] ne "" ? "hand2" : ""}]
    if {[$w.list.tree cget -cursor] ne $cursor} {
      $w.list.tree configure -cursor $cursor
    }
  }} $w %x %y]
  bind $w.list.tree <Return> [list $w.buttons.search invoke]
  bind $w <Escape> [list destroy $w]
  bind $w <Destroy> [list apply {{w widget} {
    if {$w ne $widget} { return }
    foreach arr {tag_ bases_ counts_ names_ new_ auto_ pressed_} {
      unset -nocomplain ::search::tagvalues::${arr}($w)
    }
  }} $w %W]

  bind $searchWnd <<SearchTargetChanged>> \
      [list ::search::tagvalues::targetChanged_ $searchWnd]

  ::search::tagvalues::fill_ $w
  focus $w.list.tree
}

# ::search::tagvalues::targetChanged_ searchWnd
#   Closes the lists of a Header Search window that now searches other
#   databases: their numbers would not be the games a click finds, and a
#   replacement would change databases that are no longer chosen.
proc ::search::tagvalues::targetChanged_ {searchWnd} {
  variable bases_
  foreach w [list $searchWnd.tagvalues $searchWnd.ecocodes] {
    if {[winfo exists $w] && [lsort $bases_($w)] ne [lsort $::search::dbase_($searchWnd)]} {
      destroy $w
    }
  }
}

# ::search::tagvalues::read_ w
#   Reads the values from the databases. Returns 0, leaving the previous ones,
#   if it was cancelled or failed.
proc ::search::tagvalues::read_ {w} {
  variable tag_
  variable bases_
  variable counts_
  variable names_
  set counts {}
  foreach base $bases_($w) {
    if {![sc_base inUse $base]} { continue }
    if {[::search::tagvalues::kind_ $w] eq "eco"} {
      dict set counts $base [::search::tagvalues::ecoCounts_ $base]
      continue
    }
    progressWindow "scidCommunity" "[::tr PgnTag]: $tag_($w)..." [::tr Cancel]
    set err [catch {sc_base tagvalues $base $tag_($w)} result]
    set code $::errorCode
    closeProgressWindow
    if {$err} {
      if {$code != $::ERROR::UserCancel} { ERROR::MessageBox }
      return 0
    }
    set values {}
    foreach {value games written} $result {
      dict set values $value [list $games $written]
    }
    dict set counts $base $values
  }
  set counts_($w) $counts
  if {[::search::tagvalues::kind_ $w] eq "eco"} {
    set names_($w) [::search::tagvalues::ecoNames_]
  }
  return 1
}

# ::search::tagvalues::ecoNames_
#   A dict {code name} with the name that the loaded ECO file gives first to
#   each code, normally its main line. Empty if no ECO file is loaded.
proc ::search::tagvalues::ecoNames_ {} {
  set names {}
  foreach letter {A B C D E} {
    for {set i 0} {$i < 10} {incr i} {
      # Asked for two characters, the summary has only the first line of each
      # group of lines with the same code. A code can have more than one group.
      foreach line [split [sc_eco summary $letter$i 0] "\n"] {
        if {[regexp {^([A-E]\d\d)\w*\s+\[([^\]]*)\]} $line -> code name] &&
            ![dict exists $names $code]} {
          dict set names $code $name
        }
      }
    }
  }
  return $names
}

# ::search::tagvalues::ecoCounts_ base
#   The ECO codes used in a database, as a dict {code {games written}} like the
#   one of a tag; games with text are not counted. A code includes its
#   scidCommunity extensions: B12 also counts the games classified as B12i.
proc ::search::tagvalues::ecoCounts_ {base} {
  set values {}
  foreach letter {A B C D E} {
    for {set i 0} {$i < 100} {incr i} {
      set code [format "%s%02d" $letter $i]
      set games [lindex [sc_base stats $base eco $code] 0]
      if {$games > 0} { dict set values $code [list $games 0] }
    }
  }
  return $values
}

# ::search::tagvalues::totals_ w
#   A dict {value {games written}} that adds up the databases.
proc ::search::tagvalues::totals_ {w} {
  variable counts_
  set totals {}
  dict for {base values} $counts_($w) {
    dict for {value count} $values {
      lassign $count games written
      if {[dict exists $totals $value]} {
        lassign [dict get $totals $value] g t
        incr games $g
        incr written $t
      }
      dict set totals $value [list $games $written]
    }
  }
  return $totals
}

proc ::search::tagvalues::fill_ {w} {
  variable tag_
  variable names_
  variable sort_
  set tree $w.list.tree
  set kind [::search::tagvalues::kind_ $w]
  set columns [$tree cget -columns]
  $tree delete [$tree children {}]

  # The place of each column in a row.
  set index [dict create value 0 games 1 written 2 name 3]
  set rows {}
  set games 0
  dict for {value count} [::search::tagvalues::totals_ $w] {
    set name ""
    if {$kind eq "eco" && [dict exists $names_($w) $value]} {
      set name [dict get $names_($w) $value]
    }
    lappend rows [list $value {*}$count $name]
    incr games [lindex $count 0]
  }
  lassign $sort_($kind) col direction
  set rows [lsort -dictionary -index 0 $rows]
  set order [expr {$col in {value name} ? "-dictionary" : "-integer"}]
  set rows [lsort $order $direction -index [dict get $index $col] $rows]
  foreach row $rows {
    set cells {}
    foreach c $columns {
      set cell [lindex $row [dict get $index $c]]
      lappend cells [expr {$c in {games written} ? [::utils::thousands $cell] : $cell}]
    }
    $tree insert {} end -values $cells
  }

  set arrow [expr {$direction eq "-increasing" ? "\u25b2" : "\u25bc"}]
  set title(value) $tag_($w)
  if {$kind eq "eco"} {
    set title(value) [::tr ECOCode]
  } elseif {[string equal -nocase $title(value) "Annotator"]} {
    set title(value) [::tr Annotator]
  }
  set title(name) [::tr Opening]
  set title(games) [::tr DBColumnGames]
  set title(written) [::tr TagValuesWritten]
  append title($col) " $arrow"
  foreach c $columns { $tree heading $c -text $title($c) }
  set total [expr {$kind eq "eco" ? "EcoCodesTotal" : "TagValuesTotal"}]
  $w.total configure -text [format [::tr $total] \
      [::utils::thousands [llength $rows]] [::utils::thousands $games]]
  ::search::tagvalues::selected_ $w
}

# ::search::tagvalues::sortBy_ w col
#   A second click on a heading reverses the order. The numbers start with the
#   largest.
proc ::search::tagvalues::sortBy_ {w col} {
  variable sort_
  set kind [::search::tagvalues::kind_ $w]
  lassign $sort_($kind) oldCol direction
  if {$col eq $oldCol} {
    set direction [expr {$direction eq "-increasing" ? "-decreasing" : "-increasing"}]
  } else {
    set direction [expr {$col in {value name} ? "-increasing" : "-decreasing"}]
  }
  set sort_($kind) [list $col $direction]
  set selected [::search::tagvalues::selection_ $w]
  ::search::tagvalues::fill_ $w
  ::search::tagvalues::select_ $w $selected
}

# ::search::tagvalues::selection_ w
#   The selected values.
proc ::search::tagvalues::selection_ {w} {
  set values {}
  foreach item [$w.list.tree selection] {
    lappend values [lindex [$w.list.tree item $item -values] 0]
  }
  return $values
}

proc ::search::tagvalues::select_ {w values} {
  set tree $w.list.tree
  set items {}
  foreach item [$tree children {}] {
    if {[lindex [$tree item $item -values] 0] in $values} { lappend items $item }
  }
  $tree selection set $items
  if {[llength $items]} { $tree see [lindex $items 0] }
}

# ::search::tagvalues::selected_ w
#   After the selection changed: proposes the most used of the selected values
#   as the replacement, unless the user has typed another one. A list of ECO
#   codes has no replacement.
proc ::search::tagvalues::selected_ {w} {
  variable new_
  variable auto_
  set values [::search::tagvalues::selection_ $w]
  set totals [::search::tagvalues::totals_ $w]
  if {[::search::tagvalues::kind_ $w] eq "eco"} {
    set range [::search::tagvalues::ecoRange_ $values [dict keys $totals]]
    $w.buttons.search state [expr {$range ne "" ? "!disabled" : "disabled"}]
    return
  }
  set best ""
  foreach value $values {
    set games [lindex [dict get $totals $value] 0]
    if {$best eq "" || $games > $most} {
      set best $value
      set most $games
    }
  }
  $w.replace.new configure -values $values
  if {$new_($w) eq $auto_($w)} {
    set new_($w) $best
    set auto_($w) $best
  }
  $w.buttons.search state [expr {[llength $values] == 1 ? "!disabled" : "disabled"}]
  $w.replace.do state [expr {[llength $values] ? "!disabled" : "disabled"}]
}

# ::search::tagvalues::ecoRange_ selected used
#   The first and the last of the selected ECO codes, or "" if a search from one
#   to the other would also find games with a used code that is not selected.
proc ::search::tagvalues::ecoRange_ {selected used} {
  if {![llength $selected]} { return "" }
  set selected [lsort $selected]
  set used [lsort $used]
  set first [lindex $selected 0]
  set last [lindex $selected end]
  set between [lrange $used [lsearch -exact $used $first] [lsearch -exact $used $last]]
  return [expr {$between eq $selected ? [list $first $last] : ""}]
}

# ::search::tagvalues::numberAt_ w x y
#   The number under the mouse, as {value column}, or "" when there is none or
#   it is zero.
proc ::search::tagvalues::numberAt_ {w x y} {
  set tree $w.list.tree
  if {[$tree identify region $x $y] ne "cell"} { return "" }
  set col [$tree column [$tree identify column $x $y] -id]
  if {$col ni {games written}} { return "" }
  set item [$tree identify item $x $y]
  if {[$tree set $item $col] eq "0"} { return "" }
  return [list [$tree set $item value] $col]
}

# ::search::tagvalues::clicked_ w x y
#   After a click on a number: finds the games it counts.
proc ::search::tagvalues::clicked_ {w x y} {
  variable pressed_
  set number [::search::tagvalues::numberAt_ $w $x $y]
  if {$number eq "" || ![info exists pressed_($w)] || $number ne $pressed_($w)} { return }
  set pressed_($w) ""
  lassign $number value col
  ::search::tagvalues::select_ $w [list $value]
  ::search::tagvalues::search_ $w [expr {$col eq "written"}]
}

# ::search::tagvalues::search_ w ?written?
#   Runs the Header Search with the selected value, and with whatever else its
#   window has filled in. The quotes ask for that value alone, not for the
#   values that contain it (see ::search::getSearchOptions). With written, only
#   the games with a written comment are found.
#   In a list of ECO codes, consecutive ones can be searched together.
proc ::search::tagvalues::search_ {w {written 0}} {
  variable tag_
  variable written_
  set values [::search::tagvalues::selection_ $w]
  if {[::search::tagvalues::kind_ $w] eq "eco"} {
    set range [::search::tagvalues::ecoRange_ $values \
        [dict keys [::search::tagvalues::totals_ $w]]]
    if {$range eq ""} { return }
    lassign $range ::sEcoMin ::sEcoMax
    # Otherwise the search adds the games without a code.
    set ::sEco No
  } else {
    if {[llength $values] != 1} { return }
    set ::sTagName $tag_($w)
    set ::sTagValue "\"[lindex $values 0]\""
  }
  set written_ $written
  try {
    [winfo parent $w].buttons.search invoke
  } finally {
    set written_ 0
  }
}

# ::search::tagvalues::replace_ w
#   Replaces the selected values with the text of the entry in every game of
#   the listed databases, after a confirmation.
proc ::search::tagvalues::replace_ {w} {
  variable tag_
  variable counts_
  variable new_
  variable auto_
  set new [string trim $new_($w)]
  set old {}
  foreach value [::search::tagvalues::selection_ $w] {
    if {$value ne $new} { lappend old $value }
  }
  if {$new eq "" || ![llength $old]} { return }

  set games 0
  set targets {}
  set readOnly {}
  dict for {base values} $counts_($w) {
    set n 0
    foreach value $old {
      if {[dict exists $values $value]} { incr n [lindex [dict get $values $value] 0] }
    }
    if {$n == 0 || ![sc_base inUse $base]} { continue }
    if {[sc_base isReadOnly $base]} {
      lappend readOnly [::search::databaseName_ $base]
    } else {
      lappend targets $base
      incr games $n
    }
  }
  if {[llength $readOnly]} {
    tk_messageBox -parent $w -type ok -icon warning -title [::tr NameEditReplace] \
        -message "[join $readOnly \n]\n\n[::tr ErrReadOnly]"
  }
  if {![llength $targets]} { return }
  set answer [tk_messageBox -parent $w -type yesno -icon question \
      -title [::tr NameEditReplace] \
      -message [format [::tr TagValuesConfirm] $tag_($w) [::utils::thousands $games] $new] \
      -detail [join $old \n]]
  if {$answer ne "yes"} { return }

  foreach base $targets {
    progressWindow "scidCommunity" "[::tr NameEditReplace]: $tag_($w)..." [::tr Stop]
    set err [catch {sc_base tagreplace $base $tag_($w) $new {*}$old} result]
    set code $::errorCode
    closeProgressWindow
    if {$err && $code != $::ERROR::UserCancel} { ERROR::MessageBox }
    ::notify::DatabaseModified $base
    if {$err} { break }
  }
  ::notify::GameChanged

  if {![winfo exists $w] || ![::search::tagvalues::read_ $w]} { return }
  set new_($w) ""
  set auto_($w) ""
  ::search::tagvalues::fill_ $w
  ::search::tagvalues::select_ $w [list $new]
}
