# Copyright (C) 2025-2026 Hugh Whelan
# SPDX-License-Identifier: GPL-2.0-or-later
#
# auto_comment_dialogs.tcl -- build the Auto Comment dialogs under real Tk.
#
#   wish tests/tcl/auto_comment_dialogs.tcl
#   xvfb-run -a wish tests/tcl/auto_comment_dialogs.tcl   (no display)
#
# The provider harness cannot see layout: it stubs Tk. This one creates the
# widgets and switches through every provider, which is what caught "none"
# matching no section at all and leaving the dialog with no body.
#
# The scid environment is stubbed; nothing here touches a database, an engine
# or the network. Window geometry is not asserted: the size a top-level ends up
# with is the window manager's business, and Wayland compositors ignore wm
# geometry entirely.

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
set ::saveResult 1
set ::messages {}
# The real options.write returns 1 when it wrote, 0 when it reported a failed
# open itself, and throws only if the write breaks part-way.
proc options.write {} {
    incr ::savedCount
    if {$::saveResult eq "error"} { error "disk full" }
    return $::saveResult
}
proc openURL {url} { set ::openedUrl $url }
set ::boxes {}
proc tk_messageBox {args} {
    lappend ::messages [dict get $args -message]
    lappend ::boxes $args
    return ok
}
proc tr {tag args} {
    if {[info exists ::TR($tag)]} { return $::TR($tag) }
    if {[llength $args]} { return [lindex $args 0] }
    return $tag
}
array set ::TR {
    ReviewSettings {Review Settings}
    ReviewTab {Review}
    ReviewCoachTab {Coach}
    OK {OK}
    Cancel {Cancel}
    ReviewFromPreset {%s (from engine preset)}
    ReviewMovetime {Time cap (ms)}
}
proc ::button_image {args} { return "" }
proc isHyprlandSession {} { return 0 }
proc ::applyThemeColor_background {widget} {
    set bg [ttk::style lookup . -background "" #d9d9d9]
    catch { $widget configure -background $bg }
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
proc ::enginecfg::get {name} { return "" }
set ::enginewin_lastengine(1) Stockfish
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
source [file join $root tcl utils win.tcl]

# The model-list requests and /api/show go to a curl script on PATH, the way
# review_transport.tcl stubs its curl: the dialog's real fetch paths run, and
# the harness decides what the endpoint answers and how long it takes.
set ::sysTmp [expr {[info exists ::env(TMPDIR)] ? $::env(TMPDIR) \
              : [info exists ::env(TEMP)] ? $::env(TEMP) : "/tmp"}]
set ::curlBin [file join $::sysTmp "auto_comment_dialog_curl_[pid]"]
catch { file delete -force $::curlBin }
file mkdir $::curlBin
set ::curlLog [file join $::curlBin curl.log]
set fh [open [file join $::curlBin curl] w]
fconfigure $fh -encoding utf-8
# Braced, so Tcl substitutes nothing: every $ below belongs to the shell.
puts $fh {
#!/bin/sh
printf '%s\n' "$*" >> "$STUB_CURL_LOG"
if [ -n "$STUB_CURL_FAIL_MATCH" ]; then
  case "$*" in
    *"$STUB_CURL_FAIL_MATCH"*) exit 22;;
  esac
fi
sleep "$STUB_CURL_SLEEP"
printf '%s' "$STUB_CURL_BODY"
}
close $fh
file attributes [file join $::curlBin curl] -permissions 0755
set ::env(PATH) "$::curlBin:$::env(PATH)"
set ::env(STUB_CURL_LOG) $::curlLog
set ::env(STUB_CURL_FAIL_MATCH) ""
set ::env(STUB_CURL_SLEEP) "0"
set ::env(STUB_CURL_BODY) ""
proc curlSent {} {
    if {![file exists $::env(STUB_CURL_LOG)]} { return "" }
    set fh [open $::env(STUB_CURL_LOG) r]
    set data [read $fh]
    close $fh
    return $data
}
proc curlHits {} {
    set data [string trim [curlSent]]
    if {$data eq ""} { return 0 }
    return [llength [split $data "\n"]]
}

proc visibleSections {w} {
    set out {}
    foreach n {note local ollama openai opencode gemini deepseek} {
        set f $w.content.$n
        if {[winfo exists $f] && [winfo ismapped $f]} { lappend out $n }
    }
    return $out
}

# The coach controls live on the Coach tab of the Review Settings window, so
# every open builds that window and points w at the tab: the $w.content.*
# widget paths are the ones buildSettings creates.
wm withdraw .
toplevel .engineWin1
set ::enginewin::engState(1) {}
set ::enginewin::pgnviewer(1) 0
::review::reset
proc openCoach {} {
    if {[winfo exists .engineWin1.reviewSettings]} {
        destroy .engineWin1.reviewSettings
        update
    }
    set win [::enginewin::reviewSettings 1]
    $win.nb select $win.nb.coach
    update
    return $win
}

# ------------------------------------------------------------ settings dialog --
puts "\n== settings dialog =="
set win [openCoach]
set w $win.nb.coach
check "the Coach tab is built" [winfo exists $w.content]

foreach p {none local ollama openai opencode gemini deepseek} {
    set ::auto_comment::provider $p
    if {[catch {::auto_comment::syncProviderSections $w} err]} {
        check "$p switches without a Tk error" 0 $err
        continue
    }
    update
    set expect [expr {$p eq "none" ? "note" : $p}]
    checkEq "$p shows its section" [visibleSections $w] [list $expect]
}

# the heading and the provider selector are always present
check "provider combo is always shown" [expr {[winfo ismapped $w.content.provider]}]
check "the dialog has a body below the selector" \
    [expr {[llength [visibleSections $w]] == 1}]

# switching through the combobox binding, not just by calling the proc: the
# widget carries the label, and selecting it stores the id
set ::auto_comment::provider none
::auto_comment::syncProviderCombo $w.content.provider
::auto_comment::syncProviderSections $w
update
checkEq "the combo shows the stored provider's label" \
    [$w.content.provider get] [::auto_comment::providerLabel none]
check "the labels are what the combo offers" \
    [expr {[$w.content.provider cget -values] eq [::auto_comment::providerLabels]}] \
    [$w.content.provider cget -values]
$w.content.provider set [::auto_comment::providerLabel opencode]
event generate $w.content.provider <<ComboboxSelected>>
update
checkEq "combobox event switches sections" [visibleSections $w] {opencode}
checkEq "and stores the id, not the label" $::auto_comment::provider opencode
check "opencode section has a key field" [expr {[winfo exists $w.content.opencode.key]}]
check "opencode section has a model field" [expr {[winfo exists $w.content.opencode.model]}]
check "opencode section offers models" \
    [expr {[llength [$w.content.opencode.model cget -values]] > 0}] \
    [$w.content.opencode.model cget -values]

# Ollama Cloud is a named channel, so the base URL is not something the user
# types: the section has a key and a model, and no endpoint field at all.
set ::auto_comment::provider ollama
::auto_comment::syncProviderSections $w
update
checkEq "ollama cloud shows its section" [visibleSections $w] {ollama}
check "ollama cloud has a key field" [expr {[winfo exists $w.content.ollama.key]}]
check "ollama cloud has no endpoint field to get wrong" \
    [expr {![winfo exists $w.content.ollama.url]}]
check "ollama cloud offers models" \
    [expr {[llength [$w.content.ollama.model cget -values]] > 0}] \
    [$w.content.ollama.model cget -values]

# ------------------------------------------- the two Ollama channels -----------------
# The stored ids are "local" and "ollama", which is the same product name twice.
# What tells a user which is the server on this machine and which is the hosted
# service is the combo label and the section: one asks for an endpoint and no
# key, the other asks for a key and has no endpoint to get wrong.
puts "\n== the two Ollama channels are told apart =="
set labels [$w.content.provider cget -values]
checkEq "seven labels, one per provider" [llength $labels] 7
check "the local channel is labelled local" \
    [expr {[lsearch -exact $labels {Ollama - local server}] >= 0}] $labels
check "the hosted channel is labelled Ollama Cloud" \
    [expr {[lsearch -exact $labels {Ollama Cloud (hosted)}] >= 0}] $labels
check "the two labels are different" \
    [expr {[lsearch -exact $labels {Ollama - local server}] \
        ne [lsearch -exact $labels {Ollama Cloud (hosted)}]}]

$w.content.provider set {Ollama Cloud (hosted)}
event generate $w.content.provider <<ComboboxSelected>>
update
checkEq "picking the cloud label stores ollama" $::auto_comment::provider ollama
checkEq "and shows the Ollama Cloud section" [visibleSections $w] {ollama}
check "the cloud section asks for a key" [expr {[winfo exists $w.content.ollama.key]}]
check "the cloud section has no endpoint field" \
    [expr {![winfo exists $w.content.ollama.url]}]

$w.content.provider set {Ollama - local server}
event generate $w.content.provider <<ComboboxSelected>>
update
checkEq "picking the local label stores local" $::auto_comment::provider local
checkEq "and shows the local section" [visibleSections $w] {local}
check "the local section asks for an endpoint" [expr {[winfo exists $w.content.local.url]}]
check "the local section asks for no key" [expr {![winfo exists $w.content.local.key]}]

# ------------------------------------------------- a failed Load Models ------
# The warning used to be parented to the main window. On Windows that activates
# it, and the Game Comment dialog is transient to it, so the settings dialog the
# user was typing in dropped behind the dialog it was opened from: "Load Models"
# looked like it threw the settings away. The box belongs to the dialog now.
puts "\n== a failed model list is one inline line, not a modal box =="
# The Load Models button is gone: the list fills itself and a failure is
# reported on the line under the model field, leaving the typed model alone.
set ::auto_comment::provider ollama
set ::auto_comment::ollamaKey "k"
set ::auto_comment::ollamaModel "typed-by-hand"
set ::env(STUB_CURL_BODY) ""
set ::boxes {}
set ::messages {}
set rc [::auto_comment::loadModels $w.content.ollama.model ollama]
update
check "the settings dialog is still open" [winfo exists $w]
checkEq "the failed fetch reports failure" $rc 0
check "no modal box was opened" [expr {[llength $::boxes] == 0}] $::boxes
check "the inline line names what it could not load" \
    [string match "*Could not load the model list from Ollama Cloud*" [$w.content.ollama.models cget -text]] \
    [$w.content.ollama.models cget -text]
check "and the URL it tried" \
    [string match {*https://ollama.com/api/tags*} [$w.content.ollama.models cget -text]] \
    [$w.content.ollama.models cget -text]
checkEq "the typed model is kept" $::auto_comment::ollamaModel "typed-by-hand"

puts "\n== the model list loads itself on open and on provider change =="
# Let any model-list timer scheduled by the dialog-opening provider changes
# above fire first, then count only the fetches this section asks for.
after 80 {set ::tick 1}
vwait ::tick
unset -nocomplain ::tick
update
set ::auto_comment::modelCache [dict create]
set ::auto_comment::modelInflight [dict create]
set ::auto_comment::provider openai
set ::auto_comment::openaiUrl "https://api.example.com"
set ::auto_comment::openaiKey "k"
set ::auto_comment::openaiModel ""
set ::env(STUB_CURL_BODY) \
    {{"object":"list","data":[{"id":"model-x"},{"id":"model-y"}]}}
set hits [curlHits]
::auto_comment::autoLoadModels $w openai
update
checkEq "the fetch is deferred so Loading models... can paint" \
    [expr {[curlHits] - $hits}] 0
proc waitHits {want} {
    # The stub logs its argv when it starts; the answer is applied only after
    # the child has printed and closed, so wait for the in-flight fetch to land.
    for {set i 0} {$i < 300} {incr i} {
        update
        if {[curlHits] >= $want && [dict size $::auto_comment::modelInflight] == 0} { break }
        unset -nocomplain ::tick
        after 10 {set ::tick 1}
        vwait ::tick
    }
    update
}
waitHits [expr {$hits + 1}]
checkEq "the model list was fetched once" [expr {[curlHits] - $hits}] 1
checkEq "the combo offers what the endpoint listed" \
    [$w.content.openai.model cget -values] {model-x model-y}
checkEq "an empty model field takes the first id" $::auto_comment::openaiModel "model-x"
checkEq "the inline line is cleared on success" [$w.content.openai.models cget -text] ""
::auto_comment::autoLoadModels $w openai
update
checkEq "the same endpoint is not fetched again in this dialog" \
    [expr {[curlHits] - $hits}] 1
set ::auto_comment::openaiUrl "https://api.example.com/v2"
::auto_comment::autoLoadModels $w openai
waitHits [expr {$hits + 2}]
checkEq "a changed endpoint is fetched" [expr {[curlHits] - $hits}] 2
set ::auto_comment::openaiUrl "https://api.example.com"
set ::auto_comment::openaiKey ""
set ::auto_comment::openaiUrl ""
::auto_comment::autoLoadModels $w openai
checkEq "no endpoint means no fetch" [expr {[curlHits] - $hits}] 2
checkEq "and the line says which is missing" [$w.content.openai.models cget -text] \
    "Enter an endpoint first to load the model list."
set ::auto_comment::openaiUrl "https://api.example.com"

# ------------------------------------------------------- staying on the screen --
# The switch resizes the window in place, so the position it already has is the
# one it grows from. A user who left the window near the bottom edge would lose
# the OK row below the screen, and on a small display the tallest section is
# already close to the usable height. Both are capped the way fitWindow caps a
# new dialog.
puts "\n== a switch near the bottom edge keeps the OK row on the screen =="
set scrH [winfo screenheight $win]
set scrW [winfo screenwidth $win]
wm geometry $win "[winfo width $win]x[winfo height $win]+40+[expr {$scrH - [winfo height $win] - 60}]"
update
check "the window starts out above the bottom edge" \
    [expr {[winfo rooty $win] + [winfo height $win] <= $scrH}] \
    "top [winfo rooty $win] height [winfo height $win] screen $scrH"

foreach p {opencode openai gemini none} {
    set ::auto_comment::provider $p
    ::auto_comment::syncProviderSections $w
    update
    set bottom [expr {[winfo rooty $win] + [winfo height $win]}]
    check "the $p switch keeps the window above the bottom edge" \
        [expr {$bottom <= $scrH - 40}] "bottom $bottom screen $scrH"
    check "the $p switch keeps the window inside the screen height" \
        [expr {[winfo height $win] <= $scrH - 80}] \
        "height [winfo height $win] screen $scrH"
    check "the $p switch keeps the window inside the screen width" \
        [expr {[winfo width $win] <= $scrW - 40}] \
        "width [winfo width $win] screen $scrW"
}
# and back to a middle position: the ordinary case must not be moved around
set ::auto_comment::provider none
::auto_comment::syncProviderSections $w
update
wm geometry $win "[winfo width $win]x[winfo height $win]+40+[expr {int(($scrH - [winfo height $win]) / 2)}]"
update
set before [winfo rooty $win]
set ::auto_comment::provider opencode
::auto_comment::syncProviderSections $w
update
checkEq "a switch that fits does not move the window" [winfo rooty $win] $before

# ------------------------------------ moving an existing setup to a channel --
# A user who has a Gemini key stored must be able to pick another provider
# without losing it: the provider list is the path, and the keys are per
# provider.
puts "\n== an existing Gemini setup can move to another channel =="
set ::auto_comment::provider gemini
set ::auto_comment::apiKey "stored-gemini-key"
set ::auto_comment::openaiKey ""
set ::auto_comment::openaiModel ""
::auto_comment::syncProviderSections $w
update
checkEq "it starts on the stored provider" [visibleSections $w] {gemini}

set ::auto_comment::provider openai
$w.content.provider set [::auto_comment::providerLabel openai]
event generate $w.content.provider <<ComboboxSelected>>
update
checkEq "picking openai shows the openai section" [visibleSections $w] {openai}

set ::auto_comment::openaiUrl "https://api.deepseek.com"
set ::auto_comment::openaiKey "new-key"
set ::auto_comment::openaiModel "glm-5.3-flash"
set ::savedCount 0
set ::saveResult 1
$win.b.ok invoke
update
check "the window closed" [expr {![winfo exists $win]}]
checkEq "the provider that was saved is the new one" $::auto_comment::provider openai
checkEq "the Gemini key is still there" $::auto_comment::apiKey {stored-gemini-key}
checkEq "the new channel kept its own key" $::auto_comment::openaiKey {new-key}

# ------------------------------------------------------ the new dialog layout --
puts "\n== request ceiling, idle timeout, effort and presets are in the dialog =="
# The previous section saved and closed the dialog; open a fresh one for the
# fields that live in it.
set win [openCoach]
set w $win.nb.coach
# The endpoint hint explains the endpoint entry above it, so it sits directly
# under that entry rather than at the bottom of the section.
set openaiPack [pack slaves $w.content.openai]
checkEq "the openai endpoint hint sits directly under the endpoint field" \
    [lindex $openaiPack [expr {[lsearch -exact $openaiPack $w.content.openai.url] + 1}]] \
    $w.content.openai.hint
set localPack [pack slaves $w.content.local]
checkEq "the local endpoint hint sits directly under the local URL field" \
    [lindex $localPack [expr {[lsearch -exact $localPack $w.content.local.url] + 1}]] \
    $w.content.local.hint
set ollamaPack [pack slaves $w.content.ollama]
checkEq "the ollama hint stays at the bottom of its section" \
    [lindex $ollamaPack end] $w.content.ollama.hint
set opencodePack [pack slaves $w.content.opencode]
checkEq "the opencode hint stays at the bottom of its section" \
    [lindex $opencodePack end] $w.content.opencode.hint
# Load Models is gone from every section; the model list fills itself.
foreach p {local ollama openai opencode gemini deepseek} {
    check "no Load Models button in the $p section" \
        [expr {![winfo exists $w.content.$p.load]}]
}
check "the preset row is built" \
    [expr {[winfo exists $w.content.presets.combo] \
        && [winfo exists $w.content.presets.save] \
        && [winfo exists $w.content.presets.update] \
        && [winfo exists $w.content.presets.delete]}]
check "the request ceiling and idle timeout fields are built" \
    [expr {[winfo exists $w.content.limits.ceiling] \
        && [winfo exists $w.content.limits.nolimit] \
        && [winfo exists $w.content.limits.idle]}]
check "the ceiling is No limit by default" \
    [expr {$::auto_comment::ceilingNoLimit == 1 && $::auto_comment::requestCeiling == 0}]
checkEq "the idle timeout shows its default" $::auto_comment::idleTimeout 5
checkEq "a ceiling above 3600 is refused" \
    [string match "*1 to 3600*" [::auto_comment::ceilingError 3601]] 1
checkEq "0 is accepted as no limit" [::auto_comment::ceilingError 0] ""
checkEq "a negative ceiling is refused" \
    [string match "*1 to 3600*" [::auto_comment::ceilingError -1]] 1
checkEq "a bad idle timeout is refused" \
    [string match "*0 to 1440*" [::auto_comment::idleError 1441]] 1
# Ticking No limit disables the seconds entry and stores 0.
set ::auto_comment::ceilingNoLimit 0
set ::auto_comment::requestCeiling 900
::auto_comment::toggleCeiling $w
checkEq "unticking No limit leaves the seconds entry editable" \
    [$w.content.limits.ceiling cget -state] normal
set ::auto_comment::ceilingNoLimit 1
::auto_comment::toggleCeiling $w
checkEq "ticking No limit disables it and stores 0" $::auto_comment::requestCeiling 0
checkEq "and the entry is disabled" [$w.content.limits.ceiling cget -state] disabled

# ------------------------------------------------------------ effort control --
puts "\n== reasoning effort adapts to each provider's mechanism =="
set ::auto_comment::provider openai
set ::auto_comment::openaiUrl "https://api.pgsgrove.com/v1"
set ::auto_comment::openaiModel "glm-5.3"
set ::auto_comment::reasoningEffort "model default"
::auto_comment::buildEffortField $w openai
update
check "the openai effort control is a combobox" \
    [expr {[winfo exists $w.content.openai.effortbox.control] \
        && [winfo class $w.content.openai.effortbox.control] eq "TCombobox"}]
set vals [$w.content.openai.effortbox.control cget -values]
checkEq "model default is the first choice" [lindex $vals 0] "model default"
check "the PGS glm family offers the measured efforts" \
    [expr {[lsearch -exact $vals medium] >= 0 && [lsearch -exact $vals low] >= 0}] $vals
# DeepSeek's values are its own; a value from another provider resets.
set ::auto_comment::reasoningEffort "medium"
set ::auto_comment::provider deepseek
set ::auto_comment::deepseekModel "deepseek-v4-pro"
::auto_comment::buildEffortField $w deepseek
update
checkEq "an effort another provider used resets to model default" \
    $::auto_comment::reasoningEffort "model default"
checkEq "deepseek offers none/low/high/max" \
    [$w.content.deepseek.effortbox.control cget -values] \
    {{model default} none low high max}
set ::auto_comment::reasoningEffort high
::auto_comment::buildEffortField $w deepseek
update
checkEq "a valid deepseek value is kept" $::auto_comment::reasoningEffort high
# Gemini 3 takes a level, Gemini 2.5 a budget, an older model shows no control.
set ::auto_comment::provider gemini
set ::auto_comment::model "gemini-3.6-flash"
set ::auto_comment::reasoningEffort "model default"
::auto_comment::buildEffortField $w gemini
update
checkEq "gemini 3 gets a thinking-level combobox" \
    [winfo class $w.content.gemini.effortbox.control] TCombobox
checkEq "with the model default first" \
    [lindex [$w.content.gemini.effortbox.control cget -values] 0] "model default"
set ::auto_comment::model "gemini-2.5-flash"
::auto_comment::buildEffortField $w gemini
update
checkEq "gemini 2.5 gets a thinking-budget entry" \
    [winfo class $w.content.gemini.effortbox.control] TEntry
set ::auto_comment::model "gemini-2.0-flash"
::auto_comment::buildEffortField $w gemini
update
checkEq "a gemini model with no thinking control shows no field" \
    [llength [winfo children $w.content.gemini.effortbox]] 0
set ::auto_comment::model "gemini-3.6-flash"
::auto_comment::buildEffortField $w gemini
update
checkEq "gemini 3 flash gets all four levels" \
    [$w.content.gemini.effortbox.control cget -values] \
    {{model default} MINIMAL LOW MEDIUM HIGH}
set ::auto_comment::model "gemini-3-pro-preview"
::auto_comment::modelChanged $w
update
checkEq "the effort choices follow the model to gemini 3 pro" \
    [$w.content.gemini.effortbox.control cget -values] {{model default} LOW HIGH}
set ::auto_comment::model "gemini-3.6-flash"
::auto_comment::modelChanged $w
update
checkEq "and back to gemini 3 flash" \
    [$w.content.gemini.effortbox.control cget -values] {{model default} MINIMAL LOW MEDIUM HIGH}
set ::auto_comment::provider openai
set ::auto_comment::openaiUrl "https://example.com"
set ::auto_comment::openaiModel "some-model"
::auto_comment::buildEffortField $w openai
update
checkEq "an unknown openai pair offers the three common names" \
    [$w.content.openai.effortbox.control cget -values] {{model default} low medium high}
checkEq "and its hint says the list is not a guarantee" \
    [$w.content.openai.effortbox.hint cget -text] \
    "This endpoint does not advertise its reasoning levels; these are common names, not a guaranteed list."
set ::auto_comment::openaiUrl "https://api.pgsgrove.com/v1"
set ::auto_comment::openaiModel "glm-5.3"
::auto_comment::modelChanged $w
update
checkEq "a PGS model offers the documented scale and says what the list is" \
    [list [$w.content.openai.effortbox.control cget -values] \
          [$w.content.openai.effortbox.hint cget -text]] \
    [list {{model default} none minimal low medium high xhigh max} \
          "Phoenix Grove documents reasoning_effort for its models; the accepted values vary by model, so these are the common names rather than a per-model list. A value a model does not accept can fail the request."]
set ::auto_comment::model "gemini-3.6-flash"

# ------------------------------------------------------------------- presets --
puts "\n== presets store the settings and never the key =="
catch { unset ::reviewopt(coach_presets) }
set ::auto_comment::provider openai
set ::auto_comment::openaiUrl "https://api.pgsgrove.com/v1"
set ::auto_comment::openaiModel "glm-5.3"
set ::auto_comment::openaiKey "do-not-store-this-key"
set ::auto_comment::reasoningEffort "medium"
set ::auto_comment::requestCeiling 900
set ::auto_comment::idleTimeout 7
checkEq "a preset saves under its name" [::auto_comment::presetSave "deep review"] "deep review"
set stored [dict get [::auto_comment::presetDict] "deep review"]
checkEq "the preset keeps provider, endpoint, model, effort and limits" \
    [list [dict get $stored provider] [dict get $stored endpoint] [dict get $stored model] \
          [dict get $stored effort] [dict get $stored ceiling] [dict get $stored idle] \
          [dict get $stored keyField]] \
    [list openai https://api.pgsgrove.com/v1 glm-5.3 medium 900 7 openaiKey]
check "the preset value never contains the key" \
    [expr {[string first "do-not-store-this-key" $::reviewopt(coach_presets)] < 0}] \
    $::reviewopt(coach_presets)
# Move every field, change the key by hand, then apply the preset.
set ::auto_comment::provider gemini
set ::auto_comment::model "gemini-2.5-flash"
set ::auto_comment::openaiUrl "https://other.example"
set ::auto_comment::openaiModel "other-model"
set ::auto_comment::openaiKey "another-key"
set ::auto_comment::reasoningEffort "model default"
set ::auto_comment::requestCeiling 0
set ::auto_comment::idleTimeout 5
checkEq "applying the preset succeeds" [::auto_comment::presetApply "deep review"] 1
checkEq "it restores the provider" $::auto_comment::provider openai
checkEq "the endpoint" $::auto_comment::openaiUrl "https://api.pgsgrove.com/v1"
checkEq "the model" $::auto_comment::openaiModel "glm-5.3"
checkEq "the reasoning effort" $::auto_comment::reasoningEffort medium
checkEq "the request ceiling" $::auto_comment::requestCeiling 900
checkEq "the idle timeout" $::auto_comment::idleTimeout 7
checkEq "the key in the field is untouched" $::auto_comment::openaiKey "another-key"
# Update replaces the stored set; Delete removes it.
set ::auto_comment::openaiModel "glm-5.3-new"
checkEq "updating a saved preset works" [::auto_comment::presetUpdate "deep review"] 1
checkEq "and stores the new value" \
    [dict get [dict get [::auto_comment::presetDict] "deep review"] model] "glm-5.3-new"
checkEq "updating an unknown name is refused" [::auto_comment::presetUpdate "nope"] 0
::auto_comment::refreshPresetCombo $w
check "the dropdown lists the saved preset" \
    [expr {[lsearch -exact [$w.content.presets.combo cget -values] "deep review"] >= 0}] \
    [$w.content.presets.combo cget -values]
set ::auto_comment::provider gemini
$w.content.presets.combo set "deep review"
event generate $w.content.presets.combo <<ComboboxSelected>>
update
checkEq "choosing a preset in the dropdown applies it" $::auto_comment::provider openai
checkEq "and the provider combo follows" \
    [$w.content.provider get] [::auto_comment::providerLabel openai]
checkEq "deleting a preset works" [::auto_comment::presetDelete "deep review"] 1
checkEq "and it is gone, leaving the built-in preset" [::auto_comment::presetNames] [list "Phoenix Grove"]
# A preset survives the options.dat round trip: the file writes one `set
# var [list value]` line, so the value's list form must read back identically.
::auto_comment::presetSave "round trip"
set savedLine "set ::reviewopt(coach_presets) [list $::reviewopt(coach_presets)]"
unset ::reviewopt(coach_presets)
eval $savedLine
checkEq "the preset round-trips through an options.dat line" \
    [dict get [dict get [::auto_comment::presetDict] "round trip"] model] "glm-5.3-new"
::auto_comment::presetDelete "round trip"

# The built-in Phoenix Grove preset: listed with the saved ones, fills the
# OpenAI-compatible channel for PGS, never touches a key, and leaves nothing in
# the saved store until the user saves an override under its name.
check "the built-in preset is offered" \
    [expr {[lsearch -exact [::auto_comment::presetNames] "Phoenix Grove"] >= 0}] \
    [::auto_comment::presetNames]
check "and nothing is written to the saved store for it" \
    [expr {![dict exists [::auto_comment::presetDict] "Phoenix Grove"]}]
set ::auto_comment::provider gemini
set ::auto_comment::model "gemini-2.5-flash"
set ::auto_comment::openaiUrl "https://other.example"
set ::auto_comment::openaiModel "other-model"
set ::auto_comment::openaiKey "keep-this-key"
set ::auto_comment::reasoningEffort high
set ::auto_comment::requestCeiling 900
set ::auto_comment::idleTimeout 9
checkEq "applying Phoenix Grove succeeds" [::auto_comment::presetApply "Phoenix Grove"] 1
checkEq "it selects the OpenAI-compatible channel" $::auto_comment::provider openai
checkEq "pointed at the Phoenix Grove API" $::auto_comment::openaiUrl "https://api.pgsgrove.com/v1"
checkEq "with its recommended model" $::auto_comment::openaiModel "glm-5.3"
checkEq "the model default effort" $::auto_comment::reasoningEffort "model default"
checkEq "no total ceiling" $::auto_comment::requestCeiling 0
checkEq "the 5 minute idle default" $::auto_comment::idleTimeout 5
checkEq "and the key already in the field is untouched" $::auto_comment::openaiKey "keep-this-key"
checkEq "the preset names the key field it uses" \
    [dict get [::auto_comment::presetLookup "Phoenix Grove"] keyField] openaiKey
::auto_comment::refreshPresetCombo $w
check "the dropdown lists it" \
    [expr {[lsearch -exact [$w.content.presets.combo cget -values] "Phoenix Grove"] >= 0}] \
    [$w.content.presets.combo cget -values]
# Saving under the built-in name overrides it; deleting the saved copy restores it.
set ::auto_comment::openaiModel "deepseek-v4.1-flash-1214"
checkEq "saving under the built-in name is allowed" [::auto_comment::presetSave "Phoenix Grove"] "Phoenix Grove"
checkEq "and shadows the built-in" \
    [dict get [::auto_comment::presetLookup "Phoenix Grove"] model] "deepseek-v4.1-flash-1214"
checkEq "which is still one entry" \
    [llength [lsearch -all -exact [::auto_comment::presetNames] "Phoenix Grove"]] 1
checkEq "deleting the saved override works" [::auto_comment::presetDelete "Phoenix Grove"] 1
checkEq "and the built-in is back" \
    [dict get [::auto_comment::presetLookup "Phoenix Grove"] model] "glm-5.3"
# Reset the fields the following sections reuse.
set ::auto_comment::provider openai
set ::auto_comment::openaiUrl "https://api.pgsgrove.com/v1"
set ::auto_comment::openaiModel "glm-5.3"
set ::auto_comment::openaiKey "do-not-store-this-key"
set ::auto_comment::reasoningEffort "medium"
set ::auto_comment::requestCeiling 900
set ::auto_comment::idleTimeout 7

# ---------------------------------------------------------------- saving ------
puts "\n== OK saves and closes =="
set win [openCoach]
set w $win.nb.coach
set ::auto_comment::provider opencode
set ::auto_comment::opencodeKey "secret"
set ::savedCount 0
set ::saveResult 1
$win.b.ok invoke
update
check "options.write ran" [expr {$::savedCount == 1}] "count $::savedCount"
check "the window closed" [expr {![winfo exists $win]}]

# A refused write must not take the typed key with it. options.write has
# already told the user, so the dialog adds nothing and stays open.
puts "\n== a failed save keeps the dialog and its values =="
set win [openCoach]
set w $win.nb.coach
set ::auto_comment::provider opencode
set ::auto_comment::opencodeKey "typed-but-unsaved"
set ::saveResult 0
set ::savedCount 0
set ::messages {}
$win.b.ok invoke
update
check "options.write was asked once" [expr {$::savedCount == 1}] "count $::savedCount"
check "the window stayed open" [winfo exists $win]
check "the key is still there" \
    [expr {$::auto_comment::opencodeKey eq "typed-but-unsaved"}] $::auto_comment::opencodeKey
check "no complaint was raised" [expr {[llength $::messages] == 0}] $::messages

# An unexpected error keeps it open too, and says why on the window's own line.
set ::saveResult "error"
set ::messages {}
$win.b.ok invoke
update
check "the window stayed open after an error" [winfo exists $win]
check "the reason is on the window's line" \
    [string match "*disk full*" $::enginewin::reviewwhy(1)] $::enginewin::reviewwhy(1)
check "and no modal box was opened" [expr {[llength $::messages] == 0}] $::messages
destroy $win

# ------------------------------- the dialog stays live while models load ------
# The dialog loads its model list on open and on a provider or endpoint change.
# A dialog that fetched on the Tk thread froze for the whole request with
# "Loading models..." on screen; here the curl on PATH takes its time.
puts "\n== the dialog stays live while a model list is in flight =="
set ::env(STUB_CURL_SLEEP) "3"
set ::env(STUB_CURL_BODY) \
    {{"object":"list","data":[{"id":"slow-a"},{"id":"slow-b"}]}}

set ::auto_comment::provider openai
set ::auto_comment::openaiUrl ""
set ::auto_comment::openaiKey ""
set ::auto_comment::openaiModel ""
set win [openCoach]
set w $win.nb.coach
set ::auto_comment::openaiUrl "http://slow.example"

set t0 [clock milliseconds]
::auto_comment::autoLoadModels $w openai
set openMs [expr {[clock milliseconds] - $t0}]
check "starting the fetch returns at once" [expr {$openMs < 500}] \
    "took ${openMs} ms"

# A timer fires while the 3 s request is still running: the event loop is free.
after 200 {set ::tick 1}
vwait ::tick
unset -nocomplain ::tick
set liveMs [expr {[clock milliseconds] - $t0}]
check "a timer fires while the fetch is in flight" [expr {$liveMs < 1500}] \
    "the event loop was held for ${liveMs} ms"
checkEq "the model list is not filled yet" \
    [$w.content.openai.model cget -values] ""
checkEq "the line still says Loading models..." \
    [$w.content.openai.models cget -text] \
    [::auto_comment::t CoachModelsLoading "Loading models..."]

# ... and the list lands once the stub answers.
proc waitApplied {combo ms} {
    set deadline [expr {[clock milliseconds] + $ms}]
    while {[clock milliseconds] < $deadline} {
        update
        if {[llength [$combo cget -values]] > 0} { return 1 }
        unset -nocomplain ::tick
        after 20 {set ::tick 1}
        vwait ::tick
    }
    return 0
}
check "the list arrives once the fetch finishes" \
    [waitApplied $w.content.openai.model 8000]
set totalMs [expr {[clock milliseconds] - $t0}]
check "the stub was really slow" [expr {$totalMs >= 2500}] "took ${totalMs} ms"
checkEq "the combo offers the endpoint's models" \
    [$w.content.openai.model cget -values] {slow-a slow-b}
check "the request bounded its connect" \
    [expr {[string first "--connect-timeout 4" \
        [lindex [split [string trim [curlSent]] "\n"] end]] >= 0}] \
    [lindex [split [string trim [curlSent]] "\n"] end]
destroy $win

# ------------------------ an answer for a closed dialog session is dropped ----
# The dialog's session cache is reset when it is reopened. A fetch from the
# previous session that answers afterwards must neither fill the new dialog nor
# land in its cache.
puts "\n== an answer for a closed dialog session is dropped =="
set ::env(STUB_CURL_SLEEP) "1"
set ::env(STUB_CURL_BODY) {{"object":"list","data":[{"id":"old-model"}]}}
set ::auto_comment::provider openai
set ::auto_comment::openaiUrl "https://old.example"
set ::auto_comment::openaiKey "k"
set ::auto_comment::openaiModel ""
set oldHits [curlHits]
set win [openCoach]
set w $win.nb.coach
set tStart [clock milliseconds]
proc waitHitsOnly {want} {
    for {set i 0} {$i < 300} {incr i} {
        update
        if {[curlHits] >= $want} { break }
        unset -nocomplain ::tick
        after 10 {set ::tick 1}
        vwait ::tick
    }
    update
}
# Wait until the on-open fetch has started, then close the dialog while the
# request is still in flight.
waitHitsOnly [expr {$oldHits + 1}]
destroy $win
update
set ::env(STUB_CURL_SLEEP) "0"
set ::env(STUB_CURL_BODY) {{"object":"list","data":[{"id":"new-model"}]}}
set ::auto_comment::openaiUrl "https://new.example"
set win [openCoach]
set w $win.nb.coach
check "the new session loads its own list" \
    [waitApplied $w.content.openai.model 8000]
checkEq "and is not filled from the old endpoint" \
    [$w.content.openai.model cget -values] {new-model}
# Let the old request answer after the new session exists.
for {set i 0} {$i < 200} {incr i} {
    if {[clock milliseconds] - $tStart >= 1300} { break }
    unset -nocomplain ::tick
    after 20 {set ::tick 1}
    vwait ::tick
}
update
checkEq "the old session's answer never reaches the new dialog" \
    [$w.content.openai.model cget -values] {new-model}
check "nor its cache" \
    [expr {[llength [dict keys $::auto_comment::modelCache]] == 1 \
        && [dict exists $::auto_comment::modelCache \
            [list openai "https://new.example" "k"]]}]
destroy $win
update

# ---------------------- the dialog stays live while /api/show is in flight ---
# The Ollama channels ask /api/show what thinking levels a model supports to
# build the effort control. That request ran as a blocking exec on the Tk
# thread: opening the settings dialog on a dead Ollama server froze it for the
# whole curl --max-time. It is now a child pipe read by fileevent, cached per
# URL and model, and the field is built when the answer lands.
puts "\n== the dialog stays live while /api/show is in flight =="
proc showLines {} {
    set out {}
    foreach line [split [curlSent] "\n"] {
        if {[string first "/show" $line] >= 0} { lappend out $line }
    }
    return $out
}
proc waitControl {box ms} {
    set deadline [expr {[clock milliseconds] + $ms}]
    while {[clock milliseconds] < $deadline} {
        update
        if {[winfo exists $box.control]} { return 1 }
        unset -nocomplain ::tick
        after 20 {set ::tick 1}
        vwait ::tick
    }
    update
    return 0
}
proc waitShowCache {base model ms} {
    set deadline [expr {[clock milliseconds] + $ms}]
    while {[clock milliseconds] < $deadline} {
        update
        if {[dict exists $::auto_comment::thinkingCache [list $base $model]]} { return 1 }
        unset -nocomplain ::tick
        after 20 {set ::tick 1}
        vwait ::tick
    }
    update
    return [expr {[dict exists $::auto_comment::thinkingCache [list $base $model]]}]
}
set ::auto_comment::thinkingCache [dict create]
set ::auto_comment::thinkingInflight [dict create]
set ::env(STUB_CURL_SLEEP) "3"
set ::env(STUB_CURL_BODY) \
    {{"thinking":{"values":["low","high"],"default":"high"}}}
set ::auto_comment::provider local
set ::auto_comment::localUrl "http://slow-ollama.example:11434"
set ::auto_comment::localModel "slow-model"
set ::auto_comment::reasoningEffort high
set showBefore [llength [showLines]]
set t0 [clock milliseconds]
set win [openCoach]
set w $win.nb.coach
set openMs [expr {[clock milliseconds] - $t0}]
set w $win.nb.coach
check "opening the dialog with a slow /api/show returns at once" \
    [expr {$openMs < 500}] "took ${openMs} ms"
checkEq "the saved effort is kept while the answer is pending" \
    $::auto_comment::reasoningEffort high
check "a request built while the answer is pending sends no think value" \
    [expr {![string match {*think*} [::auto_comment::chatBody "x" 50]]}] \
    [::auto_comment::chatBody "x" 50]
check "the dialog is up" [winfo exists $w]
checkEq "the effort field waits for the answer" \
    [llength [winfo children $w.content.local.effortbox]] 0
after 200 {set ::tick 1}
vwait ::tick
unset -nocomplain ::tick
set liveMs [expr {[clock milliseconds] - $t0}]
check "a timer fires while /api/show is in flight" [expr {$liveMs < 1500}] \
    "the event loop was held for ${liveMs} ms"
check "the effort field appears when the answer lands" \
    [waitControl $w.content.local.effortbox 8000]
set totalMs [expr {[clock milliseconds] - $t0}]
check "the stub was really slow" [expr {$totalMs >= 2500}] "took ${totalMs} ms"
checkEq "the effort combo offers the model's thinking levels" \
    [$w.content.local.effortbox.control cget -values] \
    {{model default} low high}
checkEq "the saved effort is kept when the answer lands" \
    $::auto_comment::reasoningEffort high
checkEq "and shows in the effort field" \
    [$w.content.local.effortbox.control get] high
check "a request after the answer sends the validated think value" \
    [string match {*"think":"high"*} [::auto_comment::chatBody "x" 50]] \
    [::auto_comment::chatBody "x" 50]
set show [lindex [showLines] end]
checkEq "one /api/show request was sent" \
    [expr {[llength [showLines]] - $showBefore}] 1
check "the /api/show request bounds its connect" \
    [expr {[string first "--connect-timeout 4" $show] >= 0}] $show
check "and posts to the server's /show" \
    [string match "*http://slow-ollama.example:11434/api/show*" $show] $show

# Switching away and back keeps the restored value, the way it did when the
# lookup answered in line.
set ::auto_comment::provider openai
set ::auto_comment::openaiUrl "https://api.pgsgrove.com/v1"
set ::auto_comment::openaiModel "glm-5.3"
::auto_comment::buildEffortField $w openai
update
checkEq "the restored effort survives switching to another provider" \
    $::auto_comment::reasoningEffort high
set ::auto_comment::provider local
::auto_comment::buildEffortField $w local
update
checkEq "and back to the Ollama channel" $::auto_comment::reasoningEffort high

# The answer is cached: a new dialog session builds the field with no request.
destroy $win
update
set ::env(STUB_CURL_SLEEP) "0"
set showBefore [llength [showLines]]
set win [openCoach]
set w $win.nb.coach
check "a cached answer builds the effort field at once" \
    [winfo exists $w.content.local.effortbox.control]
checkEq "without another /api/show request" \
    [expr {[llength [showLines]] - $showBefore}] 0

# A saved effort the model does not offer is dropped once the answer lands;
# while the answer is on its way the value is kept but no request sends it.
set ::auto_comment::localModel "narrow-model"
set ::auto_comment::reasoningEffort "max"
set ::env(STUB_CURL_SLEEP) "1"
set ::env(STUB_CURL_BODY) {{"thinking":{"values":["low","medium"],"default":"low"}}}
::auto_comment::modelChanged $w
checkEq "the saved effort is kept while the narrow model's answer is pending" \
    $::auto_comment::reasoningEffort "max"
check "and a request made then sends no think value" \
    [expr {![string match {*think*} [::auto_comment::chatBody "x" 50]]}] \
    [::auto_comment::chatBody "x" 50]
check "the narrow model's effort field appears when its answer lands" \
    [waitControl $w.content.local.effortbox 8000]
checkEq "an effort the model does not offer is dropped once the answer lands" \
    $::auto_comment::reasoningEffort "model default"
checkEq "and the field offers only the model's levels" \
    [$w.content.local.effortbox.control cget -values] \
    {{model default} low medium}

# F1: open on the Ollama channel with 'high', switch through the provider
# combobox to openai before the answer lands, let it land, switch back.
puts "\n== the saved effort survives a pending /api/show in either order =="
set ::auto_comment::localUrl "http://slow-ollama.example:11434"
set ::auto_comment::openaiUrl "https://api.pgsgrove.com/v1"
set ::auto_comment::openaiModel "glm-5.3"
set ::auto_comment::provider local
::auto_comment::syncProviderCombo $w.content.provider
::auto_comment::syncProviderSections $w
set ::auto_comment::localModel "switch-away-model"
set ::auto_comment::reasoningEffort high
set ::env(STUB_CURL_SLEEP) "2"
set ::env(STUB_CURL_BODY) {{"thinking":{"values":["low","high"],"default":"high"}}}
::auto_comment::buildEffortField $w local
update
checkEq "the saved effort is kept while the answer is pending" \
    $::auto_comment::reasoningEffort high
$w.content.provider set [::auto_comment::providerLabel openai]
event generate $w.content.provider <<ComboboxSelected>>
update
checkEq "switching to another provider keeps the pending channel's effort" \
    $::auto_comment::reasoningEffort high
check "the answer lands while openai is active" \
    [waitShowCache "http://slow-ollama.example:11434/api" "switch-away-model" 8000]
update
$w.content.provider set [::auto_comment::providerLabel local]
event generate $w.content.provider <<ComboboxSelected>>
update
checkEq "returning to the Ollama channel after the answer keeps the effort" \
    $::auto_comment::reasoningEffort high
checkEq "and its field shows it" \
    [$w.content.local.effortbox.control get] high
checkEq "among the model's levels" \
    [$w.content.local.effortbox.control cget -values] {{model default} low high}

# F2: the value belongs to openai; a visit to a pending Ollama channel and back
# before the answer lands must leave it intact.
set ::auto_comment::provider openai
set ::auto_comment::reasoningEffort high
::auto_comment::syncProviderCombo $w.content.provider
::auto_comment::syncProviderSections $w
::auto_comment::buildEffortField $w openai
update
set ::auto_comment::localModel "visit-back-model"
$w.content.provider set [::auto_comment::providerLabel local]
event generate $w.content.provider <<ComboboxSelected>>
update
checkEq "visiting a pending Ollama channel keeps the saved effort" \
    $::auto_comment::reasoningEffort high
checkEq "and shows no effort control yet" \
    [llength [winfo children $w.content.local.effortbox]] 0
$w.content.provider set [::auto_comment::providerLabel openai]
event generate $w.content.provider <<ComboboxSelected>>
update
checkEq "returning before the answer keeps the value on its provider" \
    $::auto_comment::reasoningEffort high
checkEq "with the openai field still showing it" \
    [$w.content.openai.effortbox.control get] high
check "the answer still lands while openai is active" \
    [waitShowCache "http://slow-ollama.example:11434/api" "visit-back-model" 8000]
update
checkEq "the late answer leaves the active provider's effort alone" \
    $::auto_comment::reasoningEffort high
checkEq "and its field unchanged" \
    [$w.content.openai.effortbox.control get] high
$w.content.provider set [::auto_comment::providerLabel local]
event generate $w.content.provider <<ComboboxSelected>>
update
checkEq "the cached answer offers the model's levels" \
    [$w.content.local.effortbox.control cget -values] {{model default} low high}
checkEq "and keeps the saved effort" \
    [$w.content.local.effortbox.control get] high

# F3: an answer that landed while another provider was active still drops a
# value the model does not offer once the Ollama channel is visited again.
set ::env(STUB_CURL_SLEEP) "1"
set ::env(STUB_CURL_BODY) {{"thinking":{"values":["low","medium"],"default":"low"}}}
set ::auto_comment::provider openai
set ::auto_comment::reasoningEffort high
::auto_comment::syncProviderCombo $w.content.provider
::auto_comment::syncProviderSections $w
::auto_comment::buildEffortField $w openai
update
set ::auto_comment::localModel "narrow-away-model"
$w.content.provider set [::auto_comment::providerLabel local]
event generate $w.content.provider <<ComboboxSelected>>
update
$w.content.provider set [::auto_comment::providerLabel openai]
event generate $w.content.provider <<ComboboxSelected>>
update
check "the narrow answer lands while openai is active" \
    [waitShowCache "http://slow-ollama.example:11434/api" "narrow-away-model" 8000]
update
checkEq "openai keeps its valid effort after the narrow answer" \
    $::auto_comment::reasoningEffort high
$w.content.provider set [::auto_comment::providerLabel local]
event generate $w.content.provider <<ComboboxSelected>>
update
checkEq "an effort the narrow model does not offer is dropped on return" \
    $::auto_comment::reasoningEffort "model default"
checkEq "and the field offers only the model's levels" \
    [$w.content.local.effortbox.control cget -values] \
    {{model default} low medium}

# One request per (URL, model): rebuilding the field while the request is in
# flight shares it instead of asking again, and the choices follow the model.
set ::auto_comment::localModel "second-model"
set ::env(STUB_CURL_SLEEP) "2"
set ::env(STUB_CURL_BODY) \
    {{"thinking":{"values":["low","medium","high","max"],"default":"medium"}}}
set showBefore [llength [showLines]]
::auto_comment::buildEffortField $w local
::auto_comment::buildEffortField $w local
::auto_comment::modelChanged $w
checkEq "the field is hidden while the new model's answer is in flight" \
    [llength [winfo children $w.content.local.effortbox]] 0
check "the new model's effort field appears when its answer lands" \
    [waitControl $w.content.local.effortbox 8000]
checkEq "one /api/show request served every rebuild" \
    [expr {[llength [showLines]] - $showBefore}] 1
checkEq "the choices are the new model's" \
    [$w.content.local.effortbox.control cget -values] \
    {{model default} low medium high max}

# A model the server reports without thinking metadata keeps the field hidden,
# the same as it did when the lookup answered in line.
set ::auto_comment::localModel "plain-model"
set ::env(STUB_CURL_SLEEP) "0"
set ::env(STUB_CURL_BODY) {{"capabilities":["completion"]}}
::auto_comment::modelChanged $w
checkEq "the old model's field is cleared while the new answer is pending" \
    [llength [winfo children $w.content.local.effortbox]] 0
for {set i 0} {$i < 300} {incr i} {
    update
    if {[dict exists $::auto_comment::thinkingCache \
            [list "http://slow-ollama.example:11434/api" "plain-model"]]} { break }
    unset -nocomplain ::tick
    after 10 {set ::tick 1}
    vwait ::tick
}
update
checkEq "a model without thinking metadata keeps the field hidden" \
    [llength [winfo children $w.content.local.effortbox]] 0

# Going back to a model whose answer is cached builds its field immediately.
set showBefore [llength [showLines]]
set ::auto_comment::localModel "second-model"
::auto_comment::buildEffortField $w local
update
checkEq "a cached model builds its field at once" \
    [winfo exists $w.content.local.effortbox.control] 1
checkEq "without another /api/show request" \
    [expr {[llength [showLines]] - $showBefore}] 0

# A failed /api/show still offers the free-text fallback with true/false.
set ::auto_comment::localModel "dead-model"
set ::env(STUB_CURL_FAIL_MATCH) "/show"
::auto_comment::modelChanged $w
check "a failed /api/show still shows the effort control" \
    [waitControl $w.content.local.effortbox 8000]
checkEq "with the true/false free-text fallback" \
    [$w.content.local.effortbox.control cget -values] \
    {{model default} true false}
set ::env(STUB_CURL_FAIL_MATCH) ""
destroy $win
update

# An unreachable endpoint (a blackholed host sleeps until curl's connect
# timeout): opening the dialog must return to the event loop in tens of
# milliseconds and let timers fire while the model list and /api/show hang.
puts "\n== an unreachable Ollama endpoint does not hold the dialog open =="
set ::auto_comment::thinkingCache [dict create]
set ::auto_comment::thinkingInflight [dict create]
set ::env(STUB_CURL_SLEEP) "2"
set ::env(STUB_CURL_BODY) ""
set ::auto_comment::provider local
set ::auto_comment::localUrl "http://10.255.255.1:11434"
set ::auto_comment::localModel "blackhole-model"
set t0 [clock milliseconds]
set win [openCoach]
set w $win.nb.coach
set openMs [expr {[clock milliseconds] - $t0}]
set w $win.nb.coach
check "opening against an unreachable endpoint returns in tens of ms" \
    [expr {$openMs < 250}] "took ${openMs} ms"
after 200 {set ::tick 1}
vwait ::tick
unset -nocomplain ::tick
set liveMs [expr {[clock milliseconds] - $t0}]
check "the event loop is live while the requests hang" \
    [expr {$liveMs < 1500}] "held for ${liveMs} ms"
checkEq "no effort control is shown while /api/show hangs" \
    [llength [winfo children $w.content.local.effortbox]] 0
destroy $win
update
set ::env(STUB_CURL_SLEEP) "0"

file delete -force $::curlBin

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
