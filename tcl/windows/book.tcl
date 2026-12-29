###
### book.tcl: part of Scid.
### Copyright (C) 2007  Pascal Georges
###
######################################################################
### Book window

namespace eval book {
  set isOpen 0
  set isReadonly 0
  set bookList ""
  set bookPath ""
  set currentBook1 "" ; # book in form abc.bin
  set currentBook2 ""
  set currentBook3 ""
  set currentTuningBook ""
  set bookMoves ""
  set cancelBookExport 0
  set exportCount 0
  set exportMax 3000
  set hashList ""
  set bookSlot1 0
  set bookSlot2 3
  set bookSlot3 4
  set bookTuningSlot 2
  # .obr panel sort column (games, score, wdb, elo or perf) chosen by clicking the header
  set obrSortKey games
  set obrSortDesc 1

  ### Book slots must be unique to avoid conflicts. Other book slots in use are:
  #   bookTuningSlot   2 (this file, sergame.tcl, batch_annotate.tcl)
  #   bookSlot1..3     0, 3, 4 (this file)
  #   BOOK_SLOT        6 (tools/opening_builder.tcl)

  ################################################################################
  # open a book, closing any previously opened one (called by annotation analysis)
  # arg name : gm2600.bin for example
  ################################################################################
  proc scBookOpen { name slot } {
    if {$name == ""} { return }

    if {$slot == $::book::bookSlot1} {
      if {$::book::currentBook1 != ""} {
        sc_book close $::book::bookSlot1
      }
      set ::book::currentBook1 $name
    } elseif {$slot == $::book::bookSlot2} {
      if {$::book::currentBook2 != ""} {
        sc_book close $::book::bookSlot2
      }
      set ::book::currentBook2 $name
    } elseif {$slot == $::book::bookSlot3} {
      if {$::book::currentBook3 != ""} {
        sc_book close $::book::bookSlot3
      }
      set ::book::currentBook3 $name
    } elseif {$slot == $::book::bookTuningSlot} {
      if {$::book::currentTuningBook != ""} {
        sc_book close $::book::bookTuningSlot
      }
      set ::book::currentTuningBook $name
    }

    set bn [ file join $::scidBooksDir $name ]
    set ::book::isReadonly [sc_book load $bn $slot]
  }

  ################################################################################
  # Return a move in book for position fen. If there is no move in book, returns ""
  # Is used by engines, not book windows
  ################################################################################
  proc getMove { book fen slot} {
    set tprob 0
    ::book::scBookOpen $book $slot
    lassign [sc_book moves $slot] bookmoves
    if {[llength $bookmoves] == 0} {
      return ""
    }
    set r [expr {(int (rand() * 100))} ]
    for {set i 0} {$i<[llength $bookmoves]} {incr i 2} {
      set m [lindex $bookmoves $i]
      set prob [string range [lindex $bookmoves [expr $i + 1] ] 0 end-1 ]
      incr tprob $prob
      if { $tprob >= $r } {
        break
      }
    }
    sc_book close $slot
    return $m
  }

  ################################################################################
  #  Show moves leading to book positions
  ################################################################################
  proc togglePositionsDisplay {} {
    set w .bookWin
    if {![winfo exists $w]} { return }
    if { $::book::oppMovesVisible } {
      for {set b 1} {$b <= $::book::bookCount} {incr b} {
        pack $w.$b.opptext -fill both
      }
    } else {
      for {set b 1} {$b <= 3} {incr b} {
        catch {pack forget $w.$b.opptext}
      }
    }
  }

  ################################################################################
  #  Show/hide the side panel with the settings (the gear in the window's tab)
  ################################################################################
  proc toggleSettings {} {
    set w .bookWin
    if {![winfo exists $w]} { return }
    if {[winfo manager $w.side] eq ""} {
      pack $w.side -side left -fill y -before $w.1
    } else {
      pack forget $w.side
      # a hidden book chooser must not keep the keyboard
      focus $w
    }
    ::book::fitWidth
  }

  # An undocked Book window cannot be widened by hand (see open), and once it
  # has been given a geometry it no longer follows its content: give it the
  # width the content asks for, and keep its height.
  proc fitWidth {} {
    lassign [::win::isDocked .bookWin] docked_nb top
    # a window not yet on screen gets its size from ::win::restoreWinGeometry
    if {$docked_nb ne "" || ![winfo ismapped $top]} { return }
    lassign [::win::contentSize $top] width
    wm geometry $top ${width}x[winfo height $top]
  }

  ################################################################################
  #  Open a window to select book and display book moves
  ################################################################################
  proc open {} {
    global ::book::bookList ::book::bookPath ::book::isOpen

    set w .bookWin

    if {[winfo exists $w]} {
      raiseWin $w
      return
    }

    set ::book::isOpen 1

    ::createToplevel $w
    ::setTitle $w $::tr(Book)
    wm resizable $w 0 1
    setWinLocation $w

    bind $w <F1> {helpWindow Book}

    # load book names
    set ::book::bookPath $::scidBooksDir
    set ::book::bookList [ lsort -dictionary [ glob -nocomplain -directory $::book::bookPath *.bin *.obr ] ]

    # No book found
    if { [llength $::book::bookList] == 0 } {
      tk_messageBox -title "scidCommunity" -type ok -icon error -message "No books found. Check books directory"
      set ::book::isOpen 0
      ::win::closeWindow $w
      return
    }

    set tmp {}
    foreach file  $::book::bookList {
      lappend tmp [ file tail $file ]
    }

    # The side panel (see toggleSettings) scrolls when the window is short.
    ttk::frame $w.side
    set panel [scrollPanel $w.main $w.mainsb vertical]

    ttk::combobox $w.main.combo1 -width 12 -values $tmp -state readonly
    ttk::combobox $w.main.combo2 -width 12 -values $tmp -state readonly
    ttk::combobox $w.main.combo3 -width 12 -values $tmp -state readonly

    # preselect last-used books (falling back to the first entry)
    foreach {combo last} [list $w.main.combo1 $::book::lastBook1 \
                              $w.main.combo2 $::book::lastBook2 \
                              $w.main.combo3 $::book::lastBook3] {
      set idx 0
      set i 0
      foreach f $tmp {
        if {$f == $last} { set idx $i }
        incr i
      }
      catch { $combo current $idx }
    }

    pack $w.main -in $w.side -side top -fill both -expand 1

    pack $w.main.combo1 -in $panel -side top -pady 5 -fill x
    pack $w.main.combo2 -in $panel -side top -pady 5 -fill x
    pack $w.main.combo3 -in $panel -side top -pady 5 -fill x

    # number of books selector
    ttk::frame $w.main.countf
    ttk::label $w.main.countf.l -text $::tr(BookCount)
    ttk::spinbox $w.main.countf.sp -width 2 -from 1 -to 3 -increment 1 \
        -textvariable ::book::bookCount -command ::book::setBookCount
    pack $w.main.countf.l -side left
    pack $w.main.countf.sp -side right
    pack $w.main.countf -in $panel -side top -pady 5 -fill x

    ttk::checkbutton $w.main.alpha -text $::tr(Alphabetical) -variable ::book::sortAlpha -command ::book::refresh
    ttk::checkbutton $w.main.showother -text $::tr(OtherBookMoves) -variable ::book::oppMovesVisible -command ::book::togglePositionsDisplay
    ::utils::tooltip::Set $w.main.showother $::tr(OtherBookMovesTooltip)

    pack $w.main.alpha -in $panel -side top -anchor w -pady 2
    pack $w.main.showother -in $panel -side top -anchor w -pady 2

    ttk::button $w.main.close -text $::tr(Close) -command "::win::closeWindow $w"
    ttk::button $w.main.help -text $::tr(Help) -command {helpWindow Book}

    pack $w.main.close -in $panel -side bottom -pady 3 -fill x
    pack $w.main.help -in $panel -side bottom -pady 3 -fill x

    # book display panels
    ttk::frame $w.1
    ttk::frame $w.2
    ttk::frame $w.3

    foreach b {1 2 3} {
      ttk::label $w.$b.label -font font_Fixed -anchor w
      text $w.$b.booktext -wrap none -state disabled -width 10 -cursor top_left_arrow -font font_Fixed -highlightthickness 0
      text $w.$b.opptext -wrap none -state disabled -height 6 -width 10 -cursor top_left_arrow -font font_Fixed -highlightthickness 0
      ::applyThemeStyle Treeview $w.$b.booktext
      ::applyThemeStyle Treeview $w.$b.opptext
      $w.$b.booktext tag configure nextmove -background $::highcolor
      # OpenBook Rich (.obr): red = moves the book author marks as "avoid",
      # header line, and a details line for the hovered move
      $w.$b.booktext tag configure obrRed -foreground red3
      $w.$b.booktext tag configure obrGreen -foreground green4
      $w.$b.booktext tag configure obrBlue -foreground blue3
      $w.$b.booktext tag configure obrHeader -foreground grey40
      foreach key {games freq score wdb elo perf} {
        $w.$b.booktext tag bind obrSort$key <ButtonPress-1> [list ::book::obrSortBy $key]
      }
      # no text selection: a quick second click on a sort header is a
      # double-click, and Text would paint the redrawn text in the select colour
      foreach ev {<B1-Motion> <Double-1> <Triple-1> <Shift-1>} {
        bind $w.$b.booktext $ev break
      }
      ttk::label $w.$b.info -font font_Small -anchor w -justify left
      pack $w.$b.label -side top -fill x
      pack $w.$b.booktext -expand yes -fill both
    }

    ::win::setGearCommand $w ::book::toggleSettings

    bind $w.main.combo1 <<ComboboxSelected>> ::book::bookSelect
    bind $w.main.combo2 <<ComboboxSelected>> ::book::bookSelect
    bind $w.main.combo3 <<ComboboxSelected>> ::book::bookSelect
    # toplevel bindings also fire for every child: the W/D/B bar canvases are
    # destroyed on each redraw and must not close the books
    bind $w <Destroy> "if {{%W} eq {$w}} ::book::closeMainBook"
    bind $w <Escape> "::win::closeWindow $w"
    bind $w <Left> { excludeTextWidget %W; ::move::Back }
    bind $w <Right> { excludeTextWidget %W; ::move::Forward }

    ::book::setBookCount 1
  }

  ################################################################################
  #  Show/hide book panels according to the number of books requested
  #
  #  defer 1 leaves opening the books and drawing their moves to ::book::finishOpen,
  #  which runs once the window is on screen: reading the book files and building
  #  the move rows is most of what an open costs, and the window must not stay
  #  off screen while it runs.
  ################################################################################
  proc setBookCount {{defer 0}} {
    set w .bookWin
    if {![winfo exists $w]} { return }

    set c $::book::bookCount
    if {$c < 1} { set c 1 ; set ::book::bookCount 1 }
    if {$c > 3} { set c 3 ; set ::book::bookCount 3 }

    catch {pack forget $w.1 $w.2 $w.3}

    pack $w.1 -side left -fill both -expand yes
    if {$c >= 2} { pack $w.2 -side left -fill both -expand yes }
    if {$c >= 3} { pack $w.3 -side left -fill both -expand yes }

    $w.main.combo2 configure -state [expr {$c >= 2 ? "readonly" : "disabled"}]
    $w.main.combo3 configure -state [expr {$c >= 3 ? "readonly" : "disabled"}]

    # close books that are no longer shown
    if {$c < 3 && $::book::currentBook3 != ""} {
      catch {sc_book close $::book::bookSlot3}
      set ::book::currentBook3 ""
    }
    if {$c < 2 && $::book::currentBook2 != ""} {
      catch {sc_book close $::book::bookSlot2}
      set ::book::currentBook2 ""
    }

    if {$defer} {
      ::win::afterShown $w ::book::finishOpen
      return
    }
    ::book::bookSelect
    ::book::fitWidth
  }

  # Fills a Book window that has just opened: opens its books, draws their moves
  # for the current position and fits an undocked window to them. Scheduled by
  # ::book::setBookCount when the window opens; a window closed before it ran is
  # left alone.
  proc finishOpen {} {
    set w .bookWin
    if {![winfo exists $w]} { return }
    ::book::bookSelect
    ::book::fitWidth
  }

  ################################################################################
  #
  ################################################################################
  proc closeMainBook {} {
    set ::book::isOpen 0
    if { $::book::currentBook1 == "" && $::book::currentBook2 == "" && $::book::currentBook3 == "" } { return }
    catch {focus .}
    if {$::book::currentBook1 != ""} {
      sc_book close $::book::bookSlot1
      set ::book::currentBook1 ""
    }
    if {$::book::currentBook2 != ""} {
      sc_book close $::book::bookSlot2
      set ::book::currentBook2 ""
    }
    if {$::book::currentBook3 != ""} {
      sc_book close $::book::bookSlot3
      set ::book::currentBook3 ""
    }
    set ::book::isOpen 0
  }

  ################################################################################
  #   updates book display when board changes
  ################################################################################
  proc refresh {} {
    set w .bookWin
    if {![winfo exists $w]} { return }

    set engine_names [list "Unknown-Engine" "Stockfish 12" "Komodo Dragon" "Houdini 6" \
                           "Komodo 14" "Lc0" "CCRL elo 3200+ engines" "Strong Engine" \
                           "TCEC Engine" "CCC Engine" "Stockfish 13"]

    set nextmove {}
    catch {set nextmove [sc_game info nextMoveNT]}
    set count $::book::bookCount

    # gather entries per visible book: {move count score depth name_idx}
    for {set b 1} {$b <= $count} {incr b} {
      set slot [set ::book::bookSlot$b]
      set isObr($b) [string match -nocase *.obr [set ::book::currentBook$b]]
      if {$isObr($b)} {
        # rows: {san "obr" games details}, sortable like Polyglot rows
        set tmplist {}
        if {![catch {sc_book obrmoves $slot} data] && [llength $data] == 3} {
          foreach m [lindex $data 2] {
            lappend tmplist [list [lindex $m 0] obr [lindex $m 5] $m]
          }
        }
        if {$::book::sortAlpha} {
          set tmplist [lsort -dictionary -index 0 $tmplist]
        } elseif {$::book::obrSortKey eq "wdb"} {
          # high-to-low: best White win % first; reversed: best Black win % first
          set col [expr {$::book::obrSortDesc ? 6 : 8}]
          set keyed [lmap r $tmplist {
            lassign [lindex $r 3] - - - - - - ww dd bw
            set tot [expr {$ww + $dd + $bw}]
            list [expr {$tot > 0 ? double([lindex $r 3 $col]) / $tot : -1}] $r
          }]
          set tmplist [lmap k [lsort -real -decreasing -index 0 $keyed] {lindex $k 1}]
        } else {
          # sort column's position in the details list (row index 3)
          set idx [list 3 [dict get {games 5 score 4 elo 9 perf 10} $::book::obrSortKey]]
          set dir [expr {$::book::obrSortDesc ? "-decreasing" : "-increasing"}]
          set tmplist [lsort -real -index $idx $dir $tmplist]
        }
        set entries($b) $tmplist
        continue
      }
      if {[catch {lassign [sc_book moves $slot] bookMoves engine_eval}]} {
        set bookMoves {}
        set engine_eval {}
      }
      set tmplist {}
      foreach {move cnt} $bookMoves {ev} $engine_eval {
        if {$move == ""} { continue }
        lappend tmplist [linsert $ev 0 $move $cnt]
      }
      if {$::book::sortAlpha} {
        set tmplist [lsort -dictionary -index 0 $tmplist]
      } else {
        set tmplist [lsort -integer -index 2 -decreasing $tmplist]
      }
      set entries($b) $tmplist
    }

    # optionally align moves across books so identical moves line up
    if {$::book::sortAlpha && $count > 1} {
      set union {}
      for {set b 1} {$b <= $count} {incr b} {
        foreach e $entries($b) { lappend union [lindex $e 0] }
      }
      set union [lsort -dictionary -unique $union]
      for {set b 1} {$b <= $count} {incr b} {
        array set map {}
        foreach e $entries($b) { set map([lindex $e 0]) $e }
        set aligned {}
        foreach m $union {
          if {[info exists map($m)]} {
            lappend aligned $map($m)
          } else {
            lappend aligned {}
          }
        }
        set rows($b) $aligned
        unset map
      }
    } else {
      for {set b 1} {$b <= $count} {incr b} {
        set rows($b) $entries($b)
      }
    }

    # render visible books
    for {set b 1} {$b <= $count} {incr b} {
      set slot [set ::book::bookSlot$b]
      if {$isObr($b)} {
        renderObrBook $b $rows($b) $nextmove $slot
      } else {
        renderBook $b $rows($b) $nextmove $engine_names $slot
      }
    }

    ::book::togglePositionsDisplay
  }

  ################################################################################
  #   render one book panel
  ################################################################################
  proc renderBook { b rows nextmove engine_names slot } {
    set w .bookWin
    set txt $w.$b.booktext
    set opp $w.$b.opptext
    catch {pack forget $w.$b.info}
    $txt configure -width 10
    $w.$b.label configure -text [file rootname [set ::book::currentBook$b]]

    foreach t [$txt tag names] {
      if { [string match "bookMove*" $t] || [string match "mv*" $t] } {
        $txt tag delete $t
      }
    }

    $txt configure -state normal
    $txt delete 1.0 end

    set line 0
    foreach row $rows {
      incr line
      if {[llength $row] == 0} {
        $txt insert end "\n"
        continue
      }
      lassign $row move count score depth name
      set text [format "%-7s %4s" [::trans $move] $count]
      if {$depth > 0} {
        set sc [format "%+.2f" [expr {$score / 100.0}]]
        append text [format " %+7s/%d %s" $sc $depth [lindex $engine_names $name]]
      }
      if {$move == $nextmove} {
        $txt insert end "$text\n" nextmove
      } else {
        $txt insert end "$text\n"
      }
      $txt tag add bookMove$line $line.0 $line.end
      $txt tag add mv$move $line.0 $line.end
      $txt tag bind bookMove$line <ButtonPress-1> "::book::makeBookMove $move"
      $txt tag bind bookMove$line <Any-Enter> "::book::hoverMove $move enter"
      $txt tag bind bookMove$line <Any-Leave> "::book::hoverMove $move leave"
    }

    set height [expr {$line + 1}]
    if {$height < 4} { set height 4 }
    $txt configure -state disabled -height $height

    # moves leading to positions in the book
    foreach t [$opp tag names] {
      if { [string match "bookMove*" $t] } {
        $opp tag delete $t
      }
    }
    set oppBookMoves {}
    catch {set oppBookMoves [sc_book positions $slot]}
    $opp configure -state normal
    $opp delete 1.0 end
    set line 0
    foreach x $oppBookMoves {
      incr line
      $opp insert end [format "%5s\n" [::trans $x]]
      $opp tag add bookMove$line $line.0 $line.end
      $opp tag bind bookMove$line <ButtonPress-1> "::book::makeBookMove $x"
    }
    $opp configure -state disabled
  }

  ################################################################################
  #   OpenBook Rich (.obr) helpers
  ################################################################################
  proc obrNag { nag } {
    set names {"" "!" "?" "!!" "??" "!?" "?!" "□" "□"}
    if {$nag >= 0 && $nag < [llength $names]} { return [lindex $names $nag] }
    return "\$$nag"
  }

  # Move colour as shown by ChessBase: red if the book marks it "avoid" (0x40);
  # otherwise blue when the NAG contains a question mark (!? ?! ? ?? and
  # "worst"), green for every other marked move (0x80, 0xA4).
  proc obrColour { rec nag } {
    if {$rec == 64} { return red }
    if {$rec == 128 || $rec == 164} {
      if {$nag in {2 4 5 6 9}} { return blue }
      return green
    }
    if {$rec == 0} { return "-" }
    return [format 0x%02x $rec]
  }

  # Translated display name for an obrColour key ("-" and "0xNN" pass through).
  proc obrColourText { colour } {
    switch -- $colour {
      red   { return [tr ObrColourRed] }
      blue  { return [tr ObrColourBlue] }
      green { return [tr ObrColourGreen] }
    }
    return $colour
  }

  # White/Draw/Black bar, $chars characters wide, to embed in text widget $txt;
  # returns the canvas. Same look as Scid's game list statistics (SourceForge
  # Scid, ::windows::gamelist::updateStats_): white / #707070 / black segments
  # with the percentage centred inside (game counts below 100 games).
  proc obrBar { txt name chars ww dd bw } {
    set W [expr {$chars * [font measure font_Fixed 0]}]
    set H [expr {max(round(1.1 * [font metrics font_Fixed -linespace]),
                     [font metrics font_Small -linespace] + 4)}]
    set c [canvas $txt.$name -width $W -height $H -bd 0 -highlightthickness 0 \
             -background [$txt cget -background] -cursor top_left_arrow]
    set tot [expr {$ww + $dd + $bw}]
    if {$tot > 0} {
      set pw [expr {round(100.0 * $ww / $tot)}]
      set pd [expr {round(100.0 * $dd / $tot)}]
      if {$tot > 99} {
        set labels [list $pw% $pd% [expr {100 - $pw - $pd}]%]
      } else {
        set labels [list $ww $dd $bw]
      }
      set x 0
      set sum 0
      foreach n [list $ww $dd $bw] label $labels fill {white #707070 black} fg {black white white} {
        incr sum $n
        set x2 [expr {round(double($W) * $sum / $tot)}]
        if {$x2 > $x} {
          $c create rectangle $x 0 $x2 $H -fill $fill -outline ""
          # unlike Scid, skip labels wider than their segment instead of overlapping
          if {$x2 - $x >= [font measure font_Small $label] + 2} {
            $c create text [expr {($x + $x2) / 2}] [expr {$H / 2}] -text $label -fill $fg -font font_Small
          }
        }
        set x $x2
      }
    }
    $c create rectangle 0 0 [expr {$W - 1}] [expr {$H - 1}] -outline #808080
    return $c
  }

  # header click: same column flips the direction, a new one starts high-to-low
  proc obrSortBy { key } {
    # frequency is games as a share: same order, so the arrow stays on Games
    if {$key eq "freq"} { set key games }
    if {!$::book::sortAlpha && $key eq $::book::obrSortKey} {
      set ::book::obrSortDesc [expr {!$::book::obrSortDesc}]
    } else {
      set ::book::obrSortKey $key
      set ::book::obrSortDesc 1
    }
    set ::book::sortAlpha 0
    refresh
  }

  proc showObrInfo { b text } {
    set w .bookWin
    if {[winfo exists $w.$b.info]} { $w.$b.info configure -text $text }
  }

  ################################################################################
  #   render one .obr book panel
  #   rows: {san "obr" games details}; details from "sc_book obrmoves":
  #   {san nag flags hasStats score games whiteWins draws blackWins elo perf rec}
  ################################################################################
  proc renderObrBook { b rows nextmove slot } {
    set w .bookWin
    set txt $w.$b.booktext
    set opp $w.$b.opptext

    foreach t [$txt tag names] {
      if { [string match "bookMove*" $t] || [string match "mv*" $t] } {
        $txt tag delete $t
      }
    }

    $w.$b.label configure -text [file rootname [set ::book::currentBook$b]]

    # share of each move = its games / games of all listed moves (sums to 100%,
    # unlike the position total, which transpositions can make smaller);
    # the games column is as wide as the largest count or as its header plus
    # the sort arrow's padding space
    set sumGames 0
    set gw [expr {[string length [tr ObrBookGames]] + 1}]
    foreach row $rows {
      if {[llength $row] && [lindex $row 3 3]} {
        incr sumGames [lindex $row 3 5]
        set gw [expr {max($gw, [string length [lindex $row 3 5]])}]
      }
    }

    # deleting the text also destroys the previous W/D/B bar canvases
    $txt configure -state normal -width [expr {56 + $gw}]
    $txt delete 1.0 end
    # clickable sort headers; the arrow takes a padding space, keeping columns aligned
    $txt insert end [format "%-9s" [tr ObrBookMove]] obrHeader
    foreach {key fmt label} [list \
        games "%[expr {$gw + 1}]s" [tr ObrBookGames] \
        freq %10s [tr ObrBookFrequency] \
        score %7s [tr ObrBookScore] \
        wdb "  %10s    " [tr ObrBookWDB] \
        elo " %5s" [tr ObrBookElo] \
        perf " %5s" [tr ObrBookPerf]] {
      if {!$::book::sortAlpha && $key eq $::book::obrSortKey} {
        set label "[expr {$::book::obrSortDesc ? "▼" : "▲"}]$label"
      }
      $txt insert end [format $fmt $label] [list obrHeader obrSort$key]
    }
    $txt insert end "\n" obrHeader
    set line 1
    foreach row $rows {
      incr line
      if {[llength $row] == 0} {
        $txt insert end "\n"
        continue
      }
      lassign [lindex $row 3] san nag flags hasStats score games ww dd bw elo perf rec
      set label "[::trans $san][obrNag $nag]"
      if {$hasStats} {
        set eloTxt [expr {$elo > 0 ? $elo : "-"}]
        set perfTxt [expr {$perf > 0 ? $perf : "-"}]
        set freq [expr {$sumGames > 0 ? 100.0 * $games / $sumGames : 0}]
        set colourKey [obrColour $rec $nag]
        set text [format "%-9s %*d %8.1f%% %5.1f%%  " $label $gw $games $freq $score]
        set tail [format " %5s %5s" $eloTxt $perfTxt]
        set detail [format [tr ObrBookDetail] \
                      $label $games $freq $ww $dd $bw $score $eloTxt $perfTxt \
                      [obrColourText $colourKey] $flags]
      } else {
        set text [format "%-9s %*s" $label $gw "-"]
        set detail "$label  [tr ObrBookNoStats]"
      }
      set tags [list bookMove$line mv$san]
      if {$san == $nextmove} { lappend tags nextmove }
      if {$hasStats} {
        switch -- $colourKey {
          red   { lappend tags obrRed }
          blue  { lappend tags obrBlue }
          green { lappend tags obrGreen }
        }
      }
      set click [list ::book::makeBookMove $san]
      set enter "[list ::book::hoverMove $san enter]; [list ::book::showObrInfo $b $detail]"
      set leave "[list ::book::hoverMove $san leave]; [list ::book::showObrInfo $b {}]"
      $txt insert end $text $tags
      if {$hasStats && $games > 0} {
        set bar [obrBar $txt bar$line 14 $ww $dd $bw]
        $txt window create end -window $bar -align center
        bind $bar <ButtonPress-1> $click
        bind $bar <Enter> $enter
        bind $bar <Leave> $leave
        # the wheel over the bar scrolls the moves, as over the text around it,
        # sideways with Shift (%s)
        foreach ev {<Button-4> <Button-5>} {
          bind $bar $ev [list event generate $txt $ev -state %s]
        }
        bind $bar <MouseWheel> [list event generate $txt <MouseWheel> -delta %D -state %s]
        $txt insert end $tail $tags
      } elseif {$hasStats} {
        $txt insert end "[string repeat " " 14]$tail" $tags
      }
      $txt insert end "\n" $tags
      $txt tag bind bookMove$line <ButtonPress-1> $click
      $txt tag bind bookMove$line <Any-Enter> $enter
      $txt tag bind bookMove$line <Any-Leave> $leave
    }

    set height [expr {$line + 1}]
    if {$height < 4} { set height 4 }
    $txt configure -state disabled -height $height

    if {[catch {pack info $w.$b.info}]} {
      catch {pack $w.$b.info -side bottom -fill x -before $txt}
    }
    showObrInfo $b ""

    # moves leading to positions in the book
    foreach t [$opp tag names] {
      if { [string match "bookMove*" $t] } { $opp tag delete $t }
    }
    set oppBookMoves {}
    catch {set oppBookMoves [sc_book positions $slot]}
    $opp configure -state normal
    $opp delete 1.0 end
    set line 0
    foreach x $oppBookMoves {
      incr line
      $opp insert end [format "%5s\n" [::trans $x]]
      $opp tag add bookMove$line $line.0 $line.end
      $opp tag bind bookMove$line <ButtonPress-1> "::book::makeBookMove $x"
    }
    $opp configure -state disabled
  }

  ################################################################################
  #   highlight the same move in every book panel while hovering
  ################################################################################
  proc hoverMove { move state } {
    set w .bookWin
    for {set b 1} {$b <= 3} {incr b} {
      set txt $w.$b.booktext
      if {![winfo exists $txt]} { continue }
      set color {}
      if {$state == "enter"} { set color [hoverColour $txt] }
      catch { $txt tag configure mv$move -background $color }
    }
  }

  # a faint tint of the text colour over the background: visible, yet the
  # (possibly coloured) move text stays readable in light and dark themes
  proc hoverColour { txt } {
    set bg [winfo rgb $txt [$txt cget -background]]
    set fg [winfo rgb $txt [$txt cget -foreground]]
    return [format "#%02x%02x%02x" {*}[lmap a $bg b $fg {expr {int(0.85 * $a + 0.15 * $b) >> 8}}]]
  }

  ################################################################################
  #
  ################################################################################
  # Play the clicked move $move: a move the game already has here, the next one
  # or a variation, is followed. Not ::move::Forward for the next one: where
  # there are variations it asks which line to take, and the click has chosen.
  proc makeBookMove { move } {
    # Until the refresh the displayed moves belong to the previous position.
    if {[::notify::slowPending]} { return }
    addSanMove $move
  }

  ################################################################################
  #
  ################################################################################
  proc bookSelect {} {
    set w .bookWin
    if {![winfo exists $w]} { return }

    set ::book::lastBook1 [$w.main.combo1 get]
    set ::book::lastBook2 [$w.main.combo2 get]
    set ::book::lastBook3 [$w.main.combo3 get]

    $w.1.label configure -text [file rootname $::book::lastBook1]
    $w.2.label configure -text [file rootname $::book::lastBook2]
    $w.3.label configure -text [file rootname $::book::lastBook3]

    scBookOpen $::book::lastBook1 $::book::bookSlot1
    if {$::book::bookCount >= 2} { scBookOpen $::book::lastBook2 $::book::bookSlot2 }
    if {$::book::bookCount >= 3} { scBookOpen $::book::lastBook3 $::book::bookSlot3 }
    refresh
  }

  ################################################################################
  #
  ################################################################################
  proc tuning { {name ""} } {
    global ::book::bookList ::book::bookPath ::book::isOpen

    set w .bookTuningWin

    if {[winfo exists $w]} {
      return
    }

    ::createToplevel $w
    ::setTitle $w $::tr(Book)
    # wm resizable $w 0 0

    bind $w <F1> { helpWindow BookTuningWindow }
    setWinLocation $w

    ttk::frame $w.fcombo
    ttk::frame $w.f
    applyThemeColor_background $w
    # load book names
    set bookPath $::scidBooksDir
    set bookList [  lsort -dictionary [ glob -nocomplain -directory $bookPath *.bin ] ]

    # No book found
    if { [llength $bookList] == 0 } {
      tk_messageBox -title "scidCommunity" -type ok -icon error -message "No books found. Check books directory"
      set ::book::isOpen 0
      ::win::closeWindow $w
      return
    }

    set i 0
    set idx 0
    set tmp {}
    foreach file  $bookList {
      set f [ file tail $file ]
      lappend tmp $f
      if {$name == $f} {
        set idx $i
      }
      incr i
    }

    ttk::combobox $w.fcombo.combo -width 12 -values $tmp
    catch { $w.fcombo.combo current $idx }
    pack $w.fcombo.combo -expand yes -fill x

    ttk::frame $w.fbutton


    ttk::menubutton $w.fbutton.mbAdd -text $::tr(AddMove) -menu $w.fbutton.mbAdd.otherMoves
    menu $w.fbutton.mbAdd.otherMoves

    # A move already in the book is taken out of the position from here: its
    # row is hidden and its probability set to -1, and save() leaves a -1 row
    # out of what it sends, which is how the book forgets the move.
    ttk::menubutton $w.fbutton.mbRemove -text $::tr(RemoveMove) -menu $w.fbutton.mbRemove.otherMoves
    menu $w.fbutton.mbRemove.otherMoves


    ttk::button $w.fbutton.bExport -text $::tr(Export) -command ::book::export
    ttk::button $w.fbutton.bSave -text $::tr(Save) -command ::book::save

    pack $w.fbutton.mbAdd $w.fbutton.mbRemove $w.fbutton.bExport $w.fbutton.bSave \
        -side top -fill x -expand yes


    pack $w.fcombo $w.f $w.fbutton -side top

    bind $w.fcombo.combo <<ComboboxSelected>> ::book::bookTuningSelect

    bind $w <Destroy> "if {\[string equal $w %W\]} { ::book::closeTuningBook }"
    bind $w <F1> { helpWindow BookTuning }

    bookTuningSelect

  }
  ################################################################################
  #
  ################################################################################
  proc closeTuningBook {} {
    if { $::book::currentTuningBook == "" } { return }
    focus .
    sc_book close $::book::bookTuningSlot
    set ::book::currentTuningBook ""
  }
  ################################################################################
  #
  ################################################################################
  proc bookTuningSelect { { n "" }  { v  0} } {
    set w .bookTuningWin
    scBookOpen [.bookTuningWin.fcombo.combo get] $::book::bookTuningSlot
    if { $::book::isReadonly > 0 } {
      $w.fbutton.bSave configure -state disabled
    } else {
      $w.fbutton.bSave configure -state normal
    }
    refreshTuning
  }
  ################################################################################
  #   add a move to displayed bookmoves
  ################################################################################
  proc addBookMove { move } {
    global ::book::bookTuningMoves

    if { $::book::isReadonly > 0 } { return }

    set w .bookTuningWin
    # a move that was removed from this position is only hidden, so bring its
    # row back instead of adding a second one for the same move
    set row [lsearch -exact $::book::bookTuningMoves $move]
    if { $row >= 0 } {
      $w.f.sp$row set 0
      grid $w.f.m$row -row $row -column 0 -sticky w
      grid $w.f.sp$row -row $row -column 1 -sticky w
    } else {
      set row [llength $::book::bookTuningMoves]
      ttk::label $w.f.m$row -text [::trans $move]
      bind $w.f.m$row <ButtonPress-1> [list addSanMove $move]
      ttk::spinbox $w.f.sp$row -from 0 -to 100 -width 3
      $w.f.sp$row set 0
      grid $w.f.m$row -row $row -column 0 -sticky w
      grid $w.f.sp$row -row $row -column 1 -sticky w
      lappend ::book::bookTuningMoves $move
    }
    $w.fbutton.mbAdd.otherMoves delete [::trans $move]
    $w.fbutton.mbRemove.otherMoves add command -label [::trans $move] \
        -command "::book::removeBookMove $move $row"
  }
  ################################################################################
  #   remove a move from the position: hidden row, probability -1
  ################################################################################
  proc removeBookMove { move row } {
    if { $::book::isReadonly > 0 } { return }

    set w .bookTuningWin
    # -1 marks a row as removed; save() leaves it out of the lists it sends,
    # which is what makes the book forget the move. The row stays (hidden) so
    # the move can be added back
    grid remove $w.f.m$row
    grid remove $w.f.sp$row
    $w.f.sp$row set -1
    $w.fbutton.mbRemove.otherMoves delete [::trans $move]
    $w.fbutton.mbAdd.otherMoves add command -label [::trans $move] \
        -command "::book::addBookMove $move"
  }
  ################################################################################
  #   updates book display when board changes
  ################################################################################
  proc refreshTuning {} {

    if { $::book::isReadonly > 0 } { return }

    #unfortunately we need this as the moves on the widgets are translated
    #and widgets have no clientdata in tcl/tk
    global ::book::bookTuningMoves
    set ::book::bookTuningMoves {}
    lassign [sc_book moves $::book::bookTuningSlot] moves

    set w .bookTuningWin
    # erase previous children
    set children [winfo children $w.f]
    foreach c $children {
      destroy $c
    }

    set row 0
    $w.fbutton.mbRemove.otherMoves delete 0 end
    for {set i 0} {$i<[llength $moves]} {incr i 2} {
      lappend ::book::bookTuningMoves [lindex $moves $i]
      ttk::label $w.f.m$row -text [::trans [lindex $moves $i]]
      bind $w.f.m$row <ButtonPress-1> [list addSanMove [lindex $moves $i]]
      ttk::spinbox $w.f.sp$row -from 0 -to 100 -width 3
      set pct [lindex $moves [expr $i+1] ]
      set value [string replace $pct end end ""]
      $w.f.sp$row set $value
      grid $w.f.m$row -row $row -column 0 -sticky w
      grid $w.f.sp$row -row $row -column 1 -sticky w
      $w.fbutton.mbRemove.otherMoves add command -label [::trans [lindex $moves $i]] \
          -command "::book::removeBookMove [lindex $moves $i] $row"
      incr row
    }
    # load legal moves
    $w.fbutton.mbAdd.otherMoves delete 0 end
    $w.fbutton.mbAdd.otherMoves add command -label $::tr(None)
    set moveList [ sc_pos moves ]
    foreach move $moveList {
      if { [ lsearch  $moves $move ] == -1 } {
        $w.fbutton.mbAdd.otherMoves add command -label [::trans $move] -command "::book::addBookMove $move"
      }
    }
  }
  ################################################################################
  # sends to book the list of moves and probabilities.
  ################################################################################
  proc save {} {
    global ::book::bookTuningMoves
    if { $::book::isReadonly > 0 } { return }

    # A removed row (probability -1) must not travel to the writer. The book
    # deletes a move by *omitting* it from both lists -- scid_book_movesupdate
    # rebuilds that key's entries from the arrays -- while a negative
    # probability becomes an unsigned entry count and puts the move back at
    # ~full weight. The rows stay in the window so ::book::addBookMove can
    # restore one before the next save.
    set moves {}
    set prob {}
    set w .bookTuningWin
    set count [llength $::book::bookTuningMoves]
    for {set row 0} {$row < $count} {incr row} {
      set p [$w.f.sp$row get]
      if { [string is integer -strict $p] && $p < 0 } { continue }
      lappend moves [lindex $::book::bookTuningMoves $row]
      lappend prob $p
    }
    set tempfile [file join $::scidUserDir tempfile.[pid]]
    # A refused save (the writer now declines to empty the book) must reach the
    # user: the old code called movesupdate for its side effect and carried on
    # whatever happened, so the tempfile was deleted and the window refreshed
    # as if the book had been written.
    if { [catch {sc_book movesupdate $moves $prob $::book::bookTuningSlot $tempfile} err] } {
      tk_messageBox -parent .bookTuningWin -title "scidCommunity" -type ok -icon error \
          -message $err
      return
    }
    # A successful save renamed the tempfile over the book, so there is usually
    # nothing left to delete; -force keeps the call harmless either way.
    file delete -force $tempfile
    if {  [ winfo exists .bookWin ] } {
      ::book::refresh
    }
  }
  ################################################################################
  #
  ################################################################################
  proc export {} {
    ::windows::gamelist::Refresh
    updateTitle
    progressWindow "scidCommunity" "ExportingBook..." $::tr(Cancel) "::book::sc_progressBar"
    set ::book::cancelBookExport 0
    set ::book::exportCount 0
    ::book::book2pgn
    set ::book::hashList ""
    closeProgressWindow
    if { $::book::exportCount >= $::book::exportMax } {
      tk_messageBox -title "scidCommunity" -type ok -icon info \
          -message "$::tr(Movesloaded)  $::book::exportCount\n$::tr(BookPartiallyLoaded)"
    } else  {
      tk_messageBox -title "scidCommunity" -type ok -icon info -message "$::tr(Movesloaded)  $::book::exportCount"
    }
    updateBoard -pgn
  }

  ################################################################################
  #  Convert a ChessBase CTG book (.ctg + .cto + .ctb) to OpenBook Rich (.obr)
  ################################################################################
  proc convertCtg {} {
    set ctg [tk_getOpenFile -parent . -title $::tr(CtgChooseSource) \
        -filetypes {{"ChessBase CTG" {.ctg .CTG}}}]
    if {$ctg eq ""} { return }
    set obr [tk_getSaveFile -parent . -title $::tr(CtgChooseDest) \
        -initialdir $::scidBooksDir -initialfile "[file rootname [file tail $ctg]].obr" \
        -defaultextension .obr -filetypes {{"OpenBook Rich" {.obr}}}]
    if {$obr eq ""} { return }

    progressWindow "scidCommunity" "$::tr(CtgConverting) [file tail $ctg]..." $::tr(Cancel)
    set err [catch {sc_book ctg2obr $ctg $obr} res]
    closeProgressWindow
    if {$err} {
      tk_messageBox -parent . -title "scidCommunity" -type ok -icon error -message $res
      return
    }
    if {$res eq ""} { return } ;# cancelled

    # list the new book in an open Book window
    if {[winfo exists .bookWin.main]} {
      set ::book::bookList [lsort -dictionary [glob -nocomplain -directory $::book::bookPath *.bin *.obr]]
      set names [lmap f $::book::bookList {file tail $f}]
      foreach c {combo1 combo2 combo3} { .bookWin.main.$c configure -values $names }
    }
    tk_messageBox -parent . -title "scidCommunity" -type ok -icon info \
        -message "$::tr(CtgConvertDone) [file nativename $obr]\n\n$res"
  }

  ################################################################################
  #
  ################################################################################
  proc book2pgn { } {
    global ::book::hashList

    if {$::book::cancelBookExport} { return  }
    if { $::book::exportCount >= $::book::exportMax } {
      return
    }
    set hash [sc_pos hash]
    if {[lsearch -sorted -integer -exact $hashList $hash] != -1} {
      return
    } else  {
      lappend hashList $hash
      set hashList [lsort -integer -unique $hashList]
    }

    updateBoard -pgn

    lassign [sc_book moves $::book::bookTuningSlot] bookMoves
    incr ::book::exportCount
    if {[expr $::book::exportCount % 50] == 0} {
      updateProgressWindow $::book::exportCount $::book::exportMax
      update
    }
    if {[llength $bookMoves] == 0} { return }

    for {set i 0} {$i<[llength $bookMoves]} {incr i 2} {
      set move [lindex $bookMoves $i]
      if {$i == 0} {
        sc_move addSan $move
        book2pgn
        sc_move back
      } else  {
        sc_var create
        sc_move addSan $move
        book2pgn
        sc_var exit
      }
    }

  }
  ################################################################################
  # cancel book export
  ################################################################################
  proc sc_progressBar {} {
    set ::book::cancelBookExport 1
  }
}
###
### End of file: book.tcl
###
