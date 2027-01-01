#!/bin/sh

# Scid (Shane's Chess Information Database)
#
# Copyright (C) 1999-2004 Shane Hudson
# Copyright (C) 2006-2009 Pascal Georges
# Copyright (C) 2008-2011 Alexander Wagner
# Copyright (C) 2013-2015 Fulvio Benini
#
# Scid is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation.

#
# The following few comments are only for Unix versions of Scid:
#

# The "\" at the end of the comment line below is necessary! It means
#   that the "exec" line is a comment to Tcl/Tk, but not to /bin/sh.
# The next line restarts using tkscid: \
exec `dirname $0`/tkscid "$0" "$@"
# exec tkscid "$0" "$@"

# The above launches tkscid from the same directory that this startup
# script was launched from (which feels as a suitable default scenario).
# Alternatively, you can change the top line of this startup script
# to start tkscid directly from a specific location, e.g.:

# For the above to work, tkscid must be in a directory in your PATH.
# Alternatively, you can set the first line to start tkscid directly
# by specifying the full name of tkscid, eg:
# #!/home/myname/bin/tkscid

############################################################

# Support both Tcl/Tk 8.6 and 9.0+
if {[catch {package require Tk 8.6}]} {
    package require Tk 9.0
}
set useLocalTooltip [catch {package require tooltip 2.0}]

# Note: all scidCommunity Tcl code uses the modern "trace add variable" syntax
# (compatible with both Tcl 8.6 and 9.0). A previous "rename trace" wrapper
# has been removed because it broke the file dialog's selectPath write-trace,
# preventing directory navigation (double-click / up-arrow) from updating the
# file list.

set scidVersion [sc_info version]
set scidVersionDate [sc_info version date]
set scidVersionExpected "5.1.1"

# scidVersionShortOf:
#   The major.minor part of a version string, or "" when it has none. A build
#   made without release tags used to report a bare commit hash here.
proc scidVersionShortOf {version} {
  if {[regexp {^(\d+\.\d+)} $version -> short]} { return $short }
  return ""
}

# Check that the version of c++ code matches the version of tcl code
# Only check the major and minor numbers to allow for different patch/git versions
set scidVersionShort [scidVersionShortOf $::scidVersion]
set scidVersionExpectedShort [scidVersionShortOf $::scidVersionExpected]

# A version with no major.minor cannot be compared, so it counts as a mismatch:
# the box below is shown instead of the script failing on an unset variable.
if {$scidVersionShort eq "" || $scidVersionShort ne $scidVersionExpectedShort} {
  set msg "This is Scid version $::scidVersion, but the scid GUI (tcl/tk code)\n"
  append msg "has the version number $scidVersionExpected.\n"
  tk_messageBox -type ok -icon error -title "scidCommunity: Version Error" -message $msg
  exit 1
}

# Helper function for issuing debug messages:
# trace add execution some_fn {enter leave} trace_log
# trace add variable some_var {read write array unset} trace_log
proc trace_log {args} {
  set bt "::"
  catch {set bt [info level -1]}
  if {[lindex $bt 0] eq "trace_log"} { return }

  set msg "\[[clock format [clock seconds] -format {%H:%M:%S}]\]"
  set op [lindex $args end]
  if {$op in "read write array"} {
    lassign $args var_name elem
    upvar $var_name var
    if {[array exists var]} { set value $var($elem)} { set value $var}
    append msg "   $op: $value [list $args]"
  } else {
    append msg " $op $args"
  }
  puts stderr "$msg - bt: [list $bt]"
}

# Determine operating system platform: unix, windows or macos
#
set windowsOS 0
set unixOS 0
set macOS 0
if {[tk windowingsystem] == "aqua"} {
  set macOS 1
  set macCocoa 1
} elseif {$tcl_platform(platform) == "unix"} {
  set unixOS 1
} elseif {$tcl_platform(platform) == "windows"} {
  set windowsOS 1
}

# Replace the old engines directory with the new one in the Cmd and Dir
# fields of the content of an engines.dat file.
# Values are re-quoted with [list] so that paths containing spaces (e.g.
# "Application Support") stay valid. The content is parsed as plain lists and
# is never evaluated; anything that is not an engine entry is kept unchanged.
proc migrateEnginePaths {content oldDir newDir} {
  set result ""
  set chunk ""
  foreach line [split $content "\n"] {
    append chunk $line "\n"
    if {![info complete $chunk]} { continue }
    set cmd [string trim $chunk]
    if {[string index $cmd 0] ne "#" && ![catch {llength $cmd} n] && $n == 2 &&
        [lindex $cmd 0] eq "engine" && ![catch {dict size [lindex $cmd 1]}]} {
      set attrs [lindex $cmd 1]
      foreach key {Cmd Dir} {
        if {![dict exists $attrs $key]} { continue }
        set value [dict get $attrs $key]
        if {$value eq $oldDir || [string first "$oldDir[file separator]" $value] == 0} {
          dict set attrs $key "$newDir[string range $value [string length $oldDir] end]"
        }
      }
      append result "engine {\n"
      dict for {key value} $attrs {
        append result "  [list $key] [list $value]\n"
      }
      append result "}\n"
    } else {
      append result $chunk
    }
    set chunk ""
  }
  append result $chunk
  # Drop the newline added after the last element of the split.
  return [string range $result 0 end-1]
}

# Rewrite paths that point into a snap revision's home directory
# ($snapDir/<revision>/..., where <revision> is a number, x<number> for a
# sideloaded snap, or the "current" link), which snapd deletes a few
# refreshes later.
# Paths into the user directory $userDirName of any revision go to
# $commonUserDir; any other path into a revision home goes to $currentHome,
# the current revision's home, which snapd copies forward on each refresh.
# Returns the rewritten content; text without such paths is unchanged.
proc snapFixRevisionPaths {content snapDir userDirName commonUserDir currentHome} {
  set reEscape {[][{}()*+?.\\^$|]}
  set snapRe [regsub -all $reEscape $snapDir {\\&}]
  set nameRe [regsub -all $reEscape $userDirName {\\&}]
  set revRe "$snapRe/(?:x?\[0-9\]+|current)"
  # The user directory name must end there: ".scid5.1" is not ".scid5.10".
  set endRe {(?=[/\s"'{}\]]|$)}
  set subEscape {\\ \\\\ & \\&}
  regsub -all "$revRe/$nameRe$endRe" $content \
      [string map $subEscape $commonUserDir] content
  regsub -all "$revRe/" $content [string map $subEscape "$currentHome/"] content
  return $content
}

proc InitDirs {} {
  global scidExeDir scidUserDir scidConfigDir scidDataDir scidLogDir scidShareDir scidImgDir scidTclDir
  global scidBooksDir scidBasesDir ecoFile

  # scidExeDir: contains the directory of the Scid executable program.
  # Used to determine the location of various relative data directories.
  set scidExecutable [info nameofexecutable]
  if {[file type $scidExecutable] == "link"} {
    set scidExeDir [file dirname [file readlink $scidExecutable]]
    if {[file pathtype $scidExeDir] == "relative"} {
      set scidExeDir [file dirname [file join [file dirname $scidExecutable]\
        [file readlink $scidExecutable]]]
    }
  } else {
    set scidExeDir [file dirname $scidExecutable]
  }

  # scidUserDir: location of user-specific Scid files.
  # This is "~/.scidX.Y" on Unix ("$SNAP_USER_COMMON/.scidX.Y" in a snap),
  # "%APPDATA%\scidCommunity" on Windows and
  # "~/Library/Application Support/scidCommunity" on macOS.
  # Windows user files must live somewhere the current user can write to;
  # the executable directory is read-only for standard users when installed
  # machine-wide under "Program Files".
  # legacyUserDir: the old location, used to migrate existing user files.
  if {$::windowsOS} {
    if {[info exists ::env(APPDATA)]} {
      set scidUserDir [file join $::env(APPDATA) "scidCommunity"]
    } elseif {[info exists ::env(USERPROFILE)]} {
      set scidUserDir [file join $::env(USERPROFILE) "AppData" "Roaming" "scidCommunity"]
    } else {
      set scidUserDir $scidExeDir
    }
    set legacyUserDir $scidExeDir
  } elseif {$::macOS} {
    # A separate directory avoids sharing "~/.scidX.Y" with the original Scid.
    set scidUserDir [file join $::env(HOME) "Library" "Application Support" "scidCommunity"]
    set legacyUserDir [file join $::env(HOME) ".scid$::scidVersionShort"]
  } else {
    set scidUserDir [file join $::env(HOME) ".scid$::scidVersionShort"]
    # In a snap, HOME is $SNAP_USER_DATA, a folder named after the snap
    # revision that snapd deletes a few refreshes later, taking with it every
    # path saved into it (issue #737). $SNAP_USER_COMMON is kept across
    # revisions. The user's real ~/.scidX.Y is out of reach: the snap's home
    # plug does not allow hidden files.
    if {[info exists ::env(SNAP_USER_COMMON)] && [info exists ::env(SNAP_USER_DATA)]} {
      set snapRevisionUserDir $scidUserDir
      set scidUserDir [file join $::env(SNAP_USER_COMMON) ".scid$::scidVersionShort"]
    }
  }

  # scidConfigDir, scidDataDir, scidLogDir:
  # Location of Scid configuration, data and log files.
  set scidConfigDir [file nativename [file join $scidUserDir "config"]]
  set scidDataDir [file nativename [file join $scidUserDir "data"]]
  set scidLogDir [file nativename [file join $scidUserDir "log"]]

  # scidShareDir, scidImgDir, scidTclDir, scidBooksDir, scidBasesDir, ecoFile:
  # Location of Scid resources
  set scidShareDir [file normalize [file join $scidExeDir "../share/scid"]]
  if {! [file isdirectory $::scidShareDir]} {
    set scidShareDir $::scidExeDir
  }
  set scidTclDir [file nativename [file join $scidShareDir "tcl"]]
  if {! [file isdirectory $scidTclDir]} {
    set scidTclDir [file dirname [info script]]
    set scidShareDir [file normalize "$scidTclDir/../"]
  }
  set scidImgDir [file nativename [file join $scidShareDir "img"]]

  #Default values, can be overwritten by file option
  set scidBooksDir [file nativename [file join $scidShareDir "books"]]
  set scidBasesDir [file nativename [file join $scidShareDir "bases"]]
  set ecoFile [file nativename [file join $scidShareDir "scid.eco"]]

  set ::scidEnginesDir [file normalize [file join $::scidExeDir "../engines"]]
  if {! [file isdirectory $::scidEnginesDir]} {
    set ::scidEnginesDir $::scidExeDir
  }

  # Create the config, data and log directories if they do not exist:
  proc makeScidDir {dir} {
    if {! [file isdirectory $dir]} {
      file mkdir $dir
    }
  }

  # Snap: on the first launch with the stable user directory, bring over the
  # current revision's one whole, through a temporary sibling. If the copy
  # fails, this session keeps using the revision's directory, and since the
  # stable one is then not created, the next launch tries again.
  if {[info exists snapRevisionUserDir] && ![file exists $scidUserDir] &&
      [file isdirectory $snapRevisionUserDir]} {
    set tmpDir "$scidUserDir.migrating"
    catch {file delete -force -- $tmpDir}
    if {[catch {file copy -- $snapRevisionUserDir $tmpDir}] ||
        [catch {file rename -- $tmpDir $scidUserDir}]} {
      catch {file delete -force -- $tmpDir}
      set scidUserDir $snapRevisionUserDir
      set scidConfigDir [file nativename [file join $scidUserDir "config"]]
      set scidDataDir [file nativename [file join $scidUserDir "data"]]
      set scidLogDir [file nativename [file join $scidUserDir "log"]]
      unset snapRevisionUserDir
    }
  }

  makeScidDir $scidUserDir

  # Snap: repair paths saved into a revision folder, by this or an older
  # version, before the config files are read. Runs on every launch, since
  # file dialogs open in HOME and a user may still pick a file there. Each
  # file is replaced only by a complete copy, so a failed write keeps it.
  if {[info exists snapRevisionUserDir]} {
    set snapDir [file dirname $::env(SNAP_USER_DATA)]
    foreach cfgFile [glob -nocomplain -directory $scidConfigDir *.dat] {
      set tmpFile "$cfgFile.tmp"
      if {[catch {
        set fd [open $cfgFile r]
        set content [read $fd]
        close $fd
        set fixed [snapFixRevisionPaths $content $snapDir \
            [file tail $scidUserDir] $scidUserDir $::env(SNAP_USER_DATA)]
        if {$fixed ne $content} {
          set fd [open $tmpFile w]
          puts -nonewline $fd $fixed
          close $fd
          file rename -force -- $tmpFile $cfgFile
        }
      }]} {
        catch {close $fd}
        catch {file delete -- $tmpFile}
      }
    }
  }

  # Migrate user-specific files from the old layout to the new per-user
  # location so existing users keep their settings after updating:
  #  - Windows: next to the executable, e.g. "C:\Program Files\scidCommunity\bin"
  #  - macOS: "~/.scidX.Y", which was shared with the original Scid
  # Each subdirectory is copied only if it exists in the old location and does
  # not already exist in the new one, so we never overwrite newer data.
  # The old directory is left untouched.
  if {[info exists legacyUserDir] && $scidUserDir ne $legacyUserDir} {
    foreach subdir {config data log engines} {
      set oldDir [file nativename [file join $legacyUserDir $subdir]]
      set newDir [file nativename [file join $scidUserDir $subdir]]
      if {[file isdirectory $oldDir] && ![file isdirectory $newDir]} {
        # Copy into a temporary sibling and rename it into place so a failed
        # or partial copy never leaves a destination behind. Only a fully
        # copied directory becomes $newDir, so a later launch will retry.
        set tmpDir "$newDir.migrating"
        catch {file delete -force -- $tmpDir}
        if {![catch {file copy -force -- $oldDir $tmpDir}]} {
          catch {file rename -- $tmpDir $newDir}
        } else {
          catch {file delete -force -- $tmpDir}
        }
      }
    }

    # Rewrite engine paths stored in the migrated engines.dat so they keep
    # pointing at the user's own engines after they move to the new location.
    set oldEnginesDir [file nativename [file join $legacyUserDir "engines"]]
    set newEnginesDir [file nativename [file join $scidUserDir "engines"]]
    if {$oldEnginesDir ne $newEnginesDir && [file isdirectory $newEnginesDir]} {
      set enginesFile [file join $scidConfigDir "engines.dat"]
      if {[file exists $enginesFile]} {
        set fd [open $enginesFile r]
        set content [read $fd]
        close $fd
        if {[string first $oldEnginesDir $content] >= 0} {
          set fd [open $enginesFile w]
          if {$::macOS} {
            # macOS paths may contain spaces (e.g. "Application Support"),
            # which a plain text replace would split; parse and re-quote the
            # engine entries instead. Windows keeps the previous behaviour.
            puts -nonewline $fd [migrateEnginePaths $content $oldEnginesDir $newEnginesDir]
          } else {
            puts -nonewline $fd [string map [list $oldEnginesDir $newEnginesDir] $content]
          }
          close $fd
        }
      }
    }
  }

  makeScidDir $scidConfigDir
  makeScidDir $scidDataDir
  makeScidDir $scidLogDir
}
InitDirs


proc InitImg {} {
  global scidImgDir boardStyle boardStyles textureSquare

  #Set app icon (prefer PNG, fallback to GIF)
  set scidIconFile [file nativename [file join $scidImgDir "scid.png"]]
  if {![file readable $scidIconFile]} {
    set scidIconFile [file nativename [file join $scidImgDir "scid.gif"]]
  }
  if {[file readable $scidIconFile]} {
    wm iconphoto . -default [image create photo -file "$scidIconFile"]
  }

  #Load all img/buttons/_filename_.gif
  set dname [file join $::scidImgDir buttons]
  foreach {fname} [glob -directory $dname *.gif] {
    set iname [string range [file tail $fname] 0 end-4]
    image create photo $iname -file $fname
  }

  #Load all img/buttons/_filename_.png
  set dname [file join $::scidImgDir buttons]
  foreach {fname} [glob -directory $dname *.png] {
    set iname [string range [file tail $fname] 0 end-4]
    image create photo $iname -format png -file $fname
  }

  # The pictures the help pages show: img/help/_filename_.png, named
  # help__filename_ so a page can say <img help_stack-strip>.
  catch {
    foreach {fname} [glob -nocomplain -directory [file join $::scidImgDir help] *.png] {
      set iname "help_[string range [file tail $fname] 0 end-4]"
      image create photo $iname -format png -file $fname
    }
  }

  #Load all img/boards/_filename_.gif
  set textureSquare {}
  set dname [file join $::scidImgDir boards]
  foreach {fname} [glob -directory $dname *.gif *.png] {
    set iname [string range [file tail $fname] 0 end-4]
    image create photo $iname -file $fname
    if {[string range $iname end-1 end] == "-l"} {
      lappend textureSquare [string range $iname 0 end-2]
    }
  }

  #Search available piece sets
  set boardStyles {}
  set dname [file join $::scidImgDir pieces]
  foreach {piecetype} [glob -directory $dname *] {
    if {[file isdirectory $piecetype] == 1} {
      lappend boardStyles [file tail $piecetype]
    }
  }
  set boardStyles [lsort -nocase $boardStyles]
}
if {[catch {InitImg}]} {
  tk_messageBox -type ok -icon error -title "scidCommunity: Error" \
    -message "Cannot load images.\n$::errorCode\n\n$::errorInfo"
  exit
}

proc InitTooltip {} {
  if {$::useLocalTooltip} {
    source [file nativename [file join $::scidTclDir "utils/tklib_tooltip.tcl"]]
  }
  namespace eval ::utils::tooltip {
    proc Set {args} {
      set msg [lindex $args end]
      if {[string match "-*" $msg]} {
        set args [lreplace $args end end " $msg"]
      }
      tooltip::tooltip {*}$args
    }
  }
}
InitTooltip

# Helper function to get the correct button image name for the current theme
# For dark themes, returns the _white variant if it exists
# Uses a cached dict for O(1) lookup instead of O(n) lsearch through all images
set ::_buttonImageCache [dict create]
proc ::button_image {buttonName} {
  set theme [ttk::style theme use]
  if {$theme in $::darkThemes} {
    if {[dict exists $::_buttonImageCache $buttonName]} {
      return [dict get $::_buttonImageCache $buttonName]
    }
  }
  return $buttonName
}

#############################################################
#
# NAMESPACES
#
# The main Tcl/Tk namespaces used in the Scid application are
# initialized here, so that default values can be set up and
# altered when the user options file is loaded.
#
foreach ns {
  ::icon
  ::splash
  ::utils
  ::utils::date ::utils::font ::utils::history ::utils::pane ::utils::string
  ::utils::sound ::utils::validate ::utils::win
  ::file
  ::file::finder ::file::maint ::maint
  ::bookmarks
  ::edit
  ::game
  ::dbselect
  ::search
  ::search::filter ::search::board ::search::header ::search::material
  ::windows
  ::windows::gamelist ::windows::stats ::tree ::tree::mask ::windows::tree
  ::windows::switcher ::windows::eco ::crosstab ::pgn ::book
  ::windows::commenteditor
  ::tools
  ::tools::analysis
  ::tools::graphs
  ::tools::graphs::filter ::tools::graphs::absfilter ::tools::graphs::rating ::tools::graphs::score ::tools::graphs::time
  ::tb ::optable ::tablebase
  ::board ::move
::sergame ::opening ::tactics ::uci ::fics ::iccf ::lss
  ::config ::docking
  ::pinfo
  ::unsafe
} {
  namespace eval $ns {}
}

proc ::splash::add {text} {
#TODO: decide what to do with all the splash messages (delete?)
}

# Platform specific operations
if { $unixOS } {
  # adds a checkbox to show hidden files (works correctly without the trace wrapper)
  catch {tk_getOpenFile -with-invalid-argument}
  namespace eval ::tk::dialog::file {
    variable showHiddenBtn 1
    variable showHiddenVar 0
  }
}

# Reversed mouse buttons in mac (::MB2 and ::MB3 are middle and right mouse buttons respectively.):
# Tk 8.7+ on macOS reports the right button as 3, like other platforms.
if { $macOS && ![package vsatisfies [package provide Tk] 8.7-] } {
  set ::MB2 3
  set ::MB3 2
} else {
  set ::MB2 2
  set ::MB3 3
}
set ::COMMAND [expr {$macOS ? "Command" : "Control"}]


####################################################
# safeLoadConfig - Load a Scid configuration file in a restricted interpreter.
# Only "set" commands are forwarded to the main interpreter's global scope.
# This prevents execution of arbitrary code when loading user-editable config files.
# @param filename:     the absolute path to the config file
# @param encoding:     file encoding (empty string = system default)
# @param extraAliases: flat list of {alias-name target-command} pairs to expose
#
proc safeLoadConfig {filename {encoding ""} {extraAliases {}}} {
  if {![file exists $filename]} { return }
  set _fd ""
  if {[catch {
    set _fd [open $filename r]
    if {$encoding ne ""} { fconfigure $_fd -encoding $encoding }
    set _content [read $_fd]
    close $_fd
    set _fd ""
  }]} {
    catch { close $_fd }
    return
  }

  set _interp [interp create -safe]

  # Block commands that could be used to redefine aliases or create new procs.
  foreach _cmd {interp proc rename trace} {
    catch { interp hide $_interp $_cmd }
  }

  # Redirect "set" so that assignments reach the main interpreter's global scope.
  interp alias $_interp set {} ::safeConfigSet

  # Expose any caller-requested additional commands (e.g. "engine" for engines.dat).
  foreach {_alias _target} $extraAliases {
    interp alias $_interp $_alias {} {*}$_target
  }

  # Evaluate each syntactically-complete command separately so that one
  # failed or malicious command does not block the remaining assignments.
  set _buf ""
  foreach _line [split $_content "\n"] {
    append _buf $_line "\n"
    if {[info complete $_buf] && [string trim $_buf] ne ""} {
      catch { $_interp eval $_buf }
      set _buf ""
    }
  }
  if {[string trim $_buf] ne ""} {
    catch { $_interp eval $_buf }
  }

  interp delete $_interp
}

# ::safeConfigSet - forwards "set" calls from safeLoadConfig to the main interp.
proc ::safeConfigSet {varname args} {
  if {[llength $args] == 0} {
    # Read mode: return the variable's current value from the main interpreter.
    catch { return [uplevel #0 [list set $varname]] }
    return ""
  }
  # Write mode: ensure the parent namespace exists, then set in the main interp.
  set _ns [uplevel #0 [list namespace qualifiers $varname]]
  if {$_ns ne "" && ![uplevel #0 [list namespace exists $_ns]]} {
    uplevel #0 [list namespace eval $_ns {}]
  }
  uplevel #0 [list set $varname [lindex $args 0]]
}

####################################################
# safeSource() - source a file using a safe interpreter
# @filename:  the absolute path to the file to source (load and execute)
# @args:      pairs of varname value that are visible to the sourced code
#
# This function executes the code inside a fresh safe Tcl interpreter and
# overrides "set" to import the variables of the executed code into the
# ::unsafe namespace.  A new interpreter is created for each call so that
# state from one sourced file cannot leak into the next.
#
# Attention must be paid to not evaluate ::unsafe vars, for example:
# set ::unsafe::badcode {tk_messageBox -message executeme}
# eval $::unsafe::badcode
# after idle $::unsafe::badcode

proc safeSource {filename args} {
  set f [file nativename "$filename"]
  set d [file dirname $f]
  set n [file tail $f]

  set _interp [::safe::interpCreate]
  interp hide $_interp set
  interp alias $_interp set {} ::safeSet $_interp

  set vdir [::safe::interpAddToAccessPath $_interp $d]
  interp alias $_interp image {} ::safeImage $_interp [list $vdir $d]
  foreach {varname value} $args {
    $_interp eval [list set $varname $value]
  }
  $_interp eval [list set vdir $vdir]
  $_interp eval "source \$vdir/$n"
  foreach {varname value} $args {
    $_interp eval [list unset $varname]
  }
  ::safe::interpDelete $_interp
}

proc safeSet {i args} {
  # In write mode (2 args), store the value in the ::unsafe namespace so that
  # callers can read it back. In read mode (1 arg) nothing is stored because
  # there is no new value to import.
  if {[llength $args] == 2} {
    set ::unsafe::[lindex $args 0] [lindex $args 1]
  }
  interp invokehidden $i set {*}$args
}

# Use a ::safe::interp to evaluate a file containing ttk::style and image commands.
# The evaluated script can only read the files inside its directory or direct subdirectories.
# @param filename:  the absolute path to the file

# recursiv identify all subdirs
proc safeAddSubDirsToAccessPath { safeInterp dir } {
  foreach subdir [glob -nocomplain -directory $dir -type d *] {
    ::safe::interpAddToAccessPath $safeInterp $subdir
    safeAddSubDirsToAccessPath $safeInterp $subdir
  }
}

proc safeSourceStyle {filename} {
  set filename [file nativename "$filename"]
  set dir [file dirname $filename]

  set safeInterp [::safe::interpCreate]

  set vdir [::safe::interpAddToAccessPath $safeInterp $dir]
  safeAddSubDirsToAccessPath $safeInterp $dir

  interp alias $safeInterp pwd {} ::safePwd
  interp alias $safeInterp package {} ::safePackage $safeInterp
  interp alias $safeInterp image {} ::safeImage $safeInterp [list $vdir $dir]
  interp alias $safeInterp ttk::style {} ::safeStyle $safeInterp
  interp alias $safeInterp ::styleOption {} ::safeStyleOption $safeInterp
  interp alias $safeInterp registerDarkTheme {} ::registerDarkTheme

  $safeInterp eval [list set vdir $vdir]
  $safeInterp eval "source \$vdir/[file tail $filename]"
  ::safe::interpDelete $safeInterp
}

proc safePwd {} {}

proc safePackage { interp args } {
  set args [lassign $args command]
  catch {
    switch -- $command {
      "require" { package require {*}$args }
      "vsatisfies" { package vsatisfies {*}$args }
      "provide" { package provide {*}$args }
    }
  }
}

proc safeImage {interp dir_map args} {
  set filename [lsearch -exact $args -file]
  if {$filename != -1} {
    incr filename
    set real_filename [string map $dir_map [lindex $args $filename]]
    set args [lreplace $args $filename $filename $real_filename]
  }
  return [image {*}$args]
}

proc safeStyleOption {interp args} {
    styleOption {*}$args
}

# Evaluate a ttk::style theme settings body in a fresh minimal safe interpreter.
# Only ttk::style commands are available; image/package/registerDarkTheme aliases
# from the parent theme interpreter are not inherited.
# A depth counter prevents unbounded recursion if a malicious body calls
# ttk::style theme settings again.
set ::safeStyleBodyDepth 0
proc safeStyleEvalBody {script} {
  if {$::safeStyleBodyDepth >= 3} { return }
  incr ::safeStyleBodyDepth
  set bodyInterp [interp create -safe]
  interp alias $bodyInterp ttk::style {} ::safeStyle $bodyInterp
  catch { $bodyInterp eval $script }
  interp delete $bodyInterp
  incr ::safeStyleBodyDepth -1
}

# Evaluate ttk::style commands invoked inside the restricted script.
# If the command includes a body script (ttk::style theme settings or
# ttk::style theme create ... -settings) it is evaluated in a fresh minimal
# safe interpreter via safeStyleEvalBody, avoiding re-entrant use of $interp.
proc safeStyle {interp args} {
  lassign $args theme settings themeName script
  if {$theme eq "theme"} {
    if { $settings eq "settings"} {
      set curr_theme [ttk::style theme use]
      ttk::style theme use $themeName
      safeStyleEvalBody $script
      ttk::style theme use $curr_theme
      return
    }

    set script_i [lsearch -exact $args -settings]
    if {$script_i != -1} {
      set script_j [expr $script_i + 1]
      ttk::style {*}[lreplace $args $script_i $script_j]
      set curr_theme [ttk::style theme use]
      ttk::style theme use $themeName
      safeStyleEvalBody [lindex $args $script_j]
      ttk::style theme use $curr_theme
      return
    }
  }

  return [ttk::style {*}$args]
}

####################################################
# Load default/saved values
source [file nativename [file join $::scidTclDir "options.tcl"]]


proc calculateTreeviewRowHeight { } {
  set row_height [expr { round(1.1 * [font metrics font_Regular -linespace]) }]
  ttk::style configure Treeview -rowheight $row_height

  set ::glistRowHeight [expr { round(1.4 * [font metrics font_Small -linespace]) }]
  ttk::style configure Gamelist.Treeview -rowheight $::glistRowHeight
}

proc updateFonts {font_name} {
  switch $font_name {
    {font_Regular} {
      set font [font actual $font_name -family]
      set fontsize [font actual $font_name -size]
      font configure font_Bold       -family $font -size $fontsize -weight bold
      font configure font_Italic     -family $font -size $fontsize -slant italic
      font configure font_BoldItalic -family $font -size $fontsize -weight bold -slant italic
      font configure font_H1 -family $font -size [expr {$fontsize + 8} ] -weight bold
      font configure font_H2 -family $font -size [expr {$fontsize + 6} ] -weight bold
      font configure font_H3 -family $font -size [expr {$fontsize + 4} ] -weight bold
      font configure font_H4 -family $font -size [expr {$fontsize + 2} ] -weight bold
      font configure font_H5 -family $font -size [expr {$fontsize + 0} ] -weight bold
      # Tk's file dialog draws its file list in TkIconFont (Linux/X11 only;
      # Windows and macOS use native dialogs). Without this it stays at the
      # system size whatever the user chose in Options > Fonts.
      catch { font configure TkIconFont -family $font -size $fontsize \
              -weight [font actual $font_name -weight] \
              -slant [font actual $font_name -slant] }
    }
    {font_Small} {
      set font [font actual $font_name -family]
      set fontsize [font actual $font_name -size]
      font configure font_SmallBold -family $font -size $fontsize -weight bold
      font configure font_SmallItalic -family $font -size $fontsize -slant italic
      # The tooltip library takes TkTooltipFont from the option database
      # (tklib_tooltip.tcl), not ::utils::tooltip::font, so follow Small here.
      # The italic variant keeps its slant.
      set weight [font actual $font_name -weight]
      catch { font configure TkTooltipFont -family $font -size $fontsize \
                -weight $weight -slant [font actual $font_name -slant] }
      catch { font configure TkTooltipFontItalic -family $font -size $fontsize \
                -weight $weight }
    }
  }
  calculateTreeviewRowHeight
}

proc createFonts {} {
  font create font_Bold
  font create font_BoldItalic
  font create font_Italic
  font create font_H1
  font create font_H2
  font create font_H3
  font create font_H4
  font create font_H5

  font create font_SmallBold
  font create font_SmallItalic

  foreach {name value} [array get ::fontOptions] {
    lassign $value f sz w s
    if {$f ne ""} {
      font create font_$name -family $f -size $sz -weight $w -slant $s
    } else {
      font create font_$name {*}[font configure TkDefaultFont]
      if {$name eq "Small"} {
        font configure font_$name -size [expr {int([font actual font_$name -size] * 0.85)}]
      } elseif {$name eq "Tiny"} {
        font configure font_$name -size [expr {int([font actual font_$name -size] * 0.7)}]
      }
    }
    updateFonts font_$name
  }

  set ::utils::tooltip::font font_Small
  repairFixedFont
}

# repairFixedFont:
#   The Tree window, the Opening Report and the Player Report lay their
#   tables out by padding each field with spaces, so one character has to be
#   one cell: font_Fixed must be a genuinely fixed-width font. Nothing
#   guarantees that. Its family comes from TkFixedFont (see InitDefaultFonts
#   in options.tcl) or from a saved fontOptions(Fixed), and a fontconfig
#   substitution can hand back a proportional font for "monospace" - the
#   whole desktop then renders in one serif face. In such a font a space is
#   narrower than a digit, so every column drifts a little further right on
#   each row and the tables become unreadable (#568).
#
#   So measure what we actually got and, if it is not fixed-width, fall back
#   to the first family that measures equal for ten spaces and ten digits.
#   The font's size, weight and slant are kept. A proportional family chosen
#   for "Fixed" on purpose is replaced too: a fixed font that is not fixed
#   cannot lay out those three windows. If no candidate fits, font_Fixed is
#   left as it was.
proc repairFixedFont {} {
  if {![info exists ::fontOptions(Fixed)]} { return }
  if {[isFixedWidthFont font_Fixed]} { return }

  set size [font actual font_Fixed -size]
  foreach family {
      monospace {DejaVu Sans Mono} {Liberation Mono} {Noto Sans Mono}
      {Ubuntu Mono} Courier {Courier New} Consolas Menlo Monaco
  } {
    catch {font delete ::fixedFontProbe}
    if {[catch {font create ::fixedFontProbe -family $family -size $size}]} {
      continue
    }
    set fixed [isFixedWidthFont ::fixedFontProbe]
    catch {font delete ::fixedFontProbe}
    if {$fixed} {
      font configure font_Fixed -family $family
      return
    }
  }
}

# isFixedWidthFont:
#   True if a space and a digit have the same advance width. Every font that
#   calls itself fixed-width does; a proportional font never does, however
#   nicely its digits are tabulated.
proc isFixedWidthFont {fontName} {
  expr {[font measure $fontName "0000000000"]
        == [font measure $fontName "          "]}
}
createFonts

# Workaround: set the options of ttkEntry.c widgets that don't work with ttk::style
set ::themeOptions {}
proc styleOption {themeName pattern value} {
  lappend ::themeOptions [list $themeName $pattern $value]
}

set ::darkThemes {}

proc ::registerDarkTheme {themeName} {
  if {$themeName ni $::darkThemes} {
    lappend ::darkThemes $themeName
  }
}

# ----------------------------------------------------------------------
# Dynamic Theme Auto-Loader
# Loads custom .tcl themes from the local "themes" subdirectory.
# ----------------------------------------------------------------------
set themeDir [file join [file dirname [info script]] "themes"]
if {[file isdirectory $themeDir]} {
    set themeFiles [glob -nocomplain -directory $themeDir *.tcl]
    foreach themeFile $themeFiles {
        if {[catch {safeSourceStyle $themeFile} err]} {
            catch { puts stderr "Warning: Failed to load theme file $themeFile - $err" }
        }
    }
}

# Lazy theme loading: maps deferred theme names to their script paths.
# Image-based themes (sciddark*, scid*) register non-active variants here
# at source time; the theme is fully created on demand when the user selects it.
set ::deferredThemes [dict create]

# Load a deferred image-based theme on demand (called when user selects it)
proc ::loadDeferredTheme {themeName} {
    if {![info exists ::deferredThemes] || ![dict exists $::deferredThemes $themeName]} return
    set script [dict get $::deferredThemes $themeName]
    dict unset ::deferredThemes $themeName
    set ::_createTheme $themeName
    if {[catch {source -encoding utf-8 [file nativename $script]} err]} {
        catch { puts stderr "Warning: Failed to load deferred theme $themeName - $err" }
    }
    unset -nocomplain ::_createTheme
}

# Load bundled Uwe Klimmek ttk-themes (image-based, require direct source)
if {[file isdirectory $themeDir]} {
    foreach _themeScript [glob -nocomplain -directory $themeDir */scid*.tcl] {
        if {[catch {source -encoding utf-8 [file nativename $_themeScript]} _err]} {
            catch { puts stderr "Warning: Failed to load bundled theme $_themeScript - $_err" }
        }
    }
    unset -nocomplain _themeScript _err
}
unset -nocomplain themeDir

# Load more theme
if { [file exists $::ThemePackageFile] } {
  catch { ::safeSourceStyle $::ThemePackageFile }
}

# Auto-generate a theme from the active Omarchy color theme (no-op elsewhere).
catch { source [file nativename [file join $::scidTclDir "omarchy-theme.tcl"]] }

# The font for ttkEntry.c widgets cannot be set with ttk::style
option add *TCombobox*font font_Regular
option add *TEntry.font font_Regular
option add *TSpinbox.font font_Regular

# Set the menu options
# This options are used when a menu is created and when the theme is changed.
# Repaint one menu and every submenu it cascades to. A menu takes its colours
# from the option database when it is created, so a theme switch left the
# menubar in the previous theme; configure_style calls this on every change.
proc ::update_menu_colors {menuPath bg fg activeBg activeFg disabledFg} {
  if {![winfo exists $menuPath] || [winfo class $menuPath] ne "Menu"} {
    return
  }
  # A theme may register menu colours of its own — sciddark gives *Menu.background
  # a shade darker than the ttk root — and a menu created after the switch takes
  # those. Ask the database so an existing menu lands on the same colours.
  set opts [list \
      -background [::themeOptionValue $menuPath background $bg] \
      -foreground [::themeOptionValue $menuPath foreground $fg] \
      -activebackground [::themeOptionValue $menuPath activeBackground $activeBg] \
      -activeforeground [::themeOptionValue $menuPath activeForeground $activeFg] \
      -disabledforeground [::themeOptionValue $menuPath disabledForeground $disabledFg]]
  # The indicator of a checkbutton or radiobutton entry is a colour of its own.
  set selectColor [::themeOptionValue $menuPath selectColor ""]
  if {$selectColor ne ""} { lappend opts -selectcolor $selectColor }
  catch { $menuPath configure {*}$opts }
  set lastIndex [$menuPath index end]
  if {$lastIndex ne "none"} {
    for {set i 0} {$i <= $lastIndex} {incr i} {
      if {[$menuPath type $i] eq "cascade"} {
        set submenu [$menuPath entrycget $i -menu]
        if {$submenu ne ""} {
          ::update_menu_colors $submenu $bg $fg $activeBg $activeFg $disabledFg
        }
      }
    }
  }
}

# Repaint every menu under $w (and its submenus), wherever it was created.
proc ::themeRepaintMenus {w bg fg activeBg activeFg disabledFg} {
  foreach child [winfo children $w] {
    if {[winfo class $child] eq "Menu"} {
      ::update_menu_colors $child $bg $fg $activeBg $activeFg $disabledFg
    } else {
      catch { ::themeRepaintMenus $child $bg $fg $activeBg $activeFg $disabledFg }
    }
  }
}

proc configure_menus {} {
  option add *Menu*TearOff 0
  if {[llength $::fontOptions(Menu)] == 4} { option add *Menu*Font font_Menu }

  set bg [ttk::style lookup . -background]
  set fg [ttk::style lookup . -foreground]
  set activeBg [ttk::style lookup . -background active $bg]
  set activeFg [ttk::style lookup . -foreground active $fg]
  set disabledFg [ttk::style lookup . -foreground disabled $fg]
  set disabledBg [ttk::style lookup . -background disabled $bg]

  # The menus that already exist, on every platform: the option adds above only
  # reach menus created afterwards. The menubar is not the only one — windows
  # make their own menubuttons (the engine's thread and hash pickers, the book
  # and crosstab menus), and those menus took the previous palette too.
  foreach _top [concat [list .] [wm stackorder .]] {
    catch { ::themeRepaintMenus $_top $bg $fg $activeBg $activeFg $disabledFg }
  }
}

# Classic-widget theme support: the colours the current theme applies to a plain
# Tk text or listbox, and the repaint that keeps a pane already on screen from
# staying in the previous theme. The option database is read once, when a widget
# is created, so without this a theme switch repainted every ttk widget and left
# the classic ones behind (a dark stored-evaluation pane on a light theme).
set ::themeClassicColors {}

# A fixed blue is unreadable on a dark pane, and the score column of the
# stored-evaluation and cloud-evaluation panes used Tk's "blue". Pick the shade
# from the pane's own background rather than from the theme's name, so a user
# theme with an unusual palette is covered too.
proc ::themeScoreColor {bg} {
  if {[catch {winfo rgb . $bg} rgb]} { return "blue" }
  lassign $rgb r g b
  if {0.299 * $r + 0.587 * $g + 0.114 * $b < 32768} { return "#6cb6ff" }
  return "blue"
}

# What a widget created right now would take for a classic-widget option: the
# option database is the authority, because a theme can set these through
# styleOption (interactive priority, above the *Text.* defaults) or directly.
# The repaint of a widget already on screen has to apply the same value, or one
# theme shows an open pane and a fresh one with two different rings.
proc ::themeOptionValue {w optName fallback} {
  # option get matches patterns on the resource NAME as the theme spells it
  # (selectBackground, highlightBackground …) and on the resource CLASS, neither
  # of which is the widget class. Both come from the widget's own metadata; a
  # lower-cased name silently matches nothing.
  set opt [string tolower $optName]
  if {[catch {set spec [$w configure -$opt]}]} { return $fallback }
  set dbName [lindex $spec 1]
  set rclass [lindex $spec 2]
  if {[catch {set v [option get $w $dbName $rclass]}] || $v eq ""} {
    return $fallback
  }
  return $v
}

proc ::themeSameColor {a b} {
  if {[catch {winfo rgb . $a} ca] || [catch {winfo rgb . $b} cb]} {
    return [expr {$a eq $b}]
  }
  return [expr {$ca eq $cb}]
}

# Repaint the classic widgets under $w that still carry $old, leaving the ones
# that were given their own colours alone.
# Widgets that carry a palette of their own on purpose — the printed-report panes
# are black on white in every theme — say so, and the repaint leaves them alone.
# Comparing values cannot tell them apart: an explicit white is indistinguishable
# from a light theme's field colour.
proc ::themeExemptWidget {w} {
  set ::themeExempt($w) 1
}

# A pane drawn in the frame's own colour (the table base FEN reads as part of its
# frame) follows ttk::style TFrame across a switch instead of being exempted.
proc ::themeFollowsFrame {w} {
  set ::themeFramePane($w) 1
}

# Repaint one classic widget. Every option is replaced only while it still holds
# the value this code last gave it: a widget that set a colour for itself keeps
# it. A widget seen for the first time is adopted when it still looks like the
# outgoing theme, which is how a pane created since the last switch gets in.
proc ::themeRepaintWidget {child cls old new} {
  # Tk widget options are lower case; the option-database names are the
  # camelCase spelling the themes use.
  set pairs {background background background
             foreground foreground foreground
             selectbackground select selectBackground
             selectforeground selectfg selectForeground
             highlightbackground ring highlightBackground
             highlightcolor ringcolor highlightColor}
  if {$cls eq "Text"} { lappend pairs insertbackground insert insertBackground }

  set cur {}
  foreach {tkOpt _ _} $pairs {
    if {![catch {set v [$child cget -$tkOpt]}]} { dict set cur $tkOpt $v }
  }
  if {[info exists ::themeManaged($child)]} {
    set own $::themeManaged($child)
  } else {
    # First sight: adopt it when it still looks like the outgoing theme. The
    # comparison is against what such a widget actually looked like, captured
    # before the new entries went in, not against the derived colours: a theme
    # may override *Text.background and its widgets still have to be tracked.
    set obg [dict get $old background]
    set ofg [dict get $old foreground]
    if {[dict exists $old outgoing $cls]} {
      lassign [dict get $old outgoing $cls] obg ofg
    }
    if {[dict exists $cur background] && [dict exists $cur foreground]
        && [::themeSameColor [dict get $cur background] $obg]
        && [::themeSameColor [dict get $cur foreground] $ofg]} {
      set own $cur
    } else {
      return
    }
  }

  set opts {}
  set record {}
  foreach {tkOpt dictKey dbOpt} $pairs {
    if {[dict exists $own $tkOpt] && [dict exists $cur $tkOpt]
        && [::themeSameColor [dict get $cur $tkOpt] [dict get $own $tkOpt]]} {
      # Ask the database: a theme's own entry for this class wins over the
      # derived colour, exactly as it would for a widget created now.
      set v [::themeOptionValue $child $dbOpt [dict get $new $dictKey]]
      lappend opts -$tkOpt $v
      dict set record $tkOpt $v
    }
  }
  if {[llength $opts]} { catch { $child configure {*}$opts } }
  set ::themeManaged($child) $record

  # A text widget may carry tag colours of its own; the score column of the
  # evaluation panes is the one hard-coded shade this app had.
  if {$cls eq "Text" && [lsearch -exact [$child tag names] "score"] >= 0} {
    set bg [dict get $new background]
    if {[dict exists $record background]} { set bg [dict get $record background] }
    catch { $child tag configure score -foreground [::themeScoreColor $bg] }
  }
}

proc ::themeRepaintClassic {w old new} {
  foreach child [winfo children $w] {
    set cls [winfo class $child]
    if {($cls eq "Text" || $cls eq "Listbox")
        && ![info exists ::themeExempt($child)]} {
      ::themeRepaintWidget $child $cls $old $new
    }
    ::themeRepaintClassic $child $old $new
  }
}

# Forget the widgets that no longer exist, so the record does not accumulate.
proc ::themePruneManaged {} {
  if {![info exists ::themeManaged]} { return }
  foreach w [array names ::themeManaged] {
    if {![winfo exists $w]} { unset ::themeManaged($w) }
  }
}

proc configure_style {} {
  # Snapshot what a classic widget looks like under the outgoing theme before the
  # new entries reach the database; the repaint adopts first-seen widgets against
  # these values.
  set outgoing {}
  foreach _cls {Text Listbox} {
    set _p .__theme_outgoing_probe
    catch { destroy $_p }
    if {![catch {if {$_cls eq "Listbox"} { listbox $_p } else { text $_p }}]} {
      dict set outgoing $_cls [list [$_p cget -background] [$_p cget -foreground]]
      destroy $_p
    }
  }

  # Use default font everywhere
  ttk::style configure . -font font_Regular
  ttk::style configure Heading -font font_Regular

  # Style definitions
  ttk::style configure Bold.TCheckbutton -font font_Bold
  ttk::style configure Small.TCheckbutton -font font_Small

  ttk::style configure Small.TButton -font font_Small
  ttk::style configure Bold.TButton -font font_Bold
  ttk::style configure Pad0.Small.TButton -padding 0

  ttk::style configure Small.TRadiobutton -font font_Small
  ttk::style configure Bold.TRadiobutton -font font_Bold
  ttk::style configure SmallBold.TRadiobutton -font font_SmallBold

  ttk::style configure pad0.TMenubutton -padding 0 -indicatorwidth 0 -indicatorheight 0  -font font_Small

  ttk::style configure fieldbg.TLabel -background [ttk::style lookup . -fieldbackground "" white]
  if {[llength [info commands ::board::configurePlayerBarStyles]]} {
    ::board::configurePlayerBarStyles
  }
  if {[llength [info commands ::stackedit::Style]]} {
    ::stackedit::Style
  }
  if {[llength [info commands ::enginewin::Style]]} {
    ::enginewin::Style
  }
  if {[llength [info commands ::windows::switcher::Style]]} {
    ::windows::switcher::Style
  }
  if {[llength [info commands ::preferences::Style]]} {
    ::preferences::Style
  }

  ttk::style configure Switch.Toolbutton -padding 0

  # Some themes (e.g. vista and xpnative) use custom field elements and ignore -fieldbackground
  if {[regexp {(Combobox|Entry|Spinbox)\.(field|background)} [ttk::style element names]]} {
    ttk::style configure Error.TCombobox -foreground #b80f0a
    ttk::style configure Error.TEntry -foreground #b80f0a
    ttk::style configure Error.TSpinbox -foreground #b80f0a
  } else {
    ttk::style configure Error.TCombobox -fieldbackground #b80f0a
    ttk::style configure Error.TEntry -fieldbackground #b80f0a
    ttk::style configure Error.TSpinbox -fieldbackground #b80f0a
  }

  calculateTreeviewRowHeight

  # The ttk::combobox popdown listbox cannot be configured using ttk::style
  option add *TCombobox*Listbox.background [ttk::style lookup . -fieldbackground "" white] startupFile
  option add *TCombobox*Listbox.foreground [ttk::style lookup . -foreground] startupFile
  option add *TCombobox*Listbox.selectBackground [ttk::style lookup . -selectbackground] startupFile
  option add *TCombobox*Listbox.selectForeground [ttk::style lookup . -selectforeground] startupFile

  # Classic (non-ttk) text and listbox widgets take their colours from the
  # option database, so they kept Tk's white default in a dark theme: the engine
  # window's stored-evaluation pane stayed white in every dark theme. Drive them
  # from the theme the same way the menus and the combobox popdown above are.
  set fieldBg [ttk::style lookup . -fieldbackground "" white]
  set textFg [ttk::style lookup . -foreground]
  set selectBg [ttk::style lookup . -selectbackground]
  set selectFg [ttk::style lookup . -selectforeground]

  # These go in at interactive priority, and *before* the selected theme's own
  # entries: the option database cannot drop an entry, so without a later entry
  # of the same priority a theme that set *Text.highlightBackground would keep
  # winning after switching away from it. Within a priority the most recent add
  # wins, so a theme's own value still takes precedence where it has one.
  option add *Text.background $fieldBg interactive
  option add *Text.foreground $textFg interactive
  option add *Text.insertBackground $textFg interactive
  option add *Text.selectBackground $selectBg interactive
  option add *Text.selectForeground $selectFg interactive
  # The focus ring is drawn in -highlightbackground; Tk's #d9d9d9 reads as a
  # light frame around a dark pane.
  option add *Text.highlightBackground $fieldBg interactive
  option add *Text.highlightColor $selectBg interactive
  option add *Listbox.background $fieldBg interactive
  option add *Listbox.foreground $textFg interactive
  option add *Listbox.selectBackground $selectBg interactive
  option add *Listbox.selectForeground $selectFg interactive
  option add *Listbox.highlightBackground $fieldBg interactive
  option add *Listbox.highlightColor $selectBg interactive

  # Menu colours, on the platforms whose menus are drawn by Tk. Same reasoning,
  # same order: the theme's own entries come next and win where they exist.
  if {$::unixOS} {
    set menuBg [ttk::style lookup . -background]
    option add *Menu.background $menuBg interactive
    option add *Menu.activeBackground [ttk::style lookup . -background active $menuBg] interactive
    option add *Menu.disabledBackground [ttk::style lookup . -background disabled $menuBg] interactive
    option add *Menu.foreground $textFg interactive
    option add *Menu.selectColor $textFg interactive
    option add *Menu.activeForeground [ttk::style lookup . -foreground active $textFg] interactive
    option add *Menu.disabledForeground [ttk::style lookup . -foreground disabled $textFg] interactive
  }

  # The selected theme's own option entries. Everything below — the colours
  # applied to existing widgets, and the test for whether they changed — asks the
  # option database what a widget created now would get.
  set themeOpts [lsearch -all -inline -exact -index 0 $::themeOptions [ttk::style theme use]]
  foreach elem $themeOpts {
    option add [lindex $elem 1] [lindex $elem 2]
  }

  # Hand the same colours to the classic widgets that are already on screen, and
  # remember them so the next theme change can recognise them again.
  set classic [dict create \
      background $fieldBg foreground $textFg insert $textFg \
      select [ttk::style lookup . -selectbackground] \
      selectfg [ttk::style lookup . -selectforeground] \
      ring $fieldBg ringcolor [ttk::style lookup . -selectbackground] \
      themeopts $themeOpts outgoing $outgoing]
  if {[dict size $::themeClassicColors] > 0 && $::themeClassicColors ne $classic} {
    ::themePruneManaged
    # Adoption compares a first-seen widget against the palette that is on screen
    # right now, which is today's snapshot — not the one recorded before the
    # previous call, or a widget created since then is judged against a theme
    # that is already gone.
    set adoptAgainst [dict merge $::themeClassicColors [dict create outgoing $outgoing]]
    foreach _top [concat [list .] [wm stackorder .]] {
      catch { ::themeRepaintClassic $_top $adoptAgainst $classic }
    }
    unset adoptAgainst
  }
  set ::themeClassicColors $classic
  if {[info exists ::themeFramePane]} {
    set frameBg [ttk::style lookup TFrame -background]
    if {$frameBg ne ""} {
      foreach _w [array names ::themeFramePane] {
        if {[winfo exists $_w]} {
          catch { $_w configure -background $frameBg -foreground [ttk::style lookup TFrame -foreground] }
        } else {
          unset ::themeFramePane($_w)
        }
      }
    }
  }
  unset fieldBg textFg selectBg selectFg classic themeOpts outgoing

  # Menus are theme-painted too. configure_menus is defined after the first call
  # to this proc (at startup), which calls it directly.
  if {[llength [info commands configure_menus]] > 0} {
    catch { configure_menus }
  }
  if {[llength [info commands ::quickfind::ui::styleTopBar_]] > 0} {
    catch { ::quickfind::ui::styleTopBar_ }
  }
  # Configure tooltips appearance
  ::tooltip::tooltip configure \
    -background [ttk::style lookup . -fieldbackground "" white] \
    -foreground [ttk::style lookup . -foreground]

  #Load light or dark icons based on the dynamic dark theme registry
  # Skip if icons are already loaded (avoids re-creating on theme switch)
  set icons_dir "icons_light"
  set theme [ttk::style theme use]
  if {$theme in $::darkThemes} {
    set icons_dir "icons_dark"
  }
  if {![info exists ::_iconsLoaded] || $::_iconsLoaded ne $icons_dir} {
    set dname [file join $::scidImgDir $icons_dir]
    set ::_buttonImageCache [dict create]
    if {[catch {set iconFiles [glob -directory $dname *.png]}]} {
      catch { puts stderr "Warning: Icon directory not found: $dname" }
    } else {
      foreach {fname} $iconFiles {
        set iname [string range [file tail $fname] 0 end-4]
        if {![info exists ::icon::$iname]} {
          catch { image create photo ::icon::$iname -format png -file $fname }
        }
      }
      # Build button_image cache: map each icon base name to _white variant if it exists
      # _white variants are loaded from img/buttons/ as global names (no icon:: prefix)
      set allNames [dict create]
      foreach n [image names] { dict set allNames $n 1 }
      # image names are absolute (::icon::name). The old "icon::*" pattern
      # matched none of them, so the cache stayed empty and every toolbar icon
      # fell back to its black img/buttons image in a dark theme. Accept both
      # spellings: Tk names the images ::icon::..., and a Tk that ever returns
      # them without the leading :: still works.
      foreach iname [dict keys $allNames "*icon::*"] {
        if {[string match "::icon::*" $iname]} {
          set base [string range $iname 8 end]
        } elseif {[string match "icon::*" $iname]} {
          set base [string range $iname 6 end]
        } else {
          continue
        }
        if {[string match "*_white" $base]} continue
        set whiteName "${base}_white"
        if {[dict exists $allNames $whiteName]} {
          dict set ::_buttonImageCache $base $whiteName
        }
      }
    }
    set ::_iconsLoaded $icons_dir
  }
}
bind . <<ThemeChanged>> { if {"%W" eq "."} { configure_style } }

# On Omarchy systems the Omarchy-derived theme is made available regardless,
# so it shows up in the Theme menu; it is auto-selected only if enabled.
if {[info commands ::omarchyTheme::ensure] ne ""} {
  set ::omarchyThemeName [::omarchyTheme::ensure]
  if {$::omarchyThemeName ne "" && $::omarchyAutoTheme} {
    set ::lookTheme $::omarchyThemeName
  }
}

if {$::lookTheme eq "omarchy"} {
  set ::lookTheme "Omarchy"
}

catch { ttk::style theme use $::lookTheme }
configure_style
configure_menus


# Uses the circle and full circle unicode characters to simulate a switch button.
# Based on a ttk::checkbutton, update -text to reflect its state.
# Example:
#     ttk::checkbutton widget_name -style Switch.Toolbutton \
#         -command "::update_switch_btn widget_name"
#     ::update_switch_btn widget_name initial_value
# Return the value of the variable associated with the widget.
proc ::update_switch_btn {widget {set_value ""}} {
  set varname [$widget cget -variable]
  if {$set_value ne ""} {
    set ::$varname $set_value
  }
  if {[$widget instate selected]} {
    set full_circle [expr $::windowsOS ?"\u2B24":"\u25CF"]
    $widget configure -text "       $full_circle"
  } else {
    $widget configure -text "\u25EF       "
  }
  return [set ::$varname]
}

proc autoscrollText {bars frame widget style} {
  ttk::frame $frame
  text $widget -cursor arrow -state disabled -highlightthickness 0 -font font_Regular
  $widget tag configure header -font font_Bold
  applyThemeStyle $style $widget
  autoscrollBars $bars $frame $widget
}

# Create a text widget and apply to it the current ttk style.
# It also creates a tag "header" in the text widget.
proc ttk_text {pathName {args ""}} {
  set style Treeview
  if {[set idx [lsearch $args "-style"]] >=0} {
    set style [lindex $args [expr $idx + 1]]
    set args [lreplace $args $idx [expr $idx + 1]]
  }
  set res [text $pathName -cursor arrow -highlightthickness 0 -font font_Regular]
  if {[llength $args] > 0} {
    $pathName configure {*}$args
  }
  $pathName tag configure header -font font_Bold
  ::applyThemeStyle $style $pathName
  return $res
}

# Create a canvas and apply to it the current ttk style.
proc ttk_canvas {pathName args} {
  set res [canvas $pathName {*}$args]
  ::applyThemeStyle Treeview $pathName
  return $res
}

# Create an item into a widget (i.e. a canvas) and apply to it the current ttk style.
# TODO: find a better way to do this and re-apply when <<ThemeChanged>>
proc ttk_create {pathName type x y args} {
  if {"-fill" ni $args} {
    lappend args "-fill"
    lappend args [ttk::style lookup Treeview -foreground "" black]
  }
  $pathName create $type $x $y {*}$args
}

# Apply the theme's background color to a widget
proc applyThemeColor_background { widget } {
  set bgcolor [ttk::style lookup . -background "" #d9d9d9]
  $widget configure -background $bgcolor
  bind $widget <<ThemeChanged>> "::applyThemeColor_background $widget"
}

# Apply a ttk style to a tk widget
proc applyThemeStyle {style widget} {
  set exclude [list "-font"]
  set options [ttk::style configure .]
  lappend options {*}[ttk::style configure $style]

  foreach {option value} $options {
    if {$option in $exclude} { continue }
    catch { $widget configure $option $value }
  }
  bind $widget <<ThemeChanged>> "::applyThemeStyle $style $widget"
}

image create photo flag_unknown -data {
      iVBORw0KGgoAAAANSUhEUgAAABgAAAAMCAYAAAB4MH11AAAABmJLR0QA/wD/AP+gvaeTAAAACXBIWXMAAC4jAAAuIw
      F4pT92AAAAB3RJTUUH4wQHCTMzcDliXAAAABJJREFUOMtjYBgFo2AUjIKBBwAEjAABIobxpQAAAABJRU5ErkJggg==
}

proc getFlagImage { countryID { returnUnknowFlag no } } {
  set cflag "flag_[string tolower [string range $countryID 0 2]]"
  # preset unkown flag (empty transparent image 24x12)
  set country flag_unknown
  if { $cflag eq [info commands $cflag] } {
    # flag exists, use it
    set country $cflag
  } else {
    # flag does not exist, try to load it
    set dname [file join $::scidImgDir flags $cflag.gif]
    if { [file exists $dname] } {
      image create photo $cflag -file $dname
      set country $cflag
    } elseif { $returnUnknowFlag == "no" } {
      #no flag is needed, return nothing
      set country ""
    }
  }
  return $country
}

# Set numeric format
sc_info decimal $::locale(numeric)

# Start in the clipbase, if no database is loaded at startup.
set ::clipbase_db [sc_info clipbase]
sc_base switch $::clipbase_db
set ::curr_db [sc_base current]


# end.tcl runs the startup sequence: it creates the menus, restores the layout
# and opens the default windows, so it must come after every file whose
# commands it can call. It used to sit among the tool modules and worked only
# because none of them was reachable from startup; the review modules are.
set tcl_files {
dnd/tkdnd.tcl
dnd/tkdnd_unix.tcl
dnd/tkdnd_windows.tcl
language.tcl
errors.tcl
utils.tcl
utils/date.tcl
utils/font.tcl
utils/graph.tcl
utils/history.tcl
utils/pane.tcl
utils/sound.tcl
utils/string.tcl
utils/chessboard.tcl
utils/chess960.tcl
utils/validate.tcl
utils/win.tcl
utils/colorpicker.tcl
enginecfg.tcl
enginecomm.tcl
chart.tcl
misc.tcl
htext.tcl
file.tcl
file/finder.tcl
file/epd.tcl
file/bookmark.tcl
file/recent.tcl
file/spellchk.tcl
file/maint.tcl
file/rtf.tcl
edit.tcl
game.tcl
windows.tcl
windows/gamelist.tcl
windows/pgn.tcl
windows/preferences.tcl
windows/book.tcl
windows/comment.tcl
windows/eco.tcl
windows/engine.tcl
windows/stats.tcl
windows/tree_columns.tcl
windows/tree.tcl
windows/crosstab.tcl
windows/pfinder.tcl
windows/tourney.tcl
windows/switcher.tcl
windows/pgnviewer.tcl
windows/merged.tcl
windows/stackedit.tcl
dbselect.tcl
searchsets.tcl
search/stack.tcl
mergedlist.tcl
search/search.tcl
search/board.tcl
search/cql_kit.tcl
search/cql.tcl
search/header.tcl
search/tagvalues.tcl
search/material.tcl
search/comments.tcl
tools/import.tcl
tools/optable.tcl
tools/preport.tcl
tools/pinfo.tcl
tools/enginenowin.tcl
tools/enginelist.tcl
tools/lucaschess.tcl
tools/graphs.tcl
tools/ptracker.tcl
tools/twic.tcl
tools/dbdownload.tcl
tools/lichess.tcl
tools/lichess_tournament.tcl
tools/chesscom.tcl
help/help.tcl
help/tips.tcl
tools/quickfind_core.tcl
tools/quickfind_ui.tcl
keyboard.tcl
menu_help.tcl
menus.tcl
hyprland-menus.tcl
menu-focus.tcl
board.tcl
board3d.tcl
windows/game3d.tcl
windows/present.tcl
windows/webserver.tcl
move.tcl
main.tcl
tools/uci_format.tcl
tools/pv_text.tcl
tools/stored_eval.tcl
tools/lichess_eval.tcl
tools/lichess_puzzles.tcl
tools/lichess_openex.tcl
tools/lichess_study.tcl
tools/cloud_engine.tcl
tools/engine_download.tcl
tools/study_download.tcl
tools/download_manager.tcl
tools/auto_comment.tcl
tools/multicomp.tcl
tools/sergame.tcl
tools/fics.tcl
tools/xfcc_eval.tcl
tools/iccf.tcl
tools/lss.tcl
tools/opening.tcl
tools/tactics.tcl
tools/move_labels.tcl
tools/score_seed.tcl
tools/engine_limits.tcl
tools/comment_colors.tcl
tools/game_review.tcl
tools/review_report.tcl
tools/review_driver.tcl
tools/review_cloud.tcl
tools/review_verify.tcl
tools/review_annotate.tcl
tools/review_ui.tcl
tools/review_progress.tcl
tools/review_progress_ui.tcl
tools/finish_game.tcl
tools/comment_facts.tcl
tools/review_coach.tcl
tools/review_prose.tcl
tools/review_threat.tcl
tools/epd_analysis.tcl
tools/tablebase.tcl
tools/batch_annotate.tcl
tools/rapid_annotate.tcl
tools/woodpecker_core.tcl
tools/woodpecker_set.tcl
tools/woodpecker_eval.tcl
tools/woodpecker_ui.tcl
tools/opening_builder_core.tcl
tools/opening_builder.tcl
tools/opening_builder_ui.tcl
updatecheck.tcl
end.tcl
}

if {$macOS} {
  lappend tcl_files dnd/tkdnd_macosx.tcl
}

foreach f $tcl_files {
  source -encoding utf-8 [file nativename [file join $::scidTclDir "$f"]]
}

# User plugins: every *.tcl file in <user folder>/plugins, loaded in name order
# after Scid's own files and before any database is opened.
# A plugin that fails to load is reported and skipped.
set _pluginDir [file join $::scidUserDir plugins]
foreach f [lsort [glob -nocomplain -types f -directory $_pluginDir *.tcl]] {
  if {[catch {source -encoding utf-8 $f} _err]} {
    catch { puts stderr "Warning: plugin [file tail $f] failed to load - $_err" }
    after idle [list tk_messageBox -icon warning -type ok -title "scidCommunity" \
        -message "Plugin [file tail $f] failed to load:\n\n$_err"]
  }
}
unset -nocomplain _pluginDir _err

###
### End of file: start.tcl
