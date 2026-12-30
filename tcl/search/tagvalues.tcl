# Copyright (C) 2026 Hugh Whelan
# SPDX-License-Identifier: GPL-2.0-or-later
#
# search/tagvalues.tcl: the values used for a PGN tag (above all Annotator),
# with the number of games of each one and how many of those have a written
# comment. Opened from the Header Search window.

namespace eval ::search::tagvalues {
  # Per list window: the tag, the databases it was read from and, for each
  # database, a dict {value {games written}}.
  variable tag_
  variable bases_
  variable counts_
  # The column and direction the list is sorted by.
  variable sort_ {value -increasing}
  # The replacement text, and the last one that was filled in automatically.
  variable new_
  variable auto_
}

# ::search::tagvalues::Open searchWnd
#   Lists the values of the tag named in the Header Search window searchWnd, in
#   the databases that window searches. Databases of its target that are not
#   open yet are opened, as a search would do.
proc ::search::tagvalues::Open {searchWnd} {
  variable tag_
  variable bases_
  variable new_
  variable auto_

  set tag [string trim $::sTagName]
  if {$tag eq ""} { return }
  lassign [::search::resolveTarget_ $searchWnd] bases failed
  ::search::reportOpenFailures_ $searchWnd $failed

  set w $searchWnd.tagvalues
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
  ::setTitle $w "[::tr PgnTag]: $tag"

  ttk::frame $w.list
  ttk::treeview $w.list.tree -columns {value games written} -show headings \
      -selectmode extended -height 18
  $w.list.tree column value -width 340 -anchor w
  $w.list.tree column games -width 90 -anchor e -stretch 0
  $w.list.tree column written -width 120 -anchor e -stretch 0
  foreach col {value games written} {
    $w.list.tree heading $col -command [list ::search::tagvalues::sortBy_ $w $col]
  }
  autoscrollBars y $w.list $w.list.tree
  ttk::label $w.total -anchor w

  ttk::frame $w.replace
  ttk::label $w.replace.with -text "[::tr NameEditReplace] [::tr NameEditWith]:"
  ttk::combobox $w.replace.new -textvariable ::search::tagvalues::new_($w)
  ttk::button $w.replace.do -text [::tr NameEditReplace] \
      -command [list ::search::tagvalues::replace_ $w]
  ::utils::tooltip::Set $w.replace.new [::tr TagValuesReplaceTip]
  pack $w.replace.with -side left
  pack $w.replace.do -side right -padx {5 0}
  pack $w.replace.new -side left -fill x -expand 1 -padx {5 0}

  ttk::frame $w.buttons
  ttk::button $w.buttons.search -text [::tr Search] \
      -command [list ::search::tagvalues::search_ $w]
  ttk::button $w.buttons.close -text [::tr Close] -command [list destroy $w]
  packdlgbuttons $w.buttons.close $w.buttons.search

  grid $w.list -sticky news
  grid $w.total -sticky we -pady 5
  grid $w.replace -sticky we
  grid $w.buttons -sticky we
  grid rowconfigure $w 0 -weight 1
  grid columnconfigure $w 0 -weight 1

  bind $w.list.tree <<TreeviewSelect>> [list ::search::tagvalues::selected_ $w]
  bind $w.list.tree <Double-ButtonRelease-1> [list apply {{w x y} {
    if {[$w.list.tree identify region $x $y] eq "cell"} {
      ::search::tagvalues::search_ $w
    }
  }} $w %x %y]
  bind $w.list.tree <Return> [list $w.buttons.search invoke]
  bind $w.replace.new <Return> [list $w.replace.do invoke]
  bind $w <Escape> [list destroy $w]
  bind $w <Destroy> [list apply {{w widget} {
    if {$w ne $widget} { return }
    foreach arr {tag_ bases_ counts_ new_ auto_} {
      unset -nocomplain ::search::tagvalues::${arr}($w)
    }
  }} $w %W]

  ::search::tagvalues::fill_ $w
  focus $w.list.tree
}

# ::search::tagvalues::read_ w
#   Reads the values from the databases. Returns 0, leaving the previous ones,
#   if it was cancelled or failed.
proc ::search::tagvalues::read_ {w} {
  variable tag_
  variable bases_
  variable counts_
  set counts {}
  foreach base $bases_($w) {
    if {![sc_base inUse $base]} { continue }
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
  return 1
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
  variable sort_
  set tree $w.list.tree
  $tree delete [$tree children {}]

  set rows {}
  set games 0
  dict for {value count} [::search::tagvalues::totals_ $w] {
    lappend rows [list $value {*}$count]
    incr games [lindex $count 0]
  }
  lassign $sort_ col direction
  set rows [lsort -dictionary -index 0 $rows]
  if {$col ne "value"} {
    set index [expr {$col eq "games" ? 1 : 2}]
    set rows [lsort -integer $direction -index $index $rows]
  } elseif {$direction eq "-decreasing"} {
    set rows [lreverse $rows]
  }
  foreach row $rows {
    lassign $row value n written
    $tree insert {} end -values [list $value [::utils::thousands $n] \
        [::utils::thousands $written]]
  }

  set arrow [expr {$direction eq "-increasing" ? "\u25b2" : "\u25bc"}]
  set title(value) $tag_($w)
  if {[string equal -nocase $title(value) "Annotator"]} {
    set title(value) [::tr Annotator]
  }
  set title(games) [::tr DBColumnGames]
  set title(written) [::tr TagValuesWritten]
  append title($col) " $arrow"
  foreach c {value games written} { $tree heading $c -text $title($c) }
  $w.total configure -text [format [::tr TagValuesTotal] \
      [::utils::thousands [llength $rows]] [::utils::thousands $games]]
  ::search::tagvalues::selected_ $w
}

# ::search::tagvalues::sortBy_ w col
#   A second click on a heading reverses the order. The numbers start with the
#   largest.
proc ::search::tagvalues::sortBy_ {w col} {
  variable sort_
  lassign $sort_ oldCol direction
  if {$col eq $oldCol} {
    set direction [expr {$direction eq "-increasing" ? "-decreasing" : "-increasing"}]
  } else {
    set direction [expr {$col eq "value" ? "-increasing" : "-decreasing"}]
  }
  set sort_ [list $col $direction]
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
#   as the replacement, unless the user has typed another one.
proc ::search::tagvalues::selected_ {w} {
  variable new_
  variable auto_
  set values [::search::tagvalues::selection_ $w]
  set totals [::search::tagvalues::totals_ $w]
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

# ::search::tagvalues::search_ w
#   Runs the Header Search with the selected value, and with whatever else its
#   window has filled in. The quotes ask for that value alone, not for the
#   values that contain it (see ::search::getSearchOptions).
proc ::search::tagvalues::search_ {w} {
  variable tag_
  set values [::search::tagvalues::selection_ $w]
  if {[llength $values] != 1} { return }
  set ::sTagName $tag_($w)
  set ::sTagValue "\"[lindex $values 0]\""
  [winfo parent $w].buttons.search invoke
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
