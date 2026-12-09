###
### dbselect.tcl: choose the databases a search runs on.
###
### The selector lists every database the program can find - the ones already
### open, whatever their location, plus every .si4/.si5 under the bases folder -
### and lets one or more of them be chosen for a search. A database that is not
### open is opened when the search runs, not while the list is being read, so
### browsing the folder costs nothing.
###

namespace eval ::dbselect {
    # The dialog's model while it is open: path -> record, and path -> 1.
    variable rows {}
    variable selected
    variable targetVar ""
    variable afterCommand ""
    variable win .dbselect
    # The frame the database list lives in. It is a notebook page when the
    # dialog also offers the views, and the window's own frame when it does not:
    # one list, two shapes, so the code that draws and reads it is written once.
    variable tabPath ""
    # What was ticked when the dialog opened, and whether OK is only worth
    # pressing when that changed. Editing a view's databases is a re-run of the
    # view's stack in every member: asking for the same membership again would
    # throw away the result on screen and compute it again.
    variable initialKeys {}
    variable requireChange 0
    # Whether OK is a choice the next window starts from. It is for the picker a
    # search opens; editing a view's membership is a change to that view, not a
    # new selection.
    variable remember 1
}

# Saved selections and the last one used. These are restored from the options
# file, which options.tcl loads before this file is sourced: a "variable
# presets {}" here would overwrite what was restored, and every preset would
# vanish on the next start. options.store sets the default only when nothing
# was restored.
::options.store ::dbselect::presets
::options.store ::dbselect::lastSelection

# Names this run of the program: what a saved set id was made in.
set ::dbselect::session [clock milliseconds]

# The check column: two 13x13 PNGs, transparent around the box so they sit on
# any theme's row colour.
set ::dbselect::imgOff [image create photo -format png -data [binary decode base64 {
iVBORw0KGgoAAAANSUhEUgAAAA0AAAANCAYAAABy6+R8AAAAIElEQVR42mNgIBc0NDT8JxajaCLW8FFNQ1ATySmCVAAASPNj2VXlqWEAAAAASUVORK5CYII=
}]]
set ::dbselect::imgOn [image create photo -format png -data [binary decode base64 {
iVBORw0KGgoAAAANSUhEUgAAAA0AAAANCAYAAABy6+R8AAAANUlEQVR42mNgIBc49Jz4TywehJpAgCRNMIBTE7IkNg04NcEUYdOA03nIgKSAwKVhgOKJVAAAsd1LSXrQu7kAAAAASUVORK5CYII=
}]]

# ::dbselect::CanonKey path
#   Identity of a database file. Open databases and folder entries are matched
#   through it, so a database that is open *and* sits in the bases folder is one
#   row, not two. Windows paths are case-insensitive.
proc ::dbselect::CanonKey {path} {
    if {$path eq ""} { return "<clipbase>" }
    # "<clipbase>" and "<memory:N>" are identities, not files.
    if {[string index $path 0] eq "<"} { return $path }
    set key [file normalize $path]
    # Fold where the file system folds: always on Windows, and on other systems
    # only when the file's volume ignores case (macOS APFS can be either way).
    if {$::tcl_platform(platform) eq "windows"
            || ([llength [info commands ::file::caseInsensitiveFile]]
                && [::file::caseInsensitiveFile $key])} {
        set key [string tolower $key]
    }
    return $key
}

# ::dbselect::PathOf base
#   The identity a selection uses for an open database: its file path,
#   "<clipbase>" for the clipbase, or "<memory:N>" for any other in-memory
#   database - the memory codec has no filename, so the handle is what tells
#   them apart.
proc ::dbselect::PathOf {base} {
    set file [sc_base filename $base]
    if {$file ne "<clipbase>"} { return $file }
    if {$base == [sc_info clipbase]} { return "<clipbase>" }
    return "<memory:$base>"
}

# ::dbselect::Bytes n
#   A memory figure for a human: "0 B", "640 KB", "180 MB", "1.2 GB".
proc ::dbselect::Bytes {n} {
    if {$n < 1024} { return "$n B" }
    if {$n < 1024 * 1024} { return "[expr {$n / 1024}] KB" }
    if {$n < 1024 * 1024 * 1024} {
        return "[format %.1f [expr {$n / (1024.0 * 1024)}]] MB"
    }
    return "[format %.1f [expr {$n / (1024.0 * 1024 * 1024)}]] GB"
}

# ::dbselect::FormatForFile path
#   The sc_base type a file is opened with, or "" when the extension is unknown.
proc ::dbselect::FormatForFile {path} {
    switch -- [string tolower [file extension $path]] {
        .si4 { return SCID4 }
        .si5 { return SCID5 }
        .pgn { return PGN }
        ""   { return SCID5 }
    }
    return ""
}

# ::dbselect::FormatLabel path
proc ::dbselect::FormatLabel {path} {
    switch -- [string tolower [file extension $path]] {
        .si4 { return "Scid 4" }
        .si5 { return "Scid 5" }
        .pgn { return "PGN" }
    }
    return ""
}

# ::dbselect::BasesDir
#   The folder the selector scans for databases, or "" when the program has no
#   bases folder (a test harness, a stripped install): the open databases are
#   still listed.
proc ::dbselect::BasesDir {} {
    if {[info exists ::scidBasesDir] && $::scidBasesDir ne ""} { return $::scidBasesDir }
    return ""
}

# ::dbselect::Folder path
#   Where a database sits, relative to the bases folder when it is inside it.
proc ::dbselect::Folder {path} {
    set dir [file dirname [file normalize $path]]
    set base [::dbselect::BasesDir]
    if {$base eq ""} { return $dir }
    set base [file normalize $base]
    if {$dir eq $base} { return "bases/" }
    if {[string first "$base[file separator]" $dir] == 0} {
        return "bases/[string range $dir [expr {[string length $base] + 1}] end]/"
    }
    return $dir
}

# ::dbselect::Scan dir ?depth?
#   Every Scid database and PGN database under dir: this folder and, one level
#   down, its subfolders. Hidden directories are skipped. Rows are keyed by
#   CanonKey, because a case-insensitive file system finds the same file twice.
#   The folder is read once and the extension compared folded: a case-sensitive
#   file system has games.Pgn and GAMES.SI5 as well as games.pgn.
proc ::dbselect::Scan {dir {depth 1}} {
    set found {}
    if {![file isdirectory $dir]} { return $found }
    foreach f [glob -nocomplain -directory $dir *] {
        if {![file isfile $f]} { continue }
        switch -- [string tolower [file extension $f]] {
            .si4 - .si5 - .pgn {
                dict set found [::dbselect::CanonKey $f] $f
            }
        }
    }
    set out [lsort -dictionary [dict values $found]]
    if {$depth > 0} {
        foreach sub [lsort -dictionary [glob -nocomplain -directory $dir -types d *]] {
            if {[string index [file tail $sub] 0] eq "."} { continue }
            set out [concat $out [::dbselect::Scan $sub [expr {$depth - 1}]]]
        }
    }
    return $out
}

# ::dbselect::ExtraValue base tag
#   A tag of an open database's extra info, or "".
proc ::dbselect::ExtraValue {base tag} {
    foreach {name value} [sc_base extra $base] {
        if {$name eq $tag} { return $value }
    }
    return ""
}

# ::dbselect::Stem path
proc ::dbselect::Stem {path} {
    return [file rootname [file tail $path]]
}

# ::dbselect::Available
#   Every row the selector can show, as a dict path -> record. The record holds
#   name, file, folder, format, games, memory, open (base handle or 0) and mem
#   ("measure" for an open database, "estimate" for a closed one).
proc ::dbselect::Available {} {
    variable rows
    set rows {}

    # Open databases first, so an open one is never shadowed by a folder row.
    foreach base [sc_base list] {
        set path [::dbselect::PathOf $base]
        set key [::dbselect::CanonKey $path]
        set file $path
        if {$key eq "<clipbase>"} {
            set name [::tr clipbase]
            set fmt "memory"
            set folder ""
        } elseif {[string match "<memory:*>" $key]} {
            set name [format "%s %s" [::tr Database] $base]
            set fmt "memory"
            set folder ""
        } else {
            set name [::dbselect::ExtraValue $base description]
            if {$name eq ""} { set name [::dbselect::Stem $file] }
            set fmt [::dbselect::FormatLabel $file]
            set folder [::dbselect::Folder $file]
        }
        array set mem [sc_base memory $base]
        dict set rows $key [dict create \
            path [expr {$key eq "<clipbase>" ? "<clipbase>" : $file}] \
            name $name file $file folder $folder format $fmt \
            games [sc_base numGames $base] memory $mem(total) \
            open $base source measure]
    }

    # Then the bases folder: games and description come from the file itself.
    foreach path [::dbselect::Scan [::dbselect::BasesDir]] {
        set key [::dbselect::CanonKey $path]
        if {[dict exists $rows $key]} { continue }
        if {[catch {sc_base describe $path} described]} {
            # PGN bases carry no index to read before they are opened: the
            # format comes from the file name, the game count is unknown.
            set fmt [::dbselect::FormatLabel $path]
            set games ""
            set desc ""
            set memory ""
        } else {
            lassign $described fmt games desc
            set fmt [string map {Scid4 "Scid 4" Scid5 "Scid 5"} $fmt]
            set memory [expr {$games * 56}]
        }
        set name [expr {$desc eq "" ? [::dbselect::Stem $path] : $desc}]
        dict set rows $key [dict create \
            path $path name $name file $path \
            folder [::dbselect::Folder $path] format $fmt \
            games $games memory $memory open 0 source estimate]
    }
    return $rows
}

# ::dbselect::Summary selection
#   One line saying what a search will run on.
proc ::dbselect::Summary {selection} {
    set paths [expr {[dict exists $selection paths] ? [dict get $selection paths] : {}}]
    set n [llength $paths]
    if {$n == 0} { return [::tr DBSelectNone] }

    set closed 0
    foreach path $paths {
        if {![::dbselect::IsOpen $path]} { incr closed }
    }
    if {$n == 1} {
        set name [::dbselect::NameOf [lindex $paths 0]]
        if {$closed} { return [format [::tr DBSelectOneClosed] $name] }
        return [format [::tr DBSelectOne] $name [::dbselect::HandleForPath [lindex $paths 0]]]
    }
    return [format [::tr DBSelectMany] $n $closed]
}

# ::dbselect::NameOf path
proc ::dbselect::NameOf {path} {
    if {$path eq "<clipbase>"} { return [::tr clipbase] }
    if {[string match "<memory:*>" $path]} {
        return [format "%s %s" [::tr Database] [string range $path 8 end-1]]
    }
    if {[catch {sc_base describe $path} described]} {
        return [::dbselect::Stem $path]
    }
    set desc [lindex $described 2]
    return [expr {$desc eq "" ? [::dbselect::Stem $path] : $desc}]
}

# ::dbselect::HandleForPath path
#   The open handle of a database, or 0. Matching goes through CanonKey so a
#   path that differs only in spelling still finds its database.
proc ::dbselect::HandleForPath {path} {
    if {[string match "<memory:*>" $path]} {
        set base [string range $path 8 end-1]
        if {[string is integer -strict $base] && [sc_base inUse $base]} { return $base }
        return 0
    }
    set key [::dbselect::CanonKey $path]
    foreach base [sc_base list] {
        if {[::dbselect::CanonKey [::dbselect::PathOf $base]] eq $key} { return $base }
    }
    return 0
}

proc ::dbselect::IsOpen {path} {
    return [expr {[::dbselect::HandleForPath $path] > 0}]
}

# ::dbselect::Resolve selection
#   The open handles a search needs, opening the databases that are not open.
#   Returns {ids {...} failed {...}}. The current database is put back after the
#   opens (sc_base open switches to what it opened) and the base menu refreshed.
proc ::dbselect::Resolve {selection} {
    set ids {}
    set failed {}
    set paths [expr {[dict exists $selection paths] ? [dict get $selection paths] : {}}]
    if {![llength $paths]} { return [dict create ids $ids failed $failed] }

    set current [sc_base current]
    set opened 0
    foreach path $paths {
        set base [::dbselect::HandleForPath $path]
        if {$base > 0} { lappend ids $base; continue }
        if {$path eq "<clipbase>"} { lappend ids [sc_info clipbase]; continue }
        set type [::dbselect::FormatForFile $path]
        if {$type eq "" || ![file readable $path]} {
            if {![file isdirectory $path]} { lappend failed $path; continue }
            lappend failed $path
            continue
        }
        if {[catch {sc_base open $type $path} result]} {
            # A namebase that lost names opens anyway and reports the handle as
            # the result of the error; the File menu treats that as a success,
            # so a search must search that database rather than fail it.
            if {$::errorCode eq $::ERROR::NameDataLoss
                    && [string is integer -strict $result] && $result > 0} {
                set base $result
            } else {
                lappend failed $path
                continue
            }
        } else {
            set base $result
        }
        if {$type eq "PGN" && [llength [info commands ::file::TagPgnBase]]} {
            # A PGN opened here must look like one opened from the File menu:
            # same type tag, same icon in the Switcher.
            ::file::TagPgnBase $base $path
        }
        incr opened
        lappend ids $base
    }

    if {$opened > 0} {
        # Opening a database made it current; the user's place is where it was.
        catch {sc_base switch $current}
        catch {menuUpdateBases}
        catch {::notify::DatabaseChanged}
    }
    return [dict create ids $ids failed $failed]
}

# ::dbselect::LastOrDefault
#   The selection a new search window starts from: the last one used, or the
#   current database. A selection that was remembered with a set returns the set
#   while it is still open, so the next search refines what is on screen instead
#   of searching the same databases again. A set does not survive a restart: the
#   selection then falls back to the databases it was searched over.
proc ::dbselect::LastOrDefault {} {
    set last $::dbselect::lastSelection
    set paths [expr {[dict exists $last paths] ? [dict get $last paths] : {}}]
    set id ""
    catch { set id [dict get $last id] }
    # Set ids start again at set1 in every session, so an id saved by an earlier
    # one can name an unrelated set now: only this session's ids are believed.
    set session $::dbselect::session
    catch { set session [dict get $last session] }
    if {$session ne $::dbselect::session} { set id "" }
    if {$id ne "" && [llength [info commands ::searchsets::Get]]
            && [::searchsets::Get $id] ne ""} {
        return [dict create kind set id $id paths $paths]
    }
    if {[llength $paths]} {
        return [dict create kind databases paths $paths]
    }
    return [dict create kind databases paths [list [::dbselect::PathOf [sc_base current]]]]
}

# ::dbselect::Remember selection
#   Records the selection the next search starts from. The set, when the
#   selection names one, travels with the databases it was searched over: a set
#   lives in this session, and the paths are what a later session can still use.
proc ::dbselect::Remember {selection} {
    set paths [expr {[dict exists $selection paths] ? [dict get $selection paths] : {}}]
    set durable [::dbselect::DurablePaths $paths]
    set id ""
    catch { set id [dict get $selection id] }
    if {$id ne ""} {
        set ::dbselect::lastSelection [dict create kind set id $id \
            session $::dbselect::session paths $durable]
    } else {
        set ::dbselect::lastSelection [dict create kind databases paths $durable]
    }
}

# ::dbselect::DurablePaths paths
#   The paths of a selection that still mean the same thing after a restart. An
#   in-memory database is identified by its slot and nothing else, so a saved
#   "<memory:5>" would name whatever database holds slot 5 in the next session.
#   It is left out of what is remembered; the Clipbase has its own identity and
#   stays.
proc ::dbselect::DurablePaths {paths} {
    set out {}
    foreach path $paths {
        if {[string match "<memory:*>" $path]} { continue }
        lappend out $path
    }
    return $out
}

# ::dbselect::PresetNames
proc ::dbselect::PresetNames {} {
    return [lsort -dictionary [dict keys $::dbselect::presets]]
}

# ::dbselect::PresetApply name
#   Tick the databases of a preset (paths that no longer exist are skipped).
proc ::dbselect::PresetApply {name} {
    variable selected
    variable rows
    if {![dict exists $::dbselect::presets $name]} { return }
    array unset selected
    foreach path [dict get $::dbselect::presets $name] {
        set key [::dbselect::CanonKey $path]
        if {[dict exists $rows $key]} { set selected($key) 1 }
    }
    ::dbselect::Redraw
}

# ::dbselect::DefaultPresetName paths
#   The databases' names joined with " + ", in the order given: the name a new
#   preset starts with.
proc ::dbselect::DefaultPresetName {paths} {
    set names {}
    foreach path $paths { lappend names [::dbselect::NameOf $path] }
    return [join $names " + "]
}

# ::dbselect::SelectedKeys
#   Checked rows in display order.
proc ::dbselect::SelectedKeys {} {
    set keys {}
    foreach key [::dbselect::RowKeys] {
        if {[info exists ::dbselect::selected($key)]} { lappend keys $key }
    }
    return $keys
}

proc ::dbselect::RowKeys {} {
    variable rows
    set keys [dict keys $rows]
    return [lsort -dictionary -command ::dbselect::CompareRows $keys]
}

proc ::dbselect::CompareRows {a b} {
    set na [string tolower [dict get $::dbselect::rows $a name]]
    set nb [string tolower [dict get $::dbselect::rows $b name]]
    set cmp [string compare $na $nb]
    if {$cmp != 0} { return $cmp }
    # Same name: a Scid 4 and a Scid 5 of the same database are two files.
    return [string compare [dict get $::dbselect::rows $a file] [dict get $::dbselect::rows $b file]]
}

# ::dbselect::Open varName ?-parent window? ?-command script?
#   The selector. On OK it writes a selection dict to varName:
#       {kind databases paths {<path> ...}}
#   and then runs -command, so the window that owns the target can redraw what
#   it says. -parent makes the dialog a transient of that window: it stays in
#   front of it instead of burying it, and hands the focus back when it closes.
proc ::dbselect::Open {varName args} {
    variable win
    variable rows
    variable selected
    array set o {-parent "" -command "" -tabs both -select "" -title "" \
                -requirechange 0 -remember 1}
    array set o $args
    if {[winfo exists $win]} { destroy $win }

    set ::dbselect::targetVar $varName
    set ::dbselect::afterCommand $o(-command)
    set rows [::dbselect::Available]
    array unset selected

    set current [uplevel #0 [list set $varName]]
    # A set target opens on the Sets tab with the set selected and the databases
    # tab left empty: pre-ticking the set's members would make the databases tab
    # read as the current selection, and its OK button would quietly turn the set
    # back into the databases it was searched over.
    set curSet ""
    catch { set curSet [dict get $current id] }
    if {$curSet ne "" && [llength [info commands ::searchsets::Get]]} {
        if {[catch {::searchsets::Get $curSet} rec] || $rec eq ""} { set curSet "" }
    }
    if {[llength $o(-select)]} {
        # The caller knows what is selected better than the target does: a view's
        # databases arrive this way, and so does a selection the caller built.
        foreach path $o(-select) {
            set key [::dbselect::CanonKey $path]
            if {[dict exists $rows $key]} { set selected($key) 1 }
        }
    } elseif {$curSet eq "" && [dict exists $current paths]} {
        foreach path [dict get $current paths] {
            set key [::dbselect::CanonKey $path]
            if {[dict exists $rows $key]} { set selected($key) 1 }
        }
    }

    ::win::createDialog $win
    if {$o(-title) ne ""} {
        wm title $win "scidCommunity: $o(-title)"
    } else {
        wm title $win "scidCommunity: [::tr DBSelectTitle]"
    }
    wm minsize $win 720 380
    if {$o(-parent) ne "" && [winfo exists $o(-parent)]} {
        bind $win <Destroy> [list ::dbselect::AfterClose $o(-parent)]
    }

    # One list, two shapes. The views tab is only built when the dialog offers
    # both, and then it is a notebook; asked for the databases alone - which is
    # what editing a view's membership asks for - the list is the window's own
    # frame and there is no strip to suggest there is somewhere else to go.
    if {$o(-tabs) eq "databases"} {
        set nb ""
        set tab [ttk::frame $win.databases -padding 6]
        pack $tab -fill both -expand 1
    } else {
        set nb [ttk::notebook $win.nb -padding 4]
        pack $nb -fill both -expand 1
        set tab [ttk::frame $nb.databases -padding 6]
        $nb add $tab -text [::tr SelectDatabases]
    }
    set ::dbselect::tabPath $tab

    # Presets of database selections -------------------------------------------------
    ttk::frame $tab.preset
    ttk::label $tab.preset.label -text [::tr SelectDBPreset]
    ttk::combobox $tab.preset.combo -state readonly -width 32 \
        -values [::dbselect::PresetNames]
    ttk::button $tab.preset.save -text "[::tr Save]…" \
        -command ::dbselect::PromptSavePreset
    ttk::button $tab.preset.delete -text [::tr Delete] \
        -command ::dbselect::PromptDeletePreset
    pack $tab.preset.label -side left
    pack $tab.preset.combo -side left -padx 4
    pack $tab.preset.save -side left -padx 2
    pack $tab.preset.delete -side left
    grid $tab.preset -row 0 -column 0 -columnspan 2 -sticky ew -pady {0 6}

    # One tree: open and not open together, keyed by file -----------------------------
    ttk::treeview $tab.tree -show {tree headings} -selectmode none \
        -columns {name status games memory file folder} -height 14
    set tv $tab.tree
    $tv heading #0 -text ""
    $tv column #0 -width 26 -stretch 0
    $tv heading name -text [::tr DBColumnName]
    $tv column name -width 200 -stretch 1
    $tv heading status -text [::tr DBColumnStatus]
    $tv column status -width 150 -stretch 0
    $tv heading games -text [::tr DBColumnGames]
    $tv column games -width 90 -stretch 0 -anchor e
    $tv heading memory -text [::tr DBColumnMemory]
    $tv column memory -width 90 -stretch 0 -anchor e
    $tv heading file -text [::tr DBColumnFile]
    $tv column file -width 200 -stretch 0
    $tv heading folder -text [::tr DBColumnFolder]
    $tv column folder -width 110 -stretch 0
    ttk::scrollbar $tab.ys -orient vertical -command [list $tv yview]
    $tv configure -yscrollcommand [list $tab.ys set]
    grid $tv -row 1 -column 0 -sticky nsew
    grid $tab.ys -row 1 -column 1 -sticky ns
    grid rowconfigure $tab 1 -weight 1
    grid columnconfigure $tab 0 -weight 1

    bind $tv <Button-1> { ::dbselect::Click %x %y }
    bind $tv <space> { ::dbselect::ToggleFocus; break }
    bind $tv <Return> { ::dbselect::Accept }

    # Sets: what searches over several databases found, still open -------------------
    #   A set is a search result with no database of its own to live in, so it is
    #   chosen here the way a database is: picking one makes the next search run
    #   inside it, and closing one gives its filters back.
    #   The module may not be loaded at all - a program built without it, or a
    #   harness that drives this dialog alone - and then there is nothing to list.
    set stab $nb.sets
    if {$nb ne "" && [llength [info commands ::searchsets::List]]} {
    ttk::frame $stab -padding 6
    $nb add $stab -text [::tr DBSelectSets]
    ttk::label $stab.hint -text [::tr DBSelectSetsHint] -anchor w
    ttk::treeview $stab.tree -show headings -selectmode browse \
        -columns {set games} -height 8
    set st $stab.tree
    $st heading set -text [::tr DBSelectSet]
    $st column set -width 340 -stretch 1
    $st heading games -text [::tr DBColumnGames]
    $st column games -width 90 -stretch 0 -anchor e
    ttk::scrollbar $stab.ys -orient vertical -command [list $st yview]
    $st configure -yscrollcommand [list $stab.ys set]
    ttk::frame $stab.buttons
    ttk::button $stab.buttons.use -text [::tr DBSelectSetUse] \
        -command ::dbselect::UseSet
    ttk::button $stab.buttons.close -text [::tr DBSelectSetClose] \
        -command ::dbselect::CloseSet
    pack $stab.buttons.use $stab.buttons.close -side left -padx {0 4}
    grid $stab.hint -row 0 -column 0 -columnspan 2 -sticky w -pady {0 6}
    grid $st -row 1 -column 0 -sticky nsew
    grid $stab.ys -row 1 -column 1 -sticky ns
    grid $stab.buttons -row 2 -column 0 -columnspan 2 -sticky w -pady {6 0}
    grid rowconfigure $stab 1 -weight 1
    grid columnconfigure $stab 0 -weight 1
    bind $st <Double-1> { ::dbselect::UseSet }
    bind $st <Return> { ::dbselect::UseSet }
    }

    # Footer ---------------------------------------------------------------------------
    set foot [ttk::frame $win.foot -padding {0 6 0 0}]
    pack $foot -fill x
    ttk::button $foot.allopen -text [::tr SearchAllOpenDatabases] \
        -command ::dbselect::SelectAllOpen
    ttk::button $foot.clear -text [::tr Clear] -command ::dbselect::ClearSelection
    ttk::label $foot.count -text "" -anchor w
    ttk::button $foot.cancel -text [::tr Cancel] -command [list destroy $win]
    ttk::button $foot.ok -text OK -command ::dbselect::Accept
    pack $foot.allopen $foot.clear -side left -padx {0 4}
    pack $foot.count -side left -padx 8
    pack $foot.ok $foot.cancel -side right -padx {4 0}

    bind $win <Escape> [list destroy $win]
    bind $tab.preset.combo <<ComboboxSelected>> {
        ::dbselect::PresetApply [%W get]
    }

    set ::dbselect::requireChange $o(-requirechange)
    set ::dbselect::remember $o(-remember)
    set ::dbselect::initialKeys [lsort [::dbselect::SelectedKeys]]
    ::dbselect::Redraw
    ::dbselect::RedrawSets
    if {[llength [info commands ::searchsets::List]]} {
        bind $win <<NotifySearchSets>> ::dbselect::RedrawSets
    }
    # Opened on a set, the picker shows that set: on the Sets tab, with its row
    # selected. Landing on the databases tab with the set's members ticked would
    # read as "the selection is these databases", and pressing OK there would
    # demote a set target to the databases it was searched over.
    set curId $curSet
    if {$curId ne "" && [winfo exists $stab.tree]} {
        if {[llength [$stab.tree children {}]] &&
                [$stab.tree exists $curId]} {
            $stab.tree selection set $curId
            $stab.tree see $curId
            $nb select $stab
        }
    }
    bind $nb <<NotebookTabChanged>> ::dbselect::UpdateOk
    if {[winfo exists $stab.tree]} {
        bind $stab.tree <<TreeviewSelect>> +::dbselect::UpdateOk
    }
    ::dbselect::UpdateOk
    if {$o(-parent) ne "" && [winfo exists $o(-parent)]} {
        # A transient dialog on its owner: it opens over the window that asked
        # for it, and closing it does not leave that window buried.
        wm transient $win $o(-parent)
        ::tk::PlaceWindow $win widget $o(-parent)
    } else {
        ::tk::PlaceWindow $win widget .
    }
    focus $tv
    grab $win
}

# ::dbselect::AfterClose parent
#   The dialog went away - OK or Cancel. The window that owns the selection
#   gets the focus back, whether or not the selection changed.
proc ::dbselect::AfterClose {parent} {
    if {[winfo exists $parent]} {
        catch {raise $parent}
        catch {focus -force $parent}
    }
}

# ::dbselect::Redraw
#   Rebuild the rows from the model: checkbox image, then the columns.
proc ::dbselect::Redraw {} {
    variable win
    variable rows
    set tv $::dbselect::tabPath.tree
    if {![winfo exists $tv]} { return }
    # A tick redraws the whole list. Keep the row the keyboard is on and the
    # scroll position: otherwise Space ticks one row and the focus is gone.
    set keepFocus [$tv focus]
    set keepView {}
    catch { set keepView [$tv yview] }
    $tv delete [$tv children {}]

    set selectedCount 0
    set closedCount 0
    foreach key [::dbselect::RowKeys] {
        set rec [dict get $rows $key]
        set on [info exists ::dbselect::selected($key)]
        if {$on} {
            incr selectedCount
            if {![dict get $rec open]} { incr closedCount }
        }
        set open [dict get $rec open]
        set status [expr {$open
            ? [format [::tr DBStatusOpen] $open]
            : [::tr DBStatusClosed]}]
        # A PGN base is not read before it is opened, so its game count and
        # memory are unknown: an empty cell, not a zero that reads as empty.
        set games [dict get $rec games]
        set gamesText [expr {$games eq "" ? "" : [::utils::thousands $games 100000]}]
        set mem ""
        if {[dict get $rec memory] ne ""} {
            set mem [::dbselect::Bytes [dict get $rec memory]]
            if {[dict get $rec source] eq "estimate"} { set mem "\u2248 $mem" }
        }
        set file [dict get $rec file]
        if {[dict get $rec format] eq "memory"} {
            set file [expr {$file eq "<clipbase>" ? [::tr clipbase] : "-"}]
        } else {
            set file "[file tail $file]  ([dict get $rec format])"
        }
        $tv insert {} end -id $key -image [expr {$on ? $::dbselect::imgOn : $::dbselect::imgOff}] \
            -values [list [dict get $rec name] $status \
                        $gamesText $mem $file [dict get $rec folder]]
    }

    set text [expr {$selectedCount == 0
        ? [::tr DBSelectNone]
        : [format [::tr DBSelectPicked] $selectedCount $closedCount]}]
    $win.foot.count configure -text $text
    set changed 1
    if {$::dbselect::requireChange} {
        set changed [expr {[lsort [::dbselect::SelectedKeys]] ne $::dbselect::initialKeys}]
    }
    set ::dbselect::okDatabases [expr {$selectedCount && $changed}]
    ::dbselect::UpdateOk
    if {$keepFocus ne "" && [lsearch -exact [$tv children {}] $keepFocus] >= 0} {
        $tv focus $keepFocus
    }
    if {[llength $keepView] == 2} {
        catch { eval [list $tv yview] $keepView }
    }
}

proc ::dbselect::Toggle {key} {
    if {[info exists ::dbselect::selected($key)]} {
        unset ::dbselect::selected($key)
    } else {
        set ::dbselect::selected($key) 1
    }
    ::dbselect::Redraw
}

proc ::dbselect::ToggleFocus {} {
    set tv $::dbselect::tabPath.tree
    set key [$tv focus]
    if {$key ne ""} { ::dbselect::Toggle $key }
}

proc ::dbselect::Click {x y} {
    set tv $::dbselect::tabPath.tree
    set key [$tv identify row $x $y]
    if {$key eq ""} { return }
    ::dbselect::Toggle $key
}

proc ::dbselect::SelectAllOpen {} {
    variable rows
    variable selected
    array unset selected
    foreach key [dict keys $rows] {
        if {[dict get $rows $key open]} { set selected($key) 1 }
    }
    ::dbselect::Redraw
}

proc ::dbselect::ClearSelection {} {
    array unset ::dbselect::selected
    ::dbselect::Redraw
}

# ::dbselect::RedrawSets
#   The sets tab, from ::searchsets: one row per open set, named the way its view
#   names it - its databases and its number - and how many games it holds. A set
#   has no file to point at, so the row is its whole identity here.
proc ::dbselect::RedrawSets {} {
    variable win
    if {[llength [info commands ::searchsets::List]] == 0} { return }
    if {![winfo exists $win.nb.sets.tree]} { return }
    set st $win.nb.sets.tree
    # The rows are drawn again, and the reader's choice with them: a search run
    # elsewhere must not leave Close pointing at nothing - or at something else.
    # The reader's choice is a view, so it survives the row standing for a
    # later set than the one that was there when they made it.
    set keep [lindex [$st selection] 0]
    set keepNo ""
    if {$keep ne ""} { catch { set keepNo [::searchsets::Number $keep] } }
    $st delete [$st children {}]
    # One row per view. A view's number belongs to the view, so every set that
    # carries it - the one a refine replaced and the one it produced - is the
    # same view; listing them one by one is listing one view once per search.
    # The row stands for the tail: the set the view is showing, or the newest
    # set in the chain when the view is closed.
    set rows [dict create]
    set shown [dict create]
    foreach id [::searchsets::List] {
        if {[::searchsets::Get $id] eq ""} { continue }
        set no [::searchsets::Number $id]
        dict set rows $no $id
        if {[llength [info commands ::merged::WinFor]] &&
                [::merged::WinFor $id] ne ""} {
            dict set shown $no $id
        }
    }
    foreach {no id} $shown { dict set rows $no $id }
    foreach no [lsort -dictionary [dict keys $rows]] {
        set id [dict get $rows $no]
        $st insert {} end -id $id -values [list \
            [::searchsets::Name $id] \
            [::utils::thousands [::searchsets::Games $id] 100000]]
    }
    set want $keep
    if {$keepNo ne ""} {
        foreach {no id} $rows {
            if {$no eq $keepNo} { set want $id }
        }
    }
    if {$want ne "" && [$st exists $want]} { $st selection set $want }
    ::dbselect::UpdateOk
}

# ::dbselect::UpdateOk
#   OK follows the tab in front: on the Sets tab it is Use, and is available for
#   a set; on the databases tab it needs a changed, non-empty selection.
proc ::dbselect::UpdateOk {} {
    variable win
    if {![winfo exists $win.foot.ok]} { return }
    set on [expr {[info exists ::dbselect::okDatabases] && $::dbselect::okDatabases}]
    set active ""
    catch { set active [$win.nb select] }
    if {$active ne "" && $active eq "$win.nb.sets"} {
        set on [expr {[::dbselect::SetId] ne ""}]
    }
    $win.foot.ok configure -state [expr {$on ? "normal" : "disabled"}]
}

# ::dbselect::SetId
#   The set the sets tab has selected, or "".
proc ::dbselect::SetId {} {
    variable win
    if {![winfo exists $win.nb.sets.tree]} { return "" }
    set id [lindex [$win.nb.sets.tree selection] 0]
    if {$id ne ""} { return $id }
    # Nothing highlighted: a picker opened on a set is still about that set, so
    # Use keeps it rather than doing nothing.
    set cur ""
    catch { set cur [uplevel #0 [list set $::dbselect::targetVar]] }
    set id ""
    catch { set id [dict get $cur id] }
    if {$id ne "" && [llength [info commands ::searchsets::Get]] &&
            [::searchsets::Get $id] ne ""} {
        return $id
    }
    return ""
}

# ::dbselect::UseSet
#   Make the next search run inside the selected set: the selection it was made
#   over, and the set itself, so the search starts from the set's own filters.
proc ::dbselect::UseSet {} {
    variable win
    set id [::dbselect::SetId]
    if {$id eq ""} { return }
    set rec [::searchsets::Get $id]
    if {$rec eq ""} { return }
    set selection [dict create kind set id $id paths [dict get $rec paths]]
    # The set is what the next search refines - here and in the next window.
    if {$::dbselect::remember} { ::dbselect::Remember $selection }
    uplevel #0 [list set $::dbselect::targetVar $selection]
    set cmd $::dbselect::afterCommand
    set ::dbselect::afterCommand ""
    destroy $win
    if {$cmd ne ""} { uplevel #0 $cmd }
    return
}

# ::dbselect::CloseSet
#   Give the selected set's filters back and drop it from the list.
proc ::dbselect::CloseSet {} {
    # Only a row the reader has selected: the set the picker was opened on is
    # the fallback of Use, not something Close may act on unasked.
    set id ""
    if {[winfo exists $::dbselect::win.nb.sets.tree]} {
        set id [lindex [$::dbselect::win.nb.sets.tree selection] 0]
    }
    if {$id eq ""} { return }
    ::searchsets::Close $id
    ::dbselect::RedrawSets
    return
}

# ::dbselect::Accept
#   Write the selection to the caller's variable, remember it as the default,
#   close, and tell the caller the selection changed.
proc ::dbselect::Accept {} {
    variable win
    variable rows
    # The tab decides what is being chosen. Accept from the Sets tab is Use; the
    # databases tab cannot demote a set target by being the one on screen.
    set setsTab "${win}.nb.sets"
    set active ""
    if {[winfo exists $setsTab]} {
        catch { set active [${win}.nb select] }
        if {$active eq $setsTab} {
            ::dbselect::UseSet
            return
        }
    }
    set paths {}
    foreach key [::dbselect::SelectedKeys] {
        lappend paths [dict get $rows $key path]
    }
    if {![llength $paths]} { return }
    # Return reaches Accept where the OK button is greyed out: the same rule has
    # to hold here, or a keystroke recomputes a result nobody changed.
    if {$::dbselect::requireChange &&
            [lsort [::dbselect::SelectedKeys]] eq $::dbselect::initialKeys} {
        return
    }
    set selection [dict create kind databases paths $paths]
    # Picking databases means "a new set": whatever set the last search made is
    # not what this selection refines. A membership edit is not a pick of
    # databases to search - it changes the view - so it leaves the remembered
    # selection alone.
    if {$::dbselect::remember} { ::dbselect::Remember $selection }
    uplevel #0 [list set $::dbselect::targetVar $selection]
    # Read before the window is destroyed: the <Destroy> binding runs first.
    set cmd $::dbselect::afterCommand
    set ::dbselect::afterCommand ""
    destroy $win
    if {$cmd ne ""} { uplevel #0 $cmd }
    return
}

# ::dbselect::PromptSavePreset
#   Ask for a name - prefilled with the selected databases - and store the
#   selection under it. Saving under an existing name replaces it.
proc ::dbselect::PromptSavePreset {} {
    if {![llength [::dbselect::SelectedKeys]]} { return }

    set d .dbselect_save
    if {[winfo exists $d]} { destroy $d }
    ::win::createDialog $d
    wm resizable $d 0 0
    ::setTitle $d [::tr SavePreset]

    ttk::label $d.label -text [::tr PresetName] -anchor w
    ttk::entry $d.entry -width 46
    $d.entry insert 0 [::dbselect::DefaultPresetName [::dbselect::SelectedPaths]]
    ttk::label $d.note -text "" -anchor w
    ttk::label $d.hint -text [::tr DBPresetHint] -anchor w -justify left \
        -wraplength 420

    pack $d.label -fill x -padx 10 -pady {10 2}
    pack $d.entry -fill x -padx 10
    pack $d.note -fill x -padx 10 -pady {4 0}
    pack $d.hint -fill x -padx 10 -pady {4 0}

    # Say so while the name would replace a saved preset, before Save is pressed.
    set note $d.note
    proc ::dbselect::UpdateReplaceNote {entry note} {
        if {[dict exists $::dbselect::presets [$entry get]]} {
            $note configure -text [::tr DBPresetReplace]
        } else {
            $note configure -text ""
        }
    }
    bind $d.entry <KeyRelease> [list ::dbselect::UpdateReplaceNote $d.entry $note]
    ::dbselect::UpdateReplaceNote $d.entry $note

    dialogbutton $d.cancel -text [::tr Cancel] -command [list destroy $d]
    dialogbutton $d.ok -text [::tr Save] -command [list ::dbselect::SavePreset $d]
    ::packdlgbuttons $d.ok $d.cancel

    bind $d.entry <Return> [list $d.ok invoke]
    bind $d <Escape> [list $d.cancel invoke]
    focus $d.entry
    grab $d
    ::tk::PlaceWindow $d widget .
}

# ::dbselect::SavePreset dialog
#   Store the current selection under the dialog's name and select it in the
#   combo. An existing preset of that name is replaced.
proc ::dbselect::SavePreset {d} {
    set name [$d.entry get]
    if {$name eq ""} { return }
    # A preset is read back in another session: an in-memory member would name a
    # different database there, so only durable paths are stored.
    set paths [::dbselect::DurablePaths [::dbselect::SelectedPaths]]
    if {![llength $paths]} { return }
    dict set ::dbselect::presets $name $paths
    set combo $::dbselect::tabPath.preset.combo
    $combo configure -values [::dbselect::PresetNames]
    $combo set $name
    destroy $d
}

# ::dbselect::SelectedPaths
proc ::dbselect::SelectedPaths {} {
    set paths {}
    foreach key [::dbselect::SelectedKeys] {
        lappend paths [dict get $::dbselect::rows $key path]
    }
    return $paths
}

# ::dbselect::PromptDeletePreset
#   Delete the preset shown in the combo, after asking.
proc ::dbselect::PromptDeletePreset {} {
    set combo $::dbselect::tabPath.preset.combo
    set name [$combo get]
    if {$name eq "" || ![dict exists $::dbselect::presets $name]} { return }
    set answer [tk_messageBox -parent $::dbselect::win -type yesno -icon question \
        -title [::tr Delete] -message [format [::tr DBPresetDelete] $name]]
    if {$answer ne "yes"} { return }
    dict unset ::dbselect::presets $name
    $combo configure -values [::dbselect::PresetNames]
    $combo set ""
}
