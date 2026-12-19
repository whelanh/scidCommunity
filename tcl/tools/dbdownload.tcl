# Copyright (C) 2026 Hugh Whelan
# SPDX-License-Identifier: GPL-2.0-or-later

######################################################################
#
# dbdownload.tcl: import the large free game collections
#
# Database > Import Lumbra Gigabase / Import Ajedrez Correspondence /
# Import Ajedrez OTB. The games go into a new database or into an open one;
# into an open one, games it already has are skipped (sc_base import_nodup,
# whose matching rules are in src/sc_base.cpp), so running an import again
# later adds only the new games.
#
# Ajedrez Data publishes a base file (000) and numbered updates (001, ...)
# as .7z archives with direct links: all of them are downloaded. Lumbra's
# Gigabase only serves its files to a web browser, and its links change with
# every release, so its download page is opened in the browser and the user
# picks the file once it has arrived.
#
######################################################################

namespace eval ::dbdownload {
  variable busy 0
  variable cancelRequested 0
  variable job
  array set job {}
  variable progressHook ""
  variable lumbraPage "https://lumbrasgigabase.com/en/download-area-en/"
  variable ajedrezStore \
    "https://usc1.contabostorage.com/716916dc83654e5eb4d2059cde9bd53d:ajedrez"
  # Updates after 001 are found by asking for the next number, up to this.
  variable ajedrezMaxUpdate 99
  variable millionBaseUrl \
    "https://web.archive.org/web/20230531133736if_/http://rebel13.nl/dl/mb-3.45.7z"
  variable twicPage "https://theweekinchess.com/twic"
  variable twicZipBase "https://theweekinchess.com/zips"
  # Downloadable TWIC PGN zips (twic<N>g.zip) on theweekinchess.com start at issue 920 (2012-06-25).
  variable twicFirstIssue 920
  variable twicProbePending 0
  variable twicProbeChan ""
  variable twicProbeBuf ""
  variable twicProbeCallbacks {}
  variable twicInfo
  array set twicInfo {
    fetched     0
    latestIssue 0
    latestDate  ""
    latestGames 0
    firstIssue  920
    entries     {}
    archive2Url ""
  }
  variable lumbraProbePending 0
  variable lumbraProbeBuf ""
  variable lumbraProbeCallbacks {}
  variable lumbraInfo
  array set lumbraInfo {
    fetched     0
    releaseDate "2026-12-01"
  }
}

# Format a non-negative integer with thousands separators (e.g. 374380 -> "374,380").
proc ::dbdownload::twicFormatInt {n} {
  if {![string is wideinteger -strict $n]} { return $n }
  set s [expr {wide($n)}]
  while {[regsub {^([-+]?[0-9]+)([0-9]{3})} $s {\1,\2} s]} {}
  return $s
}

# Offline fallback estimate for the latest TWIC issue number.
# Reference: TWIC #1621 was published on Monday 2025-12-01 (UTC).
proc ::dbdownload::twicEstimatedLatest {{nowSec ""}} {
  if {$nowSec eq ""} { set nowSec [clock seconds] }
  set refIssue 1621
  set refEpoch 1764547200 ;# 2025-12-01 00:00:00 UTC
  set weeks [expr {int(($nowSec - $refEpoch) / (86400 * 7))}]
  set est [expr {$refIssue + $weeks}]
  if {$est < $::dbdownload::twicFirstIssue} { set est $::dbdownload::twicFirstIssue }
  return $est
}

# Parse TWIC archive HTML into a dict:
#   latestIssue, latestDate, latestGames, entries (issue -> {date games}), archive2Url
proc ::dbdownload::twicParseArchiveHtml {html} {
  set entries [dict create]
  set latestIssue 0
  set latestDate ""
  set latestGames 0
  set archive2Url ""

  if {[regexp -nocase {href="(https://theweekinchess\.com/twic-archive-[^"]+)"} $html -> a2]} {
    set archive2Url $a2
  }

  # Split on </tr> so parsing is strictly linear and tolerates missing <tr> tags (e.g. #1581).
  set mapped [string map -nocase {"</tr>" "\u0000"} $html]
  foreach chunk [split $mapped "\u0000"] {
    if {[regexp -nocase {<td>\s*([0-9]+)\s*</td>\s*<td>\s*([0-9]{4}-[0-9]{2}-[0-9]{2})\s*</td>} $chunk -> issue date]} {
      set needle "zips/twic${issue}g.zip"
      set idx [string first $needle [string tolower $chunk]]
      if {$idx < 0} { continue }
      set tail [string range $chunk [expr {$idx + [string length $needle]}] end]
      set games 0
      if {[regexp -nocase {<td>\s*([0-9]+)\s*</td>} $tail -> g]} {
        set games $g
      }
      dict set entries $issue [dict create date $date games $games]
      if {$issue > $latestIssue} {
        set latestIssue $issue
        set latestDate $date
        set latestGames $games
      }
    }
  }

  return [dict create \
    latestIssue $latestIssue \
    latestDate  $latestDate \
    latestGames $latestGames \
    entries     $entries \
    archive2Url $archive2Url]
}

# Merge parsed TWIC archive HTML into ::dbdownload::twicInfo.
proc ::dbdownload::twicApplyParsed_ {parsed {markFetched 1}} {
  variable twicInfo
  set latest [dict get $parsed latestIssue]
  if {$latest <= 0} { return 0 }
  set merged $twicInfo(entries)
  dict for {k v} [dict get $parsed entries] {
    dict set merged $k $v
  }
  set twicInfo(entries) $merged
  if {$latest >= $twicInfo(latestIssue)} {
    set twicInfo(latestIssue) $latest
    set twicInfo(latestDate) [dict get $parsed latestDate]
    set twicInfo(latestGames) [dict get $parsed latestGames]
  }
  if {[dict get $parsed archive2Url] ne ""} {
    set twicInfo(archive2Url) [dict get $parsed archive2Url]
  }
  if {$markFetched} { set twicInfo(fetched) 1 }
  return 1
}

# Return the active latest issue number (live if fetched, otherwise date-estimated).
proc ::dbdownload::twicLatestIssue {{nowSec ""}} {
  variable twicInfo
  if {$twicInfo(latestIssue) > 0} {
    return $twicInfo(latestIssue)
  }
  return [::dbdownload::twicEstimatedLatest $nowSec]
}

# Compute the issue range and metadata for TWIC current_year.
# Returns dict: year, firstIssue, lastIssue, issues, count, totalGames, needsArchive2
proc ::dbdownload::twicCurrentYearInfo {{nowSec ""}} {
  variable twicInfo
  variable twicFirstIssue
  if {$nowSec eq ""} { set nowSec [clock seconds] }
  set curYear [clock format $nowSec -format "%Y" -gmt 1]
  set latestIssue [::dbdownload::twicLatestIssue $nowSec]

  set entries $twicInfo(entries)
  set targetYear $curYear
  set yearNums {}
  set totalGames 0
  set needsArchive2 0

  if {[dict size $entries] > 0} {
    set collectYear [list apply {{entries yr} {
      set nums {}
      set games 0
      dict for {iss info} $entries {
        if {[string match "${yr}-*" [dict get $info date]]} {
          lappend nums $iss
          incr games [dict get $info games]
        }
      }
      return [list [lsort -integer $nums] $games]
    }}]
    lassign [{*}$collectYear $entries $targetYear] yearNums totalGames
    if {[llength $yearNums] == 0 && $twicInfo(latestDate) ne "" && \
        [regexp {^([0-9]{4})-} $twicInfo(latestDate) -> latestYr]} {
      # Early January before the first issue of the new calendar year is released.
      set targetYear $latestYr
      lassign [{*}$collectYear $entries $targetYear] yearNums totalGames
    }
    if {[llength $yearNums] > 0} {
      set minInTable [lindex [lsort -integer [dict keys $entries]] 0]
      set minDate [dict get $entries $minInTable date]
      set firstInYear [lindex $yearNums 0]
      set lastInYear [lindex $yearNums end]
      # If the oldest issue on /twic is still in targetYear after Jan 7, earlier issues of
      # targetYear live on the split archive page (or can be stepped backwards by 7 days).
      if {$firstInYear == $minInTable && [string match "${targetYear}-*" $minDate]} {
        set jan1 [clock scan "${targetYear}-01-01" -format "%Y-%m-%d" -gmt 1]
        set minEpoch [clock scan $minDate -format "%Y-%m-%d" -gmt 1]
        if {$minEpoch - $jan1 >= 7 * 86400} {
          set needsArchive2 1
          set extraWeeks [expr {int(($minEpoch - $jan1) / (7 * 86400))}]
          set firstInYear [expr {max($twicFirstIssue, $firstInYear - $extraWeeks)}]
        }
      }
      set issues {}
      for {set n $firstInYear} {$n <= $lastInYear} {incr n} {
        lappend issues $n
      }
      return [dict create \
        year          $targetYear \
        firstIssue    $firstInYear \
        lastIssue     $lastInYear \
        issues        $issues \
        count         [llength $issues] \
        totalGames    $totalGames \
        needsArchive2 $needsArchive2]
    }
  }

  # Offline fallback: compute weekly Mondays in targetYear from reference issue #1621 (2025-12-01).
  set refIssue 1621
  set refEpoch 1764547200 ;# 2025-12-01 00:00:00 UTC
  set latestEpoch [expr {$refEpoch + ($latestIssue - $refIssue) * 7 * 86400}]
  set latestYr [clock format $latestEpoch -format "%Y" -gmt 1]
  if {$latestYr ne $targetYear} {
    set targetYear $latestYr
  }
  set jan1 [clock scan "${targetYear}-01-01" -format "%Y-%m-%d" -gmt 1]
  set weeksBack [expr {int(($latestEpoch - $jan1) / (7 * 86400))}]
  set firstInYear [expr {max($twicFirstIssue, $latestIssue - $weeksBack)}]
  set issues {}
  for {set n $firstInYear} {$n <= $latestIssue} {incr n} {
    lappend issues $n
  }
  return [dict create \
    year          $targetYear \
    firstIssue    $firstInYear \
    lastIssue     $latestIssue \
    issues        $issues \
    count         [llength $issues] \
    totalGames    0 \
    needsArchive2 0]
}

# Build default target filename stem (without extension) for TWIC modes.
proc ::dbdownload::twicDefaultStem {mode firstIssue lastIssue year} {
  switch -- $mode {
    latest       { return "TWIC_${lastIssue}" }
    all          { return "TWIC_${firstIssue}_${lastIssue}" }
    current_year { return "TWIC_${year}" }
    default      { error "Unknown TWIC mode: $mode" }
  }
}

# Lightweight non-blocking probe of https://theweekinchess.com/twic (~37 KB) to populate
# the real latest issue number, release date, and current-year game counts.
proc ::dbdownload::probeTwicLatestAsync {callback} {
  variable twicInfo
  variable twicPage
  variable twicProbePending
  variable twicProbeChan
  variable twicProbeBuf
  variable twicProbeCallbacks

  if {$twicInfo(fetched)} {
    if {$callback ne ""} { after idle [list catch $callback] }
    return
  }
  if {$callback ne ""} {
    lappend twicProbeCallbacks $callback
  }
  if {$twicProbePending} { return }
  set twicProbePending 1
  set twicProbeBuf ""

  set curl [auto_execok curl]
  if {$curl ne ""} {
    # Note: do not pass a short User-Agent like "Mozilla/5.0" because Mod_Security on
    # theweekinchess.com rejects it with HTTP 406; default curl succeeds with HTTP 200.
    if {[catch {open |[list {*}$curl -sfL --max-time 8 $twicPage] r} chan]} {
      ::dbdownload::finishTwicProbe_ ""
      return
    }
    set twicProbeChan $chan
    fconfigure $chan -blocking 0 -translation auto -encoding utf-8
    fileevent $chan readable [list ::dbdownload::onTwicProbeReadable_ $chan]
    return
  }

  # Fallback: async Tcl http + tls.
  if {[catch {
    package require http
    package require tls
    ::http::register https 443 [list ::tls::socket -autoservername true]
    ::http::geturl $twicPage -timeout 8000 -command ::dbdownload::onTwicProbeHttp_
  }]} {
    ::dbdownload::finishTwicProbe_ ""
  }
}

proc ::dbdownload::onTwicProbeReadable_ {chan} {
  variable twicProbeBuf
  if {[catch {set chunk [read $chan]}]} {
    catch {fileevent $chan readable {}}
    catch {close $chan}
    ::dbdownload::finishTwicProbe_ ""
    return
  }
  append twicProbeBuf $chunk
  if {[eof $chan]} {
    catch {fileevent $chan readable {}}
    catch {close $chan}
    ::dbdownload::finishTwicProbe_ $twicProbeBuf
  }
}

proc ::dbdownload::onTwicProbeHttp_ {token} {
  set html ""
  if {[::http::status $token] eq "ok" && [::http::ncode $token] == 200} {
    set html [::http::data $token]
  }
  ::http::cleanup $token
  ::dbdownload::finishTwicProbe_ $html
}

proc ::dbdownload::finishTwicProbe_ {html} {
  variable twicProbePending
  variable twicProbeChan
  variable twicProbeBuf
  variable twicProbeCallbacks
  set twicProbePending 0
  set twicProbeChan ""
  set twicProbeBuf ""
  if {$html ne ""} {
    set parsed [::dbdownload::twicParseArchiveHtml $html]
    ::dbdownload::twicApplyParsed_ $parsed 1
  }
  set cbs $twicProbeCallbacks
  set twicProbeCallbacks {}
  foreach cb $cbs {
    catch {uplevel #0 $cb}
  }
}

# Fetch a TWIC archive HTML page using cancellable ::dbdownload::run (or Tcl http+tls).
# Returns {ok html}, {cancel ""}, or {error msg}.
proc ::dbdownload::fetchTwicPage_ {url} {
  set curl [auto_execok curl]
  if {$curl ne ""} {
    return [::dbdownload::run [list {*}$curl -sSfL --max-time 15 $url]]
  }
  if {[catch {
    package require http
    package require tls
    ::http::register https 443 [list ::tls::socket -autoservername true]
    set token [::http::geturl $url -timeout 15000]
    set st [::http::status $token]
    set code [::http::ncode $token]
    set body [::http::data $token]
    ::http::cleanup $token
  } err]} {
    return [list error $err]
  }
  if {$st eq "ok" && $code == 200} {
    return [list ok $body]
  }
  return [list error "HTTP $code"]
}

# Extract the newest ISO YYYY-MM-DD release date from Lumbra's download page HTML.
proc ::dbdownload::lumbraParseReleaseDate {html} {
  set newest ""
  foreach {whole dt} [regexp -all -inline -nocase {Version:\s*([0-9]{4}-[0-9]{2}-[0-9]{2})} $html] {
    if {$newest eq "" || [string compare $dt $newest] > 0} {
      set newest $dt
    }
  }
  return $newest
}

# Lightweight non-blocking probe of Lumbra's download page to keep its release date current.
proc ::dbdownload::probeLumbraLatestAsync {callback} {
  variable lumbraInfo
  variable lumbraPage
  variable lumbraProbePending
  variable lumbraProbeBuf
  variable lumbraProbeCallbacks

  if {$lumbraInfo(fetched)} {
    if {$callback ne ""} { after idle [list catch $callback] }
    return
  }
  if {$callback ne ""} {
    lappend lumbraProbeCallbacks $callback
  }
  if {$lumbraProbePending} { return }
  set lumbraProbePending 1
  set lumbraProbeBuf ""

  set curl [auto_execok curl]
  if {$curl ne ""} {
    if {[catch {open |[list {*}$curl -sfL --max-time 8 $lumbraPage] r} chan]} {
      ::dbdownload::finishLumbraProbe_ ""
      return
    }
    fconfigure $chan -blocking 0 -translation auto -encoding utf-8
    fileevent $chan readable [list ::dbdownload::onLumbraProbeReadable_ $chan]
    return
  }

  if {[catch {
    package require http
    package require tls
    ::http::register https 443 [list ::tls::socket -autoservername true]
    ::http::geturl $lumbraPage -timeout 8000 -command ::dbdownload::onLumbraProbeHttp_
  }]} {
    ::dbdownload::finishLumbraProbe_ ""
  }
}

proc ::dbdownload::onLumbraProbeReadable_ {chan} {
  variable lumbraProbeBuf
  if {[catch {set chunk [read $chan]}]} {
    catch {fileevent $chan readable {}}
    catch {close $chan}
    ::dbdownload::finishLumbraProbe_ ""
    return
  }
  append lumbraProbeBuf $chunk
  if {[eof $chan]} {
    catch {fileevent $chan readable {}}
    catch {close $chan}
    ::dbdownload::finishLumbraProbe_ $lumbraProbeBuf
  }
}

proc ::dbdownload::onLumbraProbeHttp_ {token} {
  set html ""
  if {[::http::status $token] eq "ok" && [::http::ncode $token] == 200} {
    set html [::http::data $token]
  }
  ::http::cleanup $token
  ::dbdownload::finishLumbraProbe_ $html
}

proc ::dbdownload::finishLumbraProbe_ {html} {
  variable lumbraInfo
  variable lumbraProbePending
  variable lumbraProbeBuf
  variable lumbraProbeCallbacks
  set lumbraProbePending 0
  set lumbraProbeBuf ""
  if {$html ne ""} {
    set dt [::dbdownload::lumbraParseReleaseDate $html]
    if {$dt ne ""} {
      set lumbraInfo(releaseDate) $dt
      set lumbraInfo(fetched) 1
    }
  }
  set cbs $lumbraProbeCallbacks
  set lumbraProbeCallbacks {}
  foreach cb $cbs {
    catch {uplevel #0 $cb}
  }
}

# Catalog metadata for the Download Manager UI.
proc ::dbdownload::catalog {} {
  variable twicInfo
  variable twicFirstIssue
  variable lumbraInfo
  set latestIssue [::dbdownload::twicLatestIssue]
  set latestDate [expr {$twicInfo(latestDate) ne "" ? $twicInfo(latestDate) : "Rolling (Weekly)"}]
  set latestGames [expr {$twicInfo(latestGames) > 0 ? [::dbdownload::twicFormatInt $twicInfo(latestGames)] : "~8,000"}]
  set yearInfo [::dbdownload::twicCurrentYearInfo]
  set curYear [dict get $yearInfo year]
  set yearFirst [dict get $yearInfo firstIssue]
  set yearLast [dict get $yearInfo lastIssue]
  set yearCount [dict get $yearInfo count]
  set yearGamesNum [dict get $yearInfo totalGames]
  set yearGames [expr {$yearGamesNum > 0 \
    ? [::dbdownload::twicFormatInt $yearGamesNum] \
    : [format "~%s+" [::dbdownload::twicFormatInt [expr {$yearCount * 7500}]]]}]
  set yearSize [format "~%d MB" [expr {max(2, $yearCount * 2)}]]
  set allCount [expr {max(1, $latestIssue - $twicFirstIssue + 1)}]
  set allSize [format "~%.1f GB" [expr {($allCount * 2.0) / 1024.0}]]

  return [list \
    [dict create \
      key lumbra \
      name "Lumbra's Gigabase" \
      releaseDate $lumbraInfo(releaseDate) \
      owner "Lumbra's Gigabase" \
      source "lumbrasgigabase.com" \
      size "~1.8 GB" \
      games "10,235,596+" \
      players "586,599+" \
      method "Browser" \
      url $::dbdownload::lumbraPage \
      command ::dbdownload::importLumbra \
      description "Massive cleaned and deduplicated chess database (OTB and online games) with Scid (.si5/.si4) and PGN releases. Opens Lumbra's download page in your browser, then unpacks and imports the downloaded file."] \
    [dict create \
      key ajedrez_corr \
      name "Ajedrez Data - Correspondence" \
      releaseDate "2024-08-01" \
      owner "Ajedrez Data" \
      source "ajedrezdata.com" \
      size "~202 MB" \
      games "1,524,027+" \
      players "40,547+" \
      method "Direct" \
      url "https://ajedrezdata.com/" \
      command [list ::dbdownload::importAjedrez CORR] \
      description "Free correspondence chess game collection from Ajedrez Data. Automatically downloads the base .7z archive plus all numbered updates and imports into a new or open Scid database (skipping duplicates)."] \
    [dict create \
      key ajedrez_otb \
      name "Ajedrez Data - OTB" \
      releaseDate "2024-08-09" \
      owner "Ajedrez Data" \
      source "ajedrezdata.com" \
      size "~652 MB" \
      games "4,279,012+" \
      players "144,015+" \
      method "Direct" \
      url "https://ajedrezdata.com/" \
      command [list ::dbdownload::importAjedrez OTB] \
      description "Free over-the-board chess game collection from Ajedrez Data. Automatically downloads the base .7z archive plus all numbered updates and imports into a new or open Scid database (skipping duplicates)."] \
    [dict create \
      key millionbase \
      name "MillionBase 3.45" \
      releaseDate "2020-10-08" \
      owner "Ed Schröder" \
      source "Internet Archive" \
      size "~472 MB" \
      games "3,451,068" \
      players "284,403" \
      method "Direct" \
      url $::dbdownload::millionBaseUrl \
      command ::dbdownload::importMillionBase \
      description "Classic 3.45 million game database compiled by Ed Schröder (MillionBase 3.45, archived on Internet Archive as a .7z PGN archive). Downloads, unpacks, and imports into a Scid .si5 database."] \
    [dict create \
      key twic_latest \
      name "The Week in Chess (TWIC) latest (#${latestIssue})" \
      releaseDate $latestDate \
      owner "Mark Crowther" \
      source "theweekinchess.com" \
      size "~2 MB" \
      games $latestGames \
      players "Master & GM" \
      method "Direct" \
      url $::dbdownload::twicPage \
      command [list ::dbdownload::importTwic latest] \
      description "Weekly digest of top international tournament chess games published by Mark Crowther. Downloads the latest TWIC issue (#${latestIssue}) and imports it into a new database (default: TWIC_${latestIssue}.si5) or merges it into an open database."] \
    [dict create \
      key twic_current_year \
      name "The Week in Chess (TWIC) ${curYear}" \
      releaseDate $latestDate \
      owner "Mark Crowther" \
      source "theweekinchess.com" \
      size $yearSize \
      games $yearGames \
      players "Master & GM" \
      method "Direct" \
      url $::dbdownload::twicPage \
      command [list ::dbdownload::importTwic current_year] \
      description "Downloads all ${yearCount} TWIC issues from ${curYear} (#${yearFirst}-#${yearLast}), merges them together, and imports them into a single Scid database (default: TWIC_${curYear}.si5) or merges into an open database."] \
    [dict create \
      key twic_all \
      name "The Week in Chess (TWIC) all issues (#${twicFirstIssue}-#${latestIssue})" \
      releaseDate $latestDate \
      owner "Mark Crowther" \
      source "theweekinchess.com" \
      size $allSize \
      games "3,675,000+" \
      players "Master & GM" \
      method "Direct" \
      url $::dbdownload::twicPage \
      command [list ::dbdownload::importTwic all] \
      description "Downloads all ${allCount} publicly archived TWIC PGN issues (#${twicFirstIssue}-#${latestIssue}, June 2012 to present; earlier issues 1-919 are not hosted as individual PGN zips), merges them together, and imports them into a single Scid database (default: TWIC_${twicFirstIssue}_${latestIssue}.si5) or merges into an open database."]]
}

proc ::dbdownload::setProgressHook {cmd} {
  variable progressHook
  set progressHook $cmd
}

################################################################################
# Entry points
################################################################################

proc ::dbdownload::importAjedrez {kind} {
  variable busy
  variable ajedrezStore
  variable ajedrezMaxUpdate
  set title [tr [expr {$kind eq "CORR" ? "DbImportAjedrezCorr" : "DbImportAjedrezOTB"}]]
  if {$busy} {
    tk_messageBox -icon warning -type ok -title $title -message [tr DbDlBusy]
    return
  }
  set busy 1
  try {
    lassign [::dbdownload::chooseTarget $title "Ajedrez Data - $kind.si5"] target newFile
    if {$target eq ""} { return }
    set targetIdentity [::dbdownload::targetIdentity $target]

    # The base file and every update published so far, in order.
    busyCursor .
    set urls {}
    set total 0
    for {set n 0} {$n <= $ajedrezMaxUpdate} {incr n} {
      set url [format "%s/AJ-%s-PGN-%03d.7z" $ajedrezStore $kind $n]
      set size [::dbdownload::remoteSize $url]
      if {$size == -1} { break }
      if {$size < 0} {
        # A timeout or server error is not the end of the series: importing
        # only the updates found so far would silently leave games out.
        unbusyCursor .
        tk_messageBox -icon error -type ok -title $title \
          -message [format [tr DbDlFailed] [file tail $url] [tr DbDlUnreachable]]
        return
      }
      lappend urls $url
      incr total $size
    }
    unbusyCursor .
    if {[llength $urls] == 0} {
      tk_messageBox -icon error -type ok -title $title \
        -message [format [tr DbDlFailed] "ajedrezdata.com" [tr DbDlUnreachable]]
      return
    }
    set answer [tk_messageBox -icon question -type okcancel -title $title \
      -message [format [tr DbDlConfirm] [llength $urls] [::dbdownload::mb $total]]]
    if {$answer ne "ok"} { return }

    set work [::dbdownload::makeWorkDir $target $newFile]
    if {$work eq ""} { return }
    try {
      set pgnFiles {}
      foreach url $urls {
        set name [file tail $url]
        set archive [file join $work $name]
        set res [::dbdownload::download $url $archive $name]
        if {$res eq "cancel"} { return }
        if {$res ne ""} {
          tk_messageBox -icon error -type ok -title $title \
            -message [format [tr DbDlFailed] $name $res]
          return
        }
        set dir [file join $work [file rootname $name]]
        if {![::dbdownload::unpack $archive $dir $title]} { return }
        file delete $archive
        lappend pgnFiles {*}[lsort [::dbdownload::findFiles $dir {.pgn}]]
      }
      if {[llength $pgnFiles] == 0} {
        tk_messageBox -icon error -type ok -title $title \
          -message [format [tr DbDlNoGames] "ajedrezdata.com"]
        return
      }
      ::dbdownload::importPgn $target $newFile $pgnFiles $title $targetIdentity
    } finally {
      catch {file delete -force $work}
    }
  } finally {
    catch {unbusyCursor .}
    ::dbdownload::closeProgress
    set busy 0
  }
}

proc ::dbdownload::importMillionBase {} {
  variable busy
  variable millionBaseUrl
  set title [tr DbImportMillionBase]
  if {$busy} {
    tk_messageBox -icon warning -type ok -title $title -message [tr DbDlBusy]
    return
  }
  set busy 1
  try {
    lassign [::dbdownload::chooseTarget $title "MillionBase.si5"] target newFile
    if {$target eq ""} { return }
    set targetIdentity [::dbdownload::targetIdentity $target]

    busyCursor .
    set size [::dbdownload::remoteSize $millionBaseUrl]
    unbusyCursor .
    if {$size < 0} {
      tk_messageBox -icon error -type ok -title $title \
        -message [format [tr DbDlFailed] "mb-3.45.7z" [tr DbDlUnreachable]]
      return
    }
    set displaySize [expr {$size > 0 ? $size : 495364783}]
    set answer [tk_messageBox -icon question -type okcancel -title $title \
      -message [format [tr DbDlConfirm] 1 [::dbdownload::mb $displaySize]]]
    if {$answer ne "ok"} { return }

    set work [::dbdownload::makeWorkDir $target $newFile]
    if {$work eq ""} { return }
    try {
      set name "mb-3.45.7z"
      set archive [file join $work $name]
      set res [::dbdownload::download $millionBaseUrl $archive $name]
      if {$res eq "cancel"} { return }
      if {$res ne ""} {
        tk_messageBox -icon error -type ok -title $title \
          -message [format [tr DbDlFailed] $name $res]
        return
      }
      set dir [file join $work "millionbase"]
      if {![::dbdownload::unpack $archive $dir $title]} { return }
      file delete $archive
      set pgnFiles [lsort [::dbdownload::findFiles $dir {.pgn}]]
      if {[llength $pgnFiles] == 0} {
        tk_messageBox -icon error -type ok -title $title \
          -message [format [tr DbDlNoGames] $name]
        return
      }
      ::dbdownload::importPgn $target $newFile $pgnFiles $title $targetIdentity
    } finally {
      catch {file delete -force $work}
    }
  } finally {
    catch {unbusyCursor .}
    ::dbdownload::closeProgress
    set busy 0
  }
}

proc ::dbdownload::importTwic {mode} {
  variable busy
  variable cancelRequested
  variable twicInfo
  variable twicPage
  variable twicZipBase
  variable twicFirstIssue

  switch -- $mode {
    latest       { set title [tr DbImportTwicLatest] }
    current_year { set title [tr DbImportTwicCurrentYear] }
    all          { set title [tr DbImportTwicAll] }
    default      { error "Unknown TWIC import mode: $mode" }
  }
  if {$busy} {
    tk_messageBox -icon warning -type ok -title $title -message [tr DbDlBusy]
    return
  }
  set busy 1
  set cancelRequested 0
  try {
    # Read the archive page on every import, not once per session: a session
    # left open past a Monday would otherwise import last week's issue as the
    # latest. A failed fetch keeps whatever an earlier one found.
    ::dbdownload::showProgress $title
    ::dbdownload::setProgress [tr DbDlTwicChecking] -1
    lassign [::dbdownload::fetchTwicPage_ $twicPage] pst phtml
    ::dbdownload::closeProgress
    if {$pst eq "cancel" || $cancelRequested} { return }
    if {$pst eq "ok" && $phtml ne ""} {
      ::dbdownload::twicApplyParsed_ [::dbdownload::twicParseArchiveHtml $phtml] 1
    }

    set latestIssue [::dbdownload::twicLatestIssue]
    set yearInfo [::dbdownload::twicCurrentYearInfo]
    if {$mode eq "current_year" && [dict get $yearInfo needsArchive2] && $twicInfo(archive2Url) ne ""} {
      ::dbdownload::showProgress $title
      ::dbdownload::setProgress [tr DbDlTwicChecking] -1
      lassign [::dbdownload::fetchTwicPage_ $twicInfo(archive2Url)] a2st a2html
      ::dbdownload::closeProgress
      if {$a2st eq "cancel" || $cancelRequested} { return }
      if {$a2st eq "ok" && $a2html ne ""} {
        ::dbdownload::twicApplyParsed_ [::dbdownload::twicParseArchiveHtml $a2html] 1
        set yearInfo [::dbdownload::twicCurrentYearInfo]
      }
    }

    set curYear [dict get $yearInfo year]
    switch -- $mode {
      latest {
        set issues [list $latestIssue]
      }
      current_year {
        set issues [dict get $yearInfo issues]
      }
      all {
        set issues {}
        for {set n $twicFirstIssue} {$n <= $latestIssue} {incr n} {
          lappend issues $n
        }
      }
    }
    set stem [::dbdownload::twicDefaultStem $mode $twicFirstIssue $latestIssue $curYear]
    set defaultName "${stem}.si5"

    lassign [::dbdownload::chooseTarget $title $defaultName] target newFile
    if {$target eq ""} { return }
    set targetIdentity [::dbdownload::targetIdentity $target]

    set total [llength $issues]
    set estBytes [expr {wide($total) * 2097152}]
    set answer [tk_messageBox -icon question -type okcancel -title $title \
      -message [format [tr DbDlConfirm] $total [::dbdownload::mb $estBytes]]]
    if {$answer ne "ok"} { return }

    set work [::dbdownload::makeWorkDir $target $newFile]
    if {$work eq ""} { return }
    if {[::dbdownload::unpackCommand "test.zip" $work] eq ""} {
      catch {file delete -force $work}
      tk_messageBox -icon error -type ok -title $title -message [tr DbDlNo7z]
      return
    }

    # Merge all unpacked PGNs into a single PGN file so sc_base import_nodup runs once in O(N)
    # instead of re-indexing the database once per weekly file (O(N^2) for 750+ issues).
    set mergedPgn [file join $work "${stem}.pgn"]
    set outfd ""
    try {
      set outfd [open $mergedPgn wb]
      set mergedBytes 0
      set downloaded 0
      set missing {}
      set idx 0
      ::dbdownload::showProgress $title

      foreach issue $issues {
        if {$cancelRequested} { return }
        incr idx
        set fracStart [expr {double($idx - 1) / $total}]
        set fracEnd [expr {double($idx) / $total}]
        ::dbdownload::setProgress [format [tr DbDlTwicProgress] $issue $idx $total] $fracStart

        set name "twic${issue}g.zip"
        set url "${twicZipBase}/${name}"
        set archive [file join $work $name]
        set res [::dbdownload::downloadTwicZip_ $url $archive $name]
        # If offline fallback estimated one week ahead on a Monday morning, fall back once.
        if {$res eq "notfound" && $mode eq "latest" && $issue > $twicFirstIssue} {
          set prev [expr {$issue - 1}]
          set name "twic${prev}g.zip"
          set url "${twicZipBase}/${name}"
          set archive [file join $work $name]
          set res [::dbdownload::downloadTwicZip_ $url $archive $name]
          if {$res eq ""} { set issue $prev }
        }
        if {$res eq "cancel" || $cancelRequested} { return }
        if {$res eq "notfound"} {
          if {$total == 1} {
            tk_messageBox -icon error -type ok -title $title \
              -message [format [tr DbDlFailed] $name [tr DbDlUnreachable]]
            return
          }
          lappend missing $issue
          continue
        }
        if {$res ne ""} {
          tk_messageBox -icon error -type ok -title $title \
            -message [format [tr DbDlFailed] $name $res]
          return
        }

        ::dbdownload::setProgress [format [tr DbDlTwicUnpacking] $issue $idx $total] $fracStart
        set dir [file join $work "issue_${issue}"]
        file mkdir $dir
        set cmd [::dbdownload::unpackCommand $archive $dir]
        lassign [::dbdownload::run $cmd] ust uout
        catch {file delete $archive}
        if {$ust eq "cancel" || $cancelRequested} { return }
        if {$ust ne "ok"} {
          ::dbdownload::closeProgress
          tk_messageBox -icon error -type ok -title $title \
            -message [format [tr DbDlUnpackFailed] $name $uout]
          return
        }

        set issuePgns [lsort [::dbdownload::findFiles $dir {.pgn}]]
        foreach pf $issuePgns {
          set copied [::dbdownload::appendPgnNoBom_ $pf $outfd [expr {$mergedBytes > 0}]]
          incr mergedBytes $copied
        }
        if {[llength $issuePgns] > 0} {
          incr downloaded
        }
        catch {file delete -force $dir}
        ::dbdownload::setProgress [format [tr DbDlTwicProgress] $issue $idx $total] $fracEnd
      }

      close $outfd
      set outfd ""
      if {$downloaded == 0 || $mergedBytes == 0} {
        tk_messageBox -icon error -type ok -title $title \
          -message [format [tr DbDlNoGames] "theweekinchess.com"]
        return
      }
      # A listed issue the server would not give is a gap in the database:
      # say which before importing the rest, so it is not mistaken for complete.
      if {[llength $missing]} {
        ::dbdownload::closeProgress
        set answer [tk_messageBox -icon warning -type okcancel -title $title \
          -message [format [tr DbDlTwicMissing] [llength $missing] $total \
            [join [lmap n $missing {expr {"#$n"}}] ", "]]]
        if {$answer ne "ok"} { return }
      }
      ::dbdownload::importPgn $target $newFile [list $mergedPgn] $title $targetIdentity
    } finally {
      if {$outfd ne ""} { catch {close $outfd} }
      catch {file delete -force $work}
    }
  } finally {
    catch {unbusyCursor .}
    ::dbdownload::closeProgress
    set cancelRequested 0
    set busy 0
  }
}

# Append a PGN file to an open binary channel, stripping any leading UTF-8 BOM
# so concatenating multiple weekly files never leaves a mid-file BOM before a
# game header. Returns the number of bytes written (including any separator).
proc ::dbdownload::appendPgnNoBom_ {srcPath outfd addSep} {
  set written 0
  set infd [open $srcPath rb]
  try {
    set head [read $infd 3]
    if {$head eq "\xEF\xBB\xBF"} {
      set head ""
    }
    if {$head eq "" && [eof $infd]} {
      return 0
    }
    if {$addSep} {
      puts -nonewline $outfd "\n\n"
      incr written 2
    }
    if {$head ne ""} {
      puts -nonewline $outfd $head
      incr written [string length $head]
    }
    set copied [fcopy $infd $outfd]
    incr written $copied
  } finally {
    close $infd
  }
  return $written
}

# Lightweight single-GET download for a TWIC weekly zip (avoids redundant per-issue HEAD calls).
# Returns "" on success, "cancel", "notfound" (HTTP 403/404/410), or an error string.
proc ::dbdownload::downloadTwicZip_ {url file label} {
  variable job
  variable cancelRequested
  if {$cancelRequested} { return cancel }
  set job(done) ""
  set job(cancel) ""
  set curl [auto_execok curl]
  if {$curl ne ""} {
    lassign [::dbdownload::run [list {*}$curl -L -f -sS --retry 2 --max-time 60 -o $file $url]] \
      status output
  } else {
    lassign [::dbdownload::httpDownload $url $file 0 $label] status output
  }
  if {$status eq "cancel" || $cancelRequested} {
    catch {file delete $file}
    return cancel
  }
  if {$status ne "ok"} {
    catch {file delete $file}
    if {[regexp {returned error: (403|404|410)|HTTP (403|404|410)} $output]} {
      return notfound
    }
    return [expr {$output eq "" ? [tr DbDlUnreachable] : $output}]
  }
  if {![file exists $file] || [file size $file] == 0} {
    catch {file delete $file}
    return [tr DbDlIncomplete]
  }
  return ""
}

proc ::dbdownload::importLumbra {} {
  variable busy
  variable lumbraPage
  set title [tr DbImportLumbra]
  if {$busy} {
    tk_messageBox -icon warning -type ok -title $title -message [tr DbDlBusy]
    return
  }
  set busy 1
  try {
    lassign [::dbdownload::chooseTarget $title "Lumbras Gigabase.si5"] target newFile
    if {$target eq ""} { return }
    set targetIdentity [::dbdownload::targetIdentity $target]

    set year [clock format [clock seconds] -format %Y]
    set help [expr {$target eq "new" ? [tr DbDlLumbraNew] : [format [tr DbDlLumbraUpdate] $year]}]
    set answer [tk_messageBox -icon info -type okcancel -title $title \
      -message "[tr DbDlLumbraBrowser]\n\n$help\n\n[tr DbDlLumbraThenChoose]"]
    if {$answer ne "ok"} { return }
    openURL $lumbraPage

    set answer [tk_messageBox -icon info -type okcancel -title $title \
      -message [tr DbDlLumbraWaiting]]
    if {$answer ne "ok"} { return }
    set ftypes [list \
      [list [tr DbDlLumbraFiles] {.7z .zip .pgn .PGN .si5 .si4}] \
      [list "All files" {*}]]
    set initial [::dbdownload::downloadsDir]
    set picked [tk_getOpenFile -title [tr DbDlChooseFile] -filetypes $ftypes \
      -initialdir $initial]
    if {$picked eq ""} { return }

    set work [::dbdownload::makeWorkDir $target $newFile]
    if {$work eq ""} { return }
    try {
      set ext [string tolower [file extension $picked]]
      if {$ext in {.7z .zip}} {
        set dir [file join $work "unpacked"]
        if {![::dbdownload::unpack $picked $dir $title]} { return }
      } else {
        set dir [file dirname $picked]
      }
      if {$ext in {.7z .zip}} {
        set pgnFiles [lsort [::dbdownload::findFiles $dir {.pgn}]]
        set native [lsort [::dbdownload::findFiles $dir {.si5 .si4}]]
      } elseif {$ext eq ".pgn"} {
        set pgnFiles [list $picked]
        set native {}
      } else {
        set pgnFiles {}
        set native [list $picked]
      }

      if {[llength $pgnFiles] > 0} {
        ::dbdownload::importPgn $target $newFile $pgnFiles $title $targetIdentity
      } elseif {[llength $native] > 0} {
        if {$target ne "new"} {
          tk_messageBox -icon info -type ok -title $title -message [tr DbDlNeedPgn]
          return
        }
        # Only a database unpacked here is moved: one the user picked
        # directly stays where it is and is opened from there.
        ::dbdownload::installNative [lindex $native 0] $newFile \
          [expr {$ext in {.7z .zip}}] $title
      } else {
        tk_messageBox -icon error -type ok -title $title \
          -message [format [tr DbDlNoGames] [file tail $picked]]
      }
    } finally {
      catch {file delete -force $work}
    }
  } finally {
    catch {unbusyCursor .}
    ::dbdownload::closeProgress
    set busy 0
  }
}

################################################################################
# Choosing where the games go
################################################################################

# Returns {new <file.si5>}, {<baseId> ""} or {"" ""} when cancelled.
proc ::dbdownload::chooseTarget {title defaultName} {
  set w .dbdlTarget
  if {[winfo exists $w]} { destroy $w }
  toplevel $w
  wm title $w $title
  wm resizable $w 0 0
  setWinLocation $w

  set ::dbdownload::targetChoice new
  ttk::frame $w.content -padding {10 10}
  ttk::label $w.content.lbl -text [tr DbDlTarget] -anchor w
  pack $w.content.lbl -side top -anchor w -pady {0 6}
  ttk::radiobutton $w.content.rbnew -text [tr DbDlNewBase] \
    -variable ::dbdownload::targetChoice -value new
  pack $w.content.rbnew -side top -anchor w
  foreach i [sc_base list] {
    if {[sc_base isReadOnly $i]} { continue }
    if {$i == $::clipbase_db} {
      set label [tr Clipbase]
    } else {
      set label "Base $i: [::file::BaseName $i]"
    }
    ttk::radiobutton $w.content.rb$i -text $label \
      -variable ::dbdownload::targetChoice -value $i
    pack $w.content.rb$i -side top -anchor w
  }
  ttk::label $w.content.note -text [tr DbDlNoDuplicates] -anchor w \
    -wraplength 360 -justify left
  pack $w.content.note -side top -anchor w -pady {8 0}
  pack $w.content -side top -fill both -expand 1

  ttk::frame $w.buttons -padding {10 10}
  ttk::button $w.buttons.ok -text [tr OK] \
    -command "set ::dbdownload::targetResult 1; destroy $w"
  ttk::button $w.buttons.cancel -text [tr Cancel] \
    -command "set ::dbdownload::targetResult 0; destroy $w"
  pack $w.buttons.ok $w.buttons.cancel -side left -padx 5
  pack $w.buttons -side top -fill x

  set ::dbdownload::targetResult 0
  bind $w <Return> "$w.buttons.ok invoke"
  bind $w <Escape> "$w.buttons.cancel invoke"
  grab $w
  tkwait window $w
  if {!$::dbdownload::targetResult} { return {"" ""} }

  set target $::dbdownload::targetChoice
  if {$target ne "new"} { return [list $target ""] }

  set fName [tk_getSaveFile -initialdir $::initialDir(base) \
    -initialfile $defaultName -defaultextension ".si5" \
    -filetypes {{"Scid5 databases" {".si5"}}} -title [tr DbDlNewBaseTitle]]
  if {$fName eq ""} { return {"" ""} }
  if {[string tolower [file extension $fName]] ne ".si5"} {
    append fName ".si5"
  }
  if {[sc_base slot [file rootname $fName]] != 0 || [sc_base slot $fName] != 0} {
    tk_messageBox -icon error -type ok -title $title \
      -message [format [tr DbDlBaseOpen] [file tail $fName]]
    return {"" ""}
  }
  # Found out now rather than after a download of hundreds of megabytes:
  # a new database is never written over an existing one.
  if {[file exists $fName]} {
    tk_messageBox -icon error -type ok -title $title \
      -message [format [tr DbDlExists] [file tail $fName]]
    return {"" ""}
  }
  return [list new $fName]
}

# A folder for the archives and the unpacked files, beside the database the
# games go to: a large collection unpacks to several gigabytes, more than a
# temporary folder held in memory can take.
proc ::dbdownload::makeWorkDir {target newFile} {
  if {$target eq "new"} {
    set near [file dirname $newFile]
  } else {
    set near ""
    catch {set near [file dirname [sc_base filename $target]]}
    if {$target == $::clipbase_db || ![file isdirectory $near] \
        || ![file writable $near]} {
      set near $::initialDir(base)
    }
  }
  if {![file isdirectory $near] || ![file writable $near]} {
    set near [::twic::getTempDir]
  }
  set dir [file join $near "scid_download_[pid]_[clock seconds]"]
  if {[catch {file mkdir $dir} err]} {
    tk_messageBox -icon error -type ok -title "scidCommunity" -message $err
    return ""
  }
  return $dir
}

proc ::dbdownload::downloadsDir {} {
  foreach var {HOME USERPROFILE} {
    if {[info exists ::env($var)]} {
      set dir [file join $::env($var) Downloads]
      if {[file isdirectory $dir]} { return $dir }
    }
  }
  return $::initialDir(base)
}

################################################################################
# Importing
################################################################################

# Capture the identity (filename) of an existing target database before a long
# download begins, so we can verify the slot was not closed or replaced meanwhile.
proc ::dbdownload::targetIdentity {target} {
  if {$target eq "new" || $target eq ""} { return "" }
  set fname ""
  catch { set fname [sc_base filename $target] }
  return $fname
}

# Import the PGN files into the target, creating the new database first.
# The import log reports what was added and what was skipped.
# Returns "ok", "cancel", or "error".
proc ::dbdownload::importPgn {target newFile pgnFiles title {expectedIdentity ""}} {
  ::dbdownload::closeProgress
  if {$target eq "new"} {
    if {[catch {sc_base create SCID5 $newFile} base]} {
      ERROR::MessageBox "$newFile\n"
      return error
    }
    ::dbdownload::showBase $base $newFile
  } else {
    set base $target
    if {$expectedIdentity ne ""} {
      set curIdentity ""
      set isOpen [expr {[lsearch -exact [sc_base list] $base] >= 0}]
      set isRO 0
      if {$isOpen} {
        catch { set curIdentity [sc_base filename $base] }
        catch { set isRO [sc_base isReadOnly $base] }
      }
      if {!$isOpen || $isRO || $curIdentity ne $expectedIdentity} {
        tk_messageBox -icon error -type ok -title $title \
          -message "Target database was closed or changed while downloading. Import cancelled."
        return error
      }
    }
  }
  set w .ipgnWin
  importLogWindow $w "$::tr(ImportingFiles) [file tail [sc_base filename $base]]"
  set result ok
  foreach fname $pgnFiles {
    lassign [importFileToBase $w $base $fname] err clean
    if {$err == 3} {
      set result cancel
      break
    }
    if {$err != 0} {
      set result error
    }
  }
  importLogDone $w
  after idle "::notify::DatabaseModified $base"
  return $result
}

# A collection that comes as a Scid database becomes the new database as it
# is: its files take the name chosen for the new database. With move false the
# files are left where they are and opened from there.
proc ::dbdownload::installNative {indexFile newFile move title} {
  ::dbdownload::closeProgress
  set ext [string tolower [file extension $indexFile]]
  if {!$move} {
    ::dbdownload::openBase $indexFile
    return
  }
  # The files of one database share its name: .si5 .sg5 .sn5, or the Scid4 set.
  set stem [file rootname $indexFile]
  set newStem [file rootname $newFile]
  set parts {}
  foreach f [glob -nocomplain -directory [file dirname $stem] -type f *] {
    if {[file rootname $f] eq $stem} { lappend parts $f }
  }
  foreach part $parts {
    set dest "$newStem[file extension $part]"
    if {[file exists $dest]} {
      tk_messageBox -icon error -type ok -title $title \
        -message [format [tr DbDlExists] [file tail $dest]]
      return
    }
  }
  if {[catch {
    foreach part $parts {
      file rename $part "$newStem[file extension $part]"
    }
  } err]} {
    tk_messageBox -icon error -type ok -title $title -message $err
    return
  }
  ::dbdownload::openBase "$newStem$ext"
}

proc ::dbdownload::openBase {fName} {
  ::file::Open $fName
}

# Show a database created here the way File > New does.
proc ::dbdownload::showBase {base fName} {
  set ::curr_db $base
  set ::initialDir(base) [file dirname $fName]
  ::recentFiles::add $fName
  ::windows::gamelist::Open $::curr_db
  ::notify::DatabaseChanged
  ::notify::GameChanged
}

################################################################################
# Files
################################################################################

# The files under dir (and its subfolders) whose extension is in exts.
proc ::dbdownload::findFiles {dir exts} {
  set found {}
  foreach f [glob -nocomplain -directory $dir -type f *] {
    if {[string tolower [file extension $f]] in $exts} { lappend found $f }
  }
  foreach sub [glob -nocomplain -directory $dir -type d *] {
    lappend found {*}[::dbdownload::findFiles $sub $exts]
  }
  return $found
}

# The command that unpacks archive into dir, or "" if there is no tool for it.
proc ::dbdownload::unpackCommand {archive dir} {
  set ext [string tolower [file extension $archive]]
  set sevenZip {}
  foreach name {7zz 7z 7za 7zr} {
    if {$name eq "7zr" && $ext ne ".7z"} { continue }
    set exe [auto_execok $name]
    if {$exe ne ""} { set sevenZip $exe; break }
  }
  if {$sevenZip eq "" && $::windowsOS} {
    foreach var {ProgramFiles ProgramW6432 ProgramFiles(x86)} {
      if {[info exists ::env($var)]} {
        set exe [file join $::env($var) 7-Zip 7z.exe]
        if {[file executable $exe]} { set sevenZip [list $exe]; break }
      }
    }
  }
  if {$sevenZip ne ""} {
    return [list {*}$sevenZip x -y -o$dir $archive]
  }
  # libarchive's tar reads .7z: bsdtar, and the tar of macOS and of recent
  # Windows. GNU tar does not.
  set bsdtar [auto_execok bsdtar]
  if {$bsdtar eq ""} {
    set tar [auto_execok tar]
    if {$tar ne "" && ![catch {exec {*}$tar --version} ver] \
        && [string match -nocase "*bsdtar*" $ver]} {
      set bsdtar $tar
    }
  }
  if {$bsdtar ne ""} {
    return [list {*}$bsdtar -xf $archive -C $dir]
  }
  if {$ext eq ".zip" && [auto_execok unzip] ne ""} {
    return [list {*}[auto_execok unzip] -q -o $archive -d $dir]
  }
  return ""
}

# Unpack archive into dir. Returns 1 on success; reports a failure itself.
proc ::dbdownload::unpack {archive dir title} {
  file mkdir $dir
  set cmd [::dbdownload::unpackCommand $archive $dir]
  if {$cmd eq ""} {
    ::dbdownload::closeProgress
    tk_messageBox -icon error -type ok -title $title -message [tr DbDlNo7z]
    return 0
  }
  ::dbdownload::showProgress $title
  ::dbdownload::setProgress [format [tr DbDlUnpacking] [file tail $archive]] -1
  lassign [::dbdownload::run $cmd] status output
  if {$status eq "cancel"} { return 0 }
  if {$status ne "ok"} {
    ::dbdownload::closeProgress
    tk_messageBox -icon error -type ok -title $title \
      -message [format [tr DbDlUnpackFailed] [file tail $archive] $output]
    return 0
  }
  return 1
}

proc ::dbdownload::mb {bytes} {
  return [format "%.0f MB" [expr {$bytes / 1048576.0}]]
}

################################################################################
# Downloading
################################################################################

# The size of the file at url in bytes, 0 if the server does not say, -1 if
# there is no such file (HTTP 403/404/410), or -2 if the check itself failed
# (timeout, network or server error).
proc ::dbdownload::remoteSize {url} {
  set curl [auto_execok curl]
  if {$curl ne ""} {
    if {[catch {exec {*}$curl -sSfIL --max-time 30 $url} head]} {
      return [expr {[regexp {returned error: (403|404|410)} $head] ? -1 : -2}]
    }
  } else {
    if {[catch {
      package require http
      package require tls
      ::http::register https 443 [list ::tls::socket -autoservername true]
      set token [::http::geturl $url -validate 1 -timeout 30000]
      set code [::http::ncode $token]
      set head ""
      foreach {k v} [::http::meta $token] { append head "$k: $v\n" }
      ::http::cleanup $token
    }]} {
      return -2
    }
    if {$code != 200} {
      return [expr {$code in {403 404 410} ? -1 : -2}]
    }
  }
  set size 0
  set origSize 0
  foreach line [split $head "\n"] {
    if {[regexp -nocase {^content-length:\s*(\d+)} $line -> n]} { set size $n }
    if {[regexp -nocase {^x-archive-orig-content-length:\s*(\d+)} $line -> n]} { set origSize $n }
  }
  if {$size == 0 && $origSize > 0} { set size $origSize }
  return $size
}

# Download url to file, with a progress window. Returns "" when done,
# "cancel" when the user stopped it, or the error.
proc ::dbdownload::download {url file label} {
  variable job
  set job(done) ""
  set job(cancel) ""
  set size [::dbdownload::remoteSize $url]
  if {$job(done) eq "cancel"} {
    return cancel
  }
  ::dbdownload::showProgress $label
  set curl [auto_execok curl]
  if {$curl ne ""} {
    set poll [list ::dbdownload::downloadPoll $file $size $label]
    lassign [::dbdownload::run [list {*}$curl -L -f -sS --retry 2 -o $file $url] $poll] \
      status output
  } else {
    lassign [::dbdownload::httpDownload $url $file $size $label] status output
  }
  if {$status eq "cancel"} {
    catch {file delete $file}
    return cancel
  }
  if {$status ne "ok"} {
    catch {file delete $file}
    return [expr {$output eq "" ? [tr DbDlUnreachable] : $output}]
  }
  if {![file exists $file] || ($size > 0 && [file size $file] != $size)} {
    return [tr DbDlIncomplete]
  }
  return ""
}

proc ::dbdownload::downloadPoll {file size label} {
  set got [expr {[file exists $file] ? [file size $file] : 0}]
  if {$size > 0} {
    ::dbdownload::setProgress [format [tr DbDlDownloading] $label \
      [::dbdownload::mb $got] [::dbdownload::mb $size]] [expr {double($got) / $size}]
  } else {
    ::dbdownload::setProgress [format [tr DbDlDownloadingNoSize] $label \
      [::dbdownload::mb $got]] -1
  }
}

# Without curl: Tcl's http package, which needs the tls package for https.
proc ::dbdownload::httpDownload {url file size label} {
  variable job
  if {[catch {
    package require http
    package require tls
    ::http::register https 443 [list ::tls::socket -autoservername true]
  } err]} {
    return [list error [tr DbDlNoDownloader]]
  }
  if {[info exists job(done)] && $job(done) eq "cancel"} {
    return {cancel ""}
  }
  set fd [open $file wb]
  set job(done) ""
  set job(cancel) ""
  if {[catch {
    set token [::http::geturl $url -channel $fd -binary 1 -timeout 120000 \
      -progress [list ::dbdownload::httpProgress $label] \
      -command [list ::dbdownload::httpDone]]
  } err]} {
    close $fd
    return [list error $err]
  }
  set job(cancel) [list ::http::reset $token cancel]
  vwait ::dbdownload::job(done)
  close $fd
  set status [::http::status $token]
  set code [::http::ncode $token]
  set err [::http::error $token]
  ::http::cleanup $token
  if {$job(done) eq "cancel" || $status eq "cancel"} { return {cancel ""} }
  if {$status ne "ok" || $code != 200} {
    return [list error [expr {$err ne "" ? $err : "HTTP $code"}]]
  }
  return {ok ""}
}

proc ::dbdownload::httpProgress {label token total current} {
  if {$total > 0} {
    ::dbdownload::setProgress [format [tr DbDlDownloading] $label \
      [::dbdownload::mb $current] [::dbdownload::mb $total]] \
      [expr {double($current) / $total}]
  } else {
    ::dbdownload::setProgress [format [tr DbDlDownloadingNoSize] $label \
      [::dbdownload::mb $current]] -1
  }
}

proc ::dbdownload::httpDone {token} {
  if {$::dbdownload::job(done) eq ""} { set ::dbdownload::job(done) ok }
}

################################################################################
# Running a program without freezing the window
################################################################################

# Run cmd, calling poll every half second while it runs. Returns {ok output},
# {error output} or {cancel ""}.
proc ::dbdownload::run {cmd {poll ""}} {
  variable job
  if {[catch {open |[list {*}$cmd 2>@1] r} chan]} {
    return [list error $chan]
  }
  fconfigure $chan -blocking 0 -translation auto
  set job(chan) $chan
  set job(output) ""
  set job(done) ""
  set job(poll) $poll
  set job(cancel) [list ::dbdownload::kill $chan]
  fileevent $chan readable [list ::dbdownload::readable $chan]
  ::dbdownload::tick
  vwait ::dbdownload::job(done)
  after cancel ::dbdownload::tick
  set job(cancel) ""
  if {$job(done) eq "cancel"} {
    catch {close $chan}
    return {cancel ""}
  }
  fconfigure $chan -blocking 1
  if {[catch {close $chan} err]} {
    return [list error [string trim "$job(output)\n$err"]]
  }
  return [list ok $job(output)]
}

proc ::dbdownload::readable {chan} {
  variable job
  append job(output) [read $chan]
  if {[eof $chan]} {
    fileevent $chan readable {}
    if {$job(done) eq ""} { set job(done) eof }
  }
}

proc ::dbdownload::tick {} {
  variable job
  if {$job(poll) ne ""} { catch {uplevel #0 $job(poll)} }
  after 500 ::dbdownload::tick
}

proc ::dbdownload::kill {chan} {
  foreach p [pid $chan] {
    if {$::windowsOS} {
      catch {exec taskkill /F /T /PID $p}
    } else {
      catch {exec kill $p}
    }
  }
}

proc ::dbdownload::cancel {} {
  variable job
  variable cancelRequested
  set cancelRequested 1
  if {[info exists job(cancel)] && $job(cancel) ne ""} {
    catch {uplevel #0 $job(cancel)}
  }
  set job(done) cancel
}

################################################################################
# Progress window
################################################################################

proc ::dbdownload::showProgress {title} {
  variable progressHook
  if {$progressHook ne ""} {
    catch { {*}$progressHook $title -1 }
    return
  }
  set w .dbdlProgress
  if {[winfo exists $w]} {
    wm title $w $title
    return
  }
  toplevel $w
  wm title $w $title
  wm resizable $w 0 0
  ttk::frame $w.f -padding {10 10}
  ttk::label $w.f.text -width 60 -anchor w
  ttk::progressbar $w.f.bar -length 420 -mode determinate -maximum 1.0
  ttk::button $w.f.cancel -text [tr Cancel] -command ::dbdownload::cancel
  pack $w.f.text -side top -fill x -pady {0 6}
  pack $w.f.bar -side top -fill x
  pack $w.f.cancel -side top -pady {8 0}
  pack $w.f -fill both -expand 1
  wm protocol $w WM_DELETE_WINDOW ::dbdownload::cancel
  setWinLocation $w
  catch {grab $w}
}

# fraction < 0 shows a moving bar for work whose length is unknown.
proc ::dbdownload::setProgress {text fraction} {
  variable progressHook
  if {$progressHook ne ""} {
    catch { {*}$progressHook $text $fraction }
    return
  }
  set w .dbdlProgress
  if {![winfo exists $w]} { return }
  $w.f.text configure -text $text
  if {$fraction < 0} {
    if {[$w.f.bar cget -mode] ne "indeterminate"} {
      $w.f.bar configure -mode indeterminate
      $w.f.bar start 15
    }
  } else {
    if {[$w.f.bar cget -mode] ne "determinate"} {
      $w.f.bar stop
      $w.f.bar configure -mode determinate
    }
    $w.f.bar configure -value $fraction
  }
}

proc ::dbdownload::closeProgress {} {
  variable progressHook
  if {$progressHook ne ""} {
    catch { {*}$progressHook "" 0.0 }
    return
  }
  set w .dbdlProgress
  if {[winfo exists $w]} {
    catch {grab release $w}
    destroy $w
  }
}

###
### End of file: dbdownload.tcl
###
