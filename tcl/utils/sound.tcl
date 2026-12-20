### sound.tcl
### Functions for playing sound files to announce moves.
### Part of Scid. Copyright (C) Shane Hudson 2004.
### Copyright (C) 2013-2024 Fulvio Benini, whelanh
###
### Uses the free Tcl/Tk sound package "Snack" if available.
### If not, it falls back to system-native audio players (aplay, paplay, afplay, powershell).

namespace eval ::utils::sound {}

set ::utils::sound::backend "none"
set ::utils::sound::pipe ""
set ::utils::sound::hasSound 0
set ::utils::sound::isPlayingSound 0
set ::utils::sound::currentSound ""
set ::utils::sound::playToken 0
set ::utils::sound::finishTimer ""
set ::utils::sound::watchdogTimer ""
if {![info exists ::utils::sound::moveSoundOnly]} { set ::utils::sound::moveSoundOnly 0 }
set ::utils::sound::soundQueue {}
set ::utils::sound::soundFiles [list \
    King Queen Rook Bishop Knight CastleQ CastleK Back Mate Promote Check \
    a b c d e f g h x 1 2 3 4 5 6 7 8 move alert \
    move_check move_castling move_capture move_promotion move_normal \
    cue_brilliant cue_good cue_interesting cue_dubious cue_mistake cue_blunder \
    cue_comment]

# themeSoundNames: the only sound names a theme may override. These are the
# move/event sounds; everything else (the spoken piece, file, rank and other
# announcement tokens) always comes from the base sound folder, so a custom
# theme can't accidentally replace a spoken token such as "a" or "King".
set ::utils::sound::themeSoundNames [list \
    move move_normal move_capture move_castling move_check move_promotion \
    Check Mate \
    cue_brilliant cue_good cue_interesting cue_dubious cue_mistake cue_blunder \
    cue_comment]

# annotationCues: when stepping forward onto a move, play a cue for its
# annotation symbol (!!, !, !?, ?!, ?, ??) and another when it has a comment,
# so a reader replaying a game - on an e-board, say - knows when to look at the
# screen. Sounds rather than words: a cue means the same in every language.
if {![info exists ::utils::sound::annotationCues]} { set ::utils::sound::annotationCues 0 }
# playedMove: set while a move the reader played (with the mouse, or on an
# e-board) is being followed in the game; see AnnounceForward.
set ::utils::sound::playedMove 0

# The cue of each move-quality NAG, by code (1 !, 2 ?, 3 !!, 4 ??, 5 !?, 6 ?!).
array set ::utils::sound::nagCue {
  3 cue_brilliant 1 cue_good 5 cue_interesting
  6 cue_dubious 2 cue_mistake 4 cue_blunder
}

# soundTheme: an optional sound theme (a subdirectory name under themesDir).
# An empty value means "use only the base sound folder".
if {![info exists ::utils::sound::soundTheme]} { set ::utils::sound::soundTheme "" }
set ::utils::sound::themesDir [file nativename [file join $::scidShareDir sounds themes]]

# soundMap
#   Maps characters in a move to sounds.
array set ::utils::sound::soundMap {
  K King Q Queen R Rook B Bishop N Knight k CastleK q CastleQ
  x x U Back # Mate = Promote  + Check alert alert
  a a b b c c d d e e f f g g h h
  1 1 2 2 3 3 4 4 5 5 6 6 7 7 8 8
} 

# ::utils::sound::Setup
#   Called once at startup to detect audio capabilities.
proc ::utils::sound::Setup {} {
  variable hasSound
  variable soundFiles
  variable backend
  variable pipe

  set hasSound 0
  set backend "none"

  # 1. Try Snack
  if {![catch {package require snack 2.0}]} {
    set backend "snack"
    set hasSound 1
    foreach soundFile $soundFiles {
      ::snack::sound sound_$soundFile
    }
  }

  # 2. Try scidsnd.exe on Windows
  if {! $hasSound && $::windowsOS} {
    if {![catch {set pipe [open "| scidsnd.exe" "r+"]}]} {
      set backend "scidsnd"
      set hasSound 1
      fconfigure $pipe -blocking 0 -buffering line
      fileevent $pipe readable [list ::utils::sound::ScidsndReadable ""]
    }
  }

  # 3. Try System Players
  if {! $hasSound} {
    if {$::windowsOS} {
      set backend "powershell"
      set hasSound 1
    } elseif {$::macOS} {
      if {[auto_execok afplay] != ""} {
        set backend "afplay"
        set hasSound 1
      }
    } else {
      # Linux/Unix.
      # pw-play uses native PipeWire protocol which doesn't work in Flatpak sandboxes.
      # paplay uses PulseAudio protocol which works with --socket=pulseaudio.
      set players {paplay pw-play aplay canberra-gtk-play}
      if {[info exists ::env(FLATPAK_ID)]} {
        # Exclude pw-play in Flatpak - it can't connect via native PipeWire protocol
        set players {paplay aplay canberra-gtk-play}
      }
      foreach p $players {
        if {[auto_execok $p] != ""} {
          set backend $p
          set hasSound 1
          break
        }
      }
    }
  }

  if {$hasSound} {
    # Self-healing: if the saved soundFolder is not readable, try to reset it to the default
    if {! [file isdirectory $::utils::sound::soundFolder] || [::utils::sound::ReadFolder] == 0} {
      set defaultFolder [file normalize [file join $::scidShareDir sounds]]
      if {[file isdirectory $defaultFolder]} {
        set ::utils::sound::soundFolder $defaultFolder
      }
    }
    ::utils::sound::ReadFolder

    # In Snap strict confinement, XDG_RUNTIME_DIR is overridden to a snap-specific
    # subdirectory. We must use the REAL user socket path instead.
    if {[info exists ::env(SNAP)]} {
      if {![catch {set uid [exec id -u]} err]} {
        set pulseSocket "/run/user/$uid/pulse/native"
        if {[file exists $pulseSocket]} {
          set ::env(PULSE_SERVER) "unix:$pulseSocket"
        }
      }
    }

    # In Flatpak, the PulseAudio socket is provided via --socket=pulseaudio
    # but we need to ensure PULSE_SERVER points to the correct location.
    # Flatpak typically sets this automatically, but if not, try the default path.
    if {[info exists ::env(FLATPAK_ID)]} {
      if {![catch {set uid [exec id -u]} err]} {
        # Try the standard PipeWire/PulseAudio socket location
        set pulseSocket "/run/user/$uid/pulse/native"
        if {[file exists $pulseSocket] && ![info exists ::env(PULSE_SERVER)]} {
          set ::env(PULSE_SERVER) "unix:$pulseSocket"
        }
      }
    }
  }
}

# ::utils::sound::ListThemes
#   Returns the sorted list of available sound themes (subdirectory names under
#   themesDir). Bundled Lichess themes live here, and a user can drop a folder
#   of their own move/event sounds into the same place to add a custom theme.
proc ::utils::sound::ListThemes {} {
  variable themesDir
  set themes {}
  if {[file isdirectory $themesDir]} {
    foreach d [lsort [glob -nocomplain -directory $themesDir -type d *]] {
      lappend themes [file tail $d]
    }
  }
  return $themes
}

# ::utils::sound::SoundFile
#   Resolves the full path of a sound "name" (without the .wav extension),
#   honouring the active theme. The annotation cues (cue_*) are not spoken, so
#   one set serves every language: a sound folder without them, such as the
#   deutsch_sounds folder that German switches to (updateSoundFolderForLanguage),
#   uses those shipped in the base sounds directory. Returns "" when the file
#   is found nowhere.
proc ::utils::sound::SoundFile {name} {
  variable soundFolder
  variable soundTheme
  variable themesDir
  variable themeSoundNames
  if {$soundTheme ne "" && $name in $themeSoundNames} {
    set themed [file join $themesDir $soundTheme "$name.wav"]
    if {[file readable $themed]} {
      return $themed
    }
  }
  set base [file join $soundFolder "$name.wav"]
  if {[file readable $base]} {
    return $base
  }
  if {[string match cue_* $name]} {
    set shipped [file join $::scidShareDir sounds "$name.wav"]
    if {[file readable $shipped]} {
      return $shipped
    }
  }
  return ""
}

# ::utils::sound::ReadFolder
#   Reads sound files from the specified directory.
proc ::utils::sound::ReadFolder {{newFolder ""}} {
  variable soundFiles
  variable soundFolder
  variable backend
  
  if {$newFolder != ""} { set soundFolder $newFolder }
  
  set count 0
  foreach soundFile $soundFiles {
    set f [SoundFile $soundFile]
    if {$f ne "" && [file readable $f]} {
      if {$backend == "snack"} {
        sound_$soundFile configure -file $f
      }
      incr count
    }
  }
  return $count
}

# ::utils::sound::GetMoveSoundFile
#   Given an untranslated SAN move string, returns the appropriate
#   sound_move_* name for moveSoundOnly mode. Priority:
#   castling > promotion > check/mate > capture > normal
proc ::utils::sound::GetMoveSoundFile {move} {
  # Castling
  if {[string range $move 0 4] == "O-O-O" || [string range $move 0 2] == "O-O"} {
    set candidate "sound_move_castling"
  } elseif {[string first "=" $move] >= 0} {
    # Promotion (e.g. e8=Q or e8=Q+)
    set candidate "sound_move_promotion"
  } elseif {[string last "+" $move] >= 0 || [string last "#" $move] >= 0} {
    # Check or checkmate
    set candidate "sound_move_check"
  } elseif {[string first "x" $move] >= 0} {
    # Capture
    set candidate "sound_move_capture"
  } else {
    set candidate "sound_move_normal"
  }
  # Fall back to generic move sound if specific file is missing
  set name [string range $candidate 6 end]
  if {[SoundFile $name] eq ""} {
    return "sound_move"
  }
  return $candidate
}

proc ::utils::sound::AnnounceMove {move} {
  variable hasSound
  variable soundMap
  
  if {! $hasSound} { return }

  # Save original move for move-type sound detection before any rewriting
  set originalMove $move
  
  if {[string range $move 0 4] == "O-O-O"} { set move q }
  if {[string range $move 0 2] == "O-O"} { set move k }
  set move [::untrans $move]
  set parts [split $move ""]
  set soundList {}
  foreach part $parts {
    if {[info exists soundMap($part)]} {
      lappend soundList sound_$soundMap($part)
    }
  }
  if {[llength $soundList] > 0} {
    CancelSounds
    if {$::utils::sound::moveSoundOnly} {
      PlaySound [GetMoveSoundFile $originalMove]
    } else {
      foreach s $soundList {
        PlaySound $s
      }
    }
  }
}

proc ::utils::sound::AnnounceNewMove {move} {
  if {$::utils::sound::announceNew || $::utils::sound::moveSoundOnly} { AnnounceMove $move }
}

# ::utils::sound::CuesFor
#   The cues for a move's annotations: one for its move-quality symbol (the
#   first, if it has several), then one if it has a comment. @p nags is a list
#   in any of the forms the game gives them: "!", "$1" or "1". A comment that
#   holds nothing but [%...] commands (a clock, an evaluation, an arrow) is
#   data for the program, not a note for the reader, and has no cue.
proc ::utils::sound::CuesFor {nags comment} {
  variable nagCue
  set cues {}
  foreach nag $nags {
    switch -- $nag {
      !! { set code 3 }  ! { set code 1 }  !? { set code 5 }
      ?! { set code 6 }  ? { set code 2 }  ?? { set code 4 }
      default {
        if {![regexp {^\$?([0-9]+)$} $nag -> code]} { continue }
      }
    }
    if {[info exists nagCue($code)]} {
      lappend cues $nagCue($code)
      break
    }
  }
  if {[string trim [regsub -all {\[%[^\]]*\]} $comment ""]] ne ""} {
    lappend cues cue_comment
  }
  return $cues
}

# ::utils::sound::AnnounceForwardFrom
#   A step forward onto @p move, whose annotations are @p nags and @p comment:
#   the move's own sound if it is announced, then its cues.
#   @p announce says whether the move itself is announced; "" means as the
#   forward-step options say.
proc ::utils::sound::AnnounceForwardFrom {move nags comment {announce ""}} {
  if {! $::utils::sound::hasSound} { return }
  set cues {}
  if {$::utils::sound::annotationCues} {
    set cues [CuesFor $nags $comment]
  }
  if {$announce eq ""} {
    set announce [expr {$::utils::sound::announceForward || $::utils::sound::moveSoundOnly}]
  }
  if {$announce} {
    AnnounceMove $move
  } elseif {[llength $cues]} {
    # Stepping on before the last cue ended: this move's cues replace it.
    CancelSounds
  }
  foreach cue $cues {
    PlaySound sound_$cue
  }
}

# ::utils::sound::AnnounceForward
#   A step forward in the main game: the annotations are those of the move
#   just made, the one the position now follows.
#   A move the reader played that was already the game's next move is a step
#   forward too, but it is also a new move on the board: it is said if either
#   kind of move is announced. It is announced here, once, so its cues follow
#   it; a second announcement would cut them off, or play them twice.
proc ::utils::sound::AnnounceForward {move {announce ""}} {
  if {! $::utils::sound::hasSound} { return }
  if {$announce eq "" && $::utils::sound::playedMove && $::utils::sound::announceNew} {
    set announce 1
  }
  set nags {}
  set comment ""
  if {$::utils::sound::annotationCues} {
    catch { set nags [sc_pos getNags] }
    catch { set comment [sc_pos getComment] }
  }
  AnnounceForwardFrom $move $nags $comment $announce
}

proc ::utils::sound::AnnounceBack {} {
  if {$::utils::sound::announceBack || $::utils::sound::moveSoundOnly} { AnnounceMove U }
}

# ::utils::sound::SoundFinished
#   Marks the active sound complete and schedules the next queued sound.
#   @p token, when given, guards against a retired callback clearing a newer
#   sound started after CancelSounds.
proc ::utils::sound::SoundFinished {{token ""}} {
  if {$token ne "" && $token != $::utils::sound::playToken} { return }
  if {$::utils::sound::watchdogTimer ne ""} {
    after cancel $::utils::sound::watchdogTimer
    set ::utils::sound::watchdogTimer ""
  }
  if {$::utils::sound::finishTimer ne ""} {
    after cancel $::utils::sound::finishTimer
    set ::utils::sound::finishTimer ""
  }
  set ::utils::sound::isPlayingSound 0
  set ::utils::sound::currentSound ""
  # Add a small delay (150ms) between concatenated sounds
  after 150 ::utils::sound::CheckSoundQueue
}

# ::utils::sound::CuePending
#   True while an annotation cue (sound_cue_*) is playing or still queued
#   behind an earlier sound. Returns 0 when sound is off.
proc ::utils::sound::CuePending {} {
  variable hasSound
  variable currentSound
  variable soundQueue
  if {!$hasSound} { return 0 }
  if {[string match sound_cue_* $currentSound]} { return 1 }
  foreach s $soundQueue {
    if {[string match sound_cue_* $s]} { return 1 }
  }
  return 0
}

# ::utils::sound::ScidsndReadable
#   Reads one completion line from scidsnd.exe and finishes @p token when it
#   still owns playback. Passing "" drains stale lines while idle or cancelled.
proc ::utils::sound::ScidsndReadable {token} {
  variable pipe
  if {$pipe eq ""} { return }
  if {[catch {gets $pipe line} len]} {
    catch {fileevent $pipe readable {}}
    if {$token ne ""} {
      ::utils::sound::SoundFinished $token
    }
    return
  }
  if {$len < 0} {
    if {[eof $pipe]} {
      catch {fileevent $pipe readable {}}
      if {$token ne ""} {
        ::utils::sound::SoundFinished $token
      }
    }
    return
  }
  if {$token ne ""} {
    ::utils::sound::SoundFinished $token
  }
}

# ::utils::sound::CancelSounds
#   Stops playback and clears the queue. @p token, when given (the Snack
#   watchdog), cancels only the playback instance that armed it.
proc ::utils::sound::CancelSounds {{token ""}} {
  variable backend
  variable pipe
  variable hasSound
  
  if {! $hasSound} { return }
  if {$token ne "" && $token != $::utils::sound::playToken} { return }
  incr ::utils::sound::playToken
  if {$::utils::sound::watchdogTimer ne ""} {
    after cancel $::utils::sound::watchdogTimer
    set ::utils::sound::watchdogTimer ""
  }
  if {$::utils::sound::finishTimer ne ""} {
    after cancel $::utils::sound::finishTimer
    set ::utils::sound::finishTimer ""
  }

  if {$backend == "snack"} {
    snack::audio stop
  } elseif {$backend == "scidsnd"} {
    fileevent $pipe readable [list ::utils::sound::ScidsndReadable ""]
    puts $pipe "stop"
  }
  # Note: External system players usually play short files rapidly;
  # killing them might be more complex than worth for move sounds.
  # PowerShell plays asynchronously; stopping mid-playback is not practical.
  
  set ::utils::sound::soundQueue {}
  set ::utils::sound::isPlayingSound 0
  set ::utils::sound::currentSound ""
}

proc ::utils::sound::PlaySound {sound} {
  if {! $::utils::sound::hasSound} { return }
  lappend ::utils::sound::soundQueue $sound
  after idle ::utils::sound::CheckSoundQueue
}

# ::utils::sound::WavDurationMs
#   Returns the duration of a PCM .wav file in milliseconds by walking its RIFF
#   chunks. The Snack backend already knows when a sound ends (its -command
#   callback), but the external players (aplay/paplay/afplay/powershell) are
#   started in the background and need this so the next sound can be queued at
#   the right time instead of after a fixed guess (which made longer spoken
#   words overlap). Falls back to a conservative default if the header can't
#   be parsed.
proc ::utils::sound::WavDurationMs {f} {
  set default 450
  if {[catch {set fp [open $f rb]} e]} { return $default }
  set result $default
  if {![catch {
    if {[read $fp 4] ne "RIFF"} { error "not a RIFF file" }
    read $fp 4 ; # RIFF chunk size (unused)
    if {[read $fp 4] ne "WAVE"} { error "not a WAVE file" }
    set byteRate 0
    while {![eof $fp]} {
      set id [read $fp 4]
      if {[string length $id] < 4} { break }
      if {[catch {binary scan [read $fp 4] i size} e]} { break }
      if {$size < 0} { break }
      if {$id eq "fmt "} {
        # fmt chunk: byte rate is at offset 8 (after format, channels, rate)
        set fmt [read $fp $size]
        if {[string length $fmt] >= 12} {
          binary scan [string range $fmt 8 11] i byteRate
        }
      } elseif {$id eq "data"} {
        if {$byteRate > 0} {
          set result [expr {int(round($size * 1000.0 / $byteRate))}]
        }
        break
      } else {
        # Skip an unknown chunk (e.g. LIST); pad to an even size.
        set skip $size
        if {$size % 2 == 1} { incr skip }
        seek $fp $skip current
      }
    }
  } err]} {
    # Keep the default on any parse failure.
  }
  close $fp
  return $result
}

proc ::utils::sound::CheckSoundQueue {} {
  variable soundQueue
  variable isPlayingSound
  variable backend
  variable pipe

  if {$isPlayingSound} { return }
  if {[llength $soundQueue] == 0} { return }
  
  set next [lindex $soundQueue 0]
  set soundQueue [lrange $soundQueue 1 end]
  set isPlayingSound 1
  set ::utils::sound::currentSound $next
  set token [incr ::utils::sound::playToken]
  if {$::utils::sound::watchdogTimer ne ""} {
    after cancel $::utils::sound::watchdogTimer
    set ::utils::sound::watchdogTimer ""
  }
  if {$::utils::sound::finishTimer ne ""} {
    after cancel $::utils::sound::finishTimer
    set ::utils::sound::finishTimer ""
  }
  
  set name [string range $next 6 end]
  set f [SoundFile $name]
  if {$f eq "" || ! [file readable $f]} {
    set isPlayingSound 0
    set ::utils::sound::currentSound ""
    after idle ::utils::sound::CheckSoundQueue
    return
  }

  if {$backend == "snack"} {
    catch { $next play -blocking 0 -command [list ::utils::sound::SoundFinished $token] }
    set ::utils::sound::watchdogTimer [after 5000 [list ::utils::sound::CancelSounds $token]]
  } elseif {$backend == "scidsnd"} {
    fileevent $pipe readable [list ::utils::sound::ScidsndReadable $token]
    puts $pipe "[file nativename $f]"
  } elseif {$backend == "powershell"} {
    # Windows PowerShell backend - uses .NET SoundPlayer for async playback
    set nativePath [file nativename $f]
    # Escape single quotes for PowerShell string literal (double them)
    set escapedPath [string map {' ''} $nativePath]
    set cmd "powershell -Command \"(New-Object Media.SoundPlayer '$escapedPath').PlayAsync()\""
    if {[catch { exec {*}$cmd & } err]} {
      puts stderr "scidCommunity sound error (powershell): $err"
      set isPlayingSound 0
      set ::utils::sound::currentSound ""
      after idle ::utils::sound::CheckSoundQueue
      return
    }
    # PowerShell cold-start is slow (~400-600ms); the delay covers that startup
    # plus the sound's actual length, so the next sound isn't started too early.
    set ::utils::sound::finishTimer [after [expr {[::utils::sound::WavDurationMs $f] + 450}] \
      [list ::utils::sound::SoundFinished $token]]
  } elseif {$backend == "afplay"} {
    catch { exec afplay $f & }
    set ::utils::sound::finishTimer [after [::utils::sound::WavDurationMs $f] \
      [list ::utils::sound::SoundFinished $token]]
  } else {
    # Linux players: aplay, paplay, etc.
    # In Snap, run synchronously so we can capture errors from the live app (interfaces active).
    # For normal native builds, still background it for UI responsiveness.
    if {[info exists ::env(SNAP)]} {
      after idle [list apply {{backend f token} {
        if {$token != $::utils::sound::playToken} { return }
        if {[catch { exec $backend $f } err]} {
          puts stderr "scidCommunity sound error ($backend): $err"
        }
        ::utils::sound::SoundFinished $token
      }} $backend $f $token]
    } else {
      if {[catch { exec $backend $f & } err]} {
        puts stderr "scidCommunity sound error ($backend): $err"
      }
      set ::utils::sound::finishTimer [after [::utils::sound::WavDurationMs $f] \
        [list ::utils::sound::SoundFinished $token]]
    }
  }
}

proc ::utils::sound::UpdateOptions {mode} {
  if {$mode == "mso"} {
    if {$::utils::sound::moveSoundOnly} {
      set ::utils::sound::announceNew 0
      set ::utils::sound::announceForward 0
      set ::utils::sound::announceBack 0
    }
  } else {
    if {$::utils::sound::announceNew || $::utils::sound::announceForward || $::utils::sound::announceBack} {
      set ::utils::sound::moveSoundOnly 0
    }
  }
}

# ::utils::sound::ThemeDisplayName
#   Returns the human-readable label for a theme folder. A theme may provide a
#   file named "name" in its directory (first non-empty line is the label);
#   otherwise the folder name itself is used.
proc ::utils::sound::ThemeDisplayName {folder} {
  variable themesDir
  set nameFile [file join $themesDir $folder name]
  if {[file readable $nameFile]} {
    if {![catch {set fp [open $nameFile r]} e]} {
      set line [string trim [gets $fp]]
      close $fp
      if {$line ne ""} { return $line }
    }
  }
  return $folder
}

# ::utils::sound::ThemeValues
#   Display labels for the theme dropdown: the "Default" entry first, followed
#   by each available theme's display name (in the same order as ListThemes).
proc ::utils::sound::ThemeValues {} {
  set vals [list [tr SoundsThemeDefault]]
  foreach folder [::utils::sound::ListThemes] {
    lappend vals [::utils::sound::ThemeDisplayName $folder]
  }
  return $vals
}

# ::utils::sound::ThemeIndex
#   Index into ThemeValues for the given theme ("" selects the default entry).
proc ::utils::sound::ThemeIndex {theme} {
  set themes [::utils::sound::ListThemes]
  if {$theme eq ""} { return 0 }
  set i [lsearch -exact $themes $theme]
  if {$i < 0} { return 0 }
  return [expr {$i + 1}]
}

# ::utils::sound::ApplyTheme
#   Sets the active sound theme and re-reads the sound files so the Snack
#   backend points at the themed files. The other backends resolve files at
#   play time via SoundFile, so they pick up the change immediately.
proc ::utils::sound::ApplyTheme {theme} {
  variable soundTheme
  set soundTheme $theme
  catch { ::utils::sound::ReadFolder }
}

proc ::utils::sound::OnThemeSelected { w } {
  set idx [$w current]
  if {$idx <= 0} {
    ::utils::sound::ApplyTheme ""
  } else {
    set themes [::utils::sound::ListThemes]
    ::utils::sound::ApplyTheme [lindex $themes [expr {$idx - 1}]]
    # A Lichess-style theme is event-based, so enable "Move sound only"
    # automatically. The user can still untick it afterwards.
    set ::utils::sound::moveSoundOnly 1
    ::utils::sound::UpdateOptions mso
  }
}

proc ::utils::sound::OptionsDialog { w } {
     if { ! $::utils::sound::hasSound} {
        ttk::label $w.status -text [tr SoundsSoundDisabled]
        pack $w.status -side bottom
    } else {
        variable backend
        ttk::label $w.backend -text "Audio Backend: $backend" -foreground gray
        pack $w.backend -side bottom -pady 5
    }
    ttk::frame $w.themeRow
    ttk::label $w.themeRow.l -text [tr SoundsTheme]
    ttk::combobox $w.themeRow.c -state readonly -values [::utils::sound::ThemeValues] -width 20
    $w.themeRow.c current [::utils::sound::ThemeIndex $::utils::sound::soundTheme]
    bind $w.themeRow.c <<ComboboxSelected>> [list ::utils::sound::OnThemeSelected $w.themeRow.c]
    ttk::label $w.themeHelp -text [tr SoundsThemeHelp]
    pack $w.themeRow.l $w.themeRow.c -side left -anchor w -padx "0 5"
    pack $w.themeRow -side top -anchor w -pady "2 0"
    pack $w.themeHelp -side top -anchor w
    ttk::checkbutton $w.mso -variable ::utils::sound::moveSoundOnly -text [tr SoundsMoveSoundOnly] \
        -command { ::utils::sound::UpdateOptions mso }
    ttk::checkbutton $w.n -variable ::utils::sound::announceNew -text [tr SoundsAnnounceNew] \
        -command { ::utils::sound::UpdateOptions ann }
    ttk::checkbutton $w.f -variable ::utils::sound::announceForward -text [tr SoundsAnnounceForward] \
        -command { ::utils::sound::UpdateOptions ann }
    ttk::checkbutton $w.b -variable ::utils::sound::announceBack -text [tr SoundsAnnounceBack] \
        -command { ::utils::sound::UpdateOptions ann }
    ttk::checkbutton $w.cues -variable ::utils::sound::annotationCues -text [tr SoundsAnnotationCues]
    pack $w.mso $w.n $w.f $w.b $w.cues -side top -anchor w -padx "0 5"
}

proc ::utils::sound::GetDialogChooseFolder { widget } {
    set newFolder [tk_chooseDirectory \
                       -initialdir $::utils::sound::soundFolder \
                       -title "scidCommunity: $::tr(SoundsFolder)" -parent [winfo toplevel $widget] ]
    if {$newFolder != "" && $newFolder != $::utils::sound::soundFolder } {
        if { [::utils::sound::OptionsDialogChooseFolder $newFolder] } {
            $widget delete 0 end
            $widget insert end $newFolder
        }
    }
}

proc ::utils::sound::OptionsDialogChooseFolder { newFolder } {
    set ::utils::sound::soundFolder [file nativename $newFolder]
    set numSoundFiles [::utils::sound::ReadFolder]
    tk_messageBox -title "scidCommunity: Sound Files" -type ok -icon info -parent .resDialog \
        -message "Found $numSoundFiles of [llength $::utils::sound::soundFiles] sound files in $::utils::sound::soundFolder"
    return $numSoundFiles
}

proc ::utils::sound::OptionsDialogOK {} {
  variable soundFolder
  set w .soundOptions
  catch {grab release $w}
  destroy $w
  set isNewSoundFolder 0
  if {$soundFolder != $::utils::sound::soundFolder_temp} {
    set isNewSoundFolder 1
  }
  foreach v {soundFolder announceNew announceForward announceBack} {
    set ::utils::sound::$v [set ::utils::sound::${v}_temp]
  }
  if {$isNewSoundFolder  &&  $soundFolder != ""} {
    set numSoundFiles [::utils::sound::ReadFolder]
    tk_messageBox -title "scidCommunity: Sound Files" -type ok -icon info \
        -message "Found $numSoundFiles of [llength $::utils::sound::soundFiles] sound files in $::utils::sound::soundFolder"
  }
}

::utils::sound::Setup
