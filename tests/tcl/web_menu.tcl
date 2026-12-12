# SPDX-License-Identifier: GPL-2.0-or-later
#
# web_menu.tcl -- Windows > Web Interface (tcl/windows/webserver.tcl), run by
# the binary, against the real scid-web installed beside it:
#
#   ./scidCommunity tests/tcl/web_menu.tcl
#   xvfb-run -a ./scidCommunity tests/tcl/web_menu.tcl   (no display)
#
# The build must include scid-web (cmake -DBUILD_WEB_UI=ON), as the packages
# do. Checks the folders and command line it is given, that the page opens in
# the browser once scid-web listens (and again on a second pick, without a
# second server), the note about databases open in both, that Stop ends it,
# and the messages for a port in use and a missing scid-web.

set root [file normalize [file join [file dirname [info script]] .. ..]]
source [file join $root tcl start.tcl]
set ::autoLoadBases {}
package require http

set ::checks 0
set ::fails 0
proc check {label got expected} {
    incr ::checks
    if {$got ne $expected} {
        incr ::fails
        puts "  FAIL $label: expected '$expected', got '$got'"
    } else {
        puts "  ok   $label"
    }
}

# The browser and the message boxes are recorded instead of shown.
set ::opened {}
rename openURL _realOpenURL
proc openURL {url} { lappend ::opened $url }
set ::messages {}
rename tk_messageBox _realMessageBox
proc tk_messageBox {args} { lappend ::messages [dict get $args -message]; return ok }

proc waitFor {script {ms 15000}} {
    set deadline [expr {[clock milliseconds] + $ms}]
    while {![uplevel #0 $script] && [clock milliseconds] < $deadline} {
        after 50 {set ::tick 1}
        vwait ::tick
    }
    return [uplevel #0 $script]
}
proc healthCode {port} {
    if {[catch {set tok [::http::geturl http://127.0.0.1:$port/api/v1/health -timeout 2000]}]} {
        return none
    }
    set code [::http::ncode $tok]
    ::http::cleanup $tok
    return $code
}

namespace eval ::windows::webserver {}
set exe [::windows::webserver::executable]
check "scid-web is found beside the scidCommunity program" \
    [file dirname $exe] [file normalize $::scidExeDir]

# Folders: the bases folder and the recent databases' folders, each once,
# only those that exist.
set dir [file normalize [file join [pwd] web-menu-fixture]]
file delete -force $dir
file mkdir [file join $dir bases] [file join $dir recent]
set ::scidBasesDir [file join $dir bases]
set b [sc_base create SCID5 [file join $dir bases mine.si5]]
sc_base import $b [file join $root tests tcl search_moves.pgn]
sc_base close $b
set ::recentFiles(data) [list [file join $dir recent a.si5] [file join $dir bases mine.si5] \
                             [file join $dir gone b.si5]]
lappend ::recentFiles(data) [file join [file normalize ~] c.si5]
check "the bases folder and recent folders, each once, that exist, not home" \
    [::windows::webserver::databaseFolders] \
    [list [file join $dir bases] [file join $dir recent]]
set cmd [::windows::webserver::command $exe]
check "scid-web stops with scidCommunity (--stop-with-stdin)" \
    [expr {"--stop-with-stdin" in $cmd}] 1
check "the folders end the command line" [lrange $cmd end-1 end] \
    [list [file join $dir bases] [file join $dir recent]]

# A port no other test uses.
set port 8797
set ::windows::webserver::port $port
set stopIndex $::menuWebStop
check "Stop is disabled before the start" \
    [.menu.windows entrycget $stopIndex -state] disabled

# A database open here: the note says how it behaves in the browser, once.
set base [sc_base open SCID5 [file join $dir bases mine.si5]]
::windows::webserver::open
check "the page opens in the browser once scid-web listens" \
    [waitFor {expr {[llength $::opened] == 1}}] 1
check "at its address" [lindex $::opened 0] "http://127.0.0.1:$port/"
check "the server answers" [healthCode $port] 200
check "Stop is enabled while it runs" [.menu.windows entrycget $stopIndex -state] normal
set expectedNote [expr {$::windowsOS ? $::tr(WebInterfaceOpenBasesWin) : $::tr(WebInterfaceOpenBases)}]
check "a note about the database open here" $::messages [list $expectedNote]

::windows::webserver::open
check "a second pick opens the page again" [llength $::opened] 2
check "without a second server or a second note" [llength $::messages] 1
sc_base close $base

::windows::webserver::stop
::windows::webserver::open
check "a pick while it stops opens nothing" [llength $::opened] 2
check "Stop ends it" [waitFor {expr {![::windows::webserver::isRunning]}}] 1
check "and frees the port" [waitFor {expr {[healthCode $port] eq "none"}} 5000] 1
check "Stop is disabled again" [.menu.windows entrycget $stopIndex -state] disabled
check "and Stop shows no message" [llength $::messages] 1

# The port in use: scid-web's own explanation is shown.
set ::messages {}
set blocker [socket -server {apply {{c a p} {close $c}}} -myaddr 127.0.0.1 $port]
::windows::webserver::open
check "a port in use is reported" [waitFor {expr {[llength $::messages] == 1}}] 1
check "with scid-web's reason" \
    [string match "$::tr(WebInterfaceFailed)*port is in use*" [lindex $::messages 0]] 1
check "and nothing is left running" [::windows::webserver::isRunning] 0
close $blocker

# No scid-web in this installation.
set ::messages {}
rename ::windows::webserver::executable _realExecutable
proc ::windows::webserver::executable {} { return "" }
::windows::webserver::open
check "a missing scid-web is explained" $::messages [list $::tr(WebInterfaceMissing)]
rename ::windows::webserver::executable {}
rename _realExecutable ::windows::webserver::executable

file delete -force $dir
puts "\n$::checks checks, $::fails failures"
exit [expr {$::fails ? 1 : 0}]
