# Copyright (C) 2025-2026 Hugh Whelan
# SPDX-License-Identifier: GPL-2.0-or-later

######################################################################
#
# lichess_tournament.tcl: Monitor live Lichess tournament broadcasts
#
# Downloads and displays live tournament games from Lichess broadcasts,
# with automatic polling of ongoing games every minute.
#
######################################################################

namespace eval ::lichess_tournament {
  variable downloading 0
  variable fetching_broadcasts 0
  variable tempDir ""
  variable currentTournamentUrl ""
  variable currentTournamentPgnUrl ""
  variable tournamentModeActive 0
  variable liveGameTimers [dict create]
  variable gamePollingData [dict create]
  # Verbose logging toggle (set to 1 to enable)
  variable verbose 0
  variable refreshInterval 60000
  variable autoUpdateBoard 1
  variable isPaused 0
  variable lastHandledGameKey ""
}

# Internal helper to log when verbose is enabled
proc ::lichess_tournament::vlog {msg} {
  if {[info exists ::lichess_tournament::verbose] && $::lichess_tournament::verbose} {
    puts $msg
  }
}

# lichess_tournament::openTournament
#   Main entry point: fetch broadcasts and show tournament selection dialog
#
proc ::lichess_tournament::openTournament {} {
  if {$::lichess_tournament::fetching_broadcasts} {
    tk_messageBox -icon warning -type ok -title "Lichess Tournament" \
      -message "Fetching broadcasts list. Please wait."
    return
  }
  
  set ::lichess_tournament::fetching_broadcasts 1
  catch {.menu.file entryconfig "Open Lichess Tournament*" -state disabled}
  
  # Fetch the broadcasts list asynchronously
  if {[catch {
    ::lichess_tournament::fetchBroadcastsList
  } err]} {
    set ::lichess_tournament::fetching_broadcasts 0
    catch {.menu.file entryconfig "Open Lichess Tournament*" -state normal}
    tk_messageBox -icon error -type ok -title "Lichess Tournament Error" \
      -message "Error fetching broadcasts list:\n$err"
    return
  }
}

# lichess_tournament::downloadUrl
#   Save url to file with the first transport this platform has.
#   Errors when the transfer fails or leaves the file empty, so a blocked or
#   missing resource is reported instead of being read as an empty answer.
#
proc ::lichess_tournament::downloadUrl {url file} {
  if {[auto_execok curl] ne ""} {
    # -f turns an HTTP error status into an exit status; without it curl saves
    # the "404 - Resource not found" body as if it were the file.
    if {[catch {exec curl -L -s -f -o $file $url 2>@1} err]} {
      error "curl download failed: $err"
    }
  } elseif {[auto_execok wget] ne ""} {
    if {[catch {exec wget -q -O $file $url 2>@1} err]} {
      error "wget download failed: $err"
    }
  } elseif {[info exists ::windowsOS] && $::windowsOS && [auto_execok powershell] ne ""} {
    set ::env(SAFE_DL_URL) $url
    set ::env(SAFE_DL_FILE) $file
    if {[catch {
      exec powershell -NoLogo -NoProfile -Command {Invoke-WebRequest -Uri $env:SAFE_DL_URL -OutFile $env:SAFE_DL_FILE} 2>@1
    } err]} {
      error "PowerShell download failed: $err"
    }
  } else {
    ::lichess_tournament::downloadWithHTTP $url $file
  }
  
  if {![file exists $file] || [file size $file] == 0} {
    error "no data was downloaded from $url"
  }
  return $file
}

# lichess_tournament::readText
#   Read a file as UTF-8 text
#
proc ::lichess_tournament::readText {file} {
  set fd [open $file r]
  fconfigure $fd -encoding utf-8
  set text [read $fd]
  close $fd
  return $text
}

# lichess_tournament::fetchBroadcastsList
#   Download and parse the list of Lichess broadcasts
#
proc ::lichess_tournament::fetchBroadcastsList {} {
  # The broadcast *page* is served behind an anti-bot challenge: a plain curl
  # receives "Just a moment..." with status 403 (a browser User-Agent does not
  # help), so scraping https://lichess.org/broadcast now finds no rounds at
  # all. The JSON API is still open to clients without a token.
  set broadcastsUrl "https://lichess.org/api/broadcast/top"
  
  # Create temp directory for this download
  if {[catch {
    set tempdir [file join [::lichess::getTempDir] "scid_tournament_[clock seconds]"]
    file mkdir $tempdir
    set ::lichess_tournament::tempDir $tempdir
  } err]} {
    error "Could not create temp directory: $err"
  }
  
  set broadcastsFile [file join $::lichess_tournament::tempDir "broadcasts.json"]
  
  # Download the broadcasts list
  ::lichess_tournament::downloadUrl $broadcastsUrl $broadcastsFile
  
  # Parse the JSON to extract tournament links
  set tournaments [::lichess_tournament::parseBroadcasts $broadcastsFile]
  set ::lichess_tournament::fetching_broadcasts 0
  catch {.menu.file entryconfig "Open Lichess Tournament*" -state normal}
  
  if {[llength $tournaments] == 0} {
    tk_messageBox -icon info -type ok -title "Lichess Tournament" \
      -message "No active broadcasts found at this time.\n\nPlease check:\n• Internet connection is active\n• Lichess.org is accessible\n• There are active broadcasts at lichess.org/broadcast"
    return
  }
  
  # Show tournament selection dialog
  ::lichess_tournament::showTournamentSelector $tournaments
}

# lichess_tournament::downloadWithHTTP
#   Download using Tcl http package (fallback)
#
proc ::lichess_tournament::downloadWithHTTP {url file} {
  package require http
  if {[catch {package require tls} tlsErr]} {
    error "Tcl TLS support is unavailable: $tlsErr"
  }
  
  http::register https 443 [list ::tls::socket -autoservername true]
  
  if {[catch {
    set fd [open $file wb]
    set token [http::geturl $url \
      -channel $fd \
      -timeout 120000]
    close $fd
    
    set ncode [http::ncode $token]
    http::cleanup $token
    
    if {$ncode != 200} {
      error "HTTP download failed with status: $ncode"
    }
  } err]} {
    catch {close $fd}
    error "HTTP download error: $err"
  }
}

# lichess_tournament::parseBroadcasts
#   Extract the selectable rounds from the /api/broadcast/top reply
#   Returns a list of {title url} pairs, the url being the round page, which
#   is also the resource the PGN export appends ".pgn" to.
#
proc ::lichess_tournament::parseBroadcasts {jsonFile} {
  set json [::lichess_tournament::readText $jsonFile]
  
  # A blocked or redirected request answers with an HTML page rather than the
  # API reply, and the JSON reader's complaint about it would be cryptic.
  if {![regexp {^[ \t\r\n]*\{} $json]} {
    error "Lichess did not return broadcast data (the API may be unavailable)"
  }
  
  set data [::woodpecker::jsonParse $json]
  
  set tournaments {}
  set seen_urls {}
  
  # The reply is {active {...} upcoming {...} past {...}}; only rounds that
  # have started carry games to download, so the active list is the one to show.
  if {![dict exists $data active]} {
    return {}
  }
  
  foreach item [dict get $data active] {
    if {[catch {
      set tour [dict get $item tour]
      set round [dict get $item round]
      set tourSlug [dict get $tour slug]
      set roundSlug [dict get $round slug]
      set roundId [dict get $round id]
      set title "[dict get $tour name] - [dict get $round name]"
    }]} {
      # A round without a tournament, or the other way round, is not selectable.
      continue
    }
    
    if {$roundSlug eq "" || $roundId eq ""} { continue }
    
    set url "https://lichess.org/broadcast/${tourSlug}/${roundSlug}/${roundId}"
    
    if {[lsearch -exact $seen_urls $url] >= 0} { continue }
    lappend seen_urls $url
    
    ::lichess_tournament::vlog "Adding: $title -> $url"
    lappend tournaments $title $url
  }
  
  ::lichess_tournament::vlog "Parsed [expr {[llength $tournaments] / 2}] broadcasts"
  return $tournaments
}

# lichess_tournament::showTournamentSelector
#   Display a listbox dialog for selecting which tournament to open
#
proc ::lichess_tournament::showTournamentSelector {tournaments} {
  set w .tournamentSelectorDialog
  if {[winfo exists $w]} {
    destroy $w
  }
  
  toplevel $w
  applyThemeColor_background $w
  wm title $w "Select Lichess Tournament"
  wm resizable $w 1 1
  setWinLocation $w
  
  ttk::frame $w.top -padding {10 10}
  ttk::label $w.top.lbl -text "Available Broadcasts:" -font {TkDefaultFont 10 bold}
  pack $w.top.lbl -anchor w
  pack $w.top -fill x -padx 10 -pady {10 5}
  
  # Create listbox with scrollbar
  ttk::frame $w.list_frame
  listbox $w.list_frame.listbox -height 15 -width 60 -selectmode single \
    -yscrollcommand "$w.list_frame.scrollbar set"
  ttk::scrollbar $w.list_frame.scrollbar -orient vertical -command "$w.list_frame.listbox yview"
  
  grid $w.list_frame.listbox -row 0 -column 0 -sticky nsew
  grid $w.list_frame.scrollbar -row 0 -column 1 -sticky ns
  grid columnconfigure $w.list_frame 0 -weight 1
  grid rowconfigure $w.list_frame 0 -weight 1
  
  pack $w.list_frame -fill both -expand 1 -padx 10 -pady 5
  
  # Populate listbox with tournament names
  set idx 0
  foreach {name url} $tournaments {
    $w.list_frame.listbox insert end $name
    incr idx
  }
  
  # Store the tournament list in the widget
  set ::tournamentList_$w $tournaments

  ttk::frame $w.options -padding {10 10}
  ttk::label $w.options.lbl -text "Refresh interval (>9 seconds):"
  ttk::entry $w.options.ent -width 5
  $w.options.ent insert 0 "60"
  
  pack $w.options.lbl $w.options.ent -side left -padx 5
  pack $w.options -fill x
  
  # Buttons
  ttk::frame $w.buttons -padding {10 10}
  ttk::button $w.buttons.ok -text "Open Tournament" \
    -command "::lichess_tournament::selectTournament $w"
  ttk::button $w.buttons.cancel -text "Cancel" \
    -command "destroy $w"
  pack $w.buttons.ok $w.buttons.cancel -side left -padx 5
  pack $w.buttons -fill x
  
  # Bind double-click to OK
  bind $w.list_frame.listbox <Double-Button-1> "::lichess_tournament::selectTournament $w"
  bind $w <Escape> "destroy $w"
  
  focus $w.list_frame.listbox
}

# lichess_tournament::selectTournament
#   Handle tournament selection from the dialog
#
proc ::lichess_tournament::selectTournament {w} {
  set selection [$w.list_frame.listbox curselection]
  if {[llength $selection] == 0} {
    tk_messageBox -icon warning -type ok -title "Selection Required" \
      -message "Please select a tournament."
    return
  }
  
  set idx [lindex $selection 0]
  set tournaments [set ::tournamentList_$w]
  set url [lindex $tournaments [expr {$idx * 2 + 1}]]
  set name [lindex $tournaments [expr {$idx * 2}]]
  
  set interval [$w.options.ent get]
  if {![string is integer -strict $interval] || $interval <= 9} {
    tk_messageBox -icon error -type ok -title "Invalid Interval" \
      -message "Refresh interval must be an integer greater than 9 seconds."
    return
  }
  set ::lichess_tournament::refreshInterval [expr {$interval * 1000}]
  
  destroy $w
  
  # Store tournament info and start download
  set ::lichess_tournament::currentTournamentUrl $url
  set ::lichess_tournament::currentTournamentPgnUrl "${url}.pgn"
  
  ::lichess_tournament::downloadTournamentGames $name $url
}

# lichess_tournament::downloadTournamentGames
#   Download the tournament PGN file and open in Games List
#
proc ::lichess_tournament::downloadTournamentGames {name url} {
  if {$::lichess_tournament::downloading} {
    tk_messageBox -icon warning -type ok -title "Lichess Tournament" \
      -message "A download is already in progress. Please wait."
    return
  }
  
  set ::lichess_tournament::downloading 1
  catch {.menu.file entryconfig "Open Lichess Tournament*" -state disabled}
  
  set pgnUrl "${url}.pgn"
  
  # create a safe filename from the tournament name (first 20 chars)
  set safeName [string range $name 0 19]
  # Replace characters invalid in filenames or potentially problematic
  regsub -all {[^a-zA-Z0-9\-\.\_\ ]} $safeName "_" safeName
  set safeName [string trim $safeName]
  if {$safeName eq ""} { set safeName "tournament" }
  
  set pgnFile [file join $::lichess_tournament::tempDir "${safeName}.pgn"]
  
  # Download the PGN file
  if {[catch {
    ::lichess_tournament::downloadUrl $pgnUrl $pgnFile
  } err]} {
    set ::lichess_tournament::downloading 0
    catch {.menu.file entryconfig "Open Lichess Tournament*" -state normal}
    tk_messageBox -icon error -type ok -title "Lichess Tournament Error" \
      -message "Error downloading tournament games:\n$err"
    return
  }
  
  if {![file exists $pgnFile] || [file size $pgnFile] == 0} {
    set ::lichess_tournament::downloading 0
    catch {.menu.file entryconfig "Open Lichess Tournament*" -state normal}
    tk_messageBox -icon error -type ok -title "Lichess Tournament Error" \
      -message "Downloaded file is empty or missing"
    return
  }
  
  set ::lichess_tournament::downloading 0
  catch {.menu.file entryconfig "Open Lichess Tournament*" -state normal}
  
  # Mark tournament mode as active
  set ::lichess_tournament::tournamentModeActive 1
  
  # Open the PGN file in Games List
  if {[catch {
    ::file::Open $pgnFile
    
    tk_messageBox -icon info -type ok -title "Lichess Tournament Loaded" \
      -message "Tournament '$name' loaded successfully.\n\nOpen a game to begin live monitoring."
  } err]} {
    set ::lichess_tournament::tournamentModeActive 0
    tk_messageBox -icon error -type ok -title "Error" \
      -message "Error opening tournament games:\n$err"
  }
}

# lichess_tournament::getBroadcastGameUrl
#   Return the Lichess broadcast game URL for the currently loaded game.
#   Lichess broadcasts are not consistent: some store the game URL in the
#   standard Site tag, while others store the real location there and put
#   the Lichess URL only in the GameURL extra tag. Check both.
#   Returns an empty string if the current game is not a Lichess broadcast.
#
proc ::lichess_tournament::getBroadcastGameUrl {} {
  set gameUrl ""

  # Prefer the GameURL extra tag when present.
  if {[catch {
    foreach line [split [sc_game tags get Extra] "\n"] {
      if {[regexp {^GameURL\s+"(.*)"$} [string trim $line] -> url]} {
        set gameUrl $url
        break
      }
    }
  } err]} {
    ::lichess_tournament::vlog "Could not read extra tags: $err"
  }

  # Fall back to the Site tag.
  if {![string match "https://lichess.org/broadcast/*" $gameUrl]} {
    if {[catch {set gameUrl [sc_game tags get Site]} err]} {
      ::lichess_tournament::vlog "Site tag not found or error: $err"
      set gameUrl ""
    }
  }

  if {[string match "https://lichess.org/broadcast/*" $gameUrl]} {
    return $gameUrl
  }
  return ""
}

# lichess_tournament::onGameOpened
#   Hook called when a game is opened in the PGN window
#   Determines if the game is live and starts polling if needed
#
proc ::lichess_tournament::onGameOpened {} {
  ::lichess_tournament::vlog "onGameOpened called, tournamentModeActive=$::lichess_tournament::tournamentModeActive"
  
  # Only monitor if in tournament mode
  if {!$::lichess_tournament::tournamentModeActive} {
    ::lichess_tournament::vlog "Not in tournament mode, skipping"
    return
  }
  
  set gameUrl [::lichess_tournament::getBroadcastGameUrl]
  set result "*"
  if {[catch {
    set result [sc_game tags get Result]
  } err]} {
    ::lichess_tournament::vlog "Result tag not found, assuming ongoing: $err"
    set result "*"
  }
  
  ::lichess_tournament::vlog "Game URL: $gameUrl, Result: $result"
  
  # Only act on games from a Lichess broadcast
  if {$gameUrl eq ""} {
    ::lichess_tournament::vlog "Not a Lichess broadcast game, skipping"
    # Stop monitoring the broadcast game that was open before: polling edits
    # whichever game is open, so leaving the timer running would append its
    # moves to this one. Returning to a broadcast game starts monitoring again.
    ::lichess_tournament::stopGamePolling
    return
  }
  
  # onGameOpened runs on every PGN refresh (position changes, comment edits,
  # live updates, ...). Only handle a given game once so the board does not
  # keep jumping back to the last move while the user navigates.
  set gameKey "$::curr_db:[sc_game number]"
  if {$::lichess_tournament::lastHandledGameKey eq $gameKey} {
    ::lichess_tournament::vlog "Game already handled, skipping initialization"
    return
  }
  set ::lichess_tournament::lastHandledGameKey $gameKey
  
  # Auto-jump to the end of the game
  sc_move end
  ::notify::PosChanged -pgn
  
  # Only ongoing games need to be polled for new moves
  if {$result ne "*"} {
    ::lichess_tournament::vlog "Game is not ongoing (result=$result), stopping polling"
    # A timer from a game that was live before must not keep editing this one.
    # Keep the key: the jump above refreshes the PGN window, which calls back
    # here, and treating the game as newly opened again would jump once more.
    ::lichess_tournament::stopGamePolling 1
    return
  }
  
  ::lichess_tournament::vlog "Starting to monitor live game: $gameUrl"
  ::lichess_tournament::startGamePolling $gameUrl
  ::lichess_tournament::vlog "startGamePolling returned successfully"
}

# lichess_tournament::getGameMoves
#   Extract all mainline moves from the current game as SAN strings
#   Returns a list of {move comment} pairs
#
proc ::lichess_tournament::getGameMoves {} {
  set moves {}
  
  # Save current position
  set savedPly [sc_pos location]
  
  # Go to start
  sc_move start
  
  # Walk through the mainline collecting moves
  while {![sc_pos isAt vend]} {
    sc_move forward
    set move [sc_game info previous]
    set comment [sc_pos getComment]
    lappend moves [list $move $comment]
  }
  
  # Restore position
  catch {sc_move ply $savedPly}
  
  return $moves
}

# lichess_tournament::findLastCommonMove
#   Compare current game moves with downloaded PGN moves
#   Returns the ply number where they last match, or -1 if they never diverge
#
proc ::lichess_tournament::findLastCommonMove {downloadedMoves} {
  # Get current game moves
  set currentMoves [::lichess_tournament::getGameMoves]
  
  set lastCommonPly 0
  set minLen [expr {min([llength $currentMoves], [llength $downloadedMoves])}]
  
  for {set i 0} {$i < $minLen} {incr i} {
    set currentMove [lindex [lindex $currentMoves $i] 0]
    set downloadedMove [lindex [lindex $downloadedMoves $i] 0]
    
    if {$currentMove eq $downloadedMove} {
      set lastCommonPly [expr {$i + 1}]
    } else {
      # Found divergence point
      ::lichess_tournament::vlog "Divergence at ply $i: current='$currentMove' vs downloaded='$downloadedMove'"
      return $lastCommonPly
    }
  }
  
  # If we got here, all compared moves match
  # Return -1 to indicate no divergence in the compared range
  return -1
}

# lichess_tournament::demoteUserMovesToVariation
#   Demote user-added moves to a variation and prepare for new mainline
#   Takes the ply number of the last common move
#   Returns 1 on success, 0 on failure
#
proc ::lichess_tournament::demoteUserMovesToVariation {lastCommonPly} {
  if {[catch {
    ::lichess_tournament::vlog "Demoting user moves from ply $lastCommonPly"
    
    # Navigate to end to see what we're demoting
    sc_move end
    set endPly [sc_pos location]
    
    ::lichess_tournament::vlog "Current end is at ply $endPly"
    
    # If we're already at the common position, nothing to demote
    if {$endPly <= $lastCommonPly} {
      ::lichess_tournament::vlog "Nothing to demote"
      return 1
    }
    
    # Collect the user moves that need to be preserved
    set userMoves {}
    sc_move ply $lastCommonPly
    
    while {![sc_pos isAt vend]} {
      sc_move forward
      set moveUCI [sc_game info previousMoveUCI]
      set moveSAN [sc_game info previousMoveNT]
      set comment [sc_pos getComment]
      ::lichess_tournament::vlog "Collecting user move: UCI='$moveUCI', SAN='$moveSAN'"
      
      # Prefer SAN for adding later
      set move $moveSAN
      if {$move eq "" && $moveUCI ne ""} {
        set move $moveUCI
      }
      lappend userMoves [list $move $comment]
    }
    
    ::lichess_tournament::vlog "Collected [llength $userMoves] user moves"
    
    # Navigate back to last common position and truncate
    sc_move ply $lastCommonPly
    ::lichess_tournament::vlog "Truncating from ply $lastCommonPly"
    sc_game truncate
    
    # Save the game to commit the truncation
    ::lichess_tournament::vlog "Saving game after truncate"
    catch {sc_game save [sc_game number] [sc_base current]}
    
    # Save user moves as a comment at the divergence point
    if {[llength $userMoves] > 0} {
      ::lichess_tournament::vlog "Saving [llength $userMoves] user moves as comment"
      
      # Build a comment with the user's moves including move numbers
      set userMovesComment "Your analysis: "
      
      # Calculate the starting move number based on the ply
      # Move number = (ply + 1) / 2, rounded up
      set startingMoveNumber [expr {($lastCommonPly + 1 + 1) / 2}]
      
      # Determine if first move is White's or Black's
      # If ply is even, next move is White; if odd, next move is Black
      set isWhiteMove [expr {($lastCommonPly % 2) == 0}]
      
      set moveList {}
      set moveNumber $startingMoveNumber
      set whiteMove $isWhiteMove
      
      foreach moveEntry $userMoves {
        set move [lindex $moveEntry 0]
        
        if {$whiteMove} {
          # White's move: show full move number
          lappend moveList "${moveNumber}.${move}"
          set whiteMove 0
        } else {
          # Black's move: show move number with ...
          lappend moveList "${moveNumber}...${move}"
          set whiteMove 1
          incr moveNumber
        }
      }
      
      append userMovesComment [join $moveList " "]
      
      # Add the comment at the current position (after truncate)
      set existingComment [sc_pos getComment]
      if {$existingComment ne ""} {
        sc_pos setComment "$existingComment\n$userMovesComment"
      } else {
        sc_pos setComment $userMovesComment
      }
      
      ::lichess_tournament::vlog "Added user moves as comment: $userMovesComment"
    }
    
    # Save the game to persist the changes
    catch {sc_game save [sc_game number] [sc_base current]}
    
    ::lichess_tournament::vlog "Successfully demoted user moves to variation"
    return 1
    
  } err]} {
    ::lichess_tournament::vlog "ERROR in demoteUserMovesToVariation: $err"
    return 0
  }
}

# lichess_tournament::downloadGameMoves
#   Download a broadcast round export and return the moves of one game in it.
#   gameUrl is the chapter URL of that game; the round export holds all of the
#   round's games and each carries its own [GameURL].
#   Returns the move list, or -1 when the download or the parse fails.
#
proc ::lichess_tournament::downloadGameMoves {pgnUrl gameUrl outFile} {
  if {[catch {
    ::lichess_tournament::downloadUrl $pgnUrl $outFile
    set content [::lichess_tournament::readText $outFile]
    # An error page served with a 200 status would otherwise be read as a game.
    if {[string first "\[Event " $content] < 0} {
      error "the reply is not a PGN"
    }
    set game [::lichess_tournament::extractGameFromPgn $content $gameUrl]
    # The export does not hold this chapter (yet). That is a failed lookup,
    # not a game with no moves: handing back an empty list would be read as a
    # real baseline of 0, and on resume as a game that was reset.
    if {$game eq ""} {
      error "the round export does not hold this game"
    }
    set moves [::lichess_tournament::extractMovesFromPgnText $game]
  } err]} {
    ::lichess_tournament::vlog "Could not fetch the moves: $err"
    catch {file delete $outFile}
    return -1
  }
  
  catch {file delete $outFile}
  return $moves
}

# lichess_tournament::updateGameFromPgn
#   Download the latest PGN and update the current game with any new moves
#   Returns the new move count, or -1 on error
#
proc ::lichess_tournament::updateGameFromPgn {pgnUrl lastMoveCount gameUrl} {
  set tempFile [file join $::lichess_tournament::tempDir "update_[clock seconds]_[pid].pgn"]
  
  # Download the round and pick this game's moves out of it
  set newMoves [::lichess_tournament::downloadGameMoves $pgnUrl $gameUrl $tempFile]
  if {[string equal $newMoves "-1"]} {
    return -1
  }
  
  set totalMoveCount [llength $newMoves]
  ::lichess_tournament::vlog "Parsed $totalMoveCount moves from downloaded PGN"
  
  # Check for divergence between current game and downloaded PGN
  set divergencePly [::lichess_tournament::findLastCommonMove $newMoves]
  
  if {$divergencePly >= 0 && $divergencePly < $totalMoveCount} {
    # Divergence detected - user has added moves
    ::lichess_tournament::vlog "Detected divergence at ply $divergencePly"
    
    # Demote user moves to a variation
    if {[::lichess_tournament::demoteUserMovesToVariation $divergencePly]} {
      ::lichess_tournament::vlog "Successfully demoted user moves"
      
      # Now add the real moves from the downloaded PGN, starting after the divergence point
      set movesToAdd [lrange $newMoves $divergencePly end]
      ::lichess_tournament::vlog "Adding [llength $movesToAdd] real moves from ply $divergencePly"
      
      # Navigate to the divergence point (which is now the end after truncation)
      sc_move ply $divergencePly
      
      set addedCount 0
      foreach item $movesToAdd {
        set move [lindex $item 0]
        set comment [lindex $item 1]
        
        if {[catch {sc_move addSan $move} result]} {
          ::lichess_tournament::vlog "ERROR adding real move $move: $result"
          break
        } else {
          incr addedCount
          
          # Add comment if present
          if {$comment ne ""} {
            catch {sc_pos setComment $comment}
          }
        }
      }
      
      # Auto-save the game
      catch {sc_game save [sc_game number] [sc_base current]}
      
      # Update the display
      if {$::lichess_tournament::autoUpdateBoard} {
        sc_move end
        ::notify::PosChanged -pgn
      } else {
        ::pgn::Refresh 1
      }
      
      ::lichess_tournament::vlog "Added $addedCount moves after resolving divergence"
      return $totalMoveCount
    } else {
      ::lichess_tournament::vlog "Failed to demote user moves"
      return -1
    }
  }
  
  # No divergence - add any new moves that aren't in the current game
  if {$totalMoveCount > $lastMoveCount} {
    set movesToAdd [lrange $newMoves $lastMoveCount end]
    ::lichess_tournament::vlog "Found [llength $movesToAdd] new moves to add"
    
    if {[llength $movesToAdd] > 0} {
      # Navigate to the end of the game before adding moves
      sc_move end
      
      set addedCount 0
      foreach item $movesToAdd {
        set move [lindex $item 0]
        set comment [lindex $item 1]
        
        if {[catch {sc_move addSan $move} result]} {
          ::lichess_tournament::vlog "ERROR adding move $move: $result"
          # This shouldn't happen in normal flow, but if it does, it might indicate
          # a divergence we didn't detect. Try to handle it gracefully.
          ::lichess_tournament::vlog "Possible undetected divergence - attempting recovery"
          
          # Check if there's a divergence we missed
          set recoveryPly [::lichess_tournament::findLastCommonMove $newMoves]
          if {$recoveryPly >= 0 && $recoveryPly < $totalMoveCount} {
            ::lichess_tournament::vlog "Recovery: found divergence at ply $recoveryPly"
            if {[::lichess_tournament::demoteUserMovesToVariation $recoveryPly]} {
              # Retry adding from the correct position
              sc_move ply $recoveryPly
              set movesToAdd [lrange $newMoves $recoveryPly end]
              set addedCount 0
              foreach item $movesToAdd {
                set move [lindex $item 0]
                set comment [lindex $item 1]
                if {[catch {sc_move addSan $move}]} {
                  break
                } else {
                  incr addedCount
                  if {$comment ne ""} {
                    catch {sc_pos setComment $comment}
                  }
                }
              }
            }
          }
          break
        } else {
          incr addedCount
          
          # Add comment if present
          if {$comment ne ""} {
            catch {sc_pos setComment $comment}
          }
        }
      }
      
      # Auto-save the game to ensure updates are visible
      catch {sc_game save [sc_game number] [sc_base current]}
      
      if {$addedCount == 0} {
        ::lichess_tournament::vlog "Failed to add any moves"
        return -1
      }
      
      # Update the display
      if {$::lichess_tournament::autoUpdateBoard} {
        sc_move end
        ::notify::PosChanged -pgn
      } else {
        ::pgn::Refresh 1
      }
      # puts "DEBUG: Successfully added $addedCount moves and refreshed display"
    } else {
      # puts "DEBUG: No clean moves to add (all were result markers)"
    }
  } else {
    # puts "DEBUG: No new moves (totalMoveCount=$totalMoveCount, lastMoveCount=$lastMoveCount)"
  }
  
  # Reached when no moves were added. Answer with the count the game already
  # had rather than a lower one: a matched game that is still empty (or
  # shorter than what the game holds, because the user analysed ahead) must
  # not lower the baseline, or the next poll appends from too early a ply and
  # fails on its first move. The divergence branch above returns before this
  # one, with the smaller count a demotion has just made true.
  return [expr {max($totalMoveCount, $lastMoveCount)}]
}

# lichess_tournament::startGamePolling
#   Start polling timer for a live game and immediately update it
#
proc ::lichess_tournament::startGamePolling {gameUrl} {
  if {[catch {
    ::lichess_tournament::vlog "startGamePolling called with URL: $gameUrl"
    
    # Cancel any timer left over from a previously monitored game.
    if {[dict exists $::lichess_tournament::liveGameTimers mainGame]} {
      set oldTimerId [dict get $::lichess_tournament::liveGameTimers mainGame]
      catch {after cancel $oldTimerId}
      dict unset ::lichess_tournament::liveGameTimers mainGame
    }
    set ::lichess_tournament::gamePollingData {}
    
    # A broadcast chapter URL looks like
    #   https://lichess.org/broadcast/<tour-slug>/<round-slug>/<roundId>/<chapterId>
    # The round is published as its own PGN export, and that export is the only
    # route still open to a plain HTTP client: the /study/<roundId>/<chapterId>
    # .pgn route used here before now answers with the same anti-bot challenge
    # as the broadcast page. The export holds every game of the round, so the
    # chapter ID is what picks ours out of it.
    set parts [split [string trimright $gameUrl "/"] "/"]
    ::lichess_tournament::vlog "URL has [llength $parts] parts"
    
    if {[llength $parts] < 8 || ![string match "https://lichess.org/broadcast/*" $gameUrl]} {
      ::lichess_tournament::vlog "Not a broadcast chapter URL: $gameUrl"
      return
    }
    
    set chapterId [lindex $parts end]
    set roundId [lindex $parts end-1]
    set roundSlug [lindex $parts end-2]
    set tourSlug [lindex $parts end-3]
    if {$chapterId eq "" || $roundId eq "" || $roundSlug eq "" || $tourSlug eq ""} {
      ::lichess_tournament::vlog "Could not extract broadcast IDs from URL: $gameUrl"
      return
    }
    ::lichess_tournament::vlog "Extracted roundId=$roundId, chapterId=$chapterId"
    
    # Build the round PGN URL
    set pgnUrl "https://lichess.org/broadcast/${tourSlug}/${roundSlug}/${roundId}.pgn"
    ::lichess_tournament::vlog "Round PGN URL: $pgnUrl"
    
    # Store game data
    dict set ::lichess_tournament::gamePollingData gameUrl $gameUrl
    dict set ::lichess_tournament::gamePollingData pgnUrl $pgnUrl
    
    # Get the current move count in the open game
    # This is the number of moves already loaded from the tournament PGN
    set currentMoveCount 0
    if {[catch {
      # Navigate to end and get ply count
      sc_move end
      set moveNum [sc_pos moveNumber]
      set side [sc_pos side]
      # Convert to ply: if white to move, ply = (moveNum * 2) - 1, if black, ply = moveNum * 2
      if {$side eq "white"} {
        set currentMoveCount [expr {$moveNum * 2 - 2}]
      } else {
        set currentMoveCount [expr {$moveNum * 2 - 1}]
      }
      # puts "DEBUG: Current game at move $moveNum ($side to move) = $currentMoveCount plies"
    } err]} {
      # puts "DEBUG: Error getting current move count: $err"
      set currentMoveCount 0
    }
    
    # puts "DEBUG: Will use $currentMoveCount as starting point"
    
    # Immediately fetch the latest PGN and update the game
    set newMoveCount [::lichess_tournament::updateGameFromPgn $pgnUrl $currentMoveCount $gameUrl]
    # puts "DEBUG: updateGameFromPgn returned: $newMoveCount"
    
    if {$newMoveCount == -1} {
      # Error updating; use current count
      # puts "DEBUG: Error from updateGameFromPgn, using current count"
      set newMoveCount $currentMoveCount
    }
    
    dict set ::lichess_tournament::gamePollingData lastMoveCount $newMoveCount
    # puts "DEBUG: Stored lastMoveCount=$newMoveCount"
    
    # Reset pause state for new game
    set ::lichess_tournament::isPaused 0
    ::lichess_tournament::updatePauseButton
    
    # Schedule first poll
    set timerId [after $::lichess_tournament::refreshInterval ::lichess_tournament::pollGameUpdates]
    dict set ::lichess_tournament::liveGameTimers mainGame $timerId
    # puts "DEBUG: Scheduled timer with ID: $timerId"
  } err]} {
    # puts "DEBUG: ERROR in startGamePolling: $err"
    # puts "DEBUG: Error info: $::errorInfo"
  }
}

# lichess_tournament::pollGameUpdates
#   Download and check for new moves in the live game
#
proc ::lichess_tournament::pollGameUpdates {} {
  
  set gamePollingData $::lichess_tournament::gamePollingData
  if {[dict size $gamePollingData] == 0} {
    return
  }
  
  if {$::lichess_tournament::isPaused} {
    return
  }
  
  # A game that failed to start monitoring leaves the dict partly filled.
  if {![dict exists $gamePollingData pgnUrl] || ![dict exists $gamePollingData lastMoveCount]} {
    return
  }
  
  set pgnUrl [dict get $gamePollingData pgnUrl]
  set gameUrl [dict get $gamePollingData gameUrl]
  set lastMoveCount [dict get $gamePollingData lastMoveCount]
  ::lichess_tournament::vlog "Poll tick. Last count=$lastMoveCount"
  
  # Update the game with any new moves
  set newMoveCount [::lichess_tournament::updateGameFromPgn $pgnUrl $lastMoveCount $gameUrl]
  
  if {$newMoveCount == -1} {
    # Error updating; retry on next cycle
    ::lichess_tournament::scheduleNextPoll
    return
  }
  
  # Update the stored move count. updateGameFromPgn answers with the game's
  # real length, and that can be lower than the stored one: a demotion puts
  # the game back on the server's line, so the baseline must follow it down or
  # the next polls would skip the plies between the two counts.
  dict set ::lichess_tournament::gamePollingData lastMoveCount $newMoveCount
  
  # Check if game is finished
  set result "*"
  if {[catch {
    set result [sc_game tags get Result]
  } err]} {
    # Assume game is still ongoing if we can't get the Result tag
    set result "*"
  }
  
  if {$result ne "*"} {
    # Game is finished, stop polling. Keep the game marked as handled: the
    # update above may have scheduled a PGN refresh, and treating it as newly
    # opened would jump to the end again while the user may be reading it.
    ::lichess_tournament::stopGamePolling 1
    ::lichess_tournament::vlog "Game finished with result: $result"
    return
  }
  
  # Schedule next poll
  ::lichess_tournament::scheduleNextPoll
  ::lichess_tournament::vlog "Scheduled next poll in [expr {$::lichess_tournament::refreshInterval / 1000}]s"
}

# lichess_tournament::scheduleNextPoll
#   Schedule the next polling cycle (1 minute)
#
proc ::lichess_tournament::scheduleNextPoll {} {
  set timerId [after $::lichess_tournament::refreshInterval ::lichess_tournament::pollGameUpdates]
  dict set ::lichess_tournament::liveGameTimers mainGame $timerId
}

# lichess_tournament::stopGamePolling
#   Cancel the polling timer.
#   keepKey leaves the last handled game marked as handled. A jump to the end
#   schedules a PGN refresh, which runs onGameOpened again, so a game that is
#   not polled because it is finished must stay marked or every refresh would
#   jump again and schedule the next one.
#
proc ::lichess_tournament::stopGamePolling {{keepKey 0}} {
  if {[dict exists $::lichess_tournament::liveGameTimers mainGame]} {
    set timerId [dict get $::lichess_tournament::liveGameTimers mainGame]
    catch {after cancel $timerId}
    dict unset ::lichess_tournament::liveGameTimers mainGame
  }
  set ::lichess_tournament::gamePollingData {}
  if {!$keepKey} {
    set ::lichess_tournament::lastHandledGameKey ""
  }
  
  # Update UI button visibility
  ::lichess_tournament::updatePauseButton
}

# lichess_tournament::isMonitoring
#   Check if we are currently monitoring a game
#
proc ::lichess_tournament::isMonitoring {} {
  return [expr {[dict size $::lichess_tournament::gamePollingData] > 0}]
}

# lichess_tournament::togglePause
#   Toggle the pause state of the live monitoring
#
proc ::lichess_tournament::togglePause {} {
  set ::lichess_tournament::isPaused [expr {!$::lichess_tournament::isPaused}]
  
  if {$::lichess_tournament::isPaused} {
    # PAUSING
    ::lichess_tournament::vlog "Pausing updates"
    
    # Cancel any pending timer
    if {[dict exists $::lichess_tournament::liveGameTimers mainGame]} {
      set timerId [dict get $::lichess_tournament::liveGameTimers mainGame]
      catch {after cancel $timerId}
      dict unset ::lichess_tournament::liveGameTimers mainGame
    }
  } else {
    # RESUMING
    ::lichess_tournament::vlog "Resuming updates"
    
    # Save the current game state first to ensure we don't lose user data
    catch {sc_game save [sc_game number] [sc_base current]}
    
    # Immediately check for updates
    set gamePollingData $::lichess_tournament::gamePollingData
    if {[dict exists $gamePollingData pgnUrl]} {
      set pgnUrl [dict get $gamePollingData pgnUrl]
      set gameUrl [dict get $gamePollingData gameUrl]
      
      # Recalculate the current real move count from the downloaded PGN
      # We need to compare against the actual downloaded moves, not our stored count
      # because the user may have added moves during pause
      ::lichess_tournament::vlog "Recalculating game state after pause"
      
      # Download fresh PGN to see the current real state
      set tempFile [file join $::lichess_tournament::tempDir "resume_[clock seconds].pgn"]
      set realMoves [::lichess_tournament::downloadGameMoves $pgnUrl $gameUrl $tempFile]
      
      if {[string equal $realMoves "-1"]} {
        ::lichess_tournament::vlog "Could not download PGN on resume, will retry on next poll"
      } else {
        
        # Find where the real game and current game diverge
        set divergencePly [::lichess_tournament::findLastCommonMove $realMoves]
        set realMoveCount [llength $realMoves]
        
        # Get current game move count
        set currentMoves [::lichess_tournament::getGameMoves]
        set currentMoveCount [llength $currentMoves]
        
        ::lichess_tournament::vlog "Resume: divergencePly=$divergencePly, realMoves=$realMoveCount, currentMoves=$currentMoveCount"
        
        # Check if there's a divergence or if user has more moves than real game
        set needsDemotion 0
        set demotionPoint $divergencePly
        
        if {$divergencePly >= 0 && $divergencePly < $realMoveCount} {
          # True divergence: moves differ at some point
          ::lichess_tournament::vlog "True divergence detected at ply $divergencePly"
          set needsDemotion 1
          set demotionPoint $divergencePly
        } elseif {$divergencePly == -1 && $currentMoveCount > $realMoveCount} {
          # User has extra moves beyond the real game (no divergence in common range)
          ::lichess_tournament::vlog "User has extra moves: current=$currentMoveCount > real=$realMoveCount"
          set needsDemotion 1
          set demotionPoint $realMoveCount
        } elseif {$divergencePly == -1 && $currentMoveCount < $realMoveCount} {
          # Real game has progressed beyond current game (need to add moves)
          ::lichess_tournament::vlog "Real game has progressed: real=$realMoveCount > current=$currentMoveCount"
          set needsDemotion 0
        } else {
          ::lichess_tournament::vlog "Games are in sync"
          set needsDemotion 0
        }
        
        if {$needsDemotion} {
          # There's a divergence or extra user moves - demote and add real moves
          ::lichess_tournament::vlog "Demoting user moves from ply $demotionPoint after resume"
          
          if {[::lichess_tournament::demoteUserMovesToVariation $demotionPoint]} {
            ::lichess_tournament::vlog "Demoted user moves, now adding real moves"
            
            # Add the real moves from the server
            set movesToAdd [lrange $realMoves $demotionPoint end]
            sc_move ply $demotionPoint
            
            set addedCount 0
            foreach item $movesToAdd {
              set move [lindex $item 0]
              set comment [lindex $item 1]
              
              if {[catch {sc_move addSan $move} result] == 0} {
                incr addedCount
                if {$comment ne ""} {
                  catch {sc_pos setComment $comment}
                }
              } else {
                ::lichess_tournament::vlog "ERROR adding move $move after resume: $result"
                break
              }
            }
            
            # Save and refresh
            catch {sc_game save [sc_game number] [sc_base current]}
            if {$::lichess_tournament::autoUpdateBoard} {
              sc_move end
              ::notify::PosChanged -pgn
            } else {
              ::pgn::Refresh 1
            }
            
            ::lichess_tournament::vlog "Added $addedCount real moves after resume"
          }
        } elseif {$currentMoveCount < $realMoveCount} {
          # Just need to add new moves, no demotion needed
          ::lichess_tournament::vlog "Adding new moves without demotion"
          
          set movesToAdd [lrange $realMoves $currentMoveCount end]
          sc_move end
          
          set addedCount 0
          foreach item $movesToAdd {
            set move [lindex $item 0]
            set comment [lindex $item 1]
            
            if {[catch {sc_move addSan $move} result] == 0} {
              incr addedCount
              if {$comment ne ""} {
                catch {sc_pos setComment $comment}
              }
            } else {
              ::lichess_tournament::vlog "ERROR adding move $move after resume: $result"
              break
            }
          }
          
          # Save and refresh
          catch {sc_game save [sc_game number] [sc_base current]}
          if {$::lichess_tournament::autoUpdateBoard} {
            sc_move end
            ::notify::PosChanged -pgn
          } else {
            ::pgn::Refresh 1
          }
          
          ::lichess_tournament::vlog "Added $addedCount new moves"
        } else {
          ::lichess_tournament::vlog "No changes needed after resume"
        }
        
        # Update lastMoveCount to the real move count from server
        set realMoveCount [llength $realMoves]
        dict set ::lichess_tournament::gamePollingData lastMoveCount $realMoveCount
        ::lichess_tournament::vlog "Set lastMoveCount to $realMoveCount after resume"
        
        catch {file delete $tempFile}
      }
      
      # Schedule the next poll to continue regular monitoring
      ::lichess_tournament::scheduleNextPoll
    }
  }
  
  # Update button text
  ::lichess_tournament::updatePauseButton
}

# lichess_tournament::updatePauseButton
#   Update or hide/show the pause button in the PGN window
#
proc ::lichess_tournament::updatePauseButton {} {
  set btn .pgnWin.bottompanel.monitor
  
  # If PGN window or button doesn't exist, nothing to do
  if {![winfo exists $btn]} { return }
  
  if {[::lichess_tournament::isMonitoring]} {
    # Ensure it is visible
    if {![winfo ismapped $btn]} {
      pack $btn -side left -padx 2 -pady 2
    }
    
    # Update text based on state
    if {$::lichess_tournament::isPaused} {
      $btn configure -text "Resume"
    } else {
      $btn configure -text "Pause"
    }
  } else {
    # Not monitoring, hide it
    pack forget $btn
  }
}

# lichess_tournament::extractGameFromPgn
#   Pick one game out of a PGN that holds several, as a broadcast round export
#   does. The games are separated by their [Event] headers and each carries its
#   chapter URL in [GameURL]. Returns the whole text for an export that carries
#   no GameURL tags at all, and an empty string when no game holds gameUrl.
#
proc ::lichess_tournament::extractGameFromPgn {content gameUrl} {
  set games {}
  set current ""
  foreach line [split $content "\n"] {
    if {[string match {\[Event *} $line] && [string trim $current] ne ""} {
      lappend games $current
      set current ""
    }
    append current "$line\n"
  }
  if {[string trim $current] ne ""} {
    lappend games $current
  }
  
  if {$gameUrl eq ""} {
    return $content
  }
  
  # Match on [GameURL] when the export carries the tags. Falling back to the
  # whole text is only safe for an export that has none: with a single game in
  # the file it would hand back a game that is not the open one.
  set tagged 0
  foreach game $games {
    if {[string match {*\[GameURL *} $game]} {
      set tagged 1
      break
    }
  }
  if {!$tagged} {
    return $content
  }
  
  foreach game $games {
    foreach line [split $game "\n"] {
      if {[regexp {^\[GameURL\s+"(.*)"\]$} [string trim $line] -> url] && $url eq $gameUrl} {
        return $game
      }
    }
  }
  
  # The chapter is not in the export (yet). Adding every game's moves would
  # corrupt the open one, so report nothing new instead.
  return ""
}

# lichess_tournament::extractMovesFromPgnText
#   Parse the text of one game and extract the move list
#   Returns a list of moves in algebraic notation
#
proc ::lichess_tournament::extractMovesFromPgnText {content} {
  
  # 1. Remove header lines (lines starting with [)
  set body ""
  foreach line [split $content "\n"] {
    set t [string trim $line]
    if {[string index $t 0] eq "\["} { continue }
    append body "$line\n"
  }
  
  set moves {}
  set buffer ""
  set inComment 0
  set varDepth 0
  
  # 2. Parse the body character by character
  foreach char [split $body ""] {
    if {$inComment} {
      if {$char eq "\}"} {
        set inComment 0
        # Attach comment to the last move if available
        if {[llength $moves] > 0} {
          set lastIdx [expr {[llength $moves]-1}]
          set lastEntry [lindex $moves $lastIdx]
          set san [lindex $lastEntry 0]
          set existingComment [lindex $lastEntry 1]
          set newComment [string trim $buffer]
          
          if {$existingComment ne ""} {
            set finalComment "$existingComment $newComment"
          } else {
            set finalComment $newComment
          }
          
          # Update the entry with the comment
          lset moves $lastIdx [list $san $finalComment]
        }
        set buffer ""
      } else {
        append buffer $char
      }
    } elseif {$varDepth > 0} {
      if {$char eq "("} {
        incr varDepth
      } elseif {$char eq ")"} {
        incr varDepth -1
      }
    } else {
      # Normal move parsing
      if {$char eq "\{"} {
        # Start of comment - first flush buffer as move
        set token [string trim $buffer]
        if {$token ne ""} {
          lappend moves [list $token ""]
        }
        set buffer ""
        set inComment 1
      } elseif {$char eq "("} {
        # Start of variation - flush buffer
        set token [string trim $buffer]
        if {$token ne ""} {
          lappend moves [list $token ""]
        }
        set buffer ""
        incr varDepth
      } elseif {[string is space $char]} {
        # Separator - flush buffer
        set token [string trim $buffer]
        if {$token ne ""} {
          lappend moves [list $token ""]
        }
        set buffer ""
      } else {
        append buffer $char
      }
    }
  }
  
  # Flush any remaining buffer
  set token [string trim $buffer]
  if {$token ne ""} {
    lappend moves [list $token ""]
  }
  
  # 3. Clean up the moves (remove numbers, result markers, etc.)
  set cleanMoves {}
  foreach entry $moves {
    set token [lindex $entry 0]
    set comment [lindex $entry 1]
    
    # Remove period from "1." or "1.e4"
    # Case 1: "1." -> ignore
    if {[regexp {^\d+\.$} $token]} { continue }
    # Case 2: "1..." -> ignore
    if {[regexp {^\d+\.+$} $token]} { continue }
    
    # Case 3: "1.e4" -> keep "e4"
    if {[regexp {^\d+\.(.+)$} $token -> rest]} {
      set token $rest
    }

    # Skip standalone NAG codes such as "$4".
    if {[regexp {^\$[0-9]+$} $token]} { continue }

    # Lichess broadcast/study PGNs append annotation glyphs to SAN moves
    # (e.g. "Bb3?!", "Be3??"). Scid records these as NAGs and reports the
    # move without them, so strip them here to keep the move comparison in
    # findLastCommonMove consistent. Otherwise a false "divergence" is
    # detected on every poll and the game is truncated.
    regsub {[!?]+$} $token "" token
    if {$token eq ""} { continue }

    # Skip result markers
    if {$token eq "*" || $token eq "1-0" || $token eq "0-1" || $token eq "1/2-1/2"} { continue }
    
    # Skip junk
    if {$token eq ""} { continue }
    
    lappend cleanMoves [list $token $comment]
  }

  return $cleanMoves
}

# Initialize: Nothing to do at load time

