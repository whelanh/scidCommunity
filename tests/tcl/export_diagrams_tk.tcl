# Copyright (C) 2026 Hugh Whelan
# SPDX-License-Identifier: GPL-2.0-or-later
#
# export_diagrams_tk.tcl -- the export dialog's Diagrams switch, under real Tk.
#
#   wish tests/tcl/export_diagrams_tk.tcl
#   xvfb-run -a wish tests/tcl/export_diagrams_tk.tcl   (no display)
#
# The switch is two things at once: a checkbutton in exportOptions, and an
# argument to the export command that exportGames builds. Both live in
# tcl/end.tcl, which cannot be sourced on its own (it wants a database, a board
# and the whole application), so the two procedures are lifted out by name -
# the same way options_write.tcl lifts options.finishWrite - and a missing or
# renamed proc fails loudly instead of passing silently.
#
# What is asserted here is the wiring, not the PGN text: that a plain-PGN export
# carries -diagrams with the switch's value, that the HTML export's command line
# is exactly the one it was before the switch existed, and that the switch is
# offered for PGN only and starts off.

set fails 0
set checks 0
fconfigure stdout -buffering none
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

# --------------------------------------------------------------- extraction --
set root [file normalize [file join [file dirname [info script]] .. ..]]
set src [file join $root tcl end.tcl]
set fh [open $src r]
set lines [split [read $fh] "\n"]
close $fh

# extractProc: the body of one procedure, read to its closing brace. A rename or
# a move fails the lsearch rather than leaving an empty proc behind.
proc extractProc {lines name} {
    set start [lsearch -regexp $lines "^proc $name ."]
    if {$start < 0} { return "" }
    set text ""
    for {set i $start} {$i < [llength $lines]} {incr i} {
        append text [lindex $lines $i] "\n"
        if {[info complete $text]} break
    }
    return $text
}

foreach name {exportOptions exportGames} {
    set text [extractProc $lines $name]
    check "$name was extracted from tcl/end.tcl" [expr {$text ne ""}]
    if {$text ne ""} { eval $text }
}

# --------------------------------------------------------------- environment --
proc tr {tag args} {
    if {[info exists ::tr($tag)]} { return $::tr($tag) }
    return $tag
}
array set ::tr {
    Diagram        Diagram
    Cancel         Cancel
    OptionsExport  {Export Options}
    AddToExistingFile {Add to an existing file}
    ExportComments {Comments}
    ExportStripMarks {Strip marks}
    IndentComments {Indent comments}
    ExportVariations {Variations}
    IndentVariations {Indent variations}
    ExportColumnStyle {Column style}
    ExportSymbolStyle {Symbol style}
    ConvertNullMove {Convert null moves}
    ExportNagComments {Symbols as comments}
    OptionsExportEol {Line endings}
    OptionsExportEolNative {Native}
}
namespace eval ::win {}
proc ::win::createDialog {w} { toplevel $w }
proc packbuttons {side args} { eval pack $args -side $side -padx 5 -pady 3 }
proc dialogbutton {w args} {
    set retval [eval ttk::button $w $args]
    return $retval
}
proc helpWindow {args} {}
proc progressWindow {args} {}
proc closeProgressWindow {} {}
proc openURL {url} {}
proc tk_messageBox {args} { lappend ::boxes $args ; return ok }
set ::initialDir(base) .
set ::initialDir(html) .
set ::scidShareDir [file join $root tcl]
namespace eval ::pgn {}
set ::pgn::moveNumberSpaces 0
set exportStartFile(PGN) {}
set exportEndFile(PGN) {}
set exportStartFile(HTML) {<html>}
set exportEndFile(HTML) {</html>}
array set exportFlags {
    append 0 comments 1 indentc 0 vars 1 indentv 0 column 0 symbols 0
    htmldiag 0 stripMarks 0 convertNullMoves 0 diagrams 0 nagComments 0
    eol native
}

# awaitDialog: run a script once a window exists. exportOptions blocks in tkwait,
# and tkwait serves the event loop, so an after callback can press its buttons.
proc awaitDialog {w script} {
    if {[winfo exists $w]} { uplevel #0 $script ; return }
    after 20 [list awaitDialog $w $script]
}

wm withdraw .

# ------------------------------------------------------------ the PGN dialog --
puts "\nthe plain-PGN export dialog"
set ::diagSeen 0
set ::diagLabel ""
set ::diagInitial ""
set ::nagSeen 0
set ::nagInitial ""
awaitDialog .exportFlagsWin {
    set ::nagSeen [winfo exists .exportFlagsWin.o.nagComments]
    if {$::nagSeen} {
        set ::nagInitial [.exportFlagsWin.o.nagComments instate selected]
    }
    set ::diagSeen [winfo exists .exportFlagsWin.o.diagrams]
    if {$::diagSeen} {
        set ::diagLabel [.exportFlagsWin.o.diagrams cget -text]
        set ::diagInitial [.exportFlagsWin.o.diagrams instate selected]
        .exportFlagsWin.o.diagrams invoke
    }
    .exportFlagsWin.b.ok invoke
}
checkEq "exportOptions returns 1 when OK is pressed" [exportOptions PGN] 1
check "the dialog offers a Diagrams checkbox" $::diagSeen
checkEq "its label is the Diagram translation key" $::diagLabel $::tr(Diagram)
checkEq "it starts unchecked when the setting is off" $::diagInitial 0
checkEq "pressing it stores the setting as 1" $exportFlags(diagrams) 1
check "the dialog offers the symbols-as-comments checkbox" $::nagSeen
checkEq "which starts unchecked when its setting is off" $::nagInitial 0

set exportFlags(diagrams) 0
awaitDialog .exportFlagsWin {
    .exportFlagsWin.o.diagrams invoke
    .exportFlagsWin.o.diagrams invoke
    .exportFlagsWin.b.ok invoke
}
checkEq "pressing it twice again stores 0" [exportOptions PGN] 1
checkEq "and the setting is off" $exportFlags(diagrams) 0

# ----------------------------------------------------------- the HTML dialog --
puts "\nthe HTML export dialog"
set ::htmlDiag 1
set ::htmlNull 1
awaitDialog .exportFlagsWin {
    set ::htmlDiag [winfo exists .exportFlagsWin.o.diagrams]
    set ::htmlNull [winfo exists .exportFlagsWin.o.nullMoves]
    .exportFlagsWin.b.ok invoke
}
checkEq "exportOptions returns 1 for HTML" [exportOptions HTML] 1
checkEq "no Diagrams switch is offered for HTML" $::htmlDiag 0
checkEq "nor the PGN null-move switch" $::htmlNull 0

# ------------------------------------------------------ what exportGames runs --
puts "\nwhat exportGames passes to sc_base export"
# The dialog itself was exercised above; here only the command exportGames builds
# is under test, so it answers without building widgets.
rename exportOptions ::exportOptionsDialog
proc exportOptions {exportType} { return 1 }
proc sc_filter {args} { return 1 }
proc sc_info {args} { lappend ::infoArgs $args }
proc sc_base {args} { lappend ::baseArgs $args ; return {} }
set ::tmpdir [expr {[info exists ::env(TMPDIR)] ? $::env(TMPDIR) : "/tmp"}]
proc tk_getSaveFile {args} { return [file join $::tmpdir "export-test.pgn"] }
namespace eval ::html {}
proc ::html::copyDirMerge {args} {}
proc ::html::htmlSourceDir {} { return /nonexistent }
proc ::html::exportCurrentFilter {args} {}
set ::baseArgs {}

# The option the dialog offers has to reach the command, with its value.
set exportFlags(diagrams) 1
exportGames current PGN
set pgnArgs [lindex $::baseArgs end]
checkEq "the PGN export runs once" [llength $::baseArgs] 1
checkEq "-diagrams is passed" [lsearch -exact $pgnArgs -diagrams] \
    [expr {[llength $pgnArgs] - 2}]
checkEq "with the switch's value" [lindex $pgnArgs end] 1
# The release line's -eol rides between the null-move option and the tail; the
# Diagrams switch is still the last thing the command line carries.
checkEq "after -convertNullMoves, -eol and -nagComments" \
    [lrange $pgnArgs end-5 end] [list -eol native -nagComments 0 -diagrams 1]
checkEq "and -convertNullMoves comes before both" \
    [lsearch -exact $pgnArgs -convertNullMoves] \
    [expr {[lsearch -exact $pgnArgs -eol] - 2}]

set ::baseArgs {}
set exportFlags(nagComments) 1
exportGames current PGN
checkEq "the symbols-as-comments switch passes -nagComments 1" \
    [lrange [lindex $::baseArgs end] end-3 end-2] [list -nagComments 1]
set exportFlags(nagComments) 0

set ::baseArgs {}
set exportFlags(diagrams) 0
exportGames filter PGN
set pgnOff [lindex $::baseArgs end]
checkEq "switching it off passes -diagrams 0" [lrange $pgnOff end-1 end] \
    [list -diagrams 0]

# HTML: the command line must carry no -diagrams, and nothing the switch added.
set ::baseArgs {}
set exportFlags(diagrams) 1
exportGames current HTML
set htmlArgs [lindex $::baseArgs end]
checkEq "-diagrams is not passed for HTML" [lsearch -exact $htmlArgs -diagrams] -1
checkEq "nor -nagComments" [lsearch -exact $htmlArgs -nagComments] -1
checkEq "the HTML command line is unchanged by the switch" $htmlArgs [list \
    export current HTML [file join $::tmpdir "export-test.pgn"] \
    -append 0 -starttext {<html>} -endtext {</html>} \
    -comments 1 -variations 1 -space 0 -symbols 0 -indentC 0 -indentV 0 \
    -column 0 -noMarkCodes 0 -convertNullMoves 0 -eol native]

# A cancelled dialog exports nothing.
set ::baseArgs {}
proc exportOptions {exportType} { return 0 }
exportGames current PGN
checkEq "a cancelled dialog runs no export" [llength $::baseArgs] 0
rename exportOptions {}
rename ::exportOptionsDialog exportOptions

# ------------------------------------------------------------ the defaults ----
# The setting lives in tcl/options.tcl: off by default, and in the list that is
# written back, or it would not survive a restart.
puts "\nwhere the setting is kept"
set fh [open [file join $root tcl options.tcl] r]
set optionsText [read $fh]
close $fh
check "exportFlags(diagrams) defaults to 0" \
    [regexp {set exportFlags\(diagrams\) 0} $optionsText]
check "and is in the options written at shutdown" \
    [regexp {exportFlags\(diagrams\) \\\n} $optionsText]
check "exportFlags(nagComments) defaults to 0" \
    [regexp {set exportFlags\(nagComments\) 0} $optionsText]
check "and is in the options written at shutdown" \
    [regexp {exportFlags\(nagComments\) exportFlags\(diagrams\)} $optionsText]

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
