# Copyright (C) 2026 David Crandall
# SPDX-License-Identifier: GPL-2.0-or-later
#
########################################################################
### Search limits that belong to an engine preset.
###
### An entry of ::engines(list) is a list:
###   0 name 1 cmd 2 args 3 dir 4 elo 5 time 6 url 7 uci 8 ucioptions 9 limits
### Element 9 is a dict {depth movetime autorun}. Entries loaded from a file
### written before element 9 existed have nine elements; an empty dict means
### "the preset says nothing about limits", and the legacy global settings
### (::enginewin::depth_limit / movetime_limit) still apply.

namespace eval enginelimits {}

# Grow a legacy entry to the current length. These are only ever written by
# ::enginecfg::write, so a short entry in memory is a file from an older
# version, not a corrupted one.
proc ::enginelimits::pad {enginecfg} {
    while {[llength $enginecfg] < 10} {
        lappend enginecfg {}
    }
    return $enginecfg
}

# The preset's limits exactly as the file stores them: a dict in whatever order
# the file had, with no default keys added. Empty when the entry is short or the
# element is not a well-formed dict.
proc ::enginelimits::stored {enginecfg} {
    set lim [lindex [::enginelimits::pad $enginecfg] 9]
    if {[catch {dict size $lim}]} {
        return {}
    }
    return $lim
}

# The preset's limits as a dict, with the three keys always present.
proc ::enginelimits::of {enginecfg} {
    return [dict merge {depth {} movetime {} autorun {}} [::enginelimits::stored $enginecfg]]
}

# True if value is an acceptable setting for key. An empty value always is:
# it means the limit is not set.
proc ::enginelimits::valid {key value} {
    if {$value eq ""} {
        return 1
    }
    if {![string is integer -strict $value] || $value < 1} {
        return 0
    }
    switch -- $key {
        depth    { return [expr {$value <= 500}] }
        movetime { return [expr {$value <= 3600000}] }
        autorun  { return [expr {$value <= 3600000}] }
    }
    return 0
}

# Return the entry with one limit changed. Throws on an unknown key or an
# out-of-range value, so a value typed into a spinbox cannot reach the file.
proc ::enginelimits::setLimit {enginecfg key value} {
    if {[lsearch -exact {depth movetime autorun} $key] < 0} {
        error "unknown engine limit: $key"
    }
    if {![::enginelimits::valid $key $value]} {
        error "invalid engine limit: $key $value"
    }
    set enginecfg [::enginelimits::pad $enginecfg]
    set lim [::enginelimits::of $enginecfg]
    dict set lim $key $value
    lset enginecfg 9 $lim
    return $enginecfg
}

# The Go message's limits list for a preset dict, in a fixed order.
proc ::enginelimits::goLimits {lim} {
    set lim [dict merge {depth {} movetime {} autorun {}} $lim]
    set out {}
    if {[dict get $lim depth] ne ""} {
        lappend out [list depth [dict get $lim depth]]
    }
    if {[dict get $lim movetime] ne ""} {
        lappend out [list movetime [dict get $lim movetime]]
    }
    return $out
}

# Drop keys whose value is not a limit this build would accept. A hand-edited
# or corrupted engines.dat can otherwise send "go depth 0" on every search.
proc ::enginelimits::clean {lim} {
    set out {}
    foreach key {depth movetime autorun} {
        set value [dict get $lim $key]
        if {$value ne "" && [::enginelimits::valid $key $value]} {
            dict set out $key $value
        }
    }
    return $out
}

# The limits to use for the named engine.
#
# A preset that carries a Limits field is authoritative: an empty key means
# "no limit", which is how the window's blank depth/time field is stored. The
# legacy global settings are only a fallback for an entry written before the
# field existed - an entry with no Limits element at all.
proc ::enginelimits::forName {name {fallback {}}} {
    set defaults {depth {} movetime {} autorun {}}
    set enginecfg [::enginecfg::get $name]
    if {$enginecfg ne "" && [llength $enginecfg] >= 10} {
        return [dict merge $defaults [::enginelimits::clean [::enginelimits::of $enginecfg]]]
    }
    return [dict merge $defaults $fallback]
}

# True if the named preset already holds exactly these two limits.
#
# The configuration panel reads the preset into two fields and saves them on
# focus-out, which fires even when the user typed nothing. Comparing here lets
# that save be a no-op, so a file edited by hand keeps its own value and
# formatting until a number is actually changed.
proc ::enginelimits::sameAs {name depth movetime} {
    set enginecfg [::enginecfg::get $name]
    if {$enginecfg eq ""} {
        return 0
    }
    set lim [::enginelimits::of $enginecfg]
    return [expr {[dict get $lim depth] eq $depth && [dict get $lim movetime] eq $movetime}]
}

# The limits to store for an entry when `lim`'s keys are set: the entry's own
# keys in its own order, with the named ones replaced and empty values dropped.
#
# Starting from the stored dict rather than from the three defaults is what lets
# a file edited by hand keep the order it was given, and lets a key this build
# does not know (a later version's, or an administrator's) survive an edit.
proc ::enginelimits::merged {enginecfg lim} {
    set current [::enginelimits::stored $enginecfg]
    foreach key {depth movetime autorun} {
        if {![dict exists $lim $key]} { continue }
        set value [dict get $lim $key]
        if {![::enginelimits::valid $key $value]} {
            error "invalid engine limit: $key $value"
        }
        dict set current $key $value
    }
    set out {}
    dict for {key value} $current {
        if {$value ne ""} { dict set out $key $value }
    }
    return $out
}

# True if a preset must carry a Limits field after storing `out`: anything left
# to record, or a field it already had. A preset that never had one stays
# without it while there is nothing to say, so it keeps falling back to the
# legacy global limits - which is a different promise from "this preset says no
# limit".
proc ::enginelimits::needsField {enginecfg out} {
    return [expr {[dict size $out] || [llength $enginecfg] >= 10}]
}

# Store limits in the named engine's preset and save the engine list.
# Only the keys present in `lim` are changed: the window's depth/time editor
# does not touch autorun, and wiping a key it never showed would be data loss.
# An empty value means "not set" and is dropped, so the file carries only the
# limits the preset actually sets.
# Return true if an engine by that name exists.
proc ::enginelimits::saveFor {name lim} {
    set enginecfg [::enginecfg::get $name]
    if {$enginecfg eq ""} {
        return 0
    }
    set out [::enginelimits::merged $enginecfg $lim]
    if {![::enginelimits::needsField $enginecfg $out]} {
        return 1
    }
    set enginecfg [::enginelimits::pad $enginecfg]
    lset enginecfg 9 $out
    ::enginecfg::save $enginecfg
    # Keep a window that already has this engine open in step. Its live record
    # is written back whenever an option changes, and a stale element 9 would
    # erase the limits that were just stored.
    foreach var [info vars ::enginecfg::engConfig_*] {
        set live [set $var]
        if {[lindex $live 0] eq $name} {
            # A legacy engine's live record has nine elements too, and gains
            # none while there is still nothing to record.
            if {![::enginelimits::needsField $live $out]} { continue }
            set live [::enginelimits::pad $live]
            lset live 9 $out
            set $var $live
        }
    }
    return 1
}
