### woodpecker_ui.tcl: Woodpecker trainer - windows and the training session.
### SPDX-License-Identifier: GPL-2.0-or-later
###
### Play > Woodpecker Method. One window with three pages: the sets, the
### session panel and the session summary; a dialog to create a set, one to
### evaluate it, and a statistics window. Design: docs/woodpecker-method.md.
###
### A session takes the whole main window (the "focus layout"): the user's
### layout is saved, every window is closed but the board and this panel, and
### the layout comes back when the trainee leaves the session. Inside the
### session these rules apply: no pop-up inside an exercise,
### feedback that never blocks, the reply without a click, the important things
### (result, attempts, clock) readable from the corner of the eye.

namespace eval ::woodpecker::ui {
    variable w .woodpeckerWin
    variable txt
    array set txt {}
    variable run
    array set run {on 0}
    variable focus
    array set focus {active 0 relayout 0}
    variable keysBound 0
    variable newCfg
    array set newCfg {}
    variable progress
    array set progress {}
    variable focusRetry ""
    # The panel's place in the focus layout: share of the width for the board.
    variable BOARD_SHARE 0.58
}

if {[llength [info commands ::options.store]]} {
    ::options.store ::woodpecker::ui::engine ""
    ::options.store ::woodpecker::ui::lastCount 300
    ::options.store ::woodpecker::ui::lastDays 28
    ::options.store ::woodpecker::ui::lastPreset standard
    ::options.store ::woodpecker::ui::lastRating 1500
    ::options.store ::woodpecker::ui::autoPause 0
    ::options.store ::woodpecker::ui::noIdlePause 0
    ::options.store ::woodpecker::dataDir ""
    ::options.store ::woodpecker::usedDir ""
}
foreach {_v _d} {engine "" lastCount 300 lastDays 28 lastPreset standard lastRating 1500 autoPause 0 noIdlePause 0} {
    if {![info exists ::woodpecker::ui::$_v]} { set ::woodpecker::ui::$_v $_d }
}
unset -nocomplain _v _d

proc ::woodpecker::ui::T {tag args} {
    if {[llength $args]} { return [format [tr $tag] {*}$args] }
    return [tr $tag]
}

proc ::woodpecker::ui::pct {x} { return [format "%.0f%%" $x] }

proc ::woodpecker::ui::num {x} {
    set r [format "%.1f" $x]
    if {[string match *.0 $r]} { set r [string range $r 0 end-2] }
    return $r
}

################################################################################
# Look: colours that read on light and dark themes, and the fonts

proc ::woodpecker::ui::dark {} {
    return [expr {[info exists ::darkThemes] && [ttk::style theme use] in $::darkThemes}]
}

proc ::woodpecker::ui::color {name} {
    set d [dark]
    switch -- $name {
        bg     { return [ttk::style lookup . -background {} [expr {$d ? "#2b2b2b" : "#efefef"}]] }
        fg     { return [ttk::style lookup . -foreground {} [expr {$d ? "#e6e6e6" : "#202020"}]] }
        field  { return [ttk::style lookup TEntry -fieldbackground {} [expr {$d ? "#1f1f1f" : "#ffffff"}]] }
        muted  { return [expr {$d ? "#a8a8a8" : "#6f6f6f"}] }
        track  { return [expr {$d ? "#454545" : "#dedede"}] }
        accent { return [expr {$d ? "#5aa2e8" : "#2f7bd0"}] }
        good   { return [expr {$d ? "#4cc24c" : "#2e9d2e"}] }
        bad    { return [expr {$d ? "#ef5350" : "#d32f2f"}] }
        warn   { return [expr {$d ? "#f0b040" : "#c98200"}] }
        extra  { return "#f5a623" }
        bang   { return [expr {$d ? "#4cc24c" : "#1e8a1e"}] }
        bang2  { return [expr {$d ? "#4dd0c8" : "#00897b"}] }
        link   { return [expr {$d ? "#6db3f2" : "#1a6ec4"}] }
    }
    return black
}

proc ::woodpecker::ui::fonts {} {
    set base [font actual font_Regular]
    foreach {name size weight} {woodpeckerClock 22 bold woodpeckerHead 18 bold woodpeckerTitle 13 bold
            woodpeckerText 11 normal woodpeckerMove 12 bold woodpeckerSmall 9 normal woodpeckerBig 26 bold} {
        catch { font create $name {*}$base -size $size -weight $weight }
    }
}

# A rounded rectangle on a canvas.
proc ::woodpecker::ui::roundRect {c x0 y0 x1 y1 r args} {
    if {$x1 - $x0 < 2 * $r} { set r [expr {max(0, ($x1 - $x0) / 2.0)}] }
    set pts [list [expr {$x0 + $r}] $y0 [expr {$x1 - $r}] $y0 $x1 $y0 $x1 [expr {$y0 + $r}] \
        $x1 [expr {$y1 - $r}] $x1 $y1 [expr {$x1 - $r}] $y1 [expr {$x0 + $r}] $y1 $x0 $y1 \
        $x0 [expr {$y1 - $r}] $x0 [expr {$y0 + $r}] $x0 $y0]
    return [$c create polygon $pts -smooth 1 {*}$args]
}

# A card of the session panel: a heading in small
# capitals, the figure and what it means. Texts: txt(<name>.now|unit|sub).
proc ::woodpecker::ui::cardNew {f name head} {
    set v ::woodpecker::ui
    set bg [color field]
    set c [frame $f.$name -background $bg -highlightthickness 1 -highlightbackground [color track] \
        -padx 10 -pady 8]
    label $c.head -text [string toupper $head] -font woodpeckerSmall -foreground [color muted] -background $bg
    frame $c.v -background $bg
    foreach {x font fg} {now woodpeckerHead fg unit woodpeckerSmall muted} {
        label $c.v.$x -textvariable ${v}::txt($name.$x) -font $font -foreground [color $fg] \
            -background $bg -padx 0 -pady 0 -borderwidth 0
        pack $c.v.$x -side left -anchor s
    }
    label $c.sub -textvariable ${v}::txt($name.sub) -font woodpeckerSmall -foreground [color muted] \
        -background $bg -anchor w
    pack $c.head $c.v $c.sub -side top -anchor w
    return $c
}

# Light up a figure that has just changed, for a moment.
proc ::woodpecker::ui::flash {lbl} {
    if {![winfo exists $lbl]} { return }
    set bg [color field]
    $lbl configure -background [mix [color accent] $bg 0.25]
    after 800 [list catch [list $lbl configure -background $bg]]
}

# The colour `t` of the way from b to a.
proc ::woodpecker::ui::mix {a b t} {
    set out "#"
    foreach x [winfo rgb . $a] y [winfo rgb . $b] {
        append out [format %02x [expr {int(($x * $t + $y * (1 - $t)) / 257)}]]
    }
    return $out
}

proc ::woodpecker::ui::openLink {url} {
    if {$::tcl_platform(platform) eq "windows"} {
        catch { exec rundll32 url.dll,FileProtocolHandler $url & }
    } else {
        catch { openURL $url }
    }
}

################################################################################
# The window

proc ::woodpecker::ui::open {} {
    variable w
    if {[::createToplevel $w] eq "already_exists"} { return }
    build
    showPage home
    refresh
    after idle ::woodpecker::ui::dataDirCheck
}

################################################################################
# The data folder (Options > Resources)

# The browse button of the Resources dialog.
proc ::woodpecker::ui::chooseDataDir {widget} {
    set init [expr {$::woodpecker::dataDir ne "" ? $::woodpecker::dataDir : $::scidUserDir}]
    set dir [tk_chooseDirectory -initialdir $init -parent [winfo toplevel $widget] -mustexist 1 \
        -title [tr WoodpeckerDataDir]]
    if {$dir eq ""} { return }
    $widget delete 0 end
    $widget insert end $dir
    set ::woodpecker::dataDir $dir
    dataDirCheck
}

# The Resources dialog's setter: called while the path is typed, so the
# question about the existing sets waits for the typing to stop.
proc ::woodpecker::ui::setDataDir {dir} {
    set ::woodpecker::dataDir $dir
    after cancel ::woodpecker::ui::dataDirCheck
    after 1500 ::woodpecker::ui::dataDirCheck
}

# The folder changed since the sets were last used: offer to bring them along
# (once), and show the sets of the folder now in use.
proc ::woodpecker::ui::dataDirCheck {} {
    if {[catch { ::woodpecker::set::dataRoot } new]} { refresh; return }
    set old $::woodpecker::usedDir
    set ::woodpecker::usedDir $new
    if {$old eq "" || [file normalize $old] eq [file normalize $new] || ![file isdirectory $old]} {
        refresh
        return
    }
    set oldSets [::woodpecker::set::setDirs $old]
    if {![llength $oldSets]} { refresh; return }
    set parent [expr {[winfo exists .resDialog] ? ".resDialog" : "."}]
    set newSets [::woodpecker::set::setDirs $new]
    if {[llength $newSets]} {
        tk_messageBox -icon info -parent $parent -title [tr WoodpeckerTitle] \
            -message [T WoodpeckerDataDirHasSets [llength $newSets] $new $old]
        refresh
        return
    }
    if {[tk_messageBox -icon question -type yesno -parent $parent -title [tr WoodpeckerTitle] \
            -message [T WoodpeckerDataDirMove [llength $oldSets] $old $new]] eq "yes"} {
        if {[catch { ::woodpecker::set::moveSets $old $new } res]} {
            tk_messageBox -icon error -parent $parent -message $res
        }
    }
    refresh
}

proc ::woodpecker::ui::build {} {
    variable w
    ::setTitle $w [tr WoodpeckerTitle]
    fonts
    set v ::woodpecker::ui

    # --- the sets
    set h [ttk::frame $w.home -padding 12]
    ttk::label $h.title -text [tr WoodpeckerTitle] -font woodpeckerHead
    ttk::label $h.sub -text [tr WoodpeckerTagline] -foreground [color muted]
    ttk::treeview $h.sets -columns {name ex cycle progress last} -show headings -height 7 \
        -selectmode browse -yscrollcommand [list $h.sb set]
    ttk::scrollbar $h.sb -command [list $h.sets yview]
    foreach {c tag width} {name WoodpeckerColName 150 ex WoodpeckerColExercises 70 \
            cycle WoodpeckerColCycle 50 progress WoodpeckerColProgress 75 last WoodpeckerColLast 90} {
        $h.sets heading $c -text [tr $tag]
        $h.sets column $c -width $width -stretch [expr {$c eq "name"}] -anchor [expr {$c eq "name" ? "w" : "center"}]
    }
    bind $h.sets <<TreeviewSelect>> ${v}::selected
    bind $h.sets <Double-1> ${v}::train
    # The plan of the selected set as three cards, like the session panel; the
    # label under them is only for what needs a sentence (a rest, a moved deadline).
    ttk::frame $h.cards
    foreach {k tag} {hCycle WoodpeckerSumCycle hToday WoodpeckerSumQuota hDeadline WoodpeckerCardDeadline} {
        cardNew $h.cards $k [tr $tag]
        $h.cards.$k.v.unit configure -font woodpeckerHead -foreground [color fg]
    }
    pack $h.cards.hCycle $h.cards.hToday $h.cards.hDeadline -side left -fill both -expand 1 -padx {0 6}
    pack configure $h.cards.hDeadline -padx 0
    ttk::label $h.info -textvariable ${v}::txt(info) -wraplength 420 -justify left \
        -font woodpeckerSmall -foreground [color muted]
    ttk::labelframe $h.opts -text [tr WoodpeckerSessionOptions] -padding {8 4}
    ttk::checkbutton $h.opts.autoPause -text [tr WoodpeckerAutoPause] \
        -variable ::woodpecker::ui::autoPause -onvalue 1 -offvalue 0
    ttk::checkbutton $h.opts.noIdlePause -text [tr WoodpeckerNoIdlePause] \
        -variable ::woodpecker::ui::noIdlePause -onvalue 1 -offvalue 0
    pack $h.opts.autoPause -side top -anchor w
    pack $h.opts.noIdlePause -side top -anchor w
    ttk::frame $h.b
    ttk::button $h.b.train -image tb_play -text [tr WoodpeckerTrain] -compound left -command ${v}::train
    ttk::button $h.b.db -text [tr WoodpeckerOpenDatabase] -command ${v}::openDatabase
    ttk::button $h.b.new -text [tr WoodpeckerNew] -command ${v}::newDialog
    ttk::button $h.b.eval -text [tr WoodpeckerEvaluate] -command ${v}::evaluate
    ttk::button $h.b.stats -text [tr WoodpeckerStats] -command ${v}::stats
    ttk::button $h.b.circle -text [tr WoodpeckerCircle] -command ${v}::circleDialog
    pack $h.b.train $h.b.db $h.b.new $h.b.eval $h.b.stats $h.b.circle -side left -padx {0 6}
    # What cannot be undone from the window, or only with Restore, apart.
    set z [ttk::labelframe $h.danger -text [tr WoodpeckerDanger] -padding {8 4 8 6}]
    ttk::button $z.reset -text [tr WoodpeckerReset] -command ${v}::resetDialog
    ttk::button $z.restore -textvariable ${v}::txt(restore) -command ${v}::restoreStats
    ttk::button $z.del -text [tr WoodpeckerDelete] -command ${v}::deleteSet
    pack $z.reset $z.restore -side left -padx {0 6}
    pack $z.del -side right
    grid $h.title -row 0 -column 0 -columnspan 2 -sticky w
    grid $h.sub -row 1 -column 0 -columnspan 2 -sticky w -pady {0 8}
    grid $h.sets -row 2 -column 0 -sticky nsew
    grid $h.sb -row 2 -column 1 -sticky ns
    grid $h.cards -row 3 -column 0 -columnspan 2 -sticky ew -pady {10 0}
    grid $h.info -row 4 -column 0 -columnspan 2 -sticky w -pady {6 10}
    grid $h.opts -row 5 -column 0 -columnspan 2 -sticky w -pady {0 8}
    grid $h.b -row 6 -column 0 -columnspan 2 -sticky ew
    grid $h.danger -row 7 -column 0 -columnspan 2 -sticky ew -pady {14 0}
    grid rowconfigure $h 2 -weight 1
    grid columnconfigure $h 0 -weight 1

    homeScroll
    buildSession
    buildSummary

    ::createToplevelFinalize $w
    bind $w <Destroy> "+if {{%W} eq {$w}} { ${v}::closed }"
}

# The session panel. The order of packing is the order of importance: the
# buttons and the status line from the bottom, then from the top the result
# and the clock, the exercise, the card with the solution, the progress bars,
# and last the details a small pane may hide.
proc ::woodpecker::ui::buildSession {} {
    variable w
    set v ::woodpecker::ui
    set p [ttk::frame $w.sess -padding 12]
    ttk::frame $p.head
    label $p.head.verdict -textvariable ${v}::txt(verdict) -font woodpeckerClock -width 2 \
        -background [color bg] -foreground white -padx 6
    # The session's time, and small under it the current exercise's.
    ttk::frame $p.head.clock
    ttk::label $p.head.clock.now -textvariable ${v}::txt(clock) -font woodpeckerClock
    ttk::label $p.head.clock.ex -textvariable ${v}::txt(exClock) -foreground [color muted]
    pack $p.head.clock.now $p.head.clock.ex -side top
    # The pace sits next to the clock: the average per exercise and the target.
    ttk::frame $p.head.pace
    ttk::label $p.head.pace.head -text [string toupper [tr WoodpeckerPaceHead]] -font woodpeckerSmall \
        -foreground [color muted]
    ttk::label $p.head.pace.now -textvariable ${v}::txt(paceNow) -font woodpeckerMove -foreground [color muted]
    ttk::label $p.head.pace.sub -textvariable ${v}::txt(paceSub) -font woodpeckerSmall -foreground [color muted]
    ttk::label $p.head.pace.target -textvariable ${v}::txt(paceTarget) -font woodpeckerSmall -foreground [color muted]
    pack $p.head.pace.head $p.head.pace.now $p.head.pace.sub -side top -anchor w
    pack $p.head.verdict -side left
    pack $p.head.clock -side left -padx 14
    pack $p.head.pace -side left
    ttk::label $p.title -textvariable ${v}::txt(title) -font woodpeckerTitle
    ttk::frame $p.sub
    canvas $p.sub.side -width 12 -height 12 -highlightthickness 0 -background [color bg]
    ttk::label $p.sub.text -textvariable ${v}::txt(sub) -foreground [color muted]
    pack $p.sub.side -side left -padx {0 6}
    pack $p.sub.text -side left
    # The card: the result, the points and the solution. While the exercise is
    # on, it says only whose move it is - the solution stays hidden.
    frame $p.card -background [color field] -highlightthickness 1 -highlightbackground [color track]
    frame $p.card.stripe -width 5 -background [color track]
    text $p.card.t -height 4 -width 40 -wrap word -font woodpeckerText -relief flat -borderwidth 0 \
        -padx 10 -pady 8 -cursor arrow -state disabled -takefocus 0 \
        -background [color field] -foreground [color fg]
    pack $p.card.stripe -side left -fill y
    pack $p.card.t -side left -fill both -expand 1
    set t $p.card.t
    $t tag configure head -font woodpeckerTitle
    $t tag configure good -foreground [color good]
    $t tag configure bad -foreground [color bad]
    $t tag configure warn -foreground [color warn]
    $t tag configure pts -font woodpeckerMove
    $t tag configure move -font woodpeckerMove
    $t tag configure bang -foreground [color bang] -font woodpeckerMove
    $t tag configure bang2 -foreground [color bang2] -font woodpeckerMove
    $t tag configure dim -foreground [color muted]
    $t tag configure cur -background [color track]
    $t tag configure link -underline 0
    ttk::frame $p.bars
    foreach {k} {today cycle} {
        ttk::label $p.bars.l$k -textvariable ${v}::txt(l$k) -foreground [color muted]
        canvas $p.bars.c$k -height 10 -highlightthickness 0 -background [color bg]
        ttk::label $p.bars.n$k -textvariable ${v}::txt(n$k) -font woodpeckerMove
    }
    grid $p.bars.ltoday $p.bars.ctoday $p.bars.ntoday -sticky ew -pady 3
    grid $p.bars.lcycle $p.bars.ccycle $p.bars.ncycle -sticky ew -pady 3
    grid configure $p.bars.ltoday $p.bars.lcycle -sticky w -padx {0 10}
    grid configure $p.bars.ntoday $p.bars.ncycle -sticky e -padx {10 0}
    grid columnconfigure $p.bars 1 -weight 1
    bind $p.bars.ctoday <Configure> ${v}::drawBars
    # Streak, points and deadline as three cards.
    ttk::frame $p.cards
    foreach {k tag} {streak WoodpeckerCardStreak points WoodpeckerCardPoints deadline WoodpeckerCardDeadline} {
        cardNew $p.cards $k [tr $tag]
    }
    pack $p.cards.streak $p.cards.points $p.cards.deadline -side left -fill both -expand 1 -padx {0 6}
    pack configure $p.cards.deadline -padx 0
    # One tile per exercise of this session: green, amber or red.
    canvas $p.strip -height 18 -highlightthickness 0 -background [color bg]
    bind $p.strip <Configure> ${v}::drawStrip
    ttk::label $p.notice -textvariable ${v}::txt(notice) -wraplength 360 -justify left \
        -foreground [color warn] -font woodpeckerSmall
    ttk::frame $p.line
    ttk::label $p.line.status -textvariable ${v}::txt(status) -wraplength 260 -justify left
    ttk::button $p.line.cont -text [tr WoodpeckerContinue] -command ${v}::keyContinue -default active
    pack $p.line.status -side left
    ttk::frame $p.b
    ttk::button $p.b.pause -text [tr WoodpeckerPause] -command ${v}::pause
    ttk::button $p.b.end -text [tr WoodpeckerEnd] -command ${v}::finish
    pack $p.b.pause -side left
    pack $p.b.end -side right
    pack $p.b -side bottom -fill x -pady {8 0}
    pack $p.line -side bottom -fill x -pady {6 0}
    pack $p.head -side top -fill x
    pack $p.title -side top -anchor w -pady {10 0}
    pack $p.sub -side top -anchor w -pady {2 8}
    pack $p.card -side top -fill x
    pack $p.bars -side top -fill x -pady {12 4}
    pack $p.cards -side top -fill x -pady {4 0}
    pack $p.strip -side top -fill x -pady {10 0}
    pack $p.notice -side top -anchor w -pady {6 0}
    # The arrow keys are bound on ".", which this window's widgets do not reach:
    # a click anywhere on the panel (the card's moves included, which take the
    # focus) gives it back to the board, so the arrows keep working.
    bind WoodpeckerPanel <ButtonRelease-1> {+::woodpecker::ui::focusBoard}
    ::addBindtagToTree $p WoodpeckerPanel
}

proc ::woodpecker::ui::buildSummary {} {
    variable w
    set v ::woodpecker::ui
    set s [ttk::frame $w.sum -padding 16]
    ttk::label $s.title -textvariable ${v}::txt(sumTitle) -font woodpeckerHead
    ttk::label $s.badge -textvariable ${v}::txt(sumBadge) -foreground [color good] -font woodpeckerTitle
    ttk::label $s.date -textvariable ${v}::txt(sumDate) -foreground [color muted]
    canvas $s.strip -height 18 -highlightthickness 0 -background [color bg]
    bind $s.strip <Configure> ${v}::drawStrip
    # The figures of the session as cards, like the ones of the session panel.
    ttk::frame $s.cards
    foreach {k tag} {sumPoints WoodpeckerCardPoints sumEx WoodpeckerSumExercises sumTime WoodpeckerSumDuration
            sumToday WoodpeckerSumQuota sumCycle WoodpeckerSumCycle} {
        cardNew $s.cards $k [tr $tag]
    }
    grid $s.cards.sumPoints $s.cards.sumEx -sticky nsew -pady {0 6}
    grid $s.cards.sumTime $s.cards.sumToday -sticky nsew -pady {0 6}
    grid $s.cards.sumCycle -sticky nsew -columnspan 2
    grid configure $s.cards.sumPoints $s.cards.sumTime -padx {0 6}
    grid columnconfigure $s.cards {0 1} -weight 1 -uniform card
    # Points, today's target and the cycle: both sides of the slash in bold.
    foreach k {sumPoints sumToday sumCycle} {
        $s.cards.$k.v.unit configure -font woodpeckerHead -foreground [color fg]
    }
    # The results of the exercises in columns, in the colours of the strip.
    set c $s.cards.sumEx
    pack forget $c.sub
    frame $c.res -background [color field]
    set i 0
    foreach {col tag} {good WoodpeckerRes1 bad WoodpeckerRes2} {
        label $c.res.n$i -textvariable ${v}::txt(sumEx.c$i) -font woodpeckerMove -foreground [color $col] \
            -background [color field]
        label $c.res.l$i -text [tr $tag] -font woodpeckerSmall -foreground [color muted] -background [color field]
        grid $c.res.n$i -row 0 -column $i -padx {0 14} -sticky w
        grid $c.res.l$i -row 1 -column $i -padx {0 14} -sticky w
        incr i
    }
    pack $c.res -side top -anchor w
    ttk::label $s.notes -textvariable ${v}::txt(sumNotes) -wraplength 380 -justify left
    ttk::frame $s.b
    ttk::button $s.b.exit -text [tr WoodpeckerExit] -command ${v}::exitSession -default active
    ttk::button $s.b.more -text [tr WoodpeckerMore] -command ${v}::more
    ttk::button $s.b.stats -text [tr WoodpeckerStats] -command ${v}::stats
    pack $s.b.exit -side right
    pack $s.b.more $s.b.stats -side left -padx {0 6}
    pack $s.b -side bottom -fill x -pady {12 0}
    pack $s.title -side top -anchor w
    pack $s.badge -side top -anchor w
    pack $s.date -side top -anchor w
    pack $s.cards -side top -fill x -pady {10 0}
    pack $s.strip -side top -fill x -pady {10 0}
    pack $s.notes -side top -anchor w -pady {10 0}
}

proc ::woodpecker::ui::showPage {page} {
    variable w
    foreach p {homeWrap sess sum} { catch { pack forget $w.$p } }
    pack $w.[expr {$page eq "home" ? "homeWrap" : $page}] -fill both -expand 1
}

# The sets page in a scrolled canvas: a window too small for all of it keeps
# the list of sets reachable through a scrollbar instead of squeezing it away.
proc ::woodpecker::ui::homeScroll {} {
    variable w
    set f [ttk::frame $w.homeWrap]
    canvas $f.cv -highlightthickness 0 -background [color bg] -yscrollcommand [list $f.vs set]
    ttk::scrollbar $f.vs -command [list $f.cv yview]
    pack $f.cv -side left -fill both -expand 1
    $f.cv create window 0 0 -window $w.home -anchor nw -tags in
    raise $w.home
    set fit [list ::woodpecker::ui::homeFit $f]
    bind $f.cv <Configure> $fit
    bind $w.home <Configure> $fit
    bind $f.cv <MouseWheel> {%W yview scroll [expr {%D < 0 ? 3 : -3}] units}
}

proc ::woodpecker::ui::homeFit {f} {
    variable w
    if {![winfo exists $f.cv] || ![winfo exists $w.home]} { return }
    set cw [winfo width $f.cv]
    set ch [winfo height $f.cv]
    set rh [winfo reqheight $w.home]
    set h [expr {max($rh, $ch)}]
    $f.cv itemconfigure in -width $cw -height $h
    $f.cv configure -scrollregion [list 0 0 $cw $h]
    if {$rh > $ch} {
        if {![winfo ismapped $f.vs]} { pack $f.vs -side right -fill y -before $f.cv }
    } else {
        pack forget $f.vs
        $f.cv yview moveto 0
    }
}

# The window is gone. During a relayout that is the layout's doing; otherwise
# the trainee closed it: the session ends and the layout comes back.
proc ::woodpecker::ui::closed {} {
    variable run
    variable focus
    if {$focus(relayout)} { return }
    if {$run(on)} { stop }
    # The panel was closed on purpose: back to Scid as it was, without it.
    if {$focus(active)} {
        after idle [list ::woodpecker::ui::leaveFocus 0]
    } else {
        focusBoard
    }
}

################################################################################
# The focus layout: board and panel, nothing else, for the whole session

# When the main window is docked, .main is a frame and the keyboard move-entry
# binding lives on that frame. Focus it, not a child: a layout restore focuses
# .main.board, and the embedded panel can take the WM focus, especially in the
# Snap/XWayland build. -force reasserts it after the window tree is rebuilt;
# automatic progression uses plain focus so it cannot pull the keyboard away
# from another application.
proc ::woodpecker::ui::focusBoard {{force 1}} {
    variable focusRetry
    if {![winfo exists .main]} { return }
    if {$focusRetry ne ""} {
        catch { after cancel $focusRetry }
        set focusRetry ""
    }
    if {$force} {
        catch { focus -force .main }
        set focusRetry [after idle ::woodpecker::ui::focusBoardIdle]
    } else {
        catch { focus .main }
    }
}

# The idle retry after a forced focus: only if focus is still on .main. If the
# trainee clicked an entry or switched applications while the callback was
# pending, leave their focus where it is.
proc ::woodpecker::ui::focusBoardIdle {} {
    variable focusRetry
    set focusRetry ""
    if {[winfo exists .main] && [focus] eq ".main"} {
        catch { focus -force .main }
    }
}

# Clicking the board must bring the keyboard back too: a click on a child of a
# docked .main frame does not run the frame's own focus binding. Only while a
# session is running, so the tag left on a fallback layout cannot take focus
# from a text widget later.
proc ::woodpecker::ui::bindBoardFocus {} {
    if {![winfo exists .main.board]} { return }
    if {[llength [info commands addBindtagToTree]]} {
        addBindtagToTree .main.board WoodpeckerBoardFocus
        bind WoodpeckerBoardFocus <ButtonRelease-1> {
            if {[info exists ::woodpecker::ui::run(on)] && $::woodpecker::ui::run(on)} {
                ::woodpecker::ui::focusBoard
            }
        }
    }
}

# Scid saves the layout as "auto" when it writes its options, on exit too. A
# session must not become the layout the next start opens: while the focus
# layout is on, the saved "auto" is the trainee's own layout.
proc ::woodpecker::ui::layoutSaved {cmd code result op} {
    variable focus
    if {!$focus(active) || [lindex $cmd 1] ne "auto"} { return }
    if {[info exists ::docking::layout_list(woodpecker_user)]} {
        set ::docking::layout_list(auto) $::docking::layout_list(woodpecker_user)
    }
}
if {[llength [info commands ::docking::layout_save]]} {
    trace add execution ::docking::layout_save leave ::woodpecker::ui::layoutSaved
}

proc ::woodpecker::ui::enterFocus {} {
    variable focus
    variable w
    variable BOARD_SHARE
    if {$focus(active)} { return 1 }
    if {![llength [info commands ::docking::layout_restore]]} { return 0 }
    ::docking::layout_save woodpecker_user
    set geom [wm geometry .]
    set zoomed [expr {[wm state .] eq "zoomed"}]
    if {[scan $geom "%dx%d+%d+%d" gw gh gx gy] == 4 && !$zoomed} {
        # The panel needs room beside the board.
        set gw [expr {max($gw, min([winfo screenwidth .] - 40, 1180))}]
        set gh [expr {max($gh, min([winfo screenheight .] - 80, 720))}]
        set geom "${gw}x${gh}+$gx+$gy"
    }
    set g [list MainWindowGeometry $geom]
    if {$zoomed} { lappend g zoomed }
    set ::docking::layout_list(woodpecker_focus) [list $g {{.pw horizontal {}} {TNotebook .nb .main}}]
    set focus(relayout) 1
    set err [catch {
        ::docking::layout_restore woodpecker_focus
        set nb .pw.woodpeckerTab
        ::docking::create_notebook_ $nb
        ::docking::insert_notebook_ .pw end $nb
        set ::docking::layout_dest_notebook $nb
        ::createToplevel $w
        unset -nocomplain ::docking::layout_dest_notebook
        build
        update idletasks
        catch { .pw sashpos 0 [expr {int([winfo width .pw] * $BOARD_SHARE)}] }
    } msg]
    unset -nocomplain ::docking::layout_dest_notebook
    set focus(relayout) 0
    unset -nocomplain ::docking::layout_list(woodpecker_focus)
    if {$err} {
        puts stderr "Woodpecker: focus layout failed: $msg"
        # Put the trainee's layout back; the session runs in it.
        set focus(relayout) 1
        catch { ::docking::layout_restore woodpecker_user }
        set focus(relayout) 0
        unset -nocomplain ::docking::layout_list(woodpecker_user)
        bindBoardFocus
        if {![winfo exists $w]} { open }
        focusBoard
        return 0
    }
    set focus(active) 1
    bindBoardFocus
    focusBoard
    return 1
}

# Back to the trainee's layout; `reopen` puts this window back on its list of
# sets (not when the trainee closed it to leave).
proc ::woodpecker::ui::leaveFocus {{reopen 1}} {
    variable focus
    variable w
    if {!$focus(active)} { return }
    set focus(relayout) 1
    # Ending a session puts the user's game back, which queues the board's
    # refresh for when Tk is idle. The restore below rebuilds the main board
    # and lets Tk idle half-way, before the board's toolbar exists, so the
    # refresh must run now, on the board that is still whole.
    update idletasks
    catch { ::docking::layout_restore woodpecker_user }
    set focus(relayout) 0
    set focus(active) 0
    unset -nocomplain ::docking::layout_list(woodpecker_user)
    focusBoard
    if {!$reopen} { return }
    open
    showPage home
    refresh
    focusBoard
}

proc ::woodpecker::ui::exitSession {} {
    variable run
    if {$run(on)} { finish }
    leaveFocus
    if {![winfo exists .woodpeckerWin.home]} { open }
    showPage home
    refresh
    focusBoard
}

################################################################################
# The set list

proc ::woodpecker::ui::refresh {} {
    variable w
    if {![winfo exists $w.home.sets]} { return }
    set t $w.home.sets
    set keep [$t selection]
    $t delete [$t children {}]
    set today [::woodpecker::today [clock seconds]]
    if {[catch { ::woodpecker::set::all } sets]} {
        set ::woodpecker::ui::txt(info) [T WoodpeckerNoDataDir $::woodpecker::dataDir]
        return
    }
    foreach s $sets {
        lassign $s dir meta
        syncQuiet $dir
        set exs [::woodpecker::readExercises $dir]
        lassign [::woodpecker::readLog $dir] xs ss cs
        set pr [::woodpecker::progress $xs [lsort -integer [dict keys $exs]] $today $cs \
            [::woodpecker::set::retired $meta]]
        set n [dict get $pr n]
        set locked [llength [dict get $pr locked]]
        set last [expr {[llength $xs] ? [::woodpecker::today [dict get [lindex $xs end] ts]] : "-"}]
        $t insert {} end -id $dir -values [list [dict get $meta name] \
            [expr {$locked ? "$n (+$locked)" : $n}] [dict get $pr cycle] "[dict get $pr done]/$n" $last]
    }
    if {[llength $keep] && [$t exists [lindex $keep 0]]} {
        $t selection set [lindex $keep 0]
    } elseif {[llength [$t children {}]]} {
        $t selection set [lindex [$t children {}] 0]
    }
    selected
}

proc ::woodpecker::ui::current {} {
    variable w
    if {![winfo exists $w.home.sets]} { return "" }
    return [lindex [$w.home.sets selection] 0]
}

# Bring exercises.tsv up to date after the set's database was edited (Open
# Puzzle Database). Best effort where a stale plan can wait for the next Train;
# syncSet for an action that must not use stale exercises.
proc ::woodpecker::ui::syncQuiet {dir} {
    catch { ::woodpecker::set::syncFromBase $dir }
}

# For an action that must not use stale exercises: a deferred sync (another
# game on the board, or unsaved changes in the set's database) aborts it.
proc ::woodpecker::ui::syncSet {dir} {
    if {[catch { set r [::woodpecker::set::syncFromBase $dir] } err]} {
        tk_messageBox -icon error -parent .woodpeckerWin -title [tr WoodpeckerTitle] -message $err
        return 0
    }
    switch -- $r {
        2 {
            tk_messageBox -icon info -parent .woodpeckerWin -title [tr WoodpeckerTitle] \
                -message [tr WoodpeckerDatabaseBusy]
            return 0
        }
        3 {
            tk_messageBox -icon info -parent .woodpeckerWin -title [tr WoodpeckerTitle] \
                -message [tr WoodpeckerDatabaseUnsaved]
            return 0
        }
    }
    return 1
}

# Open the set's own database as a normal Scid database: to study the positions,
# run an engine, or correct the set by deleting or adding games. The next Train
# (or refresh) rebuilds exercises.tsv from it.
proc ::woodpecker::ui::openDatabase {} {
    variable run
    set dir [current]
    if {$dir eq "" || $run(on)} { return }
    set path [::woodpecker::set::basePath $dir]
    if {![file exists "$path.si5"]} {
        tk_messageBox -icon error -parent .woodpeckerWin -title [tr WoodpeckerTitle] \
            -message [T WoodpeckerNoFile "$path.si5"]
        return
    }
    if {[catch { ::file::OpenOrSwitch "$path.si5" } err]} {
        tk_messageBox -icon error -parent .woodpeckerWin -title [tr WoodpeckerTitle] -message $err
    }
}

proc ::woodpecker::ui::selected {} {
    variable txt
    set dir [current]
    foreach k {hCycle hToday hDeadline} { foreach x {now unit sub} { set txt($k.$x) "" } }
    if {$dir eq ""} {
        foreach k {hCycle hToday hDeadline} { set txt($k.now) "–" }
        set txt(info) [tr WoodpeckerNoSets]
        restoreShow ""
        return
    }
    set info [dayPlan $dir]
    set notes [dict get $info notes]
    restoreShow $dir
    set st [::woodpecker::set::markStatus $dir]
    set marked [expr {[dict get $st annotated] + [dict get $st reviewed]}]
    if {$marked < [dict get $st total]} {
        lappend notes [T WoodpeckerUnrated [expr {[dict get $st total] - $marked}] [dict get $st total]]
    }
    set txt(hCycle.now) [dict get $info done]
    set txt(hCycle.unit) " / [dict get $info n]"
    set txt(hCycle.sub) "[T WoodpeckerCycleShort [dict get $info cycle]] · [T WoodpeckerDaysPlanned [dict get $info days]]"
    set txt(hToday.now) [dict get $info doneToday]
    set txt(hToday.unit) " / [dict get $info quota]"
    set txt(hToday.sub) [tr WoodpeckerExercisesShort]
    set txt(hDeadline.now) [expr {[dict get $info status] eq "done" ? "✓" : [dict get $info daysLeft]}]
    set txt(hDeadline.unit) [expr {[dict get $info status] eq "done" ? "" : " [tr WoodpeckerDaysLeft]"}]
    set txt(hDeadline.sub) [clock format [clock scan [dict get $info deadline] -format %Y-%m-%d] -format "%d %b %Y"]
    set txt(info) [join $notes "\n"]
}

# Today's plan for a set: {cycle next n quota doneToday start deadline status
# rest lines}. `rest` is the first day of the next cycle when the cycle is over.
proc ::woodpecker::ui::dayPlan {dir {now ""}} {
    if {$now eq ""} { set now [clock seconds] }
    set today [::woodpecker::today $now]
    syncQuiet $dir
    set meta [::woodpecker::readMeta $dir]
    set all [lsort -integer [dict keys [::woodpecker::readExercises $dir]]]
    set total [llength $all]
    lassign [::woodpecker::readLog $dir] xs ss cs
    set days1 [expr {[dict exists $meta days1] ? [dict get $meta days1] : 28}]
    set retired [::woodpecker::set::retired $meta]
    set pr [::woodpecker::progress $xs $all $today $cs $retired $days1]
    set restDays [expr {[dict exists $meta restDays] ? [dict get $meta restDays] : 1}]
    set cycle [dict get $pr cycle]
    set lines {}
    set notes {}
    set rest ""
    if {[dict get $pr complete]} {
        set rest [::woodpecker::nextCycleDay [dict get $pr end] $restDays]
        set cycle [expr {$cycle + 1}]
        # The next cycle's own scope: exercises unlocked for it come first.
        set scope [::woodpecker::scopeAt $cs $cycle $all $retired $days1]
        set order [dict get $scope order]
        set pr [dict merge $scope [dict create cycle $cycle next [lindex $order 0] pos 1 done 0 \
            doneBefore 0 complete 0 start "" end "" n [llength $order] \
            days [::woodpecker::scopeDays $scope $cycle]]]
        lappend lines [T WoodpeckerCycleOver [expr {$cycle - 1}] $rest]
        lappend notes [lindex $lines end]
    }
    set n [dict get $pr n]
    set start [expr {[dict get $pr start] ne "" ? [dict get $pr start] : $today}]
    if {$rest ne "" && $today < $rest} { set start $rest }
    set days [dict get $pr days]
    set plan [::woodpecker::plan $n $days $start [dict get $pr doneBefore] $today]
    set doneToday [expr {[dict get $pr done] - [dict get $pr doneBefore]}]
    lappend lines [T WoodpeckerCycleLine $cycle [dict get $pr done] $n $days [dict get $plan deadline]]
    lappend lines [T WoodpeckerQuotaLine $doneToday [dict get $plan quota]]
    switch -- [dict get $plan status] {
        quota_raised { lappend lines [T WoodpeckerQuotaRaised [dict get $plan quota] [dict get $plan base]] }
        deadline_moved { lappend lines [T WoodpeckerDeadlineMoved [dict get $plan slip] [dict get $plan deadline] [dict get $plan quota]] }
        over_stretch { lappend lines [T WoodpeckerOverStretch [dict get $plan deadline] [dict get $plan quota]] }
    }
    lappend notes {*}[lrange $lines [expr {[llength $notes] + 2}] end]
    set locked [llength [dict get $pr locked]]
    if {$locked} { lappend notes [T WoodpeckerCircleNote $n $locked] }
    return [dict merge $plan [dict create cycle $cycle next [dict get $pr next] pos [dict get $pr pos] \
        n $n total $total all $all order [dict get $pr order] locked [dict get $pr locked] \
        doneToday $doneToday start $start rest $rest lines $lines notes $notes meta $meta \
        done [dict get $pr done] days $days xs $xs cs $cs retired $retired]]
}

proc ::woodpecker::ui::deleteSet {} {
    variable run
    set dir [current]
    if {$dir eq "" || $run(on)} { return }
    set name [dict get [::woodpecker::readMeta $dir] name]
    if {[tk_messageBox -icon warning -type yesno -parent .woodpeckerWin -title [tr WoodpeckerTitle] \
            -message [T WoodpeckerDeleteAsk $name]] ne "yes"} { return }
    set blocked 0
    set err [catch {
        set want [file normalize [::woodpecker::set::basePath $dir]]
        foreach b [sc_base list] {
            if {[file normalize [file rootname [sc_base filename $b]]] eq $want} {
                ::file::Close $b
                # The user may have cancelled the discard confirmation: the
                # database is still open, and deleting its folder would leave
                # it writing into deleted files.
                set still 1
                catch { set still [sc_base inUse $b] }
                if {$still} { set blocked 1 }
            }
        }
    }]
    if {$err || $blocked} { return }
    file delete -force $dir
    refresh
}

################################################################################
# Reset statistics (Decision 9): the log is put aside as a ring and the set
# starts again from cycle 1; Restore brings the newest ring back.

# The Restore button, only when the set has a ring.
proc ::woodpecker::ui::restoreShow {dir} {
    variable w
    variable txt
    set b $w.home.danger.restore
    if {![winfo exists $b]} { return }
    set rings [expr {$dir eq "" ? {} : [::woodpecker::rings $dir]}]
    if {[llength $rings]} {
        set txt(restore) [T WoodpeckerRestore [fmtDay [lindex $rings 0 1]]]
        if {![winfo ismapped $b]} { pack $b -side left -padx {0 6} -after $w.home.danger.reset }
    } else {
        pack forget $b
    }
}

proc ::woodpecker::ui::fmtDay {ymd} {
    return [clock format [clock scan $ymd -format %Y-%m-%d] -format "%d %b %Y"]
}

proc ::woodpecker::ui::resetDialog {} {
    variable run
    variable reset
    set dir [current]
    if {$dir eq "" || $run(on)} { return }
    set d .woodpeckerReset
    if {[winfo exists $d]} { raise $d; return }
    set dp [dayPlan $dir]
    set meta [dict get $dp meta]
    array unset reset
    array set reset [list dir $dir days [expr {[dict exists $meta days1] ? [dict get $meta days1] : 28}] \
        n [llength [dict get [::woodpecker::scopeAt {} 1 [dict get $dp all] [dict get $dp retired]] order]]]
    set reset(setDays) $reset(days)
    win::createDialog $d
    ::setTitle $d [tr WoodpeckerResetTitle]
    fonts
    set v ::woodpecker::ui
    set f [ttk::frame $d.f -padding 8]
    pack $f -fill both -expand 1
    set logged [llength [dict get $dp xs]]
    ttk::label $f.m -text [T WoodpeckerResetAsk [dict get $meta name] $logged] -wraplength 440 -justify left
    ttk::label $f.ldays -text [tr WoodpeckerDays1]
    ttk::spinbox $f.days -from 1 -to 365 -width 6 -textvariable ${v}::reset(days)
    ttk::label $f.load -textvariable ${v}::reset(load) -wraplength 440 -justify left
    grid $f.m - -sticky w -pady {0 8}
    grid $f.ldays $f.days -sticky w -pady 2
    grid configure $f.ldays -padx {0 10}
    grid $f.load - -sticky w -pady {2 4}
    ttk::frame $d.b -padding {10 6 10 10}
    ttk::button $d.b.ok -text [tr WoodpeckerResetDo] -command ${v}::resetApply
    ttk::button $d.b.cancel -text $::tr(Cancel) -command [list destroy $d] -default active
    pack $d.b.cancel $d.b.ok -side right -padx 4
    pack $d.b -fill x
    resetLoad
    trace add variable ${v}::reset(days) write ${v}::resetLoad
    bind $d <Destroy> "+if {{%W} eq {$d}} { trace remove variable ${v}::reset(days) write ${v}::resetLoad }"
    focus $d.b.cancel
}

proc ::woodpecker::ui::resetLoad {args} {
    variable reset
    set reset(load) [loadText $reset(n) $reset(days)]
}

proc ::woodpecker::ui::resetApply {} {
    variable reset
    set d .woodpeckerReset
    if {![string is integer -strict $reset(days)] || $reset(days) < 1} {
        tk_messageBox -icon error -parent $d -message [T WoodpeckerBadNumber $reset(days)]
        return
    }
    destroy $d
    # An open inner circle dialog holds a plan made from the log being put aside.
    destroy .woodpeckerCircle
    if {[catch { ::woodpecker::resetLog $reset(dir) [clock seconds] $reset(days) $reset(setDays) } err]} {
        tk_messageBox -icon error -parent .woodpeckerWin -message $err
    }
    refresh
}

proc ::woodpecker::ui::restoreStats {} {
    variable run
    set dir [current]
    if {$dir eq "" || $run(on)} { return }
    set rings [::woodpecker::rings $dir]
    if {![llength $rings]} { return }
    lassign [::woodpecker::readLog $dir] xs
    set msg [T WoodpeckerRestoreAsk [fmtDay [lindex $rings 0 1]]]
    if {[llength $xs]} { append msg "\n\n" [T WoodpeckerRestoreSwap [llength $xs]] }
    if {[tk_messageBox -icon question -type yesno -parent .woodpeckerWin -title [tr WoodpeckerTitle] \
            -message $msg] ne "yes"} { return }
    destroy .woodpeckerCircle
    if {[catch { ::woodpecker::restoreRing $dir [clock seconds] } err]} {
        tk_messageBox -icon error -parent .woodpeckerWin -message $err
    }
    refresh
}

################################################################################
# The inner circle (Decision 8): a cycle inside the cycle, on the first
# exercises of the set, with the others locked until they are opened.

proc ::woodpecker::ui::circleDialog {} {
    variable run
    variable circle
    set dir [current]
    if {$dir eq "" || $run(on) || ![syncSet $dir]} { return }
    set d .woodpeckerCircle
    if {[winfo exists $d]} { raise $d; return }
    set now [clock seconds]
    set today [::woodpecker::today $now]
    set dp [dayPlan $dir $now]
    set meta [dict get $dp meta]
    set days1 [expr {[dict exists $meta days1] ? [dict get $meta days1] : 28}]
    set args [list [dict get $dp xs] [dict get $dp cs] [dict get $dp all] [dict get $dp retired] $days1]
    array unset circle
    array set circle [list dir $dir today $today now $now args $args name [dict get $meta name] \
        bundled [expr {[dict exists $meta source] && [dict get $meta source] eq "bundled"}] \
        rest keep newName [T WoodpeckerCirclePart [dict get $meta name]]]
    # Locked exercises for the next cycle that can still change: open them;
    # otherwise draw a circle.
    set circle(dp) $dp
    if {![catch { ::woodpecker::openPlan {*}$args $today } op]} {
        set circle(mode) open
        set circle(plan) $op
        # The days left of the running cycle, or a first cycle's days for
        # one where the opened exercises are new.
        if {[dict get $op daysLeft]} {
            set circle(days) [expr {max(1, [dict get $dp daysLeft])}]
            set circle(daysLabel) [T WoodpeckerCircleDaysLeft [dict get $op cycle]]
        } else {
            set circle(days) $days1
            set circle(daysLabel) [T WoodpeckerCircleDaysNext [dict get $op cycle]]
        }
    } else {
        set circle(mode) lock
        set base [dict get $dp n]
        if {$base < 2} {
            tk_messageBox -icon info -parent .woodpeckerWin -message [tr WoodpeckerCircleNone]
            return
        }
        set circle(base) $base
        set circle(size) [expr {max(1, min($base - 1, ($base + 1) / 2))}]
    }
    win::createDialog $d
    ::setTitle $d [tr WoodpeckerCircleTitle]
    fonts
    set v ::woodpecker::ui
    set f [ttk::frame $d.f -padding 8]
    pack $f -fill both -expand 1
    ttk::label $f.head -text [tr WoodpeckerCircleTitle] -font woodpeckerHead
    grid $f.head - - -sticky w -pady {0 4}
    if {$circle(mode) eq "lock"} {
        ttk::label $f.intro -text [tr WoodpeckerCircleIntro] -wraplength 440 -justify left
        ttk::label $f.lsize -text [tr WoodpeckerCircleSize]
        ttk::frame $f.sz
        ttk::spinbox $f.sz.size -from 1 -to [expr {$circle(base) - 1}] -width 6 -textvariable ${v}::circle(size)
        ttk::label $f.sz.of -text [T WoodpeckerCircleOf $circle(base)]
        pack $f.sz.size $f.sz.of -side left -padx {0 6}
        ttk::label $f.ldays -textvariable ${v}::circle(daysLabel)
        ttk::spinbox $f.days -from 1 -to 365 -width 6 -textvariable ${v}::circle(days)
        ttk::label $f.load -textvariable ${v}::circle(load) -wraplength 440 -justify left
        ttk::label $f.lrest -textvariable ${v}::circle(restLabel)
        set keep WoodpeckerCircleKeep
        set move WoodpeckerCircleMove
        set give WoodpeckerCircleGive
        set ok WoodpeckerCircleStart
        grid $f.intro - - -sticky w -pady {0 8}
        grid $f.lsize $f.sz -sticky w -pady 2
        grid $f.ldays $f.days -sticky w -pady 2
        grid configure $f.lsize $f.ldays -padx {0 10}
        grid $f.load - - -sticky w -pady {2 8}
        grid $f.lrest - - -sticky w
        # The days asked depend on the size: a circle already done in the
        # running cycle starts with the next one.
        circleDaysDefault
    } else {
        set op $circle(plan)
        set opened [llength [dict get $op opened]]
        set inCircle [expr {[llength [dict get $op order]] - $opened}]
        ttk::label $f.intro -text [T WoodpeckerCircleState $inCircle $opened] -wraplength 440 -justify left
        grid $f.intro - - -sticky w -pady {0 8}
        set keep WoodpeckerCircleOpenHere
        set move WoodpeckerCircleOpenMove
        set give WoodpeckerCircleOpenGive
        set ok WoodpeckerCircleOpen
        # What opening them here does depends on when: during the circle, or
        # with the next cycle.
        if {[dict get $op daysLeft]} {
            set circle(keepHelp) [T WoodpeckerCircleOpenNow $opened]
        } else {
            set circle(keepHelp) [T WoodpeckerCircleOpenNext [dict get $op cycle] [llength [dict get $op order]]]
        }
    }
    if {$circle(mode) eq "lock"} { set circle(keepHelp) [tr WoodpeckerCircleKeepHelp] }
    # Each choice: a short label, and under it in grey what it does.
    set r [ttk::frame $f.rest -padding {16 2 0 0}]
    foreach {key label help} [list keep $keep "" move $move WoodpeckerCircleMoveHelp give $give WoodpeckerCircleGiveHelp] {
        if {$key eq "give" && !$circle(bundled)} { continue }
        ttk::radiobutton $r.$key -text [tr $label] -variable ${v}::circle(rest) -value $key -command ${v}::circleUpdate
        if {$help eq ""} {
            ttk::label $r.${key}Help -textvariable ${v}::circle(keepHelp)
        } else {
            ttk::label $r.${key}Help -text [tr $help]
        }
        $r.${key}Help configure -wraplength 400 -justify left -font woodpeckerSmall -foreground [color muted] \
            -padding {22 0 0 6}
        grid $r.$key -sticky w
        grid $r.${key}Help -sticky w
        if {$key eq "keep" && $circle(mode) eq "open"} {
            set h [ttk::frame $r.here -padding {22 0 0 8}]
            ttk::label $h.ldays -textvariable ${v}::circle(daysLabel)
            ttk::spinbox $h.days -from 1 -to 365 -width 6 -textvariable ${v}::circle(days)
            ttk::label $h.load -textvariable ${v}::circle(load) -wraplength 400 -justify left
            grid $h.ldays $h.days -sticky w
            grid configure $h.ldays -padx {0 10}
            grid $h.load - -sticky w
            grid $h -sticky w
        }
        if {$key eq "move"} {
            set nm [ttk::frame $r.name -padding {22 0 0 8}]
            ttk::label $nm.l -text [tr WoodpeckerCircleNewName]
            ttk::entry $nm.e -textvariable ${v}::circle(newName) -width 30
            grid $nm.l $nm.e -sticky w
            grid configure $nm.l -padx {0 10}
            grid $nm -sticky w
        }
    }
    grid $r - - -sticky w
    ttk::frame $d.b -padding {10 6 10 10}
    ttk::button $d.b.ok -text [tr $ok] -command ${v}::circleApply -default active
    ttk::button $d.b.cancel -text $::tr(Cancel) -command [list destroy $d]
    pack $d.b.cancel $d.b.ok -side right -padx 4
    pack $d.b -fill x
    circleUpdate
    trace add variable ${v}::circle write ${v}::circleUpdate
    bind $d <Destroy> "+if {{%W} eq {$d}} { trace remove variable ${v}::circle write ${v}::circleUpdate }"
}

# The circle being drawn, as ::woodpecker::circlePlan sees it; "" while the
# size is not valid.
proc ::woodpecker::ui::circlePlanNow {} {
    variable circle
    if {[catch { ::woodpecker::circlePlan {*}$circle(args) $circle(size) $circle(today) } cp]} { return "" }
    return $cp
}

# The days field of a new circle: the days left of the running cycle, or the
# next cycle's days when the circle starts with it.
proc ::woodpecker::ui::circleDaysDefault {} {
    variable circle
    set cp [circlePlanNow]
    set mode [expr {$cp ne "" && [dict get $cp daysLeft] ? "left" : "next"}]
    if {[info exists circle(daysMode)] && $circle(daysMode) eq $mode} { return }
    set circle(daysMode) $mode
    set dp $circle(dp)
    if {$mode eq "left"} {
        set circle(days) [expr {max(1, [dict get $dp daysLeft])}]
        set circle(daysLabel) [T WoodpeckerCircleDaysLeft [dict get $dp cycle]]
    } else {
        set next [expr {$cp ne "" ? [dict get $cp from] : [dict get $dp cycle] + 1}]
        set sc [::woodpecker::scopeAt [lindex $circle(args) 1] $next [lindex $circle(args) 2] \
            [lindex $circle(args) 3] [lindex $circle(args) 4]]
        set circle(days) [::woodpecker::scopeDays $sc $next]
        set circle(daysLabel) [T WoodpeckerCircleDaysNext $next]
    }
}

proc ::woodpecker::ui::circleUpdate {args} {
    variable circle
    set d .woodpeckerCircle
    if {![winfo exists $d.f.rest]} { return }
    if {$circle(rest) eq "move"} { grid $d.f.rest.name } else { grid remove $d.f.rest.name }
    if {$circle(mode) eq "open"} {
        if {$circle(rest) eq "keep"} { grid $d.f.rest.here } else { grid remove $d.f.rest.here }
        set circle(load) [circleLoad $circle(plan) $circle(days)]
        return
    }
    circleDaysDefault
    set cp [circlePlanNow]
    if {$cp eq ""} { set circle(load) ""; set circle(restLabel) ""; return }
    set circle(restLabel) [T WoodpeckerCircleRest [llength [dict get $cp locked]]]
    set circle(load) [circleLoad $cp $circle(days)]
}

# The daily load of a new scope ({cycle order daysLeft}, from circlePlan or
# openPlan): in the days left of the running cycle, what is left of it; in a
# cycle not begun, all of it.
proc ::woodpecker::ui::circleLoad {plan days} {
    variable circle
    if {![string is integer -strict $days] || $days < 1} { return "" }
    set n [llength [dict get $plan order]]
    if {![dict get $plan daysLeft]} { return [loadText $n $days] }
    set done [dict create]
    foreach x [lindex $circle(args) 0] {
        if {[dict get $x cycle] == [dict get $plan cycle] && [dict get $x ex] in [dict get $plan order]} {
            dict set done [dict get $x ex] 1
        }
    }
    set left [expr {max(0, $n - [dict size $done])}]
    return [T WoodpeckerLoadLeft [expr {int(ceil(double($left) / $days))}] $days]
}

# The planned length of the running cycle when `days` are left of it: the days
# already gone since it began, plus those.
proc ::woodpecker::ui::circleLength {days} {
    variable circle
    set start [dict get $circle(dp) start]
    set gone [expr {[::woodpecker::dayNum $circle(today)] - [::woodpecker::dayNum $start]}]
    return [expr {max(1, $gone + $days)}]
}

proc ::woodpecker::ui::circleApply {} {
    variable circle
    set d .woodpeckerCircle
    set days $circle(days)
    if {![string is integer -strict $days] || $days < 1} {
        tk_messageBox -icon error -parent $d -message [T WoodpeckerBadNumber $days]
        return
    }
    set dir $circle(dir)
    # Puzzles deleted or added while the dialog was open make its plan stale.
    if {![syncSet $dir]} { return }
    if {[lsort -integer [dict keys [::woodpecker::readExercises $dir]]] ne [lindex $circle(args) 2]} {
        destroy $d
        refresh
        circleDialog
        return
    }
    if {$circle(mode) eq "lock"} {
        set cp [circlePlanNow]
        if {$cp eq ""} {
            tk_messageBox -icon error -parent $d -message [T WoodpeckerBadNumber $circle(size)]
            return
        }
        set out [dict get $cp locked]
    } else {
        set out [dict get $circle(plan) opened]
    }
    set name [string trim $circle(newName)]
    if {$circle(rest) eq "move" && $name eq ""} { return }
    if {$circle(rest) eq "give" && [tk_messageBox -icon warning -type yesno -parent $d \
            -title [tr WoodpeckerCircleTitle] -message [T WoodpeckerCircleGiveAsk [llength $out]]] ne "yes"} {
        return
    }
    destroy $d
    set msg ""
    if {[catch {
        # First the new set, so that a failure leaves this one as it was.
        if {$circle(rest) eq "move"} {
            . configure -cursor watch
            update idletasks
            set new [::woodpecker::set::splitOff $dir $out $name]
            set msg [T WoodpeckerCircleMoved [llength $out] $name]
        }
        if {$circle(mode) eq "lock"} {
            set length [expr {[dict get $cp daysLeft] ? [circleLength $days] : $days}]
            ::woodpecker::logScope $dir $circle(now) [dict get $cp cycle] \
                [::woodpecker::rangesFormat [dict get $cp order]] $length [dict get $cp from]
        } elseif {$circle(rest) eq "keep"} {
            set op $circle(plan)
            set length [expr {[dict get $op daysLeft] ? [circleLength $days] : $days}]
            ::woodpecker::logScope $dir $circle(now) [dict get $op cycle] \
                "[::woodpecker::rangesFormat [dict get $op order]] *" $length
        }
        if {$circle(rest) in {move give}} { ::woodpecker::set::retire $dir $out }
    } err]} {
        . configure -cursor ""
        tk_messageBox -icon error -parent .woodpeckerWin -message $err
        refresh
        return
    }
    . configure -cursor ""
    refresh
    if {$msg ne ""} { tk_messageBox -icon info -parent .woodpeckerWin -message $msg }
}

################################################################################
# Creating a set

proc ::woodpecker::ui::presetLabels {} {
    return [list automatic [tr WoodpeckerPreset_automatic] standard [tr WoodpeckerPreset_standard] \
        challenge [tr WoodpeckerPreset_challenge] tough [tr WoodpeckerPreset_tough] \
        custom [tr WoodpeckerPreset_custom]]
}

proc ::woodpecker::ui::newDialog {} {
    variable newCfg
    set d .woodpeckerNew
    if {[winfo exists $d]} { raise $d; return }
    if {[catch { ::woodpecker::set::rootDir } err]} {
        tk_messageBox -icon error -parent .woodpeckerWin -message [T WoodpeckerNoDataDir $::woodpecker::dataDir]
        return
    }
    win::createDialog $d
    ::setTitle $d [tr WoodpeckerNewTitle]
    fonts
    set v ::woodpecker::ui
    set preset $::woodpecker::ui::lastPreset
    if {$preset ni [dict keys [presetLabels]]} { set preset standard }
    array set newCfg [list name "Woodpecker [clock format [clock seconds] -format %Y-%m-%d]" \
        source puzzles useLichess 0 count $::woodpecker::ui::lastCount color both theme [tr WoodpeckerThemeMix] \
        file "" days1 $::woodpecker::ui::lastDays restDays 1 preset $preset \
        presetLabel [dict get [presetLabels] $preset] \
        easiest 0 easier 25 normal 60 harder 15 hardest 0 \
        token [::woodpecker::set::tokenRead] tokenState "" tokenUser "" tokenRating "" \
        rating $::woodpecker::ui::lastRating]
    set f [ttk::frame $d.f -padding 4]
    ttk::label $f.lname -text [tr WoodpeckerName]
    ttk::entry $f.name -textvariable ${v}::newCfg(name) -width 36
    # The puzzles shipped with Scid by default; Lichess under Advanced.
    ttk::radiobutton $f.rl -text [tr WoodpeckerFromPuzzles] -variable ${v}::newCfg(source) -value puzzles \
        -command ${v}::sourceShow
    set l [ttk::frame $f.lich -padding {20 2 0 0}]
    # The levels are relative to this rating, whatever the source.
    ttk::label $l.lrating -text [tr WoodpeckerRatingAsk]
    ttk::spinbox $l.rating -from 400 -to 3200 -increment 50 -width 6 -textvariable ${v}::newCfg(rating) \
        -command ${v}::presetChosen
    bind $l.rating <KeyRelease> ${v}::presetChosen
    ttk::label $l.lcount -text [tr WoodpeckerCount]
    ttk::spinbox $l.count -from 20 -to 2000 -increment 50 -width 6 -textvariable ${v}::newCfg(count)
    ttk::label $l.ldiff -text [tr WoodpeckerDifficulty]
    ttk::combobox $l.preset -state readonly -width 30 -values [dict values [presetLabels]] \
        -textvariable ${v}::newCfg(presetLabel)
    bind $l.preset <<ComboboxSelected>> ${v}::presetChosen
    ttk::label $l.presethelp -textvariable ${v}::newCfg(presetHelp) -wraplength 400 -justify left \
        -foreground [color muted]
    ttk::frame $l.diff
    set col 0
    foreach lv $::woodpecker::set::LEVELS {
        ttk::label $l.diff.l$lv -text [tr WoodpeckerLevel_$lv]
        ttk::spinbox $l.diff.s$lv -from 0 -to 100 -increment 5 -width 4 -textvariable ${v}::newCfg($lv)
        grid $l.diff.l$lv -row 0 -column $col -padx 3
        grid $l.diff.s$lv -row 1 -column $col -padx 3
        incr col
    }
    ttk::label $l.ltheme -text [tr WoodpeckerTheme]
    set themes [list [tr WoodpeckerThemeMix]]
    if {[info exists ::lichess_puzzles::themeNames]} { lappend themes {*}$::lichess_puzzles::themeNames }
    ttk::combobox $l.theme -state readonly -width 30 -values $themes -textvariable ${v}::newCfg(theme)
    ttk::label $l.lcolor -text [tr WoodpeckerColor]
    ttk::frame $l.color
    foreach c {both white black} {
        ttk::radiobutton $l.color.$c -text [tr WoodpeckerColor_$c] -variable ${v}::newCfg(color) -value $c
        pack $l.color.$c -side left -padx {0 8}
    }
    set a [ttk::labelframe $l.adv -text [tr WoodpeckerAdvanced] -padding 6]
    ttk::checkbutton $a.use -text [tr WoodpeckerUseLichess] -variable ${v}::newCfg(useLichess) \
        -command "${v}::tokenShow; ${v}::presetChosen"
    ttk::label $a.ltoken -text [tr WoodpeckerToken]
    ttk::frame $a.tok
    ttk::entry $a.tok.e -textvariable ${v}::newCfg(token) -show * -width 28
    ttk::button $a.tok.b -text [tr WoodpeckerTokenSave] -command ${v}::tokenSave
    pack $a.tok.e -side left
    pack $a.tok.b -side left -padx 4
    ttk::label $a.toklink -text [tr WoodpeckerTokenCreate] -foreground [color link] -cursor hand2
    bind $a.toklink <ButtonRelease-1> [list ${v}::openLink [::woodpecker::set::tokenCreateUrl]]
    ttk::label $a.tokstate -textvariable ${v}::newCfg(tokenText) -wraplength 400 -justify left
    grid $a.use - -sticky w
    grid $a.ltoken $a.tok -sticky w -pady 2
    grid x $a.toklink -sticky w
    grid x $a.tokstate -sticky w
    grid configure $a.ltoken -padx {0 10}
    grid $l.lrating $l.rating -sticky w -pady {0 6}
    grid $l.lcount $l.count -sticky w -pady 2
    grid $l.ldiff $l.preset -sticky w -pady 2
    grid x $l.presethelp -sticky w
    grid x $l.diff -sticky w -pady 2
    grid $l.ltheme $l.theme -sticky w -pady 2
    grid $l.lcolor $l.color -sticky w -pady 2
    grid $l.adv - -sticky ew -pady {8 2}
    grid configure $l.lrating $l.lcount $l.ldiff $l.ltheme $l.lcolor -padx {0 10}
    ttk::radiobutton $f.rf -text [tr WoodpeckerFromFile] -variable ${v}::newCfg(source) -value file \
        -command ${v}::sourceShow
    ttk::frame $f.file -padding {20 0 0 0}
    ttk::entry $f.file.e -textvariable ${v}::newCfg(file) -width 36
    ttk::button $f.file.b -text "..." -width 3 -command ${v}::chooseFile
    pack $f.file.e -side left -fill x -expand 1
    pack $f.file.b -side left -padx 4
    ttk::label $f.filehelp -text [tr WoodpeckerFileHelp] -wraplength 440 -justify left \
        -padding {20 0 0 0} -foreground [color muted]
    ttk::separator $f.sep
    ttk::label $f.ldays -text [tr WoodpeckerDays1]
    ttk::spinbox $f.days -from 1 -to 120 -width 5 -textvariable ${v}::newCfg(days1)
    ttk::label $f.lrest -text [tr WoodpeckerRestDays]
    ttk::spinbox $f.rest -from 0 -to 14 -width 5 -textvariable ${v}::newCfg(restDays)
    ttk::label $f.dayshelp -text [tr WoodpeckerDaysHelp] -wraplength 440 -justify left -foreground [color muted]
    # What the plan asks every day, before the set exists.
    ttk::label $f.load -textvariable ${v}::newCfg(loadText) -wraplength 440 -justify left
    grid $f.lname $f.name -sticky w -pady 3
    grid $f.rl - -sticky w -pady {8 2}
    grid $f.lich - -sticky w
    grid $f.rf - -sticky w -pady {10 2}
    grid $f.file - -sticky ew
    grid $f.filehelp - -sticky w
    grid $f.sep - -sticky ew -pady 8
    grid $f.ldays $f.days -sticky w -pady 2
    grid $f.lrest $f.rest -sticky w -pady 2
    grid $f.dayshelp - -sticky w -pady 2
    grid $f.load - -sticky w -pady {4 2}
    ttk::frame $d.b -padding {10 6 10 10}
    ttk::button $d.b.ok -text [tr WoodpeckerCreate] -command ${v}::create -default active
    ttk::button $d.b.cancel -text $::tr(Cancel) -command [list destroy $d]
    pack $d.b.cancel $d.b.ok -side right -padx 4
    # The buttons stay at the bottom; the form above scrolls when the screen
    # is too small for it (large fonts, scaling, a long translation).
    pack $d.b -side bottom -fill x
    presetChosen
    tokenShow
    sourceShow
    # After the rows above are in place, so the window is sized for what shows.
    scrollForm $d $f
    set newCfg(fileCount) ""
    set newCfg(fileCounted) ""
    loadUpdate
    trace add variable ${v}::newCfg write ${v}::loadUpdate
    bind $d <Destroy> "+if {{%W} eq {$d}} { trace remove variable ${v}::newCfg write ${v}::loadUpdate }"
    if {$newCfg(token) ne ""} { after idle ::woodpecker::ui::tokenVerify }
}

# The form of the new-set dialog in a scrolled canvas, capped to the screen so
# that the Create button underneath is always reachable.
proc ::woodpecker::ui::scrollForm {d f} {
    set cv $d.cv
    canvas $cv -highlightthickness 0 -borderwidth 0 -background [color bg] \
        -width [winfo reqwidth $f] -height [winfo reqheight $f] -yscrollcommand [list $d.vs set]
    ttk::scrollbar $d.vs -command [list $cv yview]
    # The scrollbar is always there, so that the window is sized with it and
    # the user knows the form can scroll; it is greyed out while all fits.
    pack $d.vs -side right -fill y
    pack $cv -side left -fill both -expand 1
    $cv create window 0 0 -window $f -anchor nw -tags in
    # The form was made before the canvas, which would hide it: stack it above.
    raise $f
    # The form may run past the canvas, over the buttons: they stay on top.
    raise $d.b
    set fit [list ::woodpecker::ui::formFit $d]
    bind $cv <Configure> $fit
    bind $f <Configure> $fit
    bind $d <MouseWheel> [list ::woodpecker::ui::formWheelDelta $d %D]
    bind $d <Button-4> [list ::woodpecker::ui::formWheel $d -3]
    bind $d <Button-5> [list ::woodpecker::ui::formWheel $d 3]
}

proc ::woodpecker::ui::formWheel {d n} {
    if {[winfo exists $d.vs] && ![$d.vs instate disabled]} { $d.cv yview scroll $n units }
}

proc ::woodpecker::ui::formWheelDelta {d delta} {
    formWheel $d [expr {$delta > 0 ? -3 : 3}]
}

proc ::woodpecker::ui::formFit {d {natural 0}} {
    set cv $d.cv
    set f $d.f
    if {![winfo exists $cv] || ![winfo exists $f]} { return }
    set rh [winfo reqheight $f]
    set rw [winfo reqwidth $f]
    # Room for the title bar, a panel and the button row.
    set maxh [expr {max(200, [winfo screenheight $d] - 170)}]
    $cv configure -width $rw -height [expr {min($rh, $maxh)}]
    set cw [expr {max([winfo width $cv], $rw)}]
    # The form's size is set here, so whatever adds or hides rows must call formFit.
    $cv itemconfigure in -width $cw -height $rh
    $cv configure -scrollregion [list 0 0 $cw $rh]
    if {$rh > [winfo height $cv] && [winfo height $cv] > 1} {
        $d.vs state !disabled
    } else {
        $d.vs state disabled
        $cv yview moveto 0
    }
    # A window mapped for another layout keeps its size: let it follow the form.
    if {$natural} { wm geometry $d {} }
}

# Only the options of the chosen source take room in the dialog.
proc ::woodpecker::ui::sourceShow {} {
    variable newCfg
    set f .woodpeckerNew.f
    if {![winfo exists $f.lich]} { return }
    if {$newCfg(source) eq "file"} {
        grid remove $f.lich
        grid $f.file
        grid $f.filehelp
    } else {
        grid $f.lich
        grid remove $f.file $f.filehelp
    }
    after idle [list ::woodpecker::ui::formFit .woodpeckerNew 1]
}

# The daily load of a first cycle, as one sentence (empty while the number of
# exercises is unknown: a Scid database not yet read). Only the first cycle:
# the later ones have fewer days, but by then the trainee is faster too.
proc ::woodpecker::ui::loadText {n days1} {
    set load [::woodpecker::dailyLoad $n $days1 1]
    if {![llength $load]} { return "" }
    set c1 [lindex $load 0]
    if {[dict get $c1 days] == 1} { return [T WoodpeckerLoadOneDay $n] }
    return [T WoodpeckerLoad [dict get $c1 perDay] [dict get $c1 days]]
}

proc ::woodpecker::ui::loadUpdate {args} {
    variable newCfg
    if {![info exists newCfg(days1)]} { return }
    set n ""
    if {$newCfg(source) eq "file"} {
        if {$newCfg(file) ne $newCfg(fileCounted)} {
            set newCfg(fileCounted) $newCfg(file)
            set newCfg(fileCount) [::woodpecker::set::countFileExercises $newCfg(file)]
        }
        set n $newCfg(fileCount)
    } else {
        set n $newCfg(count)
    }
    set newCfg(loadText) [loadText $n $newCfg(days1)]
}

proc ::woodpecker::ui::presetChosen {} {
    variable newCfg
    set key custom
    dict for {k label} [presetLabels] { if {$label eq $newCfg(presetLabel)} { set key $k } }
    set newCfg(preset) $key
    set l .woodpeckerNew.f.lich
    if {$key eq "custom"} {
        grid $l.diff
        set newCfg(presetHelp) [tr WoodpeckerPresetHelp_custom]
    } else {
        grid remove $l.diff
        foreach lv $::woodpecker::set::LEVELS { set newCfg($lv) 0 }
        dict for {lv share} [::woodpecker::presetShares $key] { set newCfg($lv) $share }
        set newCfg(presetHelp) [tr WoodpeckerPresetHelp_$key]
    }
    set lichessToken [expr {$newCfg(useLichess) && $newCfg(tokenState) eq "ok"}]
    if {$lichessToken && $newCfg(tokenRating) ne ""} {
        append newCfg(presetHelp) " " [T WoodpeckerPresetRating $newCfg(tokenRating)]
    } elseif {$lichessToken} {
        append newCfg(presetHelp) " " [tr WoodpeckerPresetNoRating]
    } elseif {[string is integer -strict $newCfg(rating)]} {
        append newCfg(presetHelp) " " [T WoodpeckerPresetStated $newCfg(rating)]
    }
    after idle [list ::woodpecker::ui::formFit .woodpeckerNew]
}

# The line under the token: what the token is, or why a set needs one. The
# token rows only when Lichess is the source.
proc ::woodpecker::ui::tokenShow {} {
    variable newCfg
    set l .woodpeckerNew.f.lich
    set a $l.adv
    if {![winfo exists $a.tokstate]} { return }
    if {$newCfg(useLichess)} {
        foreach w [list $a.ltoken $a.tok $a.toklink $a.tokstate] { grid $w }
    } else {
        grid remove $a.ltoken $a.tok $a.toklink $a.tokstate
    }
    switch -- $newCfg(tokenState) {
        ok {
            set txt [T WoodpeckerTokenOk $newCfg(tokenUser)]
            if {$newCfg(tokenRating) ne ""} { append txt " " [T WoodpeckerTokenRating $newCfg(tokenRating)] }
            set c good
        }
        noscope { set txt [tr WoodpeckerTokenNoScope]; set c bad }
        invalid { set txt [tr WoodpeckerTokenInvalid]; set c bad }
        error   { set txt [tr WoodpeckerTokenUnchecked]; set c warn }
        checking { set txt [tr WoodpeckerTokenChecking]; set c muted }
        default { set txt [tr WoodpeckerTokenMissing]; set c warn }
    }
    set newCfg(tokenText) $txt
    $a.tokstate configure -foreground [color $c]
    # The rating field unless Lichess supplies the rating itself.
    if {$newCfg(useLichess) && $newCfg(tokenState) eq "ok"} {
        grid remove $l.lrating $l.rating
    } else {
        grid $l.lrating $l.rating
    }
    after idle [list ::woodpecker::ui::formFit .woodpeckerNew]
}

proc ::woodpecker::ui::tokenSave {} {
    variable newCfg
    set t [string trim $newCfg(token)]
    if {$t ne "" && ![::woodpecker::set::tokenValid $t]} {
        set newCfg(tokenState) invalid
        tokenShow
        return
    }
    catch { ::woodpecker::set::tokenWrite $t }
    if {$t eq ""} {
        set newCfg(tokenState) ""
        set newCfg(tokenRating) ""
        tokenShow
        presetChosen
        return
    }
    tokenVerify
}

proc ::woodpecker::ui::tokenVerify {} {
    variable newCfg
    set t [string trim $newCfg(token)]
    if {$t eq ""} { return }
    set newCfg(tokenState) checking
    tokenShow
    set r [::woodpecker::set::tokenCheck $t]
    if {![winfo exists .woodpeckerNew]} { return }
    set newCfg(tokenState) [dict get $r status]
    set newCfg(tokenUser) [dict get $r user]
    set newCfg(tokenRating) [dict get $r rating]
    # The account's rating is the best guess for the bundled puzzles too.
    if {$newCfg(tokenRating) ne ""} { set newCfg(rating) $newCfg(tokenRating) }
    tokenShow
    presetChosen
}

proc ::woodpecker::ui::chooseFile {} {
    variable newCfg
    set f [tk_getOpenFile -parent .woodpeckerNew -filetypes {
        {{PGN} {.pgn .PGN}} {{Scid} {.si5 .si4}} {{All} *}}]
    if {$f ne ""} {
        set newCfg(file) $f
        set newCfg(source) file
        sourceShow
        if {[string match "Woodpecker *" $newCfg(name)]} { set newCfg(name) [file rootname [file tail $f]] }
    }
}

proc ::woodpecker::ui::themeKey {label} {
    if {$label eq [tr WoodpeckerThemeMix] || ![info exists ::lichess_puzzles::themeNames]} { return mix }
    set i [lsearch -exact $::lichess_puzzles::themeNames $label]
    if {$i < 0} { return mix }
    return [lindex $::lichess_puzzles::themeKeys $i]
}

proc ::woodpecker::ui::create {} {
    variable newCfg
    set d .woodpeckerNew
    set name [string trim $newCfg(name)]
    if {$name eq ""} { return }
    # The exercise count belongs to the puzzle options, hidden for a file.
    set numbers {days1 restDays}
    if {$newCfg(source) eq "puzzles"} { lappend numbers count }
    foreach k $numbers {
        if {![string is integer -strict $newCfg($k)] || $newCfg($k) < 0} {
            tk_messageBox -icon error -parent $d -message [T WoodpeckerBadNumber $k]
            return
        }
    }
    set meta [::woodpecker::set::newMeta $name $newCfg(source) [expr {max(1, $newCfg(days1))}] \
        $newCfg(restDays) [clock seconds]]
    set ::woodpecker::ui::lastDays $newCfg(days1)
    if {$newCfg(source) eq "puzzles"} {
        set lichess $newCfg(useLichess)
        # The token matters only when Lichess is the source: a stale one never
        # blocks a set from the bundled puzzles.
        set token [expr {$lichess ? [string trim $newCfg(token)] : ""}]
        if {$token ne "" && $newCfg(tokenState) ne "ok"} { tokenVerify }
        if {$token ne "" && $newCfg(tokenState) in {invalid noscope}} {
            tk_messageBox -icon error -parent $d -message $newCfg(tokenText)
            return
        }
        # Lichess with a token knows the rating; every other case needs it.
        set rating ""
        if {$token eq ""} {
            set rating [string trim $newCfg(rating)]
            if {![string is integer -strict $rating] || $rating < 400 || $rating > 3200} {
                tk_messageBox -icon error -parent $d -message [tr WoodpeckerBadRating]
                return
            }
            set ::woodpecker::ui::lastRating $rating
        } else {
            catch { ::woodpecker::set::tokenWrite $token }
        }
        set shares [dict create]
        foreach lv $::woodpecker::set::LEVELS {
            if {[string is double -strict $newCfg($lv)] && $newCfg($lv) > 0} { dict set shares $lv $newCfg($lv) }
        }
        if {![dict size $shares] || $newCfg(count) < 1} {
            tk_messageBox -icon error -parent $d -message [tr WoodpeckerNoDifficulty]
            return
        }
        set ::woodpecker::ui::lastCount $newCfg(count)
        set ::woodpecker::ui::lastPreset $newCfg(preset)
        set spec [dict create count $newCfg(count) shares $shares angle [themeKey $newCfg(theme)] \
            color $newCfg(color) token $token rating $rating]
        dict set meta source [expr {$lichess ? "lichess" : "bundled"}]
        dict set meta preset $newCfg(preset)
        dict set meta shares $shares
        dict set meta angle [dict get $spec angle]
        dict set meta token [expr {$token ne ""}]
        if {$token ne "" && $newCfg(tokenRating) ne ""} { dict set meta rating $newCfg(tokenRating) }
        if {$rating ne ""} { dict set meta rating $rating }
        destroy $d
        set dir [::woodpecker::set::newDir $name]
        set fewer ""
        if {[catch {
            if {$lichess} {
                progressOpen [tr WoodpeckerDownloading] ::woodpecker::set::cancel
                set exs [::woodpecker::set::fetchLichess $spec ::woodpecker::ui::progressStep]
                if {[llength $exs] < $newCfg(count)} { set fewer [T WoodpeckerFewer [llength $exs] $newCfg(count)] }
            } else {
                progressOpen [tr WoodpeckerPicking] ""
                lassign [::woodpecker::set::fetchBundled $spec ::woodpecker::ui::progressStep] exs short
                set missing [tcl::mathop::+ 0 {*}[dict values $short]]
                if {$missing > 0} {
                    progressClose
                    set exs [shortfall $spec $exs $short $missing fewer]
                }
            }
            if {![llength $exs]} { error [tr WoodpeckerNoPuzzles] }
            # The same progress window when one is open: one bar per action.
            if {[winfo exists .woodpeckerProgress]} {
                progressStep 0 0 [tr WoodpeckerBuilding]
            } else {
                progressOpen [tr WoodpeckerBuilding] ""
            }
            set n [::woodpecker::set::buildFromExercises $dir $meta $exs]
        } err]} {
            progressClose
            file delete -force $dir
            if {$err ne "cancelled"} {
                tk_messageBox -icon error -parent .woodpeckerWin -message [T WoodpeckerCreateFailed $err]
            }
            refresh
            return
        }
        progressClose
        set msg [T WoodpeckerCreated $n]
        if {$fewer ne ""} { append msg "\n" $fewer }
        refresh
        selectSet $dir
        afterCreate $dir $msg
    } else {
        set file $newCfg(file)
        if {![file readable $file]} {
            tk_messageBox -icon error -parent $d -message [T WoodpeckerNoFile $file]
            return
        }
        destroy $d
        set dir [::woodpecker::set::newDir $name]
        progressOpen [tr WoodpeckerBuilding] ""
        if {[catch { ::woodpecker::set::buildFromFile $dir $meta $file } res]} {
            progressClose
            file delete -force $dir
            tk_messageBox -icon error -parent .woodpeckerWin -message [T WoodpeckerCreateFailed $res]
            refresh
            return
        }
        progressClose
        lassign $res n annotated skipped
        set msg [T WoodpeckerCreated $n]
        if {$skipped} { append msg "\n" [T WoodpeckerSkipped $skipped] }
        refresh
        selectSet $dir
        afterCreate $dir $msg
    }
}

# The bundled puzzles left fewer than asked at the trainee's level (after the
# band widened): offer to download the rest from Lichess, with the same levels.
# Returns the exercises to build; `fewerVar` gets the line for the final
# message when Lichess, too, gave fewer.
proc ::woodpecker::ui::shortfall {spec exs short missing fewerVar} {
    upvar 1 $fewerVar fewer
    set have [llength $exs]
    if {[tk_messageBox -icon question -type yesno -parent .woodpeckerWin -title [tr WoodpeckerTitle] \
            -message [T WoodpeckerShortAsk $have [dict get $spec count] $missing]] ne "yes"} {
        return $exs
    }
    progressOpen [tr WoodpeckerDownloading] ::woodpecker::set::cancel
    # The levels and band of the bundled draw (rating, no token), and none of
    # the puzzles it already chose.
    # Offline or cancelled: the set is still built from the puzzles found.
    if {[catch { ::woodpecker::set::fetchLichess [dict merge $spec [dict create count $missing shares $short \
            token "" skip [lmap e $exs {dict get $e id}]]] ::woodpecker::ui::progressStep } more]} {
        set fewer [T WoodpeckerFewer 0 $missing]
        if {$more ne "cancelled"} { append fewer "\n$more" }
        return $exs
    }
    if {[llength $more] < $missing} { set fewer [T WoodpeckerFewer [llength $more] $missing] }
    return [::woodpecker::set::byRating [concat $exs $more]]
}

proc ::woodpecker::ui::selectSet {dir} {
    variable w
    if {[winfo exists $w.home.sets] && [$w.home.sets exists $dir]} {
        $w.home.sets selection set $dir
        $w.home.sets see $dir
    }
}

# A new set: say what was built and offer the evaluation (no annotations ->
# strongly recommended; some -> complete or overwrite). A set whose every
# exercise came with its marks (the bundled puzzles) needs no question: the
# evaluation stays in the set's menu for anyone who wants their own engine's.
proc ::woodpecker::ui::afterCreate {dir msg} {
    set st [::woodpecker::set::markStatus $dir]
    if {[dict get $st reviewed] == [dict get $st total]} {
        tk_messageBox -icon info -parent .woodpeckerWin -title [tr WoodpeckerTitle] \
            -message "$msg\n\n[tr WoodpeckerMarksIncluded]"
        return
    }
    if {[dict get $st annotated] == 0} {
        if {[tk_messageBox -icon question -type yesno -parent .woodpeckerWin -title [tr WoodpeckerTitle] \
                -message "$msg\n\n[tr WoodpeckerEvalRecommended]"] eq "yes"} {
            # A set with the bundled marks needs only its Lichess top-ups
            # graded: `evaluate` leaves the marks that came with it alone.
            evaluate $dir
        }
        return
    }
    tk_messageBox -icon info -parent .woodpeckerWin -title [tr WoodpeckerTitle] -message $msg
    evaluate $dir
}

################################################################################
# Progress dialog

proc ::woodpecker::ui::progressOpen {title cancelVar} {
    variable progress
    set d .woodpeckerProgress
    catch { destroy $d }
    win::createDialog $d
    ::setTitle $d [tr WoodpeckerTitle]
    set progress(text) $title
    set progress(value) 0
    ttk::label $d.l -textvariable ::woodpecker::ui::progress(text) -width 46 -padding 10
    ttk::progressbar $d.p -length 340 -maximum 100 -variable ::woodpecker::ui::progress(value)
    pack $d.l -fill x
    pack $d.p -padx 10 -pady 4
    if {$cancelVar ne ""} {
        ttk::button $d.c -text $::tr(Cancel) -command [list set $cancelVar 1]
        pack $d.c -pady {4 10}
        # Closing the window is Cancel: without this the work would run on
        # with no dialog and no button left to stop it.
        wm protocol $d WM_DELETE_WINDOW [list set $cancelVar 1]
    }
    update idletasks
}

proc ::woodpecker::ui::progressStep {done total message} {
    variable progress
    if {![winfo exists .woodpeckerProgress]} { return }
    if {$total > 0} {
        set progress(value) [expr {100.0 * $done / $total}]
        set progress(text) "$message  ($done/$total)"
    } else {
        set progress(text) $message
    }
    update idletasks
}

proc ::woodpecker::ui::progressClose {} {
    catch { destroy .woodpeckerProgress }
}

################################################################################
# Evaluating a set

# `mode`: all | missing | unmarked | ask. With ask the dialog follows the
# trainee's rule:
#   no annotations -> grade the exercises without marks (the bundled sets keep
#                     the marks they shipped with), or all if none is without
#   some annotated -> complete with the review, or overwrite everything
#   all annotated  -> the review is optional: overwrite or keep
proc ::woodpecker::ui::evaluate {{dir ""} {mode ask}} {
    if {$dir eq ""} { set dir [current] }
    if {$dir eq ""} { return }
    if {[::woodpecker::eval::busy]} {
        tk_messageBox -icon info -parent .woodpeckerWin -message [tr WoodpeckerEvalBusy]
        return
    }
    if {![syncSet $dir]} { return }
    set exs [::woodpecker::readExercises $dir]
    set all [lsort -integer [dict keys $exs]]
    set st [::woodpecker::set::markStatus $dir]
    set total [dict get $st total]
    set annotated [dict get $st annotated]
    set author {}
    set marks [::woodpecker::readMarks $dir]
    set table [::woodpecker::marksAt $marks [::woodpecker::marksLatest $marks]]
    dict for {ex e} $table {
        if {[dict get $e source] eq "author"} { lappend author $ex }
    }
    set missing {}
    set unmarked {}
    foreach ex $all {
        if {$ex ni $author} { lappend missing $ex }
        if {![dict exists $table $ex]} { lappend unmarked $ex }
    }
    if {$mode eq "ask"} {
        if {$annotated == 0} {
            set mode [expr {[llength $unmarked] ? "unmarked" : "all"}]
        } elseif {$annotated < $total} {
            set ans [choice [T WoodpeckerSomeAnnotated $annotated $total] \
                [list missing [tr WoodpeckerComplete] all [tr WoodpeckerOverwrite] cancel $::tr(Cancel)]]
            if {$ans eq "cancel"} { return }
            set mode $ans
        } else {
            set ans [choice [T WoodpeckerAllAnnotated $total] \
                [list all [tr WoodpeckerOverwrite] cancel [tr WoodpeckerKeep]]]
            if {$ans eq "cancel"} { return }
            set mode all
        }
    }
    set list [expr {$mode eq "missing" ? $missing : ($mode eq "unmarked" ? $unmarked : $all)}]
    if {![llength $list]} { return }
    set engine [chooseEngine [llength $list]]
    if {$engine eq ""} { return }
    progressOpen [tr WoodpeckerEvaluating] ::woodpecker::ui::evalCancel
    set ::woodpecker::ui::evalCancel 0
    trace add variable ::woodpecker::ui::evalCancel write ::woodpecker::ui::evalCancelled
    if {[catch {
        ::woodpecker::eval::start $dir $engine $list ::woodpecker::ui::evalProgress \
            [list ::woodpecker::ui::evalDone $dir]
    } err]} {
        evalCleanup
        tk_messageBox -icon error -parent .woodpeckerWin -message $err
    }
}

proc ::woodpecker::ui::evalCancelled {args} { ::woodpecker::eval::cancel }

proc ::woodpecker::ui::evalCleanup {} {
    catch { trace remove variable ::woodpecker::ui::evalCancel write ::woodpecker::ui::evalCancelled }
    progressClose
}

proc ::woodpecker::ui::evalProgress {phase done total} {
    progressStep $done $total [tr WoodpeckerEvalPhase_$phase]
}

proc ::woodpecker::ui::evalDone {dir status summary} {
    evalCleanup
    switch -- $status {
        ok {
            set msg [T WoodpeckerEvalDone [dict get $summary exercises] [dict get $summary bang] \
                [dict get $summary bangbang] [dict get $summary moves]]
            if {[winfo exists .woodpeckerWin]} {
                tk_messageBox -icon info -parent .woodpeckerWin -title [tr WoodpeckerTitle] -message $msg
            }
        }
        error {
            tk_messageBox -icon error -title [tr WoodpeckerTitle] -message $summary
        }
    }
    refresh
}

# A small modal choice outside a session; returns the key of the button.
proc ::woodpecker::ui::choice {message buttons {parent .woodpeckerWin}} {
    set d .woodpeckerChoice
    catch { destroy $d }
    win::createDialog $d
    ::setTitle $d [tr WoodpeckerTitle]
    set ::woodpecker::ui::choiceAns cancel
    ttk::label $d.m -text $message -wraplength 400 -justify left -padding 12
    ttk::frame $d.b -padding {10 0 10 10}
    foreach {key label} $buttons {
        ttk::button $d.b.$key -text $label -command [list set ::woodpecker::ui::choiceAns $key]
        pack $d.b.$key -side left -padx 4
    }
    pack $d.m -fill x
    pack $d.b -fill x
    wm protocol $d WM_DELETE_WINDOW { set ::woodpecker::ui::choiceAns cancel }
    catch { ::tk::PlaceWindow $d widget $parent }
    grab $d
    vwait ::woodpecker::ui::choiceAns
    catch { grab release $d }
    catch { destroy $d }
    return $::woodpecker::ui::choiceAns
}

# The engine for an evaluation: the UCI presets; "" when cancelled.
proc ::woodpecker::ui::chooseEngine {count} {
    set names {}
    foreach n [::enginecfg::names] {
        set cfg [::enginecfg::get $n]
        if {[lindex $cfg 7] ni {"" 0 3}} { lappend names $n }
    }
    if {![llength $names]} {
        tk_messageBox -icon error -parent .woodpeckerWin -message [tr WoodpeckerNoEngine]
        return ""
    }
    if {$::woodpecker::ui::engine ni $names} { set ::woodpecker::ui::engine [lindex $names 0] }
    set d .woodpeckerEngine
    catch { destroy $d }
    win::createDialog $d
    ::setTitle $d [tr WoodpeckerEvaluate]
    set ::woodpecker::ui::engineAns ""
    ttk::label $d.m -text [T WoodpeckerEvalAsk $count] -wraplength 360 -justify left -padding 12
    ttk::combobox $d.c -state readonly -values $names -textvariable ::woodpecker::ui::engine -width 30
    ttk::frame $d.b -padding 10
    ttk::button $d.b.ok -text [tr WoodpeckerEvaluate] -command { set ::woodpecker::ui::engineAns $::woodpecker::ui::engine }
    ttk::button $d.b.cancel -text $::tr(Cancel) -command { set ::woodpecker::ui::engineAns "-" }
    pack $d.b.cancel $d.b.ok -side right -padx 4
    pack $d.m -fill x
    pack $d.c -padx 12 -anchor w
    pack $d.b -fill x
    wm protocol $d WM_DELETE_WINDOW { set ::woodpecker::ui::engineAns "-" }
    grab $d
    vwait ::woodpecker::ui::engineAns
    catch { grab release $d }
    catch { destroy $d }
    if {$::woodpecker::ui::engineAns eq "-"} { return "" }
    return $::woodpecker::ui::engineAns
}

################################################################################
# The session

proc ::woodpecker::ui::train {{dir ""}} {
    variable run
    variable w
    variable keysBound
    variable txt
    variable focus
    if {$dir eq ""} { set dir [current] }
    if {$dir eq "" || $run(on)} { return }
    if {[info exists ::playMode]} {
        tk_messageBox -icon info -parent $w -message [tr WoodpeckerOtherMode]
        return
    }
    # Pick up puzzles deleted or added in the set's database.
    if {![syncSet $dir]} { return }
    set now [clock seconds]
    set dp [dayPlan $dir $now]
    set exs [::woodpecker::readExercises $dir]
    if {![dict size $exs]} { refresh; return }
    if {[dict get $dp rest] ne "" && [::woodpecker::today $now] < [dict get $dp rest]} {
        if {[tk_messageBox -icon question -type yesno -parent $w -title [tr WoodpeckerTitle] \
                -message [T WoodpeckerRestAsk [dict get $dp rest] [dict get $dp cycle]]] ne "yes"} { return }
    }
    # An open inner circle dialog holds a plan made before this session's moves.
    destroy .woodpeckerCircle
    # The whole main window for the session: board and panel, nothing else.
    set focused [enterFocus]
    set xs [dict get $dp xs]
    lassign [::woodpecker::readLog $dir] - ss
    set session 0
    foreach x $xs { if {[dict get $x session] > $session} { set session [dict get $x session] } }
    foreach s $ss { if {[dict get $s session] > $session} { set session [dict get $s session] } }
    set marks [::woodpecker::readMarks $dir]
    set meta [dict get $dp meta]
    array unset run
    array unset ::woodpecker::ui::lastFig
    # The cycle's exercises in order (an inner circle, or exercises unlocked
    # first), and those already done in it.
    set doneSet [dict create]
    foreach x $xs { if {[dict get $x cycle] == [dict get $dp cycle]} { dict set doneSet [dict get $x ex] 1 } }
    array set run [list on 1 dir $dir exs $exs n [dict get $dp n] cycle [dict get $dp cycle] \
        order [dict get $dp order] doneSet $doneSet \
        next [dict get $dp next] session [expr {$session + 1}] quota [dict get $dp quota] \
        doneToday [dict get $dp doneToday] deadline [dict get $dp deadline] \
        daysLeft [dict get $dp daysLeft] status [dict get $dp status] \
        doneCycle [dict get $dp done] \
        table [::woodpecker::marksAt $marks [::woodpecker::marksLatest $marks]] \
        t0 [clock milliseconds] start $now paused 0 pausedMs 0 pauseT 0 lastInput [clock milliseconds] \
        autoPause [expr {$::woodpecker::ui::autoPause ? 1 : 0}] hold 0 \
        noIdlePause [expr {$::woodpecker::ui::noIdlePause ? 1 : 0}] \
        wait "" ex 0 state {} exT0 0 exPaused 0 pending "" results {} streak 0 points 0.0 max 0.0 \
        prevBase [sc_base current] xs $xs engines {} played 0 fen "" solution {} why "" \
        name [dict get $meta name]]
    # The session plays in a database of its own, in memory: the game open in
    # any base is left exactly as it is. (sc_game push/pop keeps one slot per
    # base, which other windows also use, so it cannot hold a game for a
    # whole session.)
    if {[catch { sc_base create MEMORY "Woodpecker" } mem]} {
        array set run {on 0}
        tk_messageBox -icon error -parent $w -message [T WoodpeckerNoSlot $mem]
        if {$focus(active)} { leaveFocus }
        return
    }
    set run(memBase) $mem
    ::file::SwitchToBase $mem
    # Without the focus layout an engine window that follows the board would
    # show the solution.
    if {!$focused} { set run(engines) [pauseEngines] }
    if {!$keysBound} {
        bind MainBoardKeys <Return> {+::woodpecker::ui::keyContinue}
        bind MainBoardKeys <space> {+::woodpecker::ui::keyContinue}
        set keysBound 1
    }
    ::setPlayMode ::woodpecker::ui::callback
    showPage sess
    $w.sess.b.pause configure -text [tr WoodpeckerPause]
    pack $w.sess.b.pause -side left
    # Only what the panel does not show already: not the end of the last cycle
    # (a first line there when a new cycle starts), the cycle and today's target.
    set notes [lrange [dict get $dp lines] [expr {[dict get $dp rest] ne "" ? 3 : 2}] end]
    set unrated 0
    dict for {ex e} $exs { if {![dict exists $run(table) $ex]} { incr unrated } }
    if {$unrated} { lappend notes [T WoodpeckerUnratedShort $unrated] }
    set txt(notice) [join $notes "\n"]
    set txt(ltoday) [tr WoodpeckerToday]
    verdict ""
    statsLine
    tick
    nextExercise
}

proc ::woodpecker::ui::more {} {
    variable run
    if {$run(on) || ![info exists run(dir)]} { return }
    train $run(dir)
}

proc ::woodpecker::ui::elapsedMs {} {
    variable run
    set now [clock milliseconds]
    set idle [expr {$run(pausedMs) + ($run(paused) ? $now - $run(pauseT) : 0)}]
    return [expr {$now - $run(t0) - $idle}]
}

# The time spent on the exercise on the board, without the pauses.
proc ::woodpecker::ui::exerciseMs {} {
    variable run
    set now [clock milliseconds]
    set idle [expr {$run(exPaused) + ($run(paused) ? $now - $run(pauseT) : 0)}]
    return [expr {max(0, $now - $run(exT0) - $idle)}]
}

proc ::woodpecker::ui::clockText {ms} {
    set s [expr {$ms / 1000}]
    return [format "%d:%02d" [expr {$s / 60}] [expr {$s % 60}]]
}

proc ::woodpecker::ui::tick {} {
    variable run
    variable txt
    variable w
    if {!$run(on) || ![winfo exists $w]} { return }
    set txt(clock) [clockText [elapsedMs]]
    # Once the exercise is over its time stays at what the log got.
    if {$run(wait) in {ask move reply}} { set txt(exClock) [clockText [exerciseMs]] }
    if {!$run(noIdlePause) && $run(wait) eq "ask" && !$run(paused) \
            && [clock milliseconds] - $run(lastInput) > $::woodpecker::P(idleMs)} {
        pause 1
    }
    after 500 ::woodpecker::ui::tick
}

# The two bars: today's target and the cycle. Blue up to the target, orange for
# what goes beyond it, on a rounded track.
proc ::woodpecker::ui::drawBars {} {
    variable run
    variable w
    if {!$run(on) && ![info exists run(doneToday)]} { return }
    catch { bar $w.sess.bars.ctoday $run(doneToday) $run(quota) }
    catch { bar $w.sess.bars.ccycle $run(doneCycle) $run(n) }
}

proc ::woodpecker::ui::bar {c done target} {
    if {![winfo exists $c]} { return }
    $c delete all
    set cw [winfo width $c]
    set ch [winfo height $c]
    if {$cw < 4} { return }
    # Blue while filling; green and full once the target is reached. What goes
    # beyond it is written next to the bar (+N), not drawn.
    roundRect $c 0 0 $cw $ch [expr {$ch / 2.0}] -fill [color track] -outline ""
    set x [expr {$target > 0 ? $cw * min($done, $target) / double($target) : $cw}]
    if {$x > 0} {
        roundRect $c 0 0 $x $ch [expr {$ch / 2.0}] -fill [color [expr {$done >= $target ? "good" : "accent"}]] -outline ""
    }
}

# The session's exercises as tiles, wrapping onto more rows when they do not
# fit: the colour of each result, in the order they were played.
proc ::woodpecker::ui::drawStrip {} {
    variable run
    variable w
    if {![info exists run(results)]} { return }
    foreach c [list $w.sess.strip $w.sum.strip] {
        if {![winfo exists $c]} { continue }
        $c delete all
        set cw [winfo width $c]
        if {$cw < 20} { continue }
        set size 14
        set gap 4
        set perRow [expr {max(1, ($cw + $gap) / ($size + $gap))}]
        set i 0
        foreach r $run(results) {
            set x [expr {($i % $perRow) * ($size + $gap)}]
            set y [expr {($i / $perRow) * ($size + $gap) + 2}]
            set col [dict get {clean good failed bad} [dict get $r result]]
            roundRect $c $x $y [expr {$x + $size}] [expr {$y + $size}] 3 -fill [color $col] -outline ""
            incr i
        }
        set rows [expr {$i ? ($i - 1) / $perRow + 1 : 1}]
        set want [expr {$rows * ($size + $gap) + 2}]
        if {[$c cget -height] != $want} { $c configure -height $want }
    }
}

proc ::woodpecker::ui::statsLine {} {
    variable run
    variable txt
    variable lastFig
    variable w
    set txt(ntoday) "$run(doneToday) / $run(quota)[expr {$run(doneToday) > $run(quota) ? "  (+[expr {$run(doneToday) - $run(quota)}])" : ""}]"
    set txt(lcycle) [T WoodpeckerCycleShort $run(cycle)]
    set txt(ncycle) "$run(doneCycle) / $run(n)"
    set done [llength $run(results)]
    set txt(paceNow) "\u2013"
    set txt(paceSub) [tr WoodpeckerPacePer]
    set txt(streak.now) $run(streak)
    set txt(points.now) "\u2013"
    set txt(points.unit) ""
    set txt(points.sub) [tr WoodpeckerPointsSub]
    if {$done} {
        set txt(paceNow) [format "%.0f s" [expr {[sumMs] / 1000.0 / $done}]]
        set txt(points.now) [num $run(points)]
        set txt(points.unit) " / [num $run(max)]"
        set txt(points.sub) [pct [expr {$run(max) > 0 ? 100.0 * $run(points) / $run(max) : 0.0}]]
    }
    # The first cycle has no target: no empty line for it.
    set target [targetPace]
    set l $w.sess.head.pace.target
    if {$target eq ""} {
        pack forget $l
    } else {
        set txt(paceTarget) [T WoodpeckerPaceTarget [format %.0f $target]]
        pack $l -side top -anchor w
    }
    set txt(streak.sub) [tr WoodpeckerStreakSub]
    # The deadline as the days left, with the date under it; amber in the last three.
    set txt(deadline.now) [expr {$run(status) eq "done" ? "\u2713" : $run(daysLeft)}]
    set txt(deadline.sub) [clock format [clock scan $run(deadline) -format %Y-%m-%d] -format "%d %b %Y"]
    set txt(deadline.unit) [expr {$run(status) eq "done" ? "" : " [tr WoodpeckerDaysLeft]"}]
    set c $w.sess.cards
    if {[winfo exists $c]} {
        $c.points.v.unit configure -font woodpeckerHead -foreground [color fg]
        $c.streak.v.now configure -foreground [color [expr {$run(streak) > 0 ? "accent" : "muted"}]]
        $c.deadline.v.now configure -foreground [color [expr {$run(status) ne "done" && $run(daysLeft) <= 3 ? "warn" : "fg"}]]
        foreach k {streak points} {
            if {[info exists lastFig($k)] && $lastFig($k) ne $txt($k.now)} { flash $c.$k.v.now }
            set lastFig($k) $txt($k.now)
        }
    }
    drawBars
    drawStrip
}

proc ::woodpecker::ui::sumMs {} {
    variable run
    set s 0
    foreach r $run(results) { incr s [dict get $r ms] }
    return $s
}

# Seconds per exercise to halve the previous cycle's solving time.
proc ::woodpecker::ui::targetPace {} {
    variable run
    if {$run(cycle) < 2} { return "" }
    set ms 0
    set n 0
    foreach x $run(xs) {
        if {[dict get $x cycle] == $run(cycle) - 1 && [string is integer -strict [dict get $x ms]]} {
            incr ms [dict get $x ms]
            incr n
        }
    }
    if {!$n} { return "" }
    return [expr {$ms / 2000.0 / $n}]
}

# The next exercise of the cycle, or the end of the cycle.
proc ::woodpecker::ui::nextExercise {{force 1}} {
    variable run
    variable txt
    variable w
    if {!$run(on)} { return }
    # A new exercise always starts running: Enter may have gone on, or the
    # automatic advance may have fired, while the session was paused.
    if {$run(paused)} { pause }
    if {![string is integer -strict $run(next)] || $run(next) < 1} {
        finish cycle
        return
    }
    # An engine opened on the last exercise would show this one's solution: it
    # starts again when this exercise is over. Its tab, running or stopped by
    # hand, covers the panel.
    lappend run(engines) {*}[pauseEngines]
    lassign [::win::isDocked $w] nb tab
    if {$nb ne ""} { $nb select $tab }
    set ex $run(next)
    set pos [expr {$run(doneCycle) + 1}]
    set e [dict get $run(exs) $ex]
    set run(ex) $ex
    set run(state) [::woodpecker::exStart [dict get $e nmoves]]
    set run(solution) [dict get $e solution]
    set run(fen) [dict get $e fen]
    set run(played) 0
    sc_game new
    # sc_game new clears the tags, but the names bar reads ::gamePlayers, which
    # only updateMainGame fills in. The switch to the session's MEMORY base did
    # not do it: sc_base create made the base current, so ::file::SwitchToBase
    # returned early without ::notify::GameChanged. PosChanged does not call it
    # either, so the previous game's player names (and clocks) would stay on the
    # board for the whole session. A fresh game's tags are empty: blank them.
    updateMainGame
    sc_game startBoard $run(fen)
    set side [::woodpecker::fenSide $run(fen)]
    ::board::flipAuto .main.board [expr {$side eq "b"}]
    ::notify::PosChanged -pgn
    clearArrows
    set last [dict get $e lastMove]
    if {$last ne ""} { after [expr {$::animateDelay + 40}] [list ::woodpecker::ui::arrow $last "#9a9a9a" woodpeckerLast] }
    set run(exT0) [clock milliseconds]
    set run(lastInput) $run(exT0)
    set run(exPaused) 0
    set txt(exClock) [clockText 0]
    set run(wait) ask
    set rating [dict get $e rating]
    # The how-many-th of the cycle (done + 1): when the order changed
    # mid-cycle, the place in the order could skip exercises already done.
    set txt(title) [T WoodpeckerExercise $pos $run(n)]
    set txt(sub) "[tr [expr {$side eq "w" ? "WoodpeckerWhiteToMove" : "WoodpeckerBlackToMove"}]][expr {$rating ne "" ? "   \u00b7   $rating" : ""}]"
    set c $w.sess.sub.side
    if {[winfo exists $c]} {
        $c delete all
        $c create rectangle 1 1 11 11 -fill [expr {$side eq "w" ? "#ffffff" : "#1a1a1a"}] -outline [color muted]
    }
    cardAsk
    status ""
    focusBoard $force
}

proc ::woodpecker::ui::arrow {uci color tag} {
    if {[string length $uci] < 4 || ![winfo exists .main.board.bd]} { return }
    catch {
        ::board::mark::DrawArrowEx .main.board [::board::sq [string range $uci 0 1]] \
            [::board::sq [string range $uci 2 3]] $color 0.05 {3.6 4.8 2.0} $tag
    }
}

proc ::woodpecker::ui::clearArrows {} {
    if {[winfo exists .main.board.bd]} { catch { .main.board.bd delete woodpeckerLast } }
}

# A move is about to be played: is it the solution's? Once the exercise is over
# any move may be tried: it goes into the session's own game, which the next
# exercise replaces, never into the set's database.
proc ::woodpecker::ui::premove {uci} {
    variable run
    if {$run(on) && $run(wait) eq "solution"} { return 0 }
    if {!$run(on) || $run(wait) ne "ask"} { return 1 }
    if {[catch {sc_game SANtoUCI $uci}]} { return 1 }
    set run(lastInput) [clock milliseconds]
    if {$run(paused)} { pause }
    clearArrows
    set idx [dict get $run(state) idx]
    set ply [expr {2 * $idx}]
    set expected [lindex $run(solution) $ply]
    set last [expr {$ply == [llength $run(solution)] - 1}]
    set correct [::woodpecker::sameMove $uci $expected]
    if {!$correct && $last && [::woodpecker::isMateMove [sc_pos fen] $uci]} { set correct 1 }
    lassign [::woodpecker::exAnswer $run(state) $correct] state what
    set run(state) $state
    if {$correct} {
        set run(pending) $what
        set run(wait) move
        return 0
    }
    verdict ko
    catch { ::utils::sound::PlaySound sound_alert }
    set run(wait) done
    after idle [list ::woodpecker::ui::exerciseDone failed]
    return 1
}

# The trainee's right move is on the board: the reply, or the end.
proc ::woodpecker::ui::postmove {} {
    variable run
    if {$run(on) && $run(wait) eq "solution"} { markCur }
    if {!$run(on) || $run(wait) ne "move"} { return }
    incr run(played)
    verdict ok
    if {$run(pending) eq "solved"} {
        set run(wait) done
        after $::animateDelay [list ::woodpecker::ui::exerciseDone [dict get $run(state) result]]
        return
    }
    set run(wait) reply
    set idx [dict get $run(state) idx]
    set reply [lindex $run(solution) [expr {2 * $idx - 1}]]
    # The reply is played at once. Until it is on the board the opponent is to
    # move, so a piece grabbed in that time did not lift and the next move was
    # lost. A move made by clicks is animated: the reply cuts that animation
    # short (the piece lands at once) and only the reply slides; waiting for it
    # would block the board for animateDelay again.
    after 0 [list ::woodpecker::ui::reply $reply]
}

# Is a move still animating on the main board? (the flag ::board::update
# and ::board::waitForAnimation use)
proc ::woodpecker::ui::animating {} {
    return [expr {[info exists ::board::_animate(.main.board,moving)] && $::board::_animate(.main.board,moving)}]
}

proc ::woodpecker::ui::reply {uci} {
    variable run
    if {!$run(on) || $run(wait) ne "reply"} { return }
    if {[catch { sc_move addSan $uci }]} { catch { sc_move addSan [string range $uci 0 3] } }
    incr run(played)
    ::notify::PosChanged -pgn -animate
    set run(lastInput) [clock milliseconds]
    set run(wait) ask
    cardAsk
}

################################################################################
# The card

proc ::woodpecker::ui::cardText {} { return $::woodpecker::ui::w.sess.card.t }

proc ::woodpecker::ui::cardBegin {stripe} {
    set t [cardText]
    if {![winfo exists $t]} { return "" }
    $t configure -state normal
    $t delete 1.0 end
    [winfo parent $t].stripe configure -background [color $stripe]
    return $t
}

proc ::woodpecker::ui::cardEnd {t} {
    $t configure -state disabled
}

# While the exercise is on: whose move it is, the moves played so far, and the
# solution kept out of sight.
proc ::woodpecker::ui::cardAsk {} {
    variable run
    set t [cardBegin track]
    if {$t eq ""} { return }
    $t insert end "[tr WoodpeckerYourMove]\n" head
    if {$run(played)} {
        set line ""
        catch { set line [::woodpecker::lineText $run(fen) [lrange $run(solution) 0 [expr {$run(played) - 1}]] {}] }
        $t insert end "$line  " move
    }
    $t insert end [tr WoodpeckerHidden] dim
    cardEnd $t
}

# The exercise is over: the result, the points, and the whole line with its
# marks. On a failure the moves can be clicked to show their position.
proc ::woodpecker::ui::cardResult {result points max marks quotaDone} {
    variable run
    set stripe [dict get {clean good failed bad} $result]
    set t [cardBegin $stripe]
    if {$t eq ""} { return }
    set head [dict get {clean WoodpeckerSolved failed WoodpeckerFailed} $result]
    $t insert end "[tr $head]   " [list head $stripe]
    $t insert end [T WoodpeckerPoints [num $points] [num $max]] pts
    $t insert end "\n"
    set pos [::chessboard::fromFen $run(fen)]
    set i 0
    set first 1
    foreach uci $run(solution) {
        set san ""
        catch { set san [::woodpecker::uciToSan $pos $uci] }
        set mark ""
        if {$i % 2 == 0} { set mark [lindex $marks [expr {$i / 2}]] }
        if {$mark eq "-"} { set mark "" }
        set num [dict get $pos full]
        if {[dict get $pos side] eq "w"} {
            $t insert end "$num. " dim
        } elseif {$first} {
            $t insert end "$num... " dim
        }
        set first 0
        set tag "ply[expr {$i + 1}]"
        $t insert end $san [list move link $tag]
        if {$mark ne ""} { $t insert end $mark [list [expr {$mark eq "!!" ? "bang2" : "bang"}] $tag] }
        $t insert end " "
        $t tag bind $tag <ButtonRelease-1> [list ::woodpecker::ui::gotoPly [expr {$i + 1}]]
        $t tag bind $tag <Enter> [list $t configure -cursor hand2]
        $t tag bind $tag <Leave> [list $t configure -cursor arrow]
        catch { set pos [::chessboard::makeMove $pos $uci] }
        incr i
    }
    if {![llength $marks]} { $t insert end "\n[tr WoodpeckerNoMarks]" dim }
    if {$quotaDone} { $t insert end "\n[tr WoodpeckerQuotaDone]" good }
    cardEnd $t
}

proc ::woodpecker::ui::gotoPly {ply} {
    variable run
    if {!$run(on) || $run(wait) ne "solution"} { return }
    catch { sc_move ply $ply }
    ::notify::PosChanged -pgn
    markCur
}

# Highlight on the card the move the board is at, whoever moved it (click or arrows).
proc ::woodpecker::ui::markCur {} {
    variable run
    if {!$run(on) || $run(wait) ne "solution"} { return }
    set t [cardText]
    if {$t eq "" || ![winfo exists $t]} { return }
    $t tag remove cur 1.0 end
    # A move the trainee tried is not on the card.
    if {[sc_var level]} { return }
    foreach {a b} [$t tag ranges ply[sc_pos location]] { $t tag add cur $a $b }
}

################################################################################
# End of an exercise

# One exercise is over: score it, write it down, then the next one.
proc ::woodpecker::ui::exerciseDone {result} {
    variable run
    variable txt
    if {!$run(on)} { return }
    set ex $run(ex)
    set pos [expr {$run(doneCycle) + 1}]
    set ms [exerciseMs]
    set txt(exClock) [clockText $ms]
    set found [::woodpecker::foundString $run(state)]
    set e [dict get $run(exs) $ex]
    set marks {}
    if {[dict exists $run(table) $ex]} { set marks [dict get $run(table) $ex marks] }
    set s [::woodpecker::score $marks [split $found ""] $result [::woodpecker::weight [dict get $e rating]]]
    ::woodpecker::logExercise $run(dir) [clock seconds] $run(cycle) $run(session) $ex $result $found $ms
    lappend run(xs) [dict create ts [clock seconds] cycle $run(cycle) session $run(session) ex $ex \
        result $result found $found ms $ms]
    lappend run(results) [dict create ex $ex pos $pos result $result ms $ms points [dict get $s points] max [dict get $s max]]
    set run(points) [expr {$run(points) + [dict get $s points]}]
    set run(max) [expr {$run(max) + [dict get $s max]}]
    set run(streak) [expr {$result eq "clean" ? $run(streak) + 1 : 0}]
    incr run(doneToday)
    if {![dict exists $run(doneSet) $ex] && $ex in $run(order)} { incr run(doneCycle) }
    dict set run(doneSet) $ex 1
    set run(next) [nextInOrder $ex]
    statsLine
    cardResult $result [dict get $s points] [dict get $s max] $marks \
        [expr {$run(doneToday) == $run(quota) && $run(quota) > 0}]
    if {$result eq "failed"} {
        showSolution
        if {$run(autoPause)} { pauseForResult }
        return
    }
    if {$run(autoPause)} {
        # A solved exercise gets the same step-through as a failed one, and the
        # clock stops until Continue.
        set run(wait) solution
        completeSolution
        markCur
        pauseForResult
        enginesBack
        return
    }
    set run(wait) next
    after 1100 ::woodpecker::ui::advance
}

# The exercise after `ex` in the cycle's order that is not done yet (the
# first one left when the end is reached); 0 when the cycle is complete.
proc ::woodpecker::ui::nextInOrder {ex} {
    variable run
    set i [lsearch -exact $run(order) $ex]
    foreach e [concat [lrange $run(order) [expr {$i + 1}] end] [lrange $run(order) 0 $i]] {
        if {![dict exists $run(doneSet) $e]} { return $e }
    }
    return 0
}

proc ::woodpecker::ui::advance {} {
    variable run
    if {!$run(on) || $run(wait) ne "next"} { return }
    nextExercise 0
}

# After a failure the rest of the solution goes on the board, with its marks,
# and can be stepped through (arrows, or a click on the card); Enter goes on.
proc ::woodpecker::ui::showSolution {} {
    variable run
    set idx [dict get $run(state) idx]
    set marks {}
    if {[dict exists $run(table) $run(ex)]} { set marks [dict get $run(table) $run(ex) marks] }
    set i 0
    foreach uci [lrange $run(solution) [expr {2 * $idx}] end] {
        if {[catch { sc_move addSan $uci }]} { break }
        if {$i % 2 == 0} {
            set m [lindex $marks [expr {$idx + $i / 2}]]
            if {$m ne "" && $m ne "-"} { catch { sc_pos addNag $m } }
        }
        incr i
    }
    sc_move ply [expr {2 * $idx}]
    ::notify::PosChanged -pgn
    set run(wait) solution
    markCur
    status [tr WoodpeckerSolutionShown] 1
    enginesBack
}

# A solved exercise ends on the trainee's last move. If the solution has a
# trailing opponent reply (an even number of plies), add it so the review can
# step to the whole line, then put the board back on the move the trainee made.
proc ::woodpecker::ui::completeSolution {} {
    variable run
    set i $run(played)
    if {$i >= [llength $run(solution)]} { return }
    set at [sc_pos location]
    foreach uci [lrange $run(solution) $i end] {
        if {[catch { sc_move addSan $uci }]} { break }
        incr run(played)
    }
    catch { sc_move ply $at }
    ::notify::PosChanged -pgn
}

# Stop the clock at the end of an exercise and keep Continue in reach. The time
# spent reading the solution is added to pausedMs when Continue (or Resume)
# starts the clock again, so it counts neither in the session nor in the next
# exercise.
proc ::woodpecker::ui::pauseForResult {} {
    variable run
    variable w
    if {!$run(on)} { return }
    if {!$run(paused)} {
        set run(paused) 1
        set run(pauseT) [clock milliseconds]
    }
    # The automatic pause is left with Continue (Enter) only: Resume would
    # restart the clock on the same result, which is not what this pause is for.
    set run(hold) 1
    pack forget $w.sess.b.pause
    status [tr WoodpeckerPausedAfter] 1
}

proc ::woodpecker::ui::keyContinue {} {
    variable run
    if {!$run(on)} { return }
    if {$run(wait) eq "solution"} {
        status ""
        nextExercise
    } elseif {$run(wait) eq "next"} {
        after cancel ::woodpecker::ui::advance
        nextExercise
    }
}

proc ::woodpecker::ui::pause {{auto 0}} {
    variable run
    variable w
    if {!$run(on)} { return }
    set now [clock milliseconds]
    if {$run(paused)} {
        set gap [expr {$now - $run(pauseT)}]
        incr run(pausedMs) $gap
        incr run(exPaused) $gap
        set run(paused) 0
        set run(lastInput) $now
        $w.sess.b.pause configure -text [tr WoodpeckerPause]
        # Giving back the automatic pause's space: the Pause button comes back
        # on the result it was holding.
        if {$run(hold)} {
            set run(hold) 0
            pack $w.sess.b.pause -side left
        }
        # The pause line took the place of the exercise's, and hid the Continue
        # button with it: a failed exercise still showing its solution needs
        # both back, or only the Enter key would go on.
        if {$run(wait) eq "solution"} {
            status [tr WoodpeckerSolutionShown] 1
        } else {
            status ""
            focusBoard
        }
    } else {
        set run(paused) 1
        set run(hold) 0
        # An automatic pause gives back the time spent away from the board.
        set run(pauseT) [expr {$auto ? $run(lastInput) : $now}]
        $w.sess.b.pause configure -text [tr WoodpeckerResume]
        status [tr [expr {$auto ? "WoodpeckerAutoPaused" : "WoodpeckerPaused"}]]
    }
}

proc ::woodpecker::ui::status {text {cont 0}} {
    variable txt
    variable w
    set txt(status) $text
    if {![winfo exists $w.sess.line.cont]} { return }
    if {$cont} {
        pack $w.sess.line.cont -side right
        focusBoard
    } else {
        pack forget $w.sess.line.cont
    }
}

# The tile next to the clock: a tick or a cross for half a second.
proc ::woodpecker::ui::verdict {kind} {
    variable w
    variable txt
    after cancel {::woodpecker::ui::verdict ""}
    if {![winfo exists $w.sess.head.verdict]} { return }
    lassign [dict get [list ok [list "\u2713" good] ko [list "\u2717" bad] "" {{} bg}] $kind] sym col
    set txt(verdict) $sym
    $w.sess.head.verdict configure -background [color $col]
    if {$kind ne ""} { after 500 {::woodpecker::ui::verdict ""} }
}

################################################################################
# End of the session

# The session ends: the record sheet row, the board back as it was, and the
# summary - still in the focus layout, until the trainee leaves.
proc ::woodpecker::ui::finish {{why ""}} {
    variable run
    if {!$run(on)} { return }
    set dur [elapsedMs]
    set done [llength $run(results)]
    if {$done} {
        ::woodpecker::logSession $run(dir) [clock seconds] $run(cycle) $run(session) $run(start) $dur
    }
    set run(why) $why
    set run(dur) $dur
    stop
    if {[winfo exists .woodpeckerWin.sum]} {
        summary
        showPage sum
    }
}

proc ::woodpecker::ui::summary {} {
    variable run
    variable txt
    variable w
    set done [llength $run(results)]
    set txt(sumTitle) [tr WoodpeckerSessionOver]
    set txt(sumBadge) [expr {$run(why) eq "cycle" ? [T WoodpeckerCycleComplete $run(cycle)] : ""}]
    set c [dict create clean 0 failed 0]
    set failed {}
    foreach r $run(results) {
        dict incr c [dict get $r result]
        if {[dict get $r result] eq "failed"} { lappend failed [dict get $r pos] }
    }
    set txt(sumDate) [clock format $run(start) -format {%Y-%m-%d %H:%M}]
    set txt(sumPoints.now) [num $run(points)]
    set txt(sumPoints.unit) " / [num $run(max)]"
    set txt(sumPoints.sub) [pct [expr {$run(max) > 0 ? 100.0 * $run(points) / $run(max) : 0.0}]]
    set txt(sumEx.now) $done
    set txt(sumEx.unit) ""
    set txt(sumEx.c0) [dict get $c clean]
    set txt(sumEx.c1) [dict get $c failed]
    set txt(sumTime.now) [::woodpecker::fmtDuration $run(dur)]
    set txt(sumTime.unit) ""
    set txt(sumTime.sub) [expr {$done ? "[format %.0f [expr {[sumMs] / 1000.0 / $done}]] s [tr WoodpeckerPacePer]" : ""}]
    set reached [expr {$run(doneToday) >= $run(quota)}]
    set txt(sumToday.now) "$run(doneToday) /"
    set txt(sumToday.unit) " $run(quota)[expr {$reached ? "  \u2713" : ""}]"
    set txt(sumToday.sub) ""
    # "done /" in the text colour; the target green when reached, amber when not.
    $w.sum.cards.sumToday.v.now configure -foreground [color fg]
    $w.sum.cards.sumToday.v.unit configure -foreground [color [expr {$reached ? "good" : "warn"}]]
    set txt(sumCycle.now) $run(doneCycle)
    set txt(sumCycle.unit) " / $run(n)"
    set txt(sumCycle.sub) "[expr {$run(status) eq "done" ? "" : "$run(daysLeft) [tr WoodpeckerDaysLeft] \u00b7 "}][T WoodpeckerDeadline $run(deadline)]"
    set notes {}
    if {$run(cycle) > 1 && $done} {
        set cmp [::woodpecker::compareCycles $run(xs) $run(cycle) [lmap x $run(results) { dict get $x ex }]]
        if {[dict get $cmp compared]} {
            lappend notes [T WoodpeckerSumCompare [dict get $cmp faster] [dict get $cmp slower] \
                [dict get $cmp fixed] [dict get $cmp newErrors]]
        }
    }
    if {[llength $failed]} { lappend notes [T WoodpeckerSumReview [join $failed {, }]] }
    set txt(sumNotes) [join $notes "\n\n"]
    after idle ::woodpecker::ui::drawStrip
    # More exercises only while the cycle has some left.
    if {$run(why) eq "cycle"} {
        pack forget $w.sum.b.more
    } elseif {![winfo ismapped $w.sum.b.more]} {
        pack $w.sum.b.more -side left -padx {0 6} -before $w.sum.b.stats
    }
}

# Leave the session's board and put back the open game.
proc ::woodpecker::ui::stop {} {
    variable run
    if {!$run(on)} { return }
    set run(on) 0
    after cancel ::woodpecker::ui::tick
    after cancel ::woodpecker::ui::advance
    after cancel {::woodpecker::ui::verdict ""}
    clearArrows
    if {[info exists ::playMode] && $::playMode eq "::woodpecker::ui::callback"} { ::setPlayMode "" }
    catch { ::board::flipAuto .main.board }
    if {[catch {sc_base switch $run(prevBase)}]} { sc_base switch $::clipbase_db }
    set ::curr_db [sc_base current]
    if {[info exists run(memBase)]} { catch { sc_base close $run(memBase) } }
    catch { ::notify::GameChanged }
    catch { ::notify::DatabaseChanged }
    if {[llength $run(engines)]} { resumeEngines $run(engines) }
    catch { ::woodpecker::eval::flushPending }
}

# Stop the engine windows that follow the board; returns their ids. An
# electronic board is one of them to Scid, but it only plays the moves. The
# engine of a PGN viewer follows the viewer's game, not the board.
proc ::woodpecker::ui::pauseEngines {} {
    set out {}
    if {![array exists ::enginewin::engState]} { return $out }
    foreach id [array names ::enginewin::engState] {
        if {[info exists ::enginewin::pgnviewer($id)] && $::enginewin::pgnviewer($id)} { continue }
        set following 0
        catch { set following [expr {[::enginewin::stateFollow $id] && ![::enginewin::isEboard $id]}] }
        if {$following && ![catch { ::enginewin::stop $id } stopped] && $stopped} { lappend out $id }
    }
    return $out
}

proc ::woodpecker::ui::resumeEngines {ids} {
    foreach id $ids {
        # Starting an engine whose window was closed would open it again.
        catch { if {[winfo exists [::enginewin::winPath $id]]} { ::enginewin::start $id } }
    }
}

proc ::woodpecker::ui::enginesBack {} {
    variable run
    resumeEngines $run(engines)
    set run(engines) {}
}

# What the application asks a game driver (see ::setPlayMode).
proc ::woodpecker::ui::callback {cmd args} {
    variable run
    switch -- $cmd {
        premove { return [premove [lindex $args 0]] }
        postmove {
            if {[catch {postmove} err]} { puts stderr "Woodpecker: $err" }
            return 0
        }
        info { return [list "[tr WoodpeckerTitle]:" $::tr(Stop) red ::woodpecker::ui::finish] }
        stop { finish; return 0 }
        moveBack - moveForward - moveStart - moveEnd - moveExitVar {
            # The solution of a failed exercise can be stepped through.
            set ok [expr {$run(on) && $run(wait) eq "solution"}]
            if {$ok} { after idle ::woodpecker::ui::markCur }
            return $ok
        }
    }
    return 0
}

################################################################################
# Statistics: the record sheet per session, the cycles, and their trend

proc ::woodpecker::ui::stats {} {
    variable run
    set dir [current]
    if {$dir eq "" && [info exists run(dir)]} { set dir $run(dir) }
    if {$dir eq ""} { return }
    if {![syncSet $dir]} { return }
    set d .woodpeckerStats
    catch { destroy $d }
    toplevel $d -background [color bg]
    fonts
    ::setTitle $d "[tr WoodpeckerStats]: [dict get [::woodpecker::readMeta $dir] name]"
    set exs [::woodpecker::readExercises $dir]
    lassign [::woodpecker::readLog $dir] xs ss
    set marks [::woodpecker::readMarks $dir]
    set ver [::woodpecker::marksLatest $marks]
    set table [::woodpecker::marksAt $marks $ver]
    set sessions [::woodpecker::sessionStats $xs $ss $exs $table]
    set cycles [::woodpecker::cycleStats $xs $exs $table]

    ttk::label $d.lc -text [tr WoodpeckerCyclesTitle] -font woodpeckerTitle -padding {10 8 10 2}
    canvas $d.chart -width 540 -height 170 -background [color field] -highlightthickness 0
    ttk::treeview $d.cyc -columns {cycle days time ex res pct} -show headings -height 4
    foreach {c tag w} {cycle WoodpeckerColCycle 50 days WoodpeckerColDays 190 time WoodpeckerColTime 90 \
            ex WoodpeckerColExercises 70 res WoodpeckerColResults 110 pct WoodpeckerColPct 60} {
        $d.cyc heading $c -text [tr $tag]
        $d.cyc column $c -width $w -anchor center
    }
    foreach c $cycles {
        $d.cyc insert {} end -values [list [dict get $c cycle] "[dict get $c start] \u2192 [dict get $c end]" \
            [::woodpecker::fmtDuration [dict get $c ms]] [dict get $c exercises] \
            "[dict get $c clean]/[dict get $c failed]" [pct [dict get $c pct]]]
    }
    ttk::label $d.ls -text [tr WoodpeckerSessionsTitle] -font woodpeckerTitle -padding {10 8 10 2}
    ttk::treeview $d.ses -columns {date dur ex pts pct} -show headings -height 10 -yscrollcommand [list $d.sb set]
    ttk::scrollbar $d.sb -command [list $d.ses yview]
    foreach {c tag w} {date WoodpeckerColDate 110 dur WoodpeckerColDuration 90 ex WoodpeckerColExercises 90 \
            pts WoodpeckerColPoints 110 pct WoodpeckerColPct 70} {
        $d.ses heading $c -text [tr $tag]
        $d.ses column $c -width $w -anchor center
    }
    foreach s [lreverse $sessions] {
        $d.ses insert {} end -values [list [dict get $s date] [::woodpecker::fmtDuration [dict get $s dur]] \
            [dict get $s exercises] "[num [dict get $s points]] / [num [dict get $s max]]" [pct [dict get $s pct]]]
    }
    ttk::label $d.note -text [T WoodpeckerStatsNote $ver] -wraplength 540 -justify left -padding 10 \
        -foreground [color muted]
    ttk::button $d.close -text $::tr(Close) -command [list destroy $d]
    grid $d.lc - -sticky w
    grid $d.chart - -padx 10
    grid $d.cyc - -sticky ew -padx 10
    grid $d.ls - -sticky w
    grid $d.ses $d.sb -sticky nsew -padx {10 0}
    grid $d.note - -sticky w
    grid $d.close - -pady {0 10}
    grid columnconfigure $d 0 -weight 1
    grid rowconfigure $d 4 -weight 1
    bind $d <Escape> [list destroy $d]
    after idle [list ::woodpecker::ui::chart $d.chart $cycles]
}

# Bars: each cycle's solving time, with the target (the previous cycle halved)
# as a dashed line; the percentage of points above each bar.
proc ::woodpecker::ui::chart {c cycles} {
    if {![winfo exists $c]} { return }
    $c delete all
    set W [winfo reqwidth $c]
    set H [winfo reqheight $c]
    if {![llength $cycles]} {
        $c create text [expr {$W / 2}] [expr {$H / 2}] -text [tr WoodpeckerNoData] -fill [color muted]
        return
    }
    set maxMs 1
    foreach cy $cycles { set maxMs [expr {max($maxMs, [dict get $cy ms])}] }
    set n [llength $cycles]
    set slot [expr {($W - 40.0) / max($n, 6)}]
    set base [expr {$H - 22}]
    set top 24
    set prev ""
    set i 0
    foreach cy $cycles {
        set x0 [expr {30 + $i * $slot + $slot * 0.2}]
        set x1 [expr {30 + ($i + 1) * $slot - $slot * 0.2}]
        set h [expr {max(2, ($base - $top) * [dict get $cy ms] / double($maxMs))}]
        roundRect $c $x0 [expr {$base - $h}] $x1 $base 4 -fill [color accent] -outline ""
        $c create text [expr {($x0 + $x1) / 2}] [expr {$base + 10}] -text [dict get $cy cycle] \
            -font woodpeckerSmall -fill [color fg]
        $c create text [expr {($x0 + $x1) / 2}] [expr {$base - $h - 8}] \
            -text "[::woodpecker::fmtDuration [dict get $cy ms]] \u00b7 [pct [dict get $cy pct]]" \
            -font woodpeckerSmall -fill [color fg]
        if {$prev ne ""} {
            set ht [expr {($base - $top) * $prev / 2.0 / $maxMs}]
            $c create line [expr {$x0 - 4}] [expr {$base - $ht}] [expr {$x1 + 4}] [expr {$base - $ht}] \
                -fill [color extra] -width 2 -dash {4 2}
        }
        set prev [dict get $cy ms]
        incr i
    }
    $c create line 28 $base [expr {$W - 8}] $base -fill [color muted]
    $c create text [expr {$W - 10}] 8 -anchor ne -text [tr WoodpeckerChartLegend] \
        -font woodpeckerSmall -fill [color muted]
}
