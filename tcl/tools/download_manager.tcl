# Copyright (C) 2026 scidCommunity contributors
# SPDX-License-Identifier: GPL-2.0-or-later

########################################################################
# download_manager.tcl: Unified Download Manager dialog for scidCommunity
#
# Inspired by En-Croissant's download workflow, rendered in scidCommunity's
# native Tk/ttk popup style (win::createDialog, ttk::notebook, ttk::treeview,
# ttk::labelframe, bottom progress bar + Stop / Install / Close bar).
#
# Categories (3 top-level tabs):
#   1. Engines
#      1.1 Local  -> FOSS UCI engines (Stockfish, Reckless, PlentyChess,
#                    pawnocchio, Obsidian, Gaia, Viridithas, Caissa, Berserk,
#                    Lc0, Maia Chess, Fairy-Stockfish)
#      1.2 Cloud  -> Lichess Cloud (lichess.org), ChessDB (chessdb.cn)
#      1.3 Other (Lucas Chess) -> Archive & Elo-calibrated sparring engines
#                                 from Lucas Chess R6 (deduplicated against Local)
#   2. Databases
#      2.1 Local  -> Lumbra's Gigabase, Ajedrez Data (Corr / OTB), MillionBase
#   3. Studies
#      3.1 Endgames    (Lichess Study & Listudy + URL/ID/Username import)
#      3.2 Openings    (Lichess Study & Listudy + URL/ID/Username import)
#      3.3 Middlegames (Lichess Study & Listudy + URL/ID/Username import)
########################################################################

namespace eval ::downloadmgr {
    variable win ".downloadManager"
    variable busy 0
    variable activeBackend ""
    variable closing 0
    variable statusText ""
    variable detailTitle ""
    variable detailMeta ""
    variable detailDesc ""
    variable detailUrl ""
    variable detailEnginePreset ""

    # Filter & input variables per view
    variable filter
    array set filter {
        engines_local ""
        engines_lucas ""
        databases     ""
        endgames      ""
        openings      ""
        middlegames   ""
    }
    variable sourceFilter
    array set sourceFilter {
        endgames    "All"
        openings    "All"
        middlegames "All"
    }
    variable directUrl
    array set directUrl {
        endgames    ""
        openings    ""
        middlegames ""
    }
    variable lichessUser
    array set lichessUser {
        endgames    ""
        openings    ""
        middlegames ""
    }

    # Extra studies fetched dynamically via Lichess user lookup, keyed by category.
    variable fetchedStudies
    array set fetchedStudies {
        endgames    {}
        openings    {}
        middlegames {}
    }

    # Map row ID -> item dict for active treeviews.
    variable rowData
    array set rowData {}

    # Current selection context: {kind key dict}
    variable selected {}
}

# ########################################################################
# Entry point
# ########################################################################

proc ::downloadmgr::open {{initialTab ""}} {
    variable win
    if {[winfo exists $win]} {
        wm deiconify $win
        raise $win
        focus $win
        ::downloadmgr::selectInitialTab_ $initialTab
        ::downloadmgr::refreshAll
        return
    }

    set w $win
    win::createDialog $w 10 -remember 1
    ::setTitle $w "scidCommunity: [tr ToolsDownloadManager]"
    wm minsize $w 780 520

    # Top-level 3-category notebook: Engines | Databases | Studies
    ttk::notebook $w.nb
    pack $w.nb -side top -fill both -expand 1 -pady {0 6}

    ::downloadmgr::buildEnginesTab_ $w.nb
    ::downloadmgr::buildDatabasesTab_ $w.nb
    ::downloadmgr::buildStudiesTab_ $w.nb

    # Detail box for the currently selected item
    ttk::labelframe $w.detail -text [tr DmDetails] -padding {8 6}
    pack $w.detail -side top -fill x -pady {0 6}

    ttk::frame $w.detail.head
    ttk::label $w.detail.head.title -textvariable ::downloadmgr::detailTitle \
        -font font_Bold -anchor w
    ttk::button $w.detail.head.openeng -text [tr EngineOpenWindow] \
        -command ::downloadmgr::openSelectedEngine
    ttk::button $w.detail.head.web -text [tr DmOpenWebsite] \
        -command ::downloadmgr::openSelectedUrl
    pack $w.detail.head.title -side left -fill x -expand 1
    pack $w.detail.head.web -side right -padx {4 0}
    pack $w.detail.head.openeng -side right -padx {4 0}
    pack $w.detail.head -side top -fill x

    ttk::label $w.detail.meta -textvariable ::downloadmgr::detailMeta \
        -font font_Small -anchor w
    pack $w.detail.meta -side top -fill x -pady {2 2}

    ttk::label $w.detail.desc -textvariable ::downloadmgr::detailDesc \
        -anchor w -justify left -wraplength 660
    pack $w.detail.desc -side top -fill x
    bind $w.detail <Configure> [list ::downloadmgr::resizeWrap_ $w.detail.desc %w]

    # Bottom separator + action buttons + progress bar (matching Material Search style)
    ttk::separator $w.sep -orient horizontal
    pack $w.sep -side top -fill x -pady {2 6}

    ttk::frame $w.actions
    pack $w.actions -side top -fill x -pady {0 6}

    set ::downloadmgr::statusText [tr DmReady]
    ttk::label $w.actions.status -textvariable ::downloadmgr::statusText -anchor w
    pack $w.actions.status -side left -fill x -expand 1 -padx {0 8}

    dialogbutton $w.actions.stop -text [tr Stop] -command ::downloadmgr::stopCurrent
    $w.actions.stop state disabled
    dialogbutton $w.actions.install -text [tr DmInstall] -command ::downloadmgr::installSelected
    dialogbutton $w.actions.close -text [tr Close] -command ::downloadmgr::closeDialog
    pack $w.actions.close $w.actions.install $w.actions.stop -side right -padx {4 0}

    ttk::progressbar $w.progress -mode determinate -maximum 1.0 -value 0.0
    pack $w.progress -side top -fill x

    # Tab change listeners to refresh selection & action button label
    bind $w.nb <<NotebookTabChanged>> ::downloadmgr::onTabChanged_
    bind $w.nb.engines.sub <<NotebookTabChanged>> ::downloadmgr::onTabChanged_
    bind $w.nb.studies.sub <<NotebookTabChanged>> ::downloadmgr::onTabChanged_

    bind $w <Escape> ::downloadmgr::onEscape_
    bind $w <Return> ::downloadmgr::onReturn_
    wm protocol $w WM_DELETE_WINDOW ::downloadmgr::closeDialog

    ::downloadmgr::refreshAll
    ::downloadmgr::selectInitialTab_ $initialTab
    ::downloadmgr::onTabChanged_
}

proc ::downloadmgr::resizeWrap_ {lbl width} {
    set wrap [expr {$width - 24}]
    if {$wrap < 240} { set wrap 240 }
    catch { $lbl configure -wraplength $wrap }
}

proc ::downloadmgr::selectInitialTab_ {tab} {
    variable win
    if {![winfo exists $win.nb]} { return }
    switch -- [string tolower $tab] {
        engines - local {
            $win.nb select $win.nb.engines
            $win.nb.engines.sub select $win.nb.engines.sub.local
        }
        cloud {
            $win.nb select $win.nb.engines
            $win.nb.engines.sub select $win.nb.engines.sub.cloud
        }
        other - lucas - lucaschess {
            $win.nb select $win.nb.engines
            $win.nb.engines.sub select $win.nb.engines.sub.lucas
        }
        databases - db {
            $win.nb select $win.nb.databases
        }
        studies - endgames {
            $win.nb select $win.nb.studies
            $win.nb.studies.sub select $win.nb.studies.sub.endgames
        }
        openings {
            $win.nb select $win.nb.studies
            $win.nb.studies.sub select $win.nb.studies.sub.openings
        }
        middlegames {
            $win.nb select $win.nb.studies
            $win.nb.studies.sub select $win.nb.studies.sub.middlegames
        }
    }
}

# ########################################################################
# Tab 1: Engines (Local | Cloud | Other (Lucas Chess))
# ########################################################################

proc ::downloadmgr::buildEnginesTab_ {nb} {
    set f [ttk::frame $nb.engines -padding 6]
    $nb add $f -text [tr DmTabEngines]

    ttk::notebook $f.sub
    pack $f.sub -fill both -expand 1

    # --- 1.1 Local Engines ---
    set loc [ttk::frame $f.sub.local -padding 6]
    $f.sub add $loc -text [tr DmTabLocal]

    ttk::frame $loc.bar
    pack $loc.bar -side top -fill x -pady {0 6}
    ttk::label $loc.bar.lbl -text "[tr DmFilter]:"
    ttk::entry $loc.bar.entry -textvariable ::downloadmgr::filter(engines_local) -width 24
    bind $loc.bar.entry <KeyRelease> ::downloadmgr::populateLocalEngines_
    pack $loc.bar.lbl -side left -padx {0 4}
    pack $loc.bar.entry -side left -fill x -expand 1

    set t [::downloadmgr::createTree_ $loc.list \
        {Name Version ReleaseDate Owner Elo Size Source Status} \
        [list [tr DmColName] [tr DmColVersion] [tr DmColReleaseDate] [tr DmColOwner] [tr EngineElo] [tr DmColSize] [tr DmColSource] [tr DmColStatus]] \
        {150 92 92 165 55 70 150 85} \
        {w w center w e e w center}]
    pack $loc.list -side top -fill both -expand 1
    bind $t <<TreeviewSelect>> [list ::downloadmgr::onTreeSelect_ engines_local $t]
    bind $t <Double-1> ::downloadmgr::installSelected

    # --- 1.2 Cloud Engines ---
    set cld [ttk::frame $f.sub.cloud -padding 6]
    $f.sub add $cld -text [tr DmTabCloud]

    ttk::label $cld.hint -text [tr DmCloudHint] -anchor w -justify left -wraplength 640
    pack $cld.hint -side top -fill x -pady {0 6}

    set tc [::downloadmgr::createTree_ $cld.list \
        {Name Url Type Status} \
        [list [tr DmColName] [tr DmColProvider] [tr DmColType] [tr DmColStatus]] \
        {180 220 90 120} \
        {w w center center}]
    pack $cld.list -side top -fill both -expand 1
    bind $tc <<TreeviewSelect>> [list ::downloadmgr::onTreeSelect_ engines_cloud $tc]
    bind $tc <Double-1> ::downloadmgr::installSelected

    # --- 1.3 Other (Lucas Chess) ---
    set luc [ttk::frame $f.sub.lucas -padding 6]
    $f.sub add $luc -text [tr DmTabOtherLucas]

    ttk::frame $luc.bar
    pack $luc.bar -side top -fill x -pady {0 6}
    ttk::label $luc.bar.lbl -text "[tr DmFilter]:"
    ttk::entry $luc.bar.entry -textvariable ::downloadmgr::filter(engines_lucas) -width 24
    bind $luc.bar.entry <KeyRelease> ::downloadmgr::populateLucasEngines_
    pack $luc.bar.lbl -side left -padx {0 4}
    pack $luc.bar.entry -side left -fill x -expand 1

    set tl [::downloadmgr::createTree_ $luc.list \
        {Name Elo LucasElo Status} \
        [list [tr DmColName] [tr EngineElo] [tr DmColLucasElo] [tr DmColStatus]] \
        {210 65 270 95} \
        {w e w center}]
    pack $luc.list -side top -fill both -expand 1
    bind $tl <<TreeviewSelect>> [list ::downloadmgr::onTreeSelect_ engines_lucas $tl]
    bind $tl <Double-1> ::downloadmgr::installSelected
}

# ########################################################################
# Tab 2: Databases (Local)
# ########################################################################

proc ::downloadmgr::buildDatabasesTab_ {nb} {
    set f [ttk::frame $nb.databases -padding 6]
    $nb add $f -text [tr DmTabDatabases]

    ttk::notebook $f.sub
    pack $f.sub -fill both -expand 1

    set loc [ttk::frame $f.sub.local -padding 6]
    $f.sub add $loc -text [tr DmTabLocal]

    ttk::frame $loc.bar
    pack $loc.bar -side top -fill x -pady {0 6}
    ttk::label $loc.bar.lbl -text "[tr DmFilter]:"
    ttk::entry $loc.bar.entry -textvariable ::downloadmgr::filter(databases) -width 24
    bind $loc.bar.entry <KeyRelease> ::downloadmgr::populateDatabases_
    ttk::button $loc.bar.openlocal -text [tr DmOpenLocalDb] -command { ::file::Open }
    pack $loc.bar.lbl -side left -padx {0 4}
    pack $loc.bar.entry -side left -fill x -expand 1 -padx {0 8}
    pack $loc.bar.openlocal -side right

    set t [::downloadmgr::createTree_ $loc.list \
        {Name Size Games Players Method} \
        [list [tr DmColName] [tr DmColSize] [tr DmColGames] [tr DmColPlayers] [tr DmColMethod]] \
        {210 85 110 100 95} \
        {w e e e center}]
    pack $loc.list -side top -fill both -expand 1
    bind $t <<TreeviewSelect>> [list ::downloadmgr::onTreeSelect_ databases $t]
    bind $t <Double-1> ::downloadmgr::installSelected
}

# ########################################################################
# Tab 3: Studies (Endgames | Openings | Middlegames)
# ########################################################################

proc ::downloadmgr::buildStudiesTab_ {nb} {
    set f [ttk::frame $nb.studies -padding 6]
    $nb add $f -text [tr DmTabStudies]

    ttk::notebook $f.sub
    pack $f.sub -fill both -expand 1

    foreach {cat trKey} {
        endgames    DmTabEndgames
        openings    DmTabOpenings
        middlegames DmTabMiddlegames
    } {
        ::downloadmgr::buildStudyCategoryTab_ $f.sub $cat [tr $trKey]
    }
}

proc ::downloadmgr::buildStudyCategoryTab_ {subNb cat label} {
    set tab [ttk::frame $subNb.$cat -padding 6]
    $subNb add $tab -text $label

    # Top filter + web browse toolbar
    ttk::frame $tab.bar
    pack $tab.bar -side top -fill x -pady {0 6}

    ttk::label $tab.bar.flbl -text "[tr DmFilter]:"
    ttk::entry $tab.bar.fentry -textvariable ::downloadmgr::filter($cat) -width 20
    bind $tab.bar.fentry <KeyRelease> [list ::downloadmgr::populateStudies_ $cat]

    ttk::label $tab.bar.slbl -text "[tr DmColSource]:"
    ttk::combobox $tab.bar.src -state readonly -width 10 \
        -values [list All Lichess Listudy] \
        -textvariable ::downloadmgr::sourceFilter($cat)
    bind $tab.bar.src <<ComboboxSelected>> [list ::downloadmgr::populateStudies_ $cat]

    ttk::button $tab.bar.blish -text [tr DmBrowseLichess] \
        -command [list ::downloadmgr::browseStudies $cat lichess]
    ttk::button $tab.bar.blist -text [tr DmBrowseListudy] \
        -command [list ::downloadmgr::browseStudies $cat listudy]

    pack $tab.bar.flbl -side left -padx {0 4}
    pack $tab.bar.fentry -side left -fill x -expand 1 -padx {0 8}
    pack $tab.bar.slbl -side left -padx {0 4}
    pack $tab.bar.src -side left -padx {0 8}
    pack $tab.bar.blist $tab.bar.blish -side right -padx {4 0}

    # Study list
    set t [::downloadmgr::createTree_ $tab.list \
        {Title Source Author} \
        [list [tr DmColTitle] [tr DmColSource] [tr DmColAuthor]] \
        {350 110 150} \
        {w center w}]
    pack $tab.list -side top -fill both -expand 1
    bind $t <<TreeviewSelect>> [list ::downloadmgr::onTreeSelect_ "study_$cat" $t]
    bind $t <Double-1> ::downloadmgr::installSelected

    # Direct import by URL/ID or Lichess username
    ttk::labelframe $tab.direct -text [tr DmDirectImport] -padding {6 4}
    pack $tab.direct -side top -fill x -pady {6 0}

    ttk::label $tab.direct.ulbl -text [tr DmStudyUrlLabel]
    ttk::entry $tab.direct.uentry -textvariable ::downloadmgr::directUrl($cat) -width 30
    ttk::button $tab.direct.ubtn -text [tr DmImportUrl] \
        -command [list ::downloadmgr::importDirectStudy $cat]

    ttk::label $tab.direct.nlbl -text [tr DmLichessUserLabel]
    ttk::entry $tab.direct.nentry -textvariable ::downloadmgr::lichessUser($cat) -width 14
    ttk::button $tab.direct.nbtn -text [tr DmFetchUser] \
        -command [list ::downloadmgr::fetchLichessUser $cat]

    grid $tab.direct.ulbl $tab.direct.uentry $tab.direct.ubtn \
         $tab.direct.nlbl $tab.direct.nentry $tab.direct.nbtn -sticky we -padx 3 -pady 2
    grid columnconfigure $tab.direct 1 -weight 2
    grid columnconfigure $tab.direct 4 -weight 1
}

# ########################################################################
# Shared Treeview factory & sorting
# ########################################################################

proc ::downloadmgr::createTree_ {framePath cols headings widths anchors} {
    ttk::frame $framePath
    set t $framePath.tree
    ttk::treeview $t -columns $cols -show headings -selectmode browse \
        -height 9 -yscrollcommand "$framePath.ybar set"
    foreach c $cols h $headings wd $widths an $anchors {
        $t heading $c -text $h -command [list ::downloadmgr::sortTree_ $t $c]
        $t column $c -width $wd -anchor $an
    }
    ttk::scrollbar $framePath.ybar -command "$t yview"
    pack $t -side left -fill both -expand 1
    pack $framePath.ybar -side right -fill y
    return $t
}

proc ::downloadmgr::sortTree_ {tree col} {
    set rows {}
    foreach id [$tree children {}] {
        lappend rows [list $id [$tree set $id $col]]
    }
    set sorted [lsort -dictionary -index 1 $rows]
    # Toggle descending if already ascending.
    if {$sorted eq $rows} {
        set sorted [lsort -dictionary -decreasing -index 1 $rows]
    }
    foreach r $sorted {
        $tree move [lindex $r 0] {} end
    }
}

# ########################################################################
# Populate lists
# ########################################################################

proc ::downloadmgr::refreshAll {} {
    variable win
    if {![winfo exists $win]} { return }
    ::downloadmgr::populateLocalEngines_
    ::downloadmgr::populateCloudEngines_
    ::downloadmgr::populateLucasEngines_
    ::downloadmgr::populateDatabases_
    foreach cat {endgames openings middlegames} {
        ::downloadmgr::populateStudies_ $cat
    }
    ::downloadmgr::onTabChanged_
}

proc ::downloadmgr::populateLocalEngines_ {} {
    variable win
    variable filter
    variable rowData
    set t $win.nb.engines.sub.local.list.tree
    if {![winfo exists $t]} { return }
    set prevSel [lindex [$t selection] 0]
    $t delete [$t children {}]
    set q [string tolower [string trim $filter(engines_local)]]

    foreach item [::enginedl::localCatalog] {
        set key [dict get $item key]
        set name [dict get $item name]
        set owner [dict get $item owner]
        set relDate [dict get $item releaseDate]
        set desc [dict get $item description]
        if {$q ne "" && [string first $q [string tolower "$name $owner $relDate $desc"]] < 0} {
            continue
        }
        set preset [::enginedl::installedPresetName local $key $item]
        if {$preset ne ""} {
            set status [tr DmStatusInstalled]
        } elseif {![dict get $item available]} {
            set status [tr DmStatusUnavailable]
        } else {
            set status [tr DmStatusAvailable]
        }
        set rowId "eng_local_$key"
        set rowData($rowId) [dict merge $item [dict create _kind engines_local _preset $preset _status $status]]
        $t insert {} end -id $rowId -values [list \
            $name [dict get $item version] $relDate $owner [dict get $item elo] \
            [dict get $item size] [dict get $item source] $status]
    }
    ::downloadmgr::restoreSelection_ $t $prevSel
}

proc ::downloadmgr::populateCloudEngines_ {} {
    variable win
    variable rowData
    set t $win.nb.engines.sub.cloud.list.tree
    if {![winfo exists $t]} { return }
    set prevSel [lindex [$t selection] 0]
    $t delete [$t children {}]

    foreach item [::enginedl::cloudCatalog] {
        set key [dict get $item key]
        set preset [::enginedl::installedPresetName cloud $key $item]
        set status [expr {$preset ne "" ? [tr DmStatusAdded] : [tr DmStatusAvailable]}]
        set rowId "eng_cloud_$key"
        set rowData($rowId) [dict merge $item [dict create _kind engines_cloud _preset $preset _status $status]]
        $t insert {} end -id $rowId -values [list \
            [dict get $item name] [dict get $item url] [tr DmTabCloud] $status]
    }
    ::downloadmgr::restoreSelection_ $t $prevSel
}

proc ::downloadmgr::populateLucasEngines_ {} {
    variable win
    variable filter
    variable rowData
    set t $win.nb.engines.sub.lucas.list.tree
    if {![winfo exists $t]} { return }
    set prevSel [lindex [$t selection] 0]
    $t delete [$t children {}]
    set q [string tolower [string trim $filter(engines_lucas)]]

    foreach item [::enginedl::lucasOtherCatalog] {
        set key [dict get $item key]
        set name [dict get $item name]
        set elo [dict get $item elo]
        set lucasElo [dict get $item lucasElo]
        if {$q ne "" && [string first $q [string tolower "$name $elo $lucasElo"]] < 0} {
            continue
        }
        set preset [::enginedl::installedPresetName lucas_other $key $item]
        if {$preset ne ""} {
            set status [tr DmStatusInstalled]
        } elseif {![dict get $item available]} {
            set status [tr DmStatusUnavailable]
        } else {
            set status [tr DmStatusAvailable]
        }
        set rowId "eng_lucas_$key"
        set rowData($rowId) [dict merge $item [dict create _kind engines_lucas _preset $preset _status $status]]
        $t insert {} end -id $rowId -values [list $name $elo $lucasElo $status]
    }
    ::downloadmgr::restoreSelection_ $t $prevSel
}

proc ::downloadmgr::populateDatabases_ {} {
    variable win
    variable filter
    variable rowData
    set t $win.nb.databases.sub.local.list.tree
    if {![winfo exists $t]} { return }
    set prevSel [lindex [$t selection] 0]
    $t delete [$t children {}]
    set q [string tolower [string trim $filter(databases)]]

    foreach item [::dbdownload::catalog] {
        set key [dict get $item key]
        set name [dict get $item name]
        set desc [dict get $item description]
        if {$q ne "" && [string first $q [string tolower "$name $desc"]] < 0} {
            continue
        }
        set rowId "db_$key"
        set rowData($rowId) [dict merge $item [dict create _kind databases]]
        $t insert {} end -id $rowId -values [list \
            $name [dict get $item size] [dict get $item games] \
            [dict get $item players] [dict get $item method]]
    }
    ::downloadmgr::restoreSelection_ $t $prevSel
}

proc ::downloadmgr::populateStudies_ {cat} {
    variable win
    variable filter
    variable sourceFilter
    variable fetchedStudies
    variable rowData
    set t $win.nb.studies.sub.$cat.list.tree
    if {![winfo exists $t]} { return }
    set prevSel [lindex [$t selection] 0]
    $t delete [$t children {}]

    set q [string tolower [string trim $filter($cat)]]
    set srcF [string tolower $sourceFilter($cat)]

    set items [concat [::studydl::catalog $cat] $fetchedStudies($cat)]
    foreach item $items {
        set src [dict get $item source]
        if {$srcF ne "all" && $src ne $srcF} { continue }
        set title [dict get $item title]
        set author [dict get $item author]
        set desc [dict get $item description]
        if {$q ne "" && [string first $q [string tolower "$title $author $desc"]] < 0} {
            continue
        }
        set srcLabel [expr {$src eq "listudy" ? "Listudy" : "Lichess Study"}]
        set rowId "study_${cat}_[dict get $item id]"
        set url [::studydl::studyWebUrl $src [dict get $item ref]]
        set rowData($rowId) [dict merge $item [dict create _kind "study_$cat" url $url]]
        $t insert {} end -id $rowId -values [list $title $srcLabel $author]
    }
    ::downloadmgr::restoreSelection_ $t $prevSel
}

proc ::downloadmgr::restoreSelection_ {tree prevSel} {
    if {$prevSel ne "" && [$tree exists $prevSel]} {
        $tree selection set $prevSel
        $tree focus $prevSel
    } else {
        set kids [$tree children {}]
        if {[llength $kids] > 0} {
            $tree selection set [lindex $kids 0]
            $tree focus [lindex $kids 0]
        }
    }
}

# ########################################################################
# Selection & detail panel updates
# ########################################################################

proc ::downloadmgr::activeTree_ {} {
    variable win
    if {![winfo exists $win.nb]} { return [list "" ""] }
    set top [$win.nb select]
    if {$top eq "$win.nb.engines"} {
        set sub [$win.nb.engines.sub select]
        if {$sub eq "$win.nb.engines.sub.cloud"} {
            return [list engines_cloud $win.nb.engines.sub.cloud.list.tree]
        } elseif {$sub eq "$win.nb.engines.sub.lucas"} {
            return [list engines_lucas $win.nb.engines.sub.lucas.list.tree]
        }
        return [list engines_local $win.nb.engines.sub.local.list.tree]
    } elseif {$top eq "$win.nb.databases"} {
        return [list databases $win.nb.databases.sub.local.list.tree]
    } elseif {$top eq "$win.nb.studies"} {
        set sub [$win.nb.studies.sub select]
        foreach cat {endgames openings middlegames} {
            if {$sub eq "$win.nb.studies.sub.$cat"} {
                return [list "study_$cat" $win.nb.studies.sub.$cat.list.tree]
            }
        }
    }
    return [list "" ""]
}

proc ::downloadmgr::onTabChanged_ {} {
    lassign [::downloadmgr::activeTree_] kind tree
    if {$tree ne "" && [winfo exists $tree]} {
        ::downloadmgr::onTreeSelect_ $kind $tree
    } else {
        ::downloadmgr::clearDetail_
    }
}

proc ::downloadmgr::onTreeSelect_ {kind tree} {
    variable rowData
    variable selected
    variable win

    # Ignore asynchronous <<TreeviewSelect>> events emitted by hidden tabs
    # during refreshAll so they never overwrite the visible tab's details.
    lassign [::downloadmgr::activeTree_] activeKind activeTree
    if {$activeTree ne "" && $tree ne $activeTree} {
        return
    }

    set sel [lindex [$tree selection] 0]
    if {$sel eq "" || ![info exists rowData($sel)]} {
        ::downloadmgr::clearDetail_
        return
    }
    set item $rowData($sel)
    set selected [list $kind $sel $item]

    set ::downloadmgr::detailEnginePreset ""
    set ::downloadmgr::detailUrl ""

    switch -glob -- $kind {
        engines_local {
            set ::downloadmgr::detailTitle "[dict get $item name] ([dict get $item version])"
            set meta "[tr DmColOwner]: [dict get $item owner]  |  [tr DmColReleaseDate]: [dict get $item releaseDate]  |  ELO: [dict get $item elo]  |  [tr DmColSize]: [dict get $item size]  |  [tr DmColSource]: [dict get $item source]"
            set preset [dict get $item _preset]
            if {$preset ne ""} {
                append meta "  |  [tr DmStatusInstalled]: $preset"
                set ::downloadmgr::detailEnginePreset $preset
            }
            set ::downloadmgr::detailMeta $meta
            set ::downloadmgr::detailDesc [dict get $item description]
            set ::downloadmgr::detailUrl [dict get $item website]
            if {$preset ne ""} {
                $win.actions.install configure -text [tr DmReinstall]
            } else {
                $win.actions.install configure -text [tr DmInstall]
            }
            if {!$::downloadmgr::busy && [dict get $item available]} {
                $win.actions.install state !disabled
            } else {
                $win.actions.install state disabled
            }
        }
        engines_cloud {
            set ::downloadmgr::detailTitle [dict get $item name]
            set preset [dict get $item _preset]
            set meta "[tr DmColProvider]: [dict get $item url]  |  [tr DmColStatus]: [dict get $item _status]"
            if {$preset ne ""} {
                set ::downloadmgr::detailEnginePreset $preset
            }
            set ::downloadmgr::detailMeta $meta
            set ::downloadmgr::detailDesc [dict get $item description]
            set ::downloadmgr::detailUrl [dict get $item url]
            $win.actions.install configure -text [tr DmAdd]
            if {!$::downloadmgr::busy && $preset eq ""} {
                $win.actions.install state !disabled
            } else {
                $win.actions.install state disabled
            }
        }
        engines_lucas {
            set ::downloadmgr::detailTitle [dict get $item name]
            set meta "ELO: [dict get $item elo]  |  [tr DmColSource]: Lucas Chess R6"
            set lucasElo [dict get $item lucasElo]
            if {$lucasElo ne ""} {
                append meta "  |  [tr DmColLucasElo]: $lucasElo"
            }
            set preset [dict get $item _preset]
            if {$preset ne ""} {
                append meta "  |  [tr DmStatusInstalled]: $preset"
                set ::downloadmgr::detailEnginePreset $preset
            }
            set ::downloadmgr::detailMeta $meta
            set ::downloadmgr::detailDesc [dict get $item description]
            set ::downloadmgr::detailUrl [dict get $item website]
            if {$preset ne ""} {
                $win.actions.install configure -text [tr DmReinstall]
            } else {
                $win.actions.install configure -text [tr DmInstall]
            }
            if {!$::downloadmgr::busy && [dict get $item available]} {
                $win.actions.install state !disabled
            } else {
                $win.actions.install state disabled
            }
        }
        databases {
            set ::downloadmgr::detailTitle [dict get $item name]
            set ::downloadmgr::detailMeta "[tr DmColSize]: [dict get $item size]  |  [tr DmColGames]: [dict get $item games]  |  [tr DmColPlayers]: [dict get $item players]  |  [tr DmColMethod]: [dict get $item method]"
            set ::downloadmgr::detailDesc [dict get $item description]
            set ::downloadmgr::detailUrl [dict get $item url]
            $win.actions.install configure -text [tr DmInstall]
            if {!$::downloadmgr::busy} {
                $win.actions.install state !disabled
            } else {
                $win.actions.install state disabled
            }
        }
        study_* {
            set src [dict get $item source]
            set srcLabel [expr {$src eq "listudy" ? "Listudy" : "Lichess Study"}]
            set ::downloadmgr::detailTitle [dict get $item title]
            set ::downloadmgr::detailMeta "[tr DmColSource]: $srcLabel  |  [tr DmColAuthor]: [dict get $item author]  |  [dict get $item url]"
            set ::downloadmgr::detailDesc [dict get $item description]
            set ::downloadmgr::detailUrl [dict get $item url]
            $win.actions.install configure -text [tr DmInstall]
            if {!$::downloadmgr::busy} {
                $win.actions.install state !disabled
            } else {
                $win.actions.install state disabled
            }
        }
    }

    if {$::downloadmgr::detailUrl ne ""} {
        $win.detail.head.web state !disabled
    } else {
        $win.detail.head.web state disabled
    }
    if {$::downloadmgr::detailEnginePreset ne ""} {
        $win.detail.head.openeng state !disabled
    } else {
        $win.detail.head.openeng state disabled
    }
}

proc ::downloadmgr::clearDetail_ {} {
    variable win
    variable selected
    set selected {}
    set ::downloadmgr::detailTitle ""
    set ::downloadmgr::detailMeta ""
    set ::downloadmgr::detailDesc [tr DmSelectItemHint]
    set ::downloadmgr::detailUrl ""
    set ::downloadmgr::detailEnginePreset ""
    if {[winfo exists $win.actions.install]} {
        $win.actions.install state disabled
    }
    if {[winfo exists $win.detail.head.web]} {
        $win.detail.head.web state disabled
        $win.detail.head.openeng state disabled
    }
}

# ########################################################################
# Progress & Busy state
# ########################################################################

proc ::downloadmgr::setBusy_ {flag {finalStatus ""} {backend ""}} {
    variable win
    variable busy
    variable activeBackend
    variable closing
    set busy $flag
    if {$flag} {
        set activeBackend $backend
        set closing 0
        if {$backend eq "enginedl"} { catch { ::enginedl::resetCancel } }
        if {[winfo exists $win]} {
            $win.actions.stop state !disabled
            $win.actions.install state disabled
        }
    } else {
        if {$activeBackend eq "enginedl"} { catch { ::enginedl::resetCancel } }
        set activeBackend ""
        if {$closing} {
            set closing 0
            if {[winfo exists $win]} { destroy $win }
            return
        }
        if {![winfo exists $win]} { return }
        $win.actions.stop state disabled
        set msg [expr {$finalStatus ne "" ? $finalStatus : [tr DmReady]}]
        ::downloadmgr::setProgress $msg 0.0
        ::downloadmgr::onTabChanged_
    }
}

proc ::downloadmgr::setProgress {text fraction} {
    variable win
    if {![winfo exists $win]} { return }
    if {$text ne ""} {
        set ::downloadmgr::statusText $text
    }
    set bar $win.progress
    if {![winfo exists $bar]} { return }
    if {$fraction < 0} {
        if {[$bar cget -mode] ne "indeterminate"} {
            $bar configure -mode indeterminate
            $bar start 15
        }
    } else {
        if {[$bar cget -mode] ne "determinate"} {
            $bar stop
            $bar configure -mode determinate
        }
        $bar configure -value $fraction
    }
    update idletasks
}

proc ::downloadmgr::stopCurrent {} {
    variable busy
    variable activeBackend
    if {!$busy} { return }
    set ::downloadmgr::statusText [tr DmCancelling]
    switch -- $activeBackend {
        enginedl { catch { ::enginedl::cancel } }
        dbdownload { catch { ::dbdownload::cancel } }
    }
}

proc ::downloadmgr::msgBox_ {icon type message} {
    variable win
    variable closing
    if {$closing || ![winfo exists $win]} { return "" }
    return [tk_messageBox -parent $win -icon $icon -type $type \
        -title [tr ToolsDownloadManager] -message $message]
}

# ########################################################################
# Actions: Install / Add / Direct Study Import / Browse / Open
# ########################################################################

proc ::downloadmgr::installSelected {} {
    variable busy
    variable selected
    variable win
    if {$busy || [llength $selected] == 0} { return }
    lassign $selected kind rowId item

    switch -glob -- $kind {
        engines_cloud {
            set key [dict get $item key]
            if {[catch {::enginedl::addCloudEngine $key} preset]} {
                ::downloadmgr::msgBox_ error ok $preset
                return
            }
            ::downloadmgr::populateCloudEngines_
            ::downloadmgr::onTabChanged_
            set ::downloadmgr::statusText [format [tr DmCloudAdded] $preset]
            ::downloadmgr::msgBox_ info ok [format [tr DmCloudAddedMsg] $preset]
        }
        engines_local {
            if {![dict get $item available]} { return }
            set key [dict get $item key]
            ::downloadmgr::setBusy_ 1 "" enginedl
            try {
                lassign [::enginedl::installLocalEngine $key ::downloadmgr::setProgress] st res exePath
                if {$st eq "ok"} {
                    ::downloadmgr::populateLocalEngines_
                    ::downloadmgr::onTabChanged_
                    ::downloadmgr::msgBox_ info ok [format [tr DmEngineInstalledMsg] $res $exePath]
                } elseif {$st eq "error"} {
                    ::downloadmgr::msgBox_ error ok [format [tr DmInstallFailed] [dict get $item name] $res]
                }
            } finally {
                ::downloadmgr::setBusy_ 0
            }
        }
        engines_lucas {
            if {![dict get $item available]} { return }
            set key [dict get $item key]
            ::downloadmgr::setBusy_ 1 "" enginedl
            try {
                lassign [::enginedl::installLucasOtherEngine $key ::downloadmgr::setProgress] st res exePath
                if {$st eq "ok"} {
                    ::downloadmgr::populateLucasEngines_
                    ::downloadmgr::onTabChanged_
                    set msg [format [tr DmEngineInstalledMsg] $res $exePath]
                    set lcfg [dict get $item lucasConfig]
                    if {$lcfg ne ""} {
                        append msg "\n\nLucas ELO config: $lcfg"
                    }
                    ::downloadmgr::msgBox_ info ok $msg
                } elseif {$st eq "error"} {
                    ::downloadmgr::msgBox_ error ok [format [tr DmInstallFailed] [dict get $item name] $res]
                }
            } finally {
                ::downloadmgr::setBusy_ 0
            }
        }
        databases {
            set cmd [dict get $item command]
            ::downloadmgr::setBusy_ 1 "" dbdownload
            ::dbdownload::setProgressHook ::downloadmgr::setProgress
            try {
                {*}$cmd
            } finally {
                ::dbdownload::setProgressHook ""
                ::downloadmgr::setBusy_ 0
            }
        }
        study_* {
            set src [dict get $item source]
            set ref [dict get $item ref]
            set title [dict get $item title]
            ::downloadmgr::setBusy_ 1 "" enginedl
            try {
                lassign [::studydl::installStudy $src $ref $title ::downloadmgr::setProgress] st err
                if {$st eq "error"} {
                    ::downloadmgr::msgBox_ error ok [format [tr DmInstallFailed] $title $err]
                }
            } finally {
                ::downloadmgr::setBusy_ 0
            }
        }
    }
}

proc ::downloadmgr::importDirectStudy {cat} {
    variable busy
    variable directUrl
    variable win
    if {$busy} { return }
    set raw [string trim $directUrl($cat)]
    if {$raw eq ""} {
        ::downloadmgr::msgBox_ info ok [tr DmStudyUrlEmpty]
        return
    }
    lassign [::studydl::detectSourceAndRef $raw] src ref
    if {$src eq "" || $ref eq ""} {
        ::downloadmgr::msgBox_ warning ok [tr DmStudyUrlInvalid]
        return
    }
    set title [expr {$src eq "listudy" ? $ref : "Lichess Study $ref"}]
    ::downloadmgr::setBusy_ 1 "" enginedl
    try {
        lassign [::studydl::installStudy $src $ref $title ::downloadmgr::setProgress] st err
        if {$st eq "ok"} {
            if {[string trim $directUrl($cat)] eq $raw} {
                set directUrl($cat) ""
            }
        } elseif {$st eq "error"} {
            ::downloadmgr::msgBox_ error ok [format [tr DmInstallFailed] $title $err]
        }
    } finally {
        ::downloadmgr::setBusy_ 0
    }
}

proc ::downloadmgr::fetchLichessUser {cat} {
    variable busy
    variable lichessUser
    variable fetchedStudies
    variable win
    if {$busy} { return }
    set user [string trim $lichessUser($cat)]
    if {$user eq ""} {
        ::downloadmgr::msgBox_ info ok [tr DmLichessUserEmpty]
        return
    }
    ::downloadmgr::setBusy_ 1 "" enginedl
    set doneStatus ""
    try {
        lassign [::studydl::fetchLichessUserStudies $user ::downloadmgr::setProgress] st res
        if {$st eq "ok"} {
            set added {}
            foreach s $res {
                set sid [dict get $s id]
                set sname [dict get $s name]
                lappend added [dict create \
                    id "user_${user}_${sid}" category $cat source lichess ref $sid \
                    title $sname author $user \
                    description "Public Lichess study by $user (fetched via Lichess Study API)."]
            }
            set fetchedStudies($cat) $added
            ::downloadmgr::populateStudies_ $cat
            ::downloadmgr::onTabChanged_
            if {[llength $added] == 0} {
                ::downloadmgr::msgBox_ info ok [format [tr DmLichessUserNone] $user]
            } else {
                set doneStatus [format [tr DmLichessUserFound] [llength $added] $user]
            }
        } elseif {$st eq "error"} {
            ::downloadmgr::msgBox_ error ok $res
        }
    } finally {
        ::downloadmgr::setBusy_ 0 $doneStatus
    }
}

proc ::downloadmgr::browseStudies {cat source} {
    ::downloadmgr::openUrl [::studydl::browseUrl $cat $source]
}

proc ::downloadmgr::openSelectedUrl {} {
    variable detailUrl
    if {$detailUrl ne ""} {
        ::downloadmgr::openUrl $detailUrl
    }
}

proc ::downloadmgr::openSelectedEngine {} {
    variable detailEnginePreset
    if {$detailEnginePreset ne "" && [llength [info commands ::enginewin::start]]} {
        ::enginewin::start "" $detailEnginePreset
    }
}

proc ::downloadmgr::openUrl {url} {
    if {[llength [info commands ::lichstudy::openLink]]} {
        ::lichstudy::openLink $url
    } elseif {[info exists ::windowsOS] && $::windowsOS} {
        catch {exec rundll32 url.dll,FileProtocolHandler $url &}
    } elseif {[llength [info commands openURL]]} {
        openURL $url
    }
}

proc ::downloadmgr::onEscape_ {} {
    variable busy
    if {$busy} {
        ::downloadmgr::stopCurrent
    } else {
        ::downloadmgr::closeDialog
    }
}

proc ::downloadmgr::onReturn_ {} {
    variable win
    set foc [focus]
    # Handle Return inside the Direct Import or Lichess User entries.
    if {[string match "*.direct.uentry" $foc]} {
        if {[regexp {studies\.sub\.([a-z]+)\.direct} $foc -> cat]} {
            ::downloadmgr::importDirectStudy $cat
            return
        }
    }
    if {[string match "*.direct.nentry" $foc]} {
        if {[regexp {studies\.sub\.([a-z]+)\.direct} $foc -> cat]} {
            ::downloadmgr::fetchLichessUser $cat
            return
        }
    }
    # Ignore Return when focus is in any other input widget (e.g. Filter entries,
    # comboboxes, or buttons) so pressing Enter while filtering never starts an install.
    if {$foc ne "" && [winfo exists $foc]} {
        set cls [winfo class $foc]
        if {$cls in {TEntry Entry TCombobox TButton Button}} {
            return
        }
    }
    ::downloadmgr::installSelected
}

proc ::downloadmgr::closeDialog {} {
    variable win
    variable busy
    variable closing
    if {$busy} {
        set ans [tk_messageBox -parent $win -icon question -type yesno \
            -title [tr ToolsDownloadManager] -message [tr DmCancelCloseConfirm]]
        if {$ans ne "yes"} { return }
        # Defer window destruction until the active installer unwinds out of vwait
        # so parented dialogs or widget updates never access a destroyed window.
        set closing 1
        ::downloadmgr::stopCurrent
        if {[winfo exists $win]} {
            catch { wm withdraw $win }
        }
        return
    }
    if {[winfo exists $win]} {
        destroy $win
    }
}
