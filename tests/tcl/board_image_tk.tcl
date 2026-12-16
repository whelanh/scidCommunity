#!/usr/bin/env wish
# Copyright (C) 2026 Hugh Whelan
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Saving the board as a PNG image:
#
#   xvfb-run -a wish tests/tcl/board_image_tk.tcl
#
# The image is composed from the board's own square and piece photos, so it
# must work without TkImg (libtk-img).  The checks cover a valid PNG of the
# expected size, solid-colour squares, both board orientations, the coordinate
# labels, the last-move arrow, the marks from the position's comment, the
# annotation and evaluation badges, and the automatic position-N.png
# numbering.

set fails 0
set checks 0
proc check {name cond {detail ""}} {
    global fails checks
    incr checks
    if {![uplevel 1 [list expr $cond]]} {
        incr fails
        if {$detail eq ""} { puts "FAIL $name" } else { puts "FAIL $name -- $detail" }
    } else { puts "ok   $name" }
}

# The stubs tcl/board.tcl's load-time InitBoard needs: a piece sheet set, board
# textures, the theme hook, a colour pair, and sc_pos for ::board::new.
namespace eval ::board {}
set root [file normalize [file join [file dirname [info script]] .. ..]]
set ::scidImgDir [file join $root img]
set ::boardStyles {Default}
set ::boardStyle Default
set ::boardSize 40
image create photo texLite -width 20 -height 20
image create photo texDark -width 20 -height 20
set ::boardfile_lite texLite
set ::boardfile_dark texDark
set ::borderwidth 5
set ::squareColor_lite "#ffffff"
set ::squareColor_dark "#888888"
set ::glossOfDanger 0
set ::arrowLastMove 0
set ::highlightLastMoveColor "#ff0000"
set ::highlightLastMoveNag 0
set ::highlightLastMoveEval 0
set ::START "RNBQKBNRPPPPPPPP................................pppppppprnbqkbnr"
set ::NAG ""
set ::MATE 0
set ::ATEND 0
set ::RESULT "*"
set ::MOVEUCI "e2e4"
set ::BOARD $::START
proc tr {s} { return $s }
proc ::applyThemeColor_background {args} {}
proc sc_pos {args} {
    switch -- [lindex $args 0] {
        getNags { return $::NAG }
        isMate  { return $::MATE }
        isAt    { return $::ATEND }
        attacks { return {} }
    }
    return $::BOARD
}
proc sc_game {args} {
    if {[lindex $args 0] eq "tag"} { return $::RESULT }
    if {[lindex $args 1] eq "previousMoveUCI"} { return $::MOVEUCI }
    return ""
}

source [file join $root tcl board.tcl]

set dir [file join [expr {[info exists ::env(TMPDIR)] ? $::env(TMPDIR) : "/tmp"}] \
    "board_image_test_[pid]"]
catch {file delete -force $dir}
file mkdir $dir

::board::new .b 40

# A position with one piece on e1, so the orientation can be checked by
# looking at which square has more than its flat texture colour.
set board [string repeat . 64]
set board [string replace $board 4 4 k]
::board::update .b $board 0

set psize  [::board::imageSize 160]
set border $::board::_border(.b)
set poffset [expr {[image height $::board::letterToPiece(K)$psize] - $psize}]
set boardSize [expr {$psize * 8 + $border * 9}]
set scale [expr {max(2, $psize / 45)}]
set glyphW [expr {5 * $scale}]
set glyphH [expr {7 * $scale}]
set margin [expr {$glyphH + 14}]

# Sample a small grid inside one square.  A square with no piece is a single
# flat colour; a piece adds its own colours.
proc squareColours {img sq psize border poffset margin flip} {
    if {$flip} {
        set col [expr {7 - ($sq % 8)}]
        set row [expr {$sq / 8}]
    } else {
        set col [expr {$sq % 8}]
        set row [expr {7 - $sq / 8}]
    }
    set x [expr {$margin + $border + $col * ($psize + $border)}]
    set y [expr {$margin + $poffset + $border + $row * ($psize + $border)}]
    set step [expr {[expr {$psize / 8}] > 1 ? [expr {$psize / 8}] : 2}]
    set colours {}
    for {set dx 3} {$dx < $psize - 3} {incr dx $step} {
        for {set dy 3} {$dy < $psize - 3} {incr dy $step} {
            lappend colours [$img get [expr {$x + $dx}] [expr {$y + $dy}]]
        }
    }
    return [lsort -unique $colours]
}

proc rectColours {img x y w h} {
    set colours {}
    for {set dx 0} {$dx < $w} {incr dx} {
        for {set dy 0} {$dy < $h} {incr dy} {
            lappend colours [$img get [expr {$x + $dx}] [expr {$y + $dy}]]
        }
    }
    return [lsort -unique $colours]
}

proc readFile {path} {
    set fh [open $path r]
    set data [read $fh]
    close $fh
    return $data
}

puts "\nthe PNG itself"
set f [file join $dir "notflipped.png"]
check "saveImage returns the filename" [expr {[::board::saveImage .b $f] eq $f}]
check "the file exists" [file exists $f]
set fh [open $f rb]
set sig [read $fh 8]
close $fh
check "the file starts with the PNG signature" [expr {$sig eq "\x89PNG\r\n\x1a\n"}]
set png [image create photo -file $f]
check "the width includes the coordinate margins" \
    [expr {[image width $png] == $boardSize + 2 * $margin}] \
    "got [image width $png] want [expr {$boardSize + 2 * $margin}]"
check "the height includes the margins and piece headroom" \
    [expr {[image height $png] == $boardSize + $poffset + 2 * $margin}] \
    "got [image height $png] want [expr {$boardSize + $poffset + 2 * $margin}]"

puts "\nthe squares"
# The test textures are empty, as they are on a solid-colour board: the fill
# underneath the transparent texture must still show the two square colours.
set d1 [squareColours $png 3 $psize $border $poffset $margin 0]
set c1 [squareColours $png 2 $psize $border $poffset $margin 0]
check "an empty square is flat" [expr {[llength $d1] == 1}] "d1=$d1"
check "light and dark squares differ" \
    [expr {[lindex $d1 0] ne [lindex $c1 0]}] "d1=$d1 c1=$c1"

puts "\nthe coordinates"
set fileX [expr {$margin + $border + 3 * ($psize + $border) + ($psize - $glyphW) / 2}]
set fileY [expr {$margin + $poffset + $boardSize + ($margin - $glyphH) / 2}]
set fileColours [rectColours $png $fileX $fileY $glyphW $glyphH]
check "the file letters are in the bottom margin" \
    [expr {[llength $fileColours] > 1}] "colours=$fileColours"
set rankX [expr {($margin - $glyphW) / 2}]
set rankY [expr {$margin + $poffset + $border + 6 * ($psize + $border) +
                 ($psize - $glyphH) / 2}]
set rankColours [rectColours $png $rankX $rankY $glyphW $glyphH]
check "the rank numbers are in the left margin" \
    [expr {[llength $rankColours] > 1}] "colours=$rankColours"

set fNo [file join $dir "nocoords.png"]
::board::saveImage .b $fNo $psize 0
set pngNo [image create photo -file $fNo]
check "coordinates can be turned off" \
    [expr {[image width $pngNo] == $boardSize}] \
    "got [image width $pngNo] want $boardSize"
image delete $pngNo

puts "\nthe last-move arrow"
set ::arrowLastMove 1
set fArrow [file join $dir "arrow.png"]
::board::saveImage .b $fArrow
set pngArrow [image create photo -file $fArrow]
# e2 and e4 are both on the e-file, so the arrow is vertical and its shaft
# crosses the midpoint between their centres.
set e2x [expr {$margin + $border + 4 * ($psize + $border) + $psize / 2}]
set e2y [expr {$margin + $poffset + $border + 6 * ($psize + $border) + $psize / 2}]
set e4y [expr {$margin + $poffset + $border + 4 * ($psize + $border) + $psize / 2}]
set midY [expr {($e2y + $e4y) / 2}]
set arrowColours [rectColours $pngArrow [expr {$e2x - 3}] [expr {$midY - 3}] 6 6]
check "the last-move arrow follows the preference" \
    [expr {[lsearch -exact $arrowColours "255 0 0"] >= 0}] \
    "colours=$arrowColours"
# e4 is above e2, so the arrow points up and its tip is just below the e4
# centre.  The shaft must stop at the head, not poke out above the point.
set tipY [expr {int($e4y + 0.05 * $psize)}]
set aboveColours [rectColours $pngArrow [expr {$e2x - 2}] [expr {$tipY - 8}] 5 6]
check "the shaft does not extend past the arrow point" \
    [expr {[lsearch -exact $aboveColours "255 0 0"] < 0}] \
    "colours=$aboveColours"
image delete $pngArrow
set ::arrowLastMove 0

# Top-left corner of a square in the exported image, for the unflipped board.
proc sqOrigin {sq psize border poffset margin} {
    set col [expr {$sq % 8}]
    set row [expr {7 - $sq / 8}]
    return [list [expr {$margin + $border + $col * ($psize + $border)}] \
                 [expr {$margin + $poffset + $border + $row * ($psize + $border)}]]
}

puts "\nthe marks recorded in the comment"
::board::setmarks .b {
    [%csl Rd4] [%draw full,e5,blue] [%cal Yb1b8] [%draw disk,f2,green]
    [%draw square,c3,orange] [%draw circle,f7,cyan] [%draw X,d5,cyan]
    [%draw arrow,a3,a7,red]
}
::board::showMarks .b 1
set fMarks [file join $dir "marks.png"]
::board::saveImage .b $fMarks
set pngM [image create photo -file $fMarks]

# A full mark paints the whole square, and the square texture is not laid
# over it.
lassign [sqOrigin 36 $psize $border $poffset $margin] x y
set fill [rectColours $pngM [expr {$x + 4}] [expr {$y + 4}] \
    [expr {$psize - 8}] [expr {$psize - 8}]]
check "a full-square mark paints its square" \
    [expr {[llength $fill] == 1 && [lindex $fill 0] eq "0 0 255"}] \
    "colours=$fill"

# A %csl square is the rounded outline the board draws, inset from the edge.
lassign [sqOrigin 27 $psize $border $poffset $margin] x y
set inset [expr {int($psize * 0.03)}]
set cols [rectColours $pngM [expr {$x + $inset - 2}] [expr {$y + $psize / 4}] \
    5 [expr {$psize / 2}]]
check "a csl square rings its square" \
    [expr {[lsearch -exact $cols "255 0 0"] >= 0}] "colours=$cols"

# A %cal arrow runs from the middle of one square to the other.
lassign [sqOrigin 1 $psize $border $poffset $margin] ax ay
lassign [sqOrigin 57 $psize $border $poffset $margin] hx hy
set midX [expr {$ax + $psize / 2}]
set midY [expr {($ay + $hy) / 2 + $psize / 2}]
set cols [rectColours $pngM [expr {$midX - 3}] [expr {$midY - 3}] 6 6]
check "a csl arrow is drawn" \
    [expr {[lsearch -exact $cols "255 255 0"] >= 0}] "colours=$cols"

lassign [sqOrigin 13 $psize $border $poffset $margin] x y
set cols [rectColours $pngM [expr {$x + $psize / 2 - 3}] \
    [expr {$y + $psize / 2 - 3}] 6 6]
check "a disk fills its square" \
    [expr {[lsearch -exact $cols "0 128 0"] >= 0}] "colours=$cols"

lassign [sqOrigin 53 $psize $border $poffset $margin] x y
set cols [rectColours $pngM [expr {$x + $psize / 2 - 2}] \
    [expr {$y + $psize / 2 - int($psize * 0.47)}] 5 5]
check "a circle rings its square" \
    [expr {[lsearch -exact $cols "0 255 255"] >= 0}] "colours=$cols"

lassign [sqOrigin 18 $psize $border $poffset $margin] x y
set cols [rectColours $pngM [expr {$x + $inset - 2}] [expr {$y + $psize / 4}] \
    5 [expr {$psize / 2}]]
check "a square mark rings its square" \
    [expr {[lsearch -exact $cols "255 165 0"] >= 0}] "colours=$cols"

# A text mark is the single character the comment names.
lassign [sqOrigin 35 $psize $border $poffset $margin] x y
set cols [rectColours $pngM [expr {$x + $psize / 4}] [expr {$y + $psize / 4}] \
    [expr {$psize / 2}] [expr {$psize / 2}]]
check "a text mark draws its character" \
    [expr {[lsearch -exact $cols "0 255 255"] >= 0}] "colours=$cols"

# The old [%draw arrow,from,to,color] syntax is an arrow too.
lassign [sqOrigin 16 $psize $border $poffset $margin] ax ay
lassign [sqOrigin 48 $psize $border $poffset $margin] hx hy
set midX [expr {$ax + $psize / 2}]
set midY [expr {($ay + $hy) / 2 + $psize / 2}]
set cols [rectColours $pngM [expr {$midX - 3}] [expr {$midY - 3}] 6 6]
check "a draw arrow is drawn with the arrow colour" \
    [expr {[lsearch -exact $cols "255 0 0"] >= 0}] "colours=$cols"

# Show Marks off hides all of them, as it does on the board.
::board::showMarks .b 0
set fHidden [file join $dir "marks-hidden.png"]
::board::saveImage .b $fHidden
set pngH [image create photo -file $fHidden]
lassign [sqOrigin 36 $psize $border $poffset $margin] x y
check "Show Marks off leaves the square plain" \
    [expr {[lsearch -exact [rectColours $pngH $x $y $psize $psize] "0 0 255"] < 0}]
::board::showMarks .b 1
image delete $pngM $pngH

# Compare exports with the same visible canvas result. This catches stale
# pixels left behind by marks that DrawText removes.
proc markPixels {marks {size 80}} {
    set ::board::_mark(.b) $marks
    ::board::saveImage .b [file join $::dir regression.png] $size 0
    set img [image create photo -file [file join $::dir regression.png]]
    set pixels [$img data]
    image delete $img
    return $pixels
}
set textMark {text 27 X cyan}
foreach shape {circle disk square tux} {
    check "text replaces an earlier $shape" \
        {[markPixels [list [list $shape 27 {} red] $textMark]] eq
         [markPixels [list $textMark]]}
    check "a later $shape preserves earlier text" \
        {[markPixels [list $textMark [list $shape 27 {} red]]] ne
         [markPixels [list [list $shape 27 {} red]]]}
}
check "later text replaces earlier text" \
    {[markPixels [list {text 27 A red} $textMark]] eq [markPixels [list $textMark]]}
check "text preserves arrows" \
    {[markPixels [list {arrow 27 35 red} $textMark]] ne [markPixels [list $textMark]]}
check "invalid full color preserves a previous valid fill" \
    {[markPixels {{full 27 {} blue} {full 27 {} invalid-color}}] eq
     [markPixels {{full 27 {} blue}}]}
check "invalid full color alone uses the normal square" \
    {[markPixels {{full 27 {} invalid-color}}] eq [markPixels {}]}
check "a color name containing spaces is one pixel color" \
    {[markPixels {{full 27 {} {light blue}}}] eq
     [markPixels {{full 27 {} #add8e6}}]}

# Composite the same source photo independently over a plain export.
foreach size {30 40 80} len {16 32 32} {
    markPixels {} $size
    set expected [image create photo -file [file join $dir regression.png]]
    set offset [expr {[image height $::board::letterToPiece(K)$size] - $size}]
    lassign [sqOrigin 27 $size $border $offset 0] x y
    $expected copy tux${len}x${len} -compositingrule overlay -to \
        [expr {$x + ($size - $len) / 2}] [expr {$y + ($size - $len) / 2}]
    check "tux uses the centered ${len}px photo at size $size" \
        {[markPixels {{tux 27 {} red}} $size] eq [$expected data]}
    image delete $expected
}
::board::setmarks .b {}

puts "\nthe annotation and evaluation badges"
foreach c {! ? + - = / # 0 1 2 3 4 5 6 7 8 9} {
    check "the badge font has '$c'" [expr {[llength [::board::_glyph $c]] == 7}]
}

# sc_pos getNags gives only the six suffix annotations as symbols; the
# evaluation NAGs arrive as $<number>, which a plain PGN requires.
check "a numeric annotation NAG is read" \
    [expr {[lindex [::board::_lastMoveAnnotationBadge {$6}] 0] eq "?!"}]
check "a numeric evaluation NAG is read" \
    [expr {[lindex [::board::_lastMoveEvaluationBadge {?! $18}] 0] eq "+-"}]
check "a numeric equality NAG is read" \
    [expr {[lindex [::board::_lastMoveEvaluationBadge {$10}] 0] eq "="}]
check "no NAGs draw no badge" \
    [expr {[::board::_lastMoveAnnotationBadge 0] eq "" &&
           [::board::_lastMoveEvaluationBadge 0] eq ""}]

foreach nag {{$15} {$17} {$19} {$21}} {
    check "$nag has the Black advantage color" \
        {[lindex [::board::_lastMoveEvaluationBadge $nag] 1] eq "#c02020"}
}
foreach nag {{$14} {$16} {$18} {$20}} {
    check "$nag keeps the White advantage color" \
        {[lindex [::board::_lastMoveEvaluationBadge $nag] 1] eq "#207020"}
}
check "plain equality keeps the blue color" \
    {[lindex [::board::_lastMoveEvaluationBadge {$10}] 1] eq "#206080"}

# Every glyph pixel must have badge fill beneath it. Render the fill alone
# as a mask, then compare all glyph pixels, including the small +/- case.
foreach radius {8 16 32} {
    foreach symbol {+/- -/+ =+ += !? ½} {
        set badge [image create photo -width 100 -height 100]
        set mask [image create photo -width 100 -height 100]
        ::board::_putBadge $badge 50 50 $radius 4 $symbol red white nw 0 100 0
        ::board::_putBadge $mask 50 50 $radius 4 $symbol red red nw 0 100 0
        set contained 1
        for {set y 0} {$y < 100} {incr y} {
            for {set x 0} {$x < 100} {incr x} {
                if {[$badge get $x $y] eq "255 255 255" &&
                    [$mask transparency get $x $y]} { set contained 0 }
            }
        }
        check "$symbol strokes stay in the disk at radius $radius" {$contained}
        image delete $badge $mask
    }
}

# e2-e4 is the last move, its NAG carries both badge kinds, and e4's top
# corners are where the board puts them.
set ::NAG "!? +-"
set ::MOVEUCI "e2e4"
set ::highlightLastMoveNag 1
set ::highlightLastMoveEval 1
set fBadge [file join $dir "badges.png"]
::board::saveImage .b $fBadge
set pngB [image create photo -file $fBadge]
lassign [sqOrigin 28 $psize $border $poffset $margin] x y
set annotation [rectColours $pngB [expr {$x + $psize - 20}] \
    [expr {$y - 20}] 40 40]
check "the annotation badge is at the top right" \
    [expr {[lsearch -exact $annotation "48 192 48"] >= 0}] "colours=$annotation"
set evaluation [rectColours $pngB [expr {$x - 20}] [expr {$y - 20}] 40 40]
check "the evaluation badge is at the top left" \
    [expr {[lsearch -exact $evaluation "32 112 32"] >= 0}] "colours=$evaluation"

set ::highlightLastMoveNag 0
set fEval [file join $dir "eval-only.png"]
::board::saveImage .b $fEval
set pngE [image create photo -file $fEval]
set annotation [rectColours $pngE [expr {$x + $psize - 20}] [expr {$y - 20}] 40 40]
check "the annotation badge follows its preference" \
    [expr {[lsearch -exact $annotation "48 192 48"] < 0}] "colours=$annotation"
set evaluation [rectColours $pngE [expr {$x - 20}] [expr {$y - 20}] 40 40]
check "the evaluation badge stays on" \
    [expr {[lsearch -exact $evaluation "32 112 32"] >= 0}] "colours=$evaluation"

# A badge on the top rank is pushed down into the board.
set ::highlightLastMoveNag 1
set ::MOVEUCI "g7h8"
set ::NAG "?!"
set fEdge [file join $dir "edge-badge.png"]
::board::saveImage .b $fEdge
set pngEdge [image create photo -file $fEdge]
lassign [sqOrigin 63 $psize $border $poffset $margin] x y
set badge [rectColours $pngEdge [expr {$x + $psize - 15}] \
    [expr {$y + $psize / 5 - 15}] 30 30]
check "a badge on the top rank moves down" \
    [expr {[lsearch -exact $badge "255 48 48"] >= 0}] "colours=$badge"
image delete $pngB $pngE $pngEdge

puts "\nthe game result beside the kings"
set resBoard [string repeat . 64]
set resBoard [string replace $resBoard 4 4 K]
set resBoard [string replace $resBoard 60 60 k]
set ::BOARD "$resBoard w"
::board::update .b "$resBoard w" 0
set ::MATE 1
set ::RESULT "1-0"
set ::NAG ""
set ::MOVEUCI "e2e4"
set fResult [file join $dir "result.png"]
::board::saveImage .b $fResult
set pngR [image create photo -file $fResult]
lassign [sqOrigin 4 $psize $border $poffset $margin] x y
set white [rectColours $pngR [expr {$x + $psize - 25}] [expr {$y - 25}] 50 50]
check "the winner's badge is beside its king" \
    [expr {[lsearch -exact $white "208 208 208"] >= 0}] "colours=$white"
set glyph [rectColours $pngR [expr {$x + $psize - 8}] [expr {$y - 8}] 16 16]
check "the winner's badge carries a symbol" \
    [expr {[lsearch -exact $glyph "48 48 48"] >= 0}] "colours=$glyph"
lassign [sqOrigin 60 $psize $border $poffset $margin] x y
set black [rectColours $pngR [expr {$x + $psize - 25}] \
    [expr {$y - 25 + $psize / 5}] 50 50]
check "the loser's badge is beside its king" \
    [expr {[lsearch -exact $black "48 48 48"] >= 0}] "colours=$black"
set glyph [rectColours $pngR [expr {$x + $psize - 8}] \
    [expr {$y + $psize / 5 - 8}] 16 16]
check "the loser's badge carries a symbol" \
    [expr {[lsearch -exact $glyph "208 208 208"] >= 0}] "colours=$glyph"

# A drawn game shows a half beside each king, drawn as 1/2 because the
# bitmap font has no half glyph.
set ::MATE 0
set ::ATEND 1
set ::RESULT "="
set fDraw [file join $dir "draw.png"]
::board::saveImage .b $fDraw
set pngD [image create photo -file $fDraw]
lassign [sqOrigin 4 $psize $border $poffset $margin] x y
set glyph [rectColours $pngD [expr {$x + $psize - 12}] [expr {$y - 12}] 24 24]
check "a drawn game draws its half" \
    [expr {[lsearch -exact $glyph "48 48 48"] >= 0}] "colours=$glyph"
image delete $pngR $pngD
set ::ATEND 0

# Leave the board as the following checks expect it.
set ::MATE 0
set ::RESULT "*"
set ::NAG ""
set ::MOVEUCI "e2e4"
set ::highlightLastMoveNag 0
set ::highlightLastMoveEval 0
::board::setmarks .b {}
::board::update .b $board 0

puts "\nthe orientation"
# Not flipped: e1 (square 4) is bottom-left; d1 (square 3) is empty.
check "white starts at the bottom" \
    [expr {[llength [squareColours $png 4 $psize $border $poffset $margin 0]] > 1}] \
    "e1 should hold the black king"

::board::flip .b
set f2 [file join $dir "flipped.png"]
::board::saveImage .b $f2
set png2 [image create photo -file $f2]
check "flipping moves e1 to the top" \
    [expr {[llength [squareColours $png2 4 $psize $border $poffset $margin 1]] > 1}] \
    "e1 should still hold the black king"
check "flipping leaves an empty square flat" \
    [expr {[llength [squareColours $png2 3 $psize $border $poffset $margin 1]] == 1}] \
    "d1 should be empty after the flip"
image delete $png $png2

puts "\nautomatic numbering"
set ndir [file join $dir "numbers"]
file mkdir $ndir
foreach n {1 2 4} {
    close [open [file join $ndir "position-$n.png"] w]
}
foreach name {other-99.png position-x.png position-10.PNG position-08.png} {
    close [open [file join $ndir $name] w]
}
check "the next free number is used" \
    [expr {[file tail [::board::nextImageFile $ndir]] eq "position-11.png"}] \
    "got [file tail [::board::nextImageFile $ndir]]"
check "a different prefix is independent" \
    [expr {[file tail [::board::nextImageFile $ndir "diagram"]] eq "diagram-1.png"}]
check "an empty directory starts at one" \
    [expr {[file tail [::board::nextImageFile [file join $dir "fresh"]]] eq "position-1.png"}]

set odir [file join $dir "octal"]
file mkdir $odir
close [open [file join $odir "position-010.png"] w]
check "a leading-zero suffix is decimal" \
    [expr {[file tail [::board::nextImageFile $odir]] eq "position-11.png"}] \
    "got [file tail [::board::nextImageFile $odir]]"
set pdir [file join $dir "padded"]
file mkdir $pdir
close [open [file join $pdir "position-08.png"] w]
check "an invalid-octal-looking suffix does not stop the dialog" \
    [expr {[file tail [::board::nextImageFile $pdir]] eq "position-9.png"}] \
    "got [file tail [::board::nextImageFile $pdir]]"

puts "\nthe save dialog helper"
set ::dialogDir [file join $dir "dialog"]
file mkdir $::dialogDir
set ::dialogArgs {}
proc tk_getSaveFile {args} {
    set ::dialogArgs $args
    return [file join $::dialogDir "typed.jpg"]
}
set ::initialDir(image) $::dialogDir
set saved [::board::saveImageDialog .b]
check "a typed image extension becomes .png" \
    [expr {[file extension $saved] eq ".png"}] "got $saved"
check "the dialog file was written" [expr {[file exists $saved]}]
check "the dialog offers the next number" \
    [expr {[lindex $::dialogArgs [expr {[lsearch -exact $::dialogArgs "-initialfile"] + 1}]] eq "position-1.png"}] \
    "args=$::dialogArgs"
check "the chosen directory is remembered" \
    [expr {$::initialDir(image) eq $::dialogDir}]

# A typed extension is normalized before the file is written.  Tk confirmed
# the typed name, not the normalized one, so the normalized destination needs
# its own confirmation when it already exists.
set existing [file join $::dialogDir "existing.png"]
set fh [open $existing w]
puts -nonewline $fh "old"
close $fh
proc tk_getSaveFile {args} { return [file join $::dialogDir "existing.jpg"] }
set ::overwriteAsked 0
proc tk_messageBox {args} { incr ::overwriteAsked; return "no" }
set result [::board::saveImageDialog .b]
check "an existing normalized destination is confirmed" \
    [expr {$::overwriteAsked == 1}]
check "cancelling the overwrite writes nothing" \
    [expr {$result eq "" && [readFile $existing] eq "old"}] \
    "result='$result' content='[readFile $existing]'"
proc tk_messageBox {args} { return "yes" }
set result [::board::saveImageDialog .b]
check "confirming the overwrite saves the image" \
    [expr {$result eq $existing && [file size $existing] > 10}] \
    "result='$result' size='[file size $existing]'"

proc tk_getSaveFile {args} { return "" }
check "cancel saves nothing" [expr {[::board::saveImageDialog .b] eq ""}]

puts "\nthe material row"
# The material canvases draw the 20 px piece images; use a set that has them
# (the default board style in the app does).
setPieceFont "Neo-Wood"
set ::gamePlayers(nameW) "White"
set ::gamePlayers(nameB) "Black"
proc materialImages {canvas} {
    set out {}
    foreach id [$canvas find withtag material] {
        lappend out [$canvas itemcget $id -image]
    }
    return $out
}
proc ::showMaterialChanged {} { ::board::showMaterial .b $::gameInfo(showMaterial) }
proc ttk_canvas {path args} { return [canvas $path {*}$args] }
proc ::applyThemeStyle {args} {}
set ::gameInfo(showMaterial) 0
::board::addNamesBar .b gamePlayers
set ::squareColor_lite "#f0d9b5"

# A level position leaves the row blank (the state is on the control).
::board::update .b $::START 0
::board::showMaterial .b 1
check "a level position draws no material pieces" \
    [expr {[materialImages .b.playerW.materialDiff] eq "" &&
           [materialImages .b.playerB.materialDiff] eq ""}] \
    "W=[materialImages .b.playerW.materialDiff] B=[materialImages .b.playerB.materialDiff]"
check "a level position leaves both totals empty" \
    [expr {$::board::_matValW(.b) eq "" && $::board::_matValB(.b) eq ""}] \
    "W='$::board::_matValW(.b)' B='$::board::_matValB(.b)'"

# White captured a black queen (an extra white queen) and Black captured two
# white knights (both white knights gone). Each row draws its captured enemy
# pieces in their own colour.
set mboard $::START
set mboard [string replace $mboard 36 36 "Q"]
set mboard [string replace $mboard 1 1 "."]
set mboard [string replace $mboard 6 6 "."]
::board::update .b $mboard 0
check "White's row draws the black queen White captured" \
    [expr {[materialImages .b.playerW.materialDiff] eq "bq20"}] \
    "got [materialImages .b.playerW.materialDiff]"
check "Black's row draws the white knights Black captured" \
    [expr {[materialImages .b.playerB.materialDiff] eq "wn20 wn20"}] \
    "got [materialImages .b.playerB.materialDiff]"
# The player bars are side-coloured, and the material rows sit directly on
# them: White's cream bar (#EAE0C8) carries the black pieces White captured,
# Black's black bar carries the white pieces Black captured.  No theme lookup
# and no colour chip.
proc barStyle {widget option} {
    set style [$widget cget -style]
    return [ttk::style lookup $style $option ""]
}
::board::update .b $mboard 0
check "White's material row sits on the cream White bar" \
    [expr {[.b.playerW.materialDiff cget -background] eq "#EAE0C8"}] \
    "got '[.b.playerW.materialDiff cget -background]'"
check "Black's material row sits on the black Black bar" \
    [expr {[.b.playerB.materialDiff cget -background] eq "black"}] \
    "got '[.b.playerB.materialDiff cget -background]'"
check "White's bar frame takes the cream side colour" \
    [expr {[barStyle .b.playerW -background] eq "#EAE0C8"}] \
    "style=[.b.playerW cget -style] bg='[barStyle .b.playerW -background]'"
check "White's bar labels use dark text on the cream side colour" \
    [expr {[barStyle .b.playerW.name -background] eq "#EAE0C8" &&
           [barStyle .b.playerW.name -foreground] eq "#1a1a1a" &&
           [barStyle .b.playerW.clock -background] eq "#EAE0C8" &&
           [barStyle .b.playerW.mval -foreground] eq "#1a1a1a"}] \
    "name bg='[barStyle .b.playerW.name -background]' fg='[barStyle .b.playerW.name -foreground]'"
check "Black's bar frame takes the black side colour" \
    [expr {[barStyle .b.playerB -background] eq "black"}] \
    "style=[.b.playerB cget -style] bg='[barStyle .b.playerB -background]'"
check "Black's bar labels use light text on the black side colour" \
    [expr {[barStyle .b.playerB.name -background] eq "black" &&
           [barStyle .b.playerB.name -foreground] eq "#f2f2f2" &&
           [barStyle .b.playerB.clock -background] eq "black" &&
           [barStyle .b.playerB.mval -foreground] eq "#f2f2f2"}] \
    "name bg='[barStyle .b.playerB.name -background]' fg='[barStyle .b.playerB.name -foreground]'"
check "the colour sliver frames are gone" \
    [expr {![winfo exists .b.playerW.color] && ![winfo exists .b.playerB.color]}]
check "the to-move squares sit on their side bars" \
    [expr {[.b.playerW.tomove cget -background] eq "#EAE0C8" &&
           [.b.playerB.tomove cget -background] eq "black"}] \
    "W='[.b.playerW.tomove cget -background]' B='[.b.playerB.tomove cget -background]'"
# The material canvases are plain canvas widgets with the chrome off, so no
# style border or Tk focus highlight draws a box around the captured pieces.
check "White's material row has no border or focus ring" \
    [expr {[.b.playerW.materialDiff cget -borderwidth] == 0 &&
           [.b.playerW.materialDiff cget -highlightthickness] == 0}] \
    "borderwidth=[.b.playerW.materialDiff cget -borderwidth] highlightthickness=[.b.playerW.materialDiff cget -highlightthickness]"
check "Black's material row has no border or focus ring" \
    [expr {[.b.playerB.materialDiff cget -borderwidth] == 0 &&
           [.b.playerB.materialDiff cget -highlightthickness] == 0}] \
    "borderwidth=[.b.playerB.materialDiff cget -borderwidth] highlightthickness=[.b.playerB.materialDiff cget -highlightthickness]"
check "the to-move squares keep no border or focus ring" \
    [expr {[.b.playerW.tomove cget -borderwidth] == 0 &&
           [.b.playerW.tomove cget -highlightthickness] == 0 &&
           [.b.playerB.tomove cget -borderwidth] == 0 &&
           [.b.playerB.tomove cget -highlightthickness] == 0}]

# The canvases addNamesBar builds take the same side colours at creation.
frame .matbar
::board::addNamesBar .matbar gamePlayers
check "a new row's canvases are created on the side bars" \
    [expr {[.matbar.playerW.materialDiff cget -background] eq "#EAE0C8" &&
           [.matbar.playerB.materialDiff cget -background] eq "black"}] \
    "W='[.matbar.playerW.materialDiff cget -background]' B='[.matbar.playerB.materialDiff cget -background]'"
check "a new row's material canvases have no border or focus ring" \
    [expr {[.matbar.playerW.materialDiff cget -borderwidth] == 0 &&
           [.matbar.playerW.materialDiff cget -highlightthickness] == 0 &&
           [.matbar.playerB.materialDiff cget -borderwidth] == 0 &&
           [.matbar.playerB.materialDiff cget -highlightthickness] == 0}] \
    "W=[.matbar.playerW.materialDiff cget -borderwidth]/[.matbar.playerW.materialDiff cget -highlightthickness] B=[.matbar.playerB.materialDiff cget -borderwidth]/[.matbar.playerB.materialDiff cget -highlightthickness]"
destroy .matbar
check "the material row is shown while it is on" \
    [expr {[grid info .b.playerW.materialDiff] ne "" &&
           [grid info .b.playerB.materialDiff] ne ""}]

::board::showMaterial .b 0
check "turning it off hides the row" \
    [expr {[grid info .b.playerW.materialDiff] eq "" &&
           [grid info .b.playerB.materialDiff] eq "" &&
           [materialImages .b.playerW.materialDiff] eq "" &&
           $::board::_matValW(.b) eq ""}]

puts "\nthe material toolbar button"
namespace eval ::icon {}
namespace eval ::utils::tooltip {}
proc ::utils::tooltip::Set {w args} { set ::tooltipText($w) [lindex $args end] }
proc ttk_text {path args} { return [text $path -height 2 -width 1] }
proc autoscrollBars {args} {}
set ::MB3 3
array set ::tr {FlipBoard FlipBoard ShowHideMaterial ShowHideMaterial
    ShowHideEvalBar ShowHideEvalBar ShowHideCoords ShowHideCoords
    SelectMarker SelectMarker}
foreach n {tb_start tb_prev tb_next tb_end tb_flip tb_material tb_score
           tb_coords_small tb_player tb_gameinfo tb_SelectMarker} {
    catch { image create photo ::icon::$n -width 16 -height 16 }
}
foreach n {tb_BD_BackToMainline tb_BD_VarDelete tb_BD_VarLeave tb_BD_Start
           tb_BD_End tb_BD_SetupBoard tb_BD_Flip tb_BD_SelectMarker
           tb_BD_Material tb_BD_Scorebar tb_BD_Layout} {
    catch { image create photo $n -width 16 -height 16 }
}
::board::addInfoBar .b gameInfoBar
set matButton .b.bar.material
check "the toolbar material control is a checkbutton" \
    [expr {[winfo class $matButton] eq "TCheckbutton"}] \
    "class=[winfo class $matButton]"
check "it is bound to the shared material setting" \
    [expr {[$matButton cget -variable] eq "::gameInfo(showMaterial)"}] \
    "variable='[$matButton cget -variable]'"
set ::gameInfo(showMaterial) 1
::board::showMaterial .b 1
update idletasks
check "the row is shown again before the click" \
    [expr {[grid info .b.playerW.materialDiff] ne "" &&
           [grid info .b.playerB.materialDiff] ne ""}]
check "it shows the selected look while the setting is on" \
    [expr {[$matButton instate selected]}]
$matButton invoke
check "clicking it turns the setting off and hides the row" \
    [expr {$::gameInfo(showMaterial) == 0 && !$::board::_showmat(.b)}] \
    "setting=$::gameInfo(showMaterial) showmat=$::board::_showmat(.b)"
update idletasks
check "it leaves the selected look when switched off" \
    [expr {![$matButton instate selected]}]
$matButton invoke
check "clicking it again turns the material row back on" \
    [expr {$::gameInfo(showMaterial) == 1 && $::board::_showmat(.b) == 1}]
update idletasks
check "and it shows the selected look again" \
    [expr {[$matButton instate selected]}]
::board::showMaterial .b 0
set ::gameInfo(showMaterial) 0

puts "\nthe eval-bar tooltip"
::board::updateEvalBar .b "1.27"
check "a numeric score is written as a signed pawn value" \
    [expr {$::tooltipText(.b.score) eq "+1.27"}] "got '$::tooltipText(.b.score)'"
::board::updateEvalBar .b "-0.45"
check "a negative score keeps its sign" \
    [expr {$::tooltipText(.b.score) eq "-0.45"}] "got '$::tooltipText(.b.score)'"
::board::updateEvalBar .b "0.00"
check "a zero score shows +0.00" \
    [expr {$::tooltipText(.b.score) eq "+0.00"}] "got '$::tooltipText(.b.score)'"
::board::updateEvalBar .b "+M12"
check "a positive mate keeps its spelling" \
    [expr {$::tooltipText(.b.score) eq "+M12"}] "got '$::tooltipText(.b.score)'"
::board::updateEvalBar .b "-M5"
check "a negative mate keeps its spelling" \
    [expr {$::tooltipText(.b.score) eq "-M5"}] "got '$::tooltipText(.b.score)'"
# The tooltip is set while the bar is still hidden, so it is right when the
# bar is shown later.
check "the tooltip was set on a hidden bar" \
    [expr {$::board::_evalbarShow(.b) == 0 && $::tooltipText(.b.score) eq "-M5"}]
::board::updateEvalBar .b ""
check "an empty score clears the tooltip" \
    [expr {$::tooltipText(.b.score) eq ""}] "got '$::tooltipText(.b.score)'"

puts "\nthe comment score for the eval bar"
lassign [::board::evalBarScoreFromComment {[%eval +15.00]}] cVal cText
check "a comment evaluation is not clipped for the bar" \
    [expr {abs($cVal - 15.0) < 0.0001}] "got '$cVal'"
check "its tooltip text is the app spelling" \
    [expr {$cText eq "+15.00"}] "got '$cText'"
lassign [::board::evalBarScoreFromComment {[%eval #12]}] cVal cText
check "a comment mate in 12 is spelled +M12" \
    [expr {$cVal eq "+M12" && $cText eq "+M12"}] "got '$cVal' '$cText'"
lassign [::board::evalBarScoreFromComment {[%eval #-5]}] cVal cText
check "a comment mate against White is spelled -M5" \
    [expr {$cVal eq "-M5" && $cText eq "-M5"}] "got '$cVal' '$cText'"
lassign [::board::evalBarScoreFromComment {:M5}] cVal cText
check "a :M5 comment is spelled +M5" \
    [expr {$cVal eq "+M5" && $cText eq "+M5"}] "got '$cVal' '$cText'"
lassign [::board::evalBarScoreFromComment {-M3}] cVal cText
check "a -M3 comment is spelled -M3" \
    [expr {$cVal eq "-M3" && $cText eq "-M3"}] "got '$cVal' '$cText'"
lassign [::board::evalBarScoreFromComment {+1.234}] cVal cText
check "a bare comment score keeps its value and spells it %+.2f" \
    [expr {abs($cVal - 1.234) < 0.0001 && $cText eq "+1.23"}] "got '$cVal' '$cText'"
lassign [::board::evalBarScoreFromComment "no evaluation here"] cVal cText
check "a comment without a score gives nothing for the bar" \
    [expr {$cVal eq "" && $cText eq ""}] "got '$cVal' '$cText'"

puts "\nthe eval-bar range"
::board::setEvalBarRange 4
::board::toggleEvalBar .b
proc countTicks {w} {
    set n 0
    foreach id [$w.score find withtag nl] {
        if {[$w.score type $id] eq "line" || [$w.score type $id] eq "rectangle"} { incr n }
    }
    return $n
}
check "the default range draws ticks every pawn from -3 to +3" \
    [expr {[countTicks .b] == 7}] "ticks=[countTicks .b]"
::board::setEvalBarRange 10
check "setting the range stores it and updates the board" \
    [expr {$::board::evalBarRange == 10 && $::board::_evalbarMaxScore(.b) == 10}]
check "the visible bar redraws with the wider range" \
    [expr {[countTicks .b] == 19}] "ticks=[countTicks .b]"
::board::new .bRange 40
check "a new board is created at the stored range" \
    [expr {$::board::_evalbarMaxScore(.bRange) == 10}]
::board::setEvalBarRange 99
check "a range above 20 is clamped" \
    [expr {$::board::evalBarRange == 20 && $::board::_evalbarMaxScore(.b) == 20}]
::board::updateEvalBar .b 15.0 "+15.00"
set barH $::board::_evalbarHeight(.b)
set midY [lindex [.b.score coords barUp] 3]
check "range 20 draws a stored +15.00 three quarters up" \
    [expr {abs(abs($midY - $barH / 2.0) / (($barH + 2.0) / 2.0) - 0.75) < 0.02}] \
    "height=$barH midY=$midY"
check "the bar keeps the unclipped value and its tooltip text" \
    [expr {$::board::_evalbarScore(.b) == 15.0 &&
           $::tooltipText(.b.score) eq "+15.00"}] \
    "score='$::board::_evalbarScore(.b)' tooltip='$::tooltipText(.b.score)'"
::board::setEvalBarRange 4
set topY [lindex [.b.score coords barUp] 3]
check "at range 4 the same score clamps to the end of the bar" \
    [expr {abs(abs($topY - $barH / 2.0) / (($barH + 2.0) / 2.0) - 1.0) < 0.01}] \
    "height=$barH midY=$topY"
::board::setEvalBarRange 20
set midY2 [lindex [.b.score coords barUp] 3]
check "raising the range redraws the stored score at three quarters" \
    [expr {abs(abs($midY2 - $barH / 2.0) / (($barH + 2.0) / 2.0) - 0.75) < 0.02}] \
    "height=$barH midY=$midY2"
check "and the redraw keeps the tooltip text" \
    [expr {$::tooltipText(.b.score) eq "+15.00"}] "got '$::tooltipText(.b.score)'"
::board::setEvalBarRange 2
check "a range below 4 falls back to 4" \
    [expr {$::board::evalBarRange == 4 && $::board::_evalbarMaxScore(.b) == 4}]
check "an invalid range falls back to 4" \
    [expr {[::board::setEvalBarRange "wide"] == 4}]
::board::toggleEvalBar .b

puts "\nthe eval-bar tooltip refreshes in place"
# The real tooltip layer replaces the recording stub used above.
source [file join $root tcl utils tklib_tooltip.tcl]
proc ::utils::tooltip::Set {args} {
    set msg [lindex $args end]
    if {[string match "-*" $msg]} {
        set args [lreplace $args end end " $msg"]
    }
    ::tooltip::tooltip {*}$args
}
::tooltip::tooltip delay 100
if {!$::board::_evalbarShow(.b)} { ::board::toggleEvalBar .b }
pack .b
wm geometry . 900x900+0+0
update
event generate .b.score <Motion> -warp 1 -x 5 -y 5
update
set ptrw [winfo containing {*}[winfo pointerxy .b.score]]
check "the pointer is over the eval bar" [expr {$ptrw eq ".b.score"}] "at '$ptrw'"
set tb $::tooltip::G(TOPLEVEL)
::board::updateEvalBar .b "1.27"
event generate .b.score <Enter>
set ::waited 0
after 180 {set ::waited 1}
vwait ::waited
update
set tipMapped [expr {[winfo exists $tb] && [winfo ismapped $tb]}]
set tipText ""
if {[winfo exists $tb]} { set tipText [$tb.f.label cget -text] }
check "hovering the bar shows the score" \
    [expr {$tipMapped && $tipText eq "+1.27"}] \
    "mapped=$tipMapped text='$tipText'"
::board::updateEvalBar .b "2.00"
update idletasks
set tipText ""
if {[winfo exists $tb]} { set tipText [$tb.f.label cget -text] }
check "a score change refreshes the tooltip in place" \
    [expr {[winfo ismapped $tb] && $tipText eq "+2.00"}] \
    "text='$tipText'"
::board::updateEvalBar .b ""
update
check "an empty score still clears the tooltip" \
    [expr {![winfo ismapped $tb]}]
::board::updateEvalBar .b "1.27"
event generate .b.score <Enter>
::board::updateEvalBar .b "2.00"
set ::waited 0
after 180 {set ::waited 1}
vwait ::waited
update
set tipText [$tb.f.label cget -text]
check "an update during the hover delay shows the later score" \
    [expr {[winfo ismapped $tb] && $tipText eq "+2.00"}] \
    "text='$tipText'"
::board::updateEvalBar .b ""
::tooltip::tooltip delay 500

file delete -force $dir
puts "\n$checks checks, $fails failures"
exit [expr {$fails > 0}]
