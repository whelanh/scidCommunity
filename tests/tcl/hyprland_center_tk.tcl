#!/usr/bin/env wish
# Copyright (C) 2026 Tommaso Bergamasco
# SPDX-License-Identifier: GPL-2.0-or-later
#
# hyprland_center_tk.tcl -- where ::centerWindowHyprland puts a dialog.
#
#   wish tests/tcl/hyprland_center_tk.tcl
#   xvfb-run -a wish tests/tcl/hyprland_center_tk.tcl
#
# Under XWayland the screen is all the monitors together, so a dialog centred
# on it can be cut in two by the edge between them. It goes over the main
# window instead. The test windows bypass the window manager, so the places
# checked are the ones asked for.

set fails 0
set checks 0
proc checkEq {label got want} {
    incr ::checks
    if {$got eq $want} {
        puts "  ok   $label"
    } else {
        incr ::fails
        puts "  FAIL $label -- got '$got' want '$want'"
    }
}

set root [file normalize [file join [file dirname [info script]] .. ..]]
source [file join $root tcl windows.tcl]

# Waits ms with the event loop running.
proc settle {ms} {
    after $ms {set ::settled 1}
    vwait ::settled
}
proc place {w width height {x ""} {y ""}} {
    if {![winfo exists $w]} {
        toplevel $w
        wm overrideredirect $w 1
    }
    wm geometry $w ${width}x${height}
    if {$x ne ""} { wm geometry $w +$x+$y }
}
proc dialog {w width height} {
    toplevel $w
    wm overrideredirect $w 1
    frame $w.f -width $width -height $height
    pack $w.f
    update
}
proc pos {w} {
    update
    return "[winfo rootx $w] [winfo rooty $w]"
}

set sw [winfo screenwidth .]
set sh [winfo screenheight .]

puts "\nwithout a shown main window the screen is the fallback"
wm withdraw .
update
dialog .d 200 100
centerWindowHyprland .d
checkEq "centred on the screen" [pos .d] \
    "[expr {($sw - 200) / 2}] [expr {($sh - 100) / 2}]"
destroy .d

puts "\nwith a main window the dialog goes over it"
wm overrideredirect . 1
wm geometry . 400x300+40+30
wm deiconify .
update
dialog .d 200 100
centerWindowHyprland .d
checkEq "centred on the main window" [pos .d] "140 130"

puts "\na main window moved just after is followed"
wm geometry . +60+50
settle 800
checkEq "placed again" [pos .d] "160 150"
wm geometry . +90+70
settle 800
checkEq "only once" [pos .d] "160 150"
destroy .d

puts "\na dialog never leaves the screen"
wm geometry . 100x60+0+0
update
dialog .d 300 200
centerWindowHyprland .d
checkEq "top left" [pos .d] "0 0"
destroy .d
wm geometry . 100x60+[expr {$sw - 100}]+[expr {$sh - 60}]
update
dialog .d 300 200
centerWindowHyprland .d
checkEq "bottom right" [pos .d] "[expr {$sw - 300}] [expr {$sh - 200}]"
destroy .d

puts "\na dialog taller than the main window does not go above it"
wm geometry . 400x100+40+30
update
dialog .d 200 300
centerWindowHyprland .d
checkEq "stops at the top of the main window" [pos .d] "140 30"
destroy .d
wm geometry . 400x100+40+[expr {$sh - 120}]
update
dialog .d 200 300
centerWindowHyprland .d
checkEq "unless it would run past the bottom" [pos .d] \
    "140 [expr {$sh - 300}]"
destroy .d

puts "\ndialogs placed with placeDialog"
wm geometry . 400x300+40+30
update
set ::env(HYPRLAND_INSTANCE_SIGNATURE) test
dialog .d 200 100
placeDialog .d pointer
checkEq "go over the main window under Hyprland" [pos .d] "140 130"
checkEq "and can be grabbed at once" [catch {grab .d}] 0
destroy .d
unset ::env(HYPRLAND_INSTANCE_SIGNATURE)
rename ::tk::PlaceWindow ::tk::realPlaceWindow
proc ::tk::PlaceWindow {args} { set ::placed $args }
dialog .d 200 100
placeDialog .d pointer
checkEq "are left to Tk elsewhere" $::placed ".d pointer"
destroy .d
rename ::tk::PlaceWindow {}
rename ::tk::realPlaceWindow ::tk::PlaceWindow

puts "\na caller that sizes the window itself gives the size"
wm geometry . 400x300+40+30
update
dialog .d 100 50
centerWindowHyprland .d "" {200 100}
checkEq "centred for that size" [pos .d] "140 130"
destroy .d

puts "\nthe update notice does not hide under the startup tip"
wm geometry . 400x300+40+30
place .tipsWin 240 100 120 130
update
dialog .updateDlg 200 80
centerWindowHyprland .updateDlg
checkEq "below the tip" [pos .updateDlg] "140 242"
destroy .updateDlg
wm geometry .tipsWin +120+[expr {$sh - 110}]
update
dialog .updateDlg 200 80
centerWindowHyprland .updateDlg
checkEq "above it when there is no room below" [pos .updateDlg] \
    "140 [expr {$sh - 110 - 80 - 12}]"

puts "\n$checks checks, $fails failures"
exit [expr {$fails > 0}]
