############################################################
### PGN window

namespace eval pgn {
  ################################################################################
  #
  ################################################################################
  proc ChooseColor {type name} {
    global pgnColor
    set initial_color {}
    if {$::pgnColor($type) ne ""} {
      lappend initial_color "-initialcolor" $::pgnColor($type)
    }
    set x [tk_chooseColor {*}$initial_color -title "PGN $name color"]
    if {$x != ""} { set pgnColor($type) $x; ::pgn::ResetColors }
  }
  ################################################################################
  #
  ################################################################################
  proc PgnClipboardCopy {} {
      setLanguageTemp E
      set pgnStr [sc_game pgn -width 75 -indentComments $::pgn::indentComments \
          -indentVariations $::pgn::indentVars -space $::pgn::moveNumberSpaces]
      setLanguageTemp $::language

      set wt .tempFEN

      if {! [winfo exists $wt]} { text $wt }
      $wt delete 1.0 end
      $wt insert end $pgnStr sel
      ::utils::setClipboardText $pgnStr
      selection own $wt
      selection get
      ::pgn::showNotice [tr GameCopied]
  }

  # Copy the games numbered <games> of <base>, as they are stored, as one PGN text.
  proc CopyGames {base games} {
      busyCursor .
      update idletasks
      set err [catch {
        ::utils::setClipboardText [join [lmap g $games {
          sc_game pgn -base $base -gameNumber $g -english 1 -width 75 \
              -indentComments $::pgn::indentComments \
              -indentVariations $::pgn::indentVars -space $::pgn::moveNumberSpaces
        }] "\n"]
      } msg]
      unbusyCursor .
      if {$err} {
        tk_messageBox -type ok -icon warning -title "scidCommunity" -message $msg
        return
      }
      set n [llength $games]
      ::pgn::showNotice [expr {$n == 1 ? [tr GameCopied] : [format [tr GamesCopied] $n]}]
  }

  ################################################################################
  #
  ################################################################################
  proc OpenClose {} {
    global pgnWin pgnHeight pgnWidth pgnColor

    set w .pgnWin
    if {! [::win::createWindow $w [tr PgnWindowTitle] ]} {
      ::win::closeWindow $w
      return
    }

    ::keyboard::bindGameClipboard $w

    menu $w.menu
    ::setMenu $w $w.menu

    $w.menu add cascade -label PgnFile -menu $w.menu.file -underline 0
    $w.menu add cascade -label PgnOpt -menu $w.menu.opt -underline 0
    $w.menu add cascade -label PgnColor -menu $w.menu.color -underline 0
    $w.menu add cascade -label PgnHelp -menu $w.menu.helpmenu -underline 0
    foreach i {file opt color helpmenu} {
      menu $w.menu.$i -tearoff 0
    }

    $w.menu.file add command -label PgnFileCopy -command {::pgn::PgnClipboardCopy }

    $w.menu.file add command -label PgnFilePrint -command {
      set ftype {
        { "PGN files"  {".pgn"} }
        { "Text files" {".txt"} }
        { "All files"  {"*"}    }
      }
      set fname [tk_getSaveFile -initialdir [pwd] -filetypes $ftype -title "Save PGN file"]
      if {$fname != ""} {
        if {[file extension $fname] != ".txt" && [file extension $fname] != ".pgn" } {
          append fname ".pgn"
        }
        if {[catch {set tempfile [open $fname w]}]} {
          tk_messageBox -title "scidCommunity: Error saving file" -type ok -icon warning \
              -message "Unable to save the file: $fname\n\n"
        } else {
          puts $tempfile \
              [sc_game pgn -width 75 -symbols $::pgn::symbolicNags \
              -indentVar $::pgn::indentVars -indentCom $::pgn::indentComments \
              -space $::pgn::moveNumberSpaces -format plain -column $::pgn::columnFormat \
              -markCodes $::pgn::stripMarks]
          close $tempfile
        }
      }
    }
    $w.menu.file add separator
    $w.menu.file add command -label PgnFileClose \
        -command "::lichess_tournament::stopGamePolling; ::win::closeWindow $w"

    $w.menu.opt add checkbutton -label PgnOptColor \
        -variable ::pgn::showColor -command {::pgn::ResetColors}
    $w.menu.opt add checkbutton -label PgnOptShort \
        -variable ::pgn::shortHeader -command {::pgn::Refresh 1}
    $w.menu.opt add checkbutton -label PgnOptSymbols \
        -variable ::pgn::symbolicNags -command {updateBoard -pgn}
    $w.menu.opt add checkbutton -label PgnOptIndentC \
        -variable ::pgn::indentComments -command {updateBoard -pgn}
    $w.menu.opt add checkbutton -label PgnOptIndentV \
        -variable ::pgn::indentVars -command {updateBoard -pgn}
    $w.menu.opt add checkbutton -label PgnOptSpace \
        -variable ::pgn::moveNumberSpaces -command {updateBoard -pgn}
    $w.menu.opt add checkbutton -label PgnOptColumn \
        -variable ::pgn::columnFormat -command {updateBoard -pgn}
    $w.menu.opt add checkbutton -label PgnOptStripMarks \
        -variable ::pgn::stripMarks -command {updateBoard -pgn}
    $w.menu.opt add checkbutton -label PgnOptBoldMainLine \
        -variable ::pgn::boldMainLine -command {if { $::pgn::boldMainLine } { \
                                                     .pgnWin.text configure -font font_Bold } \
                                                else { .pgnWin.text configure -font font_Regular} }
    $w.menu.opt add checkbutton -label PgnOptCenter \
        -variable ::pgn::keepMoveCentred -command {::pgn::update_current_move}
    $w.menu.opt add checkbutton -label GInfoPhotos \
        -variable ::pgn::showPhoto -command {::pgn::Refresh 1}
    $w.menu.opt add checkbutton -label [tr Diagram] \
        -variable ::pgn::showDiagram -command {::pgn::Refresh 1}

    #ToDo: translate label
    $w.menu.opt add checkbutton -label "Notation Figurine" \
        -variable ::pgn::figurine -command {::pgn::Refresh 1}
    $w.menu.color add command -label PgnColorAnno \
        -command {::pgn::ChooseColor Nag annotation}
    $w.menu.color add command -label PgnColorComments \
        -command {::pgn::ChooseColor Comment comment}
    $w.menu.color add command -label PgnColorVars \
        -command {::pgn::ChooseColor Var variation}
    $w.menu.color add command -label PgnColorCurrent -command {::pgn::ChooseColor Current current}

    $w.menu.helpmenu add command -label PgnHelpPgn -command {helpWindow PGN}
    $w.menu.helpmenu add command -label PgnHelpIndex -command {helpWindow Index}

    translateMenuLabels $w.menu

    ttk::frame $w.frame
    ttk_text $w.text -wrap word -tabs {1c right 2c 4c}
    autoscrollBars y $w.frame $w.text
    after idle [list after idle [list RegisterDropEvents $w.text]]
    if { $::pgn::boldMainLine } {
        $w.text configure -font font_Bold
    }

    # Create bottom panel with tablebase and chess.com buttons
    ttk::frame $w.bottompanel
    ttk::button $w.bottompanel.tb -image ::icon::tb_web_tablebase -style Toolbutton -command ::tablebase::lookupPosition
    ::utils::tooltip::Set $w.bottompanel.tb [tr TBLookupTooltip]
    pack $w.bottompanel.tb -side left -padx 2

    ttk::button $w.bottompanel.lichesseval -image ::icon::tb_web_eval -style Toolbutton -command ::lichess_eval::lookupPosition
    ::utils::tooltip::Set $w.bottompanel.lichesseval [tr LichessEvalTooltip]
    pack $w.bottompanel.lichesseval -side left -padx 2

    ttk::button $w.bottompanel.lichess -image ::icon::tb_web_lichess -style Toolbutton -command ::pgn::openInLichess
    ::utils::tooltip::Set $w.bottompanel.lichess [tr LichessUploadTooltip]
    pack $w.bottompanel.lichess -side left -padx 2

    ttk::button $w.bottompanel.chesscom -image ::icon::tb_web_chesscom -style Toolbutton -command ::pgn::openInChessCom
    ::utils::tooltip::Set $w.bottompanel.chesscom [tr ChessComTooltip]
    pack $w.bottompanel.chesscom -side left -padx 2

    ttk::button $w.bottompanel.chessdb -image ::icon::tb_web_tree -style Toolbutton -command ::pgn::openInChessDB
    ::utils::tooltip::Set $w.bottompanel.chessdb [tr ChessDBTooltip]
    pack $w.bottompanel.chessdb -side left -padx 2

    ttk::button $w.bottompanel.lichessopenex -image ::icon::tb_web_explorer -style Toolbutton -command ::lichess_openex::openDialog
    ::utils::tooltip::Set $w.bottompanel.lichessopenex [tr LichessOpenExTooltip]
    pack $w.bottompanel.lichessopenex -side left -padx 2


    # Pause/Run button for Lichess tournament monitoring (initially hidden)
    # The visibility is managed by ::lichess_tournament::updatePauseButton
    ttk::button $w.bottompanel.monitor -text "Pause" -command ::lichess_tournament::togglePause
    ::utils::tooltip::Set $w.bottompanel.monitor [tr LichessMonitorTooltip]
    # Do not pack it yet; it will be packed if monitoring is active
    
    # Check if we should show it
    if {[info commands ::lichess_tournament::updatePauseButton] ne ""} {
      ::lichess_tournament::updatePauseButton
    }

    grid $w.frame -row 0 -column 0 -sticky news
    grid $w.bottompanel -row 1 -column 0 -sticky we
    grid rowconfigure $w 0 -weight 1
    grid rowconfigure $w 1 -weight 0
    grid columnconfigure $w 0 -weight 1

    set pgnWin 1
    # Whichever control closes the window (File > Close, the tab's X, the tab
    # menu), a live broadcast must stop being polled.
    bind $w <Destroy> {
      set pgnWin 0
      if {"%W" eq ".pgnWin"} { ::lichess_tournament::stopGamePolling }
    }

    # Take input focus even if -state is disabled
    # The move tags navigate on the button release, before that binding runs, so
    # update_current_move can tell a click from the other ways to change move.
    bind $w.text <ButtonPress-1> {
      focus %W
      set ::pgn::clicking 1
      after cancel ::pgn::centerCurrentMove
    }
    bind $w.text <ButtonRelease-1> {set ::pgn::clicking 0}

    # The keys that walk through the game also move the text's own cursor, which
    # is not shown, and Tk scrolls to it. Where the game cannot follow, as at the
    # end of a variation, nothing else would bring the current move back.
    foreach key {Left Right Up Down Home End} {
      bind $w.text <$key> {after idle ::pgn::update_current_move}
    }

    # A new size changes the wrapping and the middle of the window
    bind $w.text <Configure> ::pgn::centerCurrentMove

    # Bind right button to popup a contextual menu:
    bind $w.text <ButtonPress-$::MB3> "::pgn::contextMenu .pgnWin.text %X %Y"

    # Clicking on the header toggle between short-3-lines/full header
    $w.text tag bind tag <ButtonRelease-1> {
      if {[%W tag ranges sel] eq ""} {
        set ::pgn::shortHeader [expr {!$::pgn::shortHeader}]
        ::pgn::Refresh 1
        %W yview moveto 0
      }
    }

    # Workaround for Text widget bug (Tk 8.6.6+)
    # The new "asynchronous update of line heights" does not work if
    # the Text widget is inside an inactive ttk::notebook tab.
    if {![catch { $w.text sync }]} { bind $w.text <Visibility> "$w.text sync" }

    $w.text tag add Current 0.0 0.0
    ::pgn::ResetColors
  }

  # The menu of the move or comment at the screen position <x> <y>. It opens
  # without leaving the current move: only choosing an entry goes there first.
  proc contextMenu {win x y} {

    update idletasks

    set mctxt $win.ctxtMenu
    if { [winfo exists $mctxt] } { destroy $mctxt }
    set at @[expr {$x - [winfo rootx $win]}],[expr {$y - [winfo rooty $win]}]
    set current [sc_move pgn]
    set clicked $current
    regexp {(?:^| )[mc]_(\d+)(?: |$)} [$win tag names $at] -> clicked
    sc_move pgn $clicked
    if {[sc_var level] == 0} {
      set state disabled
    } else  {
      set state normal
    }
    sc_move pgn $current

    menu $mctxt
    $mctxt add command -label [tr EditCopyBoard] -command ::copyFEN
    $mctxt add separator

    menu $mctxt.evals1
    $mctxt.evals1 add command -label "Clear" -command {::addNag X}
    $mctxt.evals1 add command -label "!" -command {::addNag !}
    $mctxt.evals1 add command -label "?" -command {::addNag ?}
    $mctxt.evals1 add command -label "!?" -command {::addNag !?}
    $mctxt.evals1 add command -label "?!" -command {::addNag ?!}
    $mctxt.evals1 add command -label "!!" -command {::addNag !!}
    $mctxt.evals1 add command -label "??" -command {::addNag ??}

    menu $mctxt.evals2
    $mctxt.evals2 add command -label "Clear" -command {::addNag Y}
    $mctxt.evals2 add command -label "=" -command {::addNag =}
    $mctxt.evals2 add command -label "~" -command {::addNag ~}
    $mctxt.evals2 add command -label "+=" -command {::addNag +=}
    $mctxt.evals2 add command -label "=+" -command {::addNag =+}
    $mctxt.evals2 add command -label "+/-" -command {::addNag +/-}
    $mctxt.evals2 add command -label "-/+" -command {::addNag -/+}
    $mctxt.evals2 add command -label "+-" -command {::addNag +-}
    $mctxt.evals2 add command -label "-+" -command {::addNag -+}
    $mctxt.evals2 add command -label "+--" -command {::addNag +--}
    $mctxt.evals2 add command -label "--+" -command {::addNag --+}
    $mctxt.evals2 add command -label "N" -command {::addNag N}
    $mctxt.evals2 add command -label "D" -command {::addNag D}

    $mctxt add command -label [tr EditDelete] -state $state -command "::pgn::deleteVar"
    $mctxt add command -label [tr EditFirst] -state $state -command "::pgn::firstVar"
    $mctxt add command -label [tr EditMain] -state $state -command "::pgn::mainVar"
    menu $mctxt.merge
    foreach i [sc_base list] {
      if {[sc_base isReadOnly $i]} { continue }
      $mctxt.merge add command -label "$i [::file::BaseName $i]" -command [list ::pgn::mergeVarIn $i]
    }
    $mctxt add cascade -label [tr MergeVariationIn] -state $state -menu $mctxt.merge
    $mctxt add separator
    $mctxt add command -label "[tr EditStrip]:[tr EditStripBegin]" -command {::game::TruncateBegin}
    $mctxt add command -label "[tr EditStrip]:[tr EditStripEnd]" -command {::game::Truncate}
    $mctxt add separator
    $mctxt add command -label "[tr EditStrip]:[tr EditStripComments]" -command {::game::Strip comments}
    $mctxt add command -label "[tr EditStrip]:[tr EditStripVars]" -command {::game::Strip variations}
    $mctxt add separator
    $mctxt add cascade -label "!  ?  ..." -menu $mctxt.evals1
    $mctxt add cascade -label "+-  +/-  ..." -menu $mctxt.evals2
    $mctxt add command -label "[tr WindowsComment]" -command {::makeCommentWin}

    if {$clicked != $current} {
      foreach m [list $mctxt {*}[winfo children $mctxt]] {
        for {set i [$m index end]} {[string is integer -strict $i] && $i >= 0} {incr i -1} {
          if {[$m type $i] ne "command"} { continue }
          $m entryconfigure $i -command \
              "sc_move pgn $clicked; updateBoard; [$m entrycget $i -command]"
        }
      }
    }

    tk_popup $mctxt $x $y
  }

  proc deleteVar {} {
    undoFeature save
    sc_var delete
    updateBoard -pgn
  }

  proc firstVar {} {
    undoFeature save
    sc_var first
    updateBoard -pgn
  }

  proc mainVar {} {
    undoFeature save
    sc_var promote
    updateBoard -pgn
  }

  # Lets the user choose the game of <base> to merge the current variation into.
  # The copy of the variation outlives the current game, which OK can replace.
  proc mergeVarIn {base} {
    if {[catch {sc_var copy} err]} {
      tk_messageBox -title "scidCommunity" -type ok -icon info -message $err
      return
    }
    set from "[sc_game info white] - [sc_game info black] ([sc_game info date])"
    mergeInWindow $base {sc_var paste} vars $::tr(MergeVariation) \
      "$::tr(MergeVariation): [varStart_]  \[$from\]" \
      [expr {$base == [sc_base current] ? [sc_game number] : ""}]
  }

  # The first moves of the current variation, with their numbers.
  proc varStart_ {} {
    sc_game push copy
    while {![sc_pos isAt vstart]} { sc_move back }
    set res ""
    for {set i 0} {$i < 6 && ![sc_pos isAt vend]} {incr i} {
      if {[sc_pos side] eq "white"} {
        append res "[sc_pos moveNumber]."
      } elseif {$i == 0} {
        append res "[sc_pos moveNumber]..."
      }
      append res "[sc_game info nextMove] "
      sc_move forward
    }
    if {![sc_pos isAt vend]} { append res "..." }
    sc_game pop
    return [string trimright $res]
  }
  ################################################################################
  # ::pgn::ShowBoard:
  #    Produces a popup window showing the board position in the
  #    game at the current mouse location in the PGN window.
  #
  ################################################################################
  proc ShowBoard {win moveTag xc yc} {
    # Not sc_pos pgnOffset, which cannot tell the start of a variation
    set savedLoc [sc_move pgn]
    sc_move pgn [string range $moveTag 2 end]
    set bd [sc_pos board]
    if {[::board::isFlipped .main.board]} {set bd [string reverse [lindex $bd 0]]}
    sc_move pgn $savedLoc

    ::board::popup .pgnPopup $bd $xc $yc
  }

  ################################################################################
  # ::pgn::HideBoard
  #
  #    Hides the window produced by ::pgn::ShowBoard.
  #
  ################################################################################
  proc HideBoard {} {
    destroy .pgnPopup
  }

  ################################################################################
  # # ::pgn::ResetColors
  #
  #    Reconfigures the pgn Colors, after a color is changed by the user
  #
  ################################################################################
  proc ResetColors {} {
    global pgnColor
    # The comment editor paints unspanned text in the same colour, so it follows
    # a change made here as well as one made in its own Format menu. The other
    # two views of a comment, the Game Info panel and the Info Bar under the
    # board, follow it too.
    catch { ::windows::commenteditor::applyDefaultColor_ }
    catch { ::htext::setCommentColor }
    catch { updateGameInfo }
    catch { updateStatusBar }
    if {![winfo exists .pgnWin]} { return }
    set w .pgnWin.text
    set bg $pgnColor(Current)
    set fg [$w cget -foreground]
    if {$fg eq ""} { set fg black }
    if {[::htext::isDarkColor $w $bg]} { set fg white }
    $w tag configure Current -background $bg -foreground $fg
    ::htext::init $w $::pgn::showColor
    ::htext::updateRate $w 0
    ::pgn::Refresh 1
  }

  # The title of the PGN window and its text, as ::pgn::Refresh last showed them.
  # Empty when the game or its header data has changed (::notify::PosChanged).
  variable shown {}

  proc title_ {} { return [format $::tr(PgnWindowTitle) [sc_game number]] }

  proc colorText_ {} {
    # Always use the color format: its <m_N>/<c_N> tags are what give the PGN
    # window click-to-navigate and current-move highlighting. ::pgn::showColor
    # only controls whether the text is painted in the user's chosen colours.
    # The width is without limit: the breaks of a very long game would all move
    # with a change of one comment, and each shows as one space more.
    return [sc_game pgn -width 0 -symbols $::pgn::symbolicNags \
        -indentVar $::pgn::indentVars -indentCom $::pgn::indentComments \
        -space $::pgn::moveNumberSpaces -format color -column $::pgn::columnFormat \
        -short $::pgn::shortHeader -markCodes $::pgn::stripMarks -unicode $::pgn::figurine \
        -showDiagram $::pgn::showDiagram]
  }

  # The number of characters that two strings have in common at the start, or
  # at the end if $atEnd.
  proc common_ {a b atEnd} {
    set lo 0
    set hi [expr {min([string length $a], [string length $b])}]
    while {$lo < $hi} {
      set mid [expr {($lo + $hi + 1) / 2}]
      if {$atEnd} {
        set same [string equal [string range $a end-[expr {$mid - 1}] end-$lo] \
            [string range $b end-[expr {$mid - 1}] end-$lo]]
      } else {
        set same [string equal [string range $a $lo $mid-1] [string range $b $lo $mid-1]]
      }
      if {$same} { set lo $mid } else { set hi [expr {$mid - 1}] }
    }
    return $lo
  }

  # Shows a change of comments or symbols by replacing only the text between
  # the moves around it: showing a long analysis again takes from a quarter of a
  # second to seconds, in which no key is answered. Returns 0, with the window
  # untouched, if anything else has changed: ::pgn::Refresh 1 is needed then.
  proc updateComments {} {
    variable shown
    if {![winfo exists .pgnWin]} { return 1 }
    lassign $shown title old
    if {$title ne [title_]} { return 0 }
    set new [colorText_]
    if {$new eq $old} { return 1 }

    # From the end of the last move before the first difference...
    set same [common_ $old $new 0]
    set from [string last "</m>" $old [expr {$same - 1}]]
    if {$same == 0 || $from < 0} { return 0 }
    set move [string range $old [string last "<m_" $old $from]+1 $from]
    set move [lindex [split $move >] 0]
    incr from 4
    # ...to the first move after the last one, or to the end of the game
    set grown [expr {[string length $new] - [string length $old]}]
    set tail [expr {min([common_ $old $new 1],
        [string length $old] - $from, [string length $new] - $from)}]
    set to [string first "<m_" $old [expr {[string length $old] - $tail}]]
    set toMove ""
    if {$to < 0} {
      set to [string length $old]
    } else {
      set toMove [string range $old $to+1 [string first ">" $old $to]-1]
    }
    set oldPart [string range $old $from $to-1]
    set newPart [string range $new $from [expr {$to + $grown - 1}]]
    if {[regexp -all -inline {<m_\d+>|<board>} $oldPart] ne
        [regexp -all -inline {<m_\d+>|<board>} $newPart] ||
        [string first "<board>" $newPart] >= 0} { return 0 }

    set w .pgnWin.text
    set fromIndex [lindex [$w tag nextrange $move 1.0] 1]
    set toIndex "end - 1c"
    if {$toMove ne ""} { set toIndex [lindex [$w tag nextrange $toMove 1.0] 0] }
    if {$fromIndex eq "" || $toIndex eq ""} { return 0 }
    ::htext::replace $w $fromIndex $toIndex $newPart
    set shown [list $title $new]
    return 1
  }

  ################################################################################
  # ::pgn::Refresh
  #
  #    Updates the PGN window. If $pgnNeedsUpdate == 0, then the
  #    window text is not regenerated; only the current and next move
  #    tags will be updated.
  ################################################################################
  proc Refresh { {pgnNeedsUpdate 0} } {
    if {![winfo exists .pgnWin]} { return }

    if {$pgnNeedsUpdate} {
      busyCursor .
      set ::pgn::shown [list [::pgn::title_] [::pgn::colorText_]]
      lassign $::pgn::shown windowTitle pgnStr
      ::setTitle .pgnWin "$windowTitle"
      .pgnWin.text configure -state normal
      .pgnWin.text delete 1.0 end

      ::htext::display .pgnWin.text $pgnStr "" 1 $::pgn::showDiagram

      if {$::pgn::showPhoto} {
        updatePlayerPhotos
        if {[image width photoW] != 0} {
          .pgnWin.text image create 1.0 -image photoW -padx 10 -pady 10
        }
        if {[image width photoB] != 0} {
          .pgnWin.text image create 1.end -image photoB -padx 10 -pady 10
        }
      }

      .pgnWin.text configure -state disabled
      unbusyCursor .
    }
    ::pgn::update_current_move
    
    # Hook for Lichess tournament live monitoring
    if {[catch {::lichess_tournament::onGameOpened} err]} {
      # Tournament monitor not available or error; log and silently continue
      puts "DEBUG: Error in Lichess tournament hook: $err"
    }
  }

  # 1 while the left button is down in the PGN text
  variable clicking 0

  # Puts the current move in the middle of the window, if the user wants it
  # there: after a jump the moves and comments that follow it would otherwise
  # fall off the foot. The text is painted when idle, so the two scrolls show as
  # one, and as none while the move stays on the same line.
  proc centerCurrentMove {} {
    set w .pgnWin.text
    if {!$::pgn::keepMoveCentred || ![winfo exists $w]} { return }
    set move [lindex [$w tag ranges Current] 0]
    if {$move eq ""} { return }
    $w see $move
    set line [$w dlineinfo $move]
    if {[llength $line] == 5} {
      $w yview scroll \
          [expr {[lindex $line 1] + [lindex $line 3] / 2 - [winfo height $w] / 2}] pixels
    }
  }

  proc update_current_move {} {
    if {[winfo exists .pgnWin]} {
      set offset [sc_pos pgnOffset]
      .pgnWin.text tag remove Current 1.0 end
      set moveRange [.pgnWin.text tag nextrange "m_$offset" 1.0]
      if {[llength $moveRange] == 2} {
        .pgnWin.text tag add Current [lindex $moveRange 0] [lindex $moveRange 1]
        if {!$::pgn::keepMoveCentred} {
          .pgnWin.text see [lindex $moveRange 1]
        } elseif {$::pgn::clicking} {
          # Scrolling now would put another move under the pointer, and the
          # second press of a double click would open that move's comment. Wait
          # until Tk no longer takes a press for the second one.
          after cancel ::pgn::centerCurrentMove
          after 500 ::pgn::centerCurrentMove
        } else {
          ::pgn::centerCurrentMove
        }
      } else {
        .pgnWin.text yview moveto 0
      }
    }
  }
}

# Export current game PGN to chess.com analysis in the default browser.
proc ::pgn::openInChessCom {} {
  # Build PGN similar to clipboard export, then URL-encode and open.
  if {[catch {package require http}]} {
    tk_messageBox -icon warning -type ok -title "scidCommunity" -message "Tcl http package is unavailable; cannot upload PGN." -parent .
    return
  }

  # Generate PGN text for the upload only. Strip comments and annotations
  # (NAGs and the embedded mark/arrow codes, which Game Review writes as
  # coloured comments): chess.com passes the game through the analysis URL,
  # so a review's per-move commentary makes the query string too long and the
  # server answers "421 Misdirected Request". Only the uploaded copy is
  # affected; the stored game is unchanged.
  set pgnStr [sc_game pgn -width 75 -comments 0 \
      -indentComments $::pgn::indentComments \
      -indentVariations $::pgn::indentVars -space $::pgn::moveNumberSpaces]

  # Flatten newlines for URL use
  set pgnStr [string map {"\r" " " "\n" " "} $pgnStr]
  set pgnStr [string trim $pgnStr]

  # URL-encode using http::formatQuery then strip the leading "pgn="
  set qs [::http::formatQuery pgn $pgnStr]
  set encoded ""
  if {[regexp {^pgn=(.*)$} $qs -> encodedVal]} {
    set encoded $encodedVal
  } else {
    set encoded $qs
  }

  set url "https://www.chess.com/analysis?tab=analysis&pgn=$encoded"
  openURL $url
}

# Import current game PGN to Lichess and open the returned game URL.
proc ::pgn::openInLichess {} {
  if {[catch {package require http}]} {
    tk_messageBox -icon warning -type ok -title "scidCommunity" -message "Tcl http package is unavailable; cannot upload PGN to Lichess." -parent .
    return
  }

    # Generate PGN text for the upload only. Strip comments and annotations
    # (NAGs, arrows/square marks) to keep the upload small; the stored game is
    # not modified.
    set pgnStr [sc_game pgn -width 75 -comments 0 \
      -indentComments $::pgn::indentComments \
      -indentVariations $::pgn::indentVars -space $::pgn::moveNumberSpaces]

    # URL-encode form body
    set query [::http::formatQuery pgn [string trim $pgnStr]]

    # Extract the encoded PGN for the analysis-board URL.
    set encoded ""
    if {[regexp {^pgn=(.*)$} $query -> encodedVal]} { set encoded $encodedVal }
    set analysisUrl "https://lichess.org/analysis/pgn/$encoded"

    # Short games: open the analysis board directly. Unlike /api/import, it
    # preserves variations (Lichess's import endpoint stores only the main
    # line). Lichess rejects analysis URLs longer than ~2 KB with "Sorry, the
    # request could not be processed", so longer games use the import endpoint.
    if {$encoded ne "" && [string length $analysisUrl] <= 2000} {
        openURL $analysisUrl
        return
    }

  set url "https://lichess.org/api/import"
  set result ""
  set err ""
  set ok 0

  # Ask for JSON explicitly: without this header Lichess answers the import
  # with a 303 redirect and an empty body, so no game URL can be extracted.
  # Try curl first
  if {![catch {exec curl -s -X POST -H "Accept: application/json" \
        -H "Content-Type: application/x-www-form-urlencoded" \
        --data-binary $query $url} result]} {
    set ok 1
  } else {
    set err $result
    # Fallback to Tcl http
    set token ""
    if {![catch {set token [::http::geturl $url -method POST \
          -headers [list Accept application/json] \
          -type "application/x-www-form-urlencoded" -query $query -timeout 10000]} httpErr]} {
        set result [::http::data $token]
        ::http::cleanup $token
        set ok 1
    } else {
        set err $httpErr
    }
  }

  if {!$ok} {
    tk_messageBox -icon warning -type ok -title "scidCommunity" -message "Failed to upload PGN to Lichess: $err" -parent .
    return
  }

  # Lichess reports import problems as {"error":"..."} (e.g. rate limiting).
  # Show that instead of falling back to a potentially too-long analysis URL.
  if {[regexp {"error"\s*:\s*"([^"]+)"} $result -> apiError]} {
    tk_messageBox -icon warning -type ok -title "scidCommunity" \
        -message "Lichess could not import this game: $apiError" -parent .
    return
  }

  # Extract returned game URL
  set gameUrl ""
  if {[regexp {"url":"([^\"]+)"} $result -> gameUrl]} {
    # ok
  } elseif {[regexp {"id":"([^\"]+)"} $result -> gameId]} {
    set gameUrl "https://lichess.org/$gameId"
  }

  if {$gameUrl eq ""} {
    # Last resort: the analysis board, if its URL is short enough.
    if {$encoded ne "" && [string length $analysisUrl] <= 2000} {
      openURL $analysisUrl
      return
    }
    tk_messageBox -icon warning -type ok -title "scidCommunity" -message "Upload succeeded but no URL returned by Lichess. Response: $result" -parent .
    return
  }

  openURL $gameUrl
}

# Open current position in ChessDB.cn in the default browser.
proc ::pgn::openInChessDB {} {
  # Get the current FEN position
  set fen [sc_pos fen]
  
  # Replace spaces with underscores for the URL
  set fenEncoded [string map {" " "_"} $fen]
  
  # Build the ChessDB.cn URL
  set url "https://www.chessdb.cn/queryc_en/?$fenEncoded"
  
  openURL $url
}

proc ::pgn::getRepetitionCount {} {
  set currentFen [lrange [split [sc_pos fen]] 0 3]
  # Not sc_pos pgnOffset, which cannot tell the start of a variation
  set savedLoc [sc_move pgn]
  
  set count 1
  # Traverse back to the start of the current line, then back to the absolute start of the game
  while {1} {
    if {[sc_pos isAt vstart]} {
      if {[sc_var level] == 0} { break }
      sc_var exit
    } else {
      if {[sc_pos isAt start]} { break }
      sc_move back
    }
    set fen [lrange [split [sc_pos fen]] 0 3]
    if {$fen == $currentFen} {
      incr count
    }
  }
  
  # Restore position. sc_move pgn replays the flattened PGN from the start, so
  # the round trip is exact for a variation too.
  sc_move pgn $savedLoc
  return $count
}

# The node a repetition count belongs to. The start of a variation shares its
# pgnOffset with the move before it, but also the position and so the count. The
# FEN catches a position whose earlier moves have been edited.
proc ::pgn::positionKey {} {
  if {[llength [info commands sc_pos]] == 0} { return "" }
  return [list [sc_base current] [sc_game number] [sc_pos pgnOffset] \
      [lrange [split [sc_pos fen]] 0 3]]
}

# getRepetitionCount walks the game from the start. The status bar asks for it
# on every refresh, so keep the last answer while the node is unchanged;
# navigation moves to a new key and forces the walk again.
proc ::pgn::currentRepetitionCount {} {
  set key [::pgn::positionKey]
  if {$key ne "" && [info exists ::pgn::repCountKey] &&
      $::pgn::repCountKey eq $key} {
    return $::pgn::repCount
  }
  set count [::pgn::getRepetitionCount]
  if {$key ne ""} {
    set ::pgn::repCount $count
    set ::pgn::repCountKey $key
  }
  return $count
}

proc ::pgn::resetRepetitionCache {} {
  unset -nocomplain ::pgn::repCount ::pgn::repCountKey
}

# The message shown for a repetition. The threefold text is the one the old
# message box used, so the wording does not change with the presentation.
proc ::pgn::repetitionMessage {count} {
  if {$count >= 3} { return [tr RepetitionThreefold] }
  return [tr RepetitionTwice]
}

# The window the notice should sit over. A mapped notation window can still be
# behind the board, so follow the pointer (that is where the click or move was)
# and then the keyboard focus.
proc ::pgn::noticeParent {} {
  if {![winfo exists .pgnWin] || ![winfo ismapped .pgnWin]} { return . }
  set under [winfo containing [winfo pointerx .] [winfo pointery .]]
  if {$under ne ""} {
    set top [winfo toplevel $under]
    if {$top eq ".pgnWin"} { return .pgnWin }
    if {$top eq "."} { return . }
  }
  set focused [focus]
  if {$focused ne "" && [winfo exists $focused] &&
      [winfo toplevel $focused] eq ".pgnWin"} {
    return .pgnWin
  }
  return .
}

# Show a repetition alert without stopping the reader. The notice is placed
# inside the notation or main window, so the window manager never positions it
# and it cannot steal focus; it disappears after four seconds, and a click on it
# dismisses it sooner. A second notice replaces the first.
proc ::pgn::showRepetitionNotice {msg} {
  ::pgn::hideRepetitionNotice

  set w [::pgn::placeNotice [::pgn::noticeParent] repetitionNotice $msg ::pgn::hideRepetitionNotice]
  set ::pgn::repNoticeWidget $w
  set ::pgn::repNoticeKey [::pgn::positionKey]
  set ::pgn::repNoticeAfter [after 4000 ::pgn::hideRepetitionNotice]
}

# Put the notice <name> at the bottom of the window <parent> and return it.
# A click on it runs <hide>.
proc ::pgn::placeNotice {parent name msg hide} {
  set w [string trimright $parent .].$name
  ttk::frame $w -padding {14 9} -relief solid -borderwidth 1
  ttk::label $w.msg -text $msg \
      -wraplength [expr {max(180, [winfo width $parent] - 80)}]
  pack $w.msg -side top -anchor w
  place $w -relx 0.5 -rely 1.0 -anchor s -y -40
  raise $w
  # The label covers the frame, so both need the dismiss binding.
  foreach widget [list $w $w.msg] {
    bind $widget <Button-1> $hide
    $widget configure -cursor hand2
  }
  return $w
}

# Say <msg> for <ms> milliseconds in the window, docked or not, that has the
# focus.
proc ::pgn::showNotice {msg {ms 2000}} {
  after cancel $::pgn::noticeHide
  eval $::pgn::noticeHide
  set focused [focus]
  if {$focused eq ""} { set focused [focus -lastfor .] }
  set parent [regexp -inline {^\.[^.]*} $focused]
  set ::pgn::noticeHide [list destroy [string trimright $parent .].notice]
  set w [::pgn::placeNotice $parent notice $msg $::pgn::noticeHide]
  # The colours of a selected row, to be seen
  $w configure -padding 0
  $w.msg configure -padding {14 9} \
      -background [ttk::style lookup Treeview -background selected] \
      -foreground [ttk::style lookup Treeview -foreground selected]
  after $ms $::pgn::noticeHide
}
set ::pgn::noticeHide ""

proc ::pgn::hideRepetitionNotice {} {
  if {[info exists ::pgn::repNoticeAfter]} {
    after cancel $::pgn::repNoticeAfter
    unset ::pgn::repNoticeAfter
  }
  if {[info exists ::pgn::repNoticeKey]} {
    unset ::pgn::repNoticeKey
  }
  if {[info exists ::pgn::repNoticeWidget]} {
    catch { destroy $::pgn::repNoticeWidget }
    unset ::pgn::repNoticeWidget
  }
}

# A notice describes the position it was shown for. If the reader has moved on
# before the timer fires, drop it rather than let it announce a position that is
# no longer on the board.
proc ::pgn::hideStaleRepetitionNotice {} {
  if {![info exists ::pgn::repNoticeWidget]} { return }
  if {![winfo exists $::pgn::repNoticeWidget] ||
      ![info exists ::pgn::repNoticeKey] ||
      $::pgn::repNoticeKey ne [::pgn::positionKey]} {
    ::pgn::hideRepetitionNotice
  }
}

proc ::pgn::CheckRepetition {} {
  if {([info exists ::finishGameMode] && $::finishGameMode) || \
      ([info exists ::finishgame::active] && $::finishgame::active)} {
    return [::pgn::currentRepetitionCount]
  }

  set count [::pgn::currentRepetitionCount]

  if {$count >= 2} {
    set msg [::pgn::repetitionMessage $count]
    if {![info exists ::pgn::repetitionAlert]} {
      set ::pgn::repetitionAlert banner
    }
    switch -- $::pgn::repetitionAlert {
      off { }
      dialog {
        tk_messageBox -message $msg -title "Repetition Detection" -icon info -parent .
      }
      default {
        ::pgn::showRepetitionNotice $msg
      }
    }
  }
  return $count
}
