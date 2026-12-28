### opening_builder_ui.tcl: Opening Builder - the dialog (Tools menu).
### Copyright (C) 2026 Tommaso Bergamasco
### SPDX-License-Identifier: GPL-2.0-or-later
###
### Colour, level and style on top; the database, the book (and the cloud
### evaluation) beside them; every parameter of the core in a closed
### Advanced box, each with a line of explanation and a tooltip. Build closes
### the dialog, runs ::obuilder::tree::run on the board position and adds the
### lines to the open game there, as one change for Undo.

namespace eval ::obuilder::ui {
    variable W .obuilderWin
    # The dialog's fields; the Advanced ones are the core's parameter names.
    variable opt
    array set opt {
        color w level tournament style main oppElo 2200 criticals 1 replyStats 1
        base "" custom 0 cloudEval 1
    }
    # The files behind the book combobox's entries, in its order.
    variable bookFiles {}
    # Advanced fields in the order they are shown, with the kind of entry.
    variable ADVANCED {
        pCutoff real minGames int minGamesMine int maxPly int maxLines int
        maxReplies int myAlternatives int altFactor real theoryElo int
        trendYears int modelGames bool
        extendMain bool extendFloor real
    }
    variable frac 0.0
    # Set while a preset writes the fields, so the traces do not take that
    # for a change by hand.
    variable loading 0
}

proc ::obuilder::ui::open {} {
    variable W
    variable opt
    if {[winfo exists $W]} {
        raise $W
        focus $W
        return
    }
    if {$opt(base) eq "" || $opt(base) ni [sc_base list]} { set opt(base) [defaultBase] }
    if {![info exists opt(book)]} { set opt(book) [lindex [books] 0] }
    # The dialog closes at every build: fields changed by hand are kept.
    if {!$opt(custom)} { loadPreset $opt(level) }
    build
}

# The database of an open Tree window, else the current one.
proc ::obuilder::ui::defaultBase {} {
    set cur [sc_base current]
    if {[winfo exists .treeWin$cur]} { return $cur }
    foreach b [sc_base list] {
        if {[winfo exists .treeWin$b]} { return $b }
    }
    return $cur
}

proc ::obuilder::ui::baseLabel {b} {
    set name [file tail [sc_base filename $b]]
    if {$b == $::clipbase_db} { set name [tr Clipbase] }
    return "$b: $name"
}

proc ::obuilder::ui::loadPreset {level} {
    variable opt
    variable ADVANCED
    variable loading
    set p [::obuilder::params $level]
    set loading 1
    foreach {k kind} $ADVANCED { set opt($k) [dict get $p $k] }
    set loading 0
    set opt(custom) 0
}

proc ::obuilder::ui::fieldChanged {args} {
    variable loading
    variable opt
    if {!$loading} { set opt(custom) 1 }
}

# The colour of the explanations: the theme's text drawn towards its
# background, so that they are secondary and readable on light and dark.
proc ::obuilder::ui::quiet {} {
    set fg [ttk::style lookup . -foreground]
    if {[catch {
        set out #
        foreach f [winfo rgb . $fg] b [winfo rgb . [ttk::style lookup TFrame -background]] {
            append out [format %02x [expr {(7 * $f + 3 * $b) / 10 / 256}]]
        }
    }]} { return $fg }
    return $out
}

proc ::obuilder::ui::build {} {
    variable W
    variable opt
    variable ADVANCED
    win::createDialog $W
    wm title $W [tr ObuilderTitle]
    wm protocol $W WM_DELETE_WINDOW [list destroy $W]
    # The fields scroll when the screen is shorter than the dialog (Advanced
    # open is ~1000 px); the buttons below stay in view.
    set b [ttk::frame $W.bottom -padding {10 0 10 10}]
    pack $b -side bottom -fill x
    set quiet [quiet]
    set f [scrollPanel $W.sc $W.scsb vertical]
    $f configure -padding 10
    pack $W.sc -side top -fill both -expand 1

    ttk::label $f.intro -text [tr ObuilderIntro] -wraplength 640 -justify left
    grid $f.intro -row 0 -column 0 -columnspan 3 -sticky w -pady {0 8}

    # Left: whose repertoire, how deep.
    set l [ttk::labelframe $f.side -text [tr ObuilderRepertoire] -padding 8]
    ttk::radiobutton $l.w -text [tr White] -variable ::obuilder::ui::opt(color) -value w
    ttk::radiobutton $l.b -text [tr Black] -variable ::obuilder::ui::opt(color) -value b
    ttk::label $l.levl -text [tr ObuilderLevel]
    set names {}
    foreach lv [::obuilder::levels] { lappend names [tr ObuilderLevel_$lv] }
    ttk::combobox $l.level -state readonly -width 18 -values $names
    $l.level current [lsearch -exact [::obuilder::levels] $opt(level)]
    bind $l.level <<ComboboxSelected>> [list ::obuilder::ui::levelPicked $l.level]
    ttk::label $l.custom -textvariable ::obuilder::ui::customText \
        -foreground $quiet -wraplength 230 -justify left
    ::utils::tooltip::Set $l.level [tr ObuilderLevelTip]
    ttk::label $l.elol -text [tr ObuilderOppElo]
    ttk::entry $l.elo -width 6 -textvariable ::obuilder::ui::opt(oppElo) \
        -validate key -validatecommand [list ::obuilder::ui::validNumber %P int]
    ttk::label $l.eloh -text [tr ObuilderOppEloHelp] -foreground $quiet -wraplength 230 -justify left
    foreach w [list $l.elol $l.elo $l.eloh] { ::utils::tooltip::Set $w [tr ObuilderOppEloTip] }
    grid $l.w $l.b -sticky w
    grid $l.levl -columnspan 2 -sticky w -pady {8 0}
    grid $l.level -columnspan 2 -sticky we
    grid $l.custom -columnspan 2 -sticky w
    grid $l.elol -columnspan 2 -sticky w -pady {8 0}
    grid $l.elo -columnspan 2 -sticky w
    grid $l.eloh -columnspan 2 -sticky w
    grid $l -row 1 -column 0 -sticky news -padx {0 8}

    # Centre: the style cards, two rows facing each other.
    set s [ttk::labelframe $f.styles -text [tr ObuilderStyle] -padding 8]
    set i 0
    foreach st [::obuilder::styleList] {
        set c [ttk::frame $s.c$st -padding 4 -relief groove -borderwidth 1]
        ttk::radiobutton $c.r -text [tr ObuilderStyle_$st] \
            -variable ::obuilder::ui::opt(style) -value $st
        ttk::label $c.d -text [tr ObuilderStyleDesc_$st] -wraplength 170 \
            -justify left -foreground $quiet
        grid $c.r -sticky w
        grid $c.d -sticky w -padx {18 0}
        foreach w [list $c $c.r $c.d] {
            ::utils::tooltip::Set $w [tr ObuilderStyleTip_$st]
            bind $w <Button-1> [list set ::obuilder::ui::opt(style) $st]
        }
        grid $c -row [expr {$i / 3}] -column [expr {$i % 3}] -sticky news -padx 2 -pady 2
        incr i
    }
    grid $s -row 1 -column 1 -sticky news

    # Right: where the facts come from.
    set r [ttk::labelframe $f.src -text [tr ObuilderSources] -padding 8]
    ttk::label $r.dbl -text [tr ObuilderDatabase]
    ttk::combobox $r.db -state readonly -width 22
    fillBases $r.db
    bind $r.db <<ComboboxSelected>> [list ::obuilder::ui::basePicked $r.db]
    ::utils::tooltip::Set $r.db [tr ObuilderDatabaseTip]
    ttk::label $r.dbh -text [tr ObuilderDatabaseHelp] -wraplength 230 -justify left -foreground $quiet
    grid $r.dbl -sticky w
    grid $r.db -sticky we
    grid $r.dbh -sticky w
    grid $r -row 1 -column 2 -sticky news -padx {8 0}
    sourceWidgets $r $quiet

    # What goes in the file besides the lines, each with its explanation.
    set row 2
    foreach {k name} {criticals Criticals replyStats ReplyStats} {
        ttk::checkbutton $f.$k -text [tr Obuilder$name] -variable ::obuilder::ui::opt($k)
        ttk::label $f.h$k -text [tr Obuilder${name}Help] -foreground $quiet
        foreach w [list $f.$k $f.h$k] { ::utils::tooltip::Set $w [tr Obuilder${name}Tip] }
        grid $f.$k -row $row -column 0 -columnspan 3 -sticky w -pady {8 0}
        grid $f.h$k -row [incr row] -column 0 -columnspan 3 -sticky w -padx {20 0}
        incr row
    }

    # Advanced, closed: one row per parameter with its explanation below.
    set a [ttk::frame $f.adv]
    ttk::checkbutton $a.toggle -style Toolbutton -text "\u25b8 [tr ObuilderAdvanced]" \
        -command [list ::obuilder::ui::toggleAdvanced $a]
    grid $a.toggle -sticky w
    set g [ttk::frame $a.g -padding {12 4 0 0}]
    set i 0
    foreach {k kind} $ADVANCED {
        set row [expr {($i / 2) * 2}]
        set col [expr {($i % 2) * 2}]
        if {$kind eq "bool"} {
            ttk::checkbutton $g.$k -text [tr ObuilderOpt_$k] -variable ::obuilder::ui::opt($k)
            grid $g.$k -row $row -column $col -columnspan 2 -sticky w -padx {0 16}
        } else {
            ttk::label $g.l$k -text [tr ObuilderOpt_$k]
            ttk::entry $g.$k -width 8 -textvariable ::obuilder::ui::opt($k) \
                -validate key -validatecommand [list ::obuilder::ui::validNumber %P $kind]
            grid $g.l$k -row $row -column $col -sticky w
            grid $g.$k -row $row -column [expr {$col + 1}] -sticky w -padx {4 16}
        }
        ttk::label $g.h$k -text [tr ObuilderOptHelp_$k] -wraplength 300 -justify left \
            -foreground $quiet
        grid $g.h$k -row [expr {$row + 1}] -column $col -columnspan 2 -sticky nw -pady {0 6} -padx {0 16}
        foreach w [list $g.$k $g.h$k] { ::utils::tooltip::Set $w [tr ObuilderOptTip_$k] }
        if {[winfo exists $g.l$k]} { ::utils::tooltip::Set $g.l$k [tr ObuilderOptTip_$k] }
        trace add variable ::obuilder::ui::opt($k) write ::obuilder::ui::fieldChanged
        incr i
    }
    grid $a -row $row -column 0 -columnspan 3 -sticky we -pady {8 0}

    ttk::button $b.build -text [tr ObuilderBuild] -command ::obuilder::ui::run
    ttk::button $b.help -text [tr Help] -command {helpWindow OpeningBuilder}
    ttk::button $b.close -text [tr Close] -command [list destroy $W]
    grid $b.build x $b.help $b.close -padx 2
    grid columnconfigure $b 1 -weight 1
    grid columnconfigure $f 1 -weight 1

    trace add variable ::obuilder::ui::opt(custom) write ::obuilder::ui::showCustom
    showCustom
    bind $W <Destroy> [list ::obuilder::ui::destroyed %W]
    # shortcut: the whole X screen's height, too tall on a short monitor of a taller desktop.
    wm maxsize $W [winfo screenwidth $W] [expr {[winfo screenheight $W] - 80}]
}

# The book row and the cloud evaluation's switch.
proc ::obuilder::ui::sourceWidgets {r quiet} {
    ttk::label $r.bookl -text [tr ObuilderBook]
    ttk::combobox $r.book -state readonly -width 22
    ttk::label $r.bookh -textvariable ::obuilder::ui::bookHint -wraplength 230 \
        -justify left -foreground $quiet
    fillBooks $r.book
    bind $r.book <<ComboboxSelected>> [list ::obuilder::ui::bookPicked $r.book]
    ::utils::tooltip::Set $r.book [tr ObuilderBookTip]
    grid $r.bookl -sticky w -pady {8 0}
    grid $r.book -sticky we
    grid $r.bookh -sticky w
    showBookHint
    ttk::checkbutton $r.eval -text [tr ObuilderCloudEval] -variable ::obuilder::ui::opt(cloudEval)
    ttk::label $r.evalh -text [tr ObuilderCloudEvalHelp] -wraplength 230 -justify left \
        -foreground $quiet
    ::utils::tooltip::Set $r.eval [tr ObuilderCloudEvalTip]
    grid $r.eval -sticky w -pady {8 0}
    grid $r.evalh -sticky w
}

# The books to offer, the best to start from first: the OBR ones, which judge
# the moves (those open in the Book window, then the others of the books
# folder); the Elo2400.bin that comes with the program, whose shares are the
# choices of strong players; the folder's other Polyglot books.
proc ::obuilder::ui::books {} {
    set out {}
    set dir [expr {[info exists ::book::bookPath] && $::book::bookPath ne "" ? $::book::bookPath : $::scidBooksDir}]
    foreach v {currentBook1 currentBook2 currentBook3} {
        if {![info exists ::book::$v]} continue
        set name [set ::book::$v]
        if {[string tolower [file extension $name]] ne ".obr"} continue
        set f [expr {[file pathtype $name] eq "absolute" ? $name : [file join $dir $name]}]
        if {[file isfile $f] && $f ni $out} { lappend out $f }
    }
    foreach f [concat [lsort -dictionary [glob -nocomplain -directory $::scidBooksDir *.obr]] \
        [glob -nocomplain -directory [file join $::scidShareDir books] Elo2400.bin] \
        [lsort -dictionary [glob -nocomplain -directory $::scidBooksDir *.bin]]] {
        if {$f ni $out} { lappend out $f }
    }
    return $out
}

proc ::obuilder::ui::fillBooks {cb} {
    variable opt
    variable bookFiles
    set bookFiles [concat [list ""] [books]]
    if {$opt(book) ni $bookFiles} { lappend bookFiles $opt(book) }
    set labels [list [tr ObuilderNoBook]]
    foreach f [lrange $bookFiles 1 end] { lappend labels [file tail $f] }
    lappend labels [tr ObuilderOtherBook]
    $cb configure -values $labels
    $cb current [lsearch -exact $bookFiles $opt(book)]
}

proc ::obuilder::ui::bookPicked {cb} {
    variable opt
    variable bookFiles
    set i [$cb current]
    if {$i >= [llength $bookFiles]} {
        set f [tk_getOpenFile -parent [winfo toplevel $cb] -title [tr ObuilderBook] \
            -initialdir $::scidBooksDir \
            -filetypes [list [list "OpenBook Rich" {.obr}] [list Polyglot {.bin}]]]
        if {$f ne ""} { set opt(book) $f }
        fillBooks $cb
    } else {
        set opt(book) [lindex $bookFiles $i]
    }
    showBookHint
}

# Under the book: what a book of that kind is good for, or why have one.
proc ::obuilder::ui::showBookHint {} {
    variable opt
    switch -- [string tolower [file extension $opt(book)]] {
        "" { set key ObuilderNoBookHint }
        .bin { set key ObuilderBinHint }
        default { set key ObuilderObrHint }
    }
    set ::obuilder::ui::bookHint [tr $key]
}

proc ::obuilder::ui::destroyed {w} {
    variable W
    if {$w ne $W} { return }
    foreach {k kind} $::obuilder::ui::ADVANCED {
        trace remove variable ::obuilder::ui::opt($k) write ::obuilder::ui::fieldChanged
    }
    trace remove variable ::obuilder::ui::opt(custom) write ::obuilder::ui::showCustom
}

# Under the level: which moves its file takes in and how big it gets, or that a
# field was changed.
proc ::obuilder::ui::showCustom {args} {
    variable opt
    if {$opt(custom)} {
        set ::obuilder::ui::customText [tr ObuilderCustom]
        return
    }
    set p [::obuilder::params $opt(level)]
    set ::obuilder::ui::customText [format [tr ObuilderLevelDesc_$opt(level)] \
        [dict get $p maxLines] [expr {[dict get $p maxPly] / 2}]]
}

proc ::obuilder::ui::toggleAdvanced {a} {
    if {[winfo ismapped $a.g]} {
        grid remove $a.g
        $a.toggle configure -text "\u25b8 [tr ObuilderAdvanced]"
    } else {
        grid $a.g -sticky we
        $a.toggle configure -text "\u25be [tr ObuilderAdvanced]"
    }
}

proc ::obuilder::ui::validNumber {v kind} {
    if {$v eq ""} { return 1 }
    if {$kind eq "int"} { return [string is digit $v] }
    # The real fields are all shares, 0 to 1.
    return [expr {[regexp {^[0-9]*[.]?[0-9]*$} $v] && ($v eq "." || $v <= 1)}]
}

proc ::obuilder::ui::levelPicked {cb} {
    variable opt
    set opt(level) [lindex [::obuilder::levels] [$cb current]]
    loadPreset $opt(level)
}

proc ::obuilder::ui::fillBases {cb} {
    variable opt
    set bases [sc_base list]
    $cb configure -values [lmap b $bases { baseLabel $b }]
    set i [lsearch -exact $bases $opt(base)]
    if {$i >= 0} { $cb current $i }
}

proc ::obuilder::ui::basePicked {cb} {
    variable opt
    set opt(base) [lindex [sc_base list] [$cb current]]
}

# The parameters for the core from the dialog's fields. A field left empty
# takes the level's value. The opponents' Elo is not the level's: it says who
# the file is for, not how big it is.
proc ::obuilder::ui::params {} {
    variable opt
    variable ADVANCED
    set preset [::obuilder::params $opt(level)]
    set over [dict create color $opt(color) style $opt(style) book $opt(book) \
        cloudEval $opt(cloudEval) replyStats $opt(replyStats) criticals $opt(criticals)]
    if {$opt(oppElo) ne ""} { dict set over oppElo [scan $opt(oppElo) %d] }
    # The evaluation NAGs use the thresholds of the annotation options.
    if {[info exists ::informant(+=)]} {
        dict set over evalNags [list $::informant(+=) $::informant(+/-) $::informant(+-)]
    }
    foreach {k kind} $ADVANCED {
        set v [string trim $opt($k)]
        if {$v eq "" || ($kind ne "bool" && ![string is double -strict $v])} {
            set v [dict get $preset $k]
        }
        dict set over $k $v
    }
    return [::obuilder::params $opt(level) $over]
}

# The opening's name at the board position: the ECO book's entry of the
# last position of the game's moves up to here that has one.
proc ::obuilder::ui::openingName {} {
    set name ""
    sc_game push copyfast
    catch {
        while {1} {
            set name [sc_game info ECO]
            if {$name ne "" || [sc_pos isAt start]} break
            # At the start of a variation "sc_move back" stays where it is.
            if {[sc_pos isAt vstart]} { sc_var exit } else { sc_move back }
        }
    }
    sc_game pop
    return $name
}

# The core's progress callback: the counts in the window's text, the work
# done on its bar, which never goes back; 0 once Cancel was pressed.
proc ::obuilder::ui::progress {d} {
    variable frac
    set frac [expr {max($frac, [dict get $d done])}]
    changeProgressWindow [format [tr ObuilderProgress] [dict get $d nodes] [dict get $d lines]]
    if {[catch { ::progressCallBack $frac }] || $::progressCanvas(cancel)} { return 0 }
    return 1
}

# The dialog makes room for the board and the notation as soon as the build
# starts; what came of it is said over them.
proc ::obuilder::ui::run {} {
    variable W
    variable opt
    variable frac
    if {$opt(base) ni [sc_base list]} { set opt(base) [defaultBase] }
    set params [params]
    set base $opt(base)
    set labels [dict create games [tr ObuilderGames] ahead [tr ObuilderAhead] book [tr ObuilderBookMove] \
        eval [tr ObuilderEvalMove] critTrap [tr ObuilderCritTrap] \
        critNatural [tr ObuilderCritNatural] critOnly [tr ObuilderCritOnly] \
        critError [tr ObuilderCritError] rareLevel [tr ObuilderRareLevel] rareNow [tr ObuilderRareNow] \
        refMain [tr ObuilderRefMain] refBest [tr ObuilderRefBest] refOtb [tr ObuilderRefOtb] \
        styled [format [tr ObuilderStyled] [tr ObuilderStyle_$opt(style)]]]
    set place [list [sc_base current] [sc_game number] [sc_pos fen]]
    set frac 0.0
    destroy $W
    progressWindow [tr ObuilderTitle] [tr ObuilderSearching] [tr Cancel]
    set code [catch {
        ::obuilder::tree::run $base $params ::obuilder::ui::progress
    } res]
    closeProgressWindow true
    # The dialog had the keyboard and is gone, so closeProgressWindow has nobody
    # to give it back to: at times no window had it, and Ctrl+Z did nothing.
    focus -force .main.board
    if {$code} {
        if {[info exists ::ERROR::UserCancel] && $::errorCode == $::ERROR::UserCancel} {
            say [tr ObuilderCancelled]
            return
        }
        tk_messageBox -icon error -type ok -title [tr ObuilderTitle] -message $res
        return
    }
    if {[dict get $res status] eq "cancelled"} {
        say [tr ObuilderCancelled]
        return
    }
    # An online opponent or an autoplay can change the board meanwhile.
    if {$place ne [list [sc_base current] [sc_game number] [sc_pos fen]]} {
        say [tr ObuilderMoved]
        return
    }
    set s [::obuilder::summary $res]
    if {[dict get $s nodes] && ![addToGame $res $labels]} { return }
    set text [format [tr ObuilderSummary] [dict get $s lines] [dict get $s nodes] [dict get $s depth]]
    foreach note [resultNotes $res] { append text "\n" $note }
    say $text
}

# Shows the outcome over the window the user is looking at, long enough for
# three lines.
proc ::obuilder::ui::say {text} {
    ::pgn::showNotice $text 6000
}

# Adds the lines to the open game, as one change for Undo. Returns 0, with
# the game as it was, if they could not be written.
proc ::obuilder::ui::addToGame {res labels} {
    undoFeature save
    if {[catch {
        ::obuilder::tree::writeGame $res $labels
        nameGame [dict get $res params]
    } err]} {
        undoFeature undo
        tk_messageBox -icon error -type ok -title [tr ObuilderTitle] -message $err
        return 0
    }
    updateMainGame
    ::notify::PosChanged -pgn
    return 1
}

# Gives a game without players and event the build's header: what the file is,
# the opening and the moves to the position.
proc ::obuilder::ui::nameGame {params} {
    foreach tag {White Black Event} {
        if {[sc_game tags get $tag] ni {"" "?"}} { return }
    }
    # Not with expr, which takes "1.e4" for a number.
    set moves [sc_game moves]
    if {$moves eq ""} { set moves [tr ObuilderFromStart] }
    set name [openingName]
    if {$name eq ""} { set name "?" }
    sc_game tags set -event [::obuilder::eventTag $params] \
        -white $name -black $moves \
        -date [clock format [clock seconds] -format %Y.%m.%d]
    if {[sc_game tags get Extra] eq ""} {
        sc_game tags set -extra [list {Annotator "Opening Builder"}]
    }
}

# Lines added to the notice (a style that fell back, a source that did
# not answer); the core's result carries them as notes.
proc ::obuilder::ui::resultNotes {res} {
    set out {}
    if {[dict exists $res notes]} {
        foreach n [dict get $res notes] {
            lappend out [format [tr Obuilder[lindex $n 0]] {*}[lrange $n 1 end]]
        }
    }
    return $out
}
