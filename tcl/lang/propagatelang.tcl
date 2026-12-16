#!/usr/bin/tclsh
###
### propagatelang.tcl
###

# (C) Pascal Georges 2007
#
# This is an utility script that helps adding keywords to each language file
# 1. It is supposed that language files are synchronized before running this script
# 2. The english file is compared to others and if tokens are in the english file and not in others
# it will added at the right place. The result is output to args.new
# Usage : "propagatelang.tcl francais" : will synchronize francais.tcl to english.tcl and send the output to francais.new
#              or "propagatelang.tcl" for all files
# a "TODO translate me" is appended at each line needing it

array set encodings {
  danish utf-8
  czech utf-8
  deutsch utf-8
  francais utf-8
  hungary utf-8
  italian utf-8
  chinese utf-8
  nederlan utf-8
  norsk utf-8
  polish utf-8
  portbr utf-8
  russian utf-8
  spanish utf-8
  swedish utf-8
  catalan utf-8
  suomi utf-8
  greek utf-8
  turkish utf-8
  SerbCyr utf-8
  japanese utf-8
  romanian utf-8
  hebrew utf-8
  swahili utf-8
  hindi utf-8
  ukrainian utf-8
  bengali utf-8
  korean utf-8
  bulgarian utf-8
}

array set codes {
  danish d
  czech C
  deutsch D
  francais F
  hungary H
  italian I
  chinese M
  nederlan N
  norsk O
  polish P
  portbr B
  russian R
  spanish S
  swedish W
  catalan K
  suomi U
  greek G
  turkish T
  SerbCyr J
  japanese A
  romanian L
  hebrew V
  swahili Z
  hindi h
  ukrainian Q
  bengali b
  korean k
  bulgarian g
}

set languages {danish czech deutsch francais hungary italian chinese nederlan norsk polish
  portbr spanish swedish russian catalan suomi greek turkish SerbCyr
  japanese romanian hebrew swahili hindi ukrainian bengali korean bulgarian
}
# serbian.tcl is intentionally not in this list: Google Translate does not
# provide Serbian written in the Latin alphabet, so it cannot be maintained
# through the machine-translation pipeline.

################################################################################
proc checkfile {code langfile enc} {
  # Read this language file and the english file:

  set f [open english.tcl r]
  set data [read $f]
  close $f
  set englishData [split $data "\n"]
  set englishNames {}

  set f [open $langfile.tcl r]
  fconfigure $f -encoding $enc
  set data [read $f]
  close $f
  set langData [split $data "\n"]
  set langNames {}

  foreach line $langData {
    set fields [split [string trimleft $line]]
    set command [lindex $fields 0]
    set lang [lindex $fields 1]
    set name [lindex $fields 2]
    if {$lang == $code  &&  ($command == "menuText" || $command == "translate" || $command == "helpMsg")} {
      lappend langNames $command:$name
    } else  {
      lappend langNames $line
    }
  }

  # Refuse a language file that is not a translation of english.tcl as it
  # stands. When almost no English key is found, every entry would be added
  # as a TODO above the file's header and the whole file appended below
  # (czech.tcl on 2026-12-11); an entry above "proc setLanguage_" is what that
  # leaves behind. The file is left untouched either way.
  set total 0
  set found 0
  foreach line $englishData {
    set fields [split [string trimleft $line]]
    set command [lindex $fields 0]
    if {[lindex $fields 1] == "E" && ($command == "menuText" || $command == "translate" || $command == "helpMsg")} {
      incr total
      if {[lsearch -exact $langNames $command:[lindex $fields 2]] >= 0} { incr found }
    }
  }
  if {$found * 2 < $total} {
    puts "ERROR: $langfile.tcl has only $found of the $total English keys; not changed."
    puts "       Restore it from git before running this script again."
    return
  }
  foreach line $langData {
    if {[string match "proc setLanguage_*" $line]} { break }
    if {[regexp {^(menuText|translate|helpMsg) } $line]} {
      puts "ERROR: $langfile.tcl has entries above its proc setLanguage_ line\
            ($line); not changed."
      puts "       Restore it from git before running this script again."
      return
    }
  }

  set fnew [open $langfile.tcl w]
  fconfigure $fnew -encoding $enc

  set lastLine -1
  set i 0
  while {$i < [llength $englishData]} {
    set line [lindex $englishData $i]
    set fields [split [string trimleft $line]]
    set command [lindex $fields 0]
    set lang [lindex $fields 1]
    set name [lindex $fields 2]

    if {$lang == "E"  &&  ($command == "menuText" || $command == "translate" || $command == "helpMsg")} {
      set lineCount [lsearch -exact $langNames $command:$name]
      if { $lineCount < 0} {
        # Missing translation - need to copy all lines of the English entry
        puts $fnew  "# ====== TODO To be translated ======"
        puts $fnew [regsub " E " $line " $code "]
        
        # Check if this is a multi-line entry by counting braces
        set braceCount 0
        foreach char [split $line ""] {
          if {$char eq "\{"} { incr braceCount }
          if {$char eq "\}"} { incr braceCount -1 }
        }
        
        # Also check for continuation with backslash
        set hasBackslash [string match "*\\\\" [string trimright $line]]
        
        # Continue reading lines until braces are balanced and no trailing backslash
        while {($braceCount > 0 || $hasBackslash) && $i + 1 < [llength $englishData]} {
          incr i
          set line [lindex $englishData $i]
          puts $fnew [regsub " E " $line " $code "]
          
          foreach char [split $line ""] {
            if {$char eq "\{"} { incr braceCount }
            if {$char eq "\}"} { incr braceCount -1 }
          }
          set hasBackslash [string match "*\\\\" [string trimright $line]]
        }
      } elseif {$lastLine >= $lineCount} {
          puts "WARNING: $name found in a wrong position"
      } else {
        foreach l [lrange $langData [ expr $lastLine + 1 ] $lineCount] {
          puts $fnew $l
        }

        # in case of a \\ at the end of the last line
        if {[string index $l end] == "\\"} {
          incr lineCount
          puts $fnew [lindex $langData $lineCount]
        }
        set lastLine $lineCount
      }
    }
    incr i
  }

  set remainingLines [lrange $langData [ expr $lastLine + 1 ] end]
  # Exclude empty final sentinel if source file already ends with newline
  if {[llength $remainingLines] > 0 && [lindex $remainingLines end] eq ""} {
    set remainingLines [lrange $remainingLines 0 end-1]
  }
  foreach l $remainingLines {
    puts $fnew $l
  }
  close $fnew
}
################################################################################

if {[llength $argv] == 0} { set argv $languages }

foreach language $argv {
  if {[info exists codes($language)]} {
    checkfile $codes($language) $language $encodings($language)
  } else {
    puts "No such language file: $language"
  }
}

# end of file
