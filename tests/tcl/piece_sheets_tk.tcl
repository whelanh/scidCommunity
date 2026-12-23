# Copyright (C) 2026 Hugh Whelan
# SPDX-License-Identifier: GPL-2.0-or-later
#
# piece_sheets_tk.tcl -- which file of a piece set is used for which size.
#
#   xvfb-run -a wish tests/tcl/piece_sheets_tk.tcl
#
# Changing from a set with a 20-pixel sheet to one without it left no images
# for the captured pieces, and drawing them raised an error in the middle of
# ::notify::PosChanged. This runs the real setPieceFont on sets made here and
# on the ones the program ships.

package require Tk
wm withdraw .

set fails 0
set checks 0
proc checkEq {name got want} {
    incr ::checks
    if {$got eq $want} {
        puts "  ok   $name"
    } else {
        incr ::fails
        puts "  FAIL $name -- got '$got' want '$want'"
    }
}

set root [file normalize [file join [file dirname [info script]] .. ..]]
proc readFile {args} {
    set fh [open [file join $::root {*}$args] r]
    fconfigure $fh -encoding utf-8
    set text [read $fh]
    close $fh
    return $text
}
foreach name {pieceSheets loadPieceSheet setPieceFont} {
    if {![regexp "\nproc $name .*?\n\}\n" [readFile tcl board.tcl] text]} {
        error "cannot find proc $name"
    }
    eval $text
}
proc SetBoardTextures {} {}

# ------------------------------------------------------------ made-up sets --
set tmp [file join [pwd] piece-sheets-test-[pid]]
# A sheet in one colour, whose pieces are $width pixels wide.
proc makeSheet {set file width colour} {
    file mkdir [file join $::tmp pieces $set]
    set img [image create photo -width [expr {$width * 12}] -height $width]
    $img put $colour -to 0 0 [expr {$width * 12}] $width
    $img write [file join $::tmp pieces $set $file] -format png
    image delete $img
}
proc colour {img} { return [format "#%02x%02x%02x" {*}[lrange [$img get 3 3] 0 2]] }

set code [catch {
    set ::scidImgDir $tmp
    set ::boardSize 40
    makeSheet Neo-Wood nw_20.png 20 #ff0000
    makeSheet Neo-Wood nw_40.png 40 #ff0000
    makeSheet Small    small_40.png 40 #00ff00
    makeSheet Small    small_60.png 50 #00ff00
    makeSheet Plain    sheet.png 30 #0000ff

    puts "== a set without a sheet for the captured pieces =="
    set ::boardStyle Neo-Wood
    setPieceFont Neo-Wood
    checkEq "the default set has size 20" $::boardSizes {20 40}
    set ::boardStyle Small
    setPieceFont Small
    checkEq "the other set does not offer size 20 for the board" $::boardSizes {40 60}
    checkEq "  the captured pieces come from the default set" [colour bq20] #ff0000
    checkEq "  and the board's from the set" [colour bq40] #00ff00
    checkEq "  the empty square of size 20 exists too" [image width e20] 20

    puts "\n== the size of a sheet =="
    checkEq "the file name says which square it is for" [image width wk60] 50
    set ::boardStyle Plain
    setPieceFont Plain
    checkEq "without a number in the name it is the pieces' width" $::boardSizes 30
} err opts]
file delete -force $tmp
if {$code} { return -options $opts $err }

# -------------------------------------------------------- the shipped sets --
puts "\n== the sets of the program =="
set ::scidImgDir [file join $root img]
foreach set {3D-brown 3Dbw 3DLB} {
    set ::boardStyle $set
    setPieceFont $set
    checkEq "$set is drawn one step smaller than its square" [image width wk60] 55
}
foreach dir [lsort [glob -type d -directory [file join $::scidImgDir pieces] *]] {
    set ::boardStyle Neo-Wood
    setPieceFont Neo-Wood
    set ::boardStyle [file tail $dir]
    setPieceFont $::boardStyle
    set missing {}
    foreach size [concat 20 $::boardSizes] {
        foreach p {e wp wn wb wr wq wk bp bn bb br bq bk} {
            if {[catch {image width $p$size}]} { lappend missing $p$size }
        }
    }
    checkEq "[file tail $dir] has every image after a change of set" $missing {}
}

puts "\n== the Material search window =="
# Its icons are made when the file is loaded, before its first setting.
set text [readFile tcl search material.tcl]
namespace eval ::search::material {}
eval [string range $text 0 [string first "\nset ignoreColors" $text]]
set before [matSearch_wn data]
set ::boardStyle Blindfold
setPieceFont Blindfold
checkEq "a change of set leaves its icons alone" [expr {[matSearch_wn data] eq $before}] 1
checkEq "  which are not invisible" [matSearch_wn transparency get 10 12] 0

puts "\n$checks checks, $fails failures"
exit [expr {$fails > 0}]
