###
### enginelist.tcl: part of Scid.
### Copyright (C) 1999-2003  Shane Hudson.
### Copyright (C) 2007  Pascal Georges
### Copyright (C) 2025  Uwe Klimmek

######################################################################
namespace eval enginelist {}

set engines(list) {}

# engine:
#   Adds an engine to the engine list.
#   Calls to this function will be found in the user engines.lis
#   file, which is sourced below.
#
proc engine {arglist} {
    global engines
    array set newEngine {}
    foreach {attr value} $arglist {
        set newEngine($attr) $value
    }
    # Check that required attributes exist:
    if {! [info exists newEngine(Name)]} { return  0 }
    if {! [info exists newEngine(Cmd)]} { return  0 }
    if {! [info exists newEngine(Dir)]} { return  0 }
    # Fill in optional attributes:
    if {! [info exists newEngine(Args)]} { set newEngine(Args) "" }
    if {! [info exists newEngine(Elo)]} { set newEngine(Elo) 0 }
    if {! [info exists newEngine(Time)]} { set newEngine(Time) 0 }
    if {! [info exists newEngine(URL)]} { set newEngine(URL) "" }
    # puts this option here for compatibility with previous file format (?!)
    if {! [info exists newEngine(UCI)]} { set newEngine(UCI) 0 }
    if {! [info exists newEngine(UCIoptions)]} { set newEngine(UCIoptions) "" }
    # Search limits travel with the preset (see tools/engine_limits.tcl).
    # File-sourced arguments can only ever be strings, so a bare integer is
    # accepted as the depth, and anything else must be the dict itself.
    set hasLimits [info exists newEngine(Limits)]
    if {!$hasLimits} { set newEngine(Limits) "" }
    if {[string is integer -strict $newEngine(Limits)]} {
        set newEngine(Limits) [dict create depth $newEngine(Limits)]
    } elseif {[catch {dict size $newEngine(Limits)}]} {
        set newEngine(Limits) {}
    }

    set entry [list $newEngine(Name) $newEngine(Cmd) \
            $newEngine(Args) $newEngine(Dir) \
            $newEngine(Elo) $newEngine(Time) \
            $newEngine(URL) $newEngine(UCI) $newEngine(UCIoptions)]
    # Only a file that actually had the attribute gets the tenth element: a
    # nine-element entry is a legacy preset whose limits fall back to the old
    # global settings.
    if {$hasLimits} { lappend entry $newEngine(Limits) }
    lappend engines(list) $entry
    return 1
}

# ::enginelist::read
#   Reads the user Engine list file.
#
proc ::enginelist::read {} {
    catch {source [scidConfigFile engines]}
}

# ::enginelist::defaultSearchPaths
#   The folders searched for the default engines when no engine list has
#   been saved yet. /opt/homebrew/bin is where Homebrew installs on Apple
#   silicon Macs; /usr/local/bin is where it installs on Intel Macs.
#
proc ::enginelist::defaultSearchPaths {} {
    return [list $::scidEnginesDir $::scidExeDir [file join $::scidExeDir "engines" ] [file join $::scidShareDir "engines" ] \
            [ file join $::scidUserDir "engines" ]  [ file join /usr local share scid engines ] \
            [ file join /usr local bin ] [ file join /opt homebrew bin ] [ file join  /usr bin ] \
            [ file join /usr local games ] [ file join /usr games ] \
            [file join $::scidExeDir "engines" "phalanx-scid" ] [file join $::scidExeDir "engines" "togaII1.2.1a" "src" ] ]
}

# Read the user Engine List file now:
#
catch { ::enginelist::read }
if {[llength $engines(list)] == 0} {
    # No engines, so set up a default engine list:
    set phalanx "phalanx-scid"
    set togaII "togaII"
    set stockfish "stockfish"
    if { $::windowsOS } {
        set phalanx "phalanx-scid.exe"
        set togaII "TogaII.exe"
        set stockfish "stockfish.exe"
    }
    set scidEngPaths [::enginelist::defaultSearchPaths]

    # The next four lists should have the same length!
    set scidEngCmds [list $stockfish $phalanx $togaII ]
    set scidEngNames [list "Stockfish" "Phalanx-Scid" "Toga II" ]
    array set parentDirs "
    $stockfish { stockfish }
    $phalanx { phalanx-scid Phalanx-XXII }
    $togaII  { togaII1.2.1a toga togaII [ file join togaII1.2.1a src ] }
    "

    set isUCI [list 1 0 1]

    # Let's search the engines:
    foreach cmd $scidEngCmds name $scidEngNames uci $isUCI {
        set leave 0
        foreach path $scidEngPaths {
            set c [ file join $path $cmd]
            if { [file executable $c ] && ! [ file isdirectory $c ] } {
                engine [list \
                        Name $name \
                        Cmd  $c \
                        Dir  [file dirname $c] \
                        UCI  $uci \
                        UCIoptions {} \
                        ]
                set leave 1
            } else {
                foreach parent $parentDirs($cmd) {
                    set c [ file join $path $parent $cmd ]
                    if { [file executable $c] && ! [ file isdirectory $c ] } {
                        engine [list \
                                Name $name \
                                Cmd  $c \
                                Dir  [file dirname $c] \
                                UCI  $uci \
                                UCIoptions {} \
                                ]
                        set leave 1
                        break
                    }
                }
            }
            if { $leave } { break }
        }
    }
}

# ::enginelist::date
#   Given a time in seconds since 1970, returns a
#   formatted date string.
proc ::enginelist::date {time} {
    return [clock format $time -format "%a %b %d %Y %H:%M"]
}

# ::enginelist::sort
#   Sort the engine list.
#   If the engine-open dialog is open, its list is updated.
#   The type defaults to the current engines(sort) value.
#
proc ::enginelist::sort {{type ""}} {
    global engines

    if {$type == ""} {
        set type Time; #$engines(sort)
    } else {
        set engines(sort) $type
    }
    switch $type {
        Name {
            set engines(list) [lsort -dictionary -index 0 $engines(list)]
        }
        Elo {
            set engines(list) [lsort -dictionary -decreasing -index 4 $engines(list)]
        }
        Time {
            set engines(list) [lsort -integer -decreasing -index 5 $engines(list)]
        }
    }

    # If the Engine-open dialog is open, update it:
    #
    set w .enginelist
    if {! [winfo exists $w]} { return }
    set f $w.list.list
    $w.list.list delete [$w.list.list children {}]
    set count 0
    foreach engine $engines(list) {
        set name [lindex $engine 0]
        set elo [lindex $engine 4]
        set time [lindex $engine 5]
        set date [::enginelist::date $time]
        set key [::enginecfg::shortcutLabel [::enginecfg::shortcutOf $name]]
        $w.list.list insert {} end -id $count -values [list $name $key $elo $date]
        incr count
    }
    set children [$w.list.list children {}]
    if {[llength $children] > 0} {
        lassign $children firstItem
        $w.list.list selection set $firstItem
    }
}

# ::enginelist::refreshShortcuts
#   Repaint the Key column from the current assignments and key names, without
#   re-sorting the list. Called when a key or assignment changes while the
#   dialog is open.
proc ::enginelist::refreshShortcuts {} {
    set w .enginelist.list.list
    if {![winfo exists $w]} { return }
    foreach engine $::engines(list) row [$w children {}] {
        set name [lindex $engine 0]
        set key [::enginecfg::shortcutLabel [::enginecfg::shortcutOf $name]]
        catch { $w set $row Key $key }
    }
}
################################################################################
# ::enginelist::choose
#   Select an engine from the Engine List.
#   Returns an integer index into the engines(list) list variable.
#   If no engine is selected, returns the empty string.
################################################################################
proc engine.singleclick_ {{w} {x} {y}} {
    lassign [$w identify $x $y] what
    if {$what == "heading"} {
        set col [$w identify column $x $y]
        # The shortcut column has no sort order of its own: its entries are
        # F2, F3 or empty, and reordering the list would only hide the presets.
        if {[$w column $col -id] ne "Key"} {
            ::enginelist::sort [$w column $col -id]
        }
    }
}
# ::enginelist::openSelected
#   Opens an Engine Window for the preset currently selected in the engine
#   list. If closeList is true the engine list dialog is closed afterwards
#   (Open / Return); otherwise it stays open so several engines can be
#   launched (double-click).
#
proc ::enginelist::openSelected {{closeList 1}} {
    global engines
    set sel [lindex [.enginelist.list.list selection] 0]
    if {$sel eq "" || $sel < 0} { return }
    catch { ::enginelist::setTime $sel }
    set name [lindex $engines(list) $sel 0]
    if {$name eq ""} { return }
    if {$closeList} { destroy .enginelist }
    ::enginewin::start "" $name
}

proc ::enginelist::choose {} {
    global engines
    set w .enginelist
    if {[winfo exists $w]} {
        raise .enginelist
        return }
    win::createDialog $w
    ::setTitle $w "scidCommunity: [tr ToolsConfigureEngines]"
    ttk::frame $w.buttons
    ttk::frame $w.list
    # Set up enginelist
    ttk::treeview $w.list.list -columns { "Name" "Key" "Elo" "Time" } -height 12 \
        -show headings -selectmode browse -yscrollcommand "$w.list.ybar set"
    set wid [font measure font_Regular W]
    $w.list.list column Name -width [expr 12 * $wid]
    $w.list.list heading Name -text [tr EngineName]
    $w.list.list column Key -width [expr 4 * $wid]
    $w.list.list heading Key -text [tr EngineShortcut]
    $w.list.list column Elo -anchor e -width [expr 4 * $wid]
    $w.list.list heading Elo -text [tr EngineElo]
    $w.list.list column Time -width [expr 12 * $wid]
    $w.list.list heading Time -text [tr EngineTime]
    ttk::scrollbar $w.list.ybar -command "$w.list.list yview"
    pack $w.list.list $w.list.ybar -side left -fill both -expand 1

    # The list of choices:
    pack $w.list -side top -fill y -expand 1
    pack $w.buttons -side top -fill x -pady { 5 0 }
    bind $w.list.list <Double-ButtonRelease-1> "::enginelist::openSelected 0; break"
    bind $w.list.list <ButtonRelease-1> "engine.singleclick_ %W %x %y"

    set f $w.buttons
    dialogbutton $f.add -text $::tr(EngineNew...) -command { ::enginelist::edit -1 }
    dialogbutton $f.edit -text $::tr(EngineEdit...) -command {
        ::enginelist::edit [lindex [.enginelist.list.list selection] 0]
    }
    dialogbutton $f.duplicate -text $::tr(EngineDuplicate...) -command {
        ::enginelist::duplicate [lindex [.enginelist.list.list selection] 0]
    }
    dialogbutton $f.delete -text $::tr(Delete...) -command {
        ::enginelist::delete [lindex [.enginelist.list.list selection] 0]
    }
    dialogbutton $f.keys -text $::tr(EngineShortcutKeys...) \
        -command { ::enginelist::editKeys }
    dialogbutton $f.lucaschess -text "Lucas Chess" -command { ::lucaschess::choose }
    if {$::macOS} {
        # Lucas Chess R provides no macOS engine binaries
        $f.lucaschess state disabled
        ::utils::tooltip::Set $f.lucaschess [tr LucasChessNoMacOS]
    }
    dialogbutton $f.downloads -text [tr ToolsDownloadManager] \
        -command { ::downloadmgr::open engines }
    ttk::label $f.sep -text "   "
    dialogbutton $f.open -text [tr EngineOpenWindow] -command {
        ::enginelist::openSelected 1
    }
    # Add/Edit/Duplicate/Delete write the engine list immediately, so there is
    # nothing to confirm or discard: one button closes the dialog.
    dialogbutton $f.close -text $::tr(Close) -command {
        destroy .enginelist
    }
    packbuttons right $f.close $f.open
    pack $f.downloads $f.lucaschess $f.add $f.edit $f.duplicate $f.delete $f.keys \
        -side left -padx 1

    ::enginelist::sort
    focus $w.list.list
    wm protocol $w WM_DELETE_WINDOW "destroy $w"
    bind $w <F1> { helpWindow Engine Configure }
    bind $w <Escape> "destroy $w"
    bind $w.list.list <Return> "$w.buttons.open invoke; break"
}

# ::enginelist::editKeys
#   Choose the key combinations that start the two engine windows. The keys
#   belong to the windows, not to a preset: the presets assigned to a window
#   follow its key when it changes.
proc ::enginelist::editKeys {} {
    set w .engineKeys
    if {[winfo exists $w]} { raise $w; return }
    win::createDialog $w
    ::setTitle $w "scidCommunity: [tr EngineShortcutKeys]"
    ttk::label $w.info -text [tr EngineShortcutKeysHelp] \
        -wraplength 420 -justify left
    pack $w.info -side top -anchor w -padx 8 -pady {8 4}
    foreach id {1 2} {
        ttk::frame $w.row$id
        set ::enginelist::keysText($id) \
            [format [tr EngineShortcutWindow] $id [::enginecfg::keyLabel $id]]
        ttk::label $w.row$id.l -textvariable ::enginelist::keysText($id) \
            -anchor w -width 26
        ttk::button $w.row$id.change -text [tr EngineShortcutChange] \
            -command [list ::enginelist::captureKey $id]
        pack $w.row$id.l $w.row$id.change -side left -padx 4 -pady 2
        pack $w.row$id -side top -fill x -padx 8
    }
    ttk::frame $w.buttons
    dialogbutton $w.buttons.reset -text [tr EngineShortcutReset] -command {
        ::enginecfg::resetKeys
        ::enginelist::refreshKeysLabels
    }
    dialogbutton $w.buttons.close -text [tr Close] -command "destroy $w"
    pack $w.buttons.close $w.buttons.reset -side right -padx 4 -pady 6
    pack $w.buttons -side bottom -fill x
    bind $w <Escape> "destroy $w"
    focus $w
}

# Redraw the two key labels after a change, if the dialog is open.
proc ::enginelist::refreshKeysLabels {} {
    if {![winfo exists .engineKeys]} { return }
    foreach id {1 2} {
        set ::enginelist::keysText($id) \
            [format [tr EngineShortcutWindow] $id [::enginecfg::keyLabel $id]]
    }
}

# Take the next key press as window id's shortcut. A bare modifier is ignored
# until an actual key is pressed; Escape cancels.
proc ::enginelist::captureKey {id} {
    set w .engineKeyCapture
    if {[winfo exists $w]} { destroy $w }
    win::createDialog $w
    ::setTitle $w "scidCommunity: [tr EngineShortcutKeys]"
    ttk::label $w.l -text [format [tr EngineShortcutPress] $id] \
        -wraplength 360 -justify center
    pack $w.l -padx 12 -pady 12
    bind $w <KeyPress> "::enginelist::keyCaptured $id %K %s; break"
    focus $w
    catch { grab $w }
}

proc ::enginelist::keyCaptured {id sym state} {
    if {$sym eq "Escape"} {
        catch { destroy .engineKeyCapture }
        return
    }
    set seq [::enginecfg::keyFromEvent $sym $state]
    if {$seq eq ""} { return }
    if {![::enginecfg::keyUsable $seq]} {
        tk_messageBox -title scidCommunity -icon warning -type ok \
            -message [tr EngineShortcutUnsafe]
        return
    }
    if {[::enginecfg::keyReserved $seq]} {
        tk_messageBox -title scidCommunity -icon warning -type ok \
            -message [tr EngineShortcutReserved]
        return
    }
    if {![::enginecfg::keyAvailable $id $seq]} {
        tk_messageBox -title scidCommunity -icon warning -type ok \
            -message [format [tr EngineShortcutInUse] \
                [::enginecfg::keyLabel $id $seq]]
        return
    }
    if {[::enginecfg::setKey $id $seq]} {
        ::enginelist::refreshKeysLabels
        catch { destroy .engineKeyCapture }
        catch { raise .engineKeys; focus .engineKeys }
    }
}

# ::enginelist::setTime
#   Sets the last-opened time of the engine specified by its
#   index in the engines(list) list variable.
#   The time should be in standard format (seconds since 1970)
#   and defaults to the current time.
#
proc ::enginelist::setTime {index {time -1}} {
    global engines
    set e [lindex $engines(list) $index]
    if {$time < 0} { set time [clock seconds] }
    set e [lreplace $e 5 5 $time]
    set engines(list) [lreplace $engines(list) $index $index $e]
}

# ::enginelist::delete
#   Removes an engine from the list.
#
proc ::enginelist::delete {index} {
    global engines
    if {$index == ""  ||  $index < 0} { return }
    set e [lindex $engines(list) $index]
    set msg "Name: [lindex $e 0]\n"
    append msg "Command: [lindex $e 1]\n\n"
    append msg "Do you really want to remove this engine from the list?"
    set answer [tk_messageBox -title scidCommunity -icon question -type yesno \
            -message $msg]
    if {$answer == "yes"} {
        # A deleted preset cannot be what a shortcut starts any more. Without
        # this, F2/F3 would fall back to the most recently used engine - the
        # behaviour that made the association look like it was not retained.
        ::enginecfg::dropRefs [lindex $e 0]
        set engines(list) [lreplace $engines(list) $index $index]
        ::enginelist::sort
        ::enginecfg::write
    return true
    }
    return false
}

# ::enginelist::applyEdit
#   Stores the fields the edit dialog shows over the entry at index, and
#   returns the stored entry.
#   The dialog shows name, command, args, dir, elo, time, url, uci and options,
#   which is nine elements, and - when `limits` is given - the search limits as
#   element 9. Without `limits` element 9 is carried over unchanged, and only
#   for an entry that had it, since a legacy nine-element entry must stay nine
#   elements to keep falling back to the global limits. Without that, renaming a
#   preset erased its limits.
proc ::enginelist::applyEdit {index fields {limits ""}} {
    global engines
    set e [lindex $engines(list) $index]
    if {$e eq ""} { return "" }
    if {$limits ne ""} {
        # The dialog decides the limits: an empty one is written only for a
        # preset that already carried the field, so a preset without one keeps
        # saying nothing about limits rather than saying "no limit".
        set out [::enginelimits::merged $e $limits]
        if {[::enginelimits::needsField $e $out]} {
            lappend fields $out
        }
    } elseif {[llength $e] >= 10} {
        lappend fields [lindex $e 9]
    }
    set engines(list) [lreplace $engines(list) $index $index $fields]
    return $fields
}

# ::enginelist::nameTaken
#   True if an entry other than the one at index already carries name.
#   The entry at index is exempt: an edit that keeps the name it already has
#   is not a clash, and neither is a new entry whose placeholder is at index.
proc ::enginelist::nameTaken {index name} {
    global engines
    # All of them, not the first: a list that already carries the name twice
    # (an older engines.dat, before this check existed) is a clash whichever of
    # the two is being edited.
    foreach found [lsearch -all -exact -index 0 $engines(list) $name] {
        if {$found != $index} { return true }
    }
    return false
}

# ::enginelist::saveEdit
#   Writes what the edit dialog shows over the entry at index and returns true,
#   or returns false when nothing may be written.
#   A name another entry already carries is refused first. The list is read by
#   name (lsearch -exact -index 0), so two entries under one name leave the
#   second unreachable until one of them is renamed or removed - and renaming
#   one preset onto another's name is exactly how a duplicate becomes one. The
#   dialog offers the name duplicating would have picked instead; declining
#   leaves both the list and the file as they were.
proc ::enginelist::saveEdit {index fields {shortcut ""} {limits ""}} {
    global engines
    # The list is read by name, and two names that differ only in surrounding
    # space read as one: store the trimmed form and check that.
    set name [string trim [lindex $fields 0]]
    if {$name eq ""} { return false }
    lset fields 0 $name
    if {[::enginelist::nameTaken $index $name]} {
        set suggestion [::enginecfg::uniquename $name]
        set answer [tk_messageBox -title scidCommunity -icon question \
                -type yesno -message [format $::tr(EngineNameInUse) $name $suggestion]]
        if {$answer ne "yes"} { return false }
        lset fields 0 $suggestion
        set name $suggestion
    }
    # The assignment is by name, so it must follow a rename before the old name
    # is replaced. Clearing first also handles a preset moved from one window to
    # the other: assigning the new key would otherwise leave the old name in
    # the slot it came from.
    set oldName [lindex [lindex $engines(list) $index] 0]
    if {$oldName ne $name} {
        ::enginecfg::renameRefs $oldName $name
    }
    ::enginecfg::clearShortcut $name
    if {$shortcut in {1 2}} {
        ::enginecfg::assignShortcut $shortcut $name
    }
    # applyEdit adds back whatever the dialog does not show (element 9) - or
    # stores the limits the dialog does show.
    ::enginelist::applyEdit $index $fields $limits
    # A ready engine window autosaves its live record when its configuration
    # frame closes; a stale element 9 there would persist the old limits again.
    set storedEntry [lindex $engines(list) $index]
    if {[llength $storedEntry] >= 10} {
        foreach var [info vars ::enginecfg::engConfig_*] {
            set live [set $var]
            if {[lindex $live 0] ne $name && [lindex $live 0] ne $oldName} { continue }
            set live [::enginelimits::pad $live]
            lset live 9 [lindex $storedEntry 9]
            set $var $live
        }
    }
    # Windows running this preset hold their own copy of the numbers; without
    # this the toolbar's next FocusOut writes the old ones back over the dialog's.
    # A legacy preset that still has no Limits element inherits the engine
    # window's global caps: syncing blanks into it would clear them. A window's
    # live record may still carry the name before a rename, so both are synced.
    if {$limits ne "" && [catch {dict get $limits depth}] == 0 &&
            [llength [lindex $engines(list) $index]] >= 10} {
        set movetime [expr {[dict exists $limits movetime] ? [dict get $limits movetime] : ""}]
        foreach n [lsort -unique [list $name $oldName]] {
            ::enginecfg::syncWindowLimits $n [dict get $limits depth] $movetime
        }
    }
    # The earlier refreshes ran while ::engines(list) still held the old name.
    # Repaint once the renamed preset is actually stored so shortcutEngine can
    # resolve it and the Tools entry keeps the engine's name.
    ::enginecfg::refreshShortcutMenus
    # The panel's snapshot was taken when it opened, so its Limits are older
    # than the ones applyEdit just stored: take the stored entry's before the
    # snapshot is written back.
    if {[info exists ::enginecfg::engConfig_editEngine]} {
        set snap [set ::enginecfg::engConfig_editEngine]
        catch {
            set stored [::enginecfg::get [lindex $snap 0]]
            if {$stored ne "" && [llength $stored] >= 10} {
                # A legacy preset opened as nine elements has no slot 9 yet;
                # without one the stale snapshot would drop the stored limits.
                while {[llength $snap] < 9} { lappend snap "" }
                if {[llength $snap] >= 10} {
                    lset snap 9 [lindex $stored 9]
                } else {
                    lappend snap [lindex $stored 9]
                }
                set ::enginecfg::engConfig_editEngine $snap
            }
        }
    }
    ::engineNoWin::saveEngineSetup editEngine
    ::enginelist::sort
    ::enginecfg::write
    return true
}

# ::enginelist::duplicate
#   Copies the preset at index as a complete spec (see ::enginecfg::duplicate),
#   writes the "Engine list" file and opens the copy for editing, so the user
#   can rename it: "Stockfish Deep" -> "Stockfish Quick Review".
#   Returns the new name, or "" if there was nothing to copy.
proc ::enginelist::duplicate {index} {
    global engines
    if {$index eq "" || $index < 0} { return "" }
    set newName [::enginecfg::add [::enginecfg::duplicate [lindex $engines(list) $index]]]
    if {$newName eq ""} { return "" }
    ::enginelist::sort
    set newIndex [lsearch -exact -index 0 $engines(list) $newName]
    if {$newIndex >= 0} {
        ::enginelist::edit $newIndex
    }
    return $newName
}

# ::enginelist::edit
#   Opens a dialog for editing an existing engine list entry (if
#   index >= 0), or adding a new entry (if index is -1).
#
proc ::enginelist::showHideOptionsFrame {id w enginevar callback col} {
    if { [winfo ismapped $w] } { grid forget $w ; return }
    grid $w -row 0 -column $col -rowspan 5 -sticky ne -padx 10
    set engine [set $enginevar]
    ::enginelist::initEngine $id $engine [list $callback $id $w]
}
proc ::enginelist::edit {index} {
    global engines
    if {$index == ""} { return }

    if {$index >= 0 } {
        set e [lindex $engines(list) $index]
        set engines(newEngine) 0
    } else {
        set name [::enginecfg::dlgNewLocal]
        if { $name eq ""} { return }
        set index [expr [llength $engines(list)] - 1]
        set engines(newEngine) 1
        set e [lindex $engines(list) $index]
        lset e 3 .
        set engines(newOptions) [lindex $e 8]
    }

    set engines(newIndex) $index
    set engines(newName) [lindex $e 0]
    set engines(newCmd) [lindex $e 1]
    set engines(newArgs) [lindex $e 2]
    set engines(newDir) [lindex $e 3]
    set engines(newElo) [lindex $e 4]
    set engines(newTime) [lindex $e 5]
    set engines(newURL) [lindex $e 6]
    set engines(newUCI) [lindex $e 7]
    set engines(newOptions) [lindex $e 8]
    # The preset's search limits, blank for "no limit". The dialog shows them so
    # a preset can be given limits before any engine has ever run.
    set lim [::enginelimits::of $e]
    set engines(newDepth) [dict get $lim depth]
    set engines(newMovetime) [dict get $lim movetime]
    # Which shortcut starts this preset. The value is the shortcut id, or
    # "none"; the association itself is kept by ::enginecfg and keyed by name.
    set engines(newShortcut) [::enginecfg::shortcutOf [lindex $e 0]]
    if {$engines(newShortcut) eq ""} { set engines(newShortcut) none }

    set engines(newDate) $::tr(None)
    if {$engines(newTime) > 0 } {
        set engines(newDate) [::enginelist::date $engines(newTime)]
    }

    set w .engineEdit
    win::createDialog $w
    ::setTitle $w scidCommunity

    set f [ttk::frame $w.f]
    grid $f -row 0 -column 0 -sticky nwe
    set row 0

    foreach i {Name Cmd Args Dir} {
        ttk::label $f.l$i -text $i
        if {[info exists ::tr(Engine$i)]} {
            $f.l$i configure -text $::tr(Engine$i)
        }
        ttk::entry $f.e$i -textvariable engines(new$i) -width 40
        grid $f.l$i -row $row -column 0 -sticky w
        grid $f.e$i -row $row -column 1 -sticky we

        if {$i == "Name"} {
            ::engineNoWin::createEngineOptionsFrame $w editEngine ::engines(newName) 4 ::enginelist::eng_messages all
            pack forget $w.editEngine.eng
            $w.optseditEngine.text configure -height 24
            grid $w.editEngine -in $f -column 2 -row $row
        }
        # Browse button for choosing an executable file:
        if {$i == "Cmd"} {
            ttk::button $f.b$i -text "..." -command {
                if {$::windowsOS} {
                    set ftype {
                        {"Applications" {".bat" ".exe"} }
                        {"All files" {"*"} }
                    }
                    set fName [tk_getOpenFile -initialdir $engines(newDir) \
                        -title "scidCommunity: [tr ToolsConfigureEngines]" -filetypes $ftype]
                } else {
                    set fName [tk_getOpenFile -initialdir $engines(newDir) \
                        -title "scidCommunity: [tr ToolsConfigureEngines]"]
                }
                if {$fName != ""} {
                    set engines(newCmd) $fName
                    .engineEdit.editEngine.opts configure -state enabled
                    # Set the directory from the executable path if possible:
                    set engines(newDir) [file dirname $fName]
                    if {$engines(newDir) == ""} { set engines(newDir) . }
                }
            }
            grid $f.b$i -row $row -column 2 -sticky we
        }

        if {$i == "Dir"} {
            ttk::button $f.current -text " . " -command {
                set engines(newDir) .
            }
            if {$::windowsOS} {
                ttk::button $f.user -text "scid.exe dir" -command {
                    set engines(newDir) $scidInstallDir
                }
            } else {
                ttk::button $f.user -text "~/.scid" -command {
                    set engines(newDir) $scidUserDir
                }
            }
            grid $f.current -row $row -column 2 -sticky we
            grid $f.user -row $row -column 3 -sticky we
        }
        incr row
    }

    grid columnconfigure $f 1 -weight 1
    # Mark required fields:
    $f.lName configure -font font_Bold
    $f.lCmd configure -font font_Bold
    $f.lDir configure -font font_Bold

    ttk::label $f.lElo -text $::tr(EngineElo)
    ttk::entry $f.eElo -textvariable engines(newElo) -justify right -width 5
    grid $f.lElo -row $row -column 0 -sticky w
    grid $f.eElo -row $row -column 1 -sticky w

    if {$engines(newUCI) == 3} {
        ttk::label $f.cbUci -text [tr DmCloudEngine] -font font_Bold
        catch { $f.eCmd configure -state readonly }
        catch { $f.bCmd state disabled }
    } else {
        ttk::checkbutton $f.cbUci -text UCI -variable engines(newUCI) -style Bold.TCheckbutton
    }
    grid $f.cbUci -row $row -column 1 -sticky e
    incr row

    # Search limits travel with the preset. A blank field is a preset that sets
    # no limit there; nothing is written for one that never had a Limits field.
    ttk::label $f.lLimits -text $::tr(EngineLimits)
    ttk::frame $f.limits
    ttk::label $f.limits.dlabel -text "$::tr(Depth):"
    ttk::entry $f.limits.depth -textvariable engines(newDepth) \
        -justify right -width 6 -validate key \
        -validatecommand {expr {[string is integer %P] || [string length %P] == 0}}
    ttk::label $f.limits.mlabel -text "$::tr(TimeMs):"
    ttk::entry $f.limits.movetime -textvariable engines(newMovetime) \
        -justify right -width 8 -validate key \
        -validatecommand {expr {[string is integer %P] || [string length %P] == 0}}
    pack $f.limits.dlabel $f.limits.depth $f.limits.mlabel $f.limits.movetime \
        -side left -padx {0 6}
    ::utils::tooltip::Set $f.limits.depth $::tr(EngineLimitsHint)
    ::utils::tooltip::Set $f.limits.movetime $::tr(EngineLimitsHint)
    grid $f.lLimits -row $row -column 0 -sticky w
    grid $f.limits -row $row -column 1 -columnspan 3 -sticky w
    incr row

    ttk::label $f.lShortcut -text $::tr(EngineShortcut)
    ttk::frame $f.shortcut
    ttk::radiobutton $f.shortcut.none -text $::tr(EngineShortcutNone) \
        -variable engines(newShortcut) -value none
    ttk::radiobutton $f.shortcut.f2 \
        -text [format [tr EngineShortcutWindow] 1 [::enginecfg::keyLabel 1]] \
        -variable engines(newShortcut) -value 1
    ttk::radiobutton $f.shortcut.f3 \
        -text [format [tr EngineShortcutWindow] 2 [::enginecfg::keyLabel 2]] \
        -variable engines(newShortcut) -value 2
    pack $f.shortcut.none $f.shortcut.f2 $f.shortcut.f3 -side left -padx {0 12}
    grid $f.lShortcut -row $row -column 0 -sticky w
    grid $f.shortcut -row $row -column 1 -sticky w
    incr row

    ttk::label $f.lTime -text $::tr(EngineTime)
    ttk::label $f.eTime -textvariable engines(newDate) -anchor w -width 1
    grid $f.lTime -row $row -column 0 -sticky w
    grid $f.eTime -row $row -column 1 -sticky we
    ttk::button $f.clearTime -text $::tr(Clear) -command {
        set engines(newTime) 0
        set engines(newDate) $::tr(None)
    }
    ttk::button $f.nowTime -text $::tr(Update) -command {
        set engines(newTime) [clock seconds]
        set engines(newDate) [::enginelist::date $engines(newTime)]
    }
    grid $f.clearTime -row $row -column 2 -sticky we
    grid $f.nowTime -row $row -column 3 -sticky we
    incr row

    ttk::button $f.ok -text OK -command {
        if {[string trim $engines(newName)] == ""  ||
            [string trim $engines(newCmd)] == ""  ||
            [string trim $engines(newDir)] == ""} {
            tk_messageBox -title scidCommunity -icon info \
                    -message "The Name, Command and Directory fields must not be empty."
        } elseif {![::enginelimits::valid depth $engines(newDepth)] ||
                  ![::enginelimits::valid movetime $engines(newMovetime)]} {
            # A half-typed or out-of-range limit is refused here, before
            # anything is written; the dialog keeps both fields so it can be
            # corrected without re-entering the preset.
            tk_messageBox -title scidCommunity -icon info \
                    -message $::tr(EngineLimitsInvalid)
        } elseif {[::enginelist::saveEdit $engines(newIndex) [list \
                $engines(newName) $engines(newCmd) \
                $engines(newArgs) $engines(newDir) \
                $engines(newElo) $engines(newTime) \
                $engines(newURL) $engines(newUCI) $engines(newOptions) ] \
                $engines(newShortcut) [list \
                depth $engines(newDepth) movetime $engines(newMovetime)]]} {
            destroy .engineEdit
        }
    }
    if { $engines(newEngine) } {
        set cancelCmd [list ::enginelist::cancelNewEngine $index]
        ttk::button $f.cancel -text $::tr(Cancel) -command "
            $cancelCmd
            destroy $w
        "
        bind $w <Escape> "
            $cancelCmd
            destroy $w
        "
        bind $w <Destroy> "
            if {\[winfo exists $w\]} {
                $cancelCmd
            }
            raise .enginelist
            focus .enginelist
        "
    } else {
        ttk::button $f.cancel -text $::tr(Cancel) -command "destroy $w"
        bind $w <Escape> "destroy $w"
        bind $w <Destroy> "raise .enginelist; focus .enginelist"
    }
    ttk::label $f.required -font font_Small -text $::tr(EngineRequired)
    grid $f.required -row $row -column 0 -columnspan 2 -sticky we
    grid $f.ok -row $row -column 2 -sticky we -pady { 10 0 }
    grid $f.cancel -row $row -column 3 -sticky we -pady { 10 0 }

    bind $w <Return> "$f.ok invoke"
    bind $w <F1> { helpWindow Engine Configure }
    focus $w.f.eName
    wm resizable $w 1 0
    catch {grab $w}
    # A new engine opens with its options already showing. This has to be the
    # last step: the options panel is sized from the whole form, and invoking
    # it before the rest of the widgets exist would fit it to a half-built
    # dialog.
    if { $engines(newEngine) } { $w.editEngine.opts invoke }
}

# ::enginelist::cancelNewEngine
#   Removes a new engine placeholder from the list when the user cancels
#   the engine creation dialog. This cleanup is needed when a temporary
#   engine was added by ::enginecfg::dlgNewLocal.
#
proc ::enginelist::cancelNewEngine {index} {
    global engines
    set engines(list) [lreplace $engines(list) $index $index]
    ::enginelist::sort
    ::enginecfg::write
}

proc ::enginelist::eng_messages {id w msg} {
    lassign $msg msgType msgData
    switch $msgType {
        "InfoConfig" {
            set msgData [lindex $msgData 2]
            if {$::engines(newEngine) && [set idx [lsearch -index 0 $msgData "myname"]] >=0} {
                set ::engines(newName) [lindex $msgData $idx 1]
            }
            ::engineNoWin::initEngineOptions $id $w $msgData
        }
        "InfoDisconnected" {
            ::engineNoWin::disconnected $id $msgData
        }
    }
}
