# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
# help_stack_page.tcl -- the help page that describes a view's stack.
#
#   xvfb-run -a ./scidCommunity tests/tcl/help_stack_page.tcl
#
# The page is data: one array entry of HTML-ish text per topic. This harness
# reads the page the application ships and holds it to what a reader needs from
# it - that the two pictures it shows are the pictures img/help holds, that the
# section the index points at is the section that is there, that the links in
# and out of it lead to sections that exist, and that the page is drawn to its
# end by the help viewer with the pictures embedded.
#
# It runs in the app because the pictures are loaded by the application's own
# start-up: a page naming an image that no file answers is drawn without it,
# and nothing says so.

set fails 0
set checks 0
proc check {label cond {detail ""}} {
    incr ::checks
    if {$cond} {
        puts "  ok   $label"
    } else {
        incr ::fails
        if {$detail eq {}} { puts "  FAIL $label" } else { puts "  FAIL $label -- $detail" }
    }
}
proc checkEq {label got want} {
    check $label [expr {$got eq $want}] "got '$got' want '$want'"
}

set root [file normalize [file join [file dirname [info script]] .. ..]]
source [file join $root tcl start.tcl]
set ::autoLoadBases {}

# The checks are about the words the reader meets, so the page is compared with
# its line breaks flattened: the source wraps to a column, and a phrase that
# crosses a line is still one phrase to the reader.
proc flat {text} { return [string trim [regsub -all {\s+} $text " "]] }

set page ""
if {[info exists ::helpText(Searches)]} { set page [flat $::helpText(Searches)] }
set stack ""
if {[regexp {<h3><name StackStrip>(.*?)<h3><name AllDatabases>} $page -> stack]} {
    set stack [flat $stack]
}

puts "\n== the section is there and the index points at it ==\n"
check "the Searches page holds the stack section" [expr {$stack ne ""}]
check "the topic index links to it" \
    [regexp {<a Searches StackStrip>} $::helpText(Index)] \
    [string range $::helpText(Index) 0 200]

puts "\n== the pictures it shows are the pictures the build ships ==\n"
set named [regexp -all -inline {<img (help_[A-Za-z0-9_-]+)>} $page]
check "the page shows two pictures" [expr {[llength $named] / 2 == 2}] $named
foreach {whole name} $named {
    set file [file join $root img help [string range $name 5 end].png]
    check "$name names a file" [file isfile $file] $file
    # The name is what the viewer looks for: start.tcl loads img/help/x.png as
    # help_x, so a picture that is not loaded is drawn as nothing at all.
    check "$name is loaded as an image" [expr {![catch {image type $name}]}] $name
}

puts "\n== a step's mark and what it does are described ==\n"
check "the three operators are named" \
    [expr {[string first "<b>AND</b>" $stack] >= 0 && \
        [string first "<b>OR</b>" $stack] >= 0 && \
        [string first "<b>IGNORE</b>" $stack] >= 0}]
check "the mark on a chip is described as faint and solid" \
    [expr {[string first "faint" $stack] >= 0 && [string first "solid" $stack] >= 0}]
check "a click on the mark inverts that step alone" \
    [expr {[string first "inverts that step" $stack] >= 0}]
check "a removal is not a control" \
    [expr {[string first "\u2296" $stack] >= 0 && [string first "not a control" $stack] >= 0}]

puts "\n== Negate stack says what it does to the chain and to removals ==\n"
check "Negate stack is named" [expr {[string first "<b>Negate stack</b>" $stack] >= 0}]
check "it inverts every search step and swaps the joins" \
    [expr {[string first "every search step is inverted and the joins are swapped" $stack] >= 0}]
check "it says the view shows what the stack left out" \
    [expr {[string first "left out" $stack] >= 0}]
check "it says removed games stay removed" \
    [expr {[string first "removed stay removed" $stack] >= 0}]
check "and that pressing it again puts the chain back" \
    [expr {[string first "again puts the chain back" $stack] >= 0}]

puts "\n== the search window's toggle is described where it is set ==\n"
check "the \u00ac Invert toggle is named" [expr {[string first "<b>\u00ac Invert</b>" $stack] >= 0}]
check "it applies to the search about to run and clears itself" \
    [expr {[string first "clears itself" $stack] >= 0}]
check "the filter section says the same" \
    [expr {[string first "<b>\u00ac Invert</b>" $page] >= 0 && \
        [string first "clears itself" [string range $page 0 \
            [expr {[string first "StackStrip" $page] - 1}]]] >= 0}]

puts "\n== the links in and out of the section lead somewhere ==\n"
foreach {target} {{Searches Filter} {Searches StackStrip}} {
    lassign $target pagename section
    set ok 1
    if {![info exists ::helpText($pagename)]} {
        set ok 0
    } elseif {[string first "<name $section>" $::helpText($pagename)] < 0} {
        set ok 0
    }
    check "a $pagename $section link lands on a section" $ok
}

puts "\n== the way out of a window whose controls do not fit is documented ==\n"
# The menu item that forgets every saved window size is the reader's only
# recourse when a window comes back with controls off the edge; the Options page
# is where they will look for it.
# The menu items are described on the Menus page, under Options.
set menuPage ""
catch { set menuPage $::helpText(Menus) }
check "the Menus page exists" [expr {$menuPage ne ""}]
set optionsPage $menuPage
check "and names the reset" \
    [expr {[string first "Reset Window Geometry" $optionsPage] >= 0}]
check "and says what it does" \
    [expr {[string first "puts the open ones back to the size" $optionsPage] >= 0}]

puts "\n== the viewer draws the page to its end, pictures inside ==\n"
toplevel .t
text .t.text -wrap word
pack .t.text -fill both -expand 1
::htext::init .t.text
set rc [catch {::htext::display .t.text $page} msg]
check "the page is drawn without raising" [expr {!$rc}] $msg
set shown [string trim [.t.text get 1.0 end]]
check "the page reaches its last line" \
    [string match "*(Updated: scidCommunity*" [string range $shown end-120 end]] \
    [string range $shown end-120 end]
check "the first picture is embedded" [winfo exists .t.text.help_stack-strip]
check "the second picture is embedded" [winfo exists .t.text.help_edit-stack]
# A picture the viewer could not load is skipped without a word, so the line
# after each of them is what proves the page went past it.
check "the text after the strip picture is drawn" \
    [expr {[string first "Every search carries a" $shown] >= 0}]
check "the text after the dialog picture is drawn" \
    [expr {[string first "The dialog lists the chain" $shown] >= 0}]
destroy .t

puts "\n$checks checks, $fails failures"
exit [expr {$fails > 0}]
