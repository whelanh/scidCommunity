###
### search.tcl: Search routines for Scid.
###

namespace eval ::search {}
namespace eval ::search::filter {}

# searchType: set to Header or Material in a SearchOptions file
set searchType 0

# Per-window search state. dbase_ and filter_ are the database and filter the
# window applies its result to; filterOp_ is how the result combines with it,
# and invert_ whether the search about to run is complemented.
# The remaining arrays name the widgets a run drives, so the window builders
# and the run helper agree on them without passing paths around.
array set ::search::dbase_ {}
array set ::search::target_ {}
array set ::search::filter_ {}
array set ::search::filterOp_ {}
array set ::search::invert_ {}
array set ::search::labelWidget_ {}
array set ::search::barWidget_ {}
array set ::search::barWidth_ {}
array set ::search::stopWidget_ {}
array set ::search::hideWidgets_ {}
array set ::search::atRest_ {}

# The state a widget was in before a run hid it, so it can be put back where
# and how it was (see ::search::unplace_ / ::search::replace_).
array set ::search::placement_ {}

# The message and error code of the last failed search in a window, for a window
# that reports failures itself (::search::runAll_ -quiet).
array set ::search::error_ {}
array set ::search::errorCode_ {}

# A window whose label says something other than the filter operation (the
# Comments window) registers here the command that rewrites it.
array set ::search::describe_ {}

# Whether search windows stay above the main window: transient to it and a
# dialog. Turning it off leaves them normal peer windows for tiling window
# managers that float transients.
if {[llength [info commands ::options.store]]} {
  ::options.store ::search::keepAbove 1
  # Whether a search window closes itself after a successful search that
  # presented a result: off by default, so the window stays open for the next
  # search. When on it closes whatever the target: one database or a set.
  ::options.store ::search::closeAfterSearch 0
}

# ::search::keepAboveWindow w
#   Applies the keep-above preference to a search window: transient to the main
#   window and -type dialog so it stays above the board, or stripped to a
#   normal peer window when the reader turned the preference off.
proc ::search::keepAboveWindow {w} {
  if {$::search::keepAbove} {
    catch { wm transient $w . }
    catch { wm attributes $w -type dialog }
  } else {
    catch { wm transient $w {} }
    catch { wm attributes $w -type normal }
  }
  return
}

# ::search::keepAboveApply
#   Applies the keep-above preference to the search windows already open, so
#   the switch on the Search preferences page acts on the windows the reader
#   has in front of it rather than only on the next one opened. Every search
#   window registers in ::search::dbase_ (the target frame's own bookkeeping),
#   and forget_ drops the entry when its window is destroyed.
proc ::search::keepAboveApply {} {
  foreach w [array names ::search::dbase_] {
    if {[winfo exists $w]} { ::search::keepAboveWindow $w }
  }
  return
}


# search::filter::reset
# TODO: remove this function
proc ::search::filter::reset {} {
  ::windows::gamelist::FilterReset "" [sc_base current]
}

proc ::search::filter::resetAll {} {
  foreach db [sc_base list] {
    ::windows::gamelist::FilterReset "" $db
  }
}

# ::search::forget_ w
#   Drops everything a window registered here, when the window is destroyed.
#   Without it the arrays keep an entry for a window that no longer exists, and
#   the next ::notify::DatabaseModified calls ::search::refresh_ on it.
proc ::search::forget_ {w} {
  foreach arr {dbase_ target_ filter_ filterOp_ invert_ labelWidget_ barWidget_ barWidth_ \
      stopWidget_ hideWidgets_ atRest_ describe_ error_ errorCode_} {
    set name [format "::search::%s" $arr]
    if {[array exists $name]} {
      unset -nocomplain ${name}($w)
    }
  }
}

# ::search::addTargetFrame
#
#   Builds the two widgets that say what a search runs on: the database
#   selector and the AND/OR/IGNORE row that combines the result with that
#   database's filter. Every search dialog builds them here, so "which
#   database" and "combined how" behave the same everywhere.
#
#   The widgets are created but not placed: the caller lays them out in its own
#   window. Options:
#     -base id      database the selector starts on (default: the current one)
#     -all 0|1      offer "All open databases" in the selector
#     -filterOp 0|1 build the filter operation row (a read-only search has no
#                   result to combine, so it passes 0)
#     -small 0|1    use the small button styles
proc ::search::addTargetFrame {w args} {
  array set o {-base "" -all 0 -filterOp 1 -small 0 -ownBase 0}
  array set o $args

  if {![info exists ::search::target_($w)]} {
    # A window opened over one database still searches inside the view the
    # reader is working in when that database is one of the view's: starting it
    # from the database alone would turn every search into a new view beside the
    # one on screen.
    set sticky ""
    catch { set sticky [::dbselect::LastOrDefault] }
    set fromView 0
    # A window that was opened over one database and its filter - a game list's
    # board search - searches that database over that filter, whatever view the
    # reader last used: taking the view instead runs the search over every database
    # of the view and drops the list's own filter.
    if {!$o(-ownBase) && $o(-base) ne "" && [dict exists $sticky id] &&
        [dict get $sticky id] ne ""} {
      set basePath [::dbselect::PathOf $o(-base)]
      foreach path [dict get $sticky paths] {
        if {$path eq $basePath} { set fromView 1; break }
      }
    }
    if {$fromView} {
      set ::search::target_($w) $sticky
    } elseif {$o(-base) ne ""} {
      set ::search::target_($w) [dict create kind databases \
          paths [list [::dbselect::PathOf $o(-base)]]]
    } else {
      set ::search::target_($w) $sticky
    }
  }
  if {![info exists ::search::filterOp_($w)]} {
    set ::search::filterOp_($w) reset
  }

  ttk::frame $w.refdb
  ttk::button $w.refdb.choose -text "[::tr SelectDatabases]\u2026" \
      -command [list ::search::ChooseTarget_ $w]
  ttk::label $w.refdb.summary -anchor w \
      -text [::search::targetDescription_ $w]
  grid $w.refdb.choose -row 0 -column 0 -sticky w
  grid $w.refdb.summary -row 0 -column 1 -sticky w -padx {6 0}
  grid columnconfigure $w.refdb 1 -weight 1
  set ::search::dbase_($w) [::search::openMembers_ $w]
  trace add variable ::search::dbase_($w) write ::search::use_dbfilter_
  set ::search::filter_($w) dbfilter
  bind $w <Destroy> [list ::search::forget_ $w]
  # That first assignment happens before the trace exists, and the window makes
  # its "new filter" button after this frame: set that button once the window
  # has finished building, or a window that opens on a remembered selection of
  # several databases would offer a list it cannot fill.
  after idle [list ::search::use_dbfilter_ "" $w]

  if {$o(-filterOp)} {
    set regular TRadiobutton
    set bold Bold.TRadiobutton
    set check TCheckbutton
    if {$o(-small)} {
      set regular Small.TRadiobutton
      set bold SmallBold.TRadiobutton
      set check Small.TCheckbutton
    }

    ttk::labelframe $w.filterOp -text [::tr FilterOperation]
    ttk::radiobutton $w.filterOp.and -textvar ::tr(FilterAnd) \
        -variable ::search::filterOp_($w) -value and -style $regular
    ttk::radiobutton $w.filterOp.or -textvar ::tr(FilterOr) \
        -variable ::search::filterOp_($w) -value or -style $regular
    ttk::radiobutton $w.filterOp.reset -textvar ::tr(FilterIgnore) \
        -variable ::search::filterOp_($w) -value reset -style $regular
    # Inverting is not a fourth operation: it complements the match this search
    # makes before the result is joined, so it is a toggle beside the three and
    # not a way of combining anything. The run clears it (see ::search::runAll_):
    # it belongs to the search about to happen, never to the window.
    if {![info exists ::search::invert_($w)]} {
      set ::search::invert_($w) 0
    }
    ttk::separator $w.filterOp.sep -orient vertical
    ttk::checkbutton $w.filterOp.invert -text "\u00ac [::tr FilterInvert]" \
        -variable ::search::invert_($w) -onvalue 1 -offvalue 0 -style $check
    # One row, and the toggle at its right end: it modifies the operation the
    # radios choose, so it belongs with them, but it is not one of them and the
    # row must not grow a second line to say so.
    grid $w.filterOp.and -row 0 -column 0 -ipadx 8
    grid $w.filterOp.or -row 0 -column 1 -ipadx 8
    grid $w.filterOp.reset -row 0 -column 2 -ipadx 8
    grid $w.filterOp.sep -row 0 -column 3 -padx {6 2} -sticky ns
    grid $w.filterOp.invert -row 0 -column 4 -ipadx 4 -sticky w
    grid columnconfigure $w.filterOp 4 -weight 1
    # A search without a database selector still needs a label for progress
    # and result text; the filter operation frame is the natural one.
    set ::search::labelWidget_($w) $w.filterOp
  }
}

# ::search::ChooseTarget_ w
#   Opens the database selector on the window's current target. The selector
#   writes the selection itself and calls back when OK is pressed, so the window
#   redraws after the choice, not before it - and a cancel changes nothing.
proc ::search::ChooseTarget_ {w} {
  ::dbselect::Open ::search::target_($w) -parent $w \
      -command [list ::search::targetChanged_ $w]
}

# ::search::targetPaths_ w
#   The files the window would search: the selection, resolved to paths. A
#   database that is not open is still in the list; the run opens it.
proc ::search::targetPaths_ {w} {
  if {[info exists ::search::target_($w)]} {
    return [dict get $::search::target_($w) paths]
  }
  return {}
}

# ::search::openMembers_ w
#   The handles of the target's databases that are open right now.
proc ::search::openMembers_ {w} {
  set ids {}
  foreach path [::search::targetPaths_ $w] {
    set base [::dbselect::HandleForPath $path]
    if {$base > 0} { lappend ids $base }
  }
  return $ids
}

# ::search::targetChanged_ w
#   After the selection changed: reopen the member list, say what it is,
#   refresh the filter label, and tell the windows opened from this one.
proc ::search::targetChanged_ {w} {
  set ::search::dbase_($w) [::search::openMembers_ $w]
  if {[winfo exists $w.refdb.summary]} {
    $w.refdb.summary configure -text [::search::targetDescription_ $w]
  }
  ::search::refresh_ $w
  if {[winfo exists $w]} { event generate $w <<SearchTargetChanged>> }
}

# ::search::targetDescription_ w
#   What the window searches, in words: a set names itself the way its view
#   does, a selection is described by the databases it holds.
proc ::search::targetDescription_ {w} {
  if {![info exists ::search::target_($w)]} { return "" }
  set id [::search::targetSet_ $w]
  if {$id ne ""} {
    set name ""
    catch { set name [::searchsets::Name $id] }
    if {$name ne ""} { return $name }
  }
  return [::dbselect::Summary $::search::target_($w)]
}

# ::search::resolveTarget_ w
#   The handles to search, opening the databases of the target that are not open
#   yet. Returns {ids failed}; opening changes the window's summary and member
#   list, so both are refreshed first.
proc ::search::resolveTarget_ {w} {
  set before $::search::dbase_($w)
  set resolved [::dbselect::Resolve $::search::target_($w)]
  set ids [dict get $resolved ids]
  set failed [dict get $resolved failed]
  # Only when an open changed the member list: a run that opens nothing must not
  # rewrite the window's label or re-read filters.
  if {$ids ne $before} { ::search::targetChanged_ $w }
  return [list $ids $failed]
}

# ::search::reportOpenFailures_ w failed
#   Say which databases a run could not open. They are skipped, not fatal: the
#   rest of the target is searched.
proc ::search::reportOpenFailures_ {w failed} {
  if {![llength $failed]} { return }
  if {![winfo exists $w]} { return }
  set names {}
  foreach path $failed { lappend names [file tail $path] }
  tk_messageBox -parent $w -type ok -icon warning \
      -title [::tr Search] \
      -message [format [::tr DBSelectFailedOpen] [llength $failed] [join $names ", "]]
}

# ::search::addProgressFrame
#
#   Builds the progress bar and the Stop button every search shows while it
#   runs, and registers them with the window. Options:
#     -width N     bar width in pixels (the default 300 fits a form dialog)
#     -hide list   widgets hidden while a search runs
#     -atRest keep|hide
#                  keep leaves the bar in place at rest, with Stop disabled:
#                  a dialog whose size must not change during a search does
#                  that. hide takes both out of the window, as the form dialogs
#                  do.
#   The caller places both widgets in its own window.
proc ::search::addProgressFrame {w bar stop args} {
  array set o {-width 300 -hide {} -atRest hide}
  array set o $args

  canvas $bar -width $o(-width) -height 20 -bg white -relief solid \
      -border 1 -highlightthickness 0
  $bar create rectangle 0 0 0 0 -fill blue -outline blue -tags bar
  $bar create text [expr {$o(-width) - 5}] 10 -anchor e -font font_Regular \
      -tags time -text "0:00 / 0:00"
  ttk::button $stop -text [::tr Stop] -command progressBarCancel

  set ::search::barWidget_($w) $bar
  set ::search::barWidth_($w) [expr {$o(-width) + 1}]
  set ::search::stopWidget_($w) $stop
  set ::search::hideWidgets_($w) $o(-hide)
  set ::search::atRest_($w) $o(-atRest)
}

# ::search::unplace_ / ::search::replace_
#
#   Take a widget out of its geometry manager and put it back exactly where it
#   was. The grid and pack managers both end up here because a search window
#   may be laid out either way, and re-packing without -before would move the
#   widget to the end of its row.
proc ::search::unplace_ {widget} {
  if {![winfo exists $widget]} { return }
  switch -- [winfo manager $widget] {
    grid {
      grid remove $widget
      set ::search::placement_($widget) {grid}
    }
    pack {
      set slaves [pack slaves [winfo parent $widget]]
      set idx [lsearch -exact $slaves $widget]
      set before [lindex $slaves [expr {$idx + 1}]]
      set ::search::placement_($widget) [list pack $before [pack info $widget]]
      pack forget $widget
    }
    default {
      set ::search::placement_($widget) {}
    }
  }
}

proc ::search::replace_ {widget} {
  if {![winfo exists $widget]} { return }
  if {![info exists ::search::placement_($widget)]} { return }
  set how $::search::placement_($widget)
  unset ::search::placement_($widget)
  if {$how eq ""} { return }
  if {$how eq "grid"} {
    grid $widget
    return
  }
  lassign $how manager before info
  # -before names the sibling that was packed after this widget. It may have
  # been taken out in the meantime; appending is better than failing.
  if {$before ne "" && [winfo manager $before] eq "pack"} {
    lappend info -before $before
  }
  eval [list pack $widget] $info
}

# ::search::progress_
#
#   Shows or hides a search's progress: the bar, the Stop button that owns the
#   grab, and the window's own buttons that must not be pressed mid-run.
proc ::search::progress_ {w action} {
  set show [expr {$action eq "show" || $action == 1}]
  set bar $::search::barWidget_($w)
  set stop $::search::stopWidget_($w)

  if {$show} {
    foreach widget $::search::hideWidgets_($w) {
      ::search::unplace_ $widget
    }
    ::search::replace_ $stop
    ::search::replace_ $bar
    progressBarSet $bar $::search::barWidth_($w) 21
    $stop configure -state normal
    grab $stop
  } else {
    catch { grab release $stop }
    $stop configure -state disabled
    # A window whose Stop button is hidden at rest takes it out first, so its
    # recorded position does not name a button that is about to come back (which
    # would make Stop drift on every run). A window that keeps Stop on show
    # restores its buttons first: their recorded position names Stop as the
    # sibling they sat before.
    set keep [expr {[info exists ::search::atRest_($w)] \
        && $::search::atRest_($w) eq "keep"}]
    if {!$keep} {
      ::search::unplace_ $stop
      ::search::unplace_ $bar
    }
    foreach widget $::search::hideWidgets_($w) {
      ::search::replace_ $widget
    }
  }
}

# ::search::eachDatabase_ w databases dbVar body
#   Runs body once for every database in the list with dbVar set to its id, showing
#   "n/total - name" in the window's label widget. Use this for any search that
#   is offered over all open databases, so progress, Stop and the
#   stop-on-failure policy stay the same everywhere. body ends the run with
#   break (a failure or a Stop); an error it raises propagates. Returns how many
#   databases were not searched, counting the one that ended the run.
proc ::search::eachDatabase_ {w databases dbVar body} {
  upvar 1 $dbVar db
  set label $::search::labelWidget_($w)
  set total [llength $databases]
  set done 0
  foreach db $databases {
    # Each backend scan registers its own progress handler when it starts, and
    # the one a previous scan registered is gone by then: the handler runs
    # "update", which fires the idle block that clears the registration. Without
    # re-arming it here, only the first database of a run could be stopped.
    if {$::progressCanvas(cancel)} { break }
    progressBarContinue $::search::barWidget_($w) $::search::barWidth_($w) 21 0
    if {[winfo exists $label]} {
      $label configure -text [format "%d/%d \u2014 %s" \
          [expr {$done + 1}] $total [::file::BaseName $db]]
    }
    set code [catch {uplevel 1 $body} result opts]
    if {$code == 3} { break }
    if {$code != 0 && $code != 4} { return -options $opts $result }
    incr done
  }
  return [expr {$total - $done}]
}

# ::search::report_
#   Records a failed search in a window and, unless the window reports it
#   itself (-quiet), shows the failure the way the application does.
proc ::search::report_ {w msg code quiet} {
  set ::search::error_($w) $msg
  set ::search::errorCode_($w) $code
  if {!$quiet && $code ne $::ERROR::UserCancel} { ERROR::MessageBox }
}

# ::search::runAll_
#   Applies one search to the database the window names - every open database
#   when it names "all", the selected one otherwise - and publishes each
#   database's result into that database's filter only after its own search
#   succeeded. Returns a list of {database result} for the databases that were
#   searched, so a window can report what each one returned.
#
#   optionsCmd evaluates to the search's sc_filter search arguments (after the
#   base and filter), and may return a second list of options for a second pass
#   that is ORed in (the header search's colour-insensitive pass).
#
#   Options:
#     -newFilter 0|1    open the result in a list of its own: a new game list
#                       for one database, a new set and its view for several.
#                       The filters the search started from are left as they
#                       were.
#     -temp 0|1         search into a filter of its own and copy the result
#                       into dbfilter only if the search succeeded; a run that
#                       stopped or failed puts the database's own filter back
#     -nativeOp 0|1     let the backend apply the operation itself. Without it
#                       an OR is run as a negated AND over the complement, which
#                       a Stop would leave half done - the games it never reached
#                       would read as matches - so a stopped run puts the filter
#                       back as it was.
#     -quiet 0|1        do not report a failure in a dialog; the window reports
#                       it itself (see ::search::error_)
#
#   The window's ¬ Invert toggle makes the run search for the games that do not
#   match. It is read here and cleared here, whatever the outcome: it applies to
#   this search alone, because a toggle left on would silently invert the next
#   refinement of the same window.
proc ::search::runAll_ {w optionsCmd args} {
  array set o {-newFilter 0 -temp 0 -quiet 0 -nativeOp 0}
  array set o $args
  set invert 0
  if {[info exists ::search::invert_($w)]} {
    set invert $::search::invert_($w)
    set ::search::invert_($w) 0
  }
  set ::search::error_($w) ""
  set ::search::errorCode_($w) ""
  # A stop belongs to the run that was stopped. A new run starts uncancelled, or a
  # Stop pressed during an earlier run would end this one at its first database -
  # and, with the stop now read from the flag as well as from the code, would mark
  # it stopped before it had found anything.
  set ::progressCanvas(cancel) 0
  lassign [::search::resolveTarget_ $w] databases failed
  set op $::search::filterOp_($w)
  set src_filter $::search::filter_($w)
  if {$src_filter eq ""} { set src_filter dbfilter }
  lassign [eval $optionsCmd] options ignore_color_hack
  set report {}
  set presented 0
  # A run the reader stopped is not a run that finished, even when the databases
  # before the stop produced a result. The stop arrives as a reported error code
  # rather than an exception when it happens inside the per-database loop, so the
  # code from an earlier run is cleared here.
  set cancelled 0
  catch { unset ::search::errorCode_($w) }

  # Nothing resolved: every database in the target failed to open. There is no
  # handle to search, and the failures are named below - an empty handle would
  # reach sc_filter as a raw error instead.
  if {![llength $databases]} {
    ::search::reportOpenFailures_ $w $failed
    return $report
  }

  # A set holds a filter in the databases its own search reached. A refine must
  # not run in a database the set never reached - the run was stopped, or the
  # database would not open - because that database's own filter holds games the
  # set never found.
  set setId [::search::targetSet_ $w]
  set databases [::search::withinSet_ $w $databases]
  if {![llength $databases]} { return $report }
  # A run over several databases, or inside a view, presents a set and hands the
  # reader to it; a one-database run publishes into the database's own filter.
  # Either window stays open unless the "Close a search window after a search"
  # preference is on.
  set presentsSet [expr {[llength $databases] > 1 || $setId ne ""}]

  ::search::progress_ $w show
  try {
    # A refine is a search inside a set: it takes the set's filters and creates
    # the child set even when only one database of the set resolved, which is
    # what a search whose other databases would not open looks like.
    if {$presentsSet} {
      # Every database is searched into a filter of its own: nothing is
      # published until that database's own search has finished. The filters are
      # kept rather than released, because a search over several databases has no
      # other home for its result: they become a set.
      #
      # A new-filter search makes a set of its own here, as a one-database
      # new-filter search makes a list of its own: the set's view is that list.
      # What it changes is what happens to the databases' own filters - a plain
      # search copies its result into each one, so their game lists show it, and
      # a new-filter search leaves them exactly as they were.
      #
      # Ownership is all-or-nothing: until the set exists, this run owns `kept`,
      # and an error out of the loop (a raising copy, a raising notification)
      # must not leave those filters with no owner.
      set kept {}
      set grounds {}
      # The filter each database held before this run wrote its result into the
      # slot. A run the reader stops has changed nothing, so what it overwrote has
      # to be put back; the copies are released when the run finishes.
      set wasFilters [dict create]
      set created 0
      set newSet ""
      set raised 0
      try {
        set skipped [::search::eachDatabase_ $w $databases db {
          # A view that starts a chain remembers what each database held when it
          # was searched: that filter is the ground the first step re-runs from,
          # and by the time a replay needs it the database may hold something
          # else. It is copied here, before the search writes its result into the
          # slot, and the set owns the copy.
          set ground ""
          # A RESET search does not read the filter the database held, so a set it
          # starts records no ground: making a copy of it here would leave a filter
          # nothing owns.
          if {$setId eq "" && $op ne "reset"} {
            if {![catch {
              set ground [sc_filter new $db]
              sc_filter copy $db $ground dbfilter
            }]} {
              lappend grounds [list $db $ground]
            } else {
              catch { sc_filter release $db $ground }
              set ground ""
            }
          }
          set src [::search::srcFilter_ $w $db]
          if {$src eq ""} { continue }
          lassign [::search::search_one_ $w $db $src $op \
              $options $ignore_color_hack $invert 1 $o(-nativeOp)] dest err res code
          if {$dest ne ""} {
            if {$err} {
              sc_filter release $db $dest
            } else {
              # Kept before the copy: the copy is what may fail, and the filter
              # is this run's whatever happens next.
              lappend kept [list $db $dest]
              lappend report [list $db $res]
              if {!$o(-newFilter)} {
                if {![dict exists $wasFilters $db]} {
                  set back ""
                  if {![catch {
                    set back [sc_filter new $db]
                    sc_filter copy $db $back dbfilter
                  }]} {
                    dict set wasFilters $db $back
                  } else {
                    catch { sc_filter release $db $back }
                  }
                }
                sc_filter copy $db dbfilter $dest
                ::notify::filter $db dbfilter
              }
              continue
            }
          }
          if {$err} {
            ::search::report_ $w $res $code $o(-quiet)
          }
          break
        }]
        # A stopped run has not finished: what it found in the databases before
        # the stop is not presented, and no set is made from it. A search that is
        # stopped changes nothing, the way a stopped walk does.
        # A stop can arrive between two databases, where eachDatabase_ breaks
        # without reporting one: the cancel flag is set and no code with it. Read
        # both, or a run stopped between databases would keep what it had found.
        set stopped [expr {
            ([info exists ::search::errorCode_($w)] &&
             $::search::errorCode_($w) eq $::ERROR::UserCancel) ||
            ([info exists ::progressCanvas(cancel)] && $::progressCanvas(cancel))}]
        if {$stopped} {
          foreach src $kept {
            catch { sc_filter release [lindex $src 0] [lindex $src 1] }
          }
          foreach g $grounds {
            catch { sc_filter release [lindex $g 0] [lindex $g 1] }
          }
          # Given back once: the finally below releases whatever is still listed.
          set grounds {}
          set kept {}
        }
        if {[llength $kept]} {
          set paths {}
          catch { set paths [dict get $::search::target_($w) paths] }
          # The operation is recorded with the set: it is what lets a database
          # added to the set later be brought to the same result.
          set gdict [dict create]
          set keptBases {}
          foreach src $kept {
            lappend keptBases [lindex $src 0]
            foreach g $grounds {
              if {[lindex $g 0] == [lindex $src 0]} {
                dict set gdict [lindex $g 0] [lindex $g 1]
              }
            }
          }
          # A database the run did not keep has no source in the set, so the ground
          # copied for it belongs to nobody: released here rather than left until
          # the database closes.
          set stillOwned {}
          foreach g $grounds {
            if {[lsearch -exact $keptBases [lindex $g 0]] < 0} {
              # Released here, so it leaves the list: the finally below releases
              # whatever is still listed, and one ground has one owner.
              catch { sc_filter release [lindex $g 0] [lindex $g 1] }
            } else {
              lappend stillOwned $g
            }
          }
          set grounds $stillOwned
          set newSet [::searchsets::Create $kept $paths $setId \
              [list $op $options $ignore_color_hack $invert $o(-nativeOp)] $gdict]
          set created 1
        }
      } on error {msg opts} {
        # A run that raised is a run that did not finish: the cleanup below puts the
        # databases back, and the error carries on as it was.
        set raised 1
        return -options $opts $msg
      } finally {
        # A run that stopped, failed or raised has not finished: the databases it
        # had already published into are put back as they were, and no view is made
        # from what it found. This is the cleanup path because an exception out of
        # the loop never reaches the code after it.
        if {$raised || $stopped || $::search::error_($w) ne ""} {
          foreach db [dict keys $wasFilters] {
            catch { sc_filter copy $db dbfilter [dict get $wasFilters $db] }
            catch { ::notify::filter $db dbfilter }
          }
        }
        # The copies are done with either way: the run kept its results (and the
        # failure path above put the old filters back itself).
        foreach db [dict keys $wasFilters] {
          catch { sc_filter release $db [dict get $wasFilters $db] }
        }
        if {!$created} {
          foreach g $grounds {
            catch { sc_filter release [lindex $g 0] [lindex $g 1] }
          }
          foreach src $kept {
            catch { sc_filter release [lindex $src 0] [lindex $src 1] }
          }
        }
      }
      if {$skipped > 0 && !$::progressCanvas(cancel) && [winfo exists $w]} {
        tk_messageBox -parent $w -type ok -icon warning \
            -title [::tr SearchAllOpenDatabases] \
            -message [format [::tr SearchAllSkipped] $skipped]
      }
      # One place presents a result, whichever dialog ran it. -temp says where a
      # result is stored, not whether it is shown: gating the view on it is what
      # left the merged list frozen for every CQL search (which passes -temp 1)
      # while a Material refinement moved it.
      if {$newSet ne "" && $::search::error_($w) eq ""} {
        ::search::presentSet_ $w $newSet $o(-newFilter)
        set presented 1
      } else {
        # The loop ended in an error: what the databases before it found is not
        # presented and no view is left open from it - a failed search keeps its
        # window. Their filters were put back above.
        if {$newSet ne ""} { catch { ::searchsets::Close $newSet } }
      }
    } else {
      set dbase [lindex $databases 0]
      set searchNew [expr {$o(-temp) || $o(-newFilter)}]
      # The database's own filter as it is now: a run that stops or fails has not
      # finished, and an IGNORE search stages a filter that starts as the whole
      # database - every game it did not reach would read as a match.
      set wasFilter ""
      if {!$searchNew} {
        # A backup that could not be made is not a backup: the handle goes, or the
        # failure path would copy an empty filter over the database's own.
        set backup ""
        if {![catch {
          set backup [sc_filter new $dbase]
          sc_filter copy $dbase $backup dbfilter
        }]} {
          set wasFilter $backup
        } elseif {$backup ne ""} {
          catch { sc_filter release $dbase $backup }
        }
      }
      lassign [::search::search_one_ $w $dbase $src_filter $op $options \
          $ignore_color_hack $invert $searchNew $o(-nativeOp)] \
          dest err res code
      if {$err} { ::search::report_ $w $res $code $o(-quiet) }
      if {!$err} { set presented 1 }
      if {$err && $dest ne ""} {
        # A stopped or failed run changes nothing: the filter it was building
        # goes, and the database's own filter is put back. A composed filter with
        # no mask IS the one it was composed from, and that one is not ours.
        if {$dest ne "dbfilter"} { catch { sc_filter release $dbase $dest } }
        if {$wasFilter ne ""} {
          catch { sc_filter copy $dbase dbfilter $wasFilter }
          catch { ::notify::filter $dbase dbfilter }
        }
      } elseif {$dest ne ""} {
        if {$o(-newFilter)} {
          # The list shows the search's own result, which is the filter it owns.
          ::windows::gamelist::Open $dbase $dest
        } elseif {$dest eq "dbfilter"} {
          # The search composed nothing: its result is the database's own filter
          # already. Copying it onto itself is work, and releasing it would hand
          # back a filter that was never the run's.
          set ::search::filter_($w) dbfilter
        } else {
          # The result cannot live in a filter only the window knows: it goes
          # into the database's filter either way, which is also the filter the
          # window's next search starts from. -temp and a plain search differ in
          # what they leave behind in the window, not in whether the result is
          # published.
          sc_filter copy $dbase dbfilter $dest
          sc_filter release $dbase $dest
          set ::search::filter_($w) dbfilter
        }
        lappend report [list $dbase $res]
        if {!($o(-temp) && $o(-newFilter))} {
          ::notify::filter $dbase $::search::filter_($w)
        }
      }
      if {$wasFilter ne ""} { catch { sc_filter release $dbase $wasFilter } }
    }
  } on error {msg opts} {
    set ::search::error_($w) $msg
    set ::search::errorCode_($w) [dict get $opts -errorcode]
    if {[dict get $opts -errorcode] eq $::ERROR::UserCancel} { set cancelled 1 }
    if {!$o(-quiet) && [dict get $opts -errorcode] ne $::ERROR::UserCancel} {
      ERROR::MessageBox
    }
  } finally {
    if {[winfo exists $w]} {
      # The dialog that ran the search is left where the user put it: the result
      # opens behind it, and a window that dropped to the back of the pile after
      # every run is one the user has to dig out again. A window closes only
      # when the "Close a search window after a search" preference is on: a
      # search that presented a result has then done its job and hands the
      # reader to the view or game list of what was found, whichever target it
      # ran on (one database or several / a view). A failed or cancelled run
      # keeps its window, because what has to change is in it. A quiet run
      # reports its own result: CQL writes its per-database statistics and the
      # games it could not read into this window after the run returns, and
      # closing it here would destroy the only report of them.
      ::search::progress_ $w hide
      if {$presented && !$cancelled && !$o(-quiet) && $::search::closeAfterSearch} {
        after idle [list ::search::closeWhenDone_ $w]
      }
      # A single-database result is announced with ::notify::filter, which the
      # windows already listen to; only the all-databases label needs rewriting
      # here, because no one database's notification describes it.
      if {[llength $databases] > 1} { ::search::refresh_ $w }
    }
    ::search::reportOpenFailures_ $w $failed
  }
  return $report
}

# ::search::withinSet_ w databases
#   The databases of a run: all of them, or - when the window refines a set -
#   only those the set holds a filter in. A database the set never reached (the
#   run was stopped, or it would not open) has no place in a refine, and using
#   its own filter would add games the set never found.
proc ::search::withinSet_ {w databases} {
  set id ""
  catch { set id [::search::targetSet_ $w] }
  if {$id eq ""} { return $databases }
  set members [::searchsets::Bases $id]
  set within {}
  foreach db $databases {
    if {[lsearch -exact $members $db] >= 0} { lappend within $db }
  }
  return $within
}

# ::search::srcFilter_ w db
#   The filter a multi-database search starts from in one database: the
#   database's own filter, or the filter a set holds there when the window is
#   refining that set.
proc ::search::srcFilter_ {w db} {
  set id ""
  catch { set id [::search::targetSet_ $w] }
  if {$id ne ""} {
    foreach src [::searchsets::Sources $id] {
      if {[lindex $src 0] == $db} { return [lindex $src 1] }
    }
    # The set holds no filter in this database. It contributes nothing, and the
    # database's own filter is not a stand-in: that filter holds games the set
    # never found.
    return ""
  }
  return dbfilter
}

# ::search::targetSet_ w
#   The id of the set this window searches inside, or "" for a search of the
#   selection's own databases.
proc ::search::targetSet_ {w} {
  if {![info exists ::search::target_($w)]} { return "" }
  if {![dict exists $::search::target_($w) id]} { return "" }
  set id [dict get $::search::target_($w) id]
  if {$id eq ""} { return "" }
  # A set can be closed in the selector while this window still points at it.
  # Keeping the stale id would make every search in this window empty, so the
  # window goes back to searching its own selection - and says so, because the
  # label cannot name a set that is gone.
  if {[llength [info commands ::searchsets::Get]] &&
      [::searchsets::Get $id] eq ""} {
    dict unset ::search::target_($w) id
    dict set ::search::target_($w) kind databases
    if {[llength [info commands winfo]] && [winfo exists $w.refdb.summary]} {
      $w.refdb.summary configure -text [::search::targetDescription_ $w]
    }
    return ""
  }
  return $id
}

# ::search::closeWhenDone_ w
#   The "Close a search window after a search" preference has a search window
#   close itself once it has presented a result, leaving the reader with the
#   result. Run from an idle callback: the dialog is executing its own search
#   when the decision is made.
proc ::search::closeWhenDone_ {w} {
  if {![winfo exists $w]} { return }
  catch { ::win::closeWindow $w }
  return
}

# ::search::presentSet_ w setId
#   A search that produced a set presents it, and adopts it: the set becomes the
#   window's target, so the next search refines it rather than starting over
#   from the databases. The view of that set is opened, or raised when it
#   already has one, so a second search on the same set does not open it twice.
#   With the one-list preference off the result is shown the other way: one game
#   list per database, as a one-database search does.
proc ::search::presentSet_ {w setId {newView 0}} {
  if {$setId eq ""} { return }
  ::search::adoptSet_ $w $setId
  if {$::merged::openOnMultiSearch} {
    # The result takes the front: the search window is done with its job and
    # closes itself once the run has finished, so the reader lands on the list
    # they asked for instead of on a dialog over a window that is behind it.
    ::merged::Present $setId $newView
    # A set is named by the view it is shown in, and the view takes its number as
    # it opens: say what the target is again, now that it has one.
    if {[winfo exists $w.refdb.summary]} {
      $w.refdb.summary configure -text [::search::targetDescription_ $w]
    }
    return
  }
  # Each list shows what this search found in that database. The database's own
  # filter is not that result: a new-filter search deliberately leaves it alone.
  # The copy is the list's own, so closing the view later cannot release the
  # filter a list is showing.
  foreach pair [::searchsets::Sources $setId] {
    lassign $pair db filter
    set copy ""
    set made 0
    catch { set copy [sc_filter new $db]; sc_filter copy $db $copy $filter; set made 1 }
    if {!$made || [catch { ::windows::gamelist::Open $db $copy }]} {
      catch { sc_filter release $db $copy }
    }
  }
}

# ::search::adoptSet_ w setId
#   Makes the set a search just produced the window's target. A refine is a
#   search inside a set: the next run starts from this set's filters and records
#   the result as its child, which is what gives a chain its steps. The
#   databases the set was searched over travel with the selection, so a set that
#   is gone by the next session still means those databases.
proc ::search::adoptSet_ {w setId} {
  set paths {}
  catch { set paths [dict get $::search::target_($w) paths] }
  set ::search::target_($w) [dict create kind set id $setId paths $paths]
  # The sticky selection follows the window, so the next search window starts on
  # this set, and the search that made it is not re-made from the databases.
  catch { ::dbselect::Remember $::search::target_($w) }
  ::search::targetChanged_ $w
}

# ::search::chainOf_ setId
#   The operations that produced a set, oldest first: the steps of the sets it
#   refines, then its own. A replay applies them in that order because that is
#   the order the searches were made in - a reset step replaces the filter
#   outright, so replaying a reset before the steps that preceded it would throw
#   away everything the set holds. "": when a set in the chain has gone, because
#   replaying a chain that starts in the middle would produce something the set
#   does not hold, so the caller refuses instead.
proc ::search::chainOf_ {setId} {
  set rec [::searchsets::Get $setId]
  if {$rec eq ""} { return "" }
  # A set carries its chain: the steps, with their operators and brackets, in
  # evaluation order. Old sets are walked through their parents.
  set stack [::searchsets::Stack $setId]
  if {[llength $stack]} {
    # A removal is a step of the chain but not an operation the set was made
    # by: there is nothing to search for, and replaying it elsewhere would name
    # games of one database.
    set chain {}
    foreach node [::stack::Leaves $stack] {
      if {[::stack::IsRemove $node]} { continue }
      lappend chain [::stack::StepOf $node]
    }
    return $chain
  }
  set chain {}
  set id $setId
  set seen {}
  while {$id ne ""} {
    if {[lsearch -exact $seen $id] >= 0} { return "" }
    lappend seen $id
    set rec [::searchsets::Get $id]
    if {$rec eq ""} { return "" }
    # A set made by something other than a search records no step. It is the
    # starting point of the chain, not a step of it, so it contributes nothing:
    # a chain counts the searches, and the caller replays them over the
    # database's own filter.
    set step [::searchsets::Step $id]
    if {$step ne ""} { lappend chain $step }
    set id [dict get $rec parent]
  }
  # The walk climbs from the set to its oldest ancestor, so each step was
  # lappended newest first; the replay needs the reverse.
  return [lreverse $chain]
}

# ::search::MemberFilter_ setId base
#   A filter in `base` holding what the set's databases hold: the set's searches
#   are re-run there, step by step, from that database's own filter. Returns the
#   filter, which the set owns from then on, or "" when nothing was made.
#
#   A set whose searches recorded no operation (made by something other than a
#   search) contributes every game of the database, which is what an empty stack
#   means.
proc ::search::MemberFilter_ {setId base} {
  set rec [::searchsets::Get $setId]
  if {$rec eq ""} {
    tk_messageBox -parent . -icon warning -type ok -title [::tr MergedMembersAdd] \
        -message [::tr MergedChainGone]
    return ""
  }
  set stack [::searchsets::Stack $setId]
  # A set whose searches recorded no operation (made by something other than a
  # search) contributes every game of the database, which is what an empty stack
  # means.
  if {![llength $stack]} {
    set filter [sc_filter new $base]
    sc_filter reset $base $filter full
    return $filter
  }

  # A search reports through the window it runs in, so the replay gets one: a
  # progress bar, a Stop button that has the grab, and a window that exists for
  # the backend's callback to test.
  progressWindow scidCommunity \
      [format [::tr MergedReplay] [::file::BaseName $base]] [::tr Stop]
  set w .progressWin
  set ::search::barWidget_($w) $w.f.c
  set ::search::barWidth_($w) 401
  set filter ""
  # The chain runs from this database's own filter, as the comment above says and
  # as the replay did before the chain had levels: a reader who narrowed the
  # database before adding it is asking for the view's searches over that, not
  # over every game in it. The copy is recorded as the database's ground (level
  # 0), which is where ::stack::Eval starts a replay from step 1.
  # A view whose first search was RESET records the database itself as its
  # ground ({db ...}), because that search did not read the filter: a database
  # added to it starts from every game too, as the others did.
  set fromFilter 1
  foreach other [::searchsets::Bases $setId] {
    if {$other == $base} { continue }
    set lv [::searchsets::Levels $setId $other]
    if {[llength $lv] && [lindex $lv 0 0] eq "db"} { set fromFilter 0 }
    break
  }
  # A database the set has no levels for reads as {db dbfilter} (::searchsets::
  # Levels), the same as one recorded as the whole database: neither has a
  # ground of its own yet.
  set ground ""
  set before [::searchsets::Levels $setId $base]
  if {$fromFilter && (![llength $before] || $before eq {{db dbfilter}})} {
    if {![catch {
      set ground [sc_filter new $base]
      sc_filter copy $base $ground dbfilter
    }]} {
      set gn ""
      catch { set gn [sc_filter count $base $ground] }
      ::searchsets::SetLevels $setId $base [list [list own $ground $gn]]
    } else {
      catch { sc_filter release $base $ground }
      set ground ""
    }
  }
  try {
    set filter [::stack::Run $setId $base 1 $w]
  } on error {msg opts} {
    # A Stop leaves a partial filter behind: it is this replay's, not the set's.
    set filter ""
    # The database does not join, so the ground recorded for it goes too.
    if {$ground ne ""} {
      catch { sc_filter release $base $ground }
      ::searchsets::SetLevels $setId $base $before
    }
    # Anything else is a search that did not run: this database would drop out
    # of the list with nothing said, which reads as a database that matched
    # nothing. A Stop is the reader's own decision and says nothing.
    if {![dict exists $opts -errorcode] ||
        [dict get $opts -errorcode] ne $::ERROR::UserCancel} {
      ERROR::MessageBox $msg
    }
  } finally {
    catch { unset ::search::barWidget_($w) }
    catch { unset ::search::barWidth_($w) }
    closeProgressWindow
  }
  return $filter
}

# ::search::databaseName_ db
#   How a result line names a database: its number and file name. The number is
#   what makes the name unambiguous - every in-memory database answers to the
#   same file name.
proc ::search::databaseName_ {db} {
  set name [::file::BaseName $db]
  if {$name eq ""} { return [format "%s %d" [::tr Database] $db] }
  return [format "%s %d: %s" [::tr Database] $db $name]
}

# ::search::chunk_ list width
#   Splits a flat list into records of width fields (a backend's flat answer to
#   a search that returns hits rather than a filter).
proc ::search::chunk_ {items width} {
  set out {}
  if {$width < 1} { return $out }
  set n [llength $items]
  for {set i 0} {$i + $width <= $n} {incr i $width} {
    lappend out [lrange $items $i [expr {$i + $width - 1}]]
  }
  return $out
}

# ::search::runAllHits_
#   Runs a read-only search over the database the window names and returns
#   {hits searched failed}: the hits, each prefixed with the database it came
#   from, the databases that were searched, and the files that could not be
#   opened. A run that searched nothing is told apart by `searched` being empty,
#   so a caller does not report its empty hit list as "no matches". A database that was searched and left
#   no hit is in that list, so a window can say so. The search writes no filter,
#   so there is nothing to publish and no temporary filter to make: it reads the
#   filter the database already has.
proc ::search::runAllHits_ {w optionsCmd args} {
  # The backend answers with one flat list; -width says how many fields make
  # one hit, so the database can be put in front of each of them.
  array set o {-width 1}
  array set o $args
  lassign [::search::resolveTarget_ $w] databases failed
  lassign [eval $optionsCmd] options
  set ::search::error_($w) ""
  set ::search::errorCode_($w) ""
  set hits {}
  set searched {}

  # Every selected file failed to open: there is no handle to read, and the
  # failures are named here - an empty handle would raise the generic search
  # error instead.
  if {![llength $databases]} {
    ::search::reportOpenFailures_ $w $failed
    return [list $hits $searched $failed]
  }

  # A read-only search scans the games of a filter, so a window refining a set
  # scans the set's own filters, in the set's own databases - the same rule the
  # filter-writing searches follow, and for the same reason: the database's
  # filter holds games the set never found.
  set setId [::search::targetSet_ $w]
  set databases [::search::withinSet_ $w $databases]
  if {![llength $databases]} {
    return [list $hits $searched $failed]
  }

  ::search::progress_ $w show
  try {
    if {[llength $databases] > 1} {
      set skipped [::search::eachDatabase_ $w $databases db {
        set src [::search::srcFilter_ $w $db]
        if {$src eq ""} { continue }
        set found [sc_filter search $db $src {*}$options]
        foreach hit [::search::chunk_ $found $o(-width)] {
          lappend hits [list $db {*}$hit]
        }
        lappend searched $db
      }]
    } else {
      set dbase [lindex $databases 0]
      set src [::search::srcFilter_ $w $dbase]
      set found [sc_filter search $dbase $src {*}$options]
      foreach hit [::search::chunk_ $found $o(-width)] {
        lappend hits [list $dbase {*}$hit]
      }
      set searched [list $dbase]
      set skipped 0
    }
    if {$skipped > 0 && !$::progressCanvas(cancel) && [winfo exists $w]} {
      tk_messageBox -parent $w -type ok -icon warning \
          -title [::tr SearchAllOpenDatabases] \
          -message [format [::tr SearchAllSkipped] $skipped]
    }
  } on error {msg opts} {
    set ::search::error_($w) $msg
    set ::search::errorCode_($w) [dict get $opts -errorcode]
    if {[dict get $opts -errorcode] ne $::ERROR::UserCancel} { ERROR::MessageBox }
  } finally {
    if {[winfo exists $w]} { ::search::progress_ $w hide }
    ::search::reportOpenFailures_ $w $failed
  }
  return [list $hits $searched $failed]
}


# ::search::Config
#
#   Sets state of Search button in Header, Board and Material windows
#
proc ::search::Config {{state ""}} {
  if {$state == ""} {
    set state disabled
    if {[sc_base inUse]} { set state normal }
  }
  catch {.sh.b.search configure -state $state }
  catch {.sb.b.search configure -state $state }
  catch {.sm.b3.search configure -state $state }
}
