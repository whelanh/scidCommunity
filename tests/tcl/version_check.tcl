# Copyright (C) 2026 scidCommunity contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# version_check.tcl -- a build without release tags still gets a version.
#
#   tclsh tests/tcl/version_check.tcl
#
# The version comes from "git describe --tags --always". In a clone without
# release tags (a shallow clone, a CI checkout) that prints a bare commit hash.
# The hash used to become the application's version, tcl/start.tcl could not
# take a major.minor from it, and the comparison that follows failed on an
# unset variable: the app exited at startup with no window and no message.
#
# Two procedures guard that, one on each side:
#
#   versionFromGitDescribe (configure)   -- a hash is not taken as a version;
#   scidVersionShortOf (tcl/start.tcl)   -- a version with no major.minor is
#                                           "", which start.tcl treats as a
#                                           mismatch and reports in its box.
#
# Neither file can be sourced on its own (configure writes the Makefile and
# start.tcl starts the application), so the procedures are lifted out by name.
# A rename or a move fails the extraction loudly rather than passing silently.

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

# --------------------------------------------------------------- extraction --
set root [file normalize [file join [file dirname [info script]] .. ..]]

# Evaluate the one procedure whose definition line is $header in $path.
proc lift {path header} {
    set fh [open $path r]
    set lines [split [read $fh] "\n"]
    close $fh
    set start [lsearch -exact $lines $header]
    if {$start < 0} {
        puts "FAIL cannot find '$header' in $path"
        exit 1
    }
    set text ""
    for {set i $start} {$i < [llength $lines]} {incr i} {
        append text [lindex $lines $i] "\n"
        if {[info complete $text]} break
    }
    uplevel #0 $text
}

lift [file join $root configure] "proc versionFromGitDescribe {describe} {"
lift [file join $root tcl start.tcl] "proc scidVersionShortOf {version} {"
check "versionFromGitDescribe was extracted" [expr {[llength [info procs versionFromGitDescribe]] == 1}]
check "scidVersionShortOf was extracted" [expr {[llength [info procs scidVersionShortOf]] == 1}]

# ------------------------------------------------------------------ configure --
puts "\n== git describe output that carries a version =="
checkEq "a release tag" [versionFromGitDescribe v5.1.4.88] 5.1.4.88
checkEq "commits after a tag" [versionFromGitDescribe v5.1.4.88-39-gd81d94a2] 5.1.4.88-39-gd81d94a2
checkEq "a dirty tree after a tag" [versionFromGitDescribe v5.1.4.88-39-gd81d94a2-dirty] 5.1.4.88-39-gd81d94a2-dirty
checkEq "a tag without the leading v" [versionFromGitDescribe 5.1.1] 5.1.1

puts "\n== git describe output from a clone without tags =="
checkEq "a bare commit hash" [versionFromGitDescribe d81d94a] {}
checkEq "a bare hash on a dirty tree" [versionFromGitDescribe d81d94a-dirty] {}
checkEq "a hash made of digits only" [versionFromGitDescribe 1234567] {}
checkEq "a hash that starts with v" [versionFromGitDescribe v1d94a2] {}
checkEq "no output" [versionFromGitDescribe {}] {}

# ------------------------------------------------------------------ start.tcl --
puts "\n== major.minor of a version =="
checkEq "a release" [scidVersionShortOf 5.1.4.88] 5.1
checkEq "commits after a release" [scidVersionShortOf 5.1.4.88-39-gd81d94a2] 5.1
checkEq "the built-in default" [scidVersionShortOf 5.1.1] 5.1
checkEq "two digits in the minor" [scidVersionShortOf 5.10.2] 5.10

puts "\n== a version with no major.minor =="
checkEq "a bare commit hash" [scidVersionShortOf d81d94a] {}
checkEq "a hash made of digits only" [scidVersionShortOf 1234567] {}
checkEq "an empty version" [scidVersionShortOf {}] {}

puts "\n== the two sides agree =="
foreach describe {v5.1.4.88 v5.1.4.88-39-gd81d94a2 5.1.1} {
    check "'$describe' gives a version start.tcl can compare" \
            [expr {[scidVersionShortOf [versionFromGitDescribe $describe]] ne ""}]
}

puts "\n$checks checks, $fails failures"
exit [expr {$fails ? 1 : 0}]
