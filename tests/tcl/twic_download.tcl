# Copyright (C) 2026 Tommaso Bergamasco
# SPDX-License-Identifier: GPL-2.0-or-later
#
# twic_download.tcl -- ::twic::downloadTWICWeek on an HTTP error.
#
#   tclsh tests/tcl/twic_download.tcl
#
# A stub curl on PATH stands in for the network. Real curl exits 22 and writes
# nothing when run with -f and the server answers 404/500; without -f it saves
# the error page as twic.zip. The stub does the same, and the checks assert the
# failure reaches the caller as an error that carries curl's reason (-S), and
# the error page is never extracted. Removing the temp dir is the caller's job
# (::twic::downloadWeek), not covered here.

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

set root [file normalize [file join [file dirname [info script]] .. ..]]
source [file join $root tcl tools twic.tcl]

set tmp [file join [expr {[info exists ::env(TMPDIR)] ? $::env(TMPDIR) : "/tmp"}] twic-download-test-[pid]]
file delete -force $tmp
file mkdir [file join $tmp bin] [file join $tmp work]
set ::twic::tempDir [file join $tmp work]

# Stub curl: parse -o and the -f/-s/-S flags (also bundled, as in -fsS),
# and behave like curl against a 404: with -f it writes nothing and exits 22,
# printing its reason only if -S is given or -s is not, as real curl does.
set stub [file join $tmp bin curl]
set fh [open $stub w]
puts $fh {#!/bin/sh
fail=0; silent=0; show=0; out=
while [ $# -gt 0 ]; do
  case "$1" in
    -o) out=$2; shift ;;
    --fail) fail=1 ;;
    --silent) silent=1 ;;
    --show-error) show=1 ;;
    --*) ;;
    -*)
      case "$1" in *f*) fail=1 ;; esac
      case "$1" in *s*) silent=1 ;; esac
      case "$1" in *S*) show=1 ;; esac ;;
  esac
  shift
done
if [ $fail = 1 ]; then
  if [ $show = 1 ] || [ $silent = 0 ]; then
    echo "curl: (22) The requested URL returned error: 404" >&2
  fi
  exit 22
fi
echo "<html>404 Not Found</html>" > "$out"
exit 0}
close $fh
file attributes $stub -permissions 0755
set ::env(PATH) "[file join $tmp bin]:$::env(PATH)"

set ::extracted 0
proc ::twic::extractZIP {zipfile weeknum} { set ::extracted 1 }

puts "\nHTTP 404 from curl"
set rc [catch {::twic::downloadTWICWeek 1}  err]
check "the download raises an error" $rc
check "the message names curl and the HTTP status" \
    [expr {[string match "curl download failed*404*" $err]}] $err
check "the (error page) archive is never extracted" [expr {!$::extracted}]

file delete -force $tmp
puts "\n$checks checks, $fails failures"
exit [expr {$fails > 0}]
