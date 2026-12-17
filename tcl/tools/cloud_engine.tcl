# Copyright (C) 2026 scidCommunity contributors
# SPDX-License-Identifier: GPL-2.0-or-later

########################################################################
# cloud_engine.tcl: Cloud chess analysis engine driver
#
# Implements the "cloud" engine protocol (UCI = 3 in engines.lis) for
# ::enginecomm so cloud evaluation services run directly inside
# scidCommunity's Analysis Engine Window (F2 / F3):
#   * cloud://lichess  -> Lichess Cloud Eval (https://lichess.org/api/cloud-eval)
#   * cloud://chessdb  -> ChessDB Cloud Book/Eval (https://www.chessdb.cn/cdb.php)
#
# Pure parsers and position helpers stay Tk-free so tests can run under tclsh.
########################################################################

namespace eval ::cloudengine {
    variable state
    array set state {}
    variable seq 0
    variable debounceMs 150
    variable timeoutSec 10
    variable userAgent "scidCommunity-cloud-engine"

    # Optional test hook: if non-empty, invoked as {*}$transportCmd $url $callback
    # where callback expects {ok body err}. Returns an opaque cancel handle.
    variable transportCmd ""

    # Async transport bookkeeping for curl pipes and sc_cloudEval worker calls.
    variable reqSeq 0
    variable reqCallback
    variable reqBuf
    array set reqCallback {}
    array set reqBuf {}
}

# Canonical provider definitions.
proc ::cloudengine::providers {} {
    return [list \
        [dict create \
            key lichess \
            name "Lichess Cloud" \
            owner "Lichess.org" \
            cmd "cloud://lichess" \
            url "https://lichess.org" \
            api "https://lichess.org/api/cloud-eval" \
            description "Instant cloud Stockfish evaluations cached by Lichess (standard and Chess960, up to 5 lines)."] \
        [dict create \
            key chessdb \
            name "ChessDB" \
            owner "ChessDB (noobpwnftw)" \
            cmd "cloud://chessdb" \
            url "https://chessdb.cn" \
            api "https://www.chessdb.cn/cdb.php" \
            description "Massive Chinese Cloud Chess Database with deep multi-line scores, WDL rates, and principal variations."]]
}

# Normalize a preset's Cmd field to a provider key ("lichess", "chessdb", or "").
proc ::cloudengine::providerKey {cmd} {
    set s [string tolower [string trim $cmd]]
    switch -- $s {
        "cloud://lichess" - "lichess" - "https://lichess.org" { return "lichess" }
        "cloud://chessdb" - "chessdb" - "https://chessdb.cn" - "https://www.chessdb.cn" { return "chessdb" }
    }
    return ""
}

proc ::cloudengine::urlEncode {str} {
    return [string map {
        "%" "%25" " " "%20" "/" "%2F" "+" "%2B" "?" "%3F"
        "&" "%26" "=" "%3D" "#" "%23" ":" "%3A"
    } $str]
}

# ########################################################################
# Connection lifecycle (called from tcl/enginecomm.tcl)
# ########################################################################

proc ::cloudengine::init {id target} {
    variable state
    set provider [::cloudengine::providerKey $target]
    if {$provider eq ""} {
        error "Unknown cloud engine target: $target"
    }
    set state($id,provider) $provider
    set state($id,multipv) 3
    set state($id,variant) "standard"
    set state($id,timer) ""
    set state($id,handles) {}
    set state($id,gen) 0
    set state($id,channel) $::engconn(channel_$id)

    # Advertise MultiPV so the engine window's Lines toolbar/config works.
    set ::engconn(options_$id) [list \
        [list MultiPV 3 spin 3 1 5 {} 0]]

    # Finish handshake asynchronously, matching UCI/XBoard contract.
    after idle [list ::cloudengine::finishHandshake_ $id $::engconn(channel_$id)]
}

proc ::cloudengine::finishHandshake_ {id channel} {
    if {![::engine::open_ $id $channel]} { return }
    ::engine::done_ $id
}

proc ::cloudengine::sendOptions {id msgData} {
    variable state
    foreach opt $msgData {
        lassign $opt name value
        if {[string equal -nocase $name "MultiPV"]} {
            if {[string is integer -strict $value]} {
                if {$value < 1} { set value 1 }
                if {$value > 5} { set value 5 }
                set state($id,multipv) $value
                ::engine::updateOption $id "MultiPV" $value
            }
        }
    }
    set gen [expr {[info exists state($id,gen)] ? $state($id,gen) : 0}]
    after idle [list ::cloudengine::finishStep_ $id $::engconn(channel_$id) $gen "SetOptions"]
}

proc ::cloudengine::sendNewGame {id msgData} {
    variable state
    set state($id,variant) "standard"
    foreach flag $msgData {
        if {$flag eq "chess960"} {
            set state($id,variant) "chess960"
        }
    }
    set gen [expr {[info exists state($id,gen)] ? $state($id,gen) : 0}]
    after idle [list ::cloudengine::finishStep_ $id $::engconn(channel_$id) $gen "NewGame"]
}

proc ::cloudengine::finishStep_ {id channel gen {expectedWait ""}} {
    variable state
    if {![::engine::open_ $id $channel]} { return }
    if {[info exists state($id,gen)] && $state($id,gen) != $gen} { return }
    if {$expectedWait ne "" && $::engconn(waitReply_$id) ne $expectedWait} { return }
    ::engine::done_ $id
}

proc ::cloudengine::sendStopGo {id} {
    variable state
    ::cloudengine::cancelInFlight_ $id
    if {[info exists ::engconn(channel_$id)]} {
        set gen [expr {[info exists state($id,gen)] ? $state($id,gen) : 0}]
        after idle [list ::cloudengine::finishStep_ $id $::engconn(channel_$id) $gen "StopGo"]
    }
}

proc ::cloudengine::close {id} {
    variable state
    ::cloudengine::cancelInFlight_ $id
    foreach key [array names state "$id,*"] {
        unset -nocomplain state($key)
    }
}

proc ::cloudengine::cancelInFlight_ {id} {
    variable state
    if {[info exists state($id,gen)]} {
        incr state($id,gen)
    }
    if {[info exists state($id,timer)] && $state($id,timer) ne ""} {
        after cancel $state($id,timer)
        set state($id,timer) ""
    }
    if {[info exists state($id,handles)]} {
        foreach h $state($id,handles) {
            ::cloudengine::cancelFetch_ $h
        }
        set state($id,handles) {}
    }
    unset -nocomplain state($id,cdb_all_handle) state($id,cdb_pv_handle)
}

# ########################################################################
# Position resolution and Go dispatch
# ########################################################################

# Resolve a UCI position command ("position fen <fen> [moves ...]" or
# "position startpos [moves ...]") into a FEN string without altering the
# displayed game.
proc ::cloudengine::resolvePositionToFen {position} {
    set pos [string trim $position]
    set baseFen ""
    set moves ""
    if {[regexp {^position\s+fen\s+(.*?)(?:\s+moves(?:\s+(.*))?)?$} $pos -> baseFen moves]} {
        set baseFen [string trim $baseFen]
        set moves [string trim $moves]
        if {$moves eq ""} { return $baseFen }
    } elseif {[regexp {^position\s+startpos(?:\s+moves(?:\s+(.*))?)?$} $pos -> moves]} {
        set baseFen "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"
        set moves [string trim $moves]
        if {$moves eq ""} { return $baseFen }
    } elseif {[llength [info commands sc_pos]]} {
        return [sc_pos fen]
    } else {
        return ""
    }

    if {[llength [info commands sc_game]] == 0 || [llength [info commands sc_pos]] == 0} {
        return ""
    }

    # Replay moves in a temporary game slot so the user's board is untouched.
    # On any replay failure return "" so sendGo does not query a wrong board.
    set resultFen ""
    if {![catch {sc_game push copyfast}]} {
        if {![catch {
            sc_game new
            if {$baseFen ne "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"} {
                sc_game startBoard $baseFen
            }
            foreach mv $moves {
                if {$mv ne ""} { sc_move addSan $mv }
            }
            set replayed [sc_pos fen]
        }]} {
            set resultFen $replayed
        }
        catch {sc_game pop}
    }
    return $resultFen
}

# True when the side to move in FEN is Black.
proc ::cloudengine::isBlackToMove {fen} {
    return [expr {[lindex [split [string trim $fen]] 1] eq "b"}]
}

proc ::cloudengine::sendGo {id msgData} {
    variable state
    variable debounceMs
    ::cloudengine::cancelInFlight_ $id
    if {![info exists ::engconn(channel_$id)]} { return }
    set channel $::engconn(channel_$id)
    lassign $msgData position limits
    set fen [::cloudengine::resolvePositionToFen $position]
    if {$fen eq ""} {
        after idle [list ::cloudengine::finishEmpty_ $id $channel $state($id,gen)]
        return
    }
    set gen $state($id,gen)
    if {$debounceMs > 0} {
        set state($id,timer) [after $debounceMs \
            [list ::cloudengine::runQuery_ $id $channel $gen $fen]]
    } else {
        ::cloudengine::runQuery_ $id $channel $gen $fen
    }
}

proc ::cloudengine::finishEmpty_ {id channel gen} {
    variable state
    if {![::engine::open_ $id $channel]} { return }
    if {![info exists state($id,gen)] || $state($id,gen) != $gen} { return }
    if {$::engconn(waitReply_$id) ne "StopGo"} {
        ::engine::reply $id [list InfoBestMove [list "" ""]]
    }
    ::engine::done_ $id
}

proc ::cloudengine::runQuery_ {id channel gen fen} {
    variable state
    if {![::engine::open_ $id $channel]} { return }
    if {![info exists state($id,gen)] || $state($id,gen) != $gen} { return }
    set state($id,timer) ""

    set provider $state($id,provider)
    set mpv $state($id,multipv)
    set variant $state($id,variant)
    set btm [::cloudengine::isBlackToMove $fen]

    if {$provider eq "lichess"} {
        set encFen [::cloudengine::urlEncode $fen]
        set url "https://lichess.org/api/cloud-eval?fen=$encFen&multiPv=$mpv&variant=$variant"
        if {$::engconn(logSend_$id) ne ""} {
            catch {{*}$::engconn(logSend_$id) "GET $url"}
        }
        set h [::cloudengine::fetchAsync_ $url "cloud_eng_$id" \
            [list ::cloudengine::onLichessReply_ $id $channel $gen $btm]]
        if {$h ne ""} { lappend state($id,handles) $h }
    } elseif {$provider eq "chessdb"} {
        set encFen [::cloudengine::urlEncode $fen]
        set urlAll "https://www.chessdb.cn/cdb.php?action=queryall&board=$encFen&json=1"
        set urlPv  "https://www.chessdb.cn/cdb.php?action=querypv&board=$encFen&json=1"
        if {$::engconn(logSend_$id) ne ""} {
            catch {{*}$::engconn(logSend_$id) "GET $urlAll"}
            catch {{*}$::engconn(logSend_$id) "GET $urlPv"}
        }
        set state($id,cdb_all_done) 0
        set state($id,cdb_pv_done) 0
        set state($id,cdb_all_body) ""
        set state($id,cdb_pv_body) ""
        set state($id,cdb_all_handle) ""
        set state($id,cdb_pv_handle) ""
        set h1 [::cloudengine::fetchAsync_ $urlAll "cloud_cdb_all_$id" \
            [list ::cloudengine::onChessdbPart_ $id $channel $gen $mpv "all"]]
        set h2 [::cloudengine::fetchAsync_ $urlPv "cloud_cdb_pv_$id" \
            [list ::cloudengine::onChessdbPart_ $id $channel $gen $mpv "pv"]]
        if {$h1 ne ""} {
            set state($id,cdb_all_handle) $h1
            lappend state($id,handles) $h1
        }
        if {$h2 ne ""} {
            set state($id,cdb_pv_handle) $h2
            lappend state($id,handles) $h2
        }
    }
}

proc ::cloudengine::onLichessReply_ {id channel gen btm ok body err} {
    variable state
    if {![::engine::open_ $id $channel]} { return }
    if {![info exists state($id,gen)] || $state($id,gen) != $gen} { return }
    set state($id,handles) {}
    if {$::engconn(logRecv_$id) ne ""} {
        catch {{*}$::engconn(logRecv_$id) [expr {$ok ? $body : "ERR: $err"}]}
    }
    if {$::engconn(waitReply_$id) eq "StopGo"} {
        ::engine::done_ $id
        return
    }

    set bestMove ""
    if {$ok && $body ne ""} {
        set pvMsgs [::cloudengine::parseLichessJson $body $btm]
        foreach pvMsg $pvMsgs {
            if {$bestMove eq ""} {
                set bestMove [lindex [split [lindex $pvMsg 11]] 0]
            }
            ::engine::reply $id [list InfoPV $pvMsg]
            if {![::engine::open_ $id $channel]} { return }
        }
    }
    ::engine::reply $id [list InfoBestMove [list $bestMove ""]]
    if {![::engine::open_ $id $channel]} { return }
    if {![info exists state($id,gen)] || $state($id,gen) != $gen} { return }
    ::engine::done_ $id
}

proc ::cloudengine::onChessdbPart_ {id channel gen mpv part ok body err} {
    variable state
    if {![::engine::open_ $id $channel]} { return }
    if {![info exists state($id,gen)] || $state($id,gen) != $gen} { return }
    if {$::engconn(logRecv_$id) ne ""} {
        catch {{*}$::engconn(logRecv_$id) [format {[%s] %s} $part [expr {$ok ? $body : "ERR: $err"}]]}
    }
    if {$part eq "all"} {
        set state($id,cdb_all_done) 1
        set state($id,cdb_all_body) [expr {$ok ? $body : ""}]
    } else {
        set state($id,cdb_pv_done) 1
        set state($id,cdb_pv_body) [expr {$ok ? $body : ""}]
    }
    # Remove the completed part's handle immediately so cancelInFlight_ never
    # cancels a closed (and possibly OS-reused) pipe handle while waiting on the other part.
    if {[info exists state($id,cdb_${part}_handle)] && $state($id,cdb_${part}_handle) ne ""} {
        set doneH $state($id,cdb_${part}_handle)
        set state($id,cdb_${part}_handle) ""
        if {[info exists state($id,handles)]} {
            set idx [lsearch -exact $state($id,handles) $doneH]
            if {$idx >= 0} {
                set state($id,handles) [lreplace $state($id,handles) $idx $idx]
            }
        }
    }
    if {!$state($id,cdb_all_done) || !$state($id,cdb_pv_done)} {
        return
    }
    set state($id,handles) {}
    if {$::engconn(waitReply_$id) eq "StopGo"} {
        ::engine::done_ $id
        return
    }

    set pvMsgs [::cloudengine::buildChessdbPVs $state($id,cdb_all_body) $state($id,cdb_pv_body) $mpv]
    set bestMove ""
    foreach pvMsg $pvMsgs {
        if {$bestMove eq ""} {
            set bestMove [lindex [split [lindex $pvMsg 11]] 0]
        }
        ::engine::reply $id [list InfoPV $pvMsg]
        if {![::engine::open_ $id $channel]} { return }
    }
    ::engine::reply $id [list InfoBestMove [list $bestMove ""]]
    if {![::engine::open_ $id $channel]} { return }
    if {![info exists state($id,gen)] || $state($id,gen) != $gen} { return }
    ::engine::done_ $id
}

# ########################################################################
# Pure JSON parsers -> list of standard InfoPV tuples
#
# InfoPV tuple format (12 elements, matching ::uci::parseline):
#   {multipv depth seldepth nodes nps hashfull tbhits time score score_type score_wdl pv}
# Scores are always in side-to-move perspective (as UCI engines report).
# ########################################################################

# Parse Lichess /api/cloud-eval JSON response.
# Lichess reports cp/mate from White's perspective, so negate when btm == 1.
proc ::cloudengine::parseLichessJson {json btm} {
    if {$json eq ""} { return {} }
    if {![regexp {"pvs"\s*:\s*\[(.*)\]} $json -> pvsBody]} {
        return {}
    }
    set depth ""
    regexp {"depth"\s*:\s*(\d+)} $json -> depth
    set nodes ""
    if {[regexp {"knodes"\s*:\s*(\d+)} $json -> knodes]} {
        set nodes [expr {$knodes * 1000}]
    }

    set out {}
    set mpv 0
    foreach obj [regexp -all -inline {\{[^\{\}]*\}} $pvsBody] {
        set moves ""
        if {![regexp {"moves"\s*:\s*"([^"]*)"} $obj -> moves]} { continue }
        set moves [string trim $moves]
        if {$moves eq ""} { continue }

        set score ""
        set scoreType "cp"
        if {[regexp {"mate"\s*:\s*(-?\d+)} $obj -> mateVal]} {
            set score $mateVal
            set scoreType "mate"
        } elseif {[regexp {"cp"\s*:\s*(-?\d+)} $obj -> cpVal]} {
            set score $cpVal
            set scoreType "cp"
        }
        if {$score ne "" && $btm} {
            set score [expr {0 - $score}]
        }
        incr mpv
        lappend out [list $mpv $depth {} $nodes {} {} {} {} $score $scoreType {} $moves]
    }
    return $out
}

# Normalize a ChessDB integer score to {score scoreType}.
# ChessDB encodes mate scores near +-30000 (30000 - plies) and tablebase wins
# near +-20000..25000. Scores with |score| >= 29000 are converted to UCI mate-in-N.
proc ::cloudengine::normalizeChessdbScore {rawScore} {
    if {![string is integer -strict $rawScore]} {
        return [list "" "cp"]
    }
    set absVal [expr {abs($rawScore)}]
    if {$absVal >= 29000 && $absVal <= 30000} {
        set plies [expr {30000 - $absVal}]
        set moves [expr {($plies + 1) / 2}]
        if {$moves < 1} { set moves 1 }
        if {$rawScore < 0} { set moves [expr {0 - $moves}] }
        return [list $moves "mate"]
    }
    return [list $rawScore "cp"]
}

# Parse ChessDB querypv JSON response. Returns dict {depth score pv} or empty dict.
proc ::cloudengine::parseChessdbQueryPv {json} {
    if {$json eq ""} { return {} }
    if {![regexp {"status"\s*:\s*"ok"} $json]} { return {} }
    set depth ""
    regexp {"depth"\s*:\s*(\d+)} $json -> depth
    set score ""
    regexp {"score"\s*:\s*(-?\d+)} $json -> score
    set pvMoves {}
    if {[regexp {"pv"\s*:\s*\[([^\]]*)\]} $json -> pvArr]} {
        foreach {_ m} [regexp -all -inline {"([a-h][1-8][a-h][1-8][qrbn]?)"} $pvArr] {
            lappend pvMoves $m
        }
    }
    if {[llength $pvMoves] == 0} { return {} }
    return [dict create depth $depth score $score pv [join $pvMoves " "]]
}

# Parse ChessDB queryall JSON response.
# Returns list of dicts: {uci score wdl} where wdl is {win draw lose} in per-mille or {}.
proc ::cloudengine::parseChessdbQueryAll {json} {
    if {$json eq ""} { return {} }
    if {![regexp {"status"\s*:\s*"ok"} $json]} { return {} }
    if {![regexp {"moves"\s*:\s*\[(.*)\]} $json -> movesBody]} { return {} }

    set out {}
    foreach obj [regexp -all -inline {\{[^\{\}]*\}} $movesBody] {
        set uci ""
        if {![regexp {"uci"\s*:\s*"([^"]+)"} $obj -> uci]} { continue }
        set score ""
        regexp {"score"\s*:\s*(-?\d+)} $obj -> score
        set wdl {}
        if {[regexp {"winrate"\s*:\s*"?([0-9.]+)"?} $obj -> wr] &&
            [regexp {"drawrate"\s*:\s*"?([0-9.]+)"?} $obj -> dr] &&
            [regexp {"lossrate"\s*:\s*"?([0-9.]+)"?} $obj -> lr]} {
            set wdl [list \
                [expr {int(round(double($wr) * 10.0))}] \
                [expr {int(round(double($dr) * 10.0))}] \
                [expr {int(round(double($lr) * 10.0))}]]
        }
        lappend out [dict create uci $uci score $score wdl $wdl]
    }
    return $out
}

# Merge ChessDB queryall + querypv replies into up to $maxPv InfoPV tuples.
proc ::cloudengine::buildChessdbPVs {allJson pvJson maxPv} {
    set pvDict [::cloudengine::parseChessdbQueryPv $pvJson]
    set allMoves [::cloudengine::parseChessdbQueryAll $allJson]

    set pvDepth ""
    set pvLine ""
    set pvFirst ""
    set pvScore ""
    if {[dict size $pvDict] > 0} {
        set pvDepth [dict get $pvDict depth]
        set pvLine [dict get $pvDict pv]
        set pvFirst [lindex [split $pvLine] 0]
        set pvScore [dict get $pvDict score]
    }

    set out {}
    set mpv 0
    if {[llength $allMoves] > 0} {
        foreach m $allMoves {
            if {$mpv >= $maxPv} { break }
            set uci [dict get $m uci]
            set rawScore [dict get $m score]
            set wdl [dict get $m wdl]
            lassign [::cloudengine::normalizeChessdbScore $rawScore] score scoreType
            set line $uci
            set depth ""
            if {$pvFirst ne "" && $uci eq $pvFirst} {
                set line $pvLine
                set depth $pvDepth
            }
            incr mpv
            lappend out [list $mpv $depth {} {} {} {} {} {} $score $scoreType $wdl $line]
        }
    } elseif {$pvLine ne ""} {
        lassign [::cloudengine::normalizeChessdbScore $pvScore] score scoreType
        lappend out [list 1 $pvDepth {} {} {} {} {} {} $score $scoreType {} $pvLine]
    }
    return $out
}

# ########################################################################
# Asynchronous HTTP fetch transport (sc_cloudEval -> curl -> Tcl http+tls)
# ########################################################################

proc ::cloudengine::fetchAsync_ {url group callback} {
    variable transportCmd
    variable reqSeq
    variable reqCallback
    variable reqBuf
    variable timeoutSec
    variable userAgent

    if {$transportCmd ne ""} {
        return [{*}$transportCmd $url $callback]
    }

    # 1. Preferred: C++ worker thread (no process spawn on Tk thread).
    if {[llength [info commands sc_cloudEval]] > 0} {
        incr reqSeq
        set handle "th_$reqSeq"
        set reqCallback($handle) $callback
        if {![catch {sc_cloudEval $url [list ::cloudengine::onThreadDone_ $handle] $group}]} {
            return $handle
        }
        unset -nocomplain reqCallback($handle)
    }

    # 2. Async curl pipe.
    set curl [auto_execok curl]
    if {$curl eq "" && [info exists ::scidExeDir]} {
        foreach name {curl.exe curl} {
            set cand [file join $::scidExeDir $name]
            if {[file executable $cand]} { set curl [list $cand]; break }
        }
    }
    if {$curl ne ""} {
        if {![catch {
            set fd [open [list | {*}$curl -s -L --max-time $timeoutSec \
                -A $userAgent -H {Accept: application/json} \
                -w {|HTTP%{http_code}} $url] r]
        } err]} {
            fconfigure $fd -blocking 0 -buffering full -encoding utf-8
            set reqBuf($fd) ""
            set reqCallback($fd) $callback
            fileevent $fd readable [list ::cloudengine::onPipeData_ $fd]
            return "fd:$fd"
        }
    }

    # 3. Async Tcl http + tls fallback (with strict peer certificate validation).
    if {![catch {package require http}] && ![catch {package require tls}]} {
        catch {::http::register https 443 [list ::tls::socket -autoservername true -require 1]}
        if {![catch {
            set tok [::http::geturl $url -timeout [expr {$timeoutSec * 1000}] \
                -headers [list User-Agent $userAgent Accept application/json] \
                -command [list ::cloudengine::onHttpDone_ $callback]]
        }]} {
            return "http:$tok"
        }
    }

    after idle [list {*}$callback 0 "" "No HTTP client available (install curl or Tcl tls)"]
    return ""
}

proc ::cloudengine::onThreadDone_ {handle body} {
    variable reqCallback
    if {![info exists reqCallback($handle)]} { return }
    set cb $reqCallback($handle)
    unset reqCallback($handle)
    if {[string trim $body] eq ""} {
        catch {{*}$cb 0 "" "Empty cloud reply"}
    } else {
        catch {{*}$cb 1 $body ""}
    }
}

proc ::cloudengine::onPipeData_ {fd} {
    variable reqBuf
    variable reqCallback
    if {![info exists reqCallback($fd)]} {
        catch {::close $fd}
        return
    }
    if {[catch {append reqBuf($fd) [read $fd]}]} {
        set cb $reqCallback($fd)
        unset -nocomplain reqCallback($fd) reqBuf($fd)
        catch {::close $fd}
        catch {{*}$cb 0 "" "Read error"}
        return
    }
    if {![eof $fd]} { return }
    set data $reqBuf($fd)
    set cb $reqCallback($fd)
    unset -nocomplain reqCallback($fd) reqBuf($fd)
    catch {::close $fd}

    set code ""
    set marker [string last {|HTTP} $data]
    if {$marker >= 0} {
        set code [string trim [string range $data [expr {$marker + 5}] end]]
        set data [string range $data 0 [expr {$marker - 1}]]
    }
    if {$code eq "200" || $code eq "404"} {
        catch {{*}$cb 1 $data ""}
    } else {
        catch {{*}$cb 0 $data "HTTP $code"}
    }
}

proc ::cloudengine::onHttpDone_ {callback token} {
    set code 0
    set data ""
    catch {set code [::http::ncode $token]}
    catch {set data [::http::data $token]}
    catch {::http::cleanup $token}
    if {$code == 200 || $code == 404} {
        catch {{*}$callback 1 $data ""}
    } else {
        catch {{*}$callback 0 $data "HTTP $code"}
    }
}

proc ::cloudengine::cancelFetch_ {handle} {
    variable reqCallback
    variable reqBuf
    if {$handle eq ""} { return }
    if {[string match "th_*" $handle]} {
        unset -nocomplain reqCallback($handle)
    } elseif {[string match "fd:*" $handle]} {
        set fd [string range $handle 3 end]
        catch {fileevent $fd readable {}}
        unset -nocomplain reqCallback($fd) reqBuf($fd)
        # Terminate child curl before closing the pipe so close never blocks the UI.
        set pids {}
        catch {set pids [pid $fd]}
        foreach p $pids {
            if {[info exists ::windowsOS] && $::windowsOS} {
                catch {exec taskkill /F /T /PID $p}
            } else {
                catch {exec kill $p}
            }
        }
        catch {fconfigure $fd -blocking 0}
        catch {::close $fd}
    } elseif {[string match "http:*" $handle]} {
        set tok [string range $handle 5 end]
        catch {::http::reset $tok cancel}
    }
}
