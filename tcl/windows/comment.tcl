############################################################
### Comment Editor window
# Copyright (C) 2016 Fulvio Benini
#
# This file is part of Scid (Shane's Chess Information Database).
# Scid is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation.

namespace eval ::windows::commenteditor {
	variable isOpen 0
	variable w_ .commentWin
	variable needNotify_ 0
	variable undoComment_ 1
	variable undoNAGs_ 1
	variable timeH 0
	variable timeM 10
	variable timeS 0
	variable timeTotal 10
	array set prevSecs {white 360001 black 360001}
	array set lastTime {white {0 10 0 10} black {0 10 0 10}}

	variable pendingStyle_ {0 0 0 "" "" ""}
	variable styleIds_ 0
	variable typingStart_ ""
	variable typingPending_ 0
	variable renderInProgress_ 0
	variable fontFamilyDlg_ ""
	variable fontSizeDlg_ ""
	variable colorTagIds_ 0
	array set styleById_ {}
	array set idByStyle_ {}
	array set fontCache_ {}
	array set colorTags_ {}

	proc clearComment_ {} {
		if {[sc_pos getComment] != ""} {
			undoFeature save
			sc_pos setComment ""
			set ::windows::commenteditor::needNotify_ 1
		}
		notify_ idle
	}

	proc clearNAGs_ {} {
		if {[sc_pos getNags] != 0} {
			undoFeature save
			sc_pos clearNags
			set ::windows::commenteditor::needNotify_ 1
		}
		notify_ idle
	}

	proc notify_ {wait} {
		if {$::windows::commenteditor::needNotify_} {
			notifyCancel_
			after $wait ::windows::commenteditor::notifyNow_
		}
	}

	proc notifyCancel_ {} {
		after cancel ::windows::commenteditor::notifyNow_
	}

	proc notifyNow_ {} {
		variable needNotify_ 0
		::notify::PosChanged pgnonly
	}

	# The move the editor shows. Refresh runs from the idle loop, so for a
	# moment after a step the game is at another move than the editor.
	variable shownAt_ ""

	# Not sc_pos pgnOffset: at the start of a variation it is the place of the
	# move before, and going back to it would leave the variation.
	proc where_ {} {
		return [list [sc_base current] [sc_game number] [sc_move pgn] [sc_pos fen]]
	}

	# What the editor holds belongs to the move it shows, never to the one the
	# game has gone to. Returns 0 if they are the same. Otherwise runs $store at
	# the move shown, if it is still in the current game, and returns 1.
	proc storeElsewhere_ {store} {
		variable shownAt_
		set here [where_]
		if {$here eq $shownAt_} { return 0 }
		if {[lrange $here 0 1] eq [lrange $shownAt_ 0 1]} {
			sc_move pgn [lindex $shownAt_ 2]
			try {
				if {[where_] eq $shownAt_} { $store }
			} finally {
				sc_move pgn [lindex $here 2]
			}
		}
		return 1
	}

	proc storeComment_ {} {
		variable w_
		variable renderInProgress_
		variable typingStart_
		variable typingPending_
		variable pendingStyle_
		if {$renderInProgress_} { return }
		if {![$w_.cf.txtframe.text edit modified]} { return }
		if {[storeElsewhere_ storeComment_]} { return }

		if {$typingPending_} {
			set typingPending_ 0
			if {$pendingStyle_ ne [defaultStyle_]} {
				set start $typingStart_
				set end [$w_.cf.txtframe.text index insert]
				if {[$w_.cf.txtframe.text compare $start < $end]} {
					$w_.cf.txtframe.text tag add [ensureTag_ $w_.cf.txtframe.text $pendingStyle_] $start $end
				}
			}
		}

		# The "end-1c" below is because Tk adds a newline to text contents:
		set oldComment [sc_pos getComment]
		set newComment [serializeComment_ $w_.cf.txtframe.text]
		if {"$oldComment" ne "$newComment"} {
			variable undoComment_
			if { $undoComment_ } {
				set undoComment_ 0
				undoFeature save
			}
			sc_pos setComment $newComment
			set ::windows::commenteditor::needNotify_ 1
		}
		notify_ 1500
		$w_.cf.txtframe.text edit modified false
	}

	# The annotation symbols this window offers and the NAG code each one
	# stands for (game_parseNag in src/game.cpp). The codes are what the
	# reconcile below compares: sc_pos getNags writes the six move marks as
	# symbols and every other mark as "$<code>", so two spellings of one mark
	# have to compare equal.
	variable nagCodes_ {
		!! 3  ! 1  !? 5  ?! 6  ? 2  ?? 4
		N 146  D 201
		+-- 20  +- 18  +/- 16  += 14  +/= 14  = 10  =+ 15  =/+ 15  -+ 19
		-/+ 17  --+ 21  ~ 13  ~= 44  =/& 44  +> 40  -> 41  x 147
	}

	# The NAG code a token stands for, or 0 when it is not a symbol this
	# window knows. A symbol being typed ("+" on the way to "+=") is one of
	# those, which is why 0 is skipped rather than reported.
	proc nagCode_ {token} {
		variable nagCodes_
		if {[regexp {^\$?([0-9]+)$} $token -> code]} { scan $code %d code ; return $code }
		if {[dict exists $nagCodes_ $token]} { return [dict get $nagCodes_ $token] }
		return 0
	}

	# The marks a NAG string holds, in order, duplicates dropped. Both the
	# game's "!? $10 " and the field's own text go through here, so the two
	# are compared as marks and not as spellings.
	proc nagCodesOf_ {text} {
		set out {}
		foreach token [split $text " 	"] {
			if {$token eq ""} { continue }
			set code [nagCode_ $token]
			if {$code == 0} { continue }
			if {[lsearch -exact $out $code] < 0} { lappend out $code }
		}
		return $out
	}

	# Put the field back to what the game holds, so the editor never shows a
	# mark that is not stored.
	proc showStoredNags_ {} {
		variable w_
		set nag [string trim [sc_pos getNags]]
		$w_.nf.text configure -state normal
		$w_.nf.text delete 0 end
		if {$nag ne "" && $nag ne "0"} { $w_.nf.text insert end $nag }
	}

	# The board's info line is where this app says why something did not
	# happen. It is decoration: a session with no board (a headless run, a
	# test) says nothing and the edit is unaffected.
	proc alertNagOverflow_ {} {
		if {[llength [info commands ::board::setInfoAlert]] == 0} { return }
		if {![winfo exists .main.board]} { return }
		catch {
			::board::setInfoAlert .main.board [tr AnnotationSymbols] \
				[tr NagSymbolsNotStored] red ""
		}
	}

	# The class a NAG code belongs to. AddNag replaces a mark of the same
	# class in place, so a move holds one move mark (1-6) and one position
	# mark (10-21); every other code is appended and stands alone.
	proc nagClassOf_ {code} {
		if {$code >= 1 && $code <= 6} { return move }
		if {$code >= 10 && $code <= 21} { return pos }
		return ""
	}


	proc storeNAGs_ {} {
		variable w_
		if {[storeElsewhere_ storeNAGs_]} { return }
		set stored [nagCodesOf_ [sc_pos getNags]]
		set typed [$w_.nf.text get]
		set wanted [nagCodesOf_ $typed]

		# Only the difference is written. A mark the field still holds is
		# never taken off and put back: AddNag has a fixed capacity, so a
		# re-add of a full move's symbols is what dropped them behind the
		# user's back.
		set remove {}
		foreach code $stored {
			if {[lsearch -exact $wanted $code] < 0} { lappend remove $code }
		}
		set addTokens {}
		set addCodes {}
		foreach token [split $typed " 	"] {
			if {$token eq ""} { continue }
			set code [nagCode_ $token]
			if {$code == 0} { continue }
			if {[lsearch -exact $stored $code] >= 0} { continue }
			if {[lsearch -exact $addCodes $code] >= 0} { continue }
			# A class holds one mark. Where the field keeps the mark the game
			# has and a second one stands beside it, adding could only replace
			# the mark the user is keeping: leave it for the read-back to
			# report instead of changing a mark the edit did not name.
			set class [nagClassOf_ $code]
			if {$class ne ""} {
				set clash 0
				foreach kept $stored {
					if {[nagClassOf_ $kept] eq $class && [lsearch -exact $wanted $kept] >= 0} {
						set clash 1
					}
				}
				if {$clash} { continue }
			}
			lappend addCodes $code
			lappend addTokens $token
		}
		# Only a write that is going to happen is worth an undo point. A
		# removal always writes (the mark is known to be stored), but an
		# addition can be one the move has no room for: asking first keeps an
		# overflow-only edit from spending an undo point that changes nothing.
		# The undo point has to snapshot the move BEFORE the change, so this
		# cannot wait for the read-back.
		set willWrite [expr {$remove ne ""}]
		if {!$willWrite} {
			foreach token $addTokens {
				if {[sc_pos addNag $token -check]} { set willWrite 1 ; break }
			}
		}
		if {$willWrite} {
			variable undoNAGs_
			if { $undoNAGs_ } {
				set undoNAGs_ 0
				undoFeature save
			}

			# A move holds one mark of each class AddNag replaces in place -
			# the move marks (1-6) and the position marks (10-21) - and
			# sc_pos takes each of those two off by class (X and Y). A mark
			# of any other class (N, D, ...) has no removal of its own, so
			# those are the ones that need the move cleared and written back
			# from the field.
			set rewrite 0
			foreach code $remove {
				if {[nagClassOf_ $code] eq ""} { set rewrite 1 }
			}
			if {$rewrite} {
				sc_pos clearNags
				# What the game already held goes back first: a move has a fixed
				# capacity, and a typed addition written first could spend the
				# only freed slot and lose a mark the user kept.
				foreach token [split $typed " 	"] {
					set code [nagCode_ $token]
					if {$code == 0 || [lsearch -exact $stored $code] < 0} { continue }
					sc_pos addNag $token
				}
				foreach token [split $typed " 	"] {
					set code [nagCode_ $token]
					if {$code == 0 || [lsearch -exact $addCodes $code] < 0} { continue }
					sc_pos addNag $token
				}
			} else {
				foreach code $remove {
					if {[nagClassOf_ $code] eq "move"} { sc_pos addNag X } else { sc_pos addNag Y }
				}
				foreach token $addTokens {
					sc_pos addNag $token
				}
			}
			set ::windows::commenteditor::needNotify_ 1
		}

		# Read the marks back rather than trust the writes, whether or not
		# anything was written: AddNag refuses a symbol once the move is full,
		# and a field that still shows a mark the game does not hold is a lie
		# about the game.
		set now [nagCodesOf_ [sc_pos getNags]]
		set unplaced {}
		foreach token [split $typed " 	"] {
			if {$token eq ""} { continue }
			set code [nagCode_ $token]
			if {$code == 0} { continue }
			if {[lsearch -exact $now $code] < 0} { lappend unplaced $token }
		}
		if {$unplaced ne ""} {
			showStoredNags_
			alertNagOverflow_
		}
		notify_ 1500
	}

	proc updateFromTotal_ {} {
		variable timeTotal
		variable timeH
		variable timeM
		variable timeS
		if {![string is double -strict $timeTotal]} { return }
		set totalSeconds [expr {int($timeTotal * 60)}]
		set timeH [expr {$totalSeconds / 3600}]
		set timeM [expr {($totalSeconds % 3600) / 60}]
		set timeS [expr {$totalSeconds % 60}]
	}

	proc updateFromHHMMSS_ {} {
		variable timeTotal
		variable timeH
		variable timeM
		variable timeS
		if {![string is integer -strict $timeH]} { set timeH 0 }
		if {![string is integer -strict $timeM]} { set timeM 0 }
		if {![string is integer -strict $timeS]} { set timeS 0 }
		set timeTotal [expr {($timeH * 3600 + $timeM * 60 + $timeS) / 60.0}]
	}

	proc focusTimeEntry_ {} {
		variable w_
		if {![winfo exists $w_.nf.time.em]} { return }
		focus $w_.nf.time.em
		$w_.nf.time.em selection range 0 end
		$w_.nf.time.em icursor end
	}

	proc submitTime_ {} {
		variable w_
		variable timeH
		variable timeM
		variable timeS
		variable lastTime
		
		# Determine which player just moved
		set side [sc_pos side]
		if {$side eq "black"} { set p "white" } else { set p "black" }

		# Ensure integer values
		if {![string is integer -strict $timeH]} { set timeH 0 }
		if {![string is integer -strict $timeM]} { set timeM 0 }
		if {![string is integer -strict $timeS]} { set timeS 0 }

		set lastTime($p) [list $timeH $timeM $timeS [expr {($timeH * 3600 + $timeM * 60 + $timeS) / 60.0}]]
		
		set clk [format "\[%%clk %02d:%02d:%02d\]" $timeH $timeM $timeS]
		set txt $w_.cf.txtframe.text
		set current [$txt get 1.0 end-1c]
		if {[string length $current] > 0} {
			$txt insert 1.0 "$clk "
		} else {
			$txt insert 1.0 "$clk"
		}
		$txt edit modified true
		storeComment_

		# Cancel pending delayed notifications; we'll trigger a full update
		notifyCancel_

		# Advance to the next ply and refresh everything
		if {![sc_pos isAt end] && ![sc_pos isAt vend]} {
			sc_move forward
			::notify::PosChanged -pgn -animate
		} else {
			# At end of game/variation: still refresh PGN to show the new comment
			::notify::PosChanged pgnonly
		}

		# Focus the minutes entry for rapid keyboard-driven time entry
		after idle [list ::windows::commenteditor::focusTimeEntry_]
	}

	proc defaultStyle_ {} {
		return [list 0 0 0 "" "" ""]
	}

	proc styleGet_ {style dim} {
		lassign $style b i u color family size
		switch -- $dim {
			b      { return $b }
			i      { return $i }
			u      { return $u }
			color  { return $color }
			family { return $family }
			size   { return $size }
		}
		return ""
	}

	proc styleSetAttr_ {style dim value} {
		lassign $style b i u color family size
		switch -- $dim {
			b      { set b $value }
			i      { set i $value }
			u      { set u $value }
			color  { set color $value }
			family { set family $value }
			size   { set size $value }
		}
		return [list $b $i $u $color $family $size]
	}

	proc styleMerge_ {base add} {
		lassign $base b i u color family size
		lassign $add ab ai au acolor afamily asize
		if {$ab} { set b 1 }
		if {$ai} { set i 1 }
		if {$au} { set u 1 }
		if {$acolor ne ""} { set color $acolor }
		if {$afamily ne ""} { set family $afamily }
		if {$asize ne ""} { set size $asize }
		return [list $b $i $u $color $family $size]
	}

	proc escapeText_ {text} {
		return [string map {& &amp; < &lt; > &gt; "\"" &quot;} $text]
	}

	proc unescapeText_ {text} {
		return [string map {&lt; < &gt; > &quot; "\"" &amp; &} $text]
	}

	proc openTags_ {style} {
		lassign $style b i u color family size
		set s ""
		if {$b} { append s "<b>" }
		if {$i} { append s "<i>" }
		if {$u} { append s "<u>" }
		if {$color ne "" || $family ne "" || $size ne ""} {
			set attrs ""
			if {$color ne ""} { append attrs "color:$color;" }
			if {$family ne ""} { append attrs "font-family:$family;" }
			if {$size ne ""} { append attrs "font-size:${size}pt;" }
			append s "<span style=\"[string trimright $attrs]\">"
		}
		return $s
	}

	proc closeTags_ {style} {
		lassign $style b i u color family size
		set s ""
		if {$color ne "" || $family ne "" || $size ne ""} { append s "</span>" }
		if {$u} { append s "</u>" }
		if {$i} { append s "</i>" }
		if {$b} { append s "</b>" }
		return $s
	}

	proc tagToStyle_ {tag} {
		set color ""; set family ""; set size ""
		if {[regexp {^span\s+style="(.*)"$} $tag -> attrs]} {
			foreach pair [split $attrs ";"] {
				set pair [string trim $pair]
				if {$pair eq ""} { continue }
				set c [string first ":" $pair]
				if {$c < 0} { continue }
				set k [string trim [string range $pair 0 [expr {$c - 1}]]]
				set v [string trim [string range $pair [expr {$c + 1}] end]]
				switch -exact -- $k {
					color       { set color $v }
					font-family { set family $v }
					font-size   {
						if {[regexp {^([0-9.]+)(pt)?$} $v -> sz]} { set size $sz }
					}
				}
			}
		}
		return [list 0 0 0 $color $family $size]
	}

	proc parseMarkup_ {text} {
		set runs {}
		set style [defaultStyle_]
		set stack {}
		set buf ""
		set pos 0
		set len [string length $text]
		while {1} {
			set lt [string first "<" $text $pos]
			if {$lt < 0} {
				append buf [string range $text $pos end]
				break
			}
			append buf [string range $text $pos [expr {$lt - 1}]]
			set gt [string first ">" $text [expr {$lt + 1}]]
			if {$gt < 0} {
				append buf [string range $text $lt end]
				break
			}
			set tag [string range $text [expr {$lt + 1}] [expr {$gt - 1}]]
			set pos [expr {$gt + 1}]
			set isOpen -1
			set isClose -1
			switch -regexp -- $tag {
				{^b$}      { set isOpen b }
				{^/b$}     { set isClose b }
				{^i$}      { set isOpen i }
				{^/i$}     { set isClose i }
				{^u$}      { set isOpen u }
				{^/u$}     { set isClose u }
				{^span\s}  { set isOpen span }
				{^/span$}  { set isClose span }
			}
			if {$isOpen ne -1} {
				if {$buf ne ""} { lappend runs [list [unescapeText_ $buf] $style]; set buf "" }
				lappend stack $style
				set add [list 0 0 0 "" "" ""]
				switch -- $isOpen {
					b    { set add [list 1 0 0 "" "" ""] }
					i    { set add [list 0 1 0 "" "" ""] }
					u    { set add [list 0 0 1 "" "" ""] }
					span { set add [tagToStyle_ $tag] }
				}
				set style [styleMerge_ $style $add]
			} elseif {$isClose ne -1} {
				if {$buf ne ""} { lappend runs [list [unescapeText_ $buf] $style]; set buf "" }
				if {[llength $stack] > 0} {
					set style [lindex $stack end]
					set stack [lrange $stack 0 end-1]
				}
			} else {
				append buf "<$tag>"
			}
		}
		if {$buf ne ""} { lappend runs [list [unescapeText_ $buf] $style] }
		return $runs
	}

	proc styleFont_ {style} {
		variable fontCache_
		variable styleIds_
		lassign $style b i u color family size
		if {$family eq ""} { set family [font actual font_Regular -family] }
		if {$size eq ""} { set size [font actual font_Regular -size] }
		set weight normal
		if {$b} { set weight bold }
		set slant roman
		if {$i} { set slant italic }
		set fkey [join [list $family $size $weight $slant] \x1F]
		if {![info exists fontCache_($fkey)]} {
			set fname "commenteditorfont_[incr styleIds_]"
			font create $fname -family $family -size $size -weight $weight -slant $slant
			set fontCache_($fkey) $fname
		}
		return $fontCache_($fkey)
	}

	proc tagForStyle_ {style} {
		variable idByStyle_
		variable styleById_
		variable styleIds_
		set key [join $style \x1F]
		if {![info exists idByStyle_($key)]} {
			set id [incr styleIds_]
			set idByStyle_($key) $id
			set styleById_($id) $style
		}
		return "st$idByStyle_($key)"
	}

	proc ensureTag_ {t style} {
		set tag [tagForStyle_ $style]
		lassign $style b i u color family size
		$t tag configure $tag -font [styleFont_ $style]
		if {$color ne ""} { $t tag configure $tag -foreground $color }
		if {$u} { $t tag configure $tag -underline 1 }
		return $tag
	}

	proc styleAt_ {t index} {
		variable styleById_
		foreach tag [$t tag names $index] {
			if {[string match "st*" $tag]} {
				set id [string range $tag 2 end]
				if {[info exists styleById_($id)]} { return $styleById_($id) }
			}
		}
		return [defaultStyle_]
	}

	proc serializeComment_ {t} {
		set out ""
		set cur [defaultStyle_]
		set started 0
		foreach {k v index} [$t dump -text 1.0 end-1c] {
			if {$k ne "text"} { continue }
			set st [styleAt_ $t $index]
			if {!$started} {
				append out [openTags_ $st]
				set cur $st
				set started 1
			} elseif {$st ne $cur} {
				append out [closeTags_ $cur]
				append out [openTags_ $st]
				set cur $st
			}
			append out [escapeText_ $v]
		}
		if {$started} { append out [closeTags_ $cur] }
		return $out
	}

	proc renderComment_ {t markup} {
		variable renderInProgress_
		set renderInProgress_ 1
		$t configure -state normal
		$t delete 1.0 end
		foreach run [parseMarkup_ $markup] {
			lassign $run text style
			$t insert end $text [list [ensureTag_ $t $style]]
		}
		$t edit modified false
		set renderInProgress_ 0
	}

	proc getSelection_ {t} {
		if {[catch {set s [$t tag ranges sel]}]} { return "" }
		if {[llength $s] != 2} { return "" }
		set start [lindex $s 0]
		set end [lindex $s 1]
		if {[$t compare $start == $end]} { return "" }
		return [list $start $end]
	}

	proc selectionHasAttr_ {t start end dim} {
		foreach {k v index} [$t dump -text $start $end] {
			if {$k ne "text"} { continue }
			if {![styleGet_ [styleAt_ $t $index] $dim]} { return 0 }
		}
		return 1
	}

	proc applyStyleAttr_ {t start end dim value} {
		foreach {k v index} [$t dump -text $start $end] {
			if {$k ne "text"} { continue }
			set newst [styleSetAttr_ [styleAt_ $t $index] $dim $value]
			set e [$t index "$index + [string length $v] chars"]
			foreach tag [$t tag names $index] {
				if {[string match "st*" $tag]} { $t tag remove $tag $index $e }
			}
			$t tag add [ensureTag_ $t $newst] $index $e
		}
		$t edit modified true
		storeComment_
	}

	proc toggleStyle_ {dim} {
		variable w_
		variable pendingStyle_
		set t $w_.cf.txtframe.text
		set sel [getSelection_ $t]
		if {$sel eq ""} {
			set pendingStyle_ [styleSetAttr_ $pendingStyle_ $dim [expr {! [styleGet_ $pendingStyle_ $dim]}]]
			return
		}
		lassign $sel start end
		set val [expr {! [selectionHasAttr_ $t $start $end $dim]}]
		applyStyleAttr_ $t $start $end $dim $val
		set pendingStyle_ [styleAt_ $t $start]
	}

	proc setStyleDim_ {dim value} {
		variable w_
		variable pendingStyle_
		set t $w_.cf.txtframe.text
		set sel [getSelection_ $t]
		if {$sel eq ""} {
			set pendingStyle_ [styleSetAttr_ $pendingStyle_ $dim $value]
			return
		}
		lassign $sel start end
		applyStyleAttr_ $t $start $end $dim $value
		set pendingStyle_ [styleAt_ $t $start]
	}

	proc removeFormatting_ {} {
		variable w_
		variable pendingStyle_
		set t $w_.cf.txtframe.text
		set def [defaultStyle_]
		set sel [getSelection_ $t]
		if {$sel eq ""} {
			set pendingStyle_ $def
			return
		}
		lassign $sel start end
		foreach {k v index} [$t dump -text $start $end] {
			if {$k ne "text"} { continue }
			set e [$t index "$index + [string length $v] chars"]
			foreach tag [$t tag names $index] {
				if {[string match "st*" $tag]} { $t tag remove $tag $index $e }
			}
		}
		$t edit modified true
		storeComment_
		set pendingStyle_ $def
	}

	# A 16x16 square of the colour, with a thin border so white and yellow
	# still show against the menu. The same squares the board's marker picker
	# offers, so the two palettes look alike.
	proc colorSwatchImage_ {color} {
		set name "cswatch[regsub -all {[^A-Za-z0-9]} $color {}]"
		if {![catch {image type $name}]} { return $name }
		image create photo $name -width 16 -height 16
		$name put "#7f7f7f" -to 0 0 16 16
		if {[catch {$name put $color -to 1 1 15 15}]} {
			$name put "#7f7f7f" -to 1 1 15 15
		}
		return $name
	}

	proc chooseColor_ {} {
		variable w_
		set t $w_.cf.txtframe.text
		set m $t.colormenu
		# Rebuild it on every use: the palette follows the annotation format
		# setting, which the user may have changed since the last time.
		if {[winfo exists $m]} { destroy $m }
		menu $m -tearoff 0
		set colors [::utils::annotationColors]
		# Two columns of squares keep the chooser compact; Tk fills a menu
		# column top to bottom, so the break goes on the first entry of the
		# second column.
		set rows [expr {([llength $colors] + 1) / 2}]
		set i 0
		foreach color $colors {
			set value [::utils::annotationColorValue $color]
			if {$value eq ""} { set value $color }
			set opts [list \
				-image [colorSwatchImage_ $color] \
				-command "::windows::commenteditor::setStyleDim_ color $value"]
			if {$i == $rows} { lappend opts -columnbreak 1 }
			$m add command {*}$opts
			incr i
		}
		$m add separator
		$m add command -label "[tr CustomColor]" -command "::windows::commenteditor::chooseCustomColor_"
		tk_popup $m [winfo pointerx $t] [winfo pointery $t]
	}

	# A tag for one colour. The Info Bar under the board is a plain text
	# widget, not htext, so each colour a comment runs in needs its own tag.
	# A colour Tk rejects returns "" so the caller can use the default.
	proc colorTagFor_ {t color} {
		variable colorTags_
		variable colorTagIds_
		set key [list $t $color]
		# A widget path can be recreated (the Comment Window is), so do not
		# trust a cached name that no longer exists on this widget.
		if {![info exists colorTags_($key)] ||
				[lsearch -exact [$t tag names] $colorTags_($key)] < 0} {
			set tag "commentcolor_[incr colorTagIds_]"
			if {[catch {$t tag configure $tag -foreground $color}]} {
				catch { $t tag delete $tag }
				return ""
			}
			set colorTags_($key) $tag
		}
		return $colorTags_($key)
	}

	# Drop colour tags for this widget that no text uses any more. The Info
	# Bar outlives the comments shown in it, so without this browsing through
	# many custom colours would leave one tag behind for each.
	proc pruneColorTags_ {t} {
		variable colorTags_
		foreach key [array names colorTags_] {
			if {[lindex $key 0] ne $t} { continue }
			set tag $colorTags_($key)
			if {[catch {$t tag ranges $tag} ranges] || [llength $ranges] == 0} {
				catch { $t tag delete $tag }
				unset colorTags_($key)
			}
		}
	}

	# Insert comment markup into a plain text widget: the runs the editor
	# shows, coloured as there, and no tags on screen. Text without a span
	# takes defaultColor (the reader's own comment colour). extraTags are
	# added to every run so a caller can keep a click binding on the whole
	# comment.
	proc insertMarkup_ {t markup defaultColor {extraTags {}}} {
		foreach run [parseMarkup_ $markup] {
			lassign $run text style
			set color [styleGet_ $style color]
			if {$color eq ""} { set color $defaultColor }
			set colorTag ""
			if {$color ne ""} { set colorTag [colorTagFor_ $t $color] }
			# A span colour Tk rejects falls back to the default, as an
			# uncoloured run does.
			if {$colorTag eq "" && $defaultColor ne "" && $color ne $defaultColor} {
				set colorTag [colorTagFor_ $t $defaultColor]
			}
			set tags $extraTags
			if {$colorTag ne ""} { lappend tags $colorTag }
			$t insert end $text $tags
		}
		pruneColorTags_ $t
	}

	proc chooseCustomColor_ {} {
		variable w_
		variable pendingStyle_
		set t $w_.cf.txtframe.text
		set sel [getSelection_ $t]
		if {$sel eq ""} { set init [styleGet_ $pendingStyle_ color] } else { set init [styleGet_ [styleAt_ $t [lindex $sel 0]] color] }
		if {$init eq ""} { set init "#000000" }
		set color [tk_chooseColor -title "scidCommunity" -initialcolor $init -parent $w_]
		if {$color eq ""} { return }
		setStyleDim_ color $color
	}

	# The colour text without a span shows in. It is the same
	# ::pgnColor(Comment) the PGN window uses, so the two views agree, and it is
	# the setting that is already saved in the options file. Generated comments
	# carry their own span (::commentcolors), so this is the reader's own colour.
	proc chooseDefaultColor_ {} {
		variable w_
		set init ""
		catch { set init $::pgnColor(Comment) }
		if {$init eq ""} { set init "#008b00" }
		set color [tk_chooseColor -title "scidCommunity" -initialcolor $init -parent $w_]
		if {$color eq ""} { return }
		set ::pgnColor(Comment) $color
		applyDefaultColor_
		# Every view of a comment follows the reader's colour: the PGN
		# window, the Game Info panel and the Info Bar under the board.
		if {[llength [info commands ::pgn::ResetColors]]} { catch { ::pgn::ResetColors } }
		if {[llength [info commands ::htext::setCommentColor]]} { catch { ::htext::setCommentColor } }
		if {[llength [info commands updateStatusBar]]} { catch { updateStatusBar } }
	}

	proc applyDefaultColor_ {} {
		variable w_
		if {![winfo exists $w_.cf.txtframe.text]} { return }
		set color ""
		catch { set color $::pgnColor(Comment) }
		if {$color eq ""} {
			catch { set color [ttk::style lookup Treeview -foreground] }
		}
		catch { $w_.cf.txtframe.text configure -foreground $color }
		# The text widget's own <<ThemeChanged>> handler (applyThemeStyle) puts
		# the theme's foreground back. Run after it, and re-attach because that
		# handler rebinds itself with a plain bind on every theme change.
		set script [bind $w_.cf.txtframe.text <<ThemeChanged>>]
		if {[string first "::windows::commenteditor::applyDefaultColor_" $script] < 0} {
			if {$script eq ""} {
				bind $w_.cf.txtframe.text <<ThemeChanged>> \
					::windows::commenteditor::applyDefaultColor_
			} else {
				bind $w_.cf.txtframe.text <<ThemeChanged>> \
					"$script; ::windows::commenteditor::applyDefaultColor_"
			}
		}
	}

	proc chooseFont_ {} {
		variable w_
		variable pendingStyle_
		variable fontFamilyDlg_
		variable fontSizeDlg_
		set t $w_.cf.txtframe.text
		set sel [getSelection_ $t]
		if {$sel eq ""} { set st $pendingStyle_ } else { set st [styleAt_ $t [lindex $sel 0]] }
		set fontFamilyDlg_ [styleGet_ $st family]
		set fontSizeDlg_ [styleGet_ $st size]
		if {$fontFamilyDlg_ eq ""} { set fontFamilyDlg_ [font actual font_Regular -family] }
		if {$fontSizeDlg_ eq ""} { set fontSizeDlg_ [font actual font_Regular -size] }
		set dlg .commentFontDlg
		if {[winfo exists $dlg]} { destroy $dlg }
		toplevel $dlg
		wm title $dlg "[tr CommentFont]"
		wm transient $dlg $w_
		ttk::frame $dlg.f -padding 8
		ttk::label $dlg.f.lf -text "[tr Family]"
		ttk::combobox $dlg.f.ef -width 24 -textvariable ::windows::commenteditor::fontFamilyDlg_ \
			-values [lsort [font families]]
		ttk::label $dlg.f.ls -text "[tr Size]"
		ttk::entry $dlg.f.es -width 6 -textvariable ::windows::commenteditor::fontSizeDlg_
		ttk::frame $dlg.b
		ttk::button $dlg.b.ok -text [tr OK] -command "::windows::commenteditor::applyFont_ $dlg"
		ttk::button $dlg.b.cancel -text [tr Cancel] -command "destroy $dlg"
		grid $dlg.f.lf -row 0 -column 0 -sticky w
		grid $dlg.f.ef -row 0 -column 1 -sticky w
		grid $dlg.f.ls -row 1 -column 0 -sticky w -pady {5 0}
		grid $dlg.f.es -row 1 -column 1 -sticky w -pady {5 0}
		grid $dlg.f -sticky nsew
		grid $dlg.b.ok $dlg.b.cancel -padx 4
		grid $dlg.b -pady {8 0}
		setWinLocation $dlg
		after idle [list focus $dlg.f.ef]
	}

	proc applyFont_ {dlg} {
		variable fontFamilyDlg_
		variable fontSizeDlg_
		if {![string is integer -strict $fontSizeDlg_] || $fontSizeDlg_ <= 0} {
			tk_messageBox -parent $dlg -icon warning -type ok -title "scidCommunity" -message "[tr FontSizeWarning]"
			return
		}
		destroy $dlg
		setStyleDim_ family $fontFamilyDlg_
		setStyleDim_ size $fontSizeDlg_
	}

	proc showFormatMenu_ {t} {
		set m $t.formatmenu
		if {![winfo exists $m]} {
			menu $m -tearoff 0
			$m add command -label "[tr Bold]" -accelerator "Ctrl+B" -command "::windows::commenteditor::toggleStyle_ b"
			$m add command -label "[tr Italic]" -accelerator "Ctrl+I" -command "::windows::commenteditor::toggleStyle_ i"
			$m add command -label "[tr Underline]" -accelerator "Ctrl+U" -command "::windows::commenteditor::toggleStyle_ u"
			$m add separator
			$m add command -label "[tr TextColor]" -accelerator "Ctrl+R" -command "::windows::commenteditor::chooseColor_"
			$m add command -label "[tr CommentDefaultColor]" -command "::windows::commenteditor::chooseDefaultColor_"
			$m add command -label "[tr CommentFont]" -accelerator "Ctrl+F" -command "::windows::commenteditor::chooseFont_"
			$m add separator
			$m add command -label "[tr RemoveFormatting]" -command "::windows::commenteditor::removeFormatting_"
		}
		tk_popup $m [winfo pointerx $t] [winfo pointery $t]
	}

	proc onTypeStart_ {t char} {
		variable typingStart_
		variable typingPending_
		set typingPending_ 0
		if {$char ne ""} {
			set typingStart_ [$t index insert]
			# Typing over a selection replaces it: the new text starts where it began.
			if {[$t tag ranges sel] ne "" && [$t compare sel.first <= insert]
			    && [$t compare sel.last >= insert]} {
				set typingStart_ [$t index sel.first]
			}
			set typingPending_ 1
		}
	}

	# The widget that had the keyboard focus before the editor took it, so
	# that Esc can give it back (see leave_).
	variable prevFocus_ ""

	proc isInside_ {win} {
		variable w_
		return [expr {$win eq $w_ || [string match "$w_.*" $win]}]
	}

	# Called whenever the editor is about to take the focus. A focus already
	# inside the editor is not remembered: Esc must leave the window, not
	# move inside it.
	proc rememberFocus_ {} {
		variable prevFocus_
		set f [focus]
		if {$f ne "" && ![isInside_ $f]} {
			set prevFocus_ $f
		}
	}

	# Puts the cursor in the comment with the whole text selected, so typing
	# replaces an old comment and Right (cursor at the end) appends to it.
	proc focusComment_ {} {
		variable w_
		set t $w_.cf.txtframe.text
		focus $t
		$t tag remove sel 1.0 end
		$t tag add sel 1.0 end-1c
		$t mark set insert end-1c
		$t see insert
	}

	# Esc in the comment text (or the symbols field): store what was typed,
	# tell the other windows now instead of after the typing delay, and give
	# the focus back to the widget that had it, so the arrow keys move
	# through the game again. The window stays open. A widget whose docked
	# tab the editor covered (the PGN window shares a notebook with it in
	# the default layout) has its tab shown again. When that widget is gone
	# or cannot be shown, the board gets the focus.
	proc leave_ {} {
		variable prevFocus_
		storeComment_
		set target $prevFocus_
		if {$target ne "" && [winfo exists $target] && ![isInside_ $target]} {
			# Also when the target is mapped: an undocked game window the
			# editor covers is viewable but behind it, and focus alone does
			# not raise it.
			if {[catch { ::win::makeVisible $target }]} {
				catch { raise [winfo toplevel $target] }
			}
			update idletasks
		}
		if {$target eq "" || ![winfo exists $target] || ![winfo viewable $target]
		    || [isInside_ $target]} {
			set target .
			if {[winfo exists .main] && [winfo viewable .main]} {
				set target .main
			}
		}
		focus $target
		# Last: the "update idletasks" above would run it at once, and the
		# focus would wait for the notation to be rebuilt.
		notify_ idle
	}

	proc markupToHtml {comment} {
		set out ""
		foreach run [parseMarkup_ $comment] {
			lassign $run text style
			append out [openTags_ $style]
			append out [string map {"\n" "<br />"} [::html::html_entities $text]]
			append out [closeTags_ $style]
		}
		return $out
	}
}

proc ::windows::commenteditor::createWin { {focus_if_exists 1} } {
	variable w_

	if {! [::win::createWindow $w_ [tr {WindowsComment}] 530x220]} {
		if { $focus_if_exists } {
			rememberFocus_
			::win::makeVisible $w_
			focusComment_
		} else {
			::win::closeWindow $w_
		}
		return
	}
	rememberFocus_

	# NAGs frame:
	ttk::frame $w_.nf
	ttk::label $w_.nf.label -font font_Bold -text [tr AnnotationSymbols]
	ttk::button $w_.nf.clear -text [tr Clear] -command "::windows::commenteditor::clearNAGs_"
	ttk::entry $w_.nf.text
	ttk::frame $w_.nf.b
	# One row per kind of mark: the move, who stands better, the rest. Each
	# mark is its label, the token ::addNag stores and the tooltip key. The
	# glyphs are the ones src/nagtext.h gives the PGN window, as escapes: the
	# harnesses source this file in the system encoding.
	set i 0
	set row 0
	foreach marks [subst -nocommands -novariables {
		{
			!! !! ExcellentMove
			! ! GoodMove
			!? !? InterestingMove
			?! ?! DubiousMove
			? ? PoorMove
			?? ?? Blunder
			\u25A1 $8 OnlyMove
			\u2313 $142 BetterIs
			< $143 WorseMove
		} {
			+- +- WhiteDecisiveAdvantage
			+/- +/- WhiteClearAdvantage
			+= += WhiteSlightAdvantage
			=+ =+ BlackSlightAdvantage
			-/+ -/+ BlackClearAdvantage
			-+ -+ BlackDecisiveAdvantage
			= = Equality
			\u21B9 $12 ActiveEquality
			~ ~ Unclear
		} {
			\u2191 $36 WhiteInitiative
			\u2193 $37 BlackInitiative
			\u2192 $40 WhiteAttack
			\u2190 $41 BlackAttack
			R $144 EquivalentMove
			N N Novelty
			D D Diagram
		}
	}] {
		set col 0
		foreach {label nag description} $marks {
			# The themes pad a button 6px a side; a 3-character symbol needs less.
			ttk::button $w_.nf.b.b$i -text $label -width 3 -padding {2 2} -command [list ::addNag $nag]
			::utils::tooltip::Set $w_.nf.b.b$i [tr $description]
			grid $w_.nf.b.b$i -column $col -row $row -padx 1 -pady 1
			incr i
			incr col
		}
		incr row
	}
	grid columnconfig $w_.nf 0 -weight 1
	grid columnconfig $w_.nf 2 -weight 1
	grid $w_.nf.label $w_.nf.clear x -sticky nsew
	grid $w_.nf.text -sticky nsew -columnspan 3
	grid $w_.nf.b -sticky nsew -columnspan 2 -row 2 -column 0

	# Time Entry frame:
	ttk::labelframe $w_.nf.time -text "Time Entry" -padding 5
	ttk::label $w_.nf.time.lh -text "H"
	ttk::entry $w_.nf.time.eh -width 3 -textvariable ::windows::commenteditor::timeH
	ttk::label $w_.nf.time.lm -text "M"
	ttk::entry $w_.nf.time.em -width 3 -textvariable ::windows::commenteditor::timeM
	ttk::label $w_.nf.time.ls -text "S"
	ttk::entry $w_.nf.time.es -width 3 -textvariable ::windows::commenteditor::timeS
	
	ttk::label $w_.nf.time.lt -text "Total minutes"
	ttk::entry $w_.nf.time.et -width 6 -textvariable ::windows::commenteditor::timeTotal

	ttk::button $w_.nf.time.sub -text "Submit" -command "::windows::commenteditor::submitTime_"

	grid $w_.nf.time.lh $w_.nf.time.eh $w_.nf.time.lm $w_.nf.time.em $w_.nf.time.ls $w_.nf.time.es -padx 1 -sticky w
	grid $w_.nf.time.lt -column 0 -row 1 -columnspan 3 -sticky w -pady {5 0}
	grid $w_.nf.time.et -column 3 -row 1 -columnspan 3 -sticky w -pady {5 0}
	grid $w_.nf.time.sub -column 0 -row 2 -columnspan 6 -sticky ew -pady {5 0}

	grid $w_.nf.time -row 2 -column 2 -sticky nsew -padx {5 0}

	bind $w_.nf.time.eh <KeyRelease> "::windows::commenteditor::updateFromHHMMSS_"
	bind $w_.nf.time.em <KeyRelease> "::windows::commenteditor::updateFromHHMMSS_"
	bind $w_.nf.time.es <KeyRelease> "::windows::commenteditor::updateFromHHMMSS_"
	bind $w_.nf.time.et <KeyRelease> "::windows::commenteditor::updateFromTotal_"
	bind $w_.nf.time.eh <Return> "::windows::commenteditor::submitTime_"
	bind $w_.nf.time.em <Return> "::windows::commenteditor::submitTime_"
	bind $w_.nf.time.es <Return> "::windows::commenteditor::submitTime_"
	bind $w_.nf.time.et <Return> "::windows::commenteditor::submitTime_"

	# Comment frame:
	ttk::frame $w_.cf
	ttk::label $w_.cf.label -font font_Bold -text [tr Comment]
	ttk::button $w_.cf.clear -text [tr Clear] -command "::windows::commenteditor::clearComment_"
	ttk::button $w_.cf.format -text [tr Format] -command "::windows::commenteditor::showFormatMenu_ $w_.cf.txtframe.text"
	autoscrollText y $w_.cf.txtframe $w_.cf.txtframe.text Treeview
	$w_.cf.txtframe.text configure -wrap word -state normal
	grid rowconfig $w_.cf 1 -weight 1
	grid columnconfig $w_.cf 0 -weight 1
	grid $w_.cf.label -row 0 -column 0 -sticky w
	grid $w_.cf.clear -row 0 -column 1 -sticky e -padx 2
	grid $w_.cf.format -row 0 -column 2 -sticky e -padx 2
	grid $w_.cf.txtframe -sticky nsew -columnspan 3


	# Arrange frames:
	grid $w_.cf -row 0 -column 0 -columnspan 2 -sticky nsew
	grid $w_.nf -row 1 -column 0 -columnspan 2 -sticky nsew
	grid rowconfig $w_ 0 -weight 1
	grid columnconfig $w_ 0 -weight 1

	# Load current NAGs and comment
	Refresh

	# Add bindings at the end
	bind $w_ <Destroy> "if {\[string equal $w_ %W\]} { set ::windows::commenteditor::isOpen 0; ::windows::commenteditor::notify_ 1 }"
	bind $w_.nf.text <KeyPress>   "::windows::commenteditor::notifyCancel_"
	bind $w_.nf.text <KeyRelease> "::windows::commenteditor::storeNAGs_"
	bind $w_.cf.txtframe.text <KeyPress>   "::windows::commenteditor::notifyCancel_; ::windows::commenteditor::onTypeStart_ %W %A"
	bind $w_.cf.txtframe.text <KeyRelease> "::windows::commenteditor::notify_ 1000"
	bind $w_.cf.txtframe.text <<Modified>> "::windows::commenteditor::storeComment_"

	# <<Modified>> and the key release come through the event queue, where a step
	# or a save can be ahead of them. So store as soon as the key is handled.
	foreach {t store} [list $w_.cf.txtframe.text storeComment_ $w_.nf.text storeNAGs_] {
		bindtags $t [linsert [bindtags $t] 2 $store]
		bind $store <KeyPress> ::windows::commenteditor::$store
	}
	bind storeComment_ <<PasteSelection>> ::windows::commenteditor::storeComment_
	bind $w_ <<NotifyNewGame>> { set ::windows::commenteditor::shownAt_ "" }

	bind $w_.cf.txtframe.text <Control-b> "::windows::commenteditor::toggleStyle_ b; break"
	bind $w_.cf.txtframe.text <Control-i> "::windows::commenteditor::toggleStyle_ i; break"
	bind $w_.cf.txtframe.text <Control-u> "::windows::commenteditor::toggleStyle_ u; break"
	bind $w_.cf.txtframe.text <Control-r> "::windows::commenteditor::chooseColor_; break"
	bind $w_.cf.txtframe.text <Control-f> "::windows::commenteditor::chooseFont_; break"
	# Ctrl+E is "go to the comment" (keyboard.tcl). While typing here the
	# reader is already there, so the key does nothing: it neither reaches
	# the main window's binding nor the Text class's move to the end of line.
	bind $w_.cf.txtframe.text <Control-e> "break"
	bind $w_.cf.txtframe.text <Escape> "::windows::commenteditor::leave_; break"
	bind $w_.nf.text <Escape> "::windows::commenteditor::leave_; break"

	set ::windows::commenteditor::isOpen 1
	$w_.cf.txtframe.text edit modified false
	after idle ::windows::commenteditor::focusComment_
}

# Gets the comment and NAGs for the current position and updates the
# corresponding widgets.
# Disables NAGs widgets if at vstart (NAGs cannot be inserted before moves).
proc ::windows::commenteditor::Refresh {} {
	variable w_
	if {![winfo exists $w_]} { return }

	::windows::commenteditor::storeComment_
	variable shownAt_ [::windows::commenteditor::where_]

	::windows::commenteditor::notifyCancel_
	variable needNotify_
	if {$needNotify_} {
		# A step came before the other windows were told of the last comment
		# or symbol. It is in the game, but the PGN window does not show it.
		set needNotify_ 0
		after idle ::notify::privGameTextChanged
	}
	variable undoNAGs_ 1
	variable undoComment_ 1
	variable pendingStyle_

	set pendingStyle_ [::windows::commenteditor::defaultStyle_]
	# Text without a span shows in the reader's own comment colour, the same
	# one the PGN window paints, so the two views agree.
	::windows::commenteditor::applyDefaultColor_

	set comment [sc_pos getComment]
	if {$comment != [::windows::commenteditor::serializeComment_ $w_.cf.txtframe.text]} {
		# Ctrl+E / double click select the whole comment so typing replaces
		# it. A re-render (another move's comment, or an imported comment
		# that serializes differently) deletes that selection: restore it.
		set t $w_.cf.txtframe.text
		set reselect [expr {[focus] eq $t && [$t tag ranges sel] eq
			[list [$t index 1.0] [$t index end-1c]]}]
		::windows::commenteditor::renderComment_ $t $comment
		if {$reselect} {
			$t tag add sel 1.0 end-1c
			$t mark set insert end-1c
			$t see insert
		}
	}
	$w_.cf.txtframe.text edit modified false

	set nag [sc_pos getNags]
	$w_.nf.text configure -state normal
	$w_.nf.text delete 0 end
	if {$nag != "0"} {
		$w_.nf.text insert end $nag
	}
	# if at vstart, disable NAG codes and reset clock
	if {[sc_pos isAt vstart]} {
		set state "disabled"
		set ::windows::commenteditor::prevSecs(white) 360001
		set ::windows::commenteditor::prevSecs(black) 360001
		set ::windows::commenteditor::lastTime(white) {0 10 0 10}
		set ::windows::commenteditor::lastTime(black) {0 10 0 10}
		set ::windows::commenteditor::timeH 0
		set ::windows::commenteditor::timeM 10
		set ::windows::commenteditor::timeS 0
		set ::windows::commenteditor::timeTotal 10
	} else	{
		set state "normal"
		# Determine which player just moved
		set side [sc_pos side]
		if {$side eq "black"} { set p "white" } else { set p "black" }
		lassign $::windows::commenteditor::lastTime($p) ::windows::commenteditor::timeH ::windows::commenteditor::timeM ::windows::commenteditor::timeS ::windows::commenteditor::timeTotal
	}
	# Only touch a widget whose state actually changes. A ttk button re-resolves
	# its style (and redraws) on every -state assignment, so re-applying the same
	# state to the 18 NAG buttons cost ~130ms of idle work per position change:
	# that was the lag when stepping through a game. Stepping inside a game keeps
	# the state constant, so this loop now costs nothing until vstart/end.
	foreach w [concat [list $w_.nf.clear $w_.nf.text] [winfo children $w_.nf.b]] {
		if {[catch {$w cget -state} cur] || $cur ne $state} {
			$w configure -state $state
		}
	}
}

proc makeCommentWin {{toggle ""}} {
	::windows::commenteditor::createWin [string compare "$toggle" "toggle"]
}
