#!/usr/bin/env wish
# SPDX-License-Identifier: GPL-2.0-or-later
#
# dock_menu_app.tcl -- the entry in the menubar of an undocked window that docks
# it back.
#
#   xvfb-run -a ./scidCommunity tests/tcl/dock_menu_app.tcl
#
# It comes first, in the window's own menu or in one made for it, and leaves
# that menu as it was. The other entries keep their labels when the language
# changes, also while it is there.

set fails 0
set checks 0
proc check {label got want} {
    incr ::checks
    if {$got eq $want} {
        puts "  ok   $label"
    } else {
        incr ::fails
        puts "  FAIL $label -- got {$got}, want {$want}"
    }
}

set root [file normalize [file join [file dirname [info script]] .. ..]]
cd $root
if {[catch {source -encoding utf-8 [file join $root tcl start.tcl]} err]} {
    puts "FAIL sourcing tcl/start.tcl -- $err"
    puts "\n0 checks, 1 failures"
    exit 1
}

# Undocking restores the geometry from "after idle after 1".
proc settle {} {
    after 150 {set ::settled 1}
    vwait ::settled
    update
}

# The entries of a menubar: the submenu's name and the label of each.
proc entries {m} {
    set res {}
    if {![winfo exists $m] || [$m index end] in {"" none}} { return $res }
    for {set i 0} {$i <= [$m index end]} {incr i} {
        set sub ""
        catch { set sub [winfo name [$m entrycget $i -menu]] }
        lappend res $sub [$m entrycget $i -label]
    }
    return $res
}
proc docked {w} { expr {[lindex [::win::isDocked $w] 0] ne ""} }
proc toggle {w} {
    ::win::toggleDocked [lindex [::win::isDocked $w] 1]
    settle
}
proc openWin {w cmd dock} {
    if {[winfo exists $w]} { ::win::closeWindow $w; settle }
    set ::windowsDock $dock
    {*}$cmd
    settle
}

set dock [list "" $::win::dockLabel]

# A window with a menu of its own, opened as a tab and opened undocked.
openWin .pgnWin ::pgn::OpenClose 1
set plain [entries .pgnWin.menu]
check "the PGN window has a menu" [expr {[llength $plain] > 2}] 1
foreach startDocked {1 0} {
    set l [expr {$startDocked ? "opened docked" : "opened undocked"}]
    openWin .pgnWin ::pgn::OpenClose $startDocked
    check "$l: as asked" [docked .pgnWin] $startDocked
    if {$startDocked} { toggle .pgnWin }
    check "$l: the menubar is the window's menu" [.pgnWin cget -menu] .pgnWin.menu
    check "$l: the dock entry is first" [entries .pgnWin.menu] [concat $dock $plain]
    check "$l: no other menu is left" [winfo exists .pgnWin.dockmenu] 0
    setLanguageMenus
    check "$l: a language change keeps the labels" [entries .pgnWin.menu] [concat $dock $plain]
    .pgnWin.menu invoke 0
    settle
    check "$l: the entry docks the window" [docked .pgnWin] 1
    check "$l: the menu is as it was" [entries .pgnWin.menu] $plain
    setLanguageMenus
    check "$l: also after a language change" [entries .pgnWin.menu] $plain
}
::win::closeWindow .pgnWin

# Windows without a menu: a plain frame, and a toplevel in a container.
foreach {w cmd} {.baseWin ::windows::switcher::Open .bookWin ::book::open} {
    foreach startDocked {1 0} {
        set l "$w, [expr {$startDocked ? {opened docked} : {opened undocked}}]"
        openWin $w $cmd $startDocked
        if {$startDocked} { toggle $w }
        check "$l: undocked" [docked $w] 0
        set m [$w cget -menu]
        check "$l: the dock entry is first" [lrange [entries $m] 0 1] $dock
        catch { $m invoke 0 }
        settle
        check "$l: the entry docks the window" [docked $w] 1
        check "$l: its menu is gone" [winfo exists $w.dockmenu] 0
    }
    ::win::closeWindow $w
    settle
}

# The report windows and the rating graph label their menus by fixed indexes.
toplevel .t
menu .t.menu
foreach tag {File Favorites Help} { .t.menu add cascade -label $tag }
::win::addDockEntry .t .t.menu
foreach idx {0 1 2} tag {File Favorites Help} {
    configMenuText .t.menu $idx Oprep$tag E
}
check "configMenuText does not count the dock entry" [entries .t.menu] \
    [concat $dock [list "" $::menuLabel(E,OprepFile) "" $::menuLabel(E,OprepFavorites) \
        "" $::menuLabel(E,OprepHelp)]]
::win::removeDockEntry .t.menu

# On macOS the entry is a menu, the only kind its menubar shows.
set macWas $::macOS
set ::macOS 1
::win::addDockEntry .t .t.menu
check "macOS: the dock entry opens a menu" [.t.menu type 0] cascade
check "macOS: it has the command" [.t.menu.dock entrycget 0 -command] {::win::dockWindow .t}
.t.menu.dock entryconfigure 0 -label "another language"
uplevel #0 [.t.menu.dock cget -postcommand]
check "macOS: it opens in the current language" [.t.menu.dock entrycget 0 -label] [::tr Dock]
::win::removeDockEntry .t.menu
check "macOS: removed with its menu" [list [winfo exists .t.menu.dock] [.t.menu index end]] {0 2}
set ::macOS $macWas

check "the menubar of the main window has no dock entry" [::win::hasDockEntry .menu] 0

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
