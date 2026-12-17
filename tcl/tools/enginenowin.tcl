###
### enginenowin.tcl: part of Scid.
### This file is part of Scid (Shane's Chess Information Database).
### Copyright (C) 2025 Uwe Klimmek
### uses code from Fulvio Benini https://github.com/benini/chess_accuracy and from Scid's retired analysis code
##########################################################################################
### procs for using engines without a engine window

# engineNoWin will be used by annotate and finish game
namespace eval ::engineNoWin {}
# Open the engine and configure it
proc ::engineNoWin::initEngine { id engine callback {options ""} } {
    if { [info exists ::enginecfg::engConfig_$id] } { return 1 }
    set config [::enginecfg::get $engine]
    lassign $config name cmd args wdir elo time url uci presetOptions
    set ::enginecfg::engConfig_$id $config
    ::engine::setLogCmd $id {}
    if {$wdir ne "" && $wdir ne "."} {
        set oldwdir [pwd]
        cd $wdir
    }
    if {[catch {::engine::connect $id $callback $cmd $args} err]} {
        if {[info exists oldwdir]} { cd $oldwdir }
        unset -nocomplain ::enginecfg::engConfig_$id
        error $err
    }
    if {[info exists oldwdir]} { cd $oldwdir }
    # A caller with its own budget (the review pass's one-shot engines) supplies
    # the options it may use. Everyone else keeps the preset's own. The review's
    # rows in element 8 are not UCI options and are never sent.
    #
    # Filter before the emptiness test: a preset whose only stored row is the
    # review switch filters down to nothing, and a SetOptions with an empty list
    # reaches ::uci::sendOptions without its data argument.
    set send {}
    if { $options ne "" } {
        set send [::engine::uciOptions $options]
    } elseif { $presetOptions ne "" } {
        set send [::engine::uciOptions $presetOptions]
    }
    if { [llength $send] } {
        ::engine::send $id SetOptions $send
    }
    return 1
}

proc ::engineNoWin::closeEngine { id } {
    # The config is dropped FIRST. ::engine::close can throw on a connection
    # whose channel is already gone (the engine died), and when it did, the
    # unset below never ran: engConfig_$id survived, initEngine answered 1
    # without connecting, and the next Play versus Engine game had no engine
    # until a second attempt cleared it. A close must always leave no config.
    unset -nocomplain ::enginecfg::engConfig_$id
    catch { ::engine::close $id }
}

proc ::engineNoWin::changeEngine {id w enginevar callback} {
    ::engineNoWin::closeEngine $id
    $w.text configure -state normal
    $w.text delete 1.0 end
    foreach wchild [winfo children $w.text] { destroy $wchild }
    set engine [set $enginevar]
    ::engineNoWin::initEngine $id $engine [list $callback $id $w]
}

# ::engineNoWin::fitDialogToOptions
#   Resize the dialog that holds an engine options frame to the size that
#   frame now asks for.
#   Tk follows a dialog's content on its own, but under Hyprland
#   ::centerWindowHyprland positions dialogs with "wm geometry", which makes Tk
#   treat the dialog's size as the user's choice. The dialog then keeps its
#   old size when the options frame is gridded, so the frame opens outside the
#   window and the settings button appears to do nothing.
proc ::engineNoWin::fitDialogToOptions {w} {
    if {![isHyprlandSession]} { return }
    set top [winfo toplevel $w]
    if {$top eq $w || ![winfo exists $top]} { return }
    update idletasks
    catch { wm geometry $top "[winfo reqwidth $top]x[winfo reqheight $top]" }
}

proc ::engineNoWin::showHideOptionsFrame {id w enginevar callback col} {
    if { [winfo ismapped $w] } {
        grid forget $w
        ::engineNoWin::fitDialogToOptions $w
        return
    }
    grid $w -row 0 -column $col -rowspan 5 -sticky ne -padx 10
    ::engineNoWin::fitDialogToOptions $w
    set engine [set $enginevar]
    ::engineNoWin::initEngine $id $engine [list $callback $id $w]
}

#create frame for select and edit engine options
#engType: all, uci or winboard
proc ::engineNoWin::createEngineOptionsFrame {f id var col callback {engTyp "uci"}} {
    ttk::frame $f.$id
    set allEngList [::enginecfg::names ]
    if { $engTyp ne "all"} {
        set engList {}
        foreach name $allEngList {
            set typ [lindex [::enginecfg::get $name] 7]
            if { $engTyp == "uci" && $typ in {1 2} || $engTyp == "winboard" && ! $typ } {
                lappend engList $name
            }
        }
    } else {
        set engList $allEngList
    }
    if { [set $var] eq "" } { set $var [lindex $engList 0] }
    ttk::combobox $f.$id.eng -width 20 -state readonly -values $engList -textvariable $var
    bind $f.$id.eng <<ComboboxSelected>> "::engineNoWin::changeEngine $id $f.opts$id $var $callback"
    ttk::button $f.$id.opts -image ::icon::filter_adv -style Toolbutton \
        -command "::engineNoWin::showHideOptionsFrame $id $f.opts$id $var $callback $col"
    pack $f.$id.eng $f.$id.opts -side left -padx { 0 5 }
    ttk::labelframe $f.opts$id -text "Engine Parameter"
    ttk::label $f.opts$id.l -textvariable $var
    ttk::button $f.opts$id.x -image tb_close -style Toolbutton -command "grid forget $f.opts$id"
    ttk_text $f.opts$id.text -wrap none -padx 4
    autoscrollBars both $f.opts$id $f.opts$id.text 1
    $f.opts$id.text configure -state normal -wrap word -width 60 -height 18
    ttk::button $f.opts$id.save -text "Save Setup" -command "::engineNoWin::saveEngineSetup $id"
    grid $f.opts$id.l -row 0 -column 0 -sticky w
    grid $f.opts$id.x -row 0 -column 1 -sticky e
    grid $f.opts$id.save -row 2 -column 0 -columnspan 2 -sticky e -pady { 5 0 }
    bind $f.$id <Destroy> "::engineNoWin::closeEngine $id"
}

proc ::engineNoWin::initEngineOptions {id w options} {
    upvar ::enginecfg::engConfig_$id engConfig_
    # The review's own switches live in element 8 beside the engine's options and
    # are carried across the handshake, but they are not shown here: an engine used
    # without a window (Tactics, an EPD pass) runs no review pass. What the panel
    # renders is the engine's own list, so the two stay positionally aligned.
    set options [::enginecfg::withReviewOptions $options [lindex $engConfig_ 8]]
    if { ! [winfo exists $w.text.reset] } {
        lset ::enginecfg::engConfig_$id 8 $options
        ::enginecfg::createOptionWidgets $id $w [::enginecfg::uciOptions $options]
        if {[winfo exists $w.text.reset]} {
            ::engine::replyInfoConfig $id
        }
    } else {
        lset ::enginecfg::engConfig_$id 8 $options
        ::enginecfg::updateOptionWidgets $id $w [::enginecfg::uciOptions $options] {}
        $w.text configure -state disabled
    }
}

proc ::engineNoWin::saveEngineSetup { id } {
    if { ![info exists ::enginecfg::engConfig_$id] } { return }
    ::enginecfg::save [set ::enginecfg::engConfig_$id]
}

proc ::engineNoWin::disconnected { id data } {
    upvar ::enginecfg::engConfig_$id engConfig_
    lassign $data errorMsg
    lassign [set ::enginecfg::engConfig_$id] engine
    if {$errorMsg eq ""} { set errorMsg "The connection with the engine $id $engine terminated unexpectedly." }
    tk_messageBox -icon warning -type ok -parent . -message $errorMsg
}
