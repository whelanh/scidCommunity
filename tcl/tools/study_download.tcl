# Copyright (C) 2026 scidCommunity contributors
# SPDX-License-Identifier: GPL-2.0-or-later

########################################################################
# study_download.tcl: Download chess studies from Lichess Study & Listudy
#
# Supports five study categories:
#   * endgames
#   * openings
#   * middlegames
#   * game_collections (single-player annotated game collections)
#   * tournaments      (specific major tournament game collections)
#
# Sources:
#   * Lichess Study (official API: GET /api/study/{id}.pgn and
#     GET /api/study/by/{username})
#   * Listudy (extracts embedded PGN from https://listudy.org/en/studies/{slug},
#     with fallback to linked Lichess Study API when present)
#
# Downloaded PGNs are imported into a new or open Scid .si5 database via
# ::dbdownload::chooseTarget and ::dbdownload::importPgn.
#
# Pure catalog/parsing helpers stay Tk-free so tests can run under tclsh.
########################################################################

namespace eval ::studydl {
    variable userAgent "scidCommunity-download-manager"

    # Web discovery URLs (opened in user's browser for full interactive search).
    variable browseUrls
    array set browseUrls {
        endgames,lichess         "https://lichess.org/study/topic/Endgame/popular"
        openings,lichess         "https://lichess.org/study/topic/Opening/popular"
        middlegames,lichess      "https://lichess.org/study/topic/Middlegame/popular"
        game_collections,lichess "https://lichess.org/study/topic/Game%20Collection/popular"
        tournaments,lichess      "https://lichess.org/study/topic/Tournament/popular"
        endgames,listudy         "https://listudy.org/en/endgames"
        openings,listudy         "https://listudy.org/en/studies/search"
        middlegames,listudy      "https://listudy.org/en/studies/search"
        game_collections,listudy "https://listudy.org/en/studies/search"
        tournaments,listudy      "https://listudy.org/en/studies/search"
    }
}

# ########################################################################
# Curated boilerplate study catalog
# ########################################################################

proc ::studydl::catalog {{category ""}} {
    set all [list \
        [dict create \
            id "lich_vMmllPNw" category endgames source lichess ref "vMmllPNw" \
            title "Endgames" author "Lichess Community" releaseDate "2018-12-03" \
            description "Core endgame course covering rook-and-pawn endings, opposition, Lucena, Philidor, and essential theoretical positions."] \
        [dict create \
            id "lich_dWUwAWzA" category endgames source lichess ref "dWUwAWzA" \
            title "Practice: Endgame Practice With Computer" author "Lichess Community" releaseDate "2020-04-10" \
            description "Practical endgame positions designed for conversion and defensive drill against an engine."] \
        [dict create \
            id "lich_wukLYIXj" category endgames source lichess ref "wukLYIXj" \
            title "Beginner Endgames You Must Know!" author "noseknowsall" releaseDate "2021-05-24" \
            description "21 annotated chapters covering essential beginner endgames: basic checkmates, opposition, key squares, rule of the square, and pawn races."] \
        [dict create \
            id "lich_UsqmCsgC" category endgames source lichess ref "UsqmCsgC" \
            title "Intermediate Endgames You Must Know!" author "noseknowsall" releaseDate "2021-05-28" \
            description "25 annotated chapters on intermediate theoretical endings: Lucena, Philidor, triangulation, bishop vs. knight, and queen vs. pawn."] \
        [dict create \
            id "lich_UO2zqigQ" category endgames source lichess ref "UO2zqigQ" \
            title "Advanced Endgames You Must Know!" author "noseknowsall" releaseDate "2021-08-01" \
            description "27 master-level endgame chapters covering Vancura defense, fortresses, opposite-colored bishops, and complex rook endings."] \
        [dict create \
            id "lich_bnboDhFM" category endgames source lichess ref "bnboDhFM" \
            title "Rook Endgames You Must Know!" author "noseknowsall" releaseDate "2021-10-10" \
            description "29 dedicated rook-endgame chapters covering cutting off the king, short/long-side defenses, active rooks, and practical conversion."] \
        [dict create \
            id "lich_xtDSXkyi" category endgames source lichess ref "xtDSXkyi" \
            title "More Endgames You Must Know!" author "noseknowsall" releaseDate "2021-06-27" \
            description "22 additional annotated endgame studies expanding on practical minor-piece, rook, and pawn endings."] \
        [dict create \
            id "lich_cCLpN3rC" category endgames source lichess ref "cCLpN3rC" \
            title "Basic Endgames" author "dubear504" releaseDate "2025-06-02" \
            description "57 concise drills and annotated reference chapters for foundational king, pawn, minor-piece, and rook endings."] \
        [dict create \
            id "lich_kSK7Uq54" category endgames source lichess ref "kSK7Uq54" \
            title "Tactics in Pawn Endgames" author "njswift" releaseDate "2023-02-11" \
            description "64 pawn-endgame chapters focusing on breakthroughs, zugzwang, distant passed pawns, corresponding squares, and tactical tricks."] \
        [dict create \
            id "lich_ZkCxh0nB" category openings source lichess ref "ZkCxh0nB" \
            title "Ruy Lopez (Spanish Opening)" author "LeninPerez" releaseDate "2021-02-26" \
            description "Annotated introduction to the Ruy Lopez covering Exchange traps, Morphy Defense, Closed main lines, and classic model games."] \
        [dict create \
            id "lich_A4EBp7Ds" category openings source lichess ref "A4EBp7Ds" \
            title "French Defence Repertoire" author "Mr_Pennings" releaseDate "2020-08-12" \
            description "Structured French Defence lines and ideas against the Advance, Exchange, Tarrasch, and Classical systems."] \
        [dict create \
            id "lich_ePMOV5k4" category openings source lichess ref "ePMOV5k4" \
            title "Vienna Opening Repertoire" author "Lichess Community" releaseDate "2020-07-30" \
            description "Complete Vienna Game & Gambit repertoire for White with key tactical ideas and sidelines."] \
        [dict create \
            id "lich_r7IsnoO1" category openings source lichess ref "r7IsnoO1" \
            title "Pirc Defense" author "Lichess Community" releaseDate "2020-10-10" \
            description "Hypermodern Pirc Defense counterattacking repertoire against 1.e4."] \
        [dict create \
            id "list_4gr5df" category openings source listudy ref "4gr5df-london-system-repertoire" \
            title "London System Repertoire" author "Listudy Community" releaseDate "2018-05-18" \
            description "Popular Listudy opening repertoire for White featuring solid London System setups and typical plans."] \
        [dict create \
            id "list_4l04wl" category openings source listudy ref "4l04wl-caro-kann-black" \
            title "Caro-Kann Defense (Black)" author "Listudy Community" releaseDate "2019-03-19" \
            description "Black repertoire against 1.e4 covering Classical, Advance, Exchange, and Fantasy variations."] \
        [dict create \
            id "list_3bwkcd" category openings source listudy ref "3bwkcd-ruy-lopez" \
            title "Ruy Lopez Repertoire" author "Listudy Community" releaseDate "2021-02-26" \
            description "Popular Listudy Spanish Opening study with annotated chapters and Capablanca/Kasparov model games."] \
        [dict create \
            id "list_gxvxy0" category openings source listudy ref "gxvxy0-kings-indian-defense" \
            title "King's Indian Defense" author "Listudy Community" releaseDate "2020" \
            description "Dynamic King's Indian Defense repertoire against 1.d4 with kingside attacking plans."] \
        [dict create \
            id "list_7ouhva" category openings source listudy ref "7ouhva-the-italian-game" \
            title "The Italian Game" author "Listudy Community" releaseDate "2020-12-27" \
            description "Core Giuoco Piano, Two Knights Defense, and Evans Gambit lines for club and tournament players."] \
        [dict create \
            id "list_f863te" category openings source listudy ref "f863te-sicilian-dragon" \
            title "Sicilian Dragon" author "Listudy Community" releaseDate "2020-02-13" \
            description "Sharp Sicilian Dragon repertoire covering the Yugoslav Attack and Classical setups."] \
        [dict create \
            id "list_lqioku" category middlegames source listudy ref "lqioku-queens-gambit-structures" \
            title "Queen's Gambit Pawn Structures" author "Listudy Community" releaseDate "2017-12-12" \
            description "Strategic middlegame guide to Queen's Gambit structures: Carlsbad minority attack, IQP, and hanging pawns."] \
        [dict create \
            id "list_vqaup7" category middlegames source listudy ref "vqaup7-opening-traps" \
            title "Opening & Early Middlegame Traps" author "Listudy Community" releaseDate "2016-07-21" \
            description "High-frequency tactical traps and punishments transitioning from the opening into the middlegame."] \
        [dict create \
            id "lich_Wn7aMkPy" category middlegames source lichess ref "Wn7aMkPy" \
            title "Logical Chess: Move by Move (Chernev)" author "jomega" releaseDate "2020-04-15" \
            description "Annotated move-by-move instructional games teaching classical middlegame strategy, piece activity, and kingside attacks."] \
        [dict create \
            id "lich_3EUMrN8q" category middlegames source lichess ref "3EUMrN8q" \
            title "Calculation: Stock Forcing Moves" author "njswift" releaseDate "2021-11-04" \
            description "Middlegame calculation exercises focused on checks, captures, and forcing tactical sequences."] \
        [dict create \
            id "lich_QBD3NlHM" category middlegames source lichess ref "QBD3NlHM" \
            title "Calculation: Stock Mating Attacks" author "njswift" releaseDate "2021-11-05" \
            description "Direct middlegame mating attacks, king-hunt motifs, and sacrificial patterns."] \
        [dict create \
            id "lich_OcWyptbH" category middlegames source lichess ref "OcWyptbH" \
            title "Exchange Sacrifices" author "njswift" releaseDate "2021-10-20" \
            description "Positional and dynamic middlegame exchange sacrifices from master practice."] \
        [dict create \
            id "lich_FnXCOa3E" category middlegames source lichess ref "FnXCOa3E" \
            title "Magnet Combinations" author "njswift" releaseDate "2021-03-16" \
            description "Tactical attraction and decoy combinations that pull the enemy king or pieces onto fatal squares."] \
        [dict create \
            id "lich_EZYSOH4X" category middlegames source lichess ref "EZYSOH4X" \
            title "Anand's Knights" author "njswift" releaseDate "2021-10-19" \
            description "Middlegame knight outposts, maneuvers, and tactical leaps from Viswanathan Anand's games."] \
        [dict create \
            id "lich_miI3fn8S" category game_collections source lichess ref "miI3fn8S" \
            title "Bobby Fischer: My 60 Memorable Games" author "noseknowsall" releaseDate "2021-06-17" \
            description "Complete annotated collection of Bobby Fischer's landmark 60 Memorable Games."] \
        [dict create \
            id "lich_r072zv4F" category game_collections source lichess ref "r072zv4F" \
            title "Mikhail Tal's Brilliant Games (Annotated)" author "bosburp" releaseDate "2024-05-20" \
            description "Annotated attacking masterpieces and dazzling tactical sacrifices by the 8th World Champion Mikhail Tal."] \
        [dict create \
            id "lich_VQEFoO70" category game_collections source lichess ref "VQEFoO70" \
            title "Paul Morphy's Best Games (Annotated)" author "wannaberomantic" releaseDate "2021-05-07" \
            description "Classic annotated Paul Morphy games demonstrating rapid development, open lines, and initiative."] \
        [dict create \
            id "lich_QbbshyfO" category game_collections source lichess ref "QbbshyfO" \
            title "64 Best Games of José Raúl Capablanca" author "haurtlags64" releaseDate "2021-04-06" \
            description "64 annotated games showcasing Capablanca's crystal-clear positional judgment and endgame technique."] \
        [dict create \
            id "lich_HUaYfhh5" category game_collections source lichess ref "HUaYfhh5" \
            title "Garry Kasparov: Kasparov on Kasparov (Games 1-60)" author "njswift" releaseDate "2022-07-23" \
            description "Curated game collection spanning Garry Kasparov's rise and dynamic world championship battles."] \
        [dict create \
            id "lich_oZOHOcQ3" category game_collections source lichess ref "oZOHOcQ3" \
            title "Magnus Carlsen: Best Games & Highlights" author "incognito18" releaseDate "2021-12-14" \
            description "Selected signature victories and endgame squeezes by Magnus Carlsen."] \
        [dict create \
            id "lich_MxX6IgVD" category game_collections source lichess ref "MxX6IgVD" \
            title "Anatoly Karpov: Master Games (Caro-Kann)" author "njswift" releaseDate "2021-11-11" \
            description "Anatoly Karpov's prophylactic masterpieces and positional squeezes from his Caro-Kann repertoire."] \
        [dict create \
            id "lich_3xc85vdV" category game_collections source lichess ref "3xc85vdV" \
            title "Alexander Alekhine: Alekhine Defense Games" author "njswift" releaseDate "2021-03-22" \
            description "Original attacking games by 4th World Champion Alexander Alekhine in his signature defense."] \
        [dict create \
            id "lich_YEYKDn7Q" category game_collections source lichess ref "YEYKDn7Q" \
            title "Vladimir Kramnik: Selected Games" author "njswift" releaseDate "2021-11-15" \
            description "Strategic and endgame-focused game collection from 14th World Champion Vladimir Kramnik."] \
        [dict create \
            id "lich_5ftUqVrg" category game_collections source lichess ref "5ftUqVrg" \
            title "Alireza Firouzja: Selected Games" author "njswift" releaseDate "2021-11-16" \
            description "Modern tactical and creative grandmaster battles by Alireza Firouzja."] \
        [dict create \
            id "lich_iCORwmvf" category tournaments source lichess ref "iCORwmvf" \
            title "FIDE World Chess Championship 2026 | Annotations" author "lichess" releaseDate "2026-11-24" \
            description "Official Lichess annotated games from the 2026 FIDE World Chess Championship match."] \
        [dict create \
            id "lich_Zwqt6BdF" category tournaments source lichess ref "Zwqt6BdF" \
            title "46th FIDE Chess Olympiad 2026 | Puzzle Pack" author "lichess" releaseDate "2026-10-05" \
            description "Curated tactical moments and critical positions from the 46th FIDE Chess Olympiad."] \
        [dict create \
            id "lich_Y1yXP80U" category tournaments source lichess ref "Y1yXP80U" \
            title "FIDE Candidates 2026 | Annotations" author "lichess" releaseDate "2026-03-30" \
            description "Official Lichess annotated grandmaster games from the 2026 FIDE Candidates Tournament."] \
        [dict create \
            id "lich_y4CM41x8" category tournaments source lichess ref "y4CM41x8" \
            title "Tata Steel Chess 2026 | Annotations" author "lichess" releaseDate "2026-01-22" \
            description "Annotated games from Wijk aan Zee's prestigious Tata Steel Chess 2026 super-tournament."] \
        [dict create \
            id "lich_9c2VHkcn" category tournaments source lichess ref "9c2VHkcn" \
            title "FIDE World Cup 2025 | Annotations" author "lichess" releaseDate "2025-11-25" \
            description "Annotated knockout encounters from the 2025 FIDE World Cup."] \
        [dict create \
            id "lich_4kgBurog" category tournaments source lichess ref "4kgBurog" \
            title "FIDE Grand Swiss 2025 | Annotations" author "lichess" releaseDate "2025-09-04" \
            description "Official Lichess annotated key games from the 2025 FIDE Grand Swiss."] \
        [dict create \
            id "lich_LF4x850G" category tournaments source lichess ref "LF4x850G" \
            title "World Championship 2024: Annotated Games" author "lichess" releaseDate "2024-11-25" \
            description "Full annotated games from the 2024 World Chess Championship (Ding Liren vs. Gukesh D)."] \
        [dict create \
            id "lich_Mj0wdEVK" category tournaments source lichess ref "Mj0wdEVK" \
            title "Candidates & Women's Candidates 2024 | Annotations" author "lichess" releaseDate "2024-04-05" \
            description "Annotated games from the 2024 FIDE Candidates and Women's Candidates Tournaments in Toronto."] \
        [dict create \
            id "lich_eN0uvvNe" category tournaments source lichess ref "eN0uvvNe" \
            title "1961 World Championship: Botvinnik - Tal II" author "lichess" releaseDate "2021-11-29" \
            description "Historic 1961 World Chess Championship rematch between Mikhail Botvinnik and Mikhail Tal."] \
        [dict create \
            id "lich_G5ogxOsz" category tournaments source lichess ref "G5ogxOsz" \
            title "1927 World Championship: Capablanca - Alekhine" author "lichess" releaseDate "2021-11-29" \
            description "Complete historic 1927 Buenos Aires World Championship match between Capablanca and Alekhine."] \
        [dict create \
            id "lich_beM3pwZa" category tournaments source lichess ref "beM3pwZa" \
            title "1886 World Championship: Steinitz - Zukertort" author "lichess" releaseDate "2021-11-29" \
            description "The first official World Chess Championship match (Wilhelm Steinitz vs. Johannes Zukertort, 1886)."]]

    if {$category eq ""} { return $all }
    set filtered {}
    foreach item $all {
        if {[dict get $item category] eq $category} {
            lappend filtered $item
        }
    }
    return $filtered
}

proc ::studydl::browseUrl {category source} {
    variable browseUrls
    set key "$category,$source"
    if {[info exists browseUrls($key)]} {
        return $browseUrls($key)
    }
    if {$source eq "listudy"} { return "https://listudy.org/en/studies/search" }
    return "https://lichess.org/study"
}

proc ::studydl::studyWebUrl {source ref} {
    if {$source eq "listudy"} {
        return "https://listudy.org/en/studies/$ref"
    }
    return "https://lichess.org/study/$ref"
}

# ########################################################################
# Pure URL / ID / HTML / NDJSON parsing helpers
# ########################################################################

# Extract an 8-character Lichess study ID from a URL or bare ID, or "".
proc ::studydl::parseLichessId {input} {
    set s [string trim $input]
    if {$s eq ""} { return "" }
    if {[regexp {^https?://(?:www\.)?lichess\.org/(?:api/)?study/([A-Za-z0-9_-]{8})(?:[/?#.]|$)} $s -> id]} {
        return $id
    }
    if {[regexp {^[A-Za-z0-9_-]{8}$} $s]} {
        return $s
    }
    return ""
}

# Extract a Listudy study slug from a URL or bare slug, or "".
proc ::studydl::parseListudySlug {input} {
    set s [string trim $input]
    if {$s eq ""} { return "" }
    if {[regexp {^https?://(?:www\.)?listudy\.org/(?:[a-z]{2}/)?studies/([A-Za-z0-9][A-Za-z0-9_-]*)(?:[/?#]|$)} $s -> slug]} {
        if {$slug in {search new}} { return "" }
        return $slug
    }
    if {[regexp {^[a-z0-9]{6}-[a-z0-9][a-z0-9-]*$} $s]} {
        return $s
    }
    return ""
}

# Auto-detect {source ref} from user input (Lichess URL/ID or Listudy URL/slug).
# Returns {lichess <id>} | {listudy <slug>} | {"" ""}.
proc ::studydl::detectSourceAndRef {input} {
    set s [string trim $input]
    if {[string match -nocase "*listudy.org*" $s]} {
        set slug [::studydl::parseListudySlug $s]
        if {$slug ne ""} { return [list listudy $slug] }
        return [list "" ""]
    }
    set lid [::studydl::parseLichessId $s]
    if {$lid ne ""} { return [list lichess $lid] }
    set slug [::studydl::parseListudySlug $s]
    if {$slug ne ""} { return [list listudy $slug] }
    return [list "" ""]
}

# Decode a JSON string literal body safely without evaluating Tcl commands.
proc ::studydl::unescapeJson {s} {
    return [subst -nocommands -novariables $s]
}

# Parse Lichess GET /api/study/by/{username} NDJSON into list of dicts:
# {id name updatedAt}.
proc ::studydl::parseLichessUserNdjson {ndjson} {
    set out {}
    foreach line [split $ndjson "\n"] {
        set line [string trim $line]
        if {$line eq ""} { continue }
        set id ""
        set name ""
        set updatedAt 0
        if {![regexp {"id"\s*:\s*"([A-Za-z0-9_-]+)"} $line -> id]} { continue }
        if {[regexp {"name"\s*:\s*"((?:[^"\\]|\\.)*)"} $line -> rawName]} {
            catch { set name [::studydl::unescapeJson $rawName] }
        }
        regexp {"updatedAt"\s*:\s*(\d+)} $line -> updatedAt
        if {$name eq ""} { set name $id }
        lappend out [dict create id $id name $name updatedAt $updatedAt]
    }
    return $out
}

# Extract embedded PGN from a Listudy study HTML page.
# Returns dict {pgn <text> lichessId <fallbackId>}.
proc ::studydl::extractListudyPgn {html} {
    set lichessId ""
    regexp {https?://lichess\.org/study/([A-Za-z0-9_-]{8})} $html -> lichessId

    set raw ""
    set marker "var pgn = clean_pgn(`"
    set start [string first $marker $html]
    if {$start >= 0} {
        set bodyStart [expr {$start + [string length $marker]}]
        set end [string first "`);" $html $bodyStart]
        if {$end > $bodyStart} {
            set raw [string range $html $bodyStart [expr {$end - 1}]]
        }
    }

    set pgn ""
    if {$raw ne ""} {
        # Unescape JS template string and HTML entities used by Phoenix templates.
        set pgn [string map [list \
            {\&quot;} {"} \
            {\&#39;} {'} \
            {&quot;} {"} \
            {&#39;} {'} \
            {&#x27;} {'} \
            {&apos;} {'} \
            {&lt;} {<} \
            {&gt;} {>} \
            {&amp;} {&} \
            {\n} "\n" \
            {\r} "" \
            {\t} "\t" \
            {\`} "`" \
            {\\} "\\" \
            "\ufeff" "" \
        ] $raw]
        # Normalize castling zeros as Listudy's clean_pgn does.
        regsub -all {\m0-0-0\M} $pgn "O-O-O" pgn
        regsub -all {\m0-0\M} $pgn "O-O" pgn
        set pgn [string trim $pgn]
        # Verify it actually looks like PGN data.
        if {![regexp {\[(Event|Site|FEN|White)\s+"} $pgn]} {
            set pgn ""
        }
    }
    return [dict create pgn $pgn lichessId $lichessId]
}

# Turn a study title into a clean default .si5 filename.
proc ::studydl::sanitizeFilename {title} {
    set clean [string trim $title]
    # Keep ASCII letters, digits, spaces, hyphens, underscores.
    regsub -all {[^A-Za-z0-9 _-]+} $clean " " clean
    regsub -all {\s+} $clean " " clean
    set clean [string trim $clean " _-"]
    if {$clean eq ""} { set clean "Study" }
    if {[string length $clean] > 60} {
        set clean [string trim [string range $clean 0 59]]
    }
    return "${clean}.si5"
}

# Read optional Lichess personal token if user configured ::lichstudy earlier.
proc ::studydl::readLichessToken {} {
    if {[info exists ::lichstudy::token] && $::lichstudy::token ne ""} {
        return $::lichstudy::token
    }
    if {[info exists ::scidUserDir] && $::scidUserDir ne ""} {
        set p [file join $::scidUserDir lichess_study token.txt]
        if {[file exists $p]} {
            if {![catch {
                set f [open $p r]
                fconfigure $f -encoding utf-8
                set tok [string trim [read $f]]
                close $f
            }]} {
                return $tok
            }
        }
    }
    return ""
}

# ########################################################################
# Network downloads & Scid database import
# ########################################################################

# Fetch a Lichess study PGN asynchronously to $destFile.
# Returns {ok ""} | {cancel ""} | {error message}.
proc ::studydl::downloadLichessPgn {studyId destFile {progressCmd ""}} {
    set url "https://lichess.org/api/study/${studyId}.pgn"
    set token [::studydl::readLichessToken]

    # When a Lichess token is available and curl exists, write the Authorization
    # header into a private temporary curl config file (-K) created exclusively
    # in a user-private directory (0600) so the token never appears on the
    # command line and cannot be hijacked in a shared database directory.
    set curl [::enginedl::resolveTool curl]
    if {$token ne "" && $curl ne ""} {
        if {[info exists ::scidUserDir] && $::scidUserDir ne ""} {
            set privDir [file join $::scidUserDir "tmp"]
        } else {
            set privDir [file dirname $destFile]
        }
        file mkdir $privDir
        if {![info exists ::windowsOS] || !$::windowsOS} {
            catch {file attributes $privDir -permissions 0700}
        }
        set escToken [string map {\\ \\\\ \" \\\"} $token]
        set cfgFile ""
        set fh ""
        for {set attempt 0} {$attempt < 20} {incr attempt} {
            set cand [file join $privDir "lichess_[pid]_[clock clicks]_${attempt}.curlcfg"]
            if {![catch {open $cand {WRONLY CREAT EXCL} 0600} openedFh]} {
                set cfgFile $cand
                set fh $openedFh
                break
            }
        }
        if {$fh eq ""} {
            return [list error "Could not create private temporary config file for Lichess authentication"]
        }
        try {
            puts $fh "header = \"Authorization: Bearer $escToken\""
            close $fh
            set fh ""
            lassign [::enginedl::downloadFileAsync $url $destFile \
                "Lichess study $studyId" 0 $progressCmd [list -K $cfgFile]] st err
            if {$st ne "ok"} { return [list $st $err] }
            return {ok ""}
        } finally {
            if {$fh ne ""} { catch {close $fh} }
            if {$cfgFile ne ""} { catch {file delete -force $cfgFile} }
        }
    }

    set extraHeaders {}
    if {$token ne ""} {
        lappend extraHeaders Authorization "Bearer $token"
    }
    lassign [::enginedl::downloadFileAsync $url $destFile "Lichess study $studyId" 0 $progressCmd {} $extraHeaders] st err
    if {$st ne "ok"} { return [list $st $err] }
    return {ok ""}
}

# Fetch a Lichess user's public studies via GET /api/study/by/{username}.
# Returns {ok listOfDicts} | {cancel ""} | {error message}.
proc ::studydl::fetchLichessUserStudies {username {progressCmd ""}} {
    set user [string trim $username]
    if {![regexp {^[A-Za-z0-9_-]{2,30}$} $user]} {
        return [list error "Invalid Lichess username: $user"]
    }
    set url "https://lichess.org/api/study/by/$user"
    lassign [::enginedl::fetchTextAsync_ $url [list "Accept: application/x-ndjson"] \
        $progressCmd "Fetching studies by $user..."] st body
    if {$st ne "ok"} { return [list $st $body] }
    set studies [::studydl::parseLichessUserNdjson $body]
    return [list ok $studies]
}

# Fetch a Listudy study page, extract its embedded PGN, and write to $destFile.
# Returns {ok ""} | {cancel ""} | {error message}.
proc ::studydl::downloadListudyPgn {slug destFile {progressCmd ""}} {
    set url "https://listudy.org/en/studies/$slug"
    lassign [::enginedl::fetchTextAsync_ $url {} $progressCmd "Fetching Listudy study $slug..."] st html
    if {$st ne "ok"} { return [list $st $html] }

    set extracted [::studydl::extractListudyPgn $html]
    set pgn [dict get $extracted pgn]
    set fallbackLichess [dict get $extracted lichessId]

    if {$pgn ne ""} {
        file mkdir [file dirname $destFile]
        set f [open $destFile w]
        fconfigure $f -encoding utf-8 -translation lf
        puts $f $pgn
        close $f
        return {ok ""}
    }

    if {$fallbackLichess ne ""} {
        return [::studydl::downloadLichessPgn $fallbackLichess $destFile $progressCmd]
    }
    return [list error "Could not extract PGN from Listudy study '$slug'."]
}

# Download a study and import its PGN into a new or open Scid .si5 database.
# Returns {ok ""} | {cancel ""} | {error message}.
proc ::studydl::installStudy {source ref title {progressCmd ""}} {
    set defaultName [::studydl::sanitizeFilename $title]
    set dlgTitle "Download Study: $title"
    lassign [::dbdownload::chooseTarget $dlgTitle $defaultName] target newFile
    if {$target eq ""} { return {cancel ""} }
    set targetIdentity [::dbdownload::targetIdentity $target]

    set work [::dbdownload::makeWorkDir $target $newFile]
    if {$work eq ""} { return [list error "Could not create temporary work directory."] }
    set pgnFile [file join $work "study.pgn"]

    try {
        if {$source eq "listudy"} {
            lassign [::studydl::downloadListudyPgn $ref $pgnFile $progressCmd] st err
        } else {
            lassign [::studydl::downloadLichessPgn $ref $pgnFile $progressCmd] st err
        }
        if {$st ne "ok"} { return [list $st $err] }
        if {![file exists $pgnFile] || [file size $pgnFile] == 0} {
            return [list error "Downloaded study PGN is empty."]
        }
        if {$progressCmd ne ""} {
            catch { {*}$progressCmd "Importing $title into Scid database..." -1 }
        }
        set impRes [::dbdownload::importPgn $target $newFile [list $pgnFile] $dlgTitle $targetIdentity]
        if {$impRes eq "cancel"} {
            return {cancel ""}
        }
        if {$impRes ne "ok"} {
            return [list error "PGN import did not complete cleanly."]
        }
        if {$progressCmd ne ""} {
            catch { {*}$progressCmd "Imported $title" 1.0 }
        }
        return {ok ""}
    } finally {
        catch {file delete -force $work}
    }
}

# Import a user-selected local PGN file into a new or open Scid .si5 database.
# Returns {ok ""} | {cancel ""} | {error message}.
proc ::studydl::importLocalPgn {pgnPath {progressCmd ""}} {
    if {$pgnPath eq "" || ![file exists $pgnPath] || [file isdirectory $pgnPath]} {
        return [list error "Selected PGN file does not exist: $pgnPath"]
    }
    set title [file rootname [file tail $pgnPath]]
    set defaultName [::studydl::sanitizeFilename $title]
    set dlgTitle "Import Local PGN: $title"
    lassign [::dbdownload::chooseTarget $dlgTitle $defaultName] target newFile
    if {$target eq ""} { return {cancel ""} }
    set targetIdentity [::dbdownload::targetIdentity $target]
    if {$progressCmd ne ""} {
        catch { {*}$progressCmd "Importing $title into Scid database..." -1 }
    }
    set impRes [::dbdownload::importPgn $target $newFile [list $pgnPath] $dlgTitle $targetIdentity]
    if {$impRes eq "cancel"} { return {cancel ""} }
    if {$impRes ne "ok"} { return [list error "PGN import did not complete cleanly."] }
    if {$progressCmd ne ""} {
        catch { {*}$progressCmd "Imported $title" 1.0 }
    }
    return {ok ""}
}
