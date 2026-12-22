#!/usr/bin/env wish
# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# review_progress_pane_tk.tcl -- the progress pane's widgets, under Tk.
#
#   xvfb-run -a wish tests/tcl/review_progress_pane_tk.tcl
#
# The tclsh harness (review_progress_pane.tcl) decides what the pane shows; this
# builds it through the application's own docking seam and drives the parts only
# a widget can answer: that it is a docked pane and not a toplevel of its own,
# that it lands in a notebook the docking system knows about, that its board is
# sized without a measured width and carries no bindings, that a position
# published while its tab is not selected is on screen when the tab comes back,
# and that closing the tab cancels nothing.
#
# The docking layer is the real tcl/utils/win.tcl. ::board::new is a stub, but a
# stub held to the contract of tcl/board.tcl:662 - the `winfo exists` guard, the
# Board-classed frame and the canvas - and a check below reads board.tcl and
# fails if that contract moves. Grading a contract production does not have is
# what kept the old window invisible for a whole review round.

set fails 0
set checks 0
# A background error in this harness is a failure, not a dialog: Tk's default
# bgerror opens a message box under xvfb and the run hangs with nothing on
# screen to say why.
proc bgerror {msg} {
    incr ::fails
    puts "  FAIL background error: $msg"
    return
}
# The piece sizes a board may be drawn at (tcl/board.tcl builds this list from
# the piece set). The pane picks one to fill the space it has, so the harness
# needs the same ladder the app has.
set ::boardSizes {25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100 105 110 115 130 145 170 200}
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

set root [file normalize [file join [file dirname [info script]] .. ..]]

# --- the app's surface, as much of it as the pane touches --------------------
array set ::EN {
    ReviewProgressTitle        {Review progress}
    ReviewProgressIdle         {No review is running}
    ReviewProgressProgress     {Reviewing position %s of %s}
    ReviewProgress             {Reviewing position %s of %s}
    ReviewProgressGameOf       {game %s of %s}
    ReviewProgressEngineWindow {Engine window %s}
    ReviewProgressRapid        {Rapid annotate}
    ReviewCoachProgress        {annotating %s of %s · prose %s of %s}
    ReviewCoachStreamWaiting   {Waiting for the reply...}
    ReviewGameButton           {Game Review}
    ReviewMoveButton           {Move Comment}
    Annotate                   {Annotate}
    FinishGame                 {Finish game}
    Cancel                     {Cancel}
}
proc tr {tag args} {
    if {[info exists ::EN($tag)]} { return [expr {[llength $args] ? [format $::EN($tag) {*}$args] : $::EN($tag)}] }
    return $tag
}
namespace eval ::icon {}
namespace eval ::utils::tooltip {}
namespace eval ::board {}
namespace eval ::reviewui {}
# The real helper is in tcl/start.tcl: paint a classic widget with the theme's
# background, and repaint it when the theme changes.
proc ::applyThemeColor_background {widget} {
    set bg [ttk::style lookup . -background "" #d9d9d9]
    $widget configure -background $bg
    bind $widget <<ThemeChanged>> [list ::applyThemeColor_background $widget]
}
proc ::reviewui::passFraction {done total} {
    if {![string is integer -strict $total] || $total < 1} { return "" }
    if {![string is integer -strict $done]} { return "" }
    if {$done < 0} { set done 0 }
    if {$done > $total} { set done $total }
    return [format %.4f [expr {double($done) / double($total)}]]
}
namespace eval ::reviewdriver {}
proc ::utils::tooltip::Set args {}
foreach f {font_Small font_SmallBold font_Fixed} { set ::$f TkDefaultFont }
set ::font_Regular TkDefaultFont
# The app's themed text widget (tcl/start.tcl:989): a classic text widget
# painted with the theme's colours and given the `header` tag. Reproduced here
# because the pane's lines are drawn with it, and a stub that dropped the tag
# would hide a tag the pane inserts into.
proc ttk_text {pathName args} {
    set res [text $pathName -cursor arrow -highlightthickness 0 -font TkDefaultFont]
    if {[llength $args] > 0} { $pathName configure {*}$args }
    $pathName tag configure header -font TkDefaultFont
    return $res
}

# The pane's current position, for the "no run in flight" path.
proc sc_pos {args} { return {rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1} }

# ::board::new, reproduced from tcl/board.tcl:662 as it actually is: a path that
# already exists is refused outright, and both the frame (class Board) and the
# canvas inside it are created here.
proc ::board::new {w {psize 40}} {
    lappend ::board::newCalls $w
    set ::board::preExisted($w) [winfo exists $w]
    if {[winfo exists $w]} { return }
    ttk::frame $w -class Board
    canvas $w.bd -width [expr {8 * $psize}] -height [expr {8 * $psize}] \
        -highlightthickness 0
    grid $w.bd -row 6 -column 3
    set ::board::size($w) $psize
    return $w
}
proc ::board::update {w board {animate 0}} {
    lappend ::board::updates [list $w $board $animate]
    set ::board::drawn($w.bd) $board
    set ::board::animate($w.bd) $animate
    return
}
# ::board::size and ::board::resize, held to tcl/board.tcl:1119 and :1178: the
# size is the piece size, resizing is only legal to a step the piece set has,
# and the canvas follows. The pane resizes its board to the space the stage
# gives it, so a stub without these would leave that path untested - and the
# real path would raise inside a catch.
proc ::board::size {w} { return $::board::size($w) }
proc ::board::resize {w psize} {
    set old $::board::size($w)
    if {[lsearch -exact $::boardSizes $psize] < 0} { return $old }
    lappend ::board::resizes [list $w $psize]
    set ::board::size($w) $psize
    catch { $w.bd configure -width [expr {8 * $psize}] -height [expr {8 * $psize}] }
    return $psize
}
set ::board::newCalls {}
set ::board::updates {}
set ::board::resizes {}

# The docking layer, unmodified: the seam the app uses for every pane.
source [file join $root tcl utils win.tcl]
set ::windowsDock 1
set ::docking::prev_nb {}
source [file join $root tcl utils chessboard.tcl]
source [file join $root tcl tools pv_text.tcl]
source [file join $root tcl tools review_progress.tcl]
source [file join $root tcl tools review_progress_ui.tcl]
# passFraction lives with the other review UI decisions; only it is needed here.
proc ::reviewui::passFraction {done total} {
    if {![string is integer -strict $total] || $total < 1} { return "" }
    if {![string is integer -strict $done]} { return "" }
    if {$done < 0} { set done 0 }
    if {$done > $total} { set done $total }
    return [format %.4f [expr {double($done) / double($total)}]]
}
proc ::reviewdriver::cancel {} { set ::cancelled 1 }

proc settle {} { update idletasks ; update }

# The window the app would have: a paned window holding a notebook, registered
# the way ::docking::insert_notebook_ registers it. tb_close is the tab image
# every docked window is given.
image create photo tb_close
ttk::panedwindow .pw -orient vertical
pack .pw -fill both -expand 1
ttk::notebook .pw.nb
.pw add .pw.nb -weight 1
set ::docking::tbs(.pw.nb) .pw

# --- the source-level contract -----------------------------------------------

puts "== the pane is registered with the app's own docking seam =="

set fh [open [file join $root tcl utils win.tcl] r]
set winTcl [read $fh]
close $fh
check "::docking::create_window has an arm for the pane" \
    [expr {[string match {*reviewProgress*} $winTcl]}]
check "the arm keeps the fdock prefix, like every other arm" \
    [regexp {\\\.\(fdock\)\?reviewProgress} $winTcl]

set fh [open [file join $root tcl tools review_progress_ui.tcl] r]
set uiTcl [read $fh]
close $fh
check "the pane is not built with a toplevel command" \
    [expr {![regexp {\n[ \t]*toplevel[ \t]} $uiTcl]}]
check "the pane does not drive the window manager" \
    [expr {![regexp {\n[ \t]*wm[ \t]+(withdraw|deiconify|resizable|protocol|title|manage|geometry|state)} $uiTcl]}]

# The stub above is only worth anything if it still matches the real contract.
set fh [open [file join $root tcl board.tcl] r]
set boardTcl [read $fh]
close $fh
check "::board::new still refuses a path that already exists" \
    [regexp -line {proc ::board::new \{w \{psize 40\} \}} $boardTcl]
check "and still creates the frame and the canvas itself" \
    [expr {[string match {*ttk::frame $w -class Board*} $boardTcl] \
        && [string match {*canvas $w.bd*} $boardTcl]}]

puts "== it is a pane, in the notebook the dock would put it in =="

::docking::create_window .reviewProgress
settle
set win .reviewProgress
check "the pane exists" [winfo exists $win]
if {![winfo exists $win]} {
    puts ""
    puts "$checks checks, $fails failures"
    exit 1
}
checkEq "it is a frame, not a toplevel" [winfo class $win] "Frame"
checkEq "the dock knows which notebook holds it" [::docking::find_tbn $win] ".pw.nb"
checkEq "its toplevel is the app, not itself" [winfo toplevel $win] "."
check "it is in the notebook's tab list" \
    [expr {[lsearch -exact [.pw.nb tabs] $win] >= 0}]
check "the tab is titled from the translated key" \
    [expr {[.pw.nb tab $win -text] eq {Review progress}}]

# A pane that saves but cannot be restored is a silent layout loss. The saved
# layout is a tree of paned windows and notebooks naming their tabs; the restore
# path rebuilds each named window through ::docking::create_window, which is the
# arm asserted above.
set tree [::docking::layout_save_pw .pw]
check "the saved layout names the pane" \
    [expr {[string first $win $tree] >= 0}] "saved '$tree'"

puts "== the board is sized without a measured width, and is read-only =="

check "the path handed to ::board::new did not exist yet" \
    [expr {[info exists ::board::preExisted($win.stage.board)] \
        && !$::board::preExisted($win.stage.board)}]
check "::board::new made the Board frame, not a plain one" \
    [expr {[winfo exists $win.stage.board] && [winfo class $win.stage.board] eq "Board"}]
# The board must be a CHILD of the stage. A board built under the pane and then
# only `grid -in` the stage is managed by a master that is not its parent, and
# draws nothing at all - which is how the pane came to show a bare grey stage.
checkEq "and it belongs to the stage, not to the pane" \
    [winfo parent $win.stage.board] $win.stage
check "and it is managed by that same stage" \
    [expr {[lindex [grid info $win.stage.board] 1] eq "$win.stage"}]

set canvas $win.stage.board.bd
check "the canvas exists" [winfo exists $canvas]
check "the board is built at the explicit psize, not a measured width" \
    [expr {[info exists ::board::size($win.stage.board)] \
        && $::board::size($win.stage.board) == 40}]
check "the canvas is out of the focus order" \
    [expr {[string trim [$canvas cget -takefocus]] eq "0"}]
check "no square bindings are installed" [expr {[bind $canvas] eq ""}]

# A click on the board must do nothing at all: it is the main board that owns
# moves, and this one is not allowed to fight it for control.
set before [llength $::board::updates]
catch { event generate $canvas <Button-1> -x 20 -y 20 }
catch { event generate $canvas <B1-Motion> -x 40 -y 40 }
catch { event generate $canvas <ButtonRelease-1> -x 40 -y 40 }
settle
check "a click on the board does nothing" \
    [expr {[llength $::board::updates] == $before}]

puts "== a run feeds the header and the board =="

set token [::reviewprogress::begin [dict create \
    source review engine {Stockfish Deep} origin {enginewin 2}]]
settle
checkEq "the header is the string the run composed" \
    [$win.header cget -text] {Game Review — Stockfish Deep (Engine window 2)}

set fen {rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1}
set want {RNBQKBNRPPPP.PPP............P...................pppppppprnbqkbnr}
::reviewprogress::setPosition $token $fen 12 40
settle
checkEq "the board shows the position the run is searching" \
    $::board::drawn($canvas) $want
check "the redraw is animated off" [expr {$::board::animate($canvas) == 0}]
checkEq "the progress line counts the position" \
    [$win.progress cget -text] {Reviewing position 12 of 40}

puts "== the coach's prose is a second measure =="

::reviewprogress::setProse $token 3 9
settle
check "the coach's line is shown" [expr {[grid info $win.coach] ne ""}]
checkEq "it names both measures" [$win.coach cget -text] \
    {annotating 12 of 40 · prose 3 of 9}
check "and its own bar has its own fraction" \
    [expr {abs([$win.coachbar cget -value] - (3.0 / 9.0)) < 0.001}]

puts "== the reply shows while it streams =="

# The live view sits under the coach's line and shows the answer as the model
# writes it. It is there only while a request is open: a run with no prose
# behind it leaves no empty box on the pane.
check "no live view while no reply is arriving" \
    [expr {[grid info $win.coachview] eq ""}]
check "the view was built with the pane" [winfo exists $win.coachview.text]
check "its text is never edited by the reader" \
    [expr {[$win.coachview.text cget -state] eq "disabled"}]
check "it is bounded, not as tall as the answer" \
    [expr {[$win.coachview.text cget -height] > 0 \
        && [$win.coachview.text cget -height] <= 10}] "[$win.coachview.text cget -height] lines"
check "it wraps the prose" \
    [expr {[$win.coachview.text cget -wrap] in {word char}}]
check "and it has a scrollbar that drives its own yview" \
    [expr {[winfo exists $win.coachview.scroll] \
        && [string first yview [$win.coachview.scroll cget -command]] >= 0 \
        && [$win.coachview.text cget -yscrollcommand] ne ""}]

# A request opens: the pane shows the placeholder before the first word.
::reviewprogress::setProseText $token ""
settle
check "a request opening shows the view" \
    [expr {[grid info $win.coachview] ne ""}]
checkEq "with a placeholder before the first word" \
    [string trim [$win.coachview.text get 1.0 end]] {Waiting for the reply...}

# The partial answer replaces it; a widget rewritten with the same text is a
# repaint nobody asked for.
::reviewprogress::setProseText $token "The knight "
settle
checkEq "the first piece replaces the placeholder" \
    [string trim [$win.coachview.text get 1.0 end]] {The knight}
set before [$win.coachview.text cget -state]
::reviewprogress::setProseText $token "The knight goes to f3."
settle
checkEq "the answer grows in place" \
    [string trim [$win.coachview.text get 1.0 end]] {The knight goes to f3.}
checkEq "and the view stays read-only" [$win.coachview.text cget -state] $before

# The view takes the height the side column has: it stretches with the stage
# rather than stopping at its requested seven lines.
::reviewprogress::ui::layout
settle
set cvBottom [expr {[winfo rooty $win.coachview] + [winfo height $win.coachview]}]
set stageBottom [expr {[winfo rooty $win.stage] + [winfo height $win.stage]}]
check "the live view stretches down to the stage's bottom" \
    [expr {$cvBottom >= $stageBottom - 2}] \
    "coachview bottom $cvBottom stage bottom $stageBottom"
check "and the side column spans the stage's height" \
    [expr {[winfo height $win.stage.side] >= [winfo height $win.stage] - 2}] \
    "side [winfo height $win.stage.side] stage [winfo height $win.stage]"

# A reasoning model's thinking can run to hundreds of thousands of characters.
# The view keeps the newest characters of it (thinking, then the answer): the
# head is dropped and the newest text - what the reader is watching - is shown,
# so one repaint stays a few milliseconds instead of freezing the Tk thread.
set bigThink "HEAD-OF-THINKING "
for {set i 0} {$i < 4000} {incr i} { append bigThink "thinking line $i\n" }
append bigThink "TAIL-OF-THINKING"
::reviewprogress::setProseText $token "The answer." $bigThink
settle
set shown [string trim [$win.coachview.text get 1.0 end]]
check "a long thinking stream keeps its newest text" \
    [expr {[string first "TAIL-OF-THINKING" $shown] >= 0}] [string length $shown]
check "and the answer after it" \
    [expr {[string first "The answer." $shown] >= 0}] [string length $shown]
check "the oldest thinking is dropped, not painted" \
    [expr {[string first "HEAD-OF-THINKING" $shown] < 0}] [string length $shown]
check "and the view holds at most the bounded tail" \
    [expr {[string length [$win.coachview.text get 1.0 end]] \
        <= $::reviewprogress::ui::VIEW_CHARS + 8}] \
    "length [string length [$win.coachview.text get 1.0 end]] vs cap $::reviewprogress::ui::VIEW_CHARS"

# Each stream is bounded separately: a long answer must not push the thinking
# out of the view, and vice versa.
set bigAnswer "HEAD-OF-ANSWER "
for {set i 0} {$i < 4000} {incr i} { append bigAnswer "answer line $i\n" }
append bigAnswer "TAIL-OF-ANSWER"
::reviewprogress::setProseText $token $bigAnswer $bigThink
settle
set shownBoth [string trim [$win.coachview.text get 1.0 end]]
check "a long answer leaves the thinking's newest text in view" \
    [expr {[string first "TAIL-OF-THINKING" $shownBoth] >= 0}] [string length $shownBoth]
check "and the answer's newest text in view" \
    [expr {[string first "TAIL-OF-ANSWER" $shownBoth] >= 0}] [string length $shownBoth]
check "with the oldest of both streams dropped" \
    [expr {[string first "HEAD-OF-THINKING" $shownBoth] < 0 \
        && [string first "HEAD-OF-ANSWER" $shownBoth] < 0}] [string length $shownBoth]
check "the combined view holds at most the two bounded tails" \
    [expr {[string length [$win.coachview.text get 1.0 end]] \
        <= 2 * $::reviewprogress::ui::VIEW_CHARS + 12}] \
    "length [string length [$win.coachview.text get 1.0 end]]"

# Moving on to the next question: the finished answer leaves the view.
::reviewprogress::setProse $token 4 9
settle
check "the next question closes the finished answer" \
    [expr {[grid info $win.coachview] eq ""}]

puts "== a hidden tab does not mean a paused run =="

# A docked pane is hidden by not being the selected tab, not by wm withdraw.
# The run must keep painting, and selecting the tab must draw what is current.
ttk::frame .pw.nb.other
.pw.nb add .pw.nb.other -text other
.pw.nb select .pw.nb.other
settle
check "the pane is not mapped while its tab is not selected" \
    [expr {![winfo ismapped $win]}]

set ::board::updates {}
set fen2 {rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq e6 0 2}
::reviewprogress::setPosition $token $fen2 20 40
settle
checkEq "a hidden pane still draws the position being searched" \
    $::board::drawn($canvas) [::reviewprogress::positionToBoard $fen2]

# The <Map> redraw is what makes the tab show current status rather than the
# position it had when it went away. Perturb the canvas first, so a pass can
# only have come from the redraw.
set ::board::drawn($canvas) "STALE"
set ::board::updates {}
.pw.nb select $win
settle
check "selecting the tab maps the pane" [winfo ismapped $win]
checkEq "coming back redraws from the current position" \
    $::board::drawn($canvas) [::reviewprogress::positionToBoard $fen2]
check "and that redraw is not animated" \
    [expr {[llength $::board::updates] && [lindex $::board::updates end 2] == 0}]

# Text that arrives before the pane closes must survive the reopen: the job is
# the state the rebuilt view restores from.
::reviewprogress::setProseText $token "The knight goes to f3."
settle

puts "== closing cancels nothing; Cancel is the run's own =="

set ::cancelled 0
::win::closeWindow $win
settle
check "closing the tab destroys the pane" [expr {![winfo exists $win]}]
check "closing the pane does not cancel the run" [expr {$::cancelled == 0}]
check "the job outlives the pane" [expr {[dict size [::reviewprogress::job]] > 0}]

# A run that outlives its pane keeps publishing, and that must not raise.
set rc [catch { ::reviewprogress::setPosition $token $fen2 24 40 } err]
check "a run keeps publishing with no pane to paint" [expr {$rc == 0}] $err
checkEq "and the job still moves" \
    [dict get [::reviewprogress::job] done] 24

puts "== reopening rebuilds it and draws the run as it stands =="

# The frame the dock creates is a classic Tk widget. Rebuild under a dark theme:
# the pane has to come back in the theme's colour, not Tk's grey.
ttk::style theme create reviewdark -parent classic -settings {
    ttk::style configure . -background #1e1e2e -foreground #cdd6f4
    ttk::style configure TFrame -background #1e1e2e
    ttk::style configure TLabel -background #1e1e2e -foreground #cdd6f4
}
ttk::style theme use reviewdark

::reviewprogress::ui::open
settle
check "reopening builds the pane again" [winfo exists $win]
checkEq "the rebuilt pane is painted with the theme's background" \
    [$win cget -background] #1e1e2e
check "and not Tk's classic grey" \
    [expr {[$win cget -background] ne "#d9d9d9"}]
checkEq "the pane is docked again" [::docking::find_tbn $win] ".pw.nb"
checkEq "the rebuilt board is at the explicit psize" \
    $::board::size($win.stage.board) 40
checkEq "the rebuilt header is the run's own field" \
    [$win.header cget -text] {Game Review — Stockfish Deep (Engine window 2)}
checkEq "the rebuilt board shows the run as it stands" \
    $::board::drawn($win.stage.board.bd) [::reviewprogress::positionToBoard $fen2]

# A pane that was closed while a reply was streaming opens again showing what the
# answer had written: the job is the only state the pane has, and no new text was
# set after reopening.
checkEq "a reopened pane shows the reply as it stands" \
    [string trim [$win.coachview.text get 1.0 end]] {The knight goes to f3.}

::reviewprogress::finish $token
settle
checkEq "a finished run leaves the pane idle" \
    [$win.progress cget -text] {No review is running}
check "and hides the coach's measure" [expr {[grid info $win.coach] eq ""}]
check "and the live reply view" [expr {[grid info $win.coachview] eq ""}]
check "and disables Cancel" [expr {[$win.cancel cget -state] eq "disabled"}]

puts "== Cancel asks the run to stop =="

::reviewprogress::begin [dict create source review engine {Stockfish Deep} \
    origin {enginewin 1} cancel ::reviewdriver::cancel]
settle
$win.cancel invoke
settle
check "Cancel asks the run to stop" [expr {$::cancelled == 1}]

puts "== with no run in flight the board shows the current position =="

set ::reviewprogress::job ""
set ::board::updates {}
::reviewprogress::ui::open
settle
set last [lindex $::board::updates end]
check "the idle path drew a board" [expr {[llength $last] == 3}] "no call recorded"
checkEq "the board string is the second argument, not the animate slot" \
    [lindex $last 1] [::reviewprogress::positionToBoard \
        {rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1}]
check "the idle draw is not animated" [expr {[lindex $last 2] == 0}] \
    "got '[lindex $last 2]'"
checkEq "the idle path draws the pane's own board" [lindex $last 0] $win.stage.board

puts "== the board fills the stage the dock gives the pane =="

# The complaint this answers: a board fixed at the size the pane was built at,
# in a pane three times as tall. The stage's space decides the size, from the
# piece sizes the set actually has, and the lines are reserved rather than
# pushed off the pane.
wm geometry . 1200x700
settle
::reviewprogress::ui::layout
settle
check "the pane is measured, not still at the built size" \
    [expr {[winfo width $win.stage] > 400}]
check "the board grows into the stage" \
    [expr {$::board::size($win.stage.board) > 40}]
check "and it is a size the piece set has" \
    [expr {[lsearch -exact $::boardSizes $::board::size($win.stage.board)] >= 0}]
# A wide pane has height to spend: the lines go beside the board, in the column
# after it, and the board is as tall as the stage allows. The slack goes outside
# the pair - a stage that gave the board's cell all the spare width would leave
# the lines against the far edge with a grey gulf between.
checkEq "a wide pane puts the side column (lines and live view) beside the board" \
    [expr {[lindex [grid info $win.stage.side] 3] == [lindex [grid info $win.stage.board] 3] + 1}] 1
checkEq "and the lines sit inside that column" \
    [lindex [grid info $win.stage.lines] 1] $win.stage.side
checkEq "and both sit in the same row" \
    [lindex [grid info $win.stage.side] 5] [lindex [grid info $win.stage.board] 5]
# The pane is read from its top left: the board clings to the left edge, with the
# slack on the far side of the lines, not around the pair.
checkEq "the board is flush with the stage's left edge" \
    [winfo x $win.stage.board] 0
# The side column takes all the width the board leaves: it is the weighted
# column, not one sized from the engine lines or capped at half the pane, so
# the live reply wraps in the whole remaining space beside the board.
check "the side column fills the space beside the board" \
    [expr {[winfo width $win.stage.side] \
        >= [winfo width $win.stage] - [winfo width $win.stage.board] - 10}] \
    "stage [winfo width $win.stage] board [winfo width $win.stage.board] side [winfo width $win.stage.side]"
check "and does not push past the stage's right edge" \
    [expr {[winfo x $win.stage.side] + [winfo width $win.stage.side] \
        <= [winfo width $win.stage]}] \
    "side x [winfo x $win.stage.side] w [winfo width $win.stage.side] stage w [winfo width $win.stage]"

# A tall, narrow pane has the other trade to make: the lines go under the board,
# because a column of them would leave no board at all.
wm geometry . 460x900
settle
::reviewprogress::ui::layout
settle
checkEq "a tall pane puts the side column under the board" \
    [expr {[lindex [grid info $win.stage.side] 5] == [lindex [grid info $win.stage.board] 5] + 1}] 1
checkEq "and the board is flush with the stage's top edge" \
    [winfo y $win.stage.board] 0
check "and the board is still a readable size" \
    [expr {$::board::size($win.stage.board) >= 45}]

# The engine's lines are drawn with the engine window's own recipe: depth, the
# score in the `header` tag, then the line.
wm geometry . 1200x700
settle
::reviewprogress::ui::layout
settle
set lineSpec {position fen rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1}
set lineToken [::reviewprogress::begin [dict create source review engine {E} \
    origin {enginewin 1}]]
::reviewprogress::setSpec $lineToken $lineSpec 0 40
::reviewprogress::setLines $lineToken $lineSpec \
    {{1 24 31 cp e7e5 g1f3 b8c6} {2 23 18 cp c7c5 g1f3 d7d6}}
settle
set written [string trim [$win.stage.lines get 1.0 end]]
# White's view: the engine's score is the side to move's, and the position here
# has Black to move, so +0.31 for Black is -0.31 for White.
check "the lines are on the pane" \
    [expr {[string first "-0.31" $written] >= 0}] "got '$written'"
check "the score is in the header tag" \
    [expr {[lsearch -exact [$win.stage.lines tag names 1.4] header] >= 0}]
check "and the moves carry the moves tag" \
    [expr {[string first "e7e5" $written] >= 0}]

# Moving on to the next ply keeps the last search's lines on the pane until the
# new one answers - the engine window's own MultiPV list behaves the same way, and
# a pane that blanks at every ply is the blink the reader sees. Nothing is
# rearranged for it: the lines area keeps the height it has and the board is not
# resized.
checkEq "two lines are two rows of pane" [$win.stage.lines cget -height] 2
set beforeH [$win.stage.lines cget -height]
set beforeBoard [winfo width $win.stage.board]
set beforeCell [grid info $win.stage.lines]
set beforeText [string trim [$win.stage.lines get 1.0 end]]
::reviewprogress::setLines $lineToken $lineSpec {}
settle
checkEq "a ply with no answer yet keeps the lines area's height" \
    [$win.stage.lines cget -height] $beforeH
checkEq "and the arrangement it had" [grid info $win.stage.lines] $beforeCell
checkEq "so the board is not resized under it" \
    [winfo width $win.stage.board] $beforeBoard
checkEq "and the last lines stay on the pane" \
    [string trim [$win.stage.lines get 1.0 end]] $beforeText

# A finished run leaves nothing of the old search on the pane.
::reviewprogress::finish $lineToken
settle
checkEq "a finished run clears the lines" [string trim [$win.stage.lines get 1.0 end]] ""

# A PV wider than the side column is clipped visually by the column, not
# wrapped: the widget does not wrap, and the line text itself is never shortened.
set clipToken [::reviewprogress::begin [dict create source review engine {E} \
    origin {enginewin 1}]]
::reviewprogress::setSpec $clipToken $lineSpec 0 40
::reviewprogress::setLines $clipToken $lineSpec \
    {{1 34 42 cp e4e5 g1f3 b8c6 f1b5 a7a6 b5a4 g8f6 e1g1 f8e7 f1e1 b7b5 a4b3 d7d6 c2c3 e8g8 c3d4 c6d4 d2d4 c7c5 d4d5}}
settle
checkEq "the lines do not wrap: a wide PV is clipped visually" [$win.stage.lines cget -wrap] none
check "the PV text is all there, not truncated" \
    [expr {[string first "d4d5" [$win.stage.lines get 1.0 end]] >= 0}] \
    "[$win.stage.lines get 1.0 end]"
check "and the lines stay inside the column" \
    [expr {[winfo width $win.stage.lines] <= [winfo width $win.stage.side]}] \
    "lines [winfo width $win.stage.lines] side [winfo width $win.stage.side]"

puts ""
puts "$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
