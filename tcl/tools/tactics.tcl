### tactics.tcl: part of Scid.
### Copyright (C) 2007  Pascal Georges
### Copyright (C) 2015 Fulvio Benini
###
######################################################################
### Solve tactics (mate in n moves for example)
# use Site token in pgn notation to store progress
#

namespace eval tactics {

    set infoEngineLabel ""
    set solved "problem solved"
    set failed "problem failed"
    set prevScore 0
    set prevLine ""
    set nextEngineMove ""
    set matePending 0
    set cancelScoreReset 0
    set showSolution 0
    set labelSolution ". . . . . . "
    set prevFen ""
    # Don't try to find the exact best move but to win a won game (that is a mate in 5 is ok even if there was a pending mate in 2)
    set winWonGame 0

    # --- the trainer's own engine connection ---------------------------------
    # The trainer used to share the old Analysis engine mode: it started an
    # engine in slot 5 through the legacy uci layer and read that slot's multiPV
    # row out of the analysis array. It owns a ::engineNoWin connection instead,
    # so a puzzle never touches an engine window's engine and #437 §5/§6 can
    # retire that machinery.
    #
    # The id is a literal, like every other ::engineNoWin client (epdAnalysis,
    # ::finishgame::WhiteId, the review one-shots): ::engineNoWin::initEngine
    # takes a caller-chosen string, and there is no shared allocator to use.
    variable engineId tacticsTrainer
    variable preset ""
    # One live line is all the referee reads (the best line, index 0).
    variable multiPV 1
    # The search in flight: {on fen depth scoreType score pv time}, updated from
    # every InfoPV of this connection and snapshotted by stopAnalyze.
    variable search {}
    # The line the referee judges against, as it always was:
    # analyzeMode is 1 while a search runs, score is White's point of view in
    # pawns (a mate is ±327.xx, see whiteScore) and moves is the SAN line.
    variable analysisEngine
    set analysisEngine(analyzeMode) 0
    set analysisEngine(score) 0
    set analysisEngine(moves) ""
    # 1 when the timer beat the first info line, so nothing was measured: the
    # referee must not judge a position the engine never answered for.
    set analysisEngine(noLine) 0
    # 1 when the connection died before the trainer window existed: createWin
    # has to notice, or it builds a window that can never analyse anything.
    variable engineLost
    set engineLost 0

    proc getBaseTypeFromFile { fname } {
        set dbType "SCID5"
        set ext [string tolower [file extension "$fname"] ]
        if {$ext == ".si4" } {
            set dbType "SCID4"
        }
        return $dbType
    }
    ################################################################################
    # Tacticts training
    ################################################################################
    proc configBases {win} {
        $win.d.search configure -state disabled
        $win.fbutton.ok configure -state disabled -command {}
        $win.fbutton.reset configure -state disabled -command {}
        $win.fbutton.cancel configure -text [tr stop] -command {progressBarCancel}
        $win.fbutton.help configure -state disabled
        $win.s.bases delete [$win.s.bases children {}]

        set prevBase [sc_base current]
        set valid {}
        set fileList [lsort -dictionary [ glob -nocomplain -directory $::scidBasesDir *.{si4,si5} ] ]
        set progress 0.0
        set progressIncr 1.0
        catch { set progressIncr [expr {602.0 / [llength $fileList]}] }
        busyCursor .
        foreach fname $fileList {
            set name [file rootname [file nativename $fname]]
            set fname [file nativename $fname]
            set baseId [sc_base slot $name]
            if {$baseId == 0} {
                progressBarSet $win.dummy 100 10
                if { [catch { sc_base open [getBaseTypeFromFile $fname] $name } baseId] } {
                    if {$::errorCode == $::ERROR::UserCancel} { break }
                    ERROR::MessageBox
                    continue
                }
                set wasOpened 0
            } else  {
                set wasOpened 1
            }

            set filter [sc_filter new $baseId]
            progressBarSet $win.dummy 100 10
            set err [catch {
                sc_filter search $baseId $filter header -filter RESET -flag S -flag| T
                set nTactics [sc_filter count $baseId $filter]
                sc_filter search $baseId $filter header -filter AND -site "\"$::tactics::solved\""
                set solvedCount [sc_filter count $baseId $filter]

                set desc {}
                foreach {tagname tagvalue} [sc_base extra $baseId] {
                    if {$tagname eq "description"} {
                        set desc $tagvalue
                        break
                    }
                }
                set line [list [file tail $fname] $desc $solvedCount $nTactics]

                set pos "end"
                if {[getBaseType $baseId] == 15} {
                    if {![info exists nTactBases]} {
                        set nTactBases -1
                        set valid $fname
                    }
                    set pos [incr nTactBases]
                }
                $win.s.bases insert {} $pos -id $fname -values $line
                $win.s.bases see $fname
                if {$nTactics == 0} {
                    $win.s.bases item $fname -tag empty
                } else {
                    if {$valid == ""} { set valid $fname }
                }

                set progress [expr {$progress + $progressIncr +1}]
                $win.pbar coords bar 0 0 [expr {int($progress)}] 12
            }]
            sc_filter release $baseId $filter
            if {$wasOpened == 0} {
                sc_base close $baseId
            }

            if {$err} {
                if {$::errorCode == $::ERROR::UserCancel} { break }
                ERROR::MessageBox
                continue
            }
        }
        unbusyCursor .
        sc_base switch $prevBase
        $win.pbar coords bar 0 0 602 12
        $win.fbutton.help configure -state normal
        grid $win.fbutton.reset
        set eager [$win.s.bases selection]
        if {$eager != ""} {
            set valid $eager
            $win.s.bases selection set {}
        }
        bind $win.s.bases <<TreeviewSelect>> "::tactics::configValidBase $win"
        $win.s.bases selection set [list $valid]
        $win.s.bases see $valid
        $win.d.search configure -state normal
    }

    proc configValidDir {win} {
        bind $win.s.bases <<TreeviewSelect>> {}
        $win.fbutton.reset configure -state disabled -command {}
        $win.fbutton.ok configure -state disabled -command {}
        $win.d.search configure -text $::tr(Search)
        $win.pbar coords bar 0 0 0 0
        $win.fbutton.cancel configure -text [tr Cancel] -command "focus .; destroy $win"
        if {[file isdirectory $::scidBasesDir]} {
            $win.d.basedir configure -style {}
            $win.d.search configure -state normal \
                -command "::tactics::configBases $win"
            after idle "after 1 ::tactics::configBases $win"
        } else {
            $win.d.basedir configure -style Error.TEntry
            $win.d.search configure -state disabled -command {}
        }
    }

    proc configValidBase {win} {
        set fname [$win.s.bases selection]
        $win.fbutton.cancel configure -text [tr Cancel] -command "focus .; destroy $win"
        if {$fname != "" && [$win.s.bases item {*}$fname -tags] != "empty"} {
            $win.fbutton.ok configure -state normal \
                -command "set e \[$win.e.engines selection\]; destroy $win; ::tactics::createWin $fname \$e"
            $win.fbutton.reset configure -state normal \
                -command "::tactics::resetScores $fname; ::tactics::configValidDir $win"
        } else {
            $win.fbutton.ok configure -state disabled -command {}
            $win.fbutton.reset configure -state disabled -command {}
        }
    }

    proc config {} {
        # check if tactics window is already opened. If so, abort serial.
        set w .tacticsWin
        if {[winfo exists $w]} {
            destroy $w
        }

        set w ".configTactics"
        if {[winfo exists $w]} {
            focus $w
            return
        }
        win::createDialog $w
        wm title $w $::tr(ConfigureTactics)
        wm resizable $w 0 0

        #dummy progressbar
        canvas $w.dummy
        $w.dummy create rectangle 0 0 0 0

        #Engine selection
        grid [ttk::frame $w.sep1 -height 10] -sticky news
        ttk::label $w.engine -font font_Bold -text "[tr Engine]:"
        grid $w.engine -sticky we
        grid [ttk::frame $w.e] -sticky nwes
        ttk::treeview $w.e.engines -columns {0 1} -selectmode browse -show {} -height 4
        $w.e.engines column 0 -width 200
        $w.e.engines column 1 -width 400

        set i 0
        set uci 0
        foreach e $::engines(list) {
            set uciFlag [lindex $e 7]
            set isCloud [expr {[string is integer -strict $uciFlag] && $uciFlag == 3}]
            set isEnabled [expr {[string is true -strict $uciFlag] || ([string is integer -strict $uciFlag] && $uciFlag != 0)}]
            if {$isEnabled && !$isCloud} {
                $w.e.engines insert {} end -id $i -values [lrange $e 0 1]
                if {$uci == 0} { $w.e.engines selection set [list $i] }
                incr uci
            }
            incr i
        }
        if {$uci == 0} {
            destroy $w
            set msg "This feature require at least one UCI engine"
            tk_messageBox -type ok -icon error -title "$::tr(ConfigureTactics)" -message $msg
            return
        }
        autoscrollframe -bars both $w.e "" $w.e.engines

        grid [ttk::frame $w.t] -sticky news
        grid columnconfigure $w.t 2 -weight 1
        ttk::label $w.t.analabel -text "[tr SecondsPerMove]: "
        ttk::scale $w.t.analysisTime -orient horizontal -from 1 -to 60 -length 120 -variable ::tactics::analysisTime \
                -command { ::utils::validate::roundScale ::tactics::analysisTime 1 }
        ttk::label $w.t.value -textvar ::tactics::analysisTime
        grid $w.t.analabel  $w.t.value $w.t.analysisTime -sticky nwes


        #BaseDir selection
        grid [ttk::frame $w.sep2 -height 20] -sticky nwes
        grid [ttk::frame $w.d] -sticky news
        ttk::label $w.d.lbl -font font_Bold -text "[tr ChooseTrainingBase]:"
        grid $w.d.lbl -sticky w -columnspan 3
        grid columnconfigure $w.d 1 -weight 1
        ttk::button $w.d.selectDir -text "..." -command "getTacticsBasesDir $w.d.basedir; ::tactics::configValidDir $w"
        ttk::entry $w.d.basedir -textvariable scidBasesDir  -width 30
        ttk::button $w.d.search -text [tr Search]
        grid $w.d.basedir $w.d.selectDir $w.d.search -sticky w -padx "5 0"


        #Base selection
        grid [ttk::frame $w.s] -sticky news
        ttk::treeview $w.s.bases -columns {0 1 2 3} -show headings -selectmode browse -height 8
        $w.s.bases tag configure empty -foreground #a5a2ac
        $w.s.bases heading 0 -text [tr DatabaseName]
        $w.s.bases heading 1 -text [tr Description]
        $w.s.bases heading 2 -text Solved
        $w.s.bases heading 3 -text [tr Total]
        $w.s.bases column 0 -width 140
        $w.s.bases column 1 -width 300
        $w.s.bases column 2 -width 80 -anchor c
        $w.s.bases column 3 -width 80 -anchor c
        autoscrollframe -bars both $w.s "" $w.s.bases

        canvas $w.pbar -width 600 -height 10 -bg white -relief solid -border 1
        $w.pbar create rectangle 0 0 0 0 -fill blue -outline blue -tags bar
        grid $w.pbar -pady "0 5"


        #Buttons
        grid [ttk::frame $w.fbutton] -sticky news
        grid columnconfigure $w.fbutton 1 -weight 1
        ttk::button $w.fbutton.ok -text [tr Continue]
        ttk::button $w.fbutton.cancel
        ttk::button $w.fbutton.reset -text [tr ResetScores]
        ttk::button $w.fbutton.help -text [tr Help] \
            -command "destroy $w; helpWindow TacticsTrainer"
        grid $w.fbutton.ok -row 0 -column 2 -padx 10
        grid $w.fbutton.cancel -row 0 -column 3
        grid $w.fbutton.reset -row 0 -column 1 -sticky w -padx 10
        grid $w.fbutton.help -row 0 -column 0 -sticky w

        # Set up geometry for middle of screen:
        set x [expr ([winfo screenwidth $w] - 600) / 2]
        set y [expr ([winfo screenheight $w] - 600) / 2]
        wm geometry $w +$x+$y
        grab $w
        configValidDir $w
        focus $w
    }
    ################################################################################
    #
    ################################################################################
    proc createWin { base engineIdx} {
        progressWindow "scidCommunity" [tr StartEngine]
        # The dialog lists presets by their index in ::engines(list); the
        # connection is opened by the preset's name.
        set err [catch {
            ::tactics::openEngine [lindex [lindex $::engines(list) $engineIdx] 0]
        } msg]
        closeProgressWindow
        if {$err} {
            tk_messageBox -title "scidCommunity" -icon error -type ok \
                -message [format [::tr TacticsEngineStartFail] [string trim $msg]]
            return
        }

        set err [::tactics::loadBase $base]
        if {$err != 0} { return }
        # The engine can die while the base loads: engineGone has shown the
        # warning and could not destroy a window that did not exist yet.
        if {$::tactics::engineLost} { return }


        set w .tacticsWin
        if {[winfo exists $w]} { focus $w ; return }

        createToplevel $w .pgnWin
        setTitle $w $::tr(Tactics)
        # because sometimes the 2 buttons at the bottom are hidden
        wm minsize $w 170 170
        ttk::frame $w.f1 -relief groove ;# -borderwidth 1
        ttk::label $w.f1.labelInfo -textvariable ::tactics::infoEngineLabel -background linen
        ttk::checkbutton $w.f1.cbWinWonGame -text $::tr(WinWonGame) -variable ::tactics::winWonGame
        pack $w.f1.labelInfo $w.f1.cbWinWonGame -expand yes -fill both -side top

        ttk::frame $w.fclock
        ::gameclock::new $w.fclock 1 80 0
        ::gameclock::reset 1
        ::gameclock::start 1

        ttk::frame $w.f2 -relief groove
        ttk::checkbutton $w.f2.cbSolution -text $::tr(ShowSolution) -variable ::tactics::showSolution -command ::tactics::toggleSolution
        ttk::label $w.f2.lSolution -textvariable ::tactics::labelSolution -wraplength 120
        pack $w.f2.cbSolution $w.f2.lSolution -expand yes -fill both -side top

        ttk::frame $w.fbuttons -relief groove -borderwidth 1
        pack $w.f1 $w.fclock $w.f2 $w.fbuttons -expand yes -fill both

        setInfoEngine $::tr(LoadingBase)

        ttk::button $w.fbuttons.next -text $::tr(Next) -command {
            ::tactics::stopAnalyze
            ::tactics::loadNextGame }
        ttk::button $w.fbuttons.close -textvar ::tr(Abort) -command "destroy $w"
        pack $w.fbuttons.next $w.fbuttons.close -expand yes -fill both -padx 20 -pady 2
        bind $w <Destroy> "if {\[string equal $w %W\]} {::tactics::endTraining}"
        bind $w <F1> { helpWindow TacticsTrainer }
        createToplevelFinalize $w

        setInfoEngine "---"
        ::setPlayMode "::tactics::callback"
        ::tactics::loadNextGame
    }
    proc callback {cmd args} {
        switch $cmd {
            premove { # TODO: currently we just return true if it is the engine turn.
                return [expr { ! [::tactics::isPlayerTurn] }]
            }
            stop { destroy .tacticsWin }
        }
        return 0
    }

    proc endTraining {} {
        after cancel ::tactics::mainLoop
        after cancel ::tactics::loadNextGame
        ::tactics::stopAnalyze

        #TODO:
        #sc_filter release $::tactics::baseId $::tactics::filter
        sc_filter reset $::tactics::baseId dbfilter full
        ::tactics::closeEngine

        ::setPlayMode ""
        ::board::flipAuto .main.board
        updateStatusBar
        updateTitle
    }
    ################################################################################
    # The trainer's engine connection
    ################################################################################
    # Open the puzzle engine on the trainer's own connection. Raises when the
    # preset cannot be started, so the caller can say which engine failed.
    proc openEngine { name } {
        variable engineId
        variable preset
        variable multiPV
        variable search
        variable analysisEngine
        variable engineLost

        # ::engineNoWin::initEngine answers 1 without connecting when a live
        # connection already holds this id (it tests engConfig_$id). A session
        # that ended badly must not lend its engine, and its callback, to the
        # next one, so close the id first.
        catch { ::engineNoWin::closeEngine $engineId }

        set engineLost 0
        set search {}
        set analysisEngine(analyzeMode) 0
        set analysisEngine(score) 0
        set analysisEngine(moves) ""
        set analysisEngine(noLine) 0

        ::engineNoWin::initEngine $engineId $name [list ::tactics::message]
        set preset $name

        # One live line, asked for on this connection: ::enginecfg::setOption
        # writes the preset and restarts the user's own search, and the engine
        # window that published multiPV rows is going away.
        catch { ::engine::send $engineId SetOptions [list [list MultiPV $multiPV]] }
        return
    }
    # The engine is closed, not stopped: a new session opens a new connection.
    proc closeEngine {} {
        variable engineId
        variable preset
        variable search
        variable analysisEngine
        variable engineLost
        if {$engineId eq ""} { return }
        catch { ::engineNoWin::closeEngine $engineId }
        set preset ""
        set engineLost 0
        set search {}
        set analysisEngine(analyzeMode) 0
        return
    }
    # Messages from ::engineNoWin on the trainer's connection.
    proc message { msg } {
        lassign $msg type data
        switch -- $type {
            InfoPV {
                ::tactics::onInfo $data
            }
            InfoDisconnected {
                # The process died under the puzzle: nothing can be judged any
                # more, and the window would only wait for a line that is not
                # coming.
                ::tactics::engineGone
            }
        }
        return
    }
    # Keep the best line of this connection, as the Analysis window's multiPV
    # row used to.
    # ::enginecomm drops info lines that arrive after a stop request, so the
    # line has to be kept while it streams, not asked for afterwards.
    proc onInfo { msgData } {
        variable multiPV
        variable search
        if {![dict exists $search fen]} { return }
        if {![dict get $search on]} { return }
        lassign $msgData multipv depth seldepth nodes nps hashfull tbhits time \
            score scoreType scoreWdl
        # One live line: the first slot of the engine's MultiPV output.
        if {$multipv ne "" && $multipv ne $multiPV} { return }
        if {$score eq "" || $scoreType ni {cp mate}} { return }
        set pv [join [lrange $msgData 11 end] " "]
        if {$pv eq ""} { return }
        dict set search depth $depth
        dict set search scoreType $scoreType
        dict set search score [::tactics::whiteScore $score $scoreType [dict get $search fen]]
        dict set search pv $pv
        dict set search time $time
        return
    }
    # A UCI score in pawns from White's point of view, the form the referee has
    # always compared (it is what the legacy pipe-mode analysis reader wrote
    # into the multiPV row): a cp score is the engine's own, a mate is the
    # ±327.xx sentinel its distance produces.
    proc whiteScore { score scoreType fen } {
        set mate 0
        if {$scoreType eq "mate"} {
            set mate [expr {int($score)}]
            set cp [expr {$mate < 0 ? -32767 - 2 * $mate : 32767 - 2 * $mate}]
        } else {
            set cp [expr {double($score)}]
        }
        if {[lindex [split $fen] 1] eq "b"} {
            set cp [expr {0.0 - $cp}]
            if {$mate} {
                set mate [expr {0 - $mate}]
                if {$cp < 0} { set cp [expr {$cp - 1.0}] }
            }
        } elseif {$mate && $cp > 0} {
            set cp [expr {$cp + 1.0}]
        }
        return [expr {double($cp) / 100.0}]
    }
    # The line of the search in flight, as SAN, through the tree's formatter
    # (tcl/tools/uci_format.tcl).
    proc lineSAN {} {
        variable search
        if {![dict size $search]} { return "" }
        set pv [dict get $search pv]
        if {$pv eq ""} { return "" }
        return [::ucifmt::formatPv $pv [dict get $search fen]]
    }
    # The connection died: stop the referee, tell the user, close the session.
    proc engineGone {} {
        variable analysisEngine
        variable engineLost
        variable preset
        # The disconnect can arrive before createWin has built the window, where
        # the destroy below is a no-op: this flag is what stops the window being
        # built against a connection that is already gone.
        set engineLost 1
        after cancel ::tactics::stopAnalyze
        after cancel ::tactics::mainLoop
        set analysisEngine(analyzeMode) 0
        set msg [format [::tr TacticsEngineGone] $preset]
        catch { tk_messageBox -title "scidCommunity" -icon warning -type ok -message $msg }
        catch { destroy .tacticsWin }
        return
    }
    ################################################################################
    #
    ################################################################################
    proc toggleSolution {} {
        global ::tactics::showSolution ::tactics::labelSolution ::tactics::analysisEngine
        if {$showSolution} {
            set labelSolution "$analysisEngine(score) : [::trans $analysisEngine(moves)]"
        } else  {
            set labelSolution ". . . . . . "
        }
    }
    ################################################################################
    #
    ################################################################################
    proc resetScores {fname} {
        global ::tactics::cancelScoreReset

        set prevBase [sc_base current]
        set baseId [sc_base slot $fname]
        if {$baseId == 0} {
            if { [catch { sc_base open [getBaseTypeFromFile $fname] $fname } baseId] } {
                ERROR::MessageBox
                continue
            }
            set wasOpened 0
        } else  {
            sc_base switch $baseId
            set curr_game [sc_game number]
            sc_game push
            set wasOpened 1
        }
        set filter [sc_filter new $baseId]
        sc_filter search $baseId $filter header -filter RESET -site "\"$::tactics::solved\""

        #reset site tag for each game
        set numGames [sc_filter count $baseId $filter]
        set cancelScoreReset 0
        progressWindow "scidCommunity" $::tr(ResettingScore) $::tr(Cancel) "set ::tactics::cancelScoreReset 1"
        for {set g 0} {$g < $numGames && $cancelScoreReset == 0} {incr g 100} {
            updateProgressWindow $g $numGames

            foreach {idx line deleted} [sc_base gameslist $baseId $g 100 $filter N+] {
                foreach {n ply} [split $idx "_"] {
                    sc_game load $n
                    sc_game tags set -site ""
                    sc_game save [sc_game number]
                }
            }
        }
        closeProgressWindow
        sc_filter release $baseId $filter
        if { ! $wasOpened } {
            sc_base close $baseId
        } else {
            if {$curr_game == 0} {
                sc_game new
            } else {
                sc_game load $curr_game
            }
            sc_game pop
            ::notify::DatabaseModified $baseId
            ::notify::GameChanged
        }
        sc_base switch $prevBase
    }
    ################################################################################
    #
    ################################################################################
    proc loadNextGame {} {
        ::tactics::resetValues
        setInfoEngine $::tr(LoadingGame)

        set nextTactic 0
        while {![sc_pos isAt end]} {
            sc_move forward
            set cmt [sc_pos getComment]
            sc_var exit;
            if {[regexp {^\*\*\*\*D?[0-9]} $cmt]} {
                set nextTactic 1
                break
            }
        }
        if {$nextTactic == 0} {
            set g [sc_filter next]
            if {$g == 0} {
                tk_messageBox -title "scidCommunity" -icon info -type ok -message $::tr(AllExercisesDone)
                return
            }
            sc_game load $g
            if {[sc_pos fen] == "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"} {
                after idle ::tactics::loadNextGame
                return
            }
        }
        ::notify::GameChanged
        ::board::flipAuto .main.board [expr {[sc_pos side] == "black"}]
        focus .main

        ::gameclock::reset 1
        ::gameclock::start 1

        set ::tactics::prevFen [sc_pos fen]
        ::tactics::startAnalyze
        ::tactics::mainLoop
    }
    ################################################################################
    #
    ################################################################################
    proc isPlayerTurn {} {
        if { [sc_pos side] == "white" &&  ![main_isFlipped] || [sc_pos side] == "black" &&  [main_isFlipped] } {
            return 1
        }
        return 0
    }
    ################################################################################
    #
    ################################################################################
    proc exSolved {} {
        ::tactics::stopAnalyze
        ::gameclock::stop 1
        tk_messageBox -title "scidCommunity" -icon info -type ok -message $::tr(MateFound)
        sc_game tags set -site $::tactics::solved
        sc_game save [sc_game number]
        ::tactics::loadNextGame
    }
    ################################################################################
    # Handle the case where position was changed not during normal play but certainly with
    # move back / forward / rewind commands
    ################################################################################
    proc abnormalContinuation {} {
        ::tactics::stopAnalyze
        ::tactics::resetValues
        ::notify::GameChanged
        ::notify::DatabaseChanged
        if { [sc_pos side] == "white" && [main_isFlipped] || [sc_pos side] == "black" &&  ![main_isFlipped] } {
            ::board::flip .main.board
        }
        set ::tactics::prevFen [sc_pos fen]
        ::tactics::startAnalyze
        ::tactics::mainLoop
    }
    ################################################################################
    # noAssessment:
    #   The timer expired before any info line, so nothing was measured and there
    #   is no verdict to give: judging needs the position as it stood before the
    #   move, and that measurement is gone. So the session says so and stops
    #   rather than judging a line that never arrived.
    ################################################################################
    proc noAssessment {} {
        setInfoEngine $::tr(AnalyzeDone) PaleGreen3
        catch { tk_messageBox -title "scidCommunity" -icon info -type ok \
            -message $::tr(TacticsNoAssessment) }
    }

    ################################################################################
    # waits for the user to play and check the move played
    ################################################################################
    proc mainLoop {} {
        global ::tactics::prevScore ::tactics::prevLine ::tactics::analysisEngine ::tactics::nextEngineMove

        after cancel ::tactics::mainLoop

        if {[sc_pos fen] != $::tactics::prevFen && [sc_pos isAt start]} {
            ::tactics::abnormalContinuation
            return
        }

        # is this player's turn (which always plays from bottom of the board) ?
        if { [::tactics::isPlayerTurn] } {
            after 1000  ::tactics::mainLoop
            return
        }

        set ::tactics::prevFen [sc_pos fen]

        # check if player's move is a direct mate : no need to wait for engine analysis in this case
        set move_done [sc_game info previousMove]
        if { [string index $move_done end] == "#"} { ::tactics::exSolved; return }

        # The engine is still analyzing: wait for the trainer's own timer flag.
        # This is a vwait on the module's state, not on an engine reply --
        # stopAnalyze is what clears it, from the timer it armed in startAnalyze,
        # so the wait ends even if the engine never answers.
        if {$analysisEngine(analyzeMode)} { vwait ::tactics::analysisEngine(analyzeMode) }

        if {![winfo exists .tacticsWin]} { return }
        # The engine answered nothing before the timer: do not judge a line that
        # never arrived (analysisEngine(score) would be stale or empty, and the
        # referee's arithmetic raises on an empty score), and do not reschedule -
        # noLine is only cleared by startAnalyze, further down this loop, so a
        # retry would re-enter this branch forever. The trainer waits for the
        # user, as it does after abnormalContinuation.
        if {$analysisEngine(noLine)} {
            ::tactics::noAssessment
            return
        }

        if {[sc_pos fen] != $::tactics::prevFen  && [sc_pos isAt start]} {
            ::tactics::abnormalContinuation
            return
        }

        # the player moved and analysis is over : check if his move was as good as expected
        set prevScore $analysisEngine(score)
        set prevLine $analysisEngine(moves)
        ::tactics::startAnalyze

        # now wait for the end of analyzis
        if {$analysisEngine(analyzeMode)} { vwait ::tactics::analysisEngine(analyzeMode) }
        # engineGone clears analyzeMode and destroys the window, so this wait can
        # resume into a closed session: the first wait's guard, which this one
        # never had.
        if {![winfo exists .tacticsWin]} { return }
        # Same as the first wait: nothing was measured, so judge nothing. A
        # retry cannot be re-armed from here either - the loop would re-enter at
        # the top and set prevScore from the analysis it is about to start.
        if {$analysisEngine(noLine)} {
            ::tactics::noAssessment
            return
        }
        if {[sc_pos fen] != $::tactics::prevFen  && [sc_pos isAt start]} {
            ::tactics::abnormalContinuation
            return
        }

        # compare results
        set res [::tactics::foundBestLine]
        if {  $res != ""} {
            tk_messageBox -title "scidCommunity" -icon info -type ok -message "$::tr(BestSolutionNotFound)\n$res"
            # take back last move so restore engine status
            set analysisEngine(score) $prevScore
            set analysisEngine(moves) $prevLine
            sc_game tags set -site $::tactics::failed
            sc_move back
            updateBoard -pgn
            set ::tactics::prevFen [sc_pos fen]
        } else  {
            catch { sc_move addSan $nextEngineMove }
            set ::tactics::prevFen [sc_pos fen]
            updateBoard -pgn
            if { $::tactics::matePending } {
                # continue until end of game
            } else  {
                setInfoEngine $::tr(GoodMove)
                sc_game tags set -site $::tactics::solved
                sc_game save [sc_game number]
            }
        }

        after 1000 ::tactics::mainLoop
    }
    ################################################################################
    # Returns "" if the user played the best line, otherwise an explanation about the missed move :
    # - guessed the same next move as engine
    # - mate found in the minimal number of moves
    # - combination's score is close enough (within 0.5 point)
    ################################################################################
    proc foundBestLine {} {
        global ::tactics::analysisEngine ::tactics::prevScore ::tactics::prevLine ::tactics::nextEngineMove ::tactics::matePending
        set score $analysisEngine(score)
        set line $analysisEngine(moves)

        set s [ regsub -all "\[\.\]{3} " $line "" ]
        set s [ regsub -all "\[0-9\]+\[\.\] " $s "" ]
        set nextEngineMove [ lindex [ split $s ] 0 ]
        set ply [ llength [split $s] ]

        # check if the player played the same move predicted by engine
        set s [ regsub -all "\[\.\]{3} " $prevLine "" ]
        set s [ regsub -all "\[0-9\]+\[\.\] " $s "" ]
        set prevBestMove [ lindex [ split $s ] 1 ]
        if { [sc_game info previousMoveNT] == $prevBestMove} {
            return ""
        }

        # Case of mate
        if { [string index $prevLine end] == "#"} {
            set matePending 1
            #  Engine may find a mate then put a score != 300 but rather 10
            if {[string index $line end] != "#"} {
                # Engine line does not end with a # but the score is a mate (we can't count plies here)
                if {[sc_pos side] == "white" && $score < -300 || [sc_pos side] == "black" && $score > 300} {
                    return ""
                }
                if {! $::tactics::winWonGame } {
                    return $::tr(MateNotFound)
                } else  {
                    # win won game but still have to find a mate
                    if {[sc_pos side] == "white" && $score < -300 || [sc_pos side] == "black" && $score > 300} {
                        return ""
                    } else  {
                        return $::tr(MateNotFound)
                    }
                }
            }
            # Engine found a mate, search in how many plies
            set s [ regsub -all "\[\.\]{3} " $prevLine "" ]
            set s [ regsub -all "\[0-9\]+\[\.\] " $s "" ]
            set prevPly [ llength [ split $s ] ]
            if { $ply > [ expr $prevPly - 1 ] && ! $::tactics::winWonGame } {
                return $::tr(ShorterMateExists)
            } else  {
                return ""
            }
        } else  {
            # no mate case
            set matePending 0
            set threshold 0.5
            if {$::tactics::winWonGame} {
                # Only alert when the advantage clearly changes side
                if {[sc_pos side] == "white" && $prevScore < 0 && $score >= $threshold  || \
                            [sc_pos side] == "black" &&  $prevScore >= 0 && $score < [expr 0 - $threshold]  } {
                    return "$::tr(ScorePlayed) $score\n$::tr(Expected) $prevScore"
                } else  {
                    return ""
                }
            }
            if {[ expr abs($prevScore) ] > 3.0 } { set threshold 1.0 }
            if {[ expr abs($prevScore) ] > 5.0 } { set threshold 1.5 }
            # the player moved : score is from opponent side
            if {[sc_pos side] == "white" && $score < [ expr $prevScore + $threshold ] || \
                        [sc_pos side] == "black" && $score > [ expr $prevScore - $threshold ] } {
                return ""
            } else  {
                return "$::tr(ScorePlayed) $score\n$::tr(Expected) $prevScore"
            }
        }
    }
    ################################################################################
    # Loads a base bundled with Scid (in ./bases directory)
    ################################################################################
    proc loadBase { name } {
        global ::tactics::baseId ::tactics::filter
        lassign [::file::OpenOrSwitch $name] err
        if {$err} { return $err }

        set baseId $::curr_db
        #TODO:
        #set filter [sc_filter new $baseId]
        set filter dbfilter
        sc_filter search $baseId $filter header -filter RESET -flag S -flag| T -site! "\"$::tactics::solved\""
        ::notify::filter $baseId $filter
        return 0
    }
    ################################################################################
    ## resetValues
    #   Resets global data.
    ################################################################################
    proc resetValues {} {
        set ::tactics::prevScore 0
        set ::tactics::prevLine ""
        set ::tactics::nextEngineMove ""
        set ::tactics::matePending 0
        set ::tactics::showSolution 0
        set ::tactics::labelSolution ""
        set ::tactics::prevFen ""
    }
    ################################################################################
    #
    ################################################################################
    proc setInfoEngine { s { color linen } } {
        set ::tactics::infoEngineLabel $s
        .tacticsWin.f1.labelInfo configure -background $color
    }
    # ======================================================================
    # startAnalyze:
    #   Ask the trainer's engine for the line of the position on the board.
    # ======================================================================
    proc startAnalyze { } {
        variable analysisEngine
        variable analysisTime
        variable engineId
        variable search
        setInfoEngine "$::tr(Thinking) ..." PaleVioletRed

        after cancel ::tactics::stopAnalyze
        set fen [sc_pos fen]
        set search [dict create on 1 fen $fen depth "" scoreType "" score "" pv "" time ""]
        set analysisEngine(analyzeMode) 1
        set analysisEngine(noLine) 0
        # The position and the limit travel in one Go message: ::enginecomm
        # stops a search that is still running and sends this one after the
        # engine's bestmove, so a stale "position" cannot be paired with this
        # "go" (the old mode needed an explicit "exit" for that).
        catch { ::engine::send $engineId Go [list "position fen $fen" {infinite}] }
        after [expr 1000 * $analysisTime] ::tactics::stopAnalyze
    }
    # ======================================================================
    # stopAnalyze:
    #   Stop the search and keep the line it reached.
    # ======================================================================
    proc stopAnalyze { } {
        variable analysisEngine
        variable engineId
        variable search
        # Check that the engine has already had analyze mode started:
        if {!$analysisEngine(analyzeMode)} { return }
        after cancel ::tactics::stopAnalyze

        # Snapshot before the stop: ::enginecomm drops the info lines that
        # arrive after a stop request, so what the user judges is the line the
        # engine had reached when the timer ran out.
        if {[dict size $search]} {
            # A search is only a measurement once a line arrived: the timer can
            # expire before the first info line, and publishing the dict's empty
            # initial score would hand the referee a value it cannot compare.
            if {[dict get $search score] eq ""} {
                set analysisEngine(noLine) 1
                set analysisEngine(moves) ""
            } else {
                set analysisEngine(noLine) 0
                set analysisEngine(score) [dict get $search score]
                set analysisEngine(moves) [::tactics::lineSAN]
            }
        } else {
            set analysisEngine(noLine) 1
            set analysisEngine(score) 0
            set analysisEngine(moves) ""
        }
        set analysisEngine(analyzeMode) 0
        dict set search on 0

        catch { ::engine::send $engineId StopGo }
        if {[winfo exists .tacticsWin]} {
            setInfoEngine $::tr(AnalyzeDone) PaleGreen3
        }
    }

}

###
### End of file: tactics.tcl
###
