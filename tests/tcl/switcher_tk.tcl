# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# switcher_tk.tcl -- the Switcher's tiles under real Tk.
#
#   wish tests/tcl/switcher_tk.tcl
#   xvfb-run -a wish tests/tcl/switcher_tk.tcl   (no display)
#
# Two things the window has to get right now that it lists the bases folder as
# well as the open databases: a tile per database it can offer, and a name that
# is cut to the tile instead of spilling into the next one. The databases are
# stubbed, so the checks are about the window, not about sc_*.

set fails 0
# Without this, an error raised from an idle callback opens wish's modal dialog
# and the run hangs instead of failing.
proc bgerror {msg} { puts stderr "BGERROR: $msg\n$::errorInfo"; exit 1 }
set checks 0
proc check {label cond {detail ""}} {
    incr ::checks
    if {$cond} { puts "  ok   $label" } else {
        incr ::fails
        puts "  FAIL $label[expr {$detail eq {} ? {} : " -- $detail"}]"
    }
}
proc checkEq {label got want} {
    check $label [expr {$got eq $want}] "got '$got' want '$want'"
}

# --------------------------------------------------------------- environment --
proc tr {tag args} { return $tag }
set ::MB3 3
set ::clipbase_db 9
set ::curr_db 1
set numBaseTypeIcons 8
proc getBaseType {base} { return 1 }
proc applyThemeStyle {args} {}
# The real one packs the scrollbar and the canvas; the tiles need the canvas
# to fill the window or every widget in it is laid out one pixel wide.
proc autoscrollBars {axis border canvas args} {
    pack $canvas -in $border -fill both -expand 1
}
namespace eval ::win {}
proc ::win::createWindow {w title {geom ""}} { frame $w; return 1 }
proc ::win::closeWindow {w} { destroy $w }
proc menuUpdateBases {} {}
namespace eval ::notify {}
proc ::notify::DatabaseChanged {} {}
namespace eval ::file {}
namespace eval ::game {}
namespace eval ::windows {}
namespace eval ::windows::gamelist {}
namespace eval ::windows::switcher {}
proc ::file::Close {args} {}
proc ::file::SwitchToBase {base {game 1}} { set ::curr_db $base }
proc ::game::Load {args} {}
proc ::windows::gamelist::Open {args} {}
proc ::windows::gamelist::CopyGames {args} {}
proc ::windows::gamelist::ClearClipbase {} {}
proc ::windows::gamelist::filterText {args} { return "all / 100" }
proc compactDB {args} {}
proc importPgnFile {args} {}
proc changeBaseType {args} {}
proc helpWindow {args} {}
# The remembered PGN icon is keyed by the file's own path; identity is enough here.
proc ::file::pgnIconKey {path} { return [file normalize $path] }
proc ::file::BaseName {id} {
    if {$id == 9} { return "<clipbase>" }
    return [dict get $::stubNames $id]
}
namespace eval ::file::autoLoadBases {}
proc ::file::autoLoadBases.find {id} { return "-1" }

# The databases: three open, two files in the bases folder that nobody opened.
set ::stubNames {1 MyGames.si4 2 caissabase_2022_12_24_13_26_31.si4 9 <clipbase>}
set ::stubOpen {1 2 9}
proc sc_base {cmd args} {
    switch -- $cmd {
        list      { return $::stubOpen }
        current   { return $::curr_db }
        numGames  { return 100 }
        memory    { return {index 0 names 0 filters 0 sortCaches 0 total 70000} }
        isReadOnly { return 0 }
        filename  { return "/tmp/[dict get $::stubNames [lindex $args 0]]" }
        describe  {
            # What a closed database says about itself: format, games, its own
            # name, and the icon it was given. A PGN keeps none of this.
            switch -- [string tolower [file extension [lindex $args 0]]] {
                .si5 { return [list Scid5 100 "Folder base" 7] }
            }
            error "not a scid database"
        }
    }
    return ""
}
proc sc_info {what args} {
    if {$what eq "limit" && [lindex $args 0] eq "bases"} { return 9 }
    return 9
}

# A directory of its own, made fresh: never one that already exists, because the
# end of the run deletes it.
foreach _d {TMPDIR TEMP TMP} {
    if {[info exists ::env($_d)] && [file isdirectory $::env($_d)]} { set _tmp $::env($_d); break }
}
if {![info exists _tmp]} { set _tmp [expr {[file isdirectory /tmp] ? "/tmp" : [pwd]}] }
set ::basesDir [file normalize [file join $_tmp switcher-fixture-[pid]-[clock milliseconds]]]
file mkdir $::basesDir
foreach name {folderbase.si5 other.Pgn} { close [open [file join $::basesDir $name] w] }

namespace eval ::dbselect {}
# options.store sets a default only when the variable is absent, as the real one
# does: startup has restored the saved values before a module registers.
proc ::options.store {varname {default ""}} {
    if {![info exists $varname]} { set $varname $default }
}
proc ::dbselect::BasesDir {} { return $::scidBasesDir }
source [file join [pwd] tcl/dbselect.tcl]
source [file join [pwd] tcl/windows/switcher.tcl]
set ::scidBasesDir $::basesDir

# -------------------------------------------------------------------- tests --
puts "\n== a tile for every database, open or not =="
set w .baseWin
::windows::switcher::Open $w
# A widget in a canvas only takes its size once the canvas is mapped, so the
# window is packed and the display is allowed to lay it out.
wm geometry . 760x360
pack $w -fill both -expand 1
update
set tiles [::windows::switcher::Tiles]
checkEq "three open databases and two folder files" [llength $tiles] 5
set kinds [lmap t $tiles {dict get $t kind}]
checkEq "the open ones come first" [lrange $kinds 0 2] {open open open}
checkEq "the folder ones after them" [lrange $kinds 3 end] {closed closed}
check "every tile has a widget" \
    [expr {[tcl::mathop::+ {*}[lmap t $tiles {winfo exists $w.c.f[dict get $t id]}]] == 5}] 1

puts "\n== a closed database is named and drawn as itself =="
# The tile reads the name, the icon and the format out of the file, so a
# database that is not open is not just its file name.
# The first answer must not wait for the file: a closed database answers with
# its file name and is queued. Asked of a path nothing is cached for, because a
# window that took longer than the 20 ms schedule to map has already had its
# cards read - the rule is what is under test, not how fast the machine is.
set lazyDir [file join $_tmp "switcher-lazy-[pid]-[clock milliseconds]"]
file mkdir $lazyDir
set lazyPath [file join $lazyDir lazytile.si5]
file copy [file join $::basesDir folderbase.si5] $lazyPath
set lazyInfo [::windows::switcher::ClosedInfo $lazyPath 1]
checkEq "a closed database is named at once, from its file name" \
    [dict get $lazyInfo name] "lazytile"
check "and its read is queued" \
    [expr {[lsearch -exact $::windows::switcher::pendingInfo $lazyPath] >= 0}] 1
# Let the queue empty: each read is one turn of the event loop.
set ::drained 0
after 5000 {set ::drained timeout}
proc ::drainCheck {} {
    if {[llength $::windows::switcher::pendingInfo] || $::windows::switcher::pendingAfter ne ""} {
        after 20 ::drainCheck
    } else { set ::drained 1 }
}
::drainCheck
vwait ::drained
check "the queue empties" [expr {$::drained eq "1"}] 1
update
set closedTiles {}
foreach t [::windows::switcher::Tiles] {
    if {[dict get $t kind] eq "closed"} { lappend closedTiles $t }
}
set si5tile [lindex $closedTiles 0]
checkEq "the database's own name, not the file name" [dict get $si5tile name] "Folder base"
checkEq "the icon the database was given" [::windows::switcher::TileIcon $si5tile] 7
checkEq "the format from the file extension" [dict get $si5tile format] SI5
set pgnTile ""
foreach t $closedTiles { if {[dict get $t format] eq "PGN"} { set pgnTile $t } }
checkEq "a PGN is named after its file" [dict get $pgnTile name] "other"
checkEq "and takes the PGN icon when none was assigned" \
    [::windows::switcher::TileIcon $pgnTile] 3

# A database that changes on disk is re-read, but its card keeps the name it had
# until then instead of dropping back to the file name.
set fh [open [file join $::basesDir folderbase.si5] w]
puts $fh changed
close $fh
set changed ""
foreach t [::windows::switcher::Tiles] {
    if {[dict get $t kind] eq "closed" && [dict get $t format] eq "SI5"} { set changed $t }
}
checkEq "a changed file keeps its name while it is re-read" [dict get $changed name] "Folder base"
check "and is queued to be read again" [expr {[llength $::windows::switcher::pendingInfo] > 0}] 1
set ::drained 0
::drainCheck
vwait ::drained
update

puts "\n== a name is cut to the tile, not spilled =="
set long ""
foreach t $tiles {
    if {[dict get $t kind] eq "open" && [dict get $t base] == 2} { set long [dict get $t id] }
}
set shown [$w.c.f$long.body.name cget -text]
check "the long name was shortened" [expr {[string length $shown] < 32}] 1
check "with an ellipsis" [expr {[string index $shown end] eq "\u2026"}] 1
check "and it fits the label's own width in pixels" \
    [expr {[font measure font_SmallBold $shown] <= [winfo width $w.c.f$long.body.name]}] 1

puts "\n== a closed tile is a database, not a copy target =="
set closedId [dict get [lindex $tiles 3] id]
# A left press on a closed tile arms nothing: there is no database behind it to
# drag games out of.
::windows::switcher::pressMouseEvent $closedId $w
checkEq "no exchange cursor on a closed tile" [$w.c.f$closedId.body.name cget -cursor] ""
set ::curr_db_before $::curr_db
# Real screen coordinates inside the card: a release at (1,1) is on the main
# window, not on this card, and releaseMouseEvent returns before the branch the
# check is about.
set ::openedPath ""
proc ::file::Open {{fName ""}} { set ::openedPath $fName; return 0 }
set cx [expr {[winfo rootx $w.c.f$closedId] + 8}]
set cy [expr {[winfo rooty $w.c.f$closedId] + 8}]
::windows::switcher::releaseMouseEvent $closedId $cx $cy $w
checkEq "a click on a closed card opens that database" $::openedPath \
    [dict get [lindex $tiles 3] path]
checkEq "and does not switch under the reader" $::curr_db $::curr_db_before

# The same release, but the press began on an open card: a drag, not a click.
set ::openedPath ""
set openId [dict get [lindex $tiles 0] id]
::windows::switcher::releaseMouseEvent $openId $cx $cy $w
checkEq "a drag over a closed card opens nothing" $::openedPath ""

puts "\n== a click on an open card resumes its game =="
# Each open database keeps the game it last had loaded; sc_game number answers
# for the current one, 0 when nothing is loaded.
set ::stubGameNumber 0
proc sc_game {cmd args} {
    if {$cmd eq "number"} { return $::stubGameNumber }
    return ""
}
set ::loaded {}
set ::refreshed {}
proc ::game::Load {args} { lappend ::loaded $args }
proc ::windows::gamelist::Refresh {args} { lappend ::refreshed $args }
update
set on $w.c.f$openId.body.name
set ox [expr {[winfo rootx $on] + [winfo width $on] / 2}]
set oy [expr {[winfo rooty $on] + [winfo height $on] / 2}]
::windows::switcher::releaseMouseEvent $openId $ox $oy $w
checkEq "a database with no game loaded lands on game 1" $::loaded {1}
checkEq "and switches to it" $::curr_db [dict get [lindex $tiles 0] base]
set ::loaded {}
set ::stubGameNumber 42
::windows::switcher::releaseMouseEvent $openId $ox $oy $w
checkEq "a database with a game loaded keeps it" $::loaded {}
checkEq "and its game list is brought to that game" $::refreshed {2}
proc ::game::Load {args} {}
proc ::windows::gamelist::Refresh {args} {}

puts "\n== the closed tile's menu opens it =="
proc ::file::openBaseAsTree {args} { set ::treePath [lindex $args 0] }
set ::treePath ""
if {[catch {::windows::switcher::popupmenu $closedId $w.c.f$closedId 10 10} err]} {
    # tk_popup blocks on some Tk builds; the menu is built before it runs, so
    # the labels are what the check reads.
}
set labels {}
set m $w.c.f$closedId.menu
for {set i 0} {$i <= [$m index end]} {incr i} {
    if {[$m type $i] ne "separator"} {
        lappend labels [$m entrycget $i -label]
    }
}
check "the menu offers Open" [expr {[lsearch -exact $labels [tr FileOpen]] >= 0}] 1
check "and Open as tree" \
    [expr {[lsearch -exact $labels [tr ToolsOpenBaseAsTree]] >= 0}] 1

puts "\n== a closed tile opens its file =="
set closed [lindex $tiles 3]
set path [dict get $closed path]
set id [dict get $closed id]
# A tile goes through the File menu's own open path, so that is what is stubbed:
# the check is that the tile hands over its own file, not a base number.
set ::openedPath ""
proc ::file::Open {{fName ""}} { set ::openedPath $fName; return 0 }
::windows::switcher::OpenTile $id
checkEq "the tile's own file was opened" $::openedPath $path
set ::openedPath ""
::windows::switcher::OpenTile 1
checkEq "an open tile is not opened again" $::openedPath ""

puts "\n== an open database in the folder is not listed twice =="
# Point the second folder file at an open database, as if its file were the one
# the reader already has open.
set dupPath [lindex [lsort [::dbselect::Scan $::basesDir]] 0]
proc ::dbselect::IsOpen {path} { return [expr {$path eq $::dupPath}] }
set ::dupPath $dupPath
set before [llength [::windows::switcher::Tiles]]
checkEq "the open copy is skipped: one open tile, one folder tile" $before 4
set paths [lmap t [::windows::switcher::Tiles] {dict get $t path}]
set real {}
foreach p $paths { if {$p ne ""} { lappend real $p } }
check "no path appears twice" [expr {[llength [lsort -unique $real]] == [llength $real]}] 1

puts "\n== a theme change re-lays the cards once =="
# A restyle used to bounce: sizing a card resized the pane, whose Configure ran
# the layout again (279 relayouts for one theme switch, measured in the app).
rename ::windows::switcher::Layout_ ::windows::switcher::layout_
proc ::windows::switcher::Layout_ {w} {
    incr ::layouts
    ::windows::switcher::layout_ $w
    # What a docked pane does when the cards change size: Configure, and the
    # window lays itself out again in the middle of laying itself out.
    ::windows::switcher::Update_ $w
}
set ::layouts 0
event generate [winfo toplevel $w] <<ThemeChanged>>
update
check "one theme event re-lays the window once" [expr {$::layouts == 1}] "layouts=$::layouts"

puts "\n== a saturated colour is lightened without overflowing =="
# A dark theme whose card colour is saturated: multiplying a channel by more
# than one can pass white, and a five-digit component is not a colour.
set shaded [::windows::switcher::Shade "#c00000" 1.35]
checkEq "every channel stays inside 16 bits" [string length $shaded] 13
check "and Tk takes it as a colour" [expr {![catch {winfo rgb . $shaded}]}] 1

puts "\n== the clipbase keeps its tile =="
set ids [lmap t $tiles {dict get $t id}]
check "the clipbase is one of them" [expr {[lsearch -exact $ids 9] >= 0}] 1

destroy $w
file delete -force $::basesDir
catch { file delete -force $lazyDir }
if {$fails} { puts "\nFAILED $fails of $::checks checks"; exit 1 }
puts "\n$::checks checks, 0 failures"
exit 0
