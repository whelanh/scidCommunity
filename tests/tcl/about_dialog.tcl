#!/usr/bin/env wish
# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# about_dialog.tcl -- Help > About names the configuration directory in use.
#
#   xvfb-run -a wish tests/tcl/about_dialog.tcl
#
# A profile is invisible from inside the app: the shared install and a second
# checkout both open "scidCommunity", and only the settings directory tells the
# two apart. helpAbout shows it, taken from ::scidConfigDir, the variable
# ::scid::setDirs fills in, so the line cannot disagree with the directory the
# app actually reads.
#
# The dialog's chrome (::win::createDialog, ttk_text, the button helpers) is
# app-wide and stubbed here; the case is about helpAbout's own contract: the
# live directory is in the text, the text can be selected (so the path can be
# copied), a long path wraps instead of being cut off, and opening and closing
# the dialog repeatedly is clean.

set fails 0
set checks 0
proc check {label cond {detail ""}} {
    incr ::checks
    if {$cond} {
        puts "  ok   $label"
    } else {
        incr ::fails
        if {$detail eq ""} { puts "  FAIL $label" } else { puts "  FAIL $label -- $detail" }
    }
}
proc checkEq {label got want} {
    check $label [expr {$got eq $want}] "got '$got' want '$want'"
}

proc readText {path} {
    set fh [open $path r]
    fconfigure $fh -encoding utf-8
    set text [read $fh]
    close $fh
    return $text
}

# The proc under test, lifted out of tcl/end.tcl: the rest of that file is
# menu and binding setup that needs a running app.
proc procText {path name} {
    set src [readText $path]
    set from [string first "proc $name " $src]
    if {$from < 0} { return "" }
    set text ""
    foreach line [split [string range $src $from end] "\n"] {
        append text $line "\n"
        if {[info complete $text]} { break }
    }
    return $text
}

# ------------------------------------------------------- the app's contract --
namespace eval ::utils {}
namespace eval ::utils::sound {}
proc ::utils::sound::PlaySound {args} {}
array set ::TR {
    About          About
    AboutConfigDir {Configuration directory: %s}
    Close          Close
}
proc tr {tag args} {
    if {[info exists ::TR($tag)]} { return $::TR($tag) }
    return $tag
}
namespace eval ::win {}
proc ::win::createDialog {w args} { toplevel $w -padx 10 -pady 10 }
proc ::setTitle {w title} { wm title $w $title }
proc ttk_text {pathName args} {
    return [text $pathName -cursor arrow -highlightthickness 0 {*}$args]
}
proc dialogbutton {w args} { return [ttk::button $w {*}$args] }
proc packbuttons {side args} { eval pack $args -side $side }

set root [file normalize [file join [file dirname [info script]] .. ..]]
set aboutText [procText [file join $root tcl end.tcl] helpAbout]
check "helpAbout is in tcl/end.tcl" [expr {$aboutText ne ""}]
eval $aboutText

set ::scidVersion 5.1.4
set ::scidVersionDate "2026-12-02"
# A Windows profile path: long, unbroken, and its tail is what has to stay
# readable once the line wraps.
set ::scidConfigDir "C:/Users/david/AppData/Roaming/scidCommunity/config"
set longDir "C:/Users/david/AppData/Roaming/scidCommunity/config-backup-20261202-201153"

# ------------------------------------------------------ case: the directory --
helpAbout
update idletasks
set w .aboutWin
check "helpAbout creates the About dialog" [winfo exists $w]
set t $w.text
check "the dialog carries a text widget" [winfo exists $t]
set body ""
if {[winfo exists $t]} { set body [$t get 0.0 end] }
set lastLine [lindex [split [string trimright $body "\n"] "\n"] end]
checkEq "the last line names the configuration directory" \
    $lastLine "Configuration directory: $::scidConfigDir"
check "the About text itself is still there" \
    [expr {[string first "Scid Community" $body] >= 0}]
checkEq "the text is read-only" [$t cget -state] disabled
checkEq "the text wraps long lines" [$t cget -wrap] word

# Selectable: the path can be copied out of the dialog. Event-generate a drag
# over the directory line and read the widget's own selection back.
set at [$t search -- $::scidConfigDir 1.0 end]
set dragOk 0
if {$at ne ""} {
    set box [$t bbox $at]
    if {[llength $box] == 4} {
        event generate $t <Button-1> -x [expr {[lindex $box 0] + 1}] -y [expr {[lindex $box 1] + 2}]
        event generate $t <B1-Motion> -x [expr {[winfo width $t] - 3}] -y [expr {[lindex $box 1] + 2}]
        update idletasks
        set dragOk [expr {[llength [$t tag ranges sel]] > 0}]
    }
}
check "a drag over the directory selects text (it can be copied)" $dragOk

# ---------------------------------------------------- it follows the variable --
catch {destroy $w}
set ::scidConfigDir $longDir
helpAbout
update idletasks
set body2 ""
if {[winfo exists $t]} { set body2 [$t get 0.0 end] }
set lastLine2 [lindex [split [string trimright $body2 "\n"] "\n"] end]
checkEq "reopening after ::scidConfigDir changes shows the new directory" \
    $lastLine2 "Configuration directory: $longDir"

# Legible: a long directory is what has to wrap, and the dialog must be tall
# enough for everything on screen, so the tail of the path is not clipped.
set lblAt [$t search -- "Configuration directory" 1.0 end]
set dirLines 0
if {$lblAt ne ""} { set dirLines [$t count -displaylines -update $lblAt "end - 1 char"] }
check "a long directory wraps at the dialog width" \
    [expr {$dirLines > 1}] "display lines $dirLines"
set needPx [$t count -ypixels -update 0.0 "end - 1 char"]
check "the dialog is tall enough for every displayed line" \
    [expr {$needPx <= [winfo height $t]}] "needs $needPx px, has [winfo height $t] px"

# ------------------------------------------------ open and close repeatedly --
set errors {}
for {set i 0} {$i < 3} {incr i} {
    if {[catch {helpAbout} err]} { lappend errors "open: $err" }
    update
    if {[catch {$w.b.close invoke} err]} { lappend errors "close: $err" }
    update
}
check "opening and closing repeatedly raises no Tcl error" \
    [expr {[llength $errors] == 0}] [join $errors "; "]
check "the dialog is gone after the last close" [expr {![winfo exists $w]}]

# A second call while it is open brings the dialog forward instead of building
# a second one.
helpAbout
set second [catch {helpAbout} err]
update
check "a second helpAbout while open is not an error" [expr {$second == 0}] $err
checkEq "and does not build a second dialog" [lsort [winfo children .]] $w
catch {destroy $w}

puts ""
puts "$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
