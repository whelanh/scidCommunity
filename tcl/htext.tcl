###################
# htext.tcl: Online help/hypertext display module for Scid
#
# The htext module implements html-like display in a text widget.
# It is used in Scid for the help and crosstable windows, and for
# the game information area.

namespace eval ::htext {}

set helpWin(Stack) {}
set helpWin(yStack) {}
set helpWin(Indent) 0
array set ::htext::hideVarValue {}

# help_PushStack and help_PopStack:
#   Implements the stack of help windows for the "Back" button.
#
proc help_PushStack {name {heading ""}} {
  global helpWin
  lappend helpWin(Stack) $name
  if {[llength $helpWin(Stack)] > 10} {
    set helpWin(Stack) [lrange $helpWin(Stack) 1 end]
  }
  if {[winfo exists .helpWin]} {
    set helpWin(yStack) [linsert $helpWin(yStack) 0 \
        [lindex [.helpWin.text yview] 0]]
    if {[llength $helpWin(yStack)] > 10} {
      set helpWin(yStack) [lrange $helpWin(yStack) 0 9]
    }
  }
}

set ::htext::headingColor "\#990000"
array set ::htext:updates {}
array set ::htext::boards {}
set ::htext::boardCounter 0

proc help_PopStack {} {
  global helpWin helpText
  set len [llength $helpWin(Stack)]
  if {$len < 1} { return }
  incr len -2
  set name [lindex $helpWin(Stack) $len]
  set helpWin(Stack) [lrange $helpWin(Stack) 0 $len]
  
  set ylen [llength $helpWin(yStack)]
  set yview 0.0
  if {$ylen >= 1} {
    set yview [lindex $helpWin(yStack) 0]
    set helpWin(yStack) [lrange $helpWin(yStack) 1 end]
  }
  updateHelpWindow $name
  .helpWin.text yview moveto $yview
}

# Given a window name (usually the focused widget)
# opens the help window trying to select a pertinent page
proc helpWindowPertinent {win} {
  set availTitles [array names ::helpTitle]
  regexp {[.]\w*} $win topWin

  # Look for a toplevel page (i.e. ".treeWin1" -> "tree")
  if { [regexp {[.](\w*?)Win\d*$} $topWin -> topTitle] } {
    set title [lsearch -inline -nocase $availTitles $topTitle]
    if {$title != ""} {
      return [helpWindow $title]
    }
  }

  # Default
  return [helpWindow "Contents"]
}

proc helpWindow {name {heading ""}} {
  help_PushStack $name
  updateHelpWindow $name $heading
}

proc updateHelpWindow {name {heading ""}} {
  global helpWin helpText helpTitle windowsOS language
  set w .helpWin
  
  set slist [split $name " "]
  if {[llength $slist] > 1} {
    set name [lindex $slist 0]
    set heading [lindex $slist 1]
  }
  
  if {[info exists helpText($language,$name)] && [info exists helpTitle($language,$name)]} {
    set title $helpTitle($language,$name)
    set helptext $helpText($language,$name)
  } elseif {[info exists helpText($name)] && [info exists helpTitle($name)]} {
    set title $helpTitle($name)
    set helptext $helpText($name)
  } else {
    return
  }
  
  if {![winfo exists $w]} {
    toplevel $w
    # wm geometry $w -10+0
    setWinLocation $w
    setWinSize $w
    
    wm minsize $w 20 5
    text $w.text -setgrid yes -wrap word -width $::winWidth($w) -height $::winHeight($w) -relief sunken -border 0 -yscroll "$w.scroll set"
    ttk::scrollbar $w.scroll -command "$w.text yview"
    
    ttk::frame $w.b -relief raised -border 2
    pack $w.b -side bottom -fill x
    ttk::button $w.b.contents -textvar ::tr(Contents) -command { helpWindow Contents }
    ttk::button $w.b.index -textvar ::tr(Index) -command { helpWindow Index }
    ttk::button $w.b.back -textvar ::tr(Back) -command { help_PopStack }
    ttk::button $w.b.close -textvar ::tr(Close) -command {
      set ::helpWin(Stack) {}
      set ::helpWin(yStack) {}
      destroy .helpWin
    }
    
    pack $w.b.contents $w.b.index $w.b.back -side left -padx 1 -pady 2
    pack $w.b.close -side right -padx 5 -pady 2
    pack $w.scroll -side right -fill y -padx 2 -pady 2
    pack $w.text -fill both -expand 1 -padx 1
    
    $w.text configure -font font_Regular -foreground black -background white
    # Black on white in every theme: a printed-report palette, not the theme's.
    ::themeExemptWidget $w.text
    ::htext::init $w.text
    bind $w <Configure> "recordWinSize $w"
  }
  
  $w.text configure -cursor top_left_arrow
  $w.text configure -state normal
  $w.text delete 0.0 end
  
  $w.b.index configure -state normal
  if {$name == "Index"} { $w.b.index configure -state disabled }
  $w.b.contents configure -state normal
  if {$name == "Contents"} { $w.b.contents configure -state disabled }
  $w.b.back configure -state disabled
  if {[llength $helpWin(Stack)] >= 2} {
    $w.b.back configure -state normal
  }
  
  wm title $w "scidCommunity Help: $title"
  wm iconname $w "scidCommunity help"
  
  $w.text delete 0.0 end
  bind $w <Up> "$w.text yview scroll -1 units"
  bind $w <Down> "$w.text yview scroll 1 units"
  bind $w <Prior> "$w.text yview scroll -1 pages"
  bind $w <Next> "$w.text yview scroll 1 pages"
  bind $w <Key-Home> "$w.text yview moveto 0"
  bind $w <Key-End> "$w.text yview moveto 0.99"
  bind $w <Escape> "$w.b.close invoke"
  bind $w <Key-b> "$w.b.back invoke"
  bind $w <Left> "$w.b.back invoke"
  bind $w <Key-i> "$w.b.index invoke"
  
  ::htext::display $w.text $helptext $heading 0
  focus $w
}

proc ::htext::updateRate {w rate} {
  set ::htext::updates($w) $rate
}

# Return true if the given color is dark (low perceived luminance).
# This is used to keep text colors readable on dark backgrounds.
proc ::htext::isDarkColor {w color} {
  if {[catch {set rgb [winfo rgb $w $color]}]} { return 0 }
  lassign $rgb r g b
  set lum [expr {0.2126 * $r + 0.7152 * $g + 0.0722 * $b}]
  return [expr {$lum < 32768}]
}

# The image a <img NAME> or <button NAME> tag names. The toolbar buttons are
# global images, but the newer icons exist only as ::icon::NAME (start.tcl loads
# them per theme). A name that matches neither is returned as it is, and the
# tag draws nothing: `ttk::button -image` used to raise on it, and the error
# stopped the page at that tag, so the rest of the text was never shown.
proc ::htext::iconName {name} {
  if {![catch { image type $name }]} { return $name }
  if {![catch { image type ::icon::$name }]} { return ::icon::$name }
  return $name
}

# The colour of a hyperlink on this widget. X11 "blue" is very dark (about
# 1.8:1 against the dark themes' backgrounds, cf. #531), so links switch to a
# light blue on a dark background. The help window forces black-on-white text
# and keeps the classic blue.
proc ::htext::linkColor {w} {
  if {[catch {set bg [$w cget -background]}]} { return "blue" }
  if {$bg ne "" && [::htext::isDarkColor $w $bg]} { return "LightSkyBlue" }
  return "blue"
}

# Hovering a link highlights it in yellow, so the foreground has to change with
# the highlight: a light blue on yellow is unreadable (about 1.6:1).
proc ::htext::linkEnter {w tag} {
  $w tag configure $tag -background yellow -foreground blue
  $w configure -cursor hand2
}

proc ::htext::linkLeave {w tag} {
  $w tag configure $tag -background {} -foreground [::htext::linkColor $w]
  $w configure -cursor {}
}

# Configure the htext tag colors that would otherwise be unreadable on a dark
# background (e.g. "gray" used for the FEN line and "black"). The colors are
# chosen based on the actual background of the widget, so the (light) help
# window is left untouched.
proc ::htext::configureColors {w} {
  if {![winfo exists $w]} { return }
  set bg [$w cget -background]
  if {$bg ne "" && [::htext::isDarkColor $w $bg]} {
    set gray "#a0a0a0"
    set black [$w cget -foreground]
    if {$black eq ""} { set black "white" }
  } else {
    set gray "gray20"
    set black "black"
  }
  catch { $w tag configure gray -foreground $gray }
  catch { $w tag configure black -foreground $black }

  # Link tags are created per displayed link ("link <page> <section>"), so they
  # cannot be configured by name here. Recolour the ones already on the widget
  # when the theme changes; new links take the colour in ::htext::display.
  if {![catch {$w tag names} tags]} {
    set linkColor [::htext::linkColor $w]
    foreach tag $tags {
      if {[string match "link *" $tag]} {
        catch { $w tag configure $tag -foreground $linkColor }
      }
    }
  }

  # applyThemeStyle rebinds <<ThemeChanged>> with a plain "bind" (which replaces
  # any appended scripts), so re-append this hook unless it is already present.
  set script [bind $w <<ThemeChanged>>]
  if {[string first "::htext::configureColors $w" $script] == -1} {
    bind $w <<ThemeChanged>> "+::htext::configureColors $w"
  }
}

# The Game Info panel wraps comment text in <commenttext>. A span in the
# comment carries its own colour; text the reader typed without one takes
# ::pgnColor(Comment), the same colour the Comment Window and the PGN window
# give it. Re-run after the reader chooses a new default colour.
proc ::htext::setCommentColor {} {
  if {![info exists ::pgnColor(Comment)]} { return }
  foreach w [array names ::htext::updates] {
    if {![winfo exists $w]} { continue }
    catch { $w tag configure commenttext -foreground $::pgnColor(Comment) }
  }
}

proc ::htext::init {w {colored 1}} {
  set cyan "\#007000"
  set maroon "\#990000"
  set green "green"
  
  set ::htext::updates($w) 100
  $w tag configure black -foreground black
  $w tag configure white -foreground white
  $w tag configure red -foreground red
  $w tag configure blue -foreground RoyalBlue3
  $w tag configure darkblue -foreground DodgerBlue3
  $w tag configure green -foreground $green
  $w tag configure cyan -foreground $cyan
  $w tag configure yellow -foreground yellow
  $w tag configure maroon -foreground $maroon
  $w tag configure gray -foreground gray20
  
  $w tag configure bgBlack -background black
  $w tag configure bgWhite -background white
  $w tag configure bgRed -background red
  $w tag configure bgBlue -background blue
  $w tag configure bgLightBlue -background lightBlue
  $w tag configure bgGreen -background $green
  $w tag configure bgCyan -background $cyan
  $w tag configure bgYellow -background yellow
  
  $w tag configure tab -lmargin2 50
  $w tag configure li -lmargin2 50
  $w tag configure center -justify center
  
  if {[$w cget -font] == "font_Small"} {
    $w tag configure b -font font_SmallBold
    $w tag configure i -font font_SmallItalic
  } else {
    $w tag configure b -font font_Bold
    $w tag configure i -font font_Italic
  }
  $w tag configure bi -font font_BoldItalic
  $w tag configure tt -font font_Fixed
  $w tag configure u -underline 1
  $w tag configure h1 -font font_H1 -foreground $::htext::headingColor \
      -justify center
  $w tag configure h2 -font font_H2 -foreground $::htext::headingColor
  $w tag configure h3 -font font_H3 -foreground $::htext::headingColor
  $w tag configure h4 -font font_H4 -foreground $::htext::headingColor
  $w tag configure h5 -font font_H5 -foreground $::htext::headingColor
  $w tag configure footer -font font_Small -justify center
  
  $w tag configure term -font font_BoldItalic -foreground $::htext::headingColor
  $w tag configure menu -font font_Bold -foreground $cyan
  
  # PGN-window-specific tags:
  $w tag configure var -font font_Regular
  $w tag configure nag -font font_Regular
  if { $colored } {
    if { $::pgnColor(Var) ne "" } {
      $w tag configure var -foreground $::pgnColor(Var)
    }
    $w tag configure nag -foreground $::pgnColor(Nag)
    if {[info exists ::pgnColor(Comment)] && $::pgnColor(Comment) ne ""} {
      $w tag configure commenttext -foreground $::pgnColor(Comment)
    }
  } else {
    $w tag configure var -foreground {}
    $w tag configure nag -foreground {}
  }

  set lmargin 0
  for {set i 1} {$i <= 19} {incr i} {
    incr lmargin 25
    $w tag configure "ip$i" -lmargin1 $lmargin -lmargin2 $lmargin
  }

  ::htext::configureColors $w
}

proc ::htext::isLinkTag {tagName} {
  return [strIsPrefix "a " $tagName]
}

proc ::htext::extractLinkName {tagName} {
  if {[::htext::isLinkTag $tagName]} {
    return [lindex [split [string range $tagName 2 end] " "] 0]
  }
  return ""
}

proc ::htext::extractSectionName {tagName} {
  if {[::htext::isLinkTag $tagName]} {
    return [lindex [split [string range $tagName 2 end] " "] 1]
  }
  return ""
}

set ::htext::interrupt 0
set ::htext::baseId ""
set ::htext::spanCounter 0
set ::htext::spanFontCounter 0
array set ::htext::spanFontCache {}

# Parse a "<span style=\"...\">" formatting tag (produced by the comment
# editor) and return a uniquely-named tag configured with its color, font
# weight/style and/or font family/size. Used by ::htext::display to render
# formatted comments in the PGN window.
proc ::htext::spanTagFor {w tagName} {
  set color ""
  set family ""
  set size ""
  set bold 0
  set italic 0
  set underline 0
  if {[regexp {style="([^"]*)"} $tagName -> attrs]} {
    foreach pair [split $attrs ";"] {
      set pair [string trim $pair]
      if {$pair eq ""} { continue }
      set c [string first ":" $pair]
      if {$c < 0} { continue }
      set k [string trim [string range $pair 0 [expr {$c - 1}]]]
      set v [string trim [string range $pair [expr {$c + 1}] end]]
      switch -exact -- $k {
        color       { set color $v }
        font-family { set family $v }
        font-size   {
          if {[regexp {^([0-9.]+)(pt)?$} $v -> sz]} { set size $sz }
        }
        font-weight { if {$v eq "bold"} { set bold 1 } }
        font-style  { if {$v eq "italic"} { set italic 1 } }
        text-decoration { if {$v eq "underline"} { set underline 1 } }
      }
    }
  }
  # A comment loaded from elsewhere can carry a colour Tk does not know.
  # Drop it rather than aborting the whole display.
  if {$color ne "" && [catch {winfo rgb $w $color}]} { set color "" }
  set spanTag "span_[incr ::htext::spanCounter]"
  set opts {}
  if {$color ne ""} { lappend opts -foreground $color }
  if {$bold || $italic || $family ne "" || $size ne ""} {
    if {$family eq ""} { set family [font actual font_Regular -family] }
    if {$size eq ""} { set size [font actual font_Regular -size] }
    set weight normal
    if {$bold} { set weight bold }
    set slant roman
    if {$italic} { set slant italic }
    set fkey "$family\x1F$size\x1F$weight\x1F$slant"
    if {![info exists ::htext::spanFontCache($fkey)]} {
      set fname "htextspanfont_[incr ::htext::spanFontCounter]"
      catch {font create $fname -family $family -size $size -weight $weight -slant $slant}
      set ::htext::spanFontCache($fkey) $fname
    }
    lappend opts -font $::htext::spanFontCache($fkey)
  }
  if {$underline} { lappend opts -underline 1 }
  if {[llength $opts] > 0} {
    $w tag configure $spanTag {*}$opts
  }
  return $spanTag
}

# Drop any span tags left over from a previous display so they do not
# accumulate across refreshes. The counter behind their names goes on: all the
# widgets share it, and ::htext::replace adds tags beside the ones in place.
proc ::htext::resetSpanTags {w} {
  foreach tag [$w tag names] {
    if {[string match "span_*" $tag]} { $w tag delete $tag }
  }
}

# ::htext::clearBoards:
#    Destroys the diagram boards embedded by an earlier display on $w, so a
#    refresh does not leave orphaned widgets behind the new text.
proc ::htext::clearBoards {w} {
  if {[info exists ::htext::boards($w)]} {
    foreach bw $::htext::boards($w) { catch {destroy $bw} }
    unset -nocomplain ::htext::boards($w)
  }
  foreach child [winfo children $w] {
    if {[string match "$w.board*" $child]} { catch {destroy $child} }
  }
}

# ::htext::positionAfterMove:
#    Returns the position after the move at PGN offset $offset, as the board
#    string ::board::update understands (64 squares and the side to move).
#    This is the same data ::pgn::ShowBoard reads; the game's own position is
#    restored before returning, so drawing a diagram never moves the user.
proc ::htext::positionAfterMove {offset} {
  if {[catch {sc_pos pgnOffset} here]} { return "" }
  if {[catch {sc_move pgn $offset}]} {
    catch {sc_move pgn $here}
    return ""
  }
  set failed [catch {sc_pos board} pos]
  catch {sc_move pgn $here}
  if {$failed} { return "" }
  lassign $pos board side
  if {$side eq ""} { set side w }
  # Follow the main board's orientation, the way the board popup does.
  if {![catch {::board::isFlipped .main.board} flipped] && $flipped} {
    set board [string reverse $board]
  }
  return [list $board $side]
}

# ::htext::drawBoard:
#    Embeds a board in the text widget at the insert mark, showing the
#    position after the move at PGN offset $offset. ::htext::display calls
#    this for the <board> marker of the color PGN format.
proc ::htext::drawBoard {w offset} {
  set pos [::htext::positionAfterMove $offset]
  if {$pos eq ""} { return }
  set bw $w.board[incr ::htext::boardCounter]
  # Gloss of danger reads the game's current position, not this diagram's,
  # so it would shade the wrong squares; the review panes disable it around
  # an update for the same reason.
  set haveGloss [info exists ::glossOfDanger]
  if {$haveGloss} {
    set gloss $::glossOfDanger
    set ::glossOfDanger 0
  }
  set failed [catch {
    ::board::new $bw 30
    ::board::update $bw $pos
    if {[$w get "end-1c" end] ne "\n"} { $w insert end "\n" }
    $w window create end -window $bw -padx 6 -pady 6
    $w insert end "\n"
  } err]
  if {$haveGloss} { set ::glossOfDanger $gloss }
  if {$failed} {
    catch {destroy $bw}
    return
  }
  lappend ::htext::boards($w) $bw
}

# ::htext::replace:
#    Shows $str in place of the text between $from and $to, leaving the rest of
#    the widget and its scroll position alone. The result is the same as showing
#    the whole page again if $str is the part of it between two moves: a tag
#    open on either side (a variation, an indent) goes on through the new text.
proc ::htext::replace {w from to str} {
  # The tag of the move before the text ends with it.
  set openBefore [lsearch -all -inline -not -glob [$w tag names "$from - 1c"] "m_*"]
  # Not with expr: it would read the index 1.20 as the number 1.2.
  set after $to
  if {[$w compare $to >= "end - 1c"]} { set after "end - 2c" }
  set openAfter [$w tag names $after]
  foreach tag [$w tag names] {
    if {[string match "span_*" $tag] && [llength [$w tag nextrange $tag $from $to]]} {
      $w tag delete $tag
    }
  }
  $w configure -state normal
  $w delete $from $to
  # Text inserted between two characters takes the tags they share. An untagged
  # one after the insert mark keeps the new text as plain as at the end.
  $w insert $from " " {}
  $w mark set insert $from
  ::htext::display $w $str "" 1 0 "mTagProcess" "cTagProcess" [list $openBefore $openAfter]
  $w configure -state normal
  $w delete insert
  $w configure -state disabled
}

proc ::htext::display {w helptext {section ""} {fixed 1} {showDiagramm 0} {m_callback "mTagProcess"} {c_callback "cTagProcess"} {inner ""}} {
  global helpWin
  # set start [clock clicks -milli]
  set helpWin(Indent) 0
set ::htext::interrupt 0
set ::htext::baseId ""
  $w configure -state normal
  if {$inner eq ""} {
    set at end
    $w mark set insert 0.0
    ::htext::resetSpanTags $w
    ::htext::clearBoards $w
  } else {
    # Called by ::htext::replace, which has set the insert mark.
    set at insert
    lassign $inner openBefore openAfter
    foreach tag $openBefore { set startIndex($tag) [$w index insert] }
  }
  set linkName ""
  
  set count 0
  set str $helptext
  if {$fixed} {
    regsub -all "\n\n" $str "<p>" str
    regsub -all "\n" $str " " str
  } else {
    regsub -all "\[ \n\]+" $str " " str
    regsub -all ">\[ \n\]+" $str "> " str
    regsub -all "\[ \n\]+<" $str " <" str
  }
  set tagType ""
  set seePoint ""
  # PGN offset of the last move tag seen; a <board> marker draws the
  # position after that move.
  set boardOffset ""
  
  if {! [info exists ::htext::updates($w)]} {
    set ::htext::updates($w) 100
  }
  
  # Loop through the text finding the next formatting tag:
  
  while {1} {
    set startPos [string first "<" $str]
    if {$startPos < 0} { break }
    set endPos [string first ">" $str]
    if {$endPos < 1} { break }
    
    set tagName [string range $str [expr {$startPos + 1}] [expr {$endPos - 1}]]
    
    # Check if it is a starting tag (no "/" at the start):
    
    if {![strIsPrefix "/" $tagName]} {
      
      # Check if it is a link tag:
      if {[strIsPrefix "a " $tagName]} {
        set linkName [::htext::extractLinkName $tagName]
        set sectionName [::htext::extractSectionName $tagName]
        set linkTag "link ${linkName} ${sectionName}"
        set tagName "a"
        $w tag configure "$linkTag" -foreground [::htext::linkColor $w] \
            -underline 1
        $w tag bind "$linkTag" <ButtonRelease-1> \
            "helpWindow $linkName $sectionName"
        $w tag bind $linkTag <Any-Enter> \
            [list ::htext::linkEnter $w $linkTag]
        $w tag bind $linkTag <Any-Leave> \
            [list ::htext::linkLeave $w $linkTag]
      } elseif {[strIsPrefix "url " $tagName]} {
        # Check if it is a URL tag:
        set urlName [string range $tagName 4 end]
        set urlTag "url $urlName"
        set tagName "url"
        $w tag configure "$urlTag" -foreground red -underline 1
        $w tag bind "$urlTag" <ButtonRelease-1> "openURL {$urlName}"
        $w tag bind $urlTag <Any-Enter> \
            "$w tag configure \"$urlTag\" -background yellow
        $w configure -cursor hand2"
        $w tag bind $urlTag <Any-Leave> \
            "$w tag configure \"$urlTag\" -background {}
        $w configure -cursor {}"
      } elseif {[strIsPrefix "run " $tagName]} {
        # Check if it is a Tcl command tag:
        set runName [string range $tagName 4 end]
        set runTag "run $runName"
        set tagName "run"
        $w tag bind "$runTag" <ButtonRelease-1> "catch {$runName}"
        $w tag bind $runTag <Any-Enter> \
            "$w tag configure \"$runTag\" -foreground white
             $w tag configure \"$runTag\" -background DodgerBlue4
             $w configure -cursor hand2"
        $w tag bind $runTag <Any-Leave> \
            "$w tag configure \"$runTag\" -foreground {}
        $w tag configure \"$runTag\" -background {}
        $w configure -cursor {}"
      } elseif {[strIsPrefix "go " $tagName]} {
        # Check if it is a goto tag:
        set goName [string range $tagName 3 end]
        set goTag "go $goName"
        set tagName "go"
        $w tag bind "$goTag" <ButtonRelease-1> \
            "catch {$w see \[lindex \[$w tag nextrange $goName 1.0\] 0\]}"
        $w tag bind $goTag <Any-Enter> \
            "$w tag configure \"$goTag\" -foreground yellow
        $w tag configure \"$goTag\" -background maroon
        $w configure -cursor hand2"
        $w tag bind $goTag <Any-Leave> \
            "$w tag configure \"$goTag\" -foreground {}
        $w tag configure \"$goTag\" -background {}
        $w configure -cursor {}"
      } elseif {[strIsPrefix "pi " $tagName]} {
        # Check if it is a player info tag:
        set playerTag $tagName
        set playerName [string range $playerTag 3 end]
        set tagName "pi"
        $w tag configure "$playerTag" -foreground DodgerBlue3
        $w tag bind "$playerTag" <ButtonRelease-1> "::pinfo::playerInfo \"$playerName\""
        $w tag bind $playerTag <Any-Enter> \
           "$w tag configure \"$playerTag\" -foreground white
            $w tag configure \"$playerTag\" -background DodgerBlue4
            $w configure -cursor hand2"
        $w tag bind $playerTag <Any-Leave> \
           "$w tag configure \"$playerTag\" -foreground DodgerBlue3
            $w tag configure \"$playerTag\" -background {}
            $w configure -cursor {}"
      } elseif {[strIsPrefix "g_" $tagName]} {
        # Check if it is a game-load tag:
        set gameTag $tagName
        set tagName "g"
        set gnum [string range $gameTag 2 end]
        set useBase $::htext::baseId
        if {$useBase eq ""} { set useBase [sc_base current] }
        set glCommand "::game::LoadMenu $w $useBase $gnum %X %Y"
        $w tag bind $gameTag <ButtonPress-1> $glCommand
        $w tag bind $gameTag <ButtonPress-$::MB3> \
            "::pgnviewer::new $useBase $gnum"
        $w tag bind $gameTag <Any-Enter> \
            "$w tag configure $gameTag -foreground white
             $w tag configure $gameTag -background DodgerBlue4
             $w configure -cursor hand2"
        $w tag bind $gameTag <Any-Leave> \
            "$w tag configure $gameTag -foreground {}
        $w tag configure $gameTag -background {}
        $w configure -cursor {}"
      } elseif {[strIsPrefix "m_" $tagName]} {
        # Check if it is a move tag:
        set moveTag $tagName
        set tagName "m"
        set boardOffset [string range $moveTag 2 end]
        if { $m_callback ne "mTagProcess" } {
          $m_callback $w $moveTag
        } else {
          $w tag bind $moveTag <ButtonRelease-1> "sc_move pgn [string range $moveTag 2 end]; updateBoard; ::pgn::CheckRepetition"
          # Bind middle button to popup a PGN board:
          $w tag bind $moveTag <ButtonPress-$::MB2> "::pgn::ShowBoard .pgnWin.text $moveTag %X %Y"
          $w tag bind $moveTag <ButtonRelease-$::MB2> "::pgn::HideBoard"
          # invoking contextual menu in PGN window
          $w tag bind $moveTag <ButtonPress-$::MB3> "sc_move pgn [string range $moveTag 2 end]; updateBoard; ::pgn::CheckRepetition"
          # Double-click on a move in the PGN window: the first click went to
          # the move, the second goes to its comment as Ctrl+E does. After
          # idle, because the text's own <ButtonPress-1> binding (pgn.tcl)
          # takes the focus back once this tag binding has run.
          if {$w eq ".pgnWin.text"} {
            $w tag bind $moveTag <Double-ButtonPress-1> "after idle ::makeCommentWin"
          }
          $w tag bind $moveTag <Any-Enter> "$w tag configure $moveTag -underline 1
        $w configure -cursor hand2"
          $w tag bind $moveTag <Any-Leave> "$w tag configure $moveTag -underline 0
        $w configure -cursor {}"
        }
      } elseif {[strIsPrefix "c_" $tagName]} {
        # Check if it is a comment tag:
        set commentTag $tagName
        set tagName "c"
        if { $c_callback ne "cTagProcess" } {
          $c_callback $w $commentTag
        } else {
          $w tag configure $commentTag -font font_Regular
          if { $::pgn::showColor } {
            $w tag configure $commentTag -foreground $::pgnColor(Comment)
          } else {
            $w tag configure $commentTag -foreground {}
          }
          $w tag bind $commentTag <ButtonRelease-1> "sc_move pgn [string range $commentTag 2 end]; updateBoard; ::pgn::CheckRepetition; ::makeCommentWin"
          # The cursor says a comment opens the comment editor, and that is the
          # whole of the hint. An underline over a block of prose turns a
          # paragraph into a link: the green text the review writes became
          # underlined from the first character to the last, which costs the
          # reader legibility for a signal the cursor already gives. A move tag
          # is one token and keeps its underline.
          $w tag bind $commentTag <Any-Enter> "$w configure -cursor hand2"
          $w tag bind $commentTag <Any-Leave> "$w configure -cursor {}"
        }
      } elseif {[strIsPrefix "span " $tagName]} {
        # Check if it is a comment formatting span tag:
        set spanTag [::htext::spanTagFor $w $tagName]
        set tagName "span"
      }
      
      if {$tagName == "h1"} {$w insert $at "\n"}
      
    }
    
    # Now insert the text up to the formatting tag:
    $w insert $at [string range $str 0 [expr {$startPos - 1}]]
    
    # Check if it is a name tag matching the section we want:
    if {$section != ""  &&  [strIsPrefix "name " $tagName]} {
      set sect [string range $tagName 5 end]
      if {$section == $sect} { set seePoint [$w index insert] }
    }
    
    if {[string index $tagName 0] == "/"} {
      # Get rid of initial "/" character:
      set tagName [string range $tagName 1 end]
      switch -- $tagName {
        h1 - h2 - h3 - h4 - h5  {$w insert $at "\n"}
      }
      if {$tagName == "p"} {$w insert $at "\n"}
      #if {$tagName == "h1"} {$w insert $at "\n"}
      if {$tagName == "menu"} {$w insert $at "\]"}
      if {$tagName == "ul"} {
        incr helpWin(Indent) -4
        $w insert $at "\n"
      }
      if {[info exists startIndex($tagName)]} {
        switch -- $tagName {
          a {$w tag add $linkTag $startIndex($tagName) [$w index insert]}
          g  {$w tag add $gameTag $startIndex($tagName) [$w index insert]}
          c  {$w tag add $commentTag $startIndex($tagName) [$w index insert]}
          m  {$w tag add $moveTag $startIndex($tagName) [$w index insert]}
          pi {$w tag add $playerTag $startIndex($tagName) [$w index insert]}
          url {$w tag add $urlTag $startIndex($tagName) [$w index insert]}
          run {$w tag add $runTag $startIndex($tagName) [$w index insert]}
          go {$w tag add $goTag $startIndex($tagName) [$w index insert]}
          span {$w tag add $spanTag $startIndex($tagName) [$w index insert]}
          default {$w tag add $tagName $startIndex($tagName) [$w index insert]}
        }
        unset startIndex($tagName)
      }
    } else {
      switch -- $tagName {
        ul {incr helpWin(Indent) 4}
        li {
          $w insert $at "\n"
          for {set space 0} {$space < $helpWin(Indent)} {incr space} {
            $w insert $at " "
          }
        }
        p  {$w insert $at "\n"}
        br {$w insert $at "\n"}
        q  {$w insert $at "\""}
        lt {$w insert $at "<"}
        gt {$w insert $at ">"}
        h2 - h3 - h4 - h5  {$w insert $at "\n"}
      }
      #Set the start index for this type of tag:
      set startIndex($tagName) [$w index insert]
      if {$tagName == "menu"} {$w insert $at "\["}
    }
    
    # Check if it is an image or button tag:
    if {[strIsPrefix "img " $tagName]} {
      set imgName [::htext::iconName [string range $tagName 4 end]]
      #flags are not loaded on start, so check if a flag needs to load
      if { $imgName ne [info commands $imgName] && [string range $imgName 0 3] eq "flag" } {
        set imgName [getFlagImage [string range $imgName [expr [string length $imgName] - 3] end] yes]
      }
      set winName $w.[namespace tail $imgName]
      while {[winfo exists $winName]} { append winName a }
      if {![catch { ttk::label $winName -image $imgName -relief flat -borderwidth 0 }]} {
        $w window create $at -window $winName
      }
    }
    if {[strIsPrefix "button " $tagName]} {
      set idx [ string first "-command" $tagName]
      set cmd ""
      if {$idx == -1} {
        set imgName [string range $tagName 7 end]
      } else  {
        set imgName [string trim [string range $tagName 7 [expr $idx -1]]]
        set cmd [ string range $tagName [expr $idx +9] end ]
      }
      set imgName [::htext::iconName $imgName]
      set winName $w.[namespace tail $imgName]
      while {[winfo exists $winName]} { append winName a }
      if {![catch { ttk::button $winName -image $imgName -command $cmd }]} {
        $w window create $at -window $winName
      }
    }
    if {[strIsPrefix "window " $tagName]} {
      set winName [string range $tagName 7 end]
      $w window create $at -window $winName
    }
    # A <board> marker asks for the position after the move it follows. With
    # the Diagram option off it is consumed silently, leaving the notation
    # exactly as it is without the marker.
    if {$tagName eq "board"} {
      if {$showDiagramm} {
        if {$boardOffset eq ""} { set boardOffset 0 }
        ::htext::drawBoard $w $boardOffset
      }
    }
    
    # Now eliminate the processed text from the string:
    set str [string range $str [expr {$endPos + 1}] end]
    incr count
    if {$count == $::htext::updates($w)} { update idletasks; set count 1 }
    if {$::htext::interrupt} {
      $w configure -state disabled
      return
    }
  }
  
  # Now add any remaining text:
  if {! $::htext::interrupt} { $w insert $at $str }
  if {$inner ne ""} {
    foreach tag $openAfter {
      if {[info exists startIndex($tag)]} {
        $w tag add $tag $startIndex($tag) insert
      }
    }
  }
  
  if {$seePoint != ""} { $w yview $seePoint }
  $w configure -state disabled
  # set elapsed [expr {[clock clicks -milli] - $start}]
}


# openURL:
#    Sends a command to the user's web browser to view a webpage given
#    its URL.
#
proc openURL {url} {
  global windowsOS
  # Validate the URL scheme to prevent launching executables or opening
  # unexpected local resources on behalf of game/player data.
  if {![regexp -nocase {^(https?|ftps?|file)://} $url]} {
    tk_messageBox -title "scidCommunity" -icon warning -type ok \
        -message "URL blocked: only http://, https://, ftp://, and file:// addresses are permitted."
    return
  }
  busyCursor .
  if {$windowsOS} {
    # On Windows, use the "start" command:
    regsub -all " " $url "%20" url
    if {[string match $::tcl_platform(os) "Windows NT"]} {
      catch {exec $::env(COMSPEC) /c start "" $url &}
    } else {
      catch {exec start "" $url &}
    }
  } elseif {$::macOS} {
    # On Mac OS X use the "open" command:
    catch {exec open $url &}
  } else {
    # First, check if xdg-open works:
    if {! [catch {exec xdg-open $url &}] } {
	#lauch default browser seems ok, nothing more to do
    } elseif {[file executable [auto_execok firefox]]} {
      # Mozilla seems to be available:
      # First, try -remote mode:
      if {[catch {exec $::auto_execs(firefox) -remote "openURL($url)"}]} {
        # Now try a new Mozilla process:
        catch {exec $::auto_execs(firefox) $url &}
      }
    } elseif {[file executable [auto_execok iceweasel]]} {
      # First, try -remote mode:
      if {[catch {exec $::auto_execs(iceweasel) -remote "openURL($url)"}]} {
        # Now try a new Mozilla process:
        catch {exec $::auto_execs(iceweasel) $url &}
      }
    } elseif {[file executable [auto_execok mozilla]]} {
      # First, try -remote mode:
      if {[catch {exec $::auto_execs(mozilla) -remote "openURL($url)"}]} {
        # Now try a new Mozilla process:
        catch {exec $::auto_execs(mozilla) $url &}
      }
    } elseif {[file executable [auto_execok www-browser]]} {
      # Now try a new Mozilla process:
      catch {exec $::auto_execs(www-browser) $url &}
    } elseif {[file executable [auto_execok netscape]]} {
      # OK, no Mozilla (poor user) so try Netscape (yuck):
      # First, try -remote mode to avoid starting a new netscape process:
      if {[catch {exec $::auto_execs(netscape) -raise -remote "openURL($url)"}]} {
        # Now just try starting a new netscape process:
        catch {exec $::auto_execs(netscape) $url &}
      }
    } else {
      foreach executable {iexplorer opera lynx w3m links epiphan galeon
        konqueror mosaic amaya browsex elinks} {
        set executable [auto_execok $executable]
        if [string length $executable] {
          # Is there any need to give options to these browsers? how?
          catch {exec $executable $url &}
          break
        }
      }
    }
  }
  unbusyCursor .
}

proc ::htext::showVar { w pos } {
    set tag [lsearch -inline [$w tag names $pos] var*]
    if { $tag ne "" && [$w tag cget $tag -elide]} {
        ::htext::toggleHideVar $w [string range $tag 3 end]
    }
}

proc ::htext::resetToggleVar { w hideVar} {
    if {![info exists ::htext::hideVarValue($w)]} {
        set ::htext::hideVarValue($w) {}
    }
    set i [llength $::htext::hideVarValue($w)]
    while { $i > 0 } {
        incr i -1
        if {$i >= 0 && $i < [llength $::htext::hideVarValue($w)]} {
            toggleHideVar $w $i $hideVar
        }
    }
}

proc ::htext::toggleHideVar { w n {hv ""}} {
    if {[catch {$w tag nextrange toggle$n 1.0} range]} {
        return
    }
    lassign $range start end
    if {$start eq "" || $end eq ""} {
        return
    }
    if { $hv eq "" } {
        if {[catch {$w tag cget var$n -elide} elideVal]} {
            return
        }
        set hv [expr - $elideVal + 1]
    }
    $w tag configure var$n -elide $hv
    $w configure -state normal
    if { $hv } {
        $w replace $start $end " \[+\] "
    } else {
        $w replace $start $end " \[-\] "
    }
    $w tag configure var$n -elide $hv
    $w tag add toggle$n $start $end
    $w configure -state disabled
    if {![info exists ::htext::hideVarValue($w)]} {
        set ::htext::hideVarValue($w) {}
    }
    set ::htext::hideVarValue($w) [lreplace $::htext::hideVarValue($w) $n $n $hv]
}
