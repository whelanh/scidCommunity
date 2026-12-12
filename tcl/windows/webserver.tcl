# webserver.tcl: part of Scid
# Copyright (C) 2026
#
# Windows > Web Interface: starts scid-web, the browser interface installed
# beside the scidCommunity program, and opens it in the web browser.
#
# scid-web runs as a child of scidCommunity, on a pipe. It is started with
# --stop-with-stdin, so it stops when that pipe closes: when the user picks
# Windows > Stop Web Interface, and when scidCommunity ends for any reason,
# a crash included (the system closes the pipe then).
#
# It serves the bases folder (the one the database selector lists) and the
# folders of the recently opened databases, with the books folder and ECO
# file set in the options.

namespace eval ::windows::webserver {
    # The pipe to the running scid-web, or "" when it is not running.
    variable chan ""

    # The address it serves once it has said it is listening, else "".
    variable url ""

    # What it printed before it was listening (shown if it fails to start).
    variable output ""

    # True from Stop until scid-web's output ends.
    variable stopping 0

    # Whether the note about databases open in both has been shown.
    variable notedOpenBases 0

    # The port it is started on (scid-web's default).
    variable port 8780
}

# ::windows::webserver::executable --
#   The scid-web program for this installation: beside the scidCommunity
#   program in every package (and in a source build made with BUILD_WEB_UI),
#   else on PATH. "" when there is none.
proc ::windows::webserver::executable {} {
    set name scid-web
    if {$::windowsOS} { append name .exe }
    set beside [file join $::scidExeDir $name]
    if {[file executable $beside]} { return $beside }
    set onPath [auto_execok scid-web]
    if {$onPath ne ""} { return [lindex $onPath 0] }
    return ""
}

# ::windows::webserver::databaseFolders --
#   The folders scid-web may open databases from: the bases folder and the
#   folders of the recently used databases that still exist, each once. The
#   home folder and a drive's root are left out (a database saved straight
#   into one would have scid-web scan all of it); scid-web looks four levels
#   of subfolders deep in the rest.
proc ::windows::webserver::databaseFolders {} {
    set folders {}
    set home [file normalize ~]
    set candidates [list $::scidBasesDir]
    if {[info exists ::recentFiles(data)]} {
        foreach f $::recentFiles(data) { lappend candidates [file dirname $f] }
    }
    foreach dir $candidates {
        if {$dir eq "" || ![file isdirectory $dir]} { continue }
        set dir [file normalize $dir]
        if {$dir eq $home || [file dirname $dir] eq $dir} { continue }
        if {$dir ni $folders} { lappend folders $dir }
    }
    return $folders
}

# ::windows::webserver::command --
#   The command line that starts scid-web (the program first).
proc ::windows::webserver::command {exe} {
    variable port
    set cmd [list $exe --port $port --stop-with-stdin]
    if {[file isdirectory $::scidBooksDir]} {
        lappend cmd --book-dir [file normalize $::scidBooksDir]
    }
    if {[file isfile $::ecoFile]} {
        lappend cmd --eco-file [file normalize $::ecoFile]
    }
    return [concat $cmd [databaseFolders]]
}

# ::windows::webserver::open --
#   Windows > Web Interface: start scid-web, or, when it is already running,
#   open its page in the browser again.
proc ::windows::webserver::open {} {
    variable chan
    variable url
    variable output
    if {$chan ne ""} {
        if {$url ne ""} { openURL $url }
        return
    }
    set exe [executable]
    if {$exe eq ""} {
        tk_messageBox -title "scidCommunity" -icon info -type ok \
            -message $::tr(WebInterfaceMissing)
        return
    }
    set output ""
    set url ""
    # 2>@1: its errors arrive on the same pipe, in order with the rest.
    if {[catch {set chan [::open |[concat [command $exe] [list 2>@1]] r+]} err]} {
        set chan ""
        tk_messageBox -title "scidCommunity" -icon error -type ok \
            -message "$::tr(WebInterfaceFailed)\n\n$err"
        return
    }
    fconfigure $chan -blocking 0 -buffering line
    fileevent $chan readable ::windows::webserver::onOutput
    updateMenu
    noteOpenBases
}

# ::windows::webserver::onOutput --
#   Reads what scid-web prints. Its "listening on <url>" line means the page
#   is ready: open it. End of output means it stopped.
proc ::windows::webserver::onOutput {} {
    variable chan
    variable url
    variable output
    variable stopping
    while {[gets $chan line] >= 0} {
        if {$stopping} { continue }
        if {$url eq "" && [regexp {listening on (http://\S+)} $line -> address]} {
            set url "$address/"
            openURL $url
        } elseif {$url eq ""} {
            append output $line "\n"
        }
    }
    if {[eof $chan]} {
        set failedToStart [expr {$url eq "" && !$stopping}]
        set stopping 0
        fconfigure $chan -blocking 1
        catch {close $chan}
        set chan ""
        set url ""
        updateMenu
        if {$failedToStart} {
            tk_messageBox -title "scidCommunity" -icon error -type ok \
                -message "$::tr(WebInterfaceFailed)\n\n[string trim $output]"
        }
    }
}

# ::windows::webserver::stop --
#   Windows > Stop Web Interface: close scid-web's input, which stops it. Its
#   end of output then arrives in onOutput, which tidies up.
proc ::windows::webserver::stop {} {
    variable chan
    variable url
    variable stopping
    if {$chan eq ""} { return }
    # A pick of Web Interface before it has ended opens nothing.
    set url ""
    set stopping 1
    catch {chan close $chan write}
}

# ::windows::webserver::isRunning --
proc ::windows::webserver::isRunning {} {
    variable chan
    return [expr {$chan ne ""}]
}

# ::windows::webserver::updateMenu --
#   "Stop Web Interface" (its index is ::menuWebStop, set by menus.tcl) is
#   enabled only while scid-web runs.
proc ::windows::webserver::updateMenu {} {
    if {![winfo exists .menu.windows] || ![info exists ::menuWebStop]} { return }
    set state [expr {[isRunning] ? "normal" : "disabled"}]
    catch {.menu.windows entryconfigure $::menuWebStop -state $state}
}

# ::windows::webserver::openDatabaseFiles --
#   The SCID databases open in scidCommunity (not the clipbase or PGN files,
#   which both sides open read-only anyway).
proc ::windows::webserver::openDatabaseFiles {} {
    set files {}
    foreach i [sc_base list] {
        if {$i == $::clipbase_db} { continue }
        set f [sc_base filename $i]
        if {[string tolower [file extension $f]] in {.si5 .si4}} { lappend files $f }
    }
    return $files
}

# ::windows::webserver::noteOpenBases --
#   Once a session, when databases are open here: say how they behave in the
#   browser. On Linux and macOS they open there read-only; on Windows not at
#   all, as scid shares an open database for reading only. Either way, one
#   the browser opens cannot be opened here until the web interface stops.
proc ::windows::webserver::noteOpenBases {} {
    variable notedOpenBases
    if {$notedOpenBases || ![llength [openDatabaseFiles]]} { return }
    set notedOpenBases 1
    set note [expr {$::windowsOS ? $::tr(WebInterfaceOpenBasesWin) : $::tr(WebInterfaceOpenBases)}]
    tk_messageBox -title "scidCommunity" -icon info -type ok -message $note
}
