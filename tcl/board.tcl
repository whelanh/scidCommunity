# board.tcl: part of Scid
# Copyright (C) 2001-2003 Shane Hudson. All rights reserved.
# Copyright (C) 2014-2021 Fulvio Benini
# Copyright (C) 2021 Uwe Klimmek

# letterToPiece
#    Array that maps piece letters to their two-character value.
#
array set ::board::letterToPiece [list \
    "R" wr "r" br "N" wn "n" bn "B" wb "b" bb \
    "Q" wq "q" bq "K" wk "k" bk "P" wp "p" bp "." e \
    ]

# List of color schemes: each sublist contains a reference name (not used),
# then lite, dark, highcolor, bestcolor, white, black, w border, b border.
#
set colorSchemes {
  { "Blue-white" "#f3f3f3" "#7389b6" "#f3f484" "#b8cbf8" "#ffffff" "#000000" "#000000" "#ffffff" }
  { "Green-Yellow" "#e0d070" "#70a070" "#b0d0e0" "#bebebe" }
  { "Brown" "#d0c0a0" "#a08050" "#b0d0e0" "#bebebe" }
  { "Blue-ish" "#d0e0d0" "#80a0a0" "#b0d0e0" "#f0f0a0" }
  { "M. Thomas" "#e0d8b8" "#047c24" "#1c80e0" "#fe0000" }
  { "KM. Skontorp" "#ffdb86" "#ffa200" "#b0d0e0" "#bebebe" }
}
array set newColors {}

# calculate an average of the colors from a graphic file
proc avgImgColor { file } {
    set i 0; set r 0; set g 0; set b 0
    set textureSize [image height $file]
    for { set p 2 } { $p < $textureSize } {incr p 4; incr i } {
        lassign [$file get $p $p] r1 g1 b1
        incr r $r1
        incr g $g1
        incr b $b1
    }
    set r [expr int(($r) / $i)]
    set g [expr int(($g) / $i)]
    set b [expr int(($b) / $i)]
    return [ format "#%02x%02x%02x" $r $g $b ]
}

proc SetBoardTextures {} {
  global boardfile_dark boardfile_lite
  # handle cases of old configuration files
  image create photo bgl20 -height 20 -width 20
  image create photo bgd20 -height 20 -width 20
  if { [ catch { bgl20 copy $boardfile_lite -from 0 0 20 20 ; bgd20 copy $boardfile_dark -from 0 0 20 20 } ] } {
    set boardfile_dark emptySquare
    set boardfile_lite emptySquare
    bgl20 copy $boardfile_lite -from 0 0 20 20
    bgd20 copy $boardfile_dark -from 0 0 20 20
  }

  set textureSize "[image height $boardfile_lite].0"
  foreach size $::boardSizes {
    # create lite and dark squares
    image create photo bgl$size -width $size -height $size
    image create photo bgd$size -width $size -height $size
    set z [expr int (ceil ($size / $textureSize))]
    bgl$size copy $boardfile_lite -zoom $z
    bgd$size copy $boardfile_dark -zoom $z
  }
}

# pieceSheets:
#   The piece sheets of a set, as a dict of board square size -> image file.
#   A sheet is a row of 12 pieces, and the number that ends its file name
#   (name_60.png) is the square size it is for. The pieces may be drawn smaller
#   than that: a set that looks too large on the board gets sheets named for a
#   larger square, not a special case in the code. The size of a file with no
#   number in its name is the width of its pieces.
#
proc pieceSheets {font} {
	set sheets {}
	set dname [file join $::scidImgDir pieces $font]
	foreach fname [glob -nocomplain -directory $dname *.png *.gif] {
		if {![regexp {_0*([1-9]\d*)\.[^.]+$} [file tail $fname] -> size]} {
			if {[catch {image create photo tmpPieces -file $fname}]} { continue }
			set size [expr {[image width tmpPieces] / 12}]
			image delete tmpPieces
		}
		dict set sheets $size $fname
	}
	return $sheets
}

# loadPieceSheet:
#   Create the piece images (wp$size ... bk$size) and the empty square e$size
#   from the sheet $fname. Returns 0 if the file is not a readable image.
#
proc loadPieceSheet {fname size} {
	if {[catch {image create photo tmpPieces -file $fname}]} { return 0 }
	set width [expr {[image width tmpPieces] / 12}]
	set height [image height tmpPieces]
	catch { image delete e$size }
	image create photo e$size -width $width -height $height
	set x 0
	foreach p {wp wn wb wr wq wk bp bn bb br bq bk} {
		catch { image delete $p$size }
		image create photo $p$size -width $width -height $height
		$p$size copy tmpPieces -from $x 0 [expr {$x + $width}] $height
		incr x $width
	}
	image delete tmpPieces
	return 1
}

# setPieceFont:
#   Given a piece font name, resets all piece images in all
#   available board sizes to that font.
#
proc setPieceFont {font} {
	if {[info exists ::boardSizes]} {
		foreach size $::boardSizes {
			catch { image delete e$size }
			foreach p {wp wn wb wr wq wk bp bn bb br bq bk} {
				catch { image delete $p$size }
			}
		}
	}
	set ::boardSizes {}
	dict for {size fname} [pieceSheets $font] {
		if {[loadPieceSheet $fname $size]} { lappend ::boardSizes $size }
	}
	if {[llength $::boardSizes] == 0 && $::boardStyle != "Merida"} {
		set ::boardStyle "Merida"
		setPieceFont "$::boardStyle"
		return
	}
	set ::boardSizes [lsort -integer $::boardSizes]
	# The captured pieces (::board::addMaterial) are always drawn at size 20. A
	# set without that sheet borrows the one of the default set; it is not
	# added to boardSizes, because a board must not mix two sets.
	if {20 ni $::boardSizes} {
		set sheets [pieceSheets "Neo-Wood"]
		if {[dict exists $sheets 20]} { loadPieceSheet [dict get $sheets 20] 20 }
	}
	foreach size $::boardSizes {
		if {$size >= $::boardSize} { break }
	}
	set ::boardSize $size
	SetBoardTextures
}

# chooseBoardTextures:
#   Dialog for selecting board textures.
#
proc chooseBoardTextures {i} {
  global boardfile_dark boardfile_lite

  set prefix [lindex $::textureSquare $i]
  set boardfile_dark ${prefix}-d
  set boardfile_lite ${prefix}-l
  SetBoardTextures
  # create colors for coords on the board
  # use variable lite and dark from colorschemes
  set ::squareColor_lite [::avgImgColor $boardfile_lite]
  set ::squareColor_dark [::avgImgColor $boardfile_dark]
  ::board::innercoords .main.board
  updateBoard
}

proc updateBoardColors { w {choice -1}} {
  global squareColor_lite squareColor_dark highcolor bestcolor
  global colorSchemes newColors
  set colors {squareColor_lite squareColor_dark highcolor bestcolor}
  # A built-in preset replaces the pending colours and any board texture:
  if {$choice >= 0} {
    set list [lindex $colorSchemes $choice]
    return [::board::applyColorPreset $w {*}[lrange $list 1 4]]
  }
  set nlite $newColors(squareColor_lite)
  set ndark $newColors(squareColor_dark)

  foreach i {wr bn wb bq wk bp} {
    $w.bd.$i configure -background $ndark
  }
  foreach i {br wn bb wq bk wp} {
    $w.bd.$i configure -background $nlite
  }
  $w.bd.bb configure -background $newColors(highcolor)
  $w.bd.wk configure -background $newColors(bestcolor)
  foreach i $colors {
    $w.select.b$i configure -background $newColors($i)
  }

  foreach i {squareColor_lite squareColor_dark highcolor bestcolor} {
    set $i $newColors($i)
  }
  foreach i {0 1 2 3} {
    set c $w.border.c$i
    $c itemconfigure dark -fill $squareColor_dark -outline $squareColor_dark
    $c itemconfigure lite -fill $squareColor_lite -outline $squareColor_lite
  }
  foreach i {0 1 2 3 4} {
    set c $w.coords.c$i
    $c itemconfigure dark -fill $squareColor_dark -outline $squareColor_dark
    $c itemconfigure lite -fill $squareColor_lite -outline $squareColor_lite
  }
  ::board::innercoords .main.board
  updateBoard
  return
}

# applyBoardColor:
#   Applies a color chosen for one of the board colors. Picking a light or
#   dark square color switches the board to solid colors by removing the
#   texture image, which would otherwise cover the fill color.
#
proc applyBoardColor { w c hex } {
  global newColors
  set newColors($c) $hex
  if {$c eq "squareColor_lite" || $c eq "squareColor_dark"} {
    set ::boardfile_dark emptySquare
    set ::boardfile_lite emptySquare
    ::SetBoardTextures
  }
  updateBoardColors $w
}

# chooseBoardColorFromScreen:
#   Eyedropper helper: let the user pick a color from anywhere on the screen
#   and apply it to one of the board colors.
#
proc chooseBoardColorFromScreen { w c } {
  set hex ""
  if {[catch { ::colorPicker::pick $w } hex]} {
    tk_messageBox -parent [winfo toplevel $w] -title scidCommunity -icon info \
      -message $hex
    return
  }
  if {$hex ne ""} {
    applyBoardColor $w $c $hex
  }
}

# ::board::normalizeColor:
#   Return a canonical form of a colour so that two spellings compare equal.
#   Colours picked by the chooser or the eyedropper are already #rrggbb, but
#   hand-edited options.dat files may contain names or #rgb shorthand.
#
proc ::board::normalizeColor {c} {
  set c [string tolower [string trim $c]]
  if {[regexp {^#([0-9a-f])([0-9a-f])([0-9a-f])$} $c -> r g b]} {
    return "#$r$r$g$g$b$b"
  }
  if {[regexp {^#[0-9a-f]{6}$} $c]} { return $c }
  if {[catch {lassign [winfo rgb . $c] r g b}]} { return $c }
  return [format "#%02x%02x%02x" [expr {$r / 257}] [expr {$g / 257}] [expr {$b / 257}]]
}

# ::board::isValidColor:
#   True if Tk can parse the colour. Saved presets come from a text options
#   file that can be hand-edited, and an unparseable value must not abort
#   construction of the preferences dialog.
#
proc ::board::isValidColor {c} {
  return [expr {![catch {winfo rgb . $c}]}]
}

# ::board::presetPreviewSize:
#   The square size used by the preset swatches in the preferences dialog.
#
proc ::board::presetPreviewSize {} {
  foreach psize $::boardSizes {
    if {$psize >= 40} { break }
  }
  return $psize
}

# ::board::applyColorPreset:
#   Apply a solid-colour preset (lite, dark, selected, suggested) to the board
#   and to the preferences dialog. A solid preset removes any board texture.
#
proc ::board::applyColorPreset {w lite dark high best} {
  global newColors
  set newColors(squareColor_lite) $lite
  set newColors(squareColor_dark) $dark
  set newColors(highcolor) $high
  set newColors(bestcolor) $best

  set ::boardfile_dark emptySquare
  set ::boardfile_lite emptySquare
  ::SetBoardTextures
  updateBoardColors $w
}

# ::board::drawColorPresets:
#   Draw (or redraw) the row of solid-colour presets. Built-in schemes come
#   first and cannot be removed; saved schemes follow, each with a remove
#   button. Called again after saving or removing a preset.
#
proc ::board::drawColorPresets {w} {
  global colorSchemes
  set psize [::board::presetPreviewSize]
  set f $w.preset
  foreach child [winfo children $f] {
    destroy $child
  }

  set count 0
  foreach list $colorSchemes {
    set pf $f.p$count
    pack [ttk::frame $pf] -side left -padx 5
    ttk::label $pf.blite -image bp$psize -background [lindex $list 1]
    ttk::label $pf.bdark -image bp$psize -background [lindex $list 2]
    ttk::label $pf.wlite -image wp$psize -background [lindex $list 1]
    ttk::label $pf.wdark -image wp$psize -background [lindex $list 2]
    ttk::button $pf.select -text [expr {$count + 1}] \
        -command [list updateBoardColors $w $count]
    foreach lbl {blite bdark wlite wdark} {
      ::bind $pf.$lbl <1> [list $pf.select invoke]
    }
    grid $pf.blite -row 0 -column 0 -sticky e
    grid $pf.bdark -row 0 -column 1 -sticky w
    grid $pf.wlite -row 1 -column 1 -sticky w
    grid $pf.wdark -row 1 -column 0 -sticky e
    grid $pf.select -row 2 -column 0 -columnspan 2
    incr count
  }

  set firstSaved [expr {[llength $colorSchemes] + 1}]
  set index 0
  foreach scheme $::userColorSchemes {
    if {[llength $scheme] != 4} {
      incr index
      continue
    }
    lassign $scheme lite dark high best
    if {![::board::isValidColor $lite] || ![::board::isValidColor $dark] ||
        ![::board::isValidColor $high] || ![::board::isValidColor $best]} {
      # Keep the original index so the remove buttons of the remaining saved
      # presets still point at the right entry.
      incr index
      continue
    }
    set pf $f.u$index
    pack [ttk::frame $pf] -side left -padx 5
    ttk::label $pf.blite -image bp$psize -background $lite
    ttk::label $pf.bdark -image bp$psize -background $dark
    ttk::label $pf.wlite -image wp$psize -background $lite
    ttk::label $pf.wdark -image wp$psize -background $dark
    ttk::button $pf.select -text [expr {$firstSaved + $index}] \
        -command [list ::board::applyUserColorScheme $w $index]
    ttk::button $pf.del -text "\u00d7" -width 2 -takefocus 0 \
        -command [list ::board::removeUserColorScheme $w $index]
    ::utils::tooltip::Set $pf.del [tr RemoveSavedColor]
    foreach lbl {blite bdark wlite wdark} {
      ::bind $pf.$lbl <1> [list $pf.select invoke]
    }
    grid $pf.blite -row 0 -column 0 -sticky e
    grid $pf.bdark -row 0 -column 1 -sticky w
    grid $pf.wlite -row 1 -column 1 -sticky w
    grid $pf.wdark -row 1 -column 0 -sticky e
    grid $pf.select -row 2 -column 0 -sticky we
    grid $pf.del -row 2 -column 1
    incr index
  }
}

# ::board::persistColorPresets:
#   Write only ::userColorSchemes to the options file. The Save button and
#   the remove buttons are expected to survive a restart even when options
#   auto-save is disabled, without persisting unrelated preference changes.
#
proc ::board::persistColorPresets {} {
  catch {options.writeVar ::userColorSchemes}
}

# ::board::applyUserColorScheme:
#   Apply one of the user's saved solid-colour presets.
#
proc ::board::applyUserColorScheme {w index} {
  if {$index < 0 || $index >= [llength $::userColorSchemes]} { return }
  set scheme [lindex $::userColorSchemes $index]
  if {[llength $scheme] != 4} { return }
  ::board::applyColorPreset $w {*}$scheme
}

# ::board::removeUserColorScheme:
#   Delete one saved solid-colour preset, redraw the row and persist the
#   change immediately.
#
proc ::board::removeUserColorScheme {w index} {
  if {$index < 0 || $index >= [llength $::userColorSchemes]} { return }
  set ::userColorSchemes [lreplace $::userColorSchemes $index $index]
  ::board::drawColorPresets $w
  ::board::persistColorPresets
}

# ::board::saveCurrentColors:
#   Add the colours currently selected in the preferences dialog to the saved
#   presets. An identical preset - built-in or saved - is not added twice.
#
proc ::board::saveCurrentColors {w} {
  global newColors colorSchemes
  set scheme [list \
    [::board::normalizeColor $newColors(squareColor_lite)] \
    [::board::normalizeColor $newColors(squareColor_dark)] \
    [::board::normalizeColor $newColors(highcolor)] \
    [::board::normalizeColor $newColors(bestcolor)]]

  set number 0
  foreach preset $colorSchemes {
    incr number
    set builtin [lmap c [lrange $preset 1 4] { ::board::normalizeColor $c }]
    if {$scheme eq $builtin} {
      tk_messageBox -parent [winfo toplevel $w] -title scidCommunity \
          -icon info -message [format [tr ColorPresetExists] $number]
      return
    }
  }

  set index 0
  foreach preset $::userColorSchemes {
    incr index
    set saved [lmap c $preset { ::board::normalizeColor $c }]
    if {$scheme eq $saved} {
      tk_messageBox -parent [winfo toplevel $w] -title scidCommunity \
          -icon info -message [format [tr ColorPresetExists] [expr {$number + $index}]]
      return
    }
  }

  lappend ::userColorSchemes $scheme
  ::board::drawColorPresets $w
  ::board::persistColorPresets
}

# chooseBoardColors:
#   Dialog for selecting board colors.
#   Frame for this dialog is generated by preferences dialog
#
proc chooseBoardColors { w {choice -1}} {
  global squareColor_lite squareColor_dark highcolor bestcolor
  global colorSchemes newColors

  set colors {squareColor_lite squareColor_dark highcolor bestcolor}

  foreach i $colors { set newColors($i) [set $i] }
  set bd $w.bd
  pack [ttk::frame $bd] -side top -expand 1 -anchor w
  addHorizontalRule $w
  pack [ttk::frame $w.select] -side top -fill x -padx 5
  addHorizontalRule $w
  pack [ttk::frame $w.preset] -side top -fill x
  pack [ttk::frame $w.texture] -side top -fill x -pady 2
  addHorizontalRule $w
  pack [ttk::frame $w.coords] -side top -fill x -pady 4
  addHorizontalRule $w
  pack [ttk::frame $w.border] -side top -anchor w -pady { 4 0 }

  foreach psize $::boardSizes {
    if {$psize >= 40} { break }
  }
  set column 0
  foreach j {r n b q k p} {
    ttk::label $bd.w$j -image w${j}$psize
    ttk::label $bd.b$j -image b${j}$psize
    grid $bd.b$j -row 0 -column $column
    grid $bd.w$j -row 1 -column $column
    incr column
  }
  ttk::frame $bd.p
  ttk::label $bd.p.lb -text [tr OptionsBoardPieces]
  ttk::combobox $bd.p.pieces -width 12 -textvar ::boardStyle -values $::boardStyles
  bind $bd.p.pieces <<ComboboxSelected>> { setPieceFont $::boardStyle; ::board::resize .main.board $::boardSize; ::resizeMainBoard; updateBoard }
  ttk::frame $bd.s
  ttk::label $bd.s.lb -text [tr OptionsBoardSize]
  ttk::checkbutton $bd.s.auto -text "Auto" -variable ::autoResizeBoard -command "::resizeMainBoard"
  ttk::combobox $bd.s.size -width 4 -textvar ::boardSize  -values $::boardSizes
  bind $bd.s.size <<ComboboxSelected>> { ::board::resize .main.board $::boardSize }
  pack $bd.p.lb $bd.p.pieces -side left -anchor w -padx 5
  pack $bd.s.lb $bd.s.auto $bd.s.size -side left -anchor w -padx 5
  ttk::label $bd.empty -text "  "
  grid $bd.empty -row 0 -column 7
  grid $bd.p -row 0 -column 8
  grid $bd.s -row 1 -column 8

  set f $w.select
  foreach row {0 1 0 1} column {0 0 4 4} c {
    squareColor_lite squareColor_dark highcolor bestcolor
  } n {
    LightSquares DarkSquares SelectedSquares SuggestedSquares
  } {
    button $f.b$c -image e20 -background [set $c] -command "
    set x \[ tk_chooseColor -initialcolor \$newColors($c) -title scidCommunity \]
    if {\$x != \"\"} { applyBoardColor $w $c \$x}
    "
    ttk::label $f.l$c -text "$::tr($n)  "
    ttk::button $f.pick$c -text "\u2316" -width 2 -takefocus 0 \
      -command "chooseBoardColorFromScreen $w $c"
    ::utils::tooltip::Set $f.pick$c "$::tr(PickColorFromScreen)"
    grid $f.b$c -row $row -column $column
    grid $f.l$c -row $row -column [expr {$column + 1} ] -sticky w
    grid $f.pick$c -row $row -column [expr {$column + 2} ] -padx {2 8}
  }

  # Save the current four colours as a reusable preset (duplicates ignored).
  ttk::button $f.save -text [tr SaveCurrentColors] \
      -command [list ::board::saveCurrentColors $w]
  ::utils::tooltip::Set $f.save [tr SaveCurrentColorsHint]
  grid $f.save -row 2 -column 0 -columnspan 7 -sticky w -pady {4 0}

  # Border width option:
  set f $w.border
  foreach i {0 1 2 3} {
    if {$i != 0} { pack [ttk::frame $f.gap$i -width 20] -side left -padx 1 }
    set b $f.b$i
    ttk::radiobutton $b -text "$i:" -variable ::borderwidth -value $i -command "set ::borderwidth $i; ::board::border .main.board $i; updateBoard"
    set c $f.c$i
    canvas $c -height $psize -width $psize -background black
    $c create rectangle 0 0 [expr {20 - $i}] [expr {20 - $i}] -tag dark
    $c create rectangle [expr {20 + $i}] [expr {20 + $i}] $psize $psize -tag dark
    $c create rectangle 0 [expr {20 + $i}] [expr 20 - $i] $psize -tag lite
    $c create rectangle [expr {20 + $i}] 0 $psize [expr {20 - $i}] -tag lite
    pack $b $c -side left -padx 1
    bind $c <Button-1> "set ::borderwidth $i; ::board::border .main.board $i; updateBoard"
  }

  # Coords option:
  set f $w.coords
  # bl: border left, bt: border top, ssi: squaresize
  set slist [list 0 0 20 8 0 16 8 8 12 8 0 20 8 0 20]
  foreach i {0 1 2 3 4} {bl bt ssi} $slist {
    if {$i != 0} { pack [ttk::frame $f.gap$i -width 20] -side left -padx 1 }
    set b $f.b$i
    set fcom "set ::boardCoords $i
              ::board::coords .main.board $i
              ::board::resize .main.board redraw"
    ttk::radiobutton $b -text "$i:" -variable ::boardCoords -value $i -command $fcom
    set c $f.c$i
    canvas $c -height $psize -width $psize -background white
    if { $i >= 3 } {
        set x0 0
        set y0 0
    } else {
        set x0 [expr $bl]
        set y0 [expr $bt]
    }
    set x1 [expr $x0 + $ssi]
    set y1 [expr $y0 + $ssi]
    set x2 [expr $x1 + $ssi]
    set y2 [expr $y1 + $ssi]
    $c create rectangle $x0 $y0 $x1 $y1 -tag dark
    $c create rectangle $x1 $y1 $x2 $y2 -tag dark
    $c create rectangle $x0 $y1 $x1 $y2 -tag lite
    $c create rectangle $x1 $y0 $x2 $y1 -tag lite
    if { $i > 0 } {
        foreach { x y co } { 4 30 1 4 10 2 14 36 a 28 36 b } {
            $c create text $x $y -text $co -fill black -font font_Small
        }
        if { $i == 2 || $i == 4 } {
            foreach { x y co } { 38 30 1 38 10 2 14 4 a 28 4 b } {
                $c create text $x $y -text $co -fill black -font font_Small
            }
        }
    }
    pack $b $c -side left -padx 1
    bind $c <Button-1> $fcom
  }

  ::board::drawColorPresets $w

  #########################################################
  set f $w.texture
  set count 0
  set row 0
  set col 0
  foreach tex $::textureSquare {
    set f $w.texture.p$count
    grid [ ttk::frame $f ] -row $row -column $col -padx 5
    canvas $f.c -width [expr $psize*2] -height [expr $psize*2] -background red
    $f.c create image 0 0 -image ${tex}-l -anchor nw
    $f.c create image $psize 0 -image ${tex}-d -anchor nw
    $f.c create image 0 $psize -image ${tex}-d -anchor nw
    $f.c create image $psize $psize -image ${tex}-l -anchor nw

    $f.c create image 0 0 -image bp$psize -anchor nw
    $f.c create image $psize 0 -image wp$psize -anchor nw
    $f.c create image 0 $psize -image wp$psize -anchor nw
    $f.c create image $psize $psize -image bp$psize -anchor nw
    ttk::button $f.select -text [expr {$count + 1}] -command "chooseBoardTextures $count"
    bind $f.c <1> "chooseBoardTextures $count"
    pack $f.c $f.select -side top

    incr count
    incr col
    if {$col > 5} { set col 0 ; incr row }
  }
  updateBoardColors $w
}

namespace eval ::board {

  namespace export sq

  # List of square names in order; used by sq procedure.
  variable squareIndex [list a1 b1 c1 d1 e1 f1 g1 h1 a2 b2 c2 d2 e2 f2 g2 h2 \
      a3 b3 c3 d3 e3 f3 g3 h3 a4 b4 c4 d4 e4 f4 g4 h4 \
      a5 b5 c5 d5 e5 f5 g5 h5 a6 b6 c6 d6 e6 f6 g6 h6 \
      a7 b7 c7 d7 e7 f7 g7 h7 a8 b8 c8 d8 e8 f8 g8 h8]
}

# ::board::sq:
#    Given a square name, returns its index as used in board
#    representations, or -1 if the square name is invalid.
#    Examples: [sq h8] == 63; [sq a1] = 0; [sq notASquare] = -1.
#
proc ::board::sq {sqname} {
  variable squareIndex
  return [lsearch -exact $squareIndex $sqname]
}

# ::board::san --
#
#	Convert a square number (0-63) used in board representations
#	to the SAN square name (a1, a2, ..., h8).
#
# Arguments:
#	sqno	square number 0-63.
# Results:
#	Returns square name "a1"-"h8".
#
proc ::board::san {sqno} {
  if {($sqno < 0) || ($sqno > 63)} { return }
  return [format %c%c \
      [expr {($sqno % 8) + [scan a %c]}] \
      [expr {($sqno / 8) + [scan 1 %c]}]]

}

# Show a pop-up board.
# The board will be shown centered at xc and above yc.
# If there is not enough space, or above is false, it will be shown below (yc + h_offset)
proc ::board::popup {w positionLongStr xc yc {h_offset 20} {above true} {flip -1}} {
    set psize 30
    if {$psize > $::boardSize} { set psize $::boardSize }

    if {! [winfo exists $w]} {
        toplevel $w
        wm overrideredirect $w 1
        ::board::new $w.bd $psize
        grid $w.bd
        ::update idletasks
        # Check if it was destroyed during the idletasks
        if {! [winfo exists $w]} { return }
    }

    lassign $positionLongStr pos lastmove
    ::board::update $w.bd $pos

    if {$lastmove ne ""} {
      ::board::lastMoveHighlight $w.bd $lastmove
    }
    
    if {$flip != -1} {
        ::board::flipAuto $w.bd $flip
    }

    # Make sure the popup window can fit on the screen:
    set screen_w [winfo vrootwidth $w]
    set screen_h [winfo vrootheight $w]
    set top_y [winfo rooty .]
    set dx [winfo reqwidth $w]
    set dy [winfo reqheight $w]
    set xc [expr {max(0, $xc - int($dx / 2))}]
    set xc [expr {min($xc, $screen_w - $dx)}]
    if {$yc < $dy + $top_y} { set above false }
    if {$yc + $dy > $screen_h} { set above true }
    if {$above} { set yc [expr {max(0, $yc - $dy)}] } { incr yc $h_offset }
    wm geometry $w "+$xc+$yc"
}

# ::board::new
#   Creates a new board in the specified frame.
#
proc ::board::new {w {psize 40} } {
  if {[winfo exists $w]} { return }

  foreach size $::boardSizes {
    if {$size >= $psize} { break }
  }
  set psize $size

  set ::board::_size($w) $psize
  set ::board::_border($w) $::borderwidth
  set ::board::_coords($w) 4
  set ::board::_flip($w) 0
  set ::board::_data($w) [sc_pos board]
  set ::board::_showMarks($w) 0
  set ::board::_hideMarks($w) 0
  unset -nocomplain ::board::_bestmoves($w)
  set ::board::_mark($w) {}
  set ::board::_drag($w) -1
  set ::board::_showmat($w) 0
  set ::board::_evalbarShow($w) 0
  set ::board::_evalbarMaxScore($w) [::board::evalBarRangeValue $::board::evalBarRange]
  set ::board::_evalbarScore($w) 0
  set ::board::_evalbarText($w) ""
  set ::board::_evalbarHeight($w) 0
  set ::board::_evalbarWidth($w) 0
  set ::board::_evalbarScale($w) 1
  set ::board::_poffset($w) 0

  set border $::board::_border($w)
  set bsize [expr {$psize * 8 + $border * 9} ]

  ttk::frame $w -class Board
  canvas $w.bd -width $bsize -height $bsize -cursor crosshair -borderwidth 0 -highlightthickness 0
  ::applyThemeColor_background $w.bd
  catch { grid anchor $w center }

  set startrow 5
  grid $w.bd -row [expr $startrow +1] -column 3 -rowspan 8 -columnspan 8
  set bd $w.bd

  # Create empty board:
  for {set i 0} {$i < 64} {incr i} {
    set xi [expr {$i % 8} ]
    set yi [expr {int($i/8)} ]
    set x1 [expr {$xi * ($psize + $border) + $border } ]
    set y1 [expr {(7 - $yi) * ($psize + $border) + $border } ]
    set x2 [expr {$x1 + $psize }]
    set y2 [expr {$y1 + $psize }]

    $bd create rectangle $x1 $y1 $x2 $y2 -tag sq$i -outline ""
  }

  ::board::calcSize $w $psize

  # Set up coordinate labels:
  for {set i 1} {$i <= 8} {incr i} {
    ttk::label $w.lrank$i -text [expr {9 - $i}]
    grid $w.lrank$i -row [expr $startrow + $i] -column 2 -sticky e -padx 5
    ttk::label $w.rrank$i -text [expr {9 - $i}]
    grid $w.rrank$i -row [expr $startrow + $i] -column 11 -sticky w -padx 5
  }
  foreach i {1 2 3 4 5 6 7 8} file {a b c d e f g h} {
    ttk::label $w.tfile$file -text $file
    grid $w.tfile$file -row $startrow -column [expr $i + 2] -sticky s
    ttk::label $w.bfile$file -text $file
    grid $w.bfile$file -row [expr $startrow + 9] -column [expr $i + 2] -sticky n
  }

  canvas $w.score -width 8 -cursor hand2
  grid $w.score -row 6 -column 12 -rowspan 8 -sticky ew
  grid remove $w.score

  ::board::coords $w
  ::board::update $w
  return $w
}

proc ::board::updateFlag { w name col} {
    if { [string index $col 0] == "w" } {
        set col "W"
    } elseif { [string index $col 0] == "b" } {
        set col "B" } else { return }
    $w.player${col}.name configure -image "" -compound none
    if { $name eq "" } { return }
    if {[catch {sc_name info -htext $name} pinfo]} { set pinfo ""}
    set found [string first " \[" $pinfo]
    set country ""
    if { $found > 0 } {
        set countryID [string range $pinfo [expr $found - 3] [expr $found - 1]]
        $w.player${col}.name configure -image [getFlagImage $countryID] -compound left
    }
}

# The player name bars take their side's colour: White's bar is cream with
# dark text, Black's bar is black with light text.  Each bar then contrasts
# with the enemy pieces drawn on it (black pieces on White's bar, white pieces
# on Black's bar), so the captured pieces need no chip or theme lookup.
#
# The styles are written once per theme, not per bar: configuring a style while
# windows are on screen makes ttk invalidate every widget and repaint the app.
# A style's settings belong to the theme, so a theme change writes them again.
proc ::board::configurePlayerBarStyles {} {
  set theme ""
  catch { set theme [ttk::style theme use] }
  if {[info exists ::board::playerBarStyle_] && $::board::playerBarStyle_ eq $theme} {
    return
  }
  ttk::style configure BoardPlayerW.TLabel -background #EAE0C8 -foreground #1a1a1a
  ttk::style configure BoardPlayerB.TLabel -background black -foreground #f2f2f2
  set ::board::playerBarStyle_ $theme
}

proc ::board::addNamesBar {w {varname}} {
  ::board::configurePlayerBarStyles

  ttk::frame $w.playerW -style BoardPlayerW.TLabel
  canvas $w.playerW.tomove -borderwidth 0 -highlightthickness 0 -width 9 -height 9 -background #EAE0C8
  ttk::label $w.playerW.name -textvariable ${varname}(nameW) -font font_SmallBold -style BoardPlayerW.TLabel
  ttk::label $w.playerW.elo -textvariable ${varname}(eloW) -font font_Small -style BoardPlayerW.TLabel
  ttk::label $w.playerW.clock -textvariable ${varname}(clockW) -font font_Regular -style BoardPlayerW.TLabel
  grid $w.playerW.name -row 0 -column 0 -sticky w
  grid $w.playerW.elo -row 0 -column 1 -sticky w
  grid $w.playerW.clock -row 0 -column 5 -sticky e
  grid $w.playerW.tomove -row 0 -column 6 -sticky w -padx 4
  grid columnconfigure $w.playerW 3 -weight 1
  grid $w.playerW -row 16 -column 3 -columnspan 8 -sticky news -pady 4

  ttk::frame $w.playerB -style BoardPlayerB.TLabel
  canvas $w.playerB.tomove -borderwidth 0 -highlightthickness 0 -width 9 -height 9 -background black
  ttk::label $w.playerB.name -textvariable ${varname}(nameB) -font font_SmallBold -style BoardPlayerB.TLabel
  ttk::label $w.playerB.elo -textvariable ${varname}(eloB) -font font_Small -style BoardPlayerB.TLabel
  ttk::label $w.playerB.clock -textvariable ${varname}(clockB) -font font_Regular -style BoardPlayerB.TLabel
  grid $w.playerB.name -row 0 -column 0 -sticky w
  grid $w.playerB.elo -row 0 -column 1 -sticky w
  grid $w.playerB.clock -row 0 -column 5 -sticky e
  grid $w.playerB.tomove -row 0 -column 6 -sticky w -padx 4
  grid columnconfigure $w.playerB 3 -weight 1
  grid $w.playerB -row 3 -column 3 -columnspan 8 -sticky news -pady 4

  # Plain canvas with the chrome off, like the to-move markers: ttk_canvas
  # applies the Treeview style's -borderwidth 1 (and reapplies it on a theme
  # change) on top of Tk's 1 px focus highlight, drawing a box around the
  # captured pieces.
  canvas $w.playerW.materialDiff -height 20 -width 0 -borderwidth 0 -highlightthickness 0 -background #EAE0C8
  grid $w.playerW.materialDiff -row 0 -column 3 -sticky e
  canvas $w.playerB.materialDiff -height 20 -width 0 -borderwidth 0 -highlightthickness 0 -background black
  grid $w.playerB.materialDiff -row 0 -column 3 -sticky e
  grid remove $w.playerW.materialDiff $w.playerB.materialDiff

  ttk::label $w.playerW.mval -textvariable ::board::_matValW($w) -style BoardPlayerW.TLabel -font font_Small
  ttk::label $w.playerB.mval -textvariable ::board::_matValB($w) -style BoardPlayerB.TLabel -font font_Small
  grid $w.playerW.mval -row 0 -column 4 -sticky news
  grid $w.playerB.mval -row 0 -column 4 -sticky news
}

proc ::board::InfoBarSmall {w} {
  set ::infoBarMode compact
  grid propagate $w.bar.info 0
  grid forget $w.bar.info
  grid $w.bar.prev -row 0 -column 1 -sticky news
  grid $w.bar.next -row 0 -column 2 -sticky news
  grid $w.bar.coords -row 0 -column 3 -sticky news
  grid $w.bar.material -row 0 -column 4 -sticky news
  grid $w.bar.score -row 0 -column 5 -sticky ews
  grid $w.bar.flip -row 0 -column 6 -sticky news
  grid $w.bar.marker -row 0 -column 7 -sticky news
  grid $w.bar.leavevar -row 0 -column 8 -sticky news
  grid $w.bar.back -row 0 -column 9 -sticky news
  grid $w.bar.forward -row 0 -column 10 -sticky news
  grid $w.bar.endvar -row 0 -column 11 -sticky news
  grid $w.bar -row 20 -column 0 -columnspan 13 -sticky n
  $w.bar.next configure -command "::board::InfoBarNormal $w; ::resizeMainBoard"
}

proc ::board::InfoBarNormal {w} {
  set ::infoBarMode normal
  grid propagate $w.bar.info 0
  grid $w.bar.info -in $w.bar -row 0 -column 0 -rowspan 2 -sticky news -padx {0 4}
  grid $w.bar.leavevar -row 0 -column 2 -sticky news
  grid $w.bar.back -row 0 -column 3 -sticky news
  grid $w.bar.forward -row 0 -column 4 -sticky news
  grid $w.bar.endvar -row 0 -column 5 -sticky news
  grid $w.bar.material -row 1 -column 3 -sticky news
  grid $w.bar.score -row 1 -column 4 -sticky ews
  grid $w.bar.marker -row 1 -column 2 -sticky news
  grid $w.bar.prev -row 0 -column 1 -sticky news
  grid $w.bar.next -row 1 -column 1 -sticky news
  grid $w.bar.flip -row 1 -column 5 -sticky news
  grid forget $w.bar.coords
  grid $w.bar -row 20 -column 0 -columnspan 13 -sticky news -pady {2 0}
  $w.bar.next configure -command "::board::InfoBarSmall $w; ::resizeMainBoard"
}

proc ::board::addInfoBar {w varname} {
  ttk::frame $w.bar
  ttk::frame $w.bar.info
  ttk_text $w.bar.info.t -style Toolbutton -height 2 -width 1 -wrap word
  autoscrollBars y $w.bar.info $w.bar.info.t
  $w.bar.info.t tag bind click <Any-Enter> "$w.bar.info.t configure -cursor hand2"
  $w.bar.info.t tag bind click <Any-Leave> "$w.bar.info.t configure -cursor {}"
  ttk::button $w.bar.leavevar -image ::icon::tb_start -style Toolbutton
  ttk::button $w.bar.back -image ::icon::tb_prev -style Toolbutton
  ttk::button $w.bar.forward -image ::icon::tb_next -style Toolbutton
  ttk::button $w.bar.endvar -image ::icon::tb_end -style Toolbutton
  set menu [::board::newToolBar_ $w $varname]
  ttk::button $w.bar.flip -image ::icon::tb_flip -command { toggleRotateBoard } -style Toolbutton
  # A checkbutton so the theme's selected look carries the shared state.
  ttk::checkbutton $w.bar.material -image ::icon::tb_material -style Toolbutton \
      -variable ::gameInfo(showMaterial) -onvalue 1 -offvalue 0 \
      -command { ::showMaterialChanged }
  ::utils::tooltip::Set $w.bar.flip "$::tr(FlipBoard)"
  ::utils::tooltip::Set $w.bar.material "$::tr(ShowHideMaterial)"
  ttk::button $w.bar.score -image ::icon::tb_score -style Toolbutton -command {
    set ::showEvalBar(.main) [::board::toggleEvalBar .main.board]
    unset -nocomplain ::mainEvalBarEngineID_
    ::board::updateEvalBar .main.board ""
    ::board::mark::DrawMultipleBestMoves .main.board {}
  }
  ::utils::tooltip::Set $w.bar.score "$::tr(ShowHideEvalBar)"
  ttk::button $w.bar.coords -image ::icon::tb_coords_small -style Toolbutton -command {
    set ::boardCoords [::board::coords .main.board]
    ::board::resize .main.board redraw
  }
  ::utils::tooltip::Set $w.bar.coords "$::tr(ShowHideCoords)"
  ttk::button $w.bar.prev -image ::icon::tb_player -command {::pinfo::playerInfo [sc_game info [sc_pos side]]} -style Toolbutton
  ttk::button $w.bar.next -image ::icon::tb_gameinfo -style Toolbutton
  ttk::button $w.bar.marker -image ::icon::tb_SelectMarker -command { ::selectMarker } -style Toolbutton
  ::utils::tooltip::Set $w.bar.marker "$::tr(SelectMarker)"
  if {[info exists ::infoBarMode] && $::infoBarMode eq "compact"} {
    ::board::InfoBarSmall $w
  } else {
    ::board::InfoBarNormal $w
  }
  grid columnconfigure $w.bar 1 -weight 0
  grid columnconfigure $w.bar 0 -weight 1
}

proc ::board::addInfo {{w} {msg} {tag ""}} {
  if {$msg eq ""} { return }
  $w.bar.info.t configure -state normal
  if {$tag eq ""} {
    $w.bar.info.t insert end "\n$msg"
  } else {
    $w.bar.info.t insert end "\n$msg" $tag
  }
  $w.bar.info.t configure -state disabled
}

proc ::board::setInfo {{w} {msg}} {
  $w.bar.info.t configure -state normal
  $w.bar.info.t delete 1.0 end
  foreach {elem tag} $msg {
    $w.bar.info.t insert end $elem $tag
  }
  $w.bar.info.t configure -state disabled
}

# Show an alert message in the infobar.
# If @e header is empty, append the message at the current infobar.
# With @e markup set, @e msg is the Comment Window's markup: its runs are
# inserted with their own colours instead of being shown as tags, and the
# text outside a span takes @e msgcolor.
proc ::board::setInfoAlert {{w} {header} {msg} {msgcolor} {cmd} {markup 0}} {
  if {$msgcolor eq "black" && [ttk::style theme use] in $::darkThemes} {
    set msgcolor [ttk::style lookup . -foreground "" black]
  }
  $w.bar.info.t configure -state normal
  if {$header ne ""} {
    $w.bar.info.t delete 1.0 end
    $w.bar.info.t insert end "$header " {header click}
  } else {
    $w.bar.info.t insert end "\n"
  }
  if {$markup} {
    ::windows::commenteditor::insertMarkup_ $w.bar.info.t $msg $msgcolor {click}
  } else {
    $w.bar.info.t insert end "$msg" {color click}
  }
  $w.bar.info.t configure -state disabled
  $w.bar.info.t tag configure color -foreground $msgcolor
  $w.bar.info.t tag bind click <ButtonRelease-1> [list apply {{cmd} {
    if {[winfo exists $cmd]} {
      after idle tk_popup $cmd %X [expr {-10 + %Y - [winfo reqheight $cmd]}]
    } else {
      after idle $cmd
    }
  }} $cmd]
}

set ::board::repeatCmd 400
proc ::board::setButtonCmd {{w} {button} {cmd}} {
  if {$cmd == ""} {
    $w.bar.$button configure -state disabled
  } else {
    $w.bar.$button configure -state normal
    ::bind $w.bar.$button <ButtonPress-1> "
      [list {*}[list $cmd]]
      set ::board::repeatCmd \[expr {int(\$::board::repeatCmd * 0.8)}]
      after \$::board::repeatCmd [list event generate $w.bar.$button <ButtonPress-1>]
    "
    ::bind $w.bar.$button <Any-Leave> "
      after cancel [list event generate $w.bar.$button <ButtonPress-1>]
      set ::board::repeatCmd 400
    "
    ::bind $w.bar.$button <ButtonRelease-1> "
      after cancel [list event generate $w.bar.$button <ButtonPress-1>]
      set ::board::repeatCmd 400
    "
  }
}

proc ::board::setButtonImg {{w} {button} {img}} {
  $w.bar.$button configure -image $img
}

# Associates fn with the specified evaluation bar's event.
proc ::board::bindEvalBar {w event fn} {
  ::bind $w.score $event $fn
}

proc ::board::toggleEvalBar {w} {
  set ::board::_evalbarShow($w) [expr {1 - $::board::_evalbarShow($w)}]
  if {$::board::_evalbarShow($w)} {
      grid $w.score
      ::board::drawEvalBar_ $w
  } else {
      grid remove $w.score
  }
  return $::board::_evalbarShow($w)
}

proc ::board::drawEvalBar_ { w } {
    if { ! $::board::_evalbarShow($w) } { return }
    set maxscore $::board::_evalbarMaxScore($w)
    set h [expr $::board::_size($w) * 8 + $::board::_border($w) * 6 - 2 ]
    set width 14

    $w.score delete nl barUp barDown
    $w.score configure -background grey50 -width [expr $width -2] -height $h \
        -borderwidth 1 -highlightthickness 0

    set colorUp grey7
    set colorDown grey94
    set ::board::_evalbarScale($w) [expr ($h + 2) / ($maxscore * -2.0)]
    if { $::board::_flip($w) } {
        set colorUp grey94
        set colorDown grey7
        set ::board::_evalbarScale($w) [expr $::board::_evalbarScale($w) * -1]
    }
    $w.score create rectangle 0 0 0 0 -tag barUp -width 0 -fill $colorUp
    $w.score create rectangle 0 0 0 0 -tag barDown -width 0 -fill $colorDown

    for { set i [expr 1 - $maxscore] } { $i < $maxscore } { incr i } {
        set h1 [expr $h / 2 + $i * $::board::_evalbarScale($w)]
        if { $i == 0 } {
            $w.score create rectangle 0 $h1 $width [expr $h1 + 2] -fill red -width 0 -tag nl
        } else {
            $w.score create line 0 $h1 $width $h1 -fill gray40 -tag nl
        }
    }
    set ::board::_evalbarHeight($w) $h
    set ::board::_evalbarWidth($w) $width
    ::board::updateEvalBar $w $::board::_evalbarScore($w) $::board::_evalbarText($w)
}

# The evaluation as the app writes a score: "+1.27" / "-0.45" / "0.00", or
# "+M12" / "-M5" for a mate. "" (no score) clears the text.
proc ::board::evalBarScoreText { score } {
    if { $score eq "" } { return "" }
    if { [regexp {^([+-])M([0-9]+)$} $score -> sign n] } {
        return "${sign}M$n"
    }
    if { [string is double -strict $score] } {
        return [format "%+.2f" $score]
    }
    return ""
}

# Parse the evaluation in a position comment for the eval bar, without the
# graph's clipping: returns {value text} where value is the pawn score (or the
# mate spelling) the bar geometry uses and text is the app's tooltip spelling
# (+M12 / -M5, or %+.2f). No score gives a pair of empty strings. Graph
# callers keep using getScorefromComment with their own maxY.
proc ::board::evalBarScoreFromComment { comment } {
    set eval ""
    regexp {.*?\[%eval\s*(.*?)\s*\].*} $comment -> eval
    if { $eval ne "" } {
        if { [string first "#" $eval] != -1 } {
            if { [regexp {#\s*([+-]?)([0-9]+)} $eval -> sign digits] } {
                if { $sign eq "-" } { return [list "-M$digits" "-M$digits"] }
                return [list "+M$digits" "+M$digits"]
            }
            return [list "" ""]
        }
        set score ""
        if { [scan $eval "%f" score] == 1 } {
            return [list $score [format "%+.2f" $score]]
        }
        return [list "" ""]
    }

    if { [regexp {:M\s*([+-]?)([0-9]+)} $comment -> sign digits] } {
        if { $sign eq "-" } { return [list "-M$digits" "-M$digits"] }
        return [list "+M$digits" "+M$digits"]
    }
    if { [regexp {([+-])M\s*([0-9]+)} $comment -> sign digits] } {
        if { $sign eq "-" } { return [list "-M$digits" "-M$digits"] }
        return [list "+M$digits" "+M$digits"]
    }

    set foundIndex [string first "+" $comment]
    if { $foundIndex < 0 } { set foundIndex [string first "-" $comment] }
    if { $foundIndex >= 0 } {
        set score ""
        if { [scan [string range $comment $foundIndex end] "%f" score] == 1 } {
            return [list $score [format "%+.2f" $score]]
        }
    }
    return [list "" ""]
}

# The value the bar geometry plots: a numeric score or a mate spelling as the
# end of the scale, clamped to the widget's range at draw time.
proc ::board::evalBarNumericScore { score maxscore } {
    if { [regexp {^([+-])M([0-9]+)$} $score -> sign n] } {
        return [expr {$sign eq "+" ? $maxscore : -$maxscore}]
    }
    if { ![string is double -strict $score] } { return "" }
    if { $score > $maxscore } { return $maxscore }
    if { $score < -$maxscore } { return [expr {-1 * $maxscore}] }
    return $score
}

# The eval-bar range is half the bar in pawns: a whole number 4-20. An unset or
# invalid value falls back to the default 4.
if { ![info exists ::board::evalBarRange] } {
    set ::board::evalBarRange 4
}
proc ::board::evalBarRangeValue { range } {
    if { ![string is integer -strict $range] } { return 4 }
    if { $range < 4 } { return 4 }
    if { $range > 20 } { return 20 }
    return $range
}
proc ::board::setEvalBarRange { range } {
    set ::board::evalBarRange [::board::evalBarRangeValue $range]
    foreach w [array names ::board::_evalbarMaxScore] {
        if { ![winfo exists $w] } { continue }
        set ::board::_evalbarMaxScore($w) $::board::evalBarRange
        if { $::board::_evalbarShow($w) } { ::board::drawEvalBar_ $w }
    }
    return $::board::evalBarRange
}

# Update the score bar (if it is visibile) to reflect the provided score.
# The score value is from white prospective. An empty "" value means no score.
# The optional scoreText is the tooltip spelling when the value has lost it
# (a comment's mate distance, or an engine's mate distance reduced to a
# number); omitted, the value's own spelling is used.
proc ::board::updateEvalBar { w score {scoreText ""} } {
    if { $score eq "" } {
        set scoreText ""
    } elseif { $scoreText eq "" } {
        set scoreText [::board::evalBarScoreText $score]
    }
    set ::board::_evalbarScore($w) $score
    set ::board::_evalbarText($w) $scoreText
    if { [winfo exists $w.score] } {
        ::utils::tooltip::Set $w.score $scoreText
    }
    if { ! $::board::_evalbarShow($w) } { return }

    if { $score eq "" } {
        $w.score coords barUp 0 0 0 0
        $w.score coords barDown 0 0 0 0
    } else {
        set width $::board::_evalbarWidth($w)
        set h $::board::_evalbarHeight($w)
        set plotted [::board::evalBarNumericScore $score $::board::_evalbarMaxScore($w)]
        if { $plotted eq "" } {
            $w.score coords barUp 0 0 0 0
            $w.score coords barDown 0 0 0 0
            return
        }

        set midY [expr $h / 2 + $plotted * $::board::_evalbarScale($w)]
        $w.score coords barUp 0 0 $width $midY
        $w.score coords barDown 0 $midY $width [expr $h + 1]
    }
}

proc ::board::updateToolBar_ {{menu} {varname} {mb ""} } {
  global "$varname"
  set i [$menu index end]
  while {$i >= 0} {
    set idx -1
    catch { set idx [lindex [$menu entryconfigure $i -image] 4] }
    if {[info exists "${varname}($idx)"] } {
      $menu entryconfigure $i -state normal -command "eval \$::${varname}($idx)"
    } else {
      catch { $menu entryconfigure $i -state disabled -command "" }
    }
    incr i -1
  }
  if {$mb != ""} {
    set x [winfo rootx $mb]
    set y [winfo rooty $mb]
    set bh [winfo height $mb]
    set mh [winfo reqheight $menu]
    if {$y >= $mh} { incr y -$mh } { incr y $bh }
    tk_popup $menu $x $y
  }
}

proc ::board::newToolBar_ {{w} {varname}} {
  global "$varname"

  set m [menu $w.menu_back]
  $m add command -label "  [tr BackToMainline]" -image tb_BD_BackToMainline -compound left
  $m add command -label "  [tr EditDelete]" -image tb_BD_VarDelete -compound left
  $m add command -label "  [tr LeaveVariant]" -image tb_BD_VarLeave -compound left
  $m add command -label "  [tr GameStart]" -image tb_BD_Start -compound left -accelerator "<home>"
  ::bind $w.bar.back <ButtonRelease-$::MB3> "::board::updateToolBar_ $m $varname %W"

  set m [menu $w.menu_forw]
  $m add command -label "  [tr GameEnd]" -image tb_BD_End -compound left -accelerator "<end>"
  ::bind $w.bar.forward <ButtonRelease-$::MB3> "::board::updateToolBar_ $m $varname %W"

  set m [menu $w.menu]
  $m add command -label "  [tr EditSetup]" -image tb_BD_SetupBoard -compound left
  $m add command -label "  [tr IERotate]" -image tb_BD_Flip -compound left
  $m add command -label "  [tr SelectMarker]" -image tb_BD_SelectMarker -compound left
  $m add command -label "  [tr ShowHideMaterial]" -image tb_BD_Material -compound left
  $m add command -label "  [tr ShowHideEvalBar]" -image tb_BD_Scorebar -compound left
  $m add command -label "  [tr ConfigureScid]" -image tb_BD_Layout -compound left

  set ${varname}(tb_BD_Flip) "::board::flip $w"
  set ${varname}(tb_BD_Material) "::board::toggleMaterial $w"
  set ${varname}(tb_BD_Scorebar) "::board::toggleEvalBar $w"
  set ${varname}(tb_BD_Layout) {::preferences::Open toggle}

  return $m
}

proc ::board::flipNames_ { {w} {white_on_top} } {
  if {![winfo exist $w.playerW] } { return }
  if {$white_on_top} {
    grid $w.playerW -row 3
    grid $w.playerB -row 16
  } else {
    grid configure $w.playerW -row 16
    grid configure $w.playerB -row 3
  }
}

proc ::board::sideToMove_ { {w} {side} } {
  if {![winfo exist $w.playerW] } { return }
  if {$side == "w"} {
    $w.playerB.tomove delete -tag tomove
    $w.playerW.tomove create rectangle 0 0 100 100 -fill blue -tag tomove
    $w.playerW.clock configure -font font_Bold
    $w.playerB.clock configure -font font_Regular
  } elseif {$side == "b"} {
    $w.playerW.tomove delete -tag tomove
    $w.playerB.tomove create rectangle 0 0 100 100 -fill blue -tag tomove
    $w.playerB.clock configure -font font_Bold
    $w.playerW.clock configure -font font_Regular
  }
}

# ::board::defaultColor
#   Returns the color (the value of the global
#   variable "lite" or "dark") depending on whether the
#   specified square number (0=a1, 1=b1, ..., 63=h8) is
#   a light or dark square.
#
proc ::board::defaultColor {sq} {
  return [expr {($sq + ($sq / 8)) % 2 ? "$::squareColor_lite" : "$::squareColor_dark"}]
}

# ::board::size
#   Returns the current board size.
#
proc ::board::size {w} {
  return $::board::_size($w)
}

proc ::board::resizeAuto {w bbox} {
  set availw  [lindex $bbox 2]
  set availh  [lindex $bbox 3]
  set extraw  [expr [winfo reqwidth $w]  - $::board::_size($w) * 8]
  set extrah  [expr [winfo reqheight $w] - $::board::_size($w) * 8]
  set availw  [expr $availw - $extraw]
  set availh  [expr $availh - $extrah]
  set maxSize [expr {$availh < $availw ? $availh : $availw}]
  set maxSize [expr $maxSize / 8]

  set newSize 0
  foreach size $::boardSizes {
    if {$size <= $maxSize && $size > $newSize} { set newSize $size }
  }

  return [::board::resize $w $newSize]
}

# ::board::resize
#   Resizes the board. Takes a numeric piece size (which should
#   be in the global boardSizes list variable), or "-1" or "+1".
#   If the size argument is "redraw", the board is redrawn.
#   Returns the new size of the board.
#
# ::board::calcSize
#   Computes board canvas size and square positions for the given piece size.
#   Sets _poffset (piece height overflow above square) and applies it as extra
#   headroom at the top of the canvas so tall pieces on rank 8 aren't clipped.
#   Returns the canvas width.
#
proc ::board::calcSize {w psize} {
    set border $::board::_border($w)
    set ::board::_poffset($w) [expr { ([image height $::board::letterToPiece(K)$psize] - $psize) }]

    set bsize [expr {$psize * 8 + $border * 9}]
    set hsize [expr {$psize * 8 + $border * 9 + $::board::_poffset($w)}]

    $w.bd configure -width $bsize -height $hsize
    set ::board::_size($w) $psize

    # Resize each square:
    for {set i 0} {$i < 64} {incr i} {
        set xi [expr {$i % 8}]
        set yi [expr {int($i/8)}]
        set x1 [expr {$xi * ($psize + $border) + $border}]
        set y1 [expr {(7 - $yi) * ($psize + $border) + $border + $::board::_poffset($w)}]
        set x2 [expr {$x1 + $psize}]
        set y2 [expr {$y1 + $psize}]
        set pos $i
        if {$::board::_flip($w)} { set pos [expr {63 - $i}] }
        $w.bd coords sq$pos $x1 $y1 $x2 $y2
    }
    return $bsize
}

proc ::board::resize {w psize} {
  global boardSizes

  set oldsize $::board::_size($w)
  if {$psize == "redraw"} { set psize $oldsize }
  if {$psize == "-1"} {
    set index [lsearch -exact $boardSizes $oldsize]
    if {$index == 0} { return $oldsize }
    incr index -1
    set psize [lindex $boardSizes $index]
  } elseif {$psize == "+1"} {
    set index [lsearch -exact $boardSizes $oldsize]
    incr index
    if {$index == [llength $boardSizes]} { return $oldsize }
    set psize [lindex $boardSizes $index]
  }

  # Verify that we have a valid size:
  if {[lsearch -exact $boardSizes $psize] < 0} { return $oldsize }

  ::board::calcSize $w $psize

  ::board::coords $w $::board::_coords($w)
  ::board::update $w
  ::board::drawEvalBar_ $w

  return $psize
}

# ::board::border
#   Get or set the border width.
#   If the optional argument is missing or the empty string, returns
#   the width of the board.
#   Otherwise, the board sqyare borders are set to the specified width.
#
proc ::board::border {w {border ""}} {
  if {$border == ""} {
    return $::board::_border($w)
  } else {
    set ::board::_border($w) $border
    ::board::resize $w redraw
  }
}

# ::board::getSquare
#   Given a board frame and root-window X and Y screen coordinates,
#   returns the square number (0-63) containing that screen location,
#   or -1 if the location is outside the board.
#
proc ::board::getSquare {w x y} {
  if {[winfo containing $x $y] != "$w.bd"} {
    return -1
  }
  set x [expr {$x - [winfo rootx $w.bd]}]
  set y [expr {$y - [winfo rooty $w.bd]}]
  set psize $::board::_size($w)
  set border $::board::_border($w)
  set x [expr {int($x / ($psize+$border))}]
  set y [expr {int($y / ($psize+$border))}]

  if {$x < 0  ||  $y < 0  ||  $x > 7  ||  $y > 7} {
    set sq -1
  } else {
    set sq [expr {(7-$y)*8 + $x}]
    if {$::board::_flip($w)} { set sq [expr {63 - $sq}] }
  }
  return $sq
}

# ::board::showMarks
#   Turns on/off the showing of marks (colored squares).
#
proc ::board::showMarks {w value} {
  set ::board::_showMarks($w) $value
  # Explicitly turning marks on also clears a temporary Shift+click hide.
  if {$value} { set ::board::_hideMarks($w) 0 }
}

# ::board::toggleHideMarks
#   Transiently hide/show this board's arrows and square marks without changing
#   the PGN. Used by Shift+left-click on an empty square.
#
proc ::board::toggleHideMarks {w} {
  set ::board::_hideMarks($w) [expr {!$::board::_hideMarks($w)}]
  ::board::update $w
}

# ::board::colorSquare
#   Colors the specified square (0-63) of the board.
#   If the color is the empty string, the appropriate
#   color for the square (light or dark) is used.
#
proc ::board::colorSquare {w i {color ""}} {
  if {$i < 0  ||  $i > 63} { return }
  if {$color != ""} {
    $w.bd itemconfigure br$i -state hidden
  } else {
    set color [::board::defaultColor $i]
    set brstate "normal"
    if { $::glossOfDanger } {
      array set attacks [sc_pos attacks]
      if {[info exists attacks($i)]} {
        set color $attacks($i)
      }
    }
    foreach mark $::board::_mark($w) {
      if {[lindex $mark 1] == $i && [lindex $mark 0] == "full"} {
        set color [lindex $mark 3]
        set brstate "hidden"
      }
    }
    $w.bd itemconfigure br$i -state $brstate
  }
  $w.bd itemconfigure sq$i -fill $color -outline ""
}

# ::board::midSquare
#   Given a board and square number, returns the canvas X/Y
#   coordinates of the midpoint of that square.
#
proc ::board::midSquare {w sq} {
  set c [$w.bd coords sq$sq]
  #Klimmek: calculation change, because some sizes are odd and then some squares are shifted by 1 pixel
  # set x [expr {([lindex $c 0] + [lindex $c 2]) / 2} ]
  # set y [expr {([lindex $c 1] + [lindex $c 3]) / 2} ]
  set psize $::board::_size($w)
  if { $psize % 2 } { set psize [expr {$psize - 1}] }
  set x [expr {[lindex $c 0] + $psize/2} ]
  set y [expr {[lindex $c 1] + $psize/2} ]
  return [list $x $y]
}


# ::board::setmarks --
#
#	Set the marks for the board:
#	colored squares, arrows, circles, etc.
#
# Arguments:
#	w	A frame containing a board '$win.bd'.
#       cmds    Commands to draw the marks
# Results:
#	Sets ::board::_mark($w) with all the right formatted commands.
#       Marks will be drawn by ::board::update
#	Returns nothing.
#
proc ::board::setmarks {w cmds} {
  set ::board::_mark($w) {}
  if {$cmds eq ""} { return }

  set ::board::_mark($w) [lmap elem [mark::getEmbeddedCmds $cmds] {
    lassign $elem type arg1 arg2 color

    # Normalize the mark type
    switch -glob $type {
        ""     {set type [expr {[string length $arg2] ? "arrow" : "circle"}]}
        "mark" {set type "full"}
        ?      {set arg2 $type ; set type "text" }
    }

    # Normalize square coordinates
    set arg1 [::board::sq $arg1]
    set sq2 [::board::sq $arg2]
    if {$sq2 != -1} { set arg2 $sq2 }

    # Map color codes to color names
    switch -nocase $color {
      "" -
      "R" {set color "red"   }
      "G" {set color "green" }
      "Y" {set color "yellow"}
      "B" {set color "blue"  }
      "O" {set color "orange"}
      "C" {set color "cyan"  }
    }
    list $type $arg1 $arg2 $color
  }]
}

### Namespace ::board::mark

namespace eval ::board::mark {
  namespace import [namespace parent]::sq

  # Regular expression constants for
  # matching Scid's embedded commands in PGN files.

  variable ScidKey  {mark|arrow}
  variable Command  {draw}
  variable Type     {full|square|arrow|circle|disk|tux}
  variable Text     {[-+=?!A-Za-z0-9]}
  variable Square   {[a-h][1-8]\M}
  variable Color    {[\w#][^]]*\M}	;# FIXME: too lax for #nnnnnn!

  variable regex

  # Current (non-standard) version:
  set regex(mark) \
  "(?:($ScidKey)\\\ +)?  # (old) command name + space chars (may be omitted)
  ($Square)              # mandatory square (e.g. 'a4')
  (?:\\ +($Square))?     # optional: another (destination) square
  (?:\\ *($Color))?      # optional: color name
  "
  set regex(arrow) $regex(mark)

  # Proposed new version, according to the
  # PGN Specification and Implementation Guide (Supplement):
  set regex($Command) \
  "(?:(${Type}|$Text),)? # keyword, e.g. 'arrow' (may be omitted)
                         # or single char (indicating type 'text')
  ($Square)              # mandatory square (e.g. 'a4')
  (?:,($Square))?        # optional: (destination) square
  (?:,($Color))?         # optional: color name
  "

  # ChessBase' syntax for markers and arrows
  variable CBSquare    {csl}
  variable CBarrow     {cal}
  variable CBColor     {[BGRYOC]}
  variable Square      {[a-h][1-8]\M}
  variable sqintern    {[a-h][1-8]}

  # A sequence of color and square separated by commas, allowing for optional whitespace at the beginning and end.
  # e.g. "Rd4" " Rd4 , Gc3 "
  set regex($CBSquare) "^(\\s*$CBColor$Square\\s*,?)+$"
  set regex($CBarrow)  "^(\\s*$CBColor$sqintern$sqintern\\s*,?)+$"
}

# ::board::mark::getEmbeddedCmds --
#
#  Scans a game comment string and extracts embedded commands
#  used by Scid to mark squares or draw arrows.
#
# Arguments:
#   comment     The game comment string, containing
#               embedded commands, e.g.:
#                   [%mark e4 green],
#                   [%arrow c4 f7],
#                   [%draw h4],
#                   [%draw circle,f7,blue],
#                   [%draw X,d5,green],
#                   [%csl Rd4 , Gc3,Yh8 ],
#                   [%cal Rd4c7 , Ya1b5 ].
# Results:
#    Returns a list of embedded Scid commands:
#        '{type square ?arg? color}',
#        e.g. '{circle f7 red}' or '{arrow c4 f7 green}',
#
proc ::board::mark::getEmbeddedCmds {comment} {
  set result {}
  # Extracts embedded commands with the [%command args] syntax.
  # Without the weird {1,1}? the non-greedy (.*?) does not work (see re_syntax tcl documentation).
  # TODO: there are other function that extract the embedded commands with a similar regex.
  #       It would be better to receive the list {{cmd args} ... } instead of re-running the regex on the full comment.
  foreach {fullcmd cmd args} [regexp -all -inline {\[%([A-Za-z]+){1,1}?\s+(.*?)\s*\]} $comment] {
    set cmd [string tolower $cmd]
    if {$cmd in {draw arrow mark}} {
      if {[regexp -expanded $::board::mark::regex($cmd) $args -> type arg1 arg2 color]} {
        lappend result [list $type $arg1 $arg2 $color]
      }
    } elseif {$cmd in [list $::board::mark::CBSquare $::board::mark::CBarrow]} {
      if {[regexp $::board::mark::regex($cmd) $args]} {
        # Convert the string to a list of embedded commands.
        # %csl marks a square, %cal draws an arrow.
        # e.g. Rd4,Gc3e4,Ya2 -> {square d4 "" R} {"" c3 e4 G} {"" a2 "" Y}
        set ctype [expr {$cmd eq $::board::mark::CBSquare ? "square" : ""}]
        foreach {mark} [split $args ","] {
          set mark [string trim $mark]
          set color [string index $mark 0]
          set sq1 [string range $mark 1 2]
          set sq2 [string range $mark 3 end]
          lappend result [list $ctype $sq1 $sq2 $color]
        }
      }
    }
  }
  return $result
}

# ::board::mark::remove --
#
#	Removes a specified mark.
#
# Arguments:
#	win	A frame containing a board '$win.bd'.
#	args	List of one or two squares.
# Results:
#	Appends a dummy mark to the bord's list of marks
#	which causes the add routine to delete all marks for
#	the specified square(s).
#
proc ::board::mark::remove {win args} {
  if {[llength $args] == 2} {
    eval add $win arrow $args nocolor 1
  } else {
    add $win DEL [lindex $args 0] "" nocolor 1
  }
}

# ::board::mark::add --
#
#	Draws arrow or mark on the specified square(s).
#
# Arguments:
#	win		A frame containing a board 'win.bd'.
#	args		What kind of mark:
#	  type  	  Either type id (e.g., square, circle) or
#			    a single character, which is of type 'text'.
#	  square	  Square number 0-63 (0=a1, 1=a2, ...).
#	  ?arg2?	  Optional: additional type-specific parameter.
#	  color 	  Color to use for marking the square (mandatory).
#	  ?new? 	  Optional: whether or not this mark should be
#			    added to the list of marks; defaults to 'true'.
# Results:
#	For a given square, mark type, color, and optional (type-specific)
#	destination arguments, creates the proper canvas object.
#
proc ::board::mark::add {win args} {
  # Rearrange list if "type" is simple character:
  if {[string length [lindex $args 0]] == 1} {
    # ... e.g.,  {c e4 red} --> {text e4 c red}
    set args [linsert $args 1 "text"]
    set args [linsert [lrange $args 1 end] 2 [lindex $args 0]]
  }
  # Add default arguments:
  if {[lindex $args end] ni [list "true" "false" "1" "0"]} {
    lappend args "true"
  }
  if {[llength $args] == 4} { set args [linsert $args 2 ""]}

  # Here we (should) have: args == <type> <square> ?<arg>? <color> <new>
  foreach {type square dest color new} $args {break}	;# assign
  if {[llength $args] != 5 } { return }

  set board $win.bd
  set type  [lindex $args 0]

  # Remove existing marks:
  if {$type == "arrow"} {
    $board delete "mark${square}:${dest}" "mark${dest}:${square}"
    if {[string equal $color "nocolor"]} { set type DEL }
  } else {
    $board delete "mark${square}"
    #not needed anymore
    #    ::board::colorSquare $win $square [::board::defaultColor $square]
  }

  switch -- $type {
    full    { ::board::colorSquare $win $square $color }
    DEL     { set new 1 }
    default {
      # Find a subroutine to draw the canvas object:
      set drawingScript "Draw[string totitle $type]"
      if {![llength [info procs $drawingScript]]} { return }

      # ... and try it:
      if {[catch {eval $drawingScript $board $square $dest $color}]} {
        return
      }
    }
  }
  if {$new} { lappend ::board::_mark($win) [lrange $args 0 end-1] }
}

# ::board::mark::DrawXxxxx --
#
#	Draws specified canvas object,
#	where "Xxxxx" is some required type, e.g. "Circle".
#
# Arguments:
#	pathName	Name of the canvas widget.
#	args		Type-specific arguments, e.g.
#				<square> <color>,
#				<square> <square> <color>,
#				<square> <char> <color>.
# Results:
#	Constructs and evaluates the proper canvas command
#	    "pathName create type coordinates options"
#	for the specified object.
#

# ::board::mark::DrawCircle --
#
proc ::board::mark::DrawCircle {pathName square color} {
  # Some "constants":
  set size  0.94 ;# inner (enclosing) box size, 0.0 <  $size < 1.0
  set width 0.06 ;# outline around circle, 0.0 < $width < 1.0

  set box [GetBox $pathName $square $size]
  set width [expr int($width * [lindex $box 4] / $size)]
  $pathName create oval [lrange $box 0 3] \
      -fill "" -outline $color -width $width \
      -tag [list mark circle mark$square p$square]
}

# ::board::mark::DrawDisk --
#
proc ::board::mark::DrawDisk {pathName square color} {
  # Size of the inner (enclosing) box within the square:
  set size 0.6	;# 0.0 <  $size < 1.0 = size of rectangle

  set box [GetBox $pathName $square $size]
  eval $pathName \
      {create oval [lrange $box 0 3]} \
      -fill $color \
      {-tag [list mark disk mark$square p$square]}
}

# ::board::mark::DrawSquare --
#
#	A rounded-corner square outline, the shape ChessBase uses for its
#	colored-square markers. It is left empty so that it rings the piece
#	instead of covering it.
#
proc ::board::mark::DrawSquare {pathName square color} {
  # Inner (enclosing) box size within the square and outline width.
  set size  0.94 ;# 0.0 < $size < 1.0
  set width 0.06 ;# outline thickness, 0.0 < $width < 1.0

  set box [GetBox $pathName $square $size]
  lassign $box x0 y0 x1 y1 len
  set width [expr {max(2, int($width * $len / $size))}]
  set r [expr {0.25 * $len}] ;# corner radius
  set d [expr {2 * $r}]

  set tag [list mark square mark$square p$square]

  # Straight edges...
  $pathName create line [expr {$x0 + $r}] $y0 [expr {$x1 - $r}] $y0 \
      -fill $color -width $width -capstyle round -tag $tag
  $pathName create line [expr {$x0 + $r}] $y1 [expr {$x1 - $r}] $y1 \
      -fill $color -width $width -capstyle round -tag $tag
  $pathName create line $x0 [expr {$y0 + $r}] $x0 [expr {$y1 - $r}] \
      -fill $color -width $width -capstyle round -tag $tag
  $pathName create line $x1 [expr {$y0 + $r}] $x1 [expr {$y1 - $r}] \
      -fill $color -width $width -capstyle round -tag $tag

  # ... and rounded corners.
  $pathName create arc [expr {$x1 - $d}] $y0 $x1 [expr {$y0 + $d}] \
      -start 0 -extent 90 -style arc -outline $color -width $width -tag $tag
  $pathName create arc $x0 $y0 [expr {$x0 + $d}] [expr {$y0 + $d}] \
      -start 90 -extent 90 -style arc -outline $color -width $width -tag $tag
  $pathName create arc $x0 [expr {$y1 - $d}] [expr {$x0 + $d}] $y1 \
      -start 180 -extent 90 -style arc -outline $color -width $width -tag $tag
  $pathName create arc [expr {$x1 - $d}] [expr {$y1 - $d}] $x1 $y1 \
      -start 270 -extent 90 -style arc -outline $color -width $width -tag $tag
}

# ::board::mark::DrawText --
# Pascal Georges : if shadow!="", try to make the text visible even if fg and bg colors are close
proc ::board::mark::DrawText {pathName square char color {size 0} {shadowColor ""}} {
  set box [GetBox $pathName $square 0.8]
  set len [expr {($size > 0) ? $size : int([lindex $box 4])}]
  set x   [lindex $box 5]
  set y   [lindex $box 6]
  $pathName delete text$square mark$square
  if {$shadowColor!=""} {
    eval $pathName \
        create text [expr $x+1] [expr $y+1] -fill $shadowColor \
        {-font [list helvetica $len bold]} \
        {-text [string index $char 0]}     \
        {-anchor c} \
        {-tag  [list mark text text$square mark$square p$square]}

  }
  eval $pathName \
      create text $x $y -fill $color     \
      {-font [list helvetica $len bold]} \
      {-text [string index $char 0]}     \
      {-anchor c} \
      {-tag  [list mark text text$square mark$square p$square]}
}

# Draw an arrow with a custom thickness, shape and associated tag.
# thickness: if >= 1 it represent the arrow thickness in pixels.
#            Otherwise it is interpreted as a percentage of the square width (default 0.1).
#
proc ::board::mark::DrawArrowEx {w from to color thickness arrowshape tag} {
  set pathName $w.bd
  $pathName delete $tag

  if {$from < 0  ||  $from > 63} { return }
  if {$to   < 0  ||  $to   > 63} { return }

  lassign [GetBox $pathName $from] left top right bottom length x0 y0
  lassign [lrange [GetBox $pathName $to] 5 6] x1 y1

  # Drawing from middle point to middle point is confusing when there are multiple arrows.
  # Solve equation: "midpoint + (lambda * vector) = edge point":
  set dX [expr {$x1 - $x0}]
  set dY [expr {$y1 - $y0}]
  if {abs($dX) > abs($dY)} {
    set edge [expr {($dX > 0) ? $right : $left}]
    set offX [expr {($edge - $x0) * 0.1}]
    set offY [expr {$offX * $dY / $dX}]
  } else {
    set edge [expr {($dY > 0) ? $bottom : $top}]
    set offY [expr {($edge - $y0) * 0.1}]
    set offX [expr {$offY * $dX / $dY}]
  }
  set coord [list [expr {$x0 + $offX}] [expr {$y0 + $offY}] [expr {$x1 - $offX}] [expr {$y1 - $offY}]]

  # If the squares are occupied, apply a bigger offset.
  if {[string index $::board::_data($w) $from] ne "."} {
    lset coord 0 [expr {$x0 + $offX * 5}]
    lset coord 1 [expr {$y0 + $offY * 5}]
  }
  if {[string index $::board::_data($w) $to] ne "."} {
    lset coord 2 [expr {$x1 - $offX * 5}]
    lset coord 3 [expr {$y1 - $offY * 5}]
  }

  if {$thickness < 1} {
    set thickness [expr {$length * $thickness}]
  }
  $pathName create line $coord -fill $color -arrow last -width $thickness \
    -arrowshape [lmap elem $arrowshape { expr {$elem * $thickness} }] \
    -tag [list mark arrows $tag]
}

proc ::board::mark::DrawArrow {pathName from to color} {
  ::board::mark::DrawArrowEx [winfo parent $pathName] $from $to $color 0.1 {3.3 3.3 1.0} "mark${from}:${to}"
}

# Draw arrows to indicate multiple best moves with grey shades and widths.
# moves_list should be a list of UCI moves (e.g., {{e2e4} {d2d4} {g1f3}})
# If moves_list is empty, it deletes all existing best move arrows.
# Shading/width: wide dark grey for 1st, medium grey for 2nd, thin light grey for 3rd and beyond
proc ::board::mark::DrawMultipleBestMoves {w moves_list} {
  # Delete all existing best move arrows
  $w.bd delete bestmove1 bestmove2 bestmove3

  # Remember the requested arrows so a pure board redraw (resize, flip,
  # coordinate change, ...) can put them back. They are forgotten when the
  # caller clears them or when the position changes.
  if {! $::showMainEvalBarArrow || [llength $moves_list] == 0} {
    unset -nocomplain ::board::_bestmoves($w)
    return
  }
  set ::board::_bestmoves($w) $moves_list

  set colors {"#555555" "#999999" "#CCCCCC"}      ;# dark, medium, light grey
  set widths {0.10 0.065 0.045}                   ;# widest, narrower, thin
  set idx 0
  
  foreach moveUCI $moves_list {
    if {$moveUCI eq ""} { continue }
    
    set from [ ::board::sq [ string range $moveUCI 0 1 ] ]
    set to [ ::board::sq [ string range $moveUCI 2 3 ] ]
    
    # Determine shade/width: dark & wide (1st), medium (2nd), light & thin (3rd+)
    if {$idx < 2} {
      set color [lindex $colors $idx]
      set width [lindex $widths $idx]
      set tag "bestmove[expr {$idx + 1}]"
    } else {
      set color [lindex $colors 2]
      set width [lindex $widths 2]
      set tag "bestmove3"
    }
    
    ::board::mark::DrawArrowEx $w $from $to $color $width {3.6 4.8 2.0} $tag
    incr idx
  }
}

# Re-draw the last best-move arrows after the board has been redrawn without
# changing position (resize, flip, coordinates, ...). The transient
# Shift+click "hide marks" state also hides them.
proc ::board::mark::RedrawBestMoves {w} {
  if {![info exists ::board::_bestmoves($w)]} { return }
  if {$::board::_hideMarks($w)} { return }
  ::board::mark::DrawMultipleBestMoves $w $::board::_bestmoves($w)
}

# Draw an arrow to indicate the best move.
# It also eliminate any existing best move arrow.
# So, if moveUCI == "", it just deletes any existing best move arrow.
# TODO: draw a better arrow that has the alpha channel.
proc ::board::mark::DrawBestMove {w moveUCI {color "#FF0000"} } {
  if {$moveUCI eq ""} {
    ::board::mark::DrawMultipleBestMoves $w {}
  } else {
    set from [ ::board::sq [ string range $moveUCI 0 1 ] ]
    set to [ ::board::sq [ string range $moveUCI 2 3 ] ]
    ::board::mark::DrawArrowEx $w $from $to $color 0.066 {3.6 4.8 2.0} bestmove1
  }
}

# ::board::mark::DrawRectangle --
# Draws a rectangle surrounding the square
proc ::board::mark::DrawRectangle { pathName square color pattern } {
  if {$square < 0  ||  $square > 63} { return }
  set box [::board::mark::GetBox $pathName $square]
  $pathName create rectangle [lindex $box 0] [lindex $box 1] [lindex $box 2] [lindex $box 3] \
      -outline $color -width $::highlightLastMoveWidth -dash $pattern -tag highlightLastMove
}

# ::board::mark::DrawNag --
# Display annotation symbol (e.g. !, ?, !?) at the upper RIGHT corner of a square
proc ::board::mark::DrawNag { pathName square nag color {textcolor "white"}} {
  if {$square < 0  ||  $square > 63} { return }
  set box [::board::mark::GetBox $pathName.bd $square]
  set bsize $::board::_size($pathName)
  set size [expr  $bsize / 5]
  set p(0) [expr [lindex $box 2] - $size]
  set p(1) [expr [lindex $box 1] - $size]
  set p(2) [expr $p(0) + 2 * $size]
  set p(3) [expr $p(1) + 2 * $size]
  set offsetX 0
  set offsetY 0
  #check for outside board
  if { $p(2) > [expr 8 * $bsize] } {
      set p(0) [expr $p(0) - $size]
      set p(2) [expr $p(2) - $size]
      set offsetX $size
  }
  if { $p(1) < 0 } {
      set p(1) [expr $p(1) + $size]
      set p(3) [expr $p(3) + $size]
      set offsetY $size
  }
  $pathName.bd create oval $p(0) $p(1) $p(2) $p(3) -outline $color -fill $color -tag highlightLastMove
  $pathName.bd create text [expr [lindex $box 2] - $offsetX] [expr [lindex $box 1] + $offsetY] -text $nag \
      -tag highlightLastMove -fill $textcolor -font [list font_Bold $size bold]
}

# ::board::mark::DrawEvalNag --
# Display evaluation symbol (e.g. +-, +=, +--) at the upper LEFT corner of a square
proc ::board::mark::DrawEvalNag { pathName square evalStr color} {
  if {$square < 0  ||  $square > 63} { return }
  set box [::board::mark::GetBox $pathName.bd $square]
  set bsize $::board::_size($pathName)
  set size [expr $bsize / 5]
  # Upper-left anchor: left edge of square
  set p(0) [expr [lindex $box 0] - $size]
  set p(1) [expr [lindex $box 1] - $size]
  set p(2) [expr $p(0) + 2 * $size]
  set p(3) [expr $p(1) + 2 * $size]
  set offsetX 0
  set offsetY 0
  # Check for outside board (left edge)
  if { $p(0) < 0 } {
      set p(0) [expr $p(0) + $size]
      set p(2) [expr $p(2) + $size]
      set offsetX $size
  }
  if { $p(1) < 0 } {
      set p(1) [expr $p(1) + $size]
      set p(3) [expr $p(3) + $size]
      set offsetY $size
  }
  $pathName.bd create oval $p(0) $p(1) $p(2) $p(3) -outline $color -fill $color -tag highlightLastMove
  $pathName.bd create text [expr [lindex $box 0] + $offsetX] [expr [lindex $box 1] + $offsetY] -text $evalStr \
      -tag highlightLastMove -fill white -font [list font_Bold $size bold]
}

# ::board::mark::DrawTux --
#
image create photo tux16x16 -data \
    {R0lGODlhEAAQAPUyAAAAABQVFiIcBi0tLTc0Kj4+PkQ3CU9ADVVFD1hJFV1X
      P2pXFWJUKHttLnttOERERVVWWWRjYWlqcYNsGJR5GrSUIK6fXsKdGMCdI8er
      ItCuNtm2KuS6KebAKufBOvjJIfnNM/3TLP/aMP/lM+/We//lQ//jfoGAgJaU
      jpiYmqKipczBmv/wk97e3v//3Ojo6f/96P7+/v///wAAAAAAAAAAAAAAAAAA
      AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACH5BAEBADIALAAAAAAQABAAAAbm
      QJlMJpMBAAAAQCaTyWQymUwmAwQAAQAAIJPJZDKZTCYDQCInCQAgk8lkMplM
      JgMwOBoHACCTyYAymUwmkwEao5IFAADIZDKZTCaTAVQu2GsAAMhkMplMJgMU
      YrFY7AQAAGQymUwmA6RisVjsFQAAATKZTCYDBF6xWCwWewAAAJlMJjMoYrFY
      LBaDAAAAmUwW+oBWsVgsxlokFgCZTBYChS6oWCxmAn5CHYNMJhOJQiFS7JXS
      iEQjCkAmw3BCow0hAMiMNggAQCYDAAyTAwAASEwEAABAJpPJAAAAAACUAQAA
      gEwmCwIAOw==}
set ::board::mark::tux16x16 tux16x16

image create photo tux32x32 -data \
    {R0lGODlhIAAgAPU0AAAAABANAxERESAaBiwkCDAnCSQkJEM2DEA3GVBBDllJ
      EFNKLG5aFHBbFHpkFnZoMkBAQFBQUGBgYHBwcIBpF4xyGZ+DHZ+GKqmKHq+T
      Lb+hNsynJNSuJtu0J9+6NeW8Kc+wQPnMLPTJMP7QLv/UO//aVf/dYv/ifIiI
      hp+fn6+vr7+/v//lif/ol//rpM/Pz9/f3//22O/u6v/55f///////wAAAAAA
      AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACH5BAEBADUALAAAAAAgACAAAAb+
      wFqtVqvVarVarQYAAAAAAABQq9VqtVqtVqvVarVarVar1Wq1Wg0AAAAAAAAA
      AKjVarVarVar1YC1Wq1Wq9VqtVqtBgAAAAAAAAAAAGq1Wq1Wq9VqtVqtVqvV
      arVaDQAAAAAAAAAAAABqtVqtVqsBa7VarVar1Wq1Wq0GMMgighdtAgAAALVa
      rVar1Wq1Wq1Wq9VqtVqtBphEUpCUQQUAAAC1Wq1WA9ZqtVqtVqvVarVarVYD
      RBYejwahAgAAgFqtVqvVarVarVar1Wq1Wq1WAxRIIdFolAEAAABArQas1Wq1
      Wq1Wq9VqtVqtVqvVGqPRaDTSAAAAAKBWq9VqtVr+rVar1Wq1Wq1Wq9UMp9Fo
      xJIJAAAAAFir1Wq1Wq1Wq9VqtVqtVqvVABGaqzWj0SYAAAAAqNVqtVqtVqvV
      arVarVarAQQyGo1Go9FgAAAQAAAAarVarVar1Wq1Wq1WqwEAExqNRqPRaDSD
      AAAAAGq1Wq1Wq9VqtVqtVqsBAC8ajUaj0Wg0oAoAAAAAgFqtVqvVarVarVar
      AQACGo1Go9FoNBpNAAAAAIBarVar1Wq1Wq1WqwEAKhqNRqPRaEAajYYCAAAA
      AKBWq9VqtVqtVqvVAAIajUaj0Wg0Go22AgAAAACgVqvVarVarVarAQARGo1G
      o9GANBqNRpMBAAAAAAD+qNVqtVqtVqvVAAAUjUaj0Wg0Go1GowkAAAAAAKjV
      arVarVar1QgUFI1GowFpNBqNRqPRDAZDAAAA1Gq1Wq1Wq9VGo1HpRaPRaDQa
      jUY7iQAAwUMBANRqtVqtVhuFRqPR6LIC0mg0Go1Go5lGiYBlVAEAarVarVar
      jUaj0Wg0KqRoNBqNRqOZRqPRaPQBAGq1Wq1Wq41Go9FoBBxtADIajUaj0Uyj
      0Wg0Gn0YgFqtVqvVRqPRaDQajVw0Go1Go6VGo9FoNBqNOABArVar1Uaj0Qg4
      Go1GoxiNRntFBqPRaDQajT4KAKBWq9Vqo9FoNBqNRiOHASIAAAqj0Wg0CmGW
      AAAAoFar1WoYDlAUGo1Go1FFAAAAAInRaDT6EAAAAABQq9VqNQAAAHB0QqNO
      AQAAAACA0Gi0AQAAAECtVqvVajUgAAAAAAAAAAAAAAAAAAAAAAAAAIBarVar
      1Wq1Wq1WqwEAAAAAAKjVarUaAAAAAAC1Wq1Wq9VqwFqtVqvVarVarVar1Wq1
      Wq1Wq9VqtVqtVqvVarUgADs=
    }
set ::board::mark::tux32x32 tux32x32

proc ::board::mark::DrawTux {pathName square discard} {
  variable tux16x16
  variable tux32x32
  set box [::board::mark::GetBox $pathName $square]
  for {set len [expr {int([lindex $box 4])}]} {$len > 0} {incr len -1} {
    if {[info exists tux${len}x${len}]} break
  }
  if {!$len} return
  $pathName create image [lrange $box 5 6] \
      -image tux${len}x${len} \
      -tag [list mark "mark$square" tux]
}

# ::board::mark::GetBox --
#
#	Auxiliary function:
#	Get coordinates of an inner box for a specified square.
#
# Arguments:
#	pathName	Name of a canvas widget containing squares.
#	square		Square number (0..63).
#	portion		Portion (length inner box) / (length square)
#			(1.0 means: box == square).
# Results:
#	Returns a list whose elements are upper left and lower right
#	corners, length, and midpoint (x,y) of the inner box.
#
proc ::board::mark::GetBox {pathName square {portion 1.0}} {
  set coord [$pathName coords sq$square]
  set len [expr {[lindex $coord 2] - [lindex $coord 0]}]
  if {$portion < 1.0} {
    set dif [expr {$len * (1.0 -$portion) * 0.5}]
    foreach i {0 1} { lappend box [expr {[lindex $coord $i] + $dif}] }
    foreach i {2 3} { lappend box [expr {[lindex $coord $i] - $dif}] }
  } else {
    set box $coord
  }
  lappend box [expr { [lindex $box 2] - [lindex $box 0]     }]
  lappend box [expr {([lindex $box 0] + [lindex $box 2]) / 2}]
  lappend box [expr {([lindex $box 1] + [lindex $box 3]) / 2}]
  return $box
}

### End of namespace ::board::mark

# ::board::piece {w sq}
#   Given a board and square number, returns the piece type
#   (e for empty, wp for White Pawn, etc) of the square.
proc ::board::piece {w sq} {
  set p [string index $::board::_data($w) $sq]
  return $::board::letterToPiece($p)
}

# ::board::setDragSquare
#   Sets the square from whose piece should be dragged.
#   To drag nothing, the square value should be -1.
#   If the previous value is a valid square (0-63), the
#   piece being dragged is returned to its home square first.
#
proc ::board::setDragSquare {w sq} {
  set oldSq $::board::_drag($w)
  if {$oldSq >= 0  &&  $oldSq <= 63} {
    ::board::drawPiece $w $oldSq [string index $::board::_data($w) $oldSq]
    $w.bd raise arrows
  }
  set ::board::_drag($w) $sq
  return $oldSq
}

proc ::board::getDragSquare {w} {
  return $::board::_drag($w)
}


# ::board::dragPiece
#   Drags the piece of the drag-square (as set above) to
#   the specified global (root-window) screen coordinates.
#
proc ::board::dragPiece {w x y} {
  set sq $::board::_drag($w)
  if {$sq < 0} { return }
  set x [expr {$x - [winfo rootx $w.bd]} ]
  set y [expr {$y - [winfo rooty $w.bd]} ]
  $w.bd coords p$sq $x $y
  $w.bd raise p$sq
}

# ::board::bind
#   Binds the given event on the given square number to
#   the specified action.
#
proc ::board::bind {w sq event action} {
  if {$sq == "all"} {
    for {set i 0} {$i < 64} {incr i} {
      $w.bd bind p$i $event $action
    }
  } else {
    $w.bd bind p$sq $event $action
  }
}

# ::board::drawPiece
#   Draws a piece on a specified square.
#
proc ::board::drawPiece {w sq piece {tag_name ""}} {
  if {$tag_name eq ""} {
    set tag_name p$sq
  }
  $w.bd delete $tag_name
  lassign [::board::midSquare $w $sq] xc yc
  $w.bd create image $xc [expr {$yc - int($::board::_poffset($w)/2)}] -tag $tag_name \
    -image $::board::letterToPiece($piece)$::board::_size($w)
}

# ::board::_nagDisplay
#   The display symbol for one token of the NAG list.  sc_pos getNags returns
#   the suffix annotations (?, !?, ...) as symbols and every other NAG as
#   $<number>, because a plain PGN may only spell those six, so the numbers
#   have to be decoded before a badge can be chosen.  The tree window shows
#   mask NAGs with it too.  Glyphs follow src/nagtext.h, as escapes: the
#   harnesses source this file in the system encoding.
#
proc ::board::_nagDisplay {token} {
  if {![regexp {^\$([0-9]+)$} $token -> nag]} { return $token }
  switch -- $nag {
    1 { return "!" }
    2 { return "?" }
    3 { return "!!" }
    4 { return "??" }
    5 { return "!?" }
    6 { return "?!" }
    7 - 8 { return "\u25A1" }
    10 { return "=" }
    12 { return "\u21B9" }
    13 { return "~" }
    14 { return "+=" }
    15 { return "=+" }
    16 { return "+/-" }
    17 { return "-/+" }
    18 { return "+-" }
    19 { return "-+" }
    20 { return "+--" }
    21 { return "--+" }
    36 { return "\u2191" }
    37 { return "\u2193" }
    40 { return "\u2192" }
    41 { return "\u2190" }
    44 { return "=/&" }
    142 { return "\u2313" }
    143 { return "<" }
    144 { return "R" }
    145 { return "RR" }
    146 { return "N" }
    147 { return "\u00D7" }
    201 { return "D" }
  }
  return $token
}

# ::board::_lastMoveAnnotationBadge
#   The move-quality badge (e.g. !, ?, !?) the last-move NAG $nag asks for, as
#   {symbol fillColour}, or the empty string when it has none.  The badge goes
#   in the upper right corner of the destination square.
#
proc ::board::_lastMoveAnnotationBadge {nag} {
  foreach token [split $nag] {
    set sym [::board::_nagDisplay $token]
    if {![regexp {^[!?]+$} $sym]} { continue }
    # Green for a good move, red for a mistake.
    set color [expr {[string index $sym 0] eq "!" ? "#30c030" : "#ff3030"}]
    return [list $sym $color]
  }
  return ""
}

# ::board::_lastMoveEvaluationBadge
#   The evaluation badge (e.g. +=, +/-, =) the last-move NAG $nag asks for, as
#   {symbol fillColour}, or the empty string when it has none.  The badge goes
#   in the upper left corner of the destination square.
#
proc ::board::_lastMoveEvaluationBadge {nag} {
  foreach token [split $nag] {
    set sym [::board::_nagDisplay $token]
    if {![regexp {^[\+=-][\+\-/=]*$} $sym]} { continue }
    # Green shades for a white advantage, blue for equality, red for Black.
    switch -glob -- $sym {
      "+*" { set color "#207020" }
      "-*" - "=+" { set color "#c02020" }
      default { set color "#206080" }
    }
    return [list $sym $color]
  }
  return ""
}

# ::board::_resultBadges
#   The game result (0, 1, ½ or #) shown beside each king once a game is over,
#   as a list of {square text fillColour textColour}.  Empty while the game is
#   still in progress.
#
proc ::board::_resultBadges {board} {
  set isMate [sc_pos isMate]
  if {![sc_pos isAt end] && !$isMate} { return {} }
  set res [sc_game tag get Result]
  if {$res eq "*" && !$isMate} { return {} }
  if {$isMate} { set res "M" }
  switch -- $res {
    0 { set t1 0; set t2 1 }
    1 { set t1 1; set t2 0 }
    = { set t1 "\u00BD"; set t2 "\u00BD" }
    M { if {[string index $board 65] eq "w"} {
          set t1 "#"; set t2 1
        } else {
          set t2 "#"; set t1 1
        }
      }
    default { return {} }
  }
  return [list \
      [list [string first "K" $board] $t1 "#d0d0d0" "#303030"] \
      [list [string first "k" $board] $t2 "#303030" "#d0d0d0"]]
}

# Highlight last move played by drawing a rectangle around the two squares and/or an arrow
proc  ::board::lastMoveHighlight {w moveuci {nag ""}} {
  $w.bd delete highlightLastMove
  if {[string length $moveuci] >= 4} {
    set moveuci [ string range $moveuci 0 3 ]
    set square1 [ ::board::sq [string range $moveuci 0 1 ] ]
    set square2 [ ::board::sq [string range $moveuci 2 3 ] ]
    if { $::highlightLastMove } {
        ::board::mark::DrawRectangle $w.bd $square1 $::highlightLastMoveColor $::highlightLastMovePattern
        ::board::mark::DrawRectangle $w.bd $square2 $::highlightLastMoveColor $::highlightLastMovePattern
    }
    if { $::arrowLastMove } {
        ::board::mark::DrawArrow $w.bd $square1 $square2 $::highlightLastMoveColor
    }
    if { $::highlightLastMoveNag || $::highlightLastMoveEval } {
        if { $::highlightLastMoveNag } {
            lassign [::board::_lastMoveAnnotationBadge $nag] annotSym annotColor
            if { $annotSym ne "" } {
                ::board::mark::DrawNag $w $square2 $annotSym $annotColor
            }
        }
        if { $::highlightLastMoveEval } {
            lassign [::board::_lastMoveEvaluationBadge $nag] evalSym evalColor
            if { $evalSym ne "" } {
                ::board::mark::DrawEvalNag $w $square2 $evalSym $evalColor
            }
        }
    }
    # Show game result indicator next to the Kings (0, 1, ½, or #)
    if { $::highlightLastMoveNag } {
      foreach badge [::board::_resultBadges $::board::_data($w)] {
        lassign $badge square text fill textColor
        if { $square >= 0 && $square <= 63 } {
          ::board::mark::DrawNag $w $square $text $fill $textColor
        }
      }
    }
  }
}

# ::board::update
#   Update the board given a 64-character board string as returned
#   by the "sc_pos board" command. If the board string is empty, it
#   defaults to the previous value for this board.
#   If the optional parameter "animate" is 1 and the changes from
#   the previous board state appear to be a valid chess move, the
#   move is animated.
#
proc ::board::update {w {board ""} {animate 0}} {
  set oldboard $::board::_data($w)
  if {$board == ""} {
    set board $::board::_data($w)
  } else {
    set ::board::_data($w) $board
  }
  set psize $::board::_size($w)

  # A position change invalidates the engine's best-move arrows. A pure
  # redraw (resize, flip, coordinate change, ...) keeps them and puts them
  # back at the end of this procedure.
  if {$board != $oldboard} {
    unset -nocomplain ::board::_bestmoves($w)
  }

  # Cancel any current animation:
  after cancel "::board::_animate $w"
  # Nothing is moving once the pending animation is cancelled. Clearing the flag
  # only on a non-animating redraw left it set when a redraw was asked for with
  # animate 1 but the board did not change: no new animation starts, so
  # waitForAnimation's vwait waited for a flag nothing would ever clear.
  # A new animation sets the flag again below.
  set ::board::_animate($w,moving) 0

  # Remove all marks (incl. arrows) from the board:
  $w.bd delete mark

  $w.bd delete tmp_animate
  if { [::board::isFlipped $w] } {
      set from 0
      set to 64
      set delta 1
  } else {
      set from 63
      set to -1
      set delta -1
  }
  # Draw each square from top rank to bottom rank so that tall pieces
  # on lower ranks are drawn last and appear on top of the row above:
  for {set sq $from} { $sq ne $to } { incr sq $delta } {
    set piece [string index $board $sq]
    # Compute the XY coordinates for the centre of the square:
    set midpoint [::board::midSquare $w $sq]
    set xc [lindex $midpoint 0]
    set yc [lindex $midpoint 1]
    #update every square with color and texture
    set color [::board::defaultColor $sq]
    $w.bd itemconfigure sq$sq -fill $color -outline "" ; #-outline $color

    set boc bgd$psize
    if { ($sq + ($sq / 8)) % 2 } { set boc bgl$psize }
    $w.bd delete br$sq
    $w.bd create image $xc $yc -image $boc -tag br$sq

    # Delete any old image for this square, and add the new one:
    $w.bd delete p$sq
    $w.bd create image $xc [expr {$yc - int($::board::_poffset($w)/2)}] -image $::board::letterToPiece($piece)$psize -tag p$sq
  }
  if {$::board::_coords($w) >= 3 } {
      $w.bd raise innercoords
  }

  # Update side-to-move icon:
  ::board::sideToMove_ $w [string index $::board::_data($w) 65]

  # Gloss Of Danger:
  if { $::glossOfDanger } {
    foreach {sq col} [sc_pos attacks] {
      ::board::colorSquare $w $sq $col
    }
  }

  # Redraw marks and arrows if required:
  if {$::board::_showMarks($w) && !$::board::_hideMarks($w)} {
    foreach mark $::board::_mark($w) {
      set type  [lindex $mark 0]
      if {$type == "full"}    {
        ::board::colorSquare $w [lindex $mark 1] [lindex $mark 3]
      } else {
        # Find a subroutine to draw the canvas object:
        set drawingScript "mark::Draw[string totitle $type]"
        if {[llength [info procs $drawingScript]]} {
          catch {eval $drawingScript $w.bd [join [lrange $mark 1 3]]}
        }
      }
    }
  }

  # Redraw last move highlight if mainboard
  if { $w == ".main.board"} {
    ::board::lastMoveHighlight $w [sc_game info previousMoveUCI] [sc_pos getNags]
  }

  # Redraw material values
  if {$::board::_showmat($w)} {
      ::board::material $w
  }

  # Put back the engine's best-move arrows if this was a pure redraw:
  ::board::mark::RedrawBestMoves $w

  # Animate board changes if requested:
  if {$animate  &&  $board != $oldboard} {
    ::board::animate $w $oldboard $board
  }
}

################################################################################
# Saving the position as an image
################################################################################

# ::board::imageSize
#   Returns the piece size used for exported images.  Picking the largest
#   available size up to $max keeps the PNG printable even when the on-screen
#   board is small.  If the piece set has no size at or below $max, the
#   smallest available size is used.
#
proc ::board::imageSize {{max 160}} {
  set best 0
  foreach size $::boardSizes {
    if {$size <= $max && $size > $best} { set best $size }
  }
  if {$best == 0} {
    foreach size $::boardSizes {
      if {$best == 0 || $size < $best} { set best $size }
    }
  }
  return $best
}

# ::board::nextImageFile
#   Returns $dir/<prefix>-<n><ext>, where n is one more than the highest
#   number already used by a file of that shape.  This is what gives each
#   saved position its own number without the user renaming anything.
#
proc ::board::nextImageFile {dir {prefix "position"} {ext ".png"}} {
  if {![file isdirectory $dir]} {
    return [file join $dir "$prefix-1$ext"]
  }
  set max 0
  foreach name [glob -nocomplain -directory $dir -tails *] {
    if {[file isfile [file join $dir $name]]
        && [regexp {^(.*)-([0-9]+)(\.[^.]*)$} $name -> p n e]
        && [string equal -nocase $p $prefix]
        && [string equal -nocase $e $ext]} {
      set n [scan $n %d]
      if {$n > $max} { set max $n }
    }
  }
  return [file join $dir "$prefix-[expr {$max + 1}]$ext"]
}

# Glyphs for the coordinate labels, the annotation and evaluation badges and
# the character of a text mark.  Tk's photo images have no text primitive, and
# TkImg is exactly the dependency this feature avoids, so every character is
# drawn from a 5x7 bitmap: seven rows of five bits, top row first.
#
proc ::board::_glyph {c} {
  switch -- $c {
    a { return {00000 01110 00001 01111 10001 10001 01111} }
    b { return {10000 10000 11110 10001 10001 10001 11110} }
    c { return {00000 00000 01110 10000 10000 10000 01110} }
    d { return {00001 00001 01111 10001 10001 10001 01111} }
    e { return {00000 00000 01110 10001 11111 10000 01110} }
    f { return {00110 01001 01000 11100 01000 01000 01000} }
    g { return {00000 01111 10001 10001 01111 00001 01110} }
    h { return {10000 10000 10110 11001 10001 10001 10001} }
    i { return {00100 00000 01100 00100 00100 00100 01110} }
    j { return {00010 00000 00110 00010 00010 10010 01100} }
    k { return {10000 10000 10010 10100 11000 10100 10010} }
    l { return {01100 00100 00100 00100 00100 00100 01110} }
    m { return {00000 00000 11010 10101 10101 10101 10101} }
    n { return {00000 00000 10110 11001 10001 10001 10001} }
    o { return {00000 00000 01110 10001 10001 10001 01110} }
    p { return {00000 00000 11110 10001 10001 11110 10000} }
    q { return {00000 00000 01111 10001 10001 01111 00001} }
    r { return {00000 00000 10110 11001 10000 10000 10000} }
    s { return {00000 00000 01111 10000 01110 00001 11110} }
    t { return {01000 01000 11100 01000 01000 01001 00110} }
    u { return {00000 00000 10001 10001 10001 10011 01101} }
    v { return {00000 00000 10001 10001 10001 01010 00100} }
    w { return {00000 00000 10001 10101 10101 10101 01010} }
    x { return {00000 00000 10001 01010 00100 01010 10001} }
    y { return {00000 00000 10001 10001 01111 00001 01110} }
    z { return {00000 00000 11111 00010 00100 01000 11111} }
    A { return {01110 10001 10001 11111 10001 10001 10001} }
    B { return {11110 10001 10001 11110 10001 10001 11110} }
    C { return {01110 10001 10000 10000 10000 10001 01110} }
    D { return {11100 10010 10001 10001 10001 10010 11100} }
    E { return {11111 10000 10000 11110 10000 10000 11111} }
    F { return {11111 10000 10000 11110 10000 10000 10000} }
    G { return {01110 10001 10000 10111 10001 10001 01111} }
    H { return {10001 10001 10001 11111 10001 10001 10001} }
    I { return {01110 00100 00100 00100 00100 00100 01110} }
    J { return {00111 00010 00010 00010 00010 10010 01100} }
    K { return {10001 10010 10100 11000 10100 10010 10001} }
    L { return {10000 10000 10000 10000 10000 10000 11111} }
    M { return {10001 11011 10101 10101 10001 10001 10001} }
    N { return {10001 11001 10101 10011 10001 10001 10001} }
    O { return {01110 10001 10001 10001 10001 10001 01110} }
    P { return {11110 10001 10001 11110 10000 10000 10000} }
    Q { return {01110 10001 10001 10001 10101 10010 01101} }
    R { return {11110 10001 10001 11110 10100 10010 10001} }
    S { return {01111 10000 10000 01110 00001 00001 11110} }
    T { return {11111 00100 00100 00100 00100 00100 00100} }
    U { return {10001 10001 10001 10001 10001 10001 01110} }
    V { return {10001 10001 10001 10001 10001 01010 00100} }
    W { return {10001 10001 10001 10101 10101 11011 10001} }
    X { return {10001 10001 01010 00100 01010 10001 10001} }
    Y { return {10001 10001 01010 00100 00100 00100 00100} }
    Z { return {11111 00001 00010 00100 01000 10000 11111} }
    0 { return {01110 10001 10011 10101 11001 10001 01110} }
    1 { return {00100 01100 00100 00100 00100 00100 01110} }
    2 { return {01110 10001 00001 00010 00100 01000 11111} }
    3 { return {11111 00010 00100 00010 00001 10001 01110} }
    4 { return {00010 00110 01010 10010 11111 00010 00010} }
    5 { return {11111 10000 11110 00001 00001 10001 01110} }
    6 { return {00110 01000 10000 11110 10001 10001 01110} }
    7 { return {11111 00001 00010 00100 01000 01000 01000} }
    8 { return {01110 10001 10001 01110 10001 10001 01110} }
    9 { return {01110 10001 10001 01111 00001 00010 01100} }
    ! { return {00100 00100 00100 00100 00100 00000 00100} }
    ? { return {01110 10001 00001 00010 00100 00000 00100} }
    + { return {00000 00100 00100 11111 00100 00100 00000} }
    - { return {00000 00000 00000 11111 00000 00000 00000} }
    = { return {00000 00000 11111 00000 11111 00000 00000} }
    / { return {00001 00010 00010 00100 01000 01000 10000} }
    # { return {01010 01010 11111 01010 11111 01010 01010} }
  }
  return {}
}

# Draw one glyph into a photo image.  The glyph is positioned by its top-left
# corner and each bit becomes a $scale-by-$scale block.
#
proc ::board::_putGlyph {img char color x y scale} {
  set row 0
  foreach line [::board::_glyph $char] {
    set col 0
    foreach bit [split $line ""] {
      if {$bit eq "1"} {
        set x1 [expr {$x + $col * $scale}]
        set y1 [expr {$y + $row * $scale}]
        ::board::_putRect $img $color $x1 $y1 \
            [expr {$x1 + $scale}] [expr {$y1 + $scale}]
      }
      incr col
    }
    incr row
  }
}

# Draw a short string into a photo image, centred on $cx/$cy.
#
# A half, as used by the game-result badge, is drawn as 1/2 rather than a
# single character: the bitmap font has no room for one.
#
proc ::board::_putGlyphText {img text color cx cy scale} {
  set text [string map [list "\u00BD" "1/2"] $text]
  set len [string length $text]
  if {$len == 0} { return }
  set x0 [expr {round($cx - (6 * $len - 1) * $scale / 2.0)}]
  set y0 [expr {round($cy - 7 * $scale / 2.0)}]
  set i 0
  foreach char [split $text ""] {
    ::board::_putGlyph $img $char $color \
        [expr {$x0 + 6 * $scale * $i}] $y0 $scale
    incr i
  }
}

# Fill a rectangle in a photo image, clipped to the image.  Coordinates are
# rounded outwards so a shape never loses a row or column at its edge.
#
proc ::board::_putRect {img color x0 y0 x1 y1} {
  set x0 [expr {max(0, int(floor($x0)))}]
  set y0 [expr {max(0, int(floor($y0)))}]
  set x1 [expr {min([image width $img], int(ceil($x1)))}]
  set y1 [expr {min([image height $img], int(ceil($y1)))}]
  if {$x0 >= $x1 || $y0 >= $y1} { return }
  $img put $color -to $x0 $y0 $x1 $y1
}

# Fill a circle in a photo image, one horizontal span per row.
#
proc ::board::_putDisk {img cx cy radius color} {
  for {set y [expr {int(floor($cy - $radius))}]} \
      {$y <= [expr {int(ceil($cy + $radius))}]} {incr y} {
    set dy [expr {$y + 0.5 - $cy}]
    set half2 [expr {$radius * $radius - $dy * $dy}]
    if {$half2 <= 0} { continue }
    set half [expr {sqrt($half2)}]
    ::board::_putRect $img $color [expr {$cx - $half}] $y \
        [expr {$cx + $half}] [expr {$y + 1}]
  }
}

# Draw a circle outline of the given stroke width, one or two spans per row.
#
proc ::board::_putRing {img cx cy radius thickness color} {
  set outer [expr {$radius + $thickness / 2.0}]
  set inner [expr {$radius - $thickness / 2.0}]
  for {set y [expr {int(floor($cy - $outer))}]} \
      {$y <= [expr {int(ceil($cy + $outer))}]} {incr y} {
    set dy [expr {$y + 0.5 - $cy}]
    set outer2 [expr {$outer * $outer - $dy * $dy}]
    if {$outer2 <= 0} { continue }
    set xo [expr {sqrt($outer2)}]
    set inner2 [expr {$inner * $inner - $dy * $dy}]
    if {$inner2 > 0} {
      set xi [expr {sqrt($inner2)}]
      ::board::_putRect $img $color [expr {$cx - $xo}] $y \
          [expr {$cx - $xi}] [expr {$y + 1}]
      ::board::_putRect $img $color [expr {$cx + $xi}] $y \
          [expr {$cx + $xo}] [expr {$y + 1}]
    } else {
      ::board::_putRect $img $color [expr {$cx - $xo}] $y \
          [expr {$cx + $xo}] [expr {$y + 1}]
    }
  }
}

# Draw the outline of the rounded square the board uses for a square mark:
# four straight edges and four quarter-circle corners.
#
proc ::board::_putRoundRect {img x0 y0 x1 y1 radius thickness color} {
  set half [expr {$thickness / 2.0}]
  set radius [expr {min($radius, ($x1 - $x0) / 2.0, ($y1 - $y0) / 2.0)}]

  # Straight edges, inset by the corner radius.
  ::board::_putRect $img $color [expr {$x0 + $radius}] [expr {$y0 - $half}] \
      [expr {$x1 - $radius}] [expr {$y0 + $half}]
  ::board::_putRect $img $color [expr {$x0 + $radius}] [expr {$y1 - $half}] \
      [expr {$x1 - $radius}] [expr {$y1 + $half}]
  ::board::_putRect $img $color [expr {$x0 - $half}] [expr {$y0 + $radius}] \
      [expr {$x0 + $half}] [expr {$y1 - $radius}]
  ::board::_putRect $img $color [expr {$x1 - $half}] [expr {$y0 + $radius}] \
      [expr {$x1 + $half}] [expr {$y1 - $radius}]

  # Corners: a ring around each corner point, kept to its quadrant.
  foreach {cx cy sx sy} [list \
      [expr {$x0 + $radius}] [expr {$y0 + $radius}] -1 -1 \
      [expr {$x1 - $radius}] [expr {$y0 + $radius}]  1 -1 \
      [expr {$x0 + $radius}] [expr {$y1 - $radius}] -1  1 \
      [expr {$x1 - $radius}] [expr {$y1 - $radius}]  1  1] {
    set outer [expr {$radius + $half}]
    set inner [expr {$radius - $half}]
    for {set y [expr {int(floor($cy - $outer))}]} \
        {$y <= [expr {int(ceil($cy + $outer))}]} {incr y} {
      set dy [expr {$y + 0.5 - $cy}]
      if {$dy * $sy < 0} { continue }
      set outer2 [expr {$outer * $outer - $dy * $dy}]
      if {$outer2 <= 0} { continue }
      set xo [expr {sqrt($outer2)}]
      set inner2 [expr {$inner * $inner - $dy * $dy}]
      if {$inner2 > 0} {
        set xi [expr {sqrt($inner2)}]
        if {$sx < 0} {
          ::board::_putRect $img $color [expr {$cx - $xo}] $y \
              [expr {$cx - $xi}] [expr {$y + 1}]
        } else {
          ::board::_putRect $img $color [expr {$cx + $xi}] $y \
              [expr {$cx + $xo}] [expr {$y + 1}]
        }
      } else {
        if {$sx < 0} {
          ::board::_putRect $img $color [expr {$cx - $xo}] $y \
              $cx [expr {$y + 1}]
        } else {
          ::board::_putRect $img $color $cx $y \
              [expr {$cx + $xo}] [expr {$y + 1}]
        }
      }
    }
  }
}

# Distance from a point to a line segment, used to draw a thick arrow shaft
# into a photo image.
#
proc ::board::_segmentDistance {px py x0 y0 x1 y1} {
  set dx [expr {$x1 - $x0}]
  set dy [expr {$y1 - $y0}]
  set len2 [expr {$dx * $dx + $dy * $dy}]
  if {$len2 == 0} {
    set ex [expr {$px - $x0}]
    set ey [expr {$py - $y0}]
    return [expr {sqrt($ex * $ex + $ey * $ey)}]
  }
  set t [expr {(($px - $x0) * $dx + ($py - $y0) * $dy) / double($len2)}]
  if {$t < 0} { set t 0 } elseif {$t > 1} { set t 1 }
  set ex [expr {$px - ($x0 + $t * $dx)}]
  set ey [expr {$py - ($y0 + $t * $dy)}]
  return [expr {sqrt($ex * $ex + $ey * $ey)}]
}

# Point-in-triangle test for the arrowhead.
#
proc ::board::_pointInTriangle {px py ax ay bx by cx cy} {
  set d1 [expr {($px - $bx) * ($ay - $by) - ($ax - $bx) * ($py - $by)}]
  set d2 [expr {($px - $cx) * ($by - $cy) - ($bx - $cx) * ($py - $cy)}]
  set d3 [expr {($px - $ax) * ($cy - $ay) - ($cx - $ax) * ($py - $ay)}]
  set neg [expr {($d1 < 0) || ($d2 < 0) || ($d3 < 0)}]
  set pos [expr {($d1 > 0) || ($d2 > 0) || ($d3 > 0)}]
  return [expr {!($neg && $pos)}]
}

# Draw a solid arrow into a photo image: a thick round-capped shaft and a
# triangular head.  Tk photos have no line primitive, so each scanline is
# filled with one put.
#
proc ::board::_drawArrowIntoPhoto {img width height x0 y0 x1 y1 thickness color} {
  set dx [expr {$x1 - $x0}]
  set dy [expr {$y1 - $y0}]
  set len [expr {sqrt($dx * $dx + $dy * $dy)}]
  if {$len <= 0} { return }
  set ux [expr {$dx / $len}]
  set uy [expr {$dy / $len}]
  set head [expr {3.3 * $thickness}]
  set half [expr {1.65 * $thickness}]
  set r [expr {$thickness / 2.0}]

  # Stop the shaft at the base of the head.  Its round cap then reaches into
  # the head instead of poking out past the point.
  set bx [expr {$x1 - $ux * $head}]
  set by [expr {$y1 - $uy * $head}]

  set minX [expr {int(floor(min($x0, $bx) - $r - 1))}]
  set maxX [expr {int(ceil(max($x0, $bx) + $r + 1))}]
  set minY [expr {int(floor(min($y0, $by) - $r - 1))}]
  set maxY [expr {int(ceil(max($y0, $by) + $r + 1))}]
  if {$minX < 0} { set minX 0 }
  if {$minY < 0} { set minY 0 }
  if {$maxX >= $width} { set maxX [expr {$width - 1}] }
  if {$maxY >= $height} { set maxY [expr {$height - 1}] }

  for {set y $minY} {$y <= $maxY} {incr y} {
    set yc [expr {$y + 0.5}]
    set lo -1
    set hi -1
    for {set x $minX} {$x <= $maxX} {incr x} {
      if {[::board::_segmentDistance [expr {$x + 0.5}] $yc \
              $x0 $y0 $bx $by] <= $r} {
        if {$lo < 0} { set lo $x }
        set hi $x
      } elseif {$lo >= 0} {
        break
      }
    }
    if {$lo >= 0} {
      $img put $color -to $lo $y [expr {$hi + 1}] [expr {$y + 1}]
    }
  }

  set px [expr {-$uy}]
  set py [expr {$ux}]
  set ax [expr {$bx + $px * $half}]
  set ay [expr {$by + $py * $half}]
  set cx [expr {$bx - $px * $half}]
  set cy [expr {$by - $py * $half}]

  set minX [expr {int(floor(min($x1, min($ax, $cx))))}]
  set maxX [expr {int(ceil(max($x1, max($ax, $cx))))}]
  set minY [expr {int(floor(min($y1, min($ay, $cy))))}]
  set maxY [expr {int(ceil(max($y1, max($ay, $cy))))}]
  if {$minX < 0} { set minX 0 }
  if {$minY < 0} { set minY 0 }
  if {$maxX >= $width} { set maxX [expr {$width - 1}] }
  if {$maxY >= $height} { set maxY [expr {$height - 1}] }

  for {set y $minY} {$y <= $maxY} {incr y} {
    set yc [expr {$y + 0.5}]
    set lo -1
    set hi -1
    for {set x $minX} {$x <= $maxX} {incr x} {
      if {[::board::_pointInTriangle [expr {$x + 0.5}] $yc \
              $x1 $y1 $ax $ay $cx $cy]} {
        if {$lo < 0} { set lo $x }
        set hi $x
      } elseif {$lo >= 0} {
        break
      }
    }
    if {$lo >= 0} {
      $img put $color -to $lo $y [expr {$hi + 1}] [expr {$y + 1}]
    }
  }
}

# Draw an arrow between two squares of a board image.  The shaft starts and
# ends inside the squares, with the same offsets as
# ::board::mark::DrawArrowEx: ten percent of the way across an empty square,
# and half of that for a square holding a piece, so the arrow does not cover
# it.
#
proc ::board::_putSquareArrow {img width height geom board from to thickness color} {
  lassign [dict get $geom $from] l0 t0 r0 b0
  lassign [dict get $geom $to] l1 t1 r1 b1
  set x0 [expr {($l0 + $r0) / 2.0}]
  set y0 [expr {($t0 + $b0) / 2.0}]
  set x1 [expr {($l1 + $r1) / 2.0}]
  set y1 [expr {($t1 + $b1) / 2.0}]

  set dX [expr {$x1 - $x0}]
  set dY [expr {$y1 - $y0}]
  if {$dX == 0 && $dY == 0} { return }
  if {abs($dX) > abs($dY)} {
    set edge [expr {$dX > 0 ? $r0 : $l0}]
    set offX [expr {($edge - $x0) * 0.1}]
    set offY [expr {$offX * $dY / $dX}]
  } else {
    set edge [expr {$dY > 0 ? $b0 : $t0}]
    set offY [expr {($edge - $y0) * 0.1}]
    set offX [expr {$offY * $dX / $dY}]
  }

  set sx [expr {$x0 + $offX}]
  set sy [expr {$y0 + $offY}]
  set ex [expr {$x1 - $offX}]
  set ey [expr {$y1 - $offY}]
  if {[string index $board $from] ne "."} {
    set sx [expr {$x0 + $offX * 5}]
    set sy [expr {$y0 + $offY * 5}]
  }
  if {[string index $board $to] ne "."} {
    set ex [expr {$x1 - $offX * 5}]
    set ey [expr {$y1 - $offY * 5}]
  }
  ::board::_drawArrowIntoPhoto $img $width $height \
      $sx $sy $ex $ey $thickness $color
}

# Draw one of the round badges the board places on a square corner into a
# photo image: $corner is "ne" for the annotation badge (upper right) or "nw"
# for the evaluation badge (upper left).  A badge that would hang over the
# board's edge is nudged inside, like ::board::mark::DrawNag.
#
proc ::board::_putBadge {img x y size scale text fill textColor corner \
    boardLeft boardRight boardTop} {
  # Fit the actual 5x7 glyph bounds inside an inscribed rectangle. At
  # scale one, enlarge the disk if necessary (e.g. +/- on 80px squares).
  set shown [string map [list "\u00BD" "1/2"] $text]
  set glyphWidth [expr {max(1, 6 * [string length $shown] - 1)}]
  set fit [expr {int(sqrt(2) * ($size - 1) / max($glyphWidth, 7))}]
  set scale [expr {max(1, min($scale, $fit))}]
  set halfW [expr {$glyphWidth * $scale / 2.0 + 0.5}]
  set halfH [expr {7 * $scale / 2.0 + 0.5}]
  set size [expr {max($size, ceil(hypot($halfW, $halfH)) + 1)}]

  if {$corner eq "ne"} {
    if {$x + $size > $boardRight} { set x [expr {$x - $size}] }
  } else {
    if {$x - $size < $boardLeft} { set x [expr {$x + $size}] }
  }
  if {$y - $size < $boardTop} { set y [expr {$y + $size}] }

  ::board::_putDisk $img $x $y $size $fill
  ::board::_putGlyphText $img $text $textColor $x $y $scale
}

# ::board::saveImage
#   Saves the position shown by board $w as a PNG file.
#
#   The image is composed from the same square and piece photos that
#   ::board::update draws with, so it needs only Tk's built-in PNG support
#   (Tk 8.6 and later).  Unlike a window capture it does not need TkImg
#   (libtk-img), which is not available everywhere scidCommunity runs.
#
#   $psize overrides the exported square size; 0 picks a printable default.
#   $coords adds the file and rank labels in a margin around the board.
#
#   What the board shows is drawn too, so the image matches the screen: the
#   arrows and coloured squares in the position's comment (while Show Marks is
#   on), and, following the Moves preferences, the last-move arrow, the
#   annotation and evaluation badges and the result beside the kings.
#
#   Returns $filename.
#
proc ::board::saveImage {w filename {psize 0} {coords 1}} {
  if {![winfo exists $w.bd]} {
    error "board does not exist: $w"
  }
  if {$psize <= 0} { set psize [::board::imageSize] }
  if {$psize <= 0} {
    error "no piece images are loaded"
  }
  set king $::board::letterToPiece(K)$psize
  foreach name [list $king bgl$psize bgd$psize] {
    if {[lsearch -exact [image names] $name] < 0} {
      error "no images are loaded for board size $psize"
    }
  }

  set board $::board::_data($w)
  if {[string length $board] < 64} {
    set board [sc_pos board]
  }

  set border $::board::_border($w)
  set poffset [expr {[image height $king] - $psize}]
  set headroom [expr {$poffset > 0 ? $poffset : 0}]
  set boardSize [expr {$psize * 8 + $border * 9}]

  set scale [expr {max(2, $psize / 45)}]
  set glyphW [expr {5 * $scale}]
  set glyphH [expr {7 * $scale}]
  set margin [expr {$coords ? $glyphH + 14 : 0}]

  set width [expr {$boardSize + 2 * $margin}]
  set height [expr {$boardSize + $headroom + 2 * $margin}]
  set left $margin
  set top [expr {$margin + $headroom}]

  set img [image create photo -width $width -height $height]
  try {
    # A light, print-friendly background for the margin and the gaps between
    # squares.  The labels use the dark colour of the same scheme.
    $img put $::squareColor_lite -to 0 0 $width $height

    # The board shows the marks recorded in the position's comment (%cal,
    # %csl and the Scid draw commands) only while Show Marks is on, so the
    # image follows the same switch.
    set showMarks [expr {(![info exists ::board::_showMarks($w)] ||
        $::board::_showMarks($w)) &&
        (![info exists ::board::_hideMarks($w)] || !$::board::_hideMarks($w))}]
    set marks [expr {[info exists ::board::_mark($w)] ?
        $::board::_mark($w) : {}}]

    # A "full" mark paints its square instead of the square texture, like
    # ::board::colorSquare.  Collect the colour each square ends up with;
    # the last mark on a square wins, as it does on the board.
    array set fullColor {}
    if {$showMarks} {
      foreach mark $marks {
        lassign $mark type sq1 sq2 color
        if {$type eq "full" && $color ne "" && $sq1 >= 0 && $sq1 <= 63 &&
            [::board::isValidColor $color]} {
          set fullColor($sq1) $color
        }
      }
    }

    set sqGeom [dict create]
    set fileLabels {}
    set rankLabels {}
    # Draw from the top rank down, like ::board::update: a tall piece on a
    # lower rank then overlaps the square above instead of being overwritten
    # by it.
    for {set d 0} {$d < 64} {incr d} {
      set row [expr {$d / 8}]
      set col [expr {$d % 8}]
      if {$::board::_flip($w)} {
        set sq [expr {$row * 8 + (7 - $col)}]
      } else {
        set sq [expr {(7 - $row) * 8 + $col}]
      }
      set x [expr {$left + $border + $col * ($psize + $border)}]
      set y [expr {$top + $border + $row * ($psize + $border)}]
      set sqCX($sq) [expr {$x + $psize / 2}]
      set sqCY($sq) [expr {$y + $psize / 2}]
      set sqL($sq) $x
      set sqT($sq) $y
      set sqR($sq) [expr {$x + $psize}]
      set sqB($sq) [expr {$y + $psize}]
      dict set sqGeom $sq [list $x $y [expr {$x + $psize}] [expr {$y + $psize}]]

      # The board draws a filled rectangle first and a texture image over it.
      # In solid-colour mode that texture is transparent, so the fill is
      # what shows and has to be in the image too.
      set color [::board::defaultColor $sq]
      set textured 1
      if {[info exists fullColor($sq)]} {
        set color $fullColor($sq)
        set textured 0
      }
      $img put [list [list $color]] -to $x $y [expr {$x + $psize}] [expr {$y + $psize}]

      if {$textured} {
        set square bgd$psize
        if {($sq + $sq / 8) % 2} { set square bgl$psize }
        $img copy $square -compositingrule overlay -to $x $y
      }

      set piece [string index $board $sq]
      if {$piece ne "." && $piece ne ""} {
        set pimg $::board::letterToPiece($piece)$psize
        if {[lsearch -exact [image names] $pimg] >= 0} {
          # Same placement as ::board::update: tall pieces are centred on the
          # square and get the extra headroom at the top of the image.
          set xc [expr {$x + $psize / 2}]
          set yc [expr {$y + $psize / 2 - $poffset / 2}]
          set px [expr {$xc - [image width $pimg] / 2}]
          set py [expr {$yc - [image height $pimg] / 2}]
          $img copy $pimg -compositingrule overlay -to $px $py
        }
      }

      if {$coords} {
        if {$row == 7} {
          lappend fileLabels [list [string index [::board::san $sq] 0] $col]
        }
        if {$col == 0} {
          lappend rankLabels [list [string index [::board::san $sq] 1] $row]
        }
      }
    }

    # Arrows and shapes drawn with the board's marking tools are stored in
    # the position's comment and shown by ::board::update in list order, so
    # the image draws them in the same order.  "full" marks were painted
    # with their square above.
    if {$showMarks} {
      # DrawText deletes text$square and mark$square before drawing. Resolve
      # those deletions before painting pixels; arrows have a separate tag,
      # and full marks change the square fill rather than adding an item.
      set visibleMarks {}
      foreach mark $marks {
        lassign $mark type from to color
        if {$type eq "text" && $from >= 0 && $from <= 63} {
          set visibleMarks [lmap prior $visibleMarks {
            lassign $prior priorType priorFrom
            if {$priorFrom == $from &&
                $priorType in {text circle disk square tux}} { continue }
            set prior
          }]
        }
        lappend visibleMarks $mark
      }
      foreach mark $visibleMarks {
        lassign $mark type from to color
        if {$from < 0 || $from > 63} { continue }
        # A malformed mark, such as one with an unknown colour name, is
        # skipped rather than losing the whole screenshot; ::board::update
        # skips it on the board for the same reason.
        catch {
          switch -- $type {
            circle {
              ::board::_putRing $img $sqCX($from) $sqCY($from) \
                  [expr {$psize * 0.94 / 2.0}] [expr {$psize * 0.06}] $color
            }
            disk {
              ::board::_putDisk $img $sqCX($from) $sqCY($from) \
                  [expr {$psize * 0.6 / 2.0}] $color
            }
            square {
              set inset [expr {$psize * (1.0 - 0.94) / 2.0}]
              ::board::_putRoundRect $img \
                  [expr {$sqL($from) + $inset}] [expr {$sqT($from) + $inset}] \
                  [expr {$sqR($from) - $inset}] [expr {$sqB($from) - $inset}] \
                  [expr {$psize * 0.94 * 0.25}] [expr {max(2, $psize * 0.06)}] \
                  $color
            }
            tux {
              # DrawTux chooses the largest available photo fitting the square.
              foreach len {32 16} {
                if {$len <= $psize &&
                    [info exists ::board::mark::tux${len}x${len}]} {
                  $img copy tux${len}x${len} -compositingrule overlay -to \
                      [expr {$sqCX($from) - $len / 2}] \
                      [expr {$sqCY($from) - $len / 2}]
                  break
                }
              }
            }
            text {
              ::board::_putGlyphText $img [string index $to 0] $color \
                  $sqCX($from) $sqCY($from) \
                  [expr {max(1, round($psize * 0.8 * 0.7 / 7.0))}]
            }
            arrow {
              if {$to >= 0 && $to <= 63} {
                ::board::_putSquareArrow $img $width $height $sqGeom $board \
                    $from $to [expr {$psize * 0.1}] $color
              }
            }
          }
        }
      }
    }

    # The last move's arrow and badges follow the Moves preferences, like the
    # board.  A screenshot has no canvas to read them from, so they are drawn
    # into the photo.
    set moveUCI ""
    catch {set moveUCI [string trim [sc_game info previousMoveUCI]]}
    if {[string length $moveUCI] >= 4} {
      set from [::board::sq [string range $moveUCI 0 1]]
      set to   [::board::sq [string range $moveUCI 2 3]]
    } else {
      set from -1
      set to -1
    }

    if {$from >= 0 && $from <= 63 && $to >= 0 && $to <= 63} {
      set markColor [expr {[info exists ::highlightLastMoveColor] ?
          $::highlightLastMoveColor : "grey"}]

      if {[info exists ::arrowLastMove] && $::arrowLastMove} {
        ::board::_putSquareArrow $img $width $height $sqGeom $board \
            $from $to [expr {$psize * 0.1}] $markColor
      }

      # The annotation and evaluation badges, and the final result beside the
      # kings, are part of the last-move display.
      set showNag [expr {[info exists ::highlightLastMoveNag] &&
          $::highlightLastMoveNag}]
      set showEval [expr {[info exists ::highlightLastMoveEval] &&
          $::highlightLastMoveEval}]
      if {$showNag || $showEval} {
        set nag ""
        catch {set nag [sc_pos getNags]}
        set badgeSize [expr {$psize / 5.0}]
        set badgeScale [expr {max(1, round($badgeSize / 7.0))}]
        # ::board::mark::DrawNag clamps a badge against the canvas edges, not
        # the visible board, so the image clamps it in the same places.
        set badgeRight [expr {$left + 8 * $psize}]

        if {$showNag} {
          lassign [::board::_lastMoveAnnotationBadge $nag] sym fill
          if {$sym ne ""} {
            ::board::_putBadge $img $sqR($to) $sqT($to) $badgeSize \
                $badgeScale $sym $fill white ne $left $badgeRight $top
          }
        }
        if {$showEval} {
          lassign [::board::_lastMoveEvaluationBadge $nag] sym fill
          if {$sym ne ""} {
            ::board::_putBadge $img $sqL($to) $sqT($to) $badgeSize \
                $badgeScale $sym $fill white nw $left $badgeRight $top
          }
        }
        if {$showNag} {
          foreach badge [::board::_resultBadges $board] {
            lassign $badge sq sym fill textColor
            if {$sq < 0 || $sq > 63} { continue }
            ::board::_putBadge $img $sqR($sq) $sqT($sq) $badgeSize \
                $badgeScale $sym $fill $textColor ne $left $badgeRight $top
          }
        }
      }
    }

    if {$coords} {
      set labelColor $::squareColor_dark
      set fileY [expr {$top + $boardSize + ($margin - $glyphH) / 2}]
      foreach item $fileLabels {
        lassign $item ch col
        set x [expr {$left + $border + $col * ($psize + $border) +
                     ($psize - $glyphW) / 2}]
        ::board::_putGlyph $img $ch $labelColor $x $fileY $scale
      }
      set rankX [expr {($margin - $glyphW) / 2}]
      foreach item $rankLabels {
        lassign $item ch row
        set y [expr {$top + $border + $row * ($psize + $border) +
                     ($psize - $glyphH) / 2}]
        ::board::_putGlyph $img $ch $labelColor $rankX $y $scale
      }
    }

    $img write -format png $filename
  } finally {
    image delete $img
  }
  return $filename
}

# ::board::saveImageDialog
#   Asks for a filename (pre-filled with the next free position-N.png) and
#   saves the board as a PNG image.
#
proc ::board::saveImageDialog {w} {
  set dir "."
  if {[info exists ::initialDir(image)] &&
      [file isdirectory $::initialDir(image)] &&
      $::initialDir(image) ne "."} {
    set dir $::initialDir(image)
  } elseif {[info exists ::initialDir(base)] &&
            [file isdirectory $::initialDir(base)] &&
            $::initialDir(base) ne "."} {
    set dir $::initialDir(base)
  }

  set initial [::board::nextImageFile $dir]
  set types [list [list [tr ScreenshotFileType] [list .png]]]
  set filename [tk_getSaveFile \
      -parent . \
      -title [tr ScreenshotTitle] \
      -initialdir $dir \
      -initialfile [file tail $initial] \
      -filetypes $types \
      -defaultextension ".png"]
  if {$filename eq ""} { return }
  set selected $filename

  # The dialog offers PNG only, but a typed name can still carry another
  # extension.  Replace a known image extension and append .png otherwise,
  # rather than writing PNG data into a .jpg file.
  set ext [string tolower [file extension $filename]]
  if {$ext ne ".png"} {
    if {[lsearch -exact {.jpg .jpeg .gif .bmp .tif .tiff} $ext] >= 0} {
      set filename "[string range $filename 0 end-[string length $ext]].png"
    } else {
      append filename ".png"
    }
  }

  # Tk confirms replacement of the name the user selected.  If normalization
  # changed that name, confirm the destination that will actually be written.
  if {$filename ne $selected && [file exists $filename]} {
    set answer [tk_messageBox -parent . -type yesno -icon warning \
        -default no -title [tr ScreenshotTitle] \
        -message "[tr ScreenshotOverwrite]\n\n$filename"]
    if {[string tolower $answer] ne "yes"} { return }
  }

  if {[catch {::board::saveImage $w $filename} err]} {
    tk_messageBox -parent . -type ok -icon error \
        -title [tr ScreenshotTitle] \
        -message "[tr ScreenshotError]\n\n$err"
    return
  }

  set ::initialDir(image) [file dirname $filename]
  catch {
    ::board::setInfo $w [list "[tr ScreenshotSaved] [file tail $filename]" ""]
  }
  return $filename
}

proc ::board::isFlipped {w} {
  return $::board::_flip($w)
}

# ::board::flipAuto
#   Sometimes SCID wants to automatically rotate the board,
#   i.e. when playing a game or loading a game with the "FlipB" flag set.
#   This function flip the board, but allow to restore the last state
#   (rotated, not rotated) selected by the user
#   @newstate:  0 ->white bottom
#               1 ->black bottom
#              -1 ->restore previous state
#
proc ::board::flipAuto {w {newstate -1}} {
  if {$newstate == -1} {
    if {[info exists ::board::flipAuto_($w)]} {::board::flip $w $::board::flipAuto_($w)}
    return
  }
  set tmp $::board::_flip($w)
  if {[info exists ::board::flipAuto_($w)]} { set tmp $::board::flipAuto_($w) }
  ::board::flip $w $newstate
  set ::board::flipAuto_($w) $tmp
}

# ::board::flip
#   Rotate the board 180 degrees.
#
proc ::board::flip {w {newstate -1}} {
  if {! [info exists ::board::_flip($w)]} { return }
  catch {unset ::board::flipAuto_($w)}
  if {$newstate == $::board::_flip($w)} { return }
  set flip [expr {1 - $::board::_flip($w)} ]
  set ::board::_flip($w) $flip

  # Swap squares:
  for {set i 0} {$i < 32} {incr i} {
    set swap [expr {63 - $i}]
    set coords(South) [$w.bd coords sq$i]
    set coords(North) [$w.bd coords sq$swap]
    $w.bd coords sq$i    $coords(North)
    $w.bd coords sq$swap $coords(South)
  }

  # Change coordinate labels:
  for {set i 1} {$i <= 8} {incr i} {
    set value [expr {9 - [$w.lrank$i cget -text]} ]
    $w.lrank$i configure -text $value
    $w.rrank$i configure -text $value
  }
  if {$flip} {
    foreach file {a b c d e f g h} newvalue {h g f e d c b a} {
      $w.tfile$file configure -text $newvalue
      $w.bfile$file configure -text $newvalue
    }
  } else {
    foreach file {a b c d e f g h} {
      $w.tfile$file configure -text $file
      $w.bfile$file configure -text $file
    }
  }
  ::board::flipNames_ $w $flip
  ::board::coords $w $::board::_coords($w)
  ::board::update $w
  ::board::drawEvalBar_ $w
  # A presentation board follows the main board's orientation.
  if {$w eq ".main.board" &&
      [llength [info commands ::windows::present::syncFlip]]} {
    ::windows::present::syncFlip
  }
  return $w
}
################################################################################
# ::board::material
# displays material balance
################################################################################
proc ::board::configureMaterialBar { w } {
  foreach i { W B } {
      set width [expr $::board::_size($w) * 8 - [winfo width $w.player$i.name] - [winfo width $w.player$i.elo] - \
                 [winfo width $w.player$i.clock] - [winfo width $w.player$i.tomove] - \
                 [winfo width $w.player$i.mval] ]
      set len [$w.player$i.materialDiff cget -width]
      if { $width < $len && $::board::_matDiff($i,$w) > 0 } {
          grid $w.player$i.materialDiff -row 1 -column 1 -sticky e -columnspan 5
          grid $w.player$i.mval -row 1 -column 6 -sticky news
      } else {
          grid $w.player$i.materialDiff -row 0 -column 3 -sticky e -columnspan 1
          grid $w.player$i.mval -row 0 -column 4 -sticky news
      }
  }
}
proc ::board::material {w} {
  if {![winfo exists $w.playerW.materialDiff]} { return }
  set matDiff 0
  set mat(W) ""
  set mat(B) ""
  set ::board::_matDiff(W,$w) 0
  set ::board::_matDiff(B,$w) 0
  $w.playerW.materialDiff delete material
  $w.playerB.materialDiff delete material

  set board [string range $::board::_data($w) 0 63]
  set p 0
  set n 0
  set b 0
  set r 0
  set q 0
  for {set i 0} {$i < [string length $board]} {incr i} {
    set ch [string index $board $i]
    switch -- $ch {
      p {incr p -1; incr matDiff -1}
      P {incr p; incr matDiff 1}
      n {incr n -1; incr matDiff -3}
      N {incr n; incr matDiff 3}
      b {incr b -1; incr matDiff -3}
      B {incr b; incr matDiff 3}
      r {incr r -1; incr matDiff -5}
      R {incr r; incr matDiff 5}
      q {incr q -1; incr matDiff -9}
      Q {incr q; incr matDiff 9}
    }
  }
  if {$matDiff < 0} {
      set ::board::_matValB($w) "+[expr abs($matDiff)] "
      set ::board::_matValW($w) ""
  } elseif {$matDiff > 0} {
      set ::board::_matValW($w) "+$matDiff "
      set ::board::_matValB($w) ""
  } else {
      set ::board::_matValW($w) ""
      set ::board::_matValB($w) ""
  }
  foreach pType {q r b n p} {
    set count [expr "\$$pType"]
    set side ""
    if {$count < 0} {
      set count [expr abs($count)]
      set side B
    } elseif {$count > 0} {
      set side W
    }
    if { $side ne "" } {
        for {set i 0} {$i<$count} {incr i} {
            append mat($side) $pType
            incr ::board::_matDiff($side,$w)
        }
    }
  }
  # Each side shows the enemy pieces it captured, in the captured pieces' own
  # colours, on its side-coloured player bar (black pieces on White's cream
  # bar, white pieces on Black's black bar).
  $w.playerW.materialDiff configure -background #EAE0C8
  $w.playerB.materialDiff configure -background black
  ::board::addMaterial $w.playerW.materialDiff $mat(W) b
  ::board::addMaterial $w.playerB.materialDiff $mat(B) w
  ::board::configureMaterialBar $w
}

proc ::board::addMaterial { w pieces c} {
  set count [string length $pieces]
  set wi [expr $count * 18]
  set h [$w cget -height]
  set y [expr $h / 2]
  $w configure -width $wi
  for {set i 0} {$i<$count} {incr i} {
    set x [expr $i * 18 + 9]
    set piece [string index $pieces $i]
    $w create image $x $y -image $c${piece}20 -tag material
  }
}
# Show or hide the material row of one board. The state comes from the caller
# (the shared setting), never from a blind flip, so the row and its controls
# cannot drift apart.
proc ::board::showMaterial {w on} {
  set ::board::_showmat($w) [expr {$on ? 1 : 0}]
  if {!$::board::_showmat($w)} {
    set ::board::_matDiff(W,$w) 0
    set ::board::_matDiff(B,$w) 0
    set ::board::_matValW($w) ""
    set ::board::_matValB($w) ""
    if { [winfo exists $w.playerW] } {
        $w.playerW.materialDiff delete material
        $w.playerB.materialDiff delete material
        grid forget $w.playerW.materialDiff
        grid forget $w.playerB.materialDiff
        grid forget $w.playerW.mval
        grid forget $w.playerB.mval
    }
  } else {
    if { [winfo exists $w.playerW] } {
        grid $w.playerW.materialDiff -row 0 -column 3 -sticky e
        grid $w.playerB.materialDiff -row 0 -column 3 -sticky e
        grid $w.playerW.mval -row 0 -column 4 -sticky news
        grid $w.playerB.mval -row 0 -column 4 -sticky news
    }
  }
  ::board::update $w
  return $::board::_showmat($w)
}

proc ::board::toggleMaterial {w} {
  return [::board::showMaterial $w [expr {!$::board::_showmat($w)}]]
}

################################################################################
# draw coordinates on the board
# sq: square c: character pos: 0=left,bottom  1=right,top
# use dark and lite from colorscheme as fontcolor:
#     lite on dark squares and dark on lite squares
################################################################################
proc ::board::drawInnerCoords { w sq c pos fontsize color} {
    set box [::board::mark::GetBox $w.bd $sq 1.0]
    set len [expr int([lindex $box 4])]
    if { [string is digit $c] } {
        set x   [expr [lindex $box 0] + $pos * ($len - $fontsize)]
        set y   [expr [lindex $box 1] + $fontsize ]
    } else {
        set x   [expr [lindex $box 0] ]
        set y   [expr [lindex $box 3] - $fontsize - $pos * ($len - 2 * $fontsize)]
        # avoid collision a1 and h8 in the upper right square
        if { $pos && (($::board::_flip($w) && $c eq "h") || (!$::board::_flip($w) && $c eq "a")) } {
            set x [expr $x + $fontsize]
        }
    }
    $w.bd create text $x $y -fill $color \
        -font [list font_Regular $fontsize ] \
        -text $c \
        -anchor w \
        -tag innercoords
}

# ::board::innercoords
#   Add or remove coordinates on the square on the board.
#   0 (no coords), 1 (left and bottom beside board ), 2 (all sides beside board),
#   3 (left and bottom, on board ), 4 (all sides on board)
proc ::board::innercoords {w} {
    $w.bd delete innercoords
    if {$::board::_coords($w) < 3 } {
        return
    }
    # Use 20% of square for fontsize, but not larger than font_small
    set fontSize [expr int($::board::_size($w) / 5) ]
    set size [font configure font_Small -size]
    if { $fontSize > $size } { set fontSize $size }
    if { ! $::board::_flip($w) } {
        set ch_l [list a c e g 1 3 5 7]
        set ch_d [list b d f h 2 4 6 8]
        set sq_bl_l [list 0 2 4 6 0 16 32 48]
        set sq_tr_d [list 56 58 60 62 7 23 39 55]
        set sq_bl_d [list 1 3 5 7 8 24 40 56]
        set sq_tr_l [list 57 59 61 63 15 31 47 63]
    } else {
        set ch_d [list 1 3 5 7 a c e g]
        set ch_l [list h f d b 8 6 4 2]
        set sq_bl_d [list 7 23 39 55 56 58 60 62]
        set sq_tr_l [list 0 16 32 48 0 2 4 6]
        set sq_bl_l [list 63 61 59 57 63 47 31 15]
        set sq_tr_d [list 7 5 3 1 56 40 24 8]
    }
    if {$::board::_coords($w) >= 3 } {
        foreach sq $sq_bl_l ch $ch_l {
            drawInnerCoords $w $sq $ch 0 $fontSize $::squareColor_lite
        }
        foreach sq $sq_bl_d ch  $ch_d {
            drawInnerCoords $w $sq $ch 0 $fontSize $::squareColor_dark
        }
    }
    if {$::board::_coords($w) == 4 } {
        foreach sq $sq_tr_l ch $ch_d {
            drawInnerCoords $w $sq $ch 1 $fontSize $::squareColor_lite
        }
        foreach sq $sq_tr_d ch  $ch_l {
            drawInnerCoords $w $sq $ch 1 $fontSize $::squareColor_dark
        }
    }
}

# ::board::coords
#   Configure coordinates around the edge of the board or on the board
#   Toggle ::board::_coords between 0 (no coords), 1 (left and bottom beside board ),
#   2 (all sides beside board), 3 (left and bottom, on board ), 4 (all sides on board)
proc ::board::coords {w {coordstype ""}} {
  # if coordstype is set then use it, else toggle between options
  if { $coordstype eq "" } {
    set coordstype [expr {1 + $::board::_coords($w)} ]
    if { $coordstype > 4 } { set coordstype 0 }
  }
  if { $coordstype >= 0 && $coordstype <= 4 } {
    set ::board::_coords($w) $coordstype
  }

  if {$coordstype == 1 } {
    for {set i 1} {$i <= 8} {incr i} {
      grid configure $w.lrank$i
      grid remove $w.rrank$i
    }
    foreach i {a b c d e f g h} {
      grid remove $w.tfile$i
      grid configure $w.bfile$i
    }
  } elseif {$coordstype == 2 } {
    for {set i 1} {$i <= 8} {incr i} {
      grid configure $w.lrank$i
      grid configure $w.rrank$i
    }
    foreach i {a b c d e f g h} {
      grid configure $w.tfile$i
      grid configure $w.bfile$i
    }
  } else {
    for {set i 1} {$i <= 8} {incr i} {
        grid remove $w.lrank$i
        grid remove $w.rrank$i
    }
    foreach i {a b c d e f g h} {
        grid remove $w.tfile$i
        grid remove $w.bfile$i
    }
  }
  ::board::innercoords $w

  return $coordstype
}

# ::board::animate
#   Check for board changes that appear to be a valid chess move,
#   and start animating the move if applicable.
#
proc ::board::animate {w oldboard newboard} {
  global animateDelay
  if {$animateDelay <= 0} { return }

  # Find which squares differ between the old and new boards:
  set diffcount 0
  set difflist [list]
  for {set i 0} {$i < 64} {incr i} {
    if {[string index $oldboard $i] != [string index $newboard $i]} {
      incr diffcount
      lappend difflist $i
    }
  }

  # Check the number of differences could mean a valid move:
  if {$diffcount < 2  ||  $diffcount > 4} { return }

  for {set i 0} {$i < $diffcount} {incr i} {
    set sq($i) [lindex $difflist $i]
    set old($i) [string index $oldboard $sq($i)]
    set new($i) [string index $newboard $sq($i)]
  }

  set from -1
  set to -1
  set from2 -1
  set to2 -1
  set captured -1
  set capturedPiece "."

  if {$diffcount == 4} {
    # Check for making/unmaking a castling move:
    set castlingList [list 4 6 7 5 60 62 63 61 4 2 0 3 60 58 56 59]

    foreach {kfrom kto rfrom rto} $castlingList {
      if {[lsort $difflist] == [lsort [list $kfrom $kto $rfrom $rto]]} {
        if {[string tolower [string index $oldboard $kfrom]] == "k"  &&
          [string tolower [string index $oldboard $rfrom]] == "r"  &&
          [string tolower [string index $newboard $kto]] == "k"  &&
          [string tolower [string index $newboard $rto]] == "r"} {
          # A castling move animation.
          # Move the rook back to initial square until animation is complete:
          lassign [::board::midSquare $w $rfrom] rx ry
          $w.bd coords p$rto $rx [expr {$ry - int($::board::_poffset($w)/2)}]
          set from $kfrom
          set to $kto
          set from2 $rfrom
          set to2 $rto
        } elseif {[string tolower [string index $newboard $kfrom]] == "k"  &&
          [string tolower [string index $newboard $rfrom]] == "r"  &&
          [string tolower [string index $oldboard $kto]] == "k"  &&
          [string tolower [string index $oldboard $rto]] == "r"} {
          lassign [::board::midSquare $w $rto] rx ry
          $w.bd coords p$rfrom $rx [expr {$ry - int($::board::_poffset($w)/2)}]
          set from $kto
          set to $kfrom
          set from2 $rto
          set to2 $rfrom
        }
      }
    }
  }

  if {$diffcount == 3} {
    # Three squares are different, so check for an En Passant capture:
    foreach i {0 1 2} {
      foreach j {0 1 2} {
        foreach k {0 1 2} {
          if {$i == $j  ||  $i == $k  ||  $j == $k} { continue }
          # Check for an en passant capture from i to j with the enemy
          # pawn on k:
          if {$old($i) == $new($j) && $old($j) == "." && $new($k) == "."  &&
            (($old($i) == "p" && $old($k) == "P") ||
            ($old($i) == "P" && $old($k) == "p"))} {
            set from $sq($i)
            set to $sq($j)
          }
          # Check for undoing an en-passant capture from j to i with
          # the enemy pawn on k:
          if {$old($i) == $new($j) && $old($k) == "." && $new($i) == "."  &&
            (($old($i) == "p" && $new($k) == "P") ||
            ($old($i) == "P" && $new($k) == "p"))} {
            set from $sq($i)
            set to $sq($j)
            set captured $sq($k)
            set capturedPiece $new($k)
          }
        }
      }
    }
  }

  if {$diffcount == 2} {
    # Check for a regular move or capture: one old square should have the
    # same (non-empty) piece as the other new square, and at least one
    # of the old or new squares should be empty.

    if {$old(0) != "." && $old(1) != "." && $new(0) != "." && $new(1) != "."} {
      return
    }

    foreach i {0 1} {
      foreach j {0 1} {
        if {$i == $j} { continue }
        if {$old($i) == $new($j)  &&  $old($i) != "."} {
          set from $sq($i)
          set to $sq($j)
          set captured $sq($j)
          set capturedPiece $old($j)
        }

        # Check for a (white or black) pawn promotion from i to j:
        if {($old($i) == "P"  &&  [string is upper $new($j)]  &&
          $sq($j) >= [sq a8]  &&  $sq($j) <= [sq h8])  ||
          ($old($i) == "p"  &&  [string is lower $new($j)]  &&
          $sq($j) >= [sq a1]  &&  $sq($j) <= [sq h1])} {
          set from $sq($i)
          set to $sq($j)
        }

        # Check for undoing a pawn promotion from j to i:
        if {($new($j) == "P"  &&  [string is upper $old($i)]  &&
          $sq($i) >= [sq a8]  &&  $sq($i) <= [sq h8])  ||
          ($new($j) == "p"  &&  [string is lower $old($i)]  &&
          $sq($i) >= [sq a1]  &&  $sq($i) <= [sq h1])} {
          set from $sq($i)
          set to $sq($j)
          set captured $sq($j)
          set capturedPiece $old($j)
        }
      }
    }
  }

  # Check that we found a valid-looking move to animate:
  if {$from < 0  ||  $to < 0} { return }

  # Redraw the captured piece during the animation if necessary:
  if {$capturedPiece != "."  &&  $captured >= 0} {
    ::board::drawPiece $w $captured $capturedPiece tmp_animate
  }

  # Move the animated piece back to its starting point:
  lassign [::board::midSquare $w $from] sx sy
  $w.bd coords p$to $sx [expr {$sy - int($::board::_poffset($w)/2)}]
  $w.bd raise p$to

  # Start the animation:
  set start [clock clicks -milli]
  set ::board::_animate($w,moving) 1
  set ::board::_animate($w) [list $start [expr {$start + $::animateDelay}] $from $to $from2 $to2]
  ::board::_animate $w
}

# ::board::_animate
#   Internal procedure for updating a board move animation.
#
proc ::board::_animate {w} {
  if {! [winfo exists $w]} {
    # the board is gone; nobody will ever finish this animation
    set ::board::_animate($w,moving) 0
    return
  }

  lassign $::board::_animate($w) start end from to from2 to2
  set now [clock clicks -milli]

  # Compute where the moving piece should be displayed and move it:
  set ratio [expr { min(1, double($now - $start) / double($end - $start)) } ]
  set fromMid [::board::midSquare $w $from]
  set toMid [::board::midSquare $w $to]
  set fromX [lindex $fromMid 0]
  set fromY [lindex $fromMid 1]
  set toX [lindex $toMid 0]
  set toY [lindex $toMid 1]
  set x [expr {$fromX + round(($toX - $fromX) * $ratio)} ]
  set y [expr {$fromY + round(($toY - $fromY) * $ratio) - int($::board::_poffset($w)/2)} ]
  $w.bd coords p$to $x $y
  $w.bd raise p$to
  if {$from2 >= 0} {
      # move second piece
      set fromMid [::board::midSquare $w $from2]
      set toMid [::board::midSquare $w $to2]
      set fromX [lindex $fromMid 0]
      set fromY [lindex $fromMid 1]
      set toX [lindex $toMid 0]
      set toY [lindex $toMid 1]
      set x [expr {$fromX + round(($toX - $fromX) * $ratio)} ]
      set y [expr {$fromY + round(($toY - $fromY) * $ratio) - int($::board::_poffset($w)/2)} ]
      $w.bd coords p$to2 $x $y
      $w.bd raise p$to2
  }

  # Schedule another animation update in a few milliseconds:
  if {$now < $end} {
    after 5 "::board::_animate $w"
  } else {
    set ::board::_animate($w,moving) 0
    $w.bd delete tmp_animate
  }
}

# ::board::waitForAnimation
#   Wait for a running move animation to finish, then let Tk redraw.
#   A modal dialog raised on top of a board that is still animating leaves the
#   moving piece where the animation stopped, so every game-over message asks
#   this first. The delay covers the redraw of the final position.
proc ::board::waitForAnimation {{delay 500} {w .main.board}} {
  if {[info exists ::board::_animate($w,moving)] && $::board::_animate($w,moving)} {
    vwait ::board::_animate($w,moving)
  }
  # "update" inside ::board is ::board::update; the global one is ::update
  catch { ::update }
  if {$delay > 0} { after $delay }
}

proc InitBoard {} {
  # Ensure that the current board style is valid:
  if {[lsearch -exact "$::boardStyles" "$::boardStyle"] == -1} {
    set ::boardStyle [lindex $::boardStyles 0]
  }

  setPieceFont "$::boardStyle"
}
InitBoard
# Write the player bar styles before any window exists; ::configure_style and
# addNamesBar keep them in step with the theme.
::board::configurePlayerBarStyles


###
### End of file: board.tcl
###
