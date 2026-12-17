### Menus.tcl: part of Scid.
### Copyright (C) 2001-2003 Shane Hudson.
### Copyright (C) 2015 Fulvio Benini


############################################################
### Main window menus:

menu .menu

## Mac Application menu has to be before any call to configure.
if { $macOS } {
  # Application menu:
  .menu add cascade -label Scid -menu .menu.apple
  menu .menu.apple

  set m .menu.apple

  $m add command -label HelpAbout -command helpAbout

  $m add separator

  proc ::tk::mac::OpenDocument { args } {
    # The opening of big databases displays a progress bar that must process
    # the events to allow user interruption.
    # If another ::tk::mac::OpenDocument event is generated in the meantime,
    # this procedure is re-entered before the previous execution has finished.
    if {[info exists ::mac_open_queue]} {
      lappend ::mac_open_queue {*}$args
      return
    }
    set ::mac_open_queue $args
    while {[llength $::mac_open_queue]} {
      set files $::mac_open_queue
      set ::mac_open_queue {}
      foreach f $files {
        ::file::Open $f
      }
    }
    unset ::mac_open_queue
  }

  # To Quit (cmd-q)
  proc ::tk::mac::Quit { args } { ::file::Exit }

  ## To get Help
  bind all <Command-?> {helpWindow Contents}
  bind all <Help> {helpWindow Contents}
}


### File menu:
set m .menu.file
menu $m -postcommand "updateMenuStates $m"
.menu add cascade -label File -menu $m
$m add command -label FileNew -command ::file::New
$m add command -label FileOpen -acc "Ctrl+O" -command ::file::Open
$m add command -label FileFinder -acc "Ctrl+/" -command ::file::finder::Open
menu $m.bookmarks
$m add cascade -label FileBookmarks -menu $m.bookmarks
$m add separator
# naming is weird because the menus are moved from Tools to File menus
$m add command -label ToolsOpenBaseAsTree -command ::file::openBaseAsTree
menu $m.recenttrees
$m add cascade -label ToolsOpenRecentBaseAsTree -menu $m.recenttrees
$m add separator
$m add command -label FileOpenLichessTournament -command ::lichess_tournament::openTournament
$m add command -label FileImportLichess -command ::lichess::importGames
$m add command -label FileImportChessCom -command ::chesscom::importGames
$m add command -label FileImportRTF -command ::rtf::importFromFile
$m add separator
set ::menuFileRecentIdx [expr [$m index end] +1]
$m add command -label FileExit -accelerator "Ctrl+Q" -command ::file::Exit


### Database menu:
set m .menu.db
menu $m -postcommand "updateMenuStates $m"
.menu add cascade -label Database -menu $m
$m add command -label FileClose -acc "Ctrl+W" -command ::file::Close
$m add checkbutton -label LoadatStartup -variable ::autoLoadBases_currdb -command {
  if {[::file::autoLoadBases.remove $::curr_db] == -1} {
    ::file::autoLoadBases.add $::curr_db
  }
}
$m add separator
menu $m.copygames
  $m.copygames add command -label FileNew -command {
    set srcBase $::curr_db
    set destBase [::file::New]
    if {$destBase ne ""} {
      foreach {tag value} [sc_base extra $srcBase] {
        if {$tag ne "type"} {
          # Try to copy the database info (may not be supported by a database type like PGN)
          catch { sc_base extra $destBase $tag $value }
        }
      }
      ::windows::gamelist::CopyGames {} $srcBase $destBase all false
    }
  }
  $m.copygames add separator
  set ::menuDBCopyGamesIdx [expr [$m.copygames index end] +1]
$m add cascade -label CopyAllGames -menu $m.copygames
menu $m.exportfilter
  $m.exportfilter add command -label ToolsExpFilterPGN \
      -command {exportGames filter PGN}
  $m.exportfilter add command -label ToolsExpFilterHTML \
      -command {exportGames filter HTML}
  $m.exportfilter add command -label ToolsExpFilterHTMLJS \
      -command {::html::exportCurrentFilter}
  $m.exportfilter add command -label ToolsExpFilterRTF \
      -command {::rtf::exportFilterGames}
  $m.exportfilter add command -label ToolsExpFilterCB \
      -command {exportChessBase}
$m add cascade -label ToolsExpFilter -menu $m.exportfilter
menu $m.importfile
$m add cascade -label ToolsImportFile -menu $m.importfile
$m add command -label ToolsImportExportFolder -command importFolder
$m add separator
$m add command -label ToolsDownloadTWIC -command "::twic::downloadWeek latest"
$m add command -label DbImportLumbra -command ::dbdownload::importLumbra
$m add command -label DbImportAjedrezCorr -command {::dbdownload::importAjedrez CORR}
$m add command -label DbImportAjedrezOTB -command {::dbdownload::importAjedrez OTB}
$m add command -label DbImportMillionBase -command ::dbdownload::importMillionBase
$m add separator
menu $m.utils
  $m.utils add checkbutton -label FileMaintWin -accelerator "Ctrl+M" -variable maintWin -command ::maint::OpenClose
  $m.utils add command -label FileMaintCompact -command compactDB
  $m.utils add command -label FileMaintClass -command classifyAllGames
  $m.utils add checkbutton -label FileMaintNameEditor -command nameEditor -variable nameEditorWin -accelerator "Ctrl+Shift+N"
  $m.utils add command -label StripTags -command stripTags
  $m.utils add separator
  $m.utils add command -label FileMaintDelete -state disabled -command markTwins
  $m.utils add command -label FileMaintTwin -command updateTwinChecker
  $m.utils add separator
  $m.utils add command -label Cleaner -command cleanerWin
$m add cascade -label FileMaint -menu $m.utils
menu $m.spell
  $m.spell add command -label FileMaintNamePlayer -command {openSpellCheckWin Player}
  $m.spell add command -label FileMaintNameEvent -command {openSpellCheckWin Event}
  $m.spell add command -label FileMaintNameSite -command {openSpellCheckWin Site}
  $m.spell add command -label FileMaintNameRound -command {openSpellCheckWin Round}
  $m.spell add command -label AddEloRatings -command {allocateRatings}
$m add cascade -label FileMaintName -menu $m.spell
$m add separator
set ::menuDbSwitchIdx [expr [$m index end] +1]


### Edit menu:
set m .menu.edit
menu $m
.menu add cascade -label Edit -menu $m
$m add command -label EditUndo -accelerator "Ctrl+z" -command { undoFeature undo }
$m add command -label EditRedo -accelerator "Ctrl+y" -command { undoFeature redo }
$m add separator
$m add command -label EditSetup -accelerator "S" -command setupBoard
$m add command -label EditCopyBoard -accelerator "Ctrl+Shift+C" -command copyFEN
$m add command -label EditPasteBoard -accelerator "Ctrl+Shift+V" -command pasteFEN
$m add command -label PgnFileCopy -command ::pgn::PgnClipboardCopy
$m add command -label EditPastePGN -command importClipboardGame
$m add separator
$m add command -label EditNullMove -accelerator "Ctrl+Alt+0" -command { addMoveUCI 0000 }
$m add separator
menu $m.strip
  $m.strip add command -label EditStripComments -command {::game::Strip comments}
  $m.strip add command -label EditStripVars -command {::game::Strip variations}
  $m.strip add command -label EditStripBegin -command {::game::TruncateBegin}
  $m.strip add command -label EditStripEnd -command {::game::Truncate}
$m add cascade -label EditStrip -menu $m.strip
$m add separator
$m add command -label EditReset -command ::windows::gamelist::ClearClipbase
$m add command -label EditCopy -command ::gameAddToClipbase
$m add command -label EditPaste -command {
  sc_clipbase paste
  ::notify::GameChanged
}


### Game menu:
set m .menu.game
menu $m -postcommand "updateMenuStates $m"
.menu add cascade -label Game -menu $m
$m add command -label GameNew -accelerator "Ctrl+N" -command ::game::Clear
$m add command -label GameReload -command ::game::Reload
$m add separator
$m add command -label GameReplace -command gameReplace -accelerator "Ctrl+S"
$m add command -label GameAdd -command gameAdd  -accelerator "Ctrl+Shift+S"
menu $m.exportcurrent
  $m.exportcurrent add command -label ToolsExpCurrentPGN \
      -command {exportGames current PGN}
  $m.exportcurrent add command -label ToolsExpCurrentHTML \
      -command {exportGames current HTML}
  $m.exportcurrent add command -label ToolsExpCurrentHTMLJS \
      -command {::html::exportCurrentGame}
  $m.exportcurrent add command -label ToolsExpCurrentRTF \
      -command {::rtf::exportCurrentGame}
$m add cascade -label ToolsExpCurrent -menu $m.exportcurrent
$m add command -label GameDelete -accelerator "Ctrl+X" -command ::game::ToggleDeleteFlag
$m add separator
$m add command -label GameFirst -accelerator "Ctrl+Shift+Up" -command {::game::LoadNextPrev first}
$m add command -label GamePrev -accelerator "Ctrl+Up" -command {::game::LoadNextPrev previous}
$m add command -label GameNext -accelerator "Ctrl+Down" -command {::game::LoadNextPrev next}
$m add command -label GameLast -accelerator "Ctrl+Shift+Down" -command {::game::LoadNextPrev last}
$m add command -label GameRandom -command ::game::LoadRandom -accelerator "Ctrl+?"
$m add separator
$m add command -label GameDeepest -accelerator "Ctrl+Shift+D" -command {
  sc_move ply [sc_eco game ply]
  updateBoard
}
$m add command -label GameGotoMove -accelerator "Ctrl+U" -command ::game::GotoMoveNumber
$m add command -label GameNovelty -accelerator "Ctrl+Shift+Y" -command findNovelty
$m add command -label PlayTournament -command { compInit } -accelerator "Ctrl+Shift+R"
bind . <Control-Shift-R> { compInit }


### Search menu:
set m .menu.search
menu $m
.menu add cascade -label Search -menu $m
$m add command -label SearchCurrent -command ::search::board -accelerator "Ctrl+Shift+B"
$m add command -label SearchHeader -command ::search::header -accelerator "Ctrl+Shift+H"
$m add command -label SearchMaterial -command ::search::material -accelerator "Ctrl+Shift+M"
$m add command -label SearchMoves -command ::search::moves
$m add command -label SearchCQL -command ::search::cql
$m add command -label SearchComments -command ::search::comments::Open
$m add command -label SearchResetAll -command ::search::filter::resetAll
$m add separator
$m add checkbutton -label WindowsPList -variable plistWin -command ::plist::toggle -accelerator "Ctrl+Shift+P"
$m add checkbutton -label WindowsTmt -variable tourneyWin -command ::tourney::toggle -accelerator "Ctrl+Shift+T"



### Play menu:
set m .menu.play
menu $m -postcommand "updateMenuStates $m"
.menu add cascade -label Play -menu $m
$m add command -label LichessPuzzles -command ::lichess_puzzles::start
$m add command -label Woodpecker -command ::woodpecker::ui::open
$m add separator
$m add command -label ToolsPlayVsEngine -command ::sergame::config
$m add command -label ToolsTrainFics -command ::fics::config
$m add command -label ToolsTrainLSS -command ::lss::config
$m add command -label ToolsTrainICCF -command ::iccf::config
$m add separator
menu $m.training
  $m.training add command -label ToolsTrainOpenings -command ::opening::config
  $m.training add command -label ToolsTrainTactics -command ::tactics::config
$m add cascade -label ToolsTraining -menu $m.training

### Windows menu:
set m .menu.windows
menu $m
.menu add cascade -label Windows -menu $m
$m add checkbutton -label WindowsComment -var ::windows::commenteditor::isOpen -command "::makeCommentWin toggle" -accelerator "Ctrl+E"
# The review progress pane: a pane of the app, opened like any other and fed by
# whatever run is in flight. No accelerator: it is not a workspace the reader
# switches to constantly.
$m add command -label ReviewProgressTitle -command ::reviewprogress::ui::open
$m add checkbutton -label WindowsPGN -variable pgnWin -command ::pgn::OpenClose  -accelerator "Ctrl+P"
$m add checkbutton -label OptionsWindowsShowGameInfo -variable showGameInfo -command {::toggleGameInfo; ::resizeMainBoard}
$m add separator
$m add command -label WindowsGList -command ::windows::gamelist::Open  -accelerator "Ctrl+L"
# One list over the databases the last search used: the selection the selector
# remembers, opened as a single ordered list.
$m add command -label MergedListTitle -command ::merged::Open  -accelerator "Ctrl+Shift+L"
# A search on several databases shows one merged list; this is the switch back
# to a game list per database.
$m add checkbutton -label MergedOneList -variable ::merged::openOnMultiSearch
$m add checkbutton -label WindowsSwitcher -variable baseWin -accelerator "Ctrl+D" -command ::windows::switcher::Open
$m add command -label ToolsCross -accelerator "Ctrl+Shift+X" -command ::crosstab::Open
$m add checkbutton -label WindowsECO -accelerator "Ctrl+Shift+E" -variable ::windows::eco::isOpen -command {::windows::eco::OpenClose}
$m add checkbutton -label WindowsStats -variable ::windows::stats::isOpen -accelerator "Ctrl+I" -command ::windows::stats::Open
$m add checkbutton -label WindowsTree -variable treeWin -command ::tree::make -accelerator "Ctrl+T"
$m add checkbutton -label WindowsBook -variable ::book::isOpen -command ::book::open -accelerator "F6"
$m add checkbutton -label TablebaseWindow -variable ::tablebase::window::isOpen -command ::tablebase::window::Open -accelerator "Ctrl+="
$m add checkbutton -label Board3D -variable ::windows::game3d::isOpen -command ::windows::game3d::toggle -accelerator "F12"
# The browser interface (scid-web): start it and open its page; stop it.
$m add command -label WindowsWebInterface -command ::windows::webserver::open
$m add command -label WindowsWebStop -command ::windows::webserver::stop -state disabled
set ::menuWebStop [$m index end]
$m add checkbutton -label WindowsPresentationBoard -variable ::windows::present::isOpen -command ::windows::present::toggle -accelerator "Ctrl+Shift+W"
$m add checkbutton -label WindowsPresentationFreeze -variable ::windows::present::frozen -command ::windows::present::freeze -accelerator "Ctrl+Shift+F"
$m add command -label WindowsGraph -command ::tools::graphs::time::Open
$m add separator
$m add command -label WindowsEPD -command {::epd::newEpdWin open}




### Tools menu:
set m .menu.tools
menu $m
.menu add cascade -label Tools -menu $m
$m  add command -label ToolsConfigureEngines -command ::enginelist::choose
$m  add command -label ToolsStartEngine1 \
    -command "::enginewin::start 1" -accelerator [::enginecfg::keyLabel 1]
set ::menuEngineStart(1) [$m index end]
$m  add command -label ToolsStartEngine2 \
    -command "::enginewin::start 2" -accelerator [::enginecfg::keyLabel 2]
set ::menuEngineStart(2) [$m index end]
$m  add command -label ToolsRapidAnnotate \
    -accelerator "Ctrl+Shift+A" -command ::rapid_annotate::commit
# What's the threat? asks the engine about the board in front of the reader, on
# a connection of its own, and writes the answer into the current move's comment.
# The label is the key, as above.
$m  add command -label ToolsWhatThreat -command ::reviewthreat::ask
$m  add command -label ToolsScreenshot -command {::board::saveImageDialog .main.board}
$m add separator
$m add checkbutton -label ToolsFilterGraph \
    -accelerator "Ctrl+Shift+G" -variable filterGraph -command tools::graphs::filter::Open
$m add checkbutton -label ToolsAbsFilterGraph \
    -accelerator "Ctrl+Shift+J" -variable absfilterGraph -command tools::graphs::absfilter::Open
$m add command -label ToolsOpReport \
    -accelerator "Ctrl+Shift+O" -command ::optable::makeReportWin
$m add command -label ToolsTracker \
    -accelerator "Ctrl+Shift+K" -command ::ptrack::make
$m add command -label ToolsBookTuning -command ::book::tuning
$m add command -label ToolsCtgConvert -command ::book::convertCtg
# E-boards are driven as engines (see ::uci::parseline); the entry says how.
$m add command -label ToolsConnectHardware -command {helpWindow Eboards}
$m add separator
menu $m.pinfo
  $m.pinfo add command -label GraphOptionsWhite -command { ::pinfo::playerInfo [sc_game info white] }
  $m.pinfo add command -label GraphOptionsBlack -command { ::pinfo::playerInfo [sc_game info black] }
$m add cascade -label ToolsPInfo -menu $m.pinfo
$m add command -label ToolsPlayerReport -command ::preport::preportDlg
$m add command -label ToolsRating -command {::tools::graphs::rating::Refresh both}
$m add separator
$m add command -label ToolsDownloadManager -command ::downloadmgr::open
$m add command -label ToolsPublishLichessStudy -command ::lichstudy::publishCurrent


### Options menu:
set m .menu.options
menu $m
.menu add cascade -label Options -menu $m
menu $m.language
  foreach l $::languages {
      $m.language add radiobutton -label $::langName($l) \
          -underline $::langUnderline($l) -variable language -value $l \
          -command "setLanguage; ::notify::PosChanged pgnonly"
  }
$m add cascade -label OptionsLanguage -menu $m.language
menu $m.theme -tearoff 1
set ::menuThemeListIdx [expr [$m.theme index end] +1]
$m add cascade -label OptionsTheme -menu $m.theme
menu $m.savelayout
menu $m.restorelayout
    foreach i {OptionsLayoutDefault 2 3} slot {1 2 3} {
      $m.savelayout add command -label $i -command "::docking::layout_save $slot"
      $m.restorelayout add command -label $i -command "::docking::layout_restore $slot"
    }
$m add command -label ConfigureScid -command { ::preferences::Open toggle }
$m add command -label OptionsResources -command ::preferences::resources
menu $m.export
  $m.export add command -label OptionsExportPGNText -underline 0 -command "setExportText PGN"
  $m.export add command -label OptionsExportHTMLText -underline 0 -command "setExportText HTML"
$m add cascade -label OptionsExport -menu $m.export
$m add command -label OptionsBoardNames -command editMyPlayerNames
$m add separator
$m add checkbutton -label FullScreen -variable optionFullScreen \
  -command { wm attributes . -fullscreen [expr ![wm attributes . -fullscreen]] }
$m add checkbutton -label OptionsWindowsDock -variable windowsDock
$m add cascade -label OptionsWindowsSaveLayout -menu $m.savelayout
$m add cascade -label OptionsWindowsRestoreLayout -menu $m.restorelayout
$m add command -label OptionsResetGeometry -command ::win::resetAllGeometry
$m add separator
$m add command -label OptionsSave -command options.write
$m add checkbutton -label OptionsAutoSave -variable optionsAutoSave \
    -command { if {!$::optionsAutoSave} { options.autoSaveHack } }


### Help menu:
set m .menu.helpmenu
menu $m
.menu add cascade -label Help -menu $m
set acc [expr {$macOS ? "Command-?" : "F1"}]
$m add command -label HelpContents -command {helpWindow Contents} -accelerator "$acc"
$m add command -label HelpIndex -command {helpWindow Index}
$m add command -label HelpGuide -command {helpWindow Guide}
$m add command -label HelpHints -command {helpWindow Hints}
$m add command -label HelpContact -command {helpWindow Author}
$m add separator
$m add command -label HelpTip -command ::tip::show
$m add separator
$m add command -label UpdateCheck -command ::appupdate::check
$m  add command -label HelpAbout -command helpAbout


##################################################
# Store menu labels for translations and help messages
set ::menuHelpMessage {}
proc translateMenuLabels {m} {
    bind $m <<MenuSelect>> {
        set idx [%W index active]
        if {$idx != "none"} {
            # Tcl/Tk seems to generate strange window names for menus that
            # are configured to be a toplevel window main menu, e.g.
            # .menu.file get reported as ".#menu.#menu#file" and
            # .menu.file.utils is ".#menu.#menu#file.#menu#file#utils"
            # I have no idea why it does this, but to avoid it we
            # convert a window paths with hashes to its true value:
            regsub -all "\#" [winfo name %W] . win
            set ::menuHelpMessage {}
            catch {
                set lbl $::MenuLabels($win,$idx)
                set ::menuHelpMessage $::helpMessage($::language,$lbl)
            }
            updateStatusBar
        } elseif {$::menuHelpMessage ne ""} {
            set ::menuHelpMessage {}
            updateStatusBar
        }
    }

    set n [$m index end]
    for {set i 0} {$n != "none" && $i <= $n} {incr i} {
        set type [$m type $i]
        if {$type != "separator" && $type != "tearoff"} {
            set lbl [$m entrycget $i -label]
            set ::MenuLabels($m,$i) $lbl
            set under 0
            catch { set under $::menuUnder($::language,$lbl) }
            $m entryconfig $i -label [tr $lbl] -underline $under
        }
        if {$type == "cascade"} {
            set submenu [$m entrycget $i -menu]
            if {$submenu ne ".menu.options.language"} {
                translateMenuLabels $submenu
            }
        }
    }
}
# Issue a command to a menu entry
proc menuConfig {{m} {label} {cmd} args} {
    foreach {key lbl} [array get ::MenuLabels "$m*"] {
        if {$lbl == $label} {
            set idx [lindex [split $key ","] 1]
            $m $cmd $idx {*}$args
            break
        }
    }
}
# Show which preset each engine shortcut starts at the point of use. The
# assignment lives in ::enginecfg and changes while the app is running, so the
# Tools menu is repainted after an edit and after a language change, not only
# when it is built.
namespace eval menus {}
proc ::menus::engineShortcutLabels {} {
    if {![info exists ::menuEngineStart]} { return }
    foreach id {1 2} {
        set tag [expr {$id == 1 ? "ToolsStartEngine1" : "ToolsStartEngine2"}]
        set label [tr $tag]
        set name [::enginecfg::shortcutEngine $id]
        if {$name ne ""} { append label ": $name" }
        catch {
            .menu.tools entryconfig $::menuEngineStart($id) -label $label \
                -accelerator [::enginecfg::keyLabel $id]
        }
    }
}
translateMenuLabels .menu
::menus::engineShortcutLabels
set fileExitHack [.menu.file index end]
set ::MenuLabels(.menu.file,end) $::MenuLabels(.menu.file,$fileExitHack)
array unset ::MenuLabels ".menu.file,$fileExitHack"


##################################################
# updateMenuStates:
#   Update all the menus, rechecking which state each item should be in.
#
proc updateMenuStates {{menuname}} {
  set m .menu
  switch -- $menuname {
  {.menu.file} {
      ::bookmarks::Refresh

      # update recent Tree list (open base as Tree)
      set ntreerecent [::recentFiles::treeshow .menu.file.recenttrees]

      # Remove and reinsert the Recent files list and Exit command:
      set idx2 [expr {[$m.file index end] -1}]
      $m.file delete $::menuFileRecentIdx $idx2
      set nrecent [::recentFiles::show $m.file $::menuFileRecentIdx]
      if {$nrecent > 0} {
        $m.file insert [expr $::menuFileRecentIdx + $nrecent] separator
      }
    }
  {.menu.db} {
      set ::autoLoadBases_currdb [expr {[::file::autoLoadBases.find $::curr_db] >= 0}]
    }
  {.menu.play} {
      set n [$m.play index end]
      set st normal
      if {[info exists ::playMode]} { set st disabled }
      for {set i 0} {$i <= $n} {incr i} {
        catch { $m.play entryconfig $i -state $st }
      }
    }
  {.menu.game} {
    set isReadOnly [sc_base isReadOnly $::curr_db]
    # Load first/last/random/game number buttons:
    set filtercount [sc_filter count]
    if {$filtercount == 0} {set state disabled} else {set state normal}
    $m.game entryconfig [tr GameFirst] -state $state
    $m.game entryconfig [tr GameLast] -state $state
    $m.game entryconfig [tr GameRandom] -state $state

    # Find if there is an active Game List window for sort order
    set sortStr ""
    set filter "dbfilter"
    foreach w $::windows::gamelist::wins {
      if {$::gamelistBase($w) == $::curr_db && [info exists ::glistSortStr($w.games.glist)]} {
        set sortStr [string trim $::glistSortStr($w.games.glist)]
        set filter $::gamelistFilter($w)
        break
      }
    }

    # Load previous button:
    set state disabled
    if {$sortStr != "" && $sortStr != "0 +" && [sc_game number] > 0} {
      set r [sc_base gamelocation $::curr_db $filter $sortStr [sc_game number]]
      if {$r != "none" && $r > 0} { set state normal }
    } else {
      if {[sc_filter previous]} {set state normal}
    }
    $m.game entryconfig [tr GamePrev] -state $state
    .main.tb.gprev configure -state $state

    # Reload button:
    if {[sc_game number]} {set state normal} else {set state disabled}
    $m.game entryconfig [tr GameReload] -state $state

    # Load next button:
    set state disabled
    if {$sortStr != "" && $sortStr != "0 +" && [sc_game number] > 0} {
      set r [sc_base gamelocation $::curr_db $filter $sortStr [sc_game number]]
      if {$r != "none" && $r < [expr {[sc_filter count $::curr_db $filter] - 1}]} { set state normal }
    } else {
      if {[sc_filter next]} {set state normal}
    }
    $m.game entryconfig [tr GameNext] -state $state
    .main.tb.gnext configure -state $state

    # Save add button:
    set state normal
    $m.game entryconfig [tr GameAdd] -state $state

    # Save replace button:
    set state normal
    if {[sc_game number] == 0  ||  $isReadOnly } {
      set state disabled
    }
    $m.game entryconfig [tr GameReplace] -state $state

    # Delete game button:
    set state normal
    if {[sc_game number] == 0  ||  $isReadOnly } {
      set state disabled
    }
    $m.game entryconfig [tr GameDelete] -state $state
  }
  {.menu.options} {
    set ::optionsFullScreen [wm attributes . -fullscreen]
  }
  }
}

# Update the dynamic menus relative to current/open databases
proc menuUpdateBases {} {
  set ::currentSlot $::curr_db
  .menu.db delete $::menuDbSwitchIdx end
  .menu.db.copygames delete $::menuDBCopyGamesIdx end
  .menu.db.importfile delete 0 end

  foreach i [sc_base list] {
    set fname [expr {$i == $::clipbase_db ? [tr clipbase] : [::file::BaseName $i]}]
    set readonly [sc_base isReadOnly $i]

    set baseLabel [format [tr MenuDatabaseSlot] $i $fname]
    set underline [string first $i $baseLabel]

    .menu.db add radiobutton -variable currentSlot -value $i \
        -label $baseLabel \
        -underline $underline -accelerator "Ctrl+$i"\
        -command [list ::file::SwitchToBase $i]

    if {$i != $::curr_db && ! $readonly} {
        .menu.db.copygames add command -label $baseLabel \
            -command "::windows::gamelist::CopyGames {} $::curr_db $i all"
    }

    if {! $readonly} {
        .menu.db.importfile add command -label [format [tr MenuImportIntoSlot] $i $fname] \
            -command "importPgnFile $i"
    }
  }

  #Current database
  set notClipbase [expr {$::curr_db != $::clipbase_db ? "normal" : "disabled"}]
  set canChange   [expr {![sc_base isReadOnly $::curr_db] ? "normal" : "disabled"}]
  set canCompact  [expr {[baseIsCompactable] ? "normal" : "disabled"}]
  set notEmpty    [expr {[sc_base numGames $::curr_db] != 0 ? "normal" : "disabled"}]

  menuConfig .menu.db FileClose entryconfig -state $notClipbase
  menuConfig .menu.db LoadatStartup entryconfig -state $notClipbase
  menuConfig .menu.db CopyAllGames entryconfig -state $notEmpty
  menuConfig .menu.db ToolsExpFilter entryconfig -state $notEmpty
  menuConfig .menu.db FileMaintName entryconfig -state $canChange
  menuConfig .menu.db.utils Cleaner          entryconfig -state $canChange
  menuConfig .menu.db.utils StripTags        entryconfig -state $canChange
  menuConfig .menu.db.utils FileMaintDelete  entryconfig -state $canChange
  menuConfig .menu.db.utils FileMaintClass   entryconfig -state $canChange
  menuConfig .menu.db.utils FileMaintTwin    entryconfig -state $canChange
  menuConfig .menu.db.utils FileMaintCompact entryconfig -state $canCompact
  menuConfig .menu.db.utils FileMaintNameEditor entryconfig -state $canChange
}

proc menuUpdateThemes {} {
  set m .menu.options.theme
  $m delete $::menuThemeListIdx end
  # Combine registered themes with deferred (not yet loaded) ones
  set allThemes [ttk::style theme names]
  if {[info exists ::deferredThemes]} {
      foreach name [dict keys $::deferredThemes] {
          if {$name ni $allThemes} {
              lappend allThemes $name
          }
      }
  }
  foreach i [lsort $allThemes] {
      # Skip alt and clam themes as they are essentially duplicates of classic
      if {$i eq "alt" || $i eq "clam"} { continue }
      if {$i eq "omarchy" && "Omarchy" in $allThemes} { continue }
      set themeLabel [expr {$i eq "omarchy" ? "Omarchy" : $i}]
      $m add radiobutton -label $themeLabel -value $i -variable ::lookTheme \
      -command {::loadDeferredTheme $::lookTheme; set ::omarchyAutoTheme 0; ttk::style theme use $::lookTheme; configure_menus}
  }

  # Omarchy-only toggle: whether to keep following the Omarchy color theme
  # automatically. Selecting a theme above turns this off.
  if {[info commands ::omarchyTheme::isOmarchy] ne "" && [::omarchyTheme::isOmarchy]} {
      $m add separator
      $m add checkbutton -label [tr OptionsThemeOmarchy] -variable ::omarchyAutoTheme
      set ::MenuLabels($m,[$m index end]) OptionsThemeOmarchy
  }
}

##############################
# Multiple-language menu support functions.

# configMenuText:
#    Reconfigures the main window menus. Called when the language is changed.
#
proc configMenuText {menu entry tag lang} {
  global menuLabel menuUnder
  if {[info exists menuLabel($lang,$tag)] && [info exists menuUnder($lang,$tag)]} {
    $menu entryconfig $entry -label $menuLabel($lang,$tag) -underline $menuUnder($lang,$tag)
  } else {
    $menu entryconfig $entry -label $menuLabel(E,$tag) -underline $menuUnder(E,$tag)
  }
}

proc setLanguageMenus {} {
  set lang $::language
  foreach {key lbl} [array get ::MenuLabels] {
      lassign [split $key ","] m idx
      if {![winfo exists $m]} { continue }
      set under 0
      catch { set under $::menuUnder($lang,$lbl) }
      $m entryconfig $idx -label [tr $lbl] -underline $under
  }

  # The database slot entries are rebuilt by menuUpdateBases rather than
  # registered in MenuLabels, so redraw them for the language just selected.
  menuUpdateBases

  ::optable::ConfigMenus
  ::preport::ConfigMenus
  ::tools::graphs::rating::ConfigMenus
  ::menus::engineShortcutLabels

  # Check for duplicate menu underline characters in this language:
  # set ::verifyMenus 1
  if {[info exists ::verifyMenus] && $::verifyMenus} {
    foreach m {file edit game search windows tools options help} {
      set list [checkMenuUnderline .menu.$m]
      if {[llength $list] > 0} {
        puts stderr "Menu $m has duplicate underline letters: $list"
      }
    }
  }
}

################################################################################
# checkMenuUnderline:
#  Given a menu widget, returns a list of all the underline
#  characters that appear more than once.
################################################################################
proc checkMenuUnderline {menu} {
  array set found {}
  set duplicates {}
  set last [$menu index last]
  for {set i [$menu cget -tearoff]} {$i <= $last} {incr i} {
    if {[string equal [$menu type $i] "separator"]} {
      continue
    }
    set char [string index [$menu entrycget $i -label] \
        [$menu entrycget $i -underline]]
    set char [string tolower $char]
    if {$char == ""} {
      continue
    }
    if {[info exists found($char)]} {
      lappend duplicates $char
    }
    set found($char) 1
  }
  return $duplicates
}

################################################################################
#
################################################################################
proc configInformant { w } {
  global informant informantDefaults

  ttk::frame $w.spinF
  set idx 0
  set row 0

  foreach i {!? ?! ? ?? += +/- +- +--} {
    ttk::label $w.spinF.labelExpl$idx -text [ ::tr "Informant$i" ]
    set lbl "$i"
    if {[info exists informantDefaults($i)]} {
      append lbl " ($informantDefaults($i))"
    }
    ttk::label $w.spinF.label$idx -text $lbl
     # Allow the configuration of "won game" up to "Mate found"
     if {$i == "+--"} {
         ttk::spinbox $w.spinF.sp$idx -textvariable informant($i) -width 5 -from 0.0 -to 328.0 -increment 1.0 -validate all -validatecommand { regexp {^[0-9]\.[0-9]$} %P }
     } else {
         ttk::spinbox $w.spinF.sp$idx -textvariable informant($i) -width 5 -from 0.0 -to 9.9 -increment 0.1 -validate all -validatecommand { regexp {^[0-9]\.[0-9]$} %P }
     }
    grid $w.spinF.labelExpl$idx -row $row -column 0 -sticky w
    incr row
    grid $w.spinF.label$idx -row $row -column 0 -sticky w
    grid $w.spinF.sp$idx -row $row -column 1 -sticky w -padx "0 5" -pady "0 5"
    incr row
    incr idx
  }
  pack $w.spinF
}

################################################################################

proc configFICS { w } {
  ttk::label $w.lterm -text [::tr FICSTerminalColor]
  canvas $w.termSample -width 30 -height 20 -background $::fics::consolebg -highlightthickness 1
  ttk::button $w.bterm -text "..." -command [list ::fics::chooseTerminalColor $w.termSample]

  ttk::label $w.ltext -text [::tr FICSTextColor]
  canvas $w.textSample -width 30 -height 20 -background $::fics::consolefg -highlightthickness 1
  ttk::button $w.btext -text "..." -command [list ::fics::chooseTextColor $w.textSample]

  grid $w.lterm -row 0 -column 0 -sticky w -padx "0 10"
  grid $w.termSample -row 0 -column 1 -padx "0 5"
  grid $w.bterm -row 0 -column 2
  grid $w.ltext -row 1 -column 0 -sticky w -padx "0 10" -pady "10 0"
  grid $w.textSample -row 1 -column 1 -padx "0 5" -pady "10 0"
  grid $w.btext -row 1 -column 2 -pady "10 0"
}

proc getBooksDir { widget } {
  global scidBooksDir
  set dir [tk_chooseDirectory -initialdir $scidBooksDir -parent [winfo toplevel $widget] -mustexist 1]
  if {$dir != ""} {
      setBooksDir $dir
      $widget delete 0 end
      $widget insert end $dir
  }
}

proc setBooksDir { dir } {
  global scidBooksDir
  set scidBooksDir $dir
}

proc getTacticsBasesDir { widget } {
  global scidBasesDir
  set dir [tk_chooseDirectory -initialdir $scidBasesDir -parent [winfo toplevel $widget] -mustexist 1]
  if {$dir != ""} {
      setTacticsBasesDir $dir
      $widget delete 0 end
      $widget insert end $dir
  }
}

proc setTacticsBasesDir { dir } {
  global scidBasesDir
  set scidBasesDir $dir
}

proc getPhotoDir { widget } {
  set idir [pwd]
  if { [info exists ::scidPhotoDir] } { set idir $::scidPhotoDir }
  set dir [tk_chooseDirectory -initialdir $idir -parent [winfo toplevel $widget] -mustexist 1]
  if {$dir != ""} {
      if { [setPhotoDir $dir] } {
          $widget delete 0 end
          $widget insert end $dir
      }
  }
}

proc setPhotoDir { dir } {
    set ::scidPhotoDir $dir
    ::options.store ::scidPhotoDir
    set n [loadPlayersPhoto]
    set ret [lindex $n 0]
    tk_messageBox -parent .resDialog -message "Found $ret images in [lindex $n 1] file(s)"
    ::notify::GameChanged
    return $ret
}

proc getThemePkgFile { widget} {
  global initialDir
  set fullname [tk_getOpenFile -parent [winfo toplevel $widget] -title "Select a pkgIndex.tcl file for themes" -initialdir [file dirname $::ThemePackageFile] -initialfile $::ThemePackageFile \
	       -filetypes { {Theme "pkgIndex.tcl"} }]
  if { $fullname != "" && $fullname != $::ThemePackageFile && ! [readThemePkgFile $fullname] } {
      $widget delete 0 end
      $widget insert end $fullname
  }
}

proc readThemePkgFile { fullname } {
    if {$fullname ne "" && $fullname != $::ThemePackageFile } {
        set count [llength [ttk::style theme names]]
        set ret [ catch { ::safeSourceStyle $fullname } ]
        set newthemes [expr [llength [ttk::style theme names]] - $count]
        if { $ret == 0 && $newthemes > 0  } {
            menuUpdateThemes
            set ::ThemePackageFile $fullname
        }
        tk_messageBox -parent .resDialog -message "$newthemes new theme(s) found."
    } else {
        set ::ThemePackageFile $fullname
        tk_messageBox -parent .resDialog -message "No new themes loaded."
        set ret 0
    }
    return $ret
}

proc getECOFile { widget } {
  global ecoFile
  set ftype { { "Scid ECO files" {".eco"} } }
  set fullname [tk_getOpenFile -parent [winfo toplevel $widget] -initialdir [file dirname $ecoFile] -filetypes $ftype -title "Load ECO file"]
  if { [readECOFile $fullname] } {
      $widget delete 0 end
      $widget insert end $fullname
  }
}

proc readECOFile { fullname } {
  global ecoFile
  if {[string compare $fullname ""]} {
    if {[catch {sc_eco read $fullname} result]} {
      tk_messageBox -title "scidCommunity" -type ok -icon warning -message $result -parent .resDialog
    } else {
      set ecoFile $fullname
      tk_messageBox -title "scidCommunity: ECO file loaded." -type ok -icon info -parent .resDialog \
          -message "ECO file $fullname loaded: $result positions.\n\nTo have this file automatically loaded when you start Scid, select \"Save Options\" from the Options menu before exiting."
      return 1
    }
  } else {
      set ecoFile $fullname
  }
  return 0
}

proc updateLocale {} {
  global locale
  sc_info decimal $locale(numeric)
  ::windows::gamelist::Refresh
  updateTitle
}

proc chooseHighlightColor {} {
  set col [ tk_chooseColor -initialcolor $::highlightLastMoveColor -title "scidCommunity"]
  if { $col != "" } {
    set ::highlightLastMoveColor $col
    updateBoard
  }
}


### End of file: menus.tcl

