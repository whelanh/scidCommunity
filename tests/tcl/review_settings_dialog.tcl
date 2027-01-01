# Copyright (C) 2026 Hugh Whelan
# SPDX-License-Identifier: GPL-2.0-or-later
#
# review_settings_dialog.tcl -- build the Review Settings dialog under real Tk.
#
#   wish tests/tcl/review_settings_dialog.tcl
#   xvfb-run -a wish tests/tcl/review_settings_dialog.tcl   (no display)
#
# The tclsh harnesses cannot see this: ::reviewui decides what the dialog
# stores, but ::enginewin::reviewSettings makes the widgets, and a body it
# cannot compile leaves a half-built window. That is exactly what happened -
# one bracket short in the var_lines trace, so the rows appeared and the OK and
# Cancel buttons never did, and no setting could be applied at all.
#
# The window is a notebook with a Review tab and a Coach tab, remembers where it
# was left, and has one OK/Cancel row for both tabs; ::auto_comment::buildSettings
# builds the Coach controls for real here. The scid environment is stubbed;
# nothing here touches a database, an engine or the network.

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

# --------------------------------------------------------------- environment --
proc options.store {varname {default ""}} {
    if {![info exists $varname]} { set $varname $default }
    if {![info exists ::autosave_opt] || [lsearch -exact $::autosave_opt $varname] < 0} {
        lappend ::autosave_opt $varname
    }
}
set ::savedCount 0
proc options.write {} {
    incr ::savedCount
    if {[info exists ::writeFails] && $::writeFails} { return 0 }
    return 1
}
proc openURL {url} {}
proc tk_messageBox {args} { return ok }
proc tr {tag args} {
    # The format strings the labels are built from, as english.tcl carries them.
    if {[info exists ::TR($tag)]} { return $::TR($tag) }
    if {[llength $args]} { return [lindex $args 0] }
    return $tag
}
array set ::TR {
    ReviewSettings        {Review Settings}
    ReviewTab             {Review}
    ReviewLabelsTab       {Labels}
    ReviewLabelsIntro     {These choose which words the review writes into the game's move comments (Game Review, batch annotate and Move Comment alike); [%eval …] is always written; the board marks are not changed by these boxes.}
    ReviewCoachTab        {Coach}
    OK                    {OK}
    Cancel                {Cancel}
    ReviewFromPreset      {%s (from engine preset)}
    ReviewMovetime        {Time cap (ms)}
    ReviewReplaceMarks    {Replace conflicting marks and assessments}
    MoveLabelBest         {Best}
    MoveLabelExcellent    {Excellent}
    MoveLabelGood         {Good}
    MoveLabelInaccuracy   {Inaccuracy}
    MoveLabelMistake      {Mistake}
    MoveLabelBlunder      {Blunder}
    MoveLabelBrilliant    {Brilliant}
    MoveLabelGreat        {Great}
    MoveLabelMiss         {Missed chance}
    MoveLabelForced       {Forced}
    MoveLabelBook         {Book}
    ReviewLabelDescBest     {the top move, the engine's first choice}
    ReviewLabelDescExcellent {a slip, less than 2% winning chance lost}
    ReviewLabelDescGood     {a slip, 2–5% winning chance lost}
    ReviewLabelDescInaccuracy {an error, 5–10% winning chance lost}
    ReviewLabelDescMistake  {an error, 10–20% winning chance lost}
    ReviewLabelDescBlunder  {an error, 20% or more winning chance lost}
    ReviewLabelDescBrilliant {a sound sacrifice, the top move and not already winning}
    ReviewLabelDescGreat    {the only move, keeps the game or saves a lost position}
    ReviewLabelDescMiss     {a winning advantage thrown away}
    ReviewLabelDescForced   {the only legal move, no other move playable}
    ReviewLabelDescBook     {a book move, follows the opening book}
}
proc ::button_image {args} { return "" }
proc isHyprlandSession {} { return 0 }
# The real helper is in tcl/start.tcl: paint a classic widget with the theme's
# background, and repaint it when the theme changes.
proc ::applyThemeColor_background {widget} {
    set bg [ttk::style lookup . -background "" #d9d9d9]
    $widget configure -background $bg
    bind $widget <<ThemeChanged>> [list ::applyThemeColor_background $widget]
}
namespace eval ::utils::tooltip {}
proc ::utils::tooltip::Set {args} {}
namespace eval ::board {}
proc ::board::update {args} {}
proc ::board::setmarks {args} {}
namespace eval ::pgn {}
proc ::pgn::Refresh {args} {}
namespace eval ::enginecfg {}
# What the window's preset lookup answers. The window is pointed at a preset, and
# that preset is where the pass's Lines, Depth and time cap come from: the dialog
# shows them read-only, so this is what those rows read.
set ::engineCfgAnswer {Stockfish /usr/bin/stockfish {} {} 0 0 {} 1 \
    {{MultiPV 3 spin 1 1 10}} {depth 30 movetime 900}}
set ::enginewin_lastengine(1) Stockfish
proc ::enginecfg::get {name} { return $::engineCfgAnswer }
set ::language E
set ::translatePieces 0

set root [file normalize [file join [file dirname [info script]] .. ..]]
set ::scidTclDir [file join $root tcl]
set ::scidShareDir $root
set ::scidVersion test
set ::scidName Scid
set ::initialdir $root
set ::showGameInfo 0

source [file join $root tcl tools score_seed.tcl]
source [file join $root tcl tools move_labels.tcl]
source [file join $root tcl tools engine_limits.tcl]
source [file join $root tcl tools comment_colors.tcl]
source [file join $root tcl tools game_review.tcl]
source [file join $root tcl tools review_ui.tcl]
source [file join $root tcl tools auto_comment.tcl]
source [file join $root tcl windows engine.tcl]
# The real geometry memory and createDialog: the window has to go through the
# app's own dialog helper for its remembered position and size to be the app's.
source [file join $root tcl utils win.tcl]

wm withdraw .
toplevel .engineWin1
set ::enginewin::engState(1) {}

# ----------------------------------------------------------------- the dialog --
puts "\nthe Review Settings dialog"

::review::reset
set ::enginewin::pgnviewer(1) 0
set w ""
set rc [catch { set w [::enginewin::reviewSettings 1] } err]
checkEq "the dialog is built without an error" $rc 0
checkEq "and it is the window the button names" $w .engineWin1.reviewSettings
update

# The half-built window this harness was written for: the rows were there and
# the buttons were not, because the body stopped compiling mid-proc.
check "the OK button exists" [winfo exists $w.b.ok]
check "the Cancel button exists" [winfo exists $w.b.cancel]

# The window goes through the app's dialog helper with geometry memory, the way
# a search window does: it holds no grab and opens transient to the engine.
puts "\nthe window remembers its position and size"
checkEq "the window is managed through createDialog" \
    [bind $w <Configure>] [list ::win::rememberGeometry $w]
checkEq "the Review Settings window holds no grab" [grab current] ""

# A remembered geometry is clamped to the screen: one saved off the screen comes
# back on it, and one larger than the screen is cut to it.
set sw [winfo screenwidth .]
set sh [winfo screenheight .]
set ::winGeometry($w) "99999x99999-400-400"
::win::restoreWinGeometry $w
update
set g [wm geometry $w]
check "a remembered geometry off the screen is brought back on it" \
    [expr {[regexp {^(\d+)x(\d+)\+(\d+)\+(\d+)$} $g -> gw gh gx gy] \
        && $gw <= $sw && $gh <= $sh && $gx >= 0 && $gy >= 0}] $g

# Leaving the window at a size and place and opening it again brings it back
# there; the test uses a size no smaller than the content, since the helper
# grows a remembered size that its controls no longer fit.
set needW [expr {min($sw - 40, max([winfo reqwidth $w], 700))}]
set needH [expr {min($sh - 80, max([winfo reqheight $w], 400))}]
wm geometry $w "${needW}x${needH}+60+50"
update
set before [wm geometry $w]
destroy $w
update
set w [::enginewin::reviewSettings 1]
update
after idle {}
update
checkEq "reopening restores the size and place it was left at" [wm geometry $w] $before

# The engine window is usually a docked tab, and the dialog's path is nested
# under its name: that must not make the dialog look docked itself, or it would
# stop remembering its place whenever the engine window is docked.
set dockTab .fdockengineWin1
if {[winfo exists $dockTab]} { destroy $dockTab }
ttk::notebook .docksim
ttk::frame $dockTab
.docksim add $dockTab
set ::docking::tbs(.docksim) .pw
check "the docked engine window is seen as docked" \
    [expr {[lindex [::win::isDocked .engineWin1] 0] eq ".docksim"}]
check "the dialog named under it is not docked" \
    [expr {[lindex [::win::isDocked $w] 0] eq ""}]
wm geometry $w 700x500+70+60
update
checkEq "and the dialog still remembers its geometry" $::winGeometry($w) [wm geometry $w]
destroy .docksim
unset -nocomplain ::docking::tbs(.docksim)

# The notebook has the three tabs: the review rows on Review, the per-label
# word checkboxes on Labels, the coach configuration on Coach.
puts "\nthe three tabs"
checkEq "the window is a notebook with three tabs" [llength [$w.nb tabs]] 3
checkEq "the first tab is Review" [$w.nb tab $w.nb.review -text] {Review}
checkEq "the second tab is Labels" [$w.nb tab $w.nb.labels -text] {Labels}
checkEq "the third tab is Coach" [$w.nb tab $w.nb.coach -text] {Coach}
set rv $w.nb.review
set lb $w.nb.labels
set coach $w.nb.coach
foreach key {var_lines var_cp replace_marks move_comment_wait diagram \
        opening_errors opening_window tactical_exercises coach} {
    check "the $key row is there" [winfo exists $rv.v$key]
}
foreach gone {good_labels book_labels} {
    check "the $gone row is gone" [expr {![winfo exists $rv.v$gone]}]
}
# Lines, Depth and the time cap are the engine preset's now: the dialog has no row
# for them, and the read-only note under the fields is where they appear.
foreach gone {mpv depth movetime} {
    check "the $gone row is gone" [expr {![winfo exists $rv.v$gone]}]
}
check "the dialog says where the pass's numbers come from" \
    [expr {[winfo exists $rv.preset] && [$rv.preset cget -text] ne ""}]
# An on/off setting is a checkbox, not a number box that holds 0 or 1: the value
# a user edits here is a switch, and a spinbox beside "Coach prose" offers "2".
foreach key {replace_marks move_comment_wait diagram opening_errors tactical_exercises coach} {
    checkEq "the $key row is a checkbox" [winfo class $rv.v$key] TCheckbutton
}
# The Replace checkbox sits directly after Variation margin and before Wait for
# the review depth, and opens ticked.
checkEq "the replace row is row 3, after the variation margin" \
    [lsearch -exact [::reviewui::settingKeys] replace_marks] \
    [expr {[lsearch -exact [::reviewui::settingKeys] var_cp] + 1}]
checkEq "the replace row is named for what it does" \
    [$rv.lreplace_marks cget -text] {Replace conflicting marks and assessments:}
checkEq "and opens ticked" $::enginewin::reviewsetting(1,replace_marks) 1
# The Labels tab: an intro line and eleven checkboxes in ladder order, each with
# an italic one-line description beside it, all ticked.
check "the Labels tab has its intro line" [winfo exists $lb.intro]
checkEq "the intro explains what the boxes govern" [$lb.intro cget -text] \
    {These choose which words the review writes into the game's move comments (Game Review, batch annotate and Move Comment alike); [%eval …] is always written; the board marks are not changed by these boxes.}
set wantText {Best Excellent Good Inaccuracy Mistake Blunder Brilliant Great {Missed chance} Forced Book}
set wantDesc [list \
    {the top move, the engine's first choice} \
    {a slip, less than 2% winning chance lost} \
    {a slip, 2–5% winning chance lost} \
    {an error, 5–10% winning chance lost} \
    {an error, 10–20% winning chance lost} \
    {an error, 20% or more winning chance lost} \
    {a sound sacrifice, the top move and not already winning} \
    {the only move, keeps the game or saves a lost position} \
    {a winning advantage thrown away} \
    {the only legal move, no other move playable} \
    {a book move, follows the opening book}]
set i 0
foreach key [::reviewui::labelKeys] {
    checkEq "the Labels tab has the $key checkbox" [winfo class $lb.v$key] TCheckbutton
    checkEq "and it shows its label word" [$lb.v$key cget -text] [lindex $wantText $i]
    checkEq "the $key description sits beside it" [$lb.d$key cget -text] [lindex $wantDesc $i]
    checkEq "the $key description is italic" [$lb.d$key cget -font] font_Italic
    checkEq "and the $key description pins no colour" [$lb.d$key cget -foreground] {}
    checkEq "and the $key box opens ticked" $::enginewin::reviewsetting(1,$key) 1
    incr i
}
checkEq "the Labels tab has no extra rows" \
    [llength [grid slaves $lb]] [expr {1 + 2 * [llength [::reviewui::labelKeys]]}]
# The cloud pre-pass switch is NOT here any more: it belongs to the engine
# configuration, beside Threads and MultiPV, so a browsing preset and a verdict
# preset can answer differently. A row left behind would edit a setting the pass
# no longer reads.
check "the cloud_eval row is gone" [expr {![winfo exists $rv.vcloud_eval]}] \
    "a retired setting must not have a row"
checkEq "and the defaults carry no cloud pre-pass" \
    [dict exists [::review::defaults] cloud_eval] 0
checkEq "nor does the dialog's label map" \
    [dict exists $::reviewui::SETTING_LABELS cloud_eval] 0
checkEq "a number row is still a number box" [winfo class $rv.vvar_lines] TSpinbox
checkEq "the coach row opens on the stored switch" \
    $::enginewin::reviewsetting(1,coach) 0

# The Coach configuration is a tab, not a second window: the old Coach settings
# button and dialog are gone, and every control lives inside the tab.
puts "\nthe Coach tab holds the model configuration"
checkEq "the old Coach settings button is gone" [winfo exists $rv.coachsettings] 0
checkEq "and no separate coach window is opened" [winfo exists .autoCommentConfig] 0
checkEq "the Coach tab is inside the Review Settings window" \
    [winfo toplevel $coach] $w
foreach path {
    content.presets.combo content.presets.save content.presets.update content.presets.delete
    content.provider content.limits.ceiling content.limits.nolimit content.limits.idle
    content.local.model content.local.effortbox
    content.ollama.key content.ollama.model content.ollama.effortbox
    content.openai.url content.openai.model content.openai.effortbox
    content.opencode.key content.opencode.model
    content.pgs.key content.pgs.model content.pgs.effortbox
    content.gemini.model content.gemini.effortbox
    content.deepseek.key content.deepseek.model
} {
    check "the Coach tab has $path" [winfo exists $coach.$path]
}
checkEq "the total time limit label is named for the whole request" \
    [$coach.content.limits.ceilingLbl cget -text] {Total time limit (seconds):}
check "the total time limit hint says the whole request stops" \
    [string match "*whole request is stopped*even while it is still answering*" \
        [$coach.content.limits.ceilingHint cget -text]] \
    [$coach.content.limits.ceilingHint cget -text]
checkEq "the reply timeout label is named for a silent connection" \
    [$coach.content.limits.idleLbl cget -text] {Give up after no reply for (minutes):}
check "the reply timeout hint names the silence gap and the total limit beside it" \
    [string match "*no data arrives*The total time limit*still arriving*" \
        [$coach.content.limits.idleHint cget -text]] \
    [$coach.content.limits.idleHint cget -text]
check "and does not claim a model that keeps sending is never cut off" \
    [expr {![string match "*never cut off*" [$coach.content.limits.idleHint cget -text]]}]

# The two limits keep their stored defaults: No limit (0) and five minutes.
check "the total time limit opens on No limit" \
    [expr {$::auto_comment::ceilingNoLimit == 1 && $::auto_comment::requestCeiling == 0}]
checkEq "the reply timeout opens on its default" $::auto_comment::idleTimeout 5

# OK saves both halves and writes the options file once.
puts "\nOK saves the review and coach settings"
set ::savedCount 0
set ::enginewin::reviewsetting(1,var_lines) 2
set ::enginewin::reviewsetting(1,var_cp) 40
set ::enginewin::reviewsetting(1,replace_marks) 0
set ::enginewin::reviewsetting(1,write_forced) 0
set ::auto_comment::provider openai
set ::auto_comment::openaiUrl "https://coach.example/v1"
set ::auto_comment::openaiModel "coach-model"
set ::auto_comment::ceilingNoLimit 0
set ::auto_comment::requestCeiling 120
set ::auto_comment::idleTimeout 7
$w.b.ok invoke
checkEq "the dialog is gone" [winfo exists $w] 0
checkEq "the options file was written once" $::savedCount 1
checkEq "var_lines is stored" $::reviewopt(var_lines) 2
checkEq "and so is var_cp" $::reviewopt(var_cp) 40
checkEq "the replace option is stored" $::reviewopt(replace_marks) 0
checkEq "and a Labels tab box is stored too" $::reviewopt(write_forced) 0
checkEq "the coach provider is stored" $::auto_comment::provider openai
checkEq "the coach endpoint is stored" $::auto_comment::openaiUrl "https://coach.example/v1"
checkEq "the coach model is stored" $::auto_comment::openaiModel "coach-model"
checkEq "the total time limit is stored in seconds" $::auto_comment::requestCeiling 120
checkEq "the reply timeout is stored in minutes" $::auto_comment::idleTimeout 7
# A fresh start reads the saved option, which is what the next session sees.
set ::review::S [dict create]
checkEq "and a fresh start reads the review value back" [::review::get var_lines] 2
checkEq "and the label box" [::review::get write_forced] 0
::review::setValue replace_marks 1
::review::setValue write_forced 1
# The options writer emits every variable options.store registered: the coach
# fields are present in that registry, not only in the dialog's live variables.
check "the coach total time limit is registered with the options writer" \
    [expr {[lsearch -exact $::autosave_opt ::auto_comment::requestCeiling] >= 0}]
check "and the provider selection too" \
    [expr {[lsearch -exact $::autosave_opt ::auto_comment::provider] >= 0}]

# Cancel leaves both halves as they were: the review rows were only display
# copies, and the Coach tab's live values go back to the snapshot.
puts "\nCancel leaves both unchanged"
::review::setValue var_cp 40
set ::auto_comment::provider openai
set ::auto_comment::openaiKey "original-key"
set ::auto_comment::openaiModel "original-model"
set ::auto_comment::requestCeiling 120
set w2 [::enginewin::reviewSettings 1]
update
set ::savedCount 0
set ::enginewin::reviewsetting(1,var_cp) 99
set ::enginewin::reviewsetting(1,coach) 1
set ::enginewin::reviewsetting(1,replace_marks) 0
set ::enginewin::reviewsetting(1,write_book) 0
$w2.nb.coach.content.provider set [::auto_comment::providerLabel gemini]
event generate $w2.nb.coach.content.provider <<ComboboxSelected>>
update
set ::auto_comment::openaiKey "typed-key"
set ::auto_comment::requestCeiling 900
$w2.b.cancel invoke
checkEq "Cancel closes the window" [winfo exists $w2] 0
checkEq "Cancel writes nothing" $::savedCount 0
checkEq "the stored review setting is unchanged" $::reviewopt(var_cp) 40
checkEq "nor was the replace option stored" $::reviewopt(replace_marks) 1
checkEq "and the Labels tab box is put back" [::review::get write_book] 1
checkEq "the Labels tab checkbox shows the saved value on the next open" 1 \
    [expr {[set wNext [::enginewin::reviewSettings 1]] ne "" ? [set ::enginewin::reviewsetting(1,write_book)] : 0}]
destroy $wNext
update
check "the coach provider is put back" \
    [expr {$::auto_comment::provider eq "openai"}] $::auto_comment::provider
checkEq "the coach key is put back" $::auto_comment::openaiKey "original-key"
checkEq "the coach model is put back" $::auto_comment::openaiModel "original-model"
checkEq "the coach total time limit is put back" $::auto_comment::requestCeiling 120

# Opening the dialog normalizes controls for display; Cancel must still restore
# the exact saved effort, including a spelling the control would normalize.
puts "\nopening and cancelling keeps the saved effort exactly"
set ::auto_comment::provider gemini
set ::auto_comment::model "gemini-3.6-flash"
set ::auto_comment::apiKey "k"
set ::auto_comment::reasoningEffort "high"
set wSnap [::enginewin::reviewSettings 1]
update
checkEq "opening normalized the saved effort to the model default" \
    [$wSnap.nb.coach.content.gemini.effortbox.control get] "model default"
$wSnap.b.cancel invoke
update
checkEq "Cancel keeps the original Gemini effort spelling" \
    $::auto_comment::reasoningEffort high
set ::auto_comment::reasoningEffort "model default"

# A write failure rolls the Review values back to what they were before OK and
# keeps the dialog open so the edit can be retried.
puts "\na failed options write rolls the review values back"
::review::setValue var_cp 40
set ::auto_comment::requestCeiling 120
set w3a [::enginewin::reviewSettings 1]
update
set ::enginewin::reviewsetting(1,var_cp) 55
set ::auto_comment::requestCeiling 300
set ::writeFails 1
$w3a.b.ok invoke
checkEq "a failed write keeps the dialog open" [winfo exists $w3a] 1
checkEq "the review value is rolled back" [::review::get var_cp] 40
checkEq "and the stored option is unchanged" $::reviewopt(var_cp) 40
set ::writeFails 0
destroy $w3a
update
set ::auto_comment::requestCeiling 120

# Review Settings is one window for the whole application: opening it from a
# second engine window raises the existing dialog instead of creating a second
# editor over the shared Review and Coach globals.
puts "\nReview Settings is single-instance across engine windows"
toplevel .engineWin2
set ::enginewin::engState(2) {}
::review::setValue var_cp 40
set ::auto_comment::ceilingNoLimit 0
set ::auto_comment::requestCeiling 120
set wOld [::enginewin::reviewSettings 1]
update
set wAgain [::enginewin::reviewSettings 2]
update
checkEq "the second engine window gets the one dialog" $wAgain $wOld
check "and no second Review Settings window was built" \
    [expr {![winfo exists .engineWin2.reviewSettings]}]
set ::auto_comment::requestCeiling 700
set ::enginewin::reviewsetting(1,var_cp) 55
$wOld.b.ok invoke
update
check "OK closes the one dialog" [expr {![winfo exists $wOld]}]
checkEq "and accepts the shared coach value" $::auto_comment::requestCeiling 700
checkEq "and the shared review value" [::review::get var_cp] 55
destroy .engineWin2
set ::auto_comment::requestCeiling 120
::review::setValue var_cp 40

# A refusal keeps the dialog and the values the user can still correct.
puts "\na refused value keeps the dialog open"
::review::setValue mpv 3
::review::setValue var_cp 40
::review::setValue var_lines 2
set w3 [::enginewin::reviewSettings 1]
update
set ::enginewin::reviewsetting(1,var_lines) 9
set ::enginewin::reviewsetting(1,var_cp) 55
$w3.nb select $w3.nb.coach
$w3.b.ok invoke
checkEq "the dialog stays open" [winfo exists $w3] 1
check "the reason is shown" [expr {$::enginewin::reviewwhy(1) ne ""}]
checkEq "and the refused setting is not changed" [::review::get var_lines] 2
checkEq "the valid field is still applied after the refusal" [::review::get var_cp] 55
checkEq "the Review tab is the one on screen" [$w3.nb select] $w3.nb.review
destroy $w3
update
checkEq "Cancel after a refusal restores the pre-open values" [::review::get var_cp] 40

# A refused coach value (the total time limit outside 1..3600) keeps the window
# open on the Coach tab and shows why; nothing is applied or written.
puts "\na refused coach value keeps the dialog open with its reason"
set ::savedCount 0
set w4 [::enginewin::reviewSettings 1]
update
set ::enginewin::reviewsetting(1,var_cp) 55
set ::auto_comment::ceilingNoLimit 0
set ::auto_comment::requestCeiling 99999
$w4.b.ok invoke
checkEq "the window stays open on a refused total time limit" [winfo exists $w4] 1
check "the reason names the range" \
    [string match "*1 to 3600*" $::enginewin::reviewwhy(1)] $::enginewin::reviewwhy(1)
checkEq "the Coach tab is the one on screen" [$w4.nb select] $w4.nb.coach
checkEq "options.write was not called" $::savedCount 0
checkEq "the review edit was not applied" $::reviewopt(var_cp) 40
destroy $w4
set ::auto_comment::ceilingNoLimit 1
set ::auto_comment::requestCeiling 0

# The variation box's ceiling is the preset's MultiPV, resolved when the dialog
# opens: there is no lines box beside it any more for it to follow.
puts "\nthe variation box follows the preset's MultiPV"
set ::engineCfgAnswer {Stockfish /usr/bin/stockfish {} {} 0 0 {} 1 {{MultiPV 4 spin 1 1 10}} {}}
set w5 [::enginewin::reviewSettings 1]
checkEq "its ceiling is the preset's MultiPV" [$w5.nb.review.vvar_lines cget -to] 4
destroy $w5
set ::engineCfgAnswer {}

# The note is the pass's own numbers: threads, hash, lines, depth and cap, all
# from ::review::effective, so a preset that reserves 64 threads and a 110000 MB
# table is shown as the share the pass is allowed to take.
puts "\nthe preset's numbers, read-only"
set ::engineCfgAnswer {Stockfish /usr/bin/stockfish {} {} 0 0 {} 1 \
    {{Threads 64 integer 1 1 128} {Hash 110000 spin 16 1 4096} {MultiPV 3 spin 1 1 10}} \
    {depth 30 movetime 900}}
set w6 [::enginewin::reviewSettings 1]
set rv6 $w6.nb.review
check "the read-only note is there" [winfo exists $rv6.preset]
checkEq "and names the pass's threads, hash, lines, depth and cap" \
    [$rv6.preset cget -text] \
    {Threads 1/64, Hash 2048/110000 MB, Lines 3, Depth 30, Time cap (ms): 900 (from engine preset)}
check "it leads with the pass's share, the preset's own number after it" \
    [string match {Threads 1/64, Hash 2048/110000 MB*} [$rv6.preset cget -text]]
check "and names the preset as where they come from" \
    [string match {* \(from engine preset\)} [$rv6.preset cget -text]]
# No control on this dialog can override any of them: the note is a label, and
# the dialog's own setting list does not name the three keys at all.
foreach gone {mpv depth movetime} {
    checkEq "there is no $gone row" [winfo exists $rv6.v$gone] 0
    checkEq "and $gone is not one of the dialog's settings" \
        [lsearch -exact [::reviewui::settingKeys] $gone] -1
}
checkEq "the note is a label, not an entry" [winfo class $rv6.preset] TLabel
destroy $w6

# What Configure Engines writes is what the next open shows: the note is resolved
# from the preset when the dialog is built, not captured with the window.
# ::enginelimits::saveFor is the writer the Limits editor uses, so this is the
# path a save in Configure Engines takes.
puts "\na save in Configure Engines reaches the next open"
proc ::enginecfg::save {enginecfg {force_write false}} {
    set ::engineCfgAnswer $enginecfg
    return [lindex $enginecfg 0]
}
checkEq "the Limits editor saves a new depth" \
    [::enginelimits::saveFor Stockfish [dict create depth 40]] 1
set w7 [::enginewin::reviewSettings 1]
checkEq "and the next open's note carries it" \
    [$w7.nb.review.preset cget -text] \
    {Threads 1/64, Hash 2048/110000 MB, Lines 3, Depth 40, Time cap (ms): 900 (from engine preset)}
destroy $w7
set ::engineCfgAnswer {}

# The coach row opens on what was stored, and turning it on is stored by OK like
# any other setting on this dialog.
puts "\nthe coach switch is stored"
set w8 [::enginewin::reviewSettings 1]
checkEq "it opens off" $::enginewin::reviewsetting(1,coach) 0
set ::enginewin::reviewsetting(1,coach) 1
$w8.b.ok invoke
checkEq "the dialog is gone" [winfo exists $w8] 0
checkEq "OK stores the coach switch" $::reviewopt(coach) 1
set ::review::S [dict create]
checkEq "and a fresh start reads it back" [::review::get coach] 1
::review::setValue coach 0

# The opening-errors finder's window is the old dialog's 10-20, default 12, and
# the two new switches are off until the user saves them on.
puts "\nthe opening finder and the exercise switch are saved"
set w9 [::enginewin::reviewSettings 1]
checkEq "the opening finder opens off" \
    $::enginewin::reviewsetting(1,opening_errors) 0
checkEq "the exercise switch opens off" \
    $::enginewin::reviewsetting(1,tactical_exercises) 0
checkEq "the window opens on the old default" \
    $::enginewin::reviewsetting(1,opening_window) 12
set ::enginewin::reviewsetting(1,opening_errors) 1
set ::enginewin::reviewsetting(1,tactical_exercises) 1
set ::enginewin::reviewsetting(1,opening_window) 15
$w9.b.ok invoke
checkEq "OK stores the opening finder" $::reviewopt(opening_errors) 1
checkEq "OK stores the exercise switch" $::reviewopt(tactical_exercises) 1
checkEq "OK stores the window" $::reviewopt(opening_window) 15
set ::review::S [dict create]
checkEq "and a fresh start reads the finder back" [::review::get opening_errors] 1
checkEq "the exercise switch too" [::review::get tactical_exercises] 1
checkEq "and the window" [::review::get opening_window] 15

# A hand-edited value must not open the dialog outside the range the setter
# accepts; the setter refuses and keeps the old value.
checkEq "a window below the old range is refused" \
    [::review::setValue opening_window 9] {opening_window must be 10..20}
checkEq "a window above it too" \
    [::review::setValue opening_window 21] {opening_window must be 10..20}
checkEq "the stored window survives the refusals" [::review::get opening_window] 15
::review::setValue opening_errors 0
::review::setValue tactical_exercises 0
::review::setValue opening_window 12

# The old coach dialog's wrapper now opens this window.
puts "\nopenSettings opens Review Settings"
set w10 [::auto_comment::openSettings {}]
checkEq "openSettings returns the Review Settings window" $w10 .engineWin1.reviewSettings
check "openSettings opened no separate window" [expr {![winfo exists .autoCommentConfig]}]
destroy $w10

# A toplevel is a classic Tk widget and keeps Tk's grey; the ttk rows inside
# follow the theme, so the strip beside OK/Cancel is the only place the old
# colour showed through.
puts "\nthe window follows the theme"

ttk::style theme create reviewdark -parent classic -settings {
    ttk::style configure . -background #1e1e2e -foreground #cdd6f4
    ttk::style configure TFrame -background #1e1e2e
    ttk::style configure TLabel -background #1e1e2e -foreground #cdd6f4
}
ttk::style theme use reviewdark
set w11 [::enginewin::reviewSettings 1]
checkEq "the dialog is painted with the theme's background" \
    [$w11 cget -background] #1e1e2e
check "and not Tk's classic grey" \
    [expr {[$w11 cget -background] ne "#d9d9d9"}]
destroy $w11

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
