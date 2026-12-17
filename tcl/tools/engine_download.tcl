# Copyright (C) 2026 scidCommunity contributors
# SPDX-License-Identifier: GPL-2.0-or-later

########################################################################
# engine_download.tcl: Download and register local & cloud chess engines
#
# Local engines (all Free & Open-Source / FOSS):
#   * Stockfish (official GitHub releases, Linux / Windows / macOS)
#   * Reckless (GitHub releases, Linux / Windows / macOS)
#   * PlentyChess (GitHub releases, Linux / Windows / macOS arm64)
#   * pawnocchio (GitHub releases, Linux / Windows / macOS)
#   * Obsidian (GitHub releases, Windows x86_64)
#   * Gaia (GitHub releases, Linux / Windows / macOS arm64)
#   * Viridithas (GitHub releases, Linux / Windows / macOS arm64)
#   * Caissa (GitHub releases, Windows x86_64)
#   * Berserk (GitHub releases, Windows x86_64)
#   * Leela Chess Zero (Lc0 + neural net weights via Lucas Chess R, Linux / Windows)
#   * Maia Chess (human-like neural weights + Lc0 via Lucas Chess R, Linux / Windows)
#   * Fairy-Stockfish (GitHub releases, Linux / Windows x86_64 chess variants)
#
# Cloud engines (UCI = 3 / cloud protocol):
#   * Lichess Cloud (cloud://lichess)
#   * ChessDB (cloud://chessdb)
#
# Pure catalog/selection/parsing helpers stay Tk-free for tclsh tests.
########################################################################

namespace eval ::enginedl {
    variable stockfishApi "https://api.github.com/repos/official-stockfish/Stockfish/releases/latest"
    variable stockfishFallbackTag "sf_19"
    variable stockfishFallbackVersion "19"
    variable lucasGithubBase "https://raw.githubusercontent.com/lukasmonk/lucaschessR6/main/bin/OS"
    variable lucasGithubApi "https://api.github.com/repos/lukasmonk/lucaschessR6/contents"
    variable userAgent "scidCommunity-download-manager"
    # How long a just-installed engine has to answer "uciok". The probe returns
    # as soon as it does; the margin is for the first launch of a new binary,
    # which antivirus (Windows Defender) may hold while it scans the file.
    variable probeTimeoutMs 15000

    variable activeJob
    array set activeJob {}
    variable cancelRequested 0
    variable avx2Cache
    array set avx2Cache {}

    # Lucas Chess engine folders already covered by the main Local FOSS catalog
    # (excluded from the "Other (Lucas Chess)" sub-tab to avoid duplicates).
    variable lucasExcludedFolders {stockfish lc0 maia gaia}
}

# ########################################################################
# Release date formatting & chronological sort helpers
# ########################################################################

# Format an ISO release date ("YYYY-MM-DD" or "YYYY") with its relative age,
# e.g. "2026-09-05 (3m)", "2021-09-10 (5y3m)", "2026-12-04 (<1m)", "2011 (15y)".
# Rolling/non-date labels (e.g. "Rolling (Weekly)") are returned unchanged.
proc ::enginedl::formatReleaseAge {isoDate {nowSec ""}} {
    set s [string trim $isoDate]
    if {$s eq ""} { return "" }
    if {$nowSec eq ""} { set nowSec [clock seconds] }
    lassign [clock format $nowSec -format {%Y %m %d}] curYs curMs curDs
    scan $curYs %d curY
    scan $curMs %d curM
    scan $curDs %d curD

    if {[regexp {^(\d{4})-(\d{2})-(\d{2})$} $s -> ys ms ds]} {
        scan $ys %d y
        scan $ms %d m
        scan $ds %d d
        set totalMonths [expr {($curY - $y) * 12 + ($curM - $m)}]
        if {$curD < $d} { incr totalMonths -1 }
        if {$totalMonths <= 0} {
            set age "<1m"
        } elseif {$totalMonths < 12} {
            set age "${totalMonths}m"
        } else {
            set yrs [expr {$totalMonths / 12}]
            set rem [expr {$totalMonths % 12}]
            set age [expr {$rem == 0 ? "${yrs}y" : "${yrs}y${rem}m"}]
        }
        return "$s ($age)"
    }
    if {[regexp {^(\d{4})$} $s -> ys]} {
        scan $ys %d y
        set yrs [expr {$curY - $y}]
        set age [expr {$yrs <= 0 ? "<1y" : "${yrs}y"}]
        return "$s ($age)"
    }
    return $s
}

# Chronological sort key for release dates (YYYY-MM-DD / YYYY / Rolling).
proc ::enginedl::releaseDateSortKey {isoDate} {
    set s [string trim $isoDate]
    if {$s eq ""} { return "0000-00-00" }
    if {[regexp {^\d{4}-\d{2}-\d{2}$} $s]} { return $s }
    if {[regexp {^\d{4}$} $s]} { return "${s}-00-00" }
    if {[string match -nocase "rolling*" $s]} { return "9999-99-99" }
    return "0000-00-00"
}

# ########################################################################
# Platform helpers & asset selection (pure / testable)
# ########################################################################

proc ::enginedl::currentPlatform {} {
    if {[info exists ::windowsOS] && $::windowsOS} {
        return [list windows Windows $::tcl_platform(machine)]
    }
    if {[info exists ::macOS] && $::macOS} {
        return [list unix Darwin $::tcl_platform(machine)]
    }
    return [list $::tcl_platform(platform) $::tcl_platform(os) $::tcl_platform(machine)]
}

# Determine the official Stockfish GitHub release archive filename for a platform.
proc ::enginedl::stockfishAssetName {platform os machine} {
    set m [string tolower $machine]
    if {$platform eq "windows"} {
        if {[string match "*arm64*" $m] || [string match "*aarch64*" $m]} {
            return "stockfish-windows-arm64-universal.zip"
        }
        return "stockfish-windows-x86-64-universal.zip"
    }
    if {$os eq "Darwin"} {
        return "stockfish-macos-universal.tar.gz"
    }
    if {[string match "*arm64*" $m] || [string match "*aarch64*" $m]} {
        return "stockfish-linux-arm64-universal.tar.gz"
    }
    if {[string match "*riscv64*" $m]} {
        return "stockfish-linux-riscv64-universal.tar.gz"
    }
    return "stockfish-linux-x86-64-universal.tar.gz"
}

# Detect AVX2 support on Linux (/proc/cpuinfo), macOS (sysctl), and Windows.
# Results are cached per platform tuple to avoid repeated probes during UI refreshes.
# Returns 0 conservatively when capability cannot be confirmed on Windows/other.
proc ::enginedl::cpuSupportsAvx2 {{platformInfo ""}} {
    variable avx2Cache
    if {$platformInfo eq ""} { set platformInfo [::enginedl::currentPlatform] }
    lassign $platformInfo platform os machine
    set cacheKey "$platform|$os|$machine"
    if {[info exists avx2Cache($cacheKey)]} {
        return $avx2Cache($cacheKey)
    }
    set result 0
    set m [string tolower $machine]
    if {[string match "*arm64*" $m] || [string match "*aarch64*" $m] || [string match "*riscv*" $m]} {
        set result 0
    } elseif {$platform eq "unix" && $os ne "Darwin" && [file readable "/proc/cpuinfo"]} {
        if {![catch {
            set fh [open "/proc/cpuinfo" r]
            set txt [read $fh]
            close $fh
        }]} {
            set result [expr {[regexp -nocase {\mavx2\M} $txt] ? 1 : 0}]
        }
    } elseif {$os eq "Darwin"} {
        if {![catch {exec sysctl -n hw.optional.avx2_0} out]} {
            set result [expr {[string trim $out] eq "1" ? 1 : 0}]
        }
    } elseif {$platform eq "windows"} {
        # Check Windows IsProcessorFeaturePresent(PF_AVX2_INSTRUCTIONS_AVAILABLE = 40)
        # via PowerShell if available; otherwise default conservatively to 0 so
        # non-AVX2 CPUs receive generic/SSE4 builds rather than crashing with SIGILL.
        set ps [::enginedl::resolveTool powershell]
        if {$ps ne ""} {
            set code {Add-Type -Name K -Namespace W -MemberDefinition '[DllImport("kernel32.dll")] public static extern bool IsProcessorFeaturePresent(uint f);'; [W.K]::IsProcessorFeaturePresent(40)}
            if {![catch {exec {*}$ps -NoLogo -NoProfile -Command $code} out]} {
                set result [expr {[string equal -nocase [string trim $out] "True"] ? 1 : 0}]
            }
        }
    }
    set avx2Cache($cacheKey) $result
    return $result
}

# Extract top-level JSON objects inside the "assets": [...] array of a GitHub release.
proc ::enginedl::extractGithubAssets_ {json} {
    set idx [string first {"assets"} $json]
    if {$idx < 0} { return {} }
    set arrStart [string first "\[" $json $idx]
    if {$arrStart < 0} { return {} }

    set assets {}
    set len [string length $json]
    set depth 0
    set inStr 0
    set esc 0
    set objStart -1

    for {set i [expr {$arrStart + 1}]} {$i < $len} {incr i} {
        set ch [string index $json $i]
        if {$inStr} {
            if {$esc} {
                set esc 0
            } elseif {$ch eq "\\"} {
                set esc 1
            } elseif {$ch eq "\""} {
                set inStr 0
            }
            continue
        }
        if {$ch eq "\""} {
            set inStr 1
        } elseif {$ch eq "\{"} {
            if {$depth == 0} { set objStart $i }
            incr depth
        } elseif {$ch eq "\}"} {
            incr depth -1
            if {$depth == 0 && $objStart >= 0} {
                set obj [string range $json $objStart $i]
                set objStart -1
                set url ""
                set size 0
                set name ""
                regexp {"browser_download_url"\s*:\s*"([^"]+)"} $obj -> url
                if {$url eq ""} { continue }
                regexp {"size"\s*:\s*(\d+)} $obj -> size
                if {![regexp {"name"\s*:\s*"([^"]+)"} $obj -> name] || $name eq ""} {
                    set name [file tail $url]
                }
                lappend assets [dict create name $name size $size url $url]
            }
        } elseif {$ch eq "\]" && $depth == 0} {
            break
        }
    }
    return $assets
}

# Parse GitHub /releases/latest JSON for tag_name, name, and first asset matching
# any glob in $patterns (in priority order). Returns dict {tag name asset url size}
# or empty dict if no asset matches.
proc ::enginedl::parseGithubRelease {json patterns} {
    if {$json eq "" || [llength $patterns] == 0} { return {} }
    set tag ""
    set relName ""
    regexp {"tag_name"\s*:\s*"([^"]+)"} $json -> tag
    # Release-level "name" appears before "assets".
    set assetsPos [string first {"assets"} $json]
    set header [expr {$assetsPos > 0 ? [string range $json 0 $assetsPos] : $json}]
    regexp {"name"\s*:\s*"([^"]+)"} $header -> relName

    set assets [::enginedl::extractGithubAssets_ $json]
    foreach pat $patterns {
        foreach a $assets {
            set aname [dict get $a name]
            if {[string match -nocase $pat $aname]} {
                return [dict create \
                    tag $tag \
                    name [expr {$relName ne "" ? $relName : $tag}] \
                    asset $aname \
                    url [dict get $a url] \
                    size [dict get $a size]]
            }
        }
    }
    return {}
}

# Parse GitHub /releases/latest JSON for Stockfish asset name (compat wrapper).
proc ::enginedl::parseStockfishRelease {json assetName} {
    set parsed [::enginedl::parseGithubRelease $json [list $assetName]]
    if {[dict size $parsed] == 0} { return {} }
    if {[dict get $parsed name] eq ""} { dict set parsed name "Stockfish" }
    return $parsed
}

proc ::enginedl::stockfishFallbackUrl {assetName} {
    variable stockfishFallbackTag
    return "https://github.com/official-stockfish/Stockfish/releases/download/$stockfishFallbackTag/$assetName"
}

# ########################################################################
# Catalog definitions
# ########################################################################

# Returns list of dicts describing FOSS local engines for the given platform tuple.
proc ::enginedl::localCatalog {{platformInfo ""} {avx2Override ""}} {
    if {$platformInfo eq ""} { set platformInfo [::enginedl::currentPlatform] }
    lassign $platformInfo platform os machine
    set m [string tolower $machine]
    set isWin [expr {$platform eq "windows"}]
    set isMac [expr {$os eq "Darwin"}]
    set isLinux [expr {!$isWin && !$isMac}]
    set isArm64 [expr {[string match "*arm64*" $m] || [string match "*aarch64*" $m]}]
    set isRiscv64 [string match "*riscv64*" $m]
    set isX64 [expr {[string match "*x86_64*" $m] || [string match "*amd64*" $m] || [string match "*x64*" $m]}]
    if {$avx2Override ne ""} {
        set hasAvx2 [expr {$avx2Override ? 1 : 0}]
    } else {
        set hasAvx2 [::enginedl::cpuSupportsAvx2 $platformInfo]
    }

    set items {}

    # 1. Stockfish (x86_64, arm64, riscv64, macOS; GPL-3.0)
    set sfAvail [expr {$isX64 || $isArm64 || $isMac || $isRiscv64}]
    lappend items [dict create \
        key stockfish \
        installKind stockfish_archive \
        name "Stockfish" \
        version "19 (Latest)" \
        releaseDate "2026-09-05" \
        owner "The Stockfish Project" \
        elo 3635 \
        size "~78 MB" \
        source "GitHub (GPL-3.0)" \
        available $sfAvail \
        website "https://stockfishchess.org/" \
        installDir "stockfish" \
        description [expr {$sfAvail \
            ? "The strongest open-source alpha-beta + NNUE chess engine (GPL-3.0). Downloads the latest official universal release for your platform with embedded NNUE network." \
            : "Official Stockfish prebuilt releases support 64-bit platforms (x86_64, ARM64, RISC-V 64, macOS). Visit stockfishchess.org to build from source for 32-bit hosts."}]]

    # 2. Reckless (Linux x86_64, Windows x86_64, macOS; AGPL-3.0)
    set recklessAvail 0
    set recklessPatterns {}
    set recklessFallback ""
    if {$isLinux && $isX64} {
        set recklessAvail 1
        set recklessPatterns [expr {$hasAvx2 ? {reckless-linux-avx2 reckless-linux-generic} : {reckless-linux-generic}}]
        set recklessFallback "https://github.com/codedeliveryservice/Reckless/releases/download/v0.9.0/[expr {$hasAvx2 ? "reckless-linux-avx2" : "reckless-linux-generic"}]"
    } elseif {$isWin && $isX64} {
        set recklessAvail 1
        set recklessPatterns [expr {$hasAvx2 ? {reckless-windows-avx2.exe reckless-windows-generic.exe} : {reckless-windows-generic.exe}}]
        set recklessFallback "https://github.com/codedeliveryservice/Reckless/releases/download/v0.9.0/[expr {$hasAvx2 ? "reckless-windows-avx2.exe" : "reckless-windows-generic.exe"}]"
    } elseif {$isMac} {
        set recklessAvail 1
        set recklessPatterns {reckless-macos}
        set recklessFallback "https://github.com/codedeliveryservice/Reckless/releases/download/v0.9.0/reckless-macos"
    }
    lappend items [dict create \
        key reckless \
        installKind github_binary \
        ghRepo "codedeliveryservice/Reckless" \
        ghPatterns $recklessPatterns \
        ghFallbackUrl $recklessFallback \
        name "Reckless" \
        version "0.9.0 (Latest)" \
        releaseDate "2026-03-01" \
        owner "Arseniy Surkov" \
        elo 3644 \
        size "~62 MB" \
        source "GitHub (AGPL-3.0)" \
        available $recklessAvail \
        website "https://github.com/codedeliveryservice/Reckless" \
        installDir "reckless" \
        description [expr {$recklessAvail \
            ? "Top-ranked open-source Rust + NNUE chess engine (~3644 CCRL), widely ranked #2 behind Stockfish. Ideal as a primary second-opinion analysis engine." \
            : "Prebuilt Reckless binaries on GitHub support x86_64 Linux/Windows and macOS. Visit the GitHub repository to build from source for this architecture."}]]

    # 3. PlentyChess (Linux x86_64/arm64, Windows x86_64, macOS arm64; GPL-3.0)
    set plentyAvail 0
    set plentyPatterns {}
    set plentyFallback ""
    if {$isLinux && $isX64} {
        set plentyAvail 1
        set plentyPatterns [expr {$hasAvx2 ? {PlentyChess-*-linux-avx2 PlentyChess-*-linux-generic} : {PlentyChess-*-linux-generic}}]
        set plentyFallback "https://github.com/Yoshie2000/PlentyChess/releases/download/b-v8.0.0/[expr {$hasAvx2 ? "PlentyChess-8.0.0-linux-avx2" : "PlentyChess-8.0.0-linux-generic"}]"
    } elseif {$isLinux && $isArm64} {
        set plentyAvail 1
        set plentyPatterns {PlentyChess-*-linux-neon}
        set plentyFallback "https://github.com/Yoshie2000/PlentyChess/releases/download/b-v8.0.0/PlentyChess-8.0.0-linux-neon"
    } elseif {$isWin && $isX64} {
        set plentyAvail 1
        set plentyPatterns [expr {$hasAvx2 ? {PlentyChess-*-windows-avx2.exe PlentyChess-*-windows-generic.exe} : {PlentyChess-*-windows-generic.exe}}]
        set plentyFallback "https://github.com/Yoshie2000/PlentyChess/releases/download/b-v8.0.0/[expr {$hasAvx2 ? "PlentyChess-8.0.0-windows-avx2.exe" : "PlentyChess-8.0.0-windows-generic.exe"}]"
    } elseif {$isMac && $isArm64} {
        set plentyAvail 1
        set plentyPatterns {PlentyChess-*-macos-neon}
        set plentyFallback "https://github.com/Yoshie2000/PlentyChess/releases/download/b-v8.0.0/PlentyChess-8.0.0-macos-neon"
    }
    lappend items [dict create \
        key plentychess \
        installKind github_binary \
        ghRepo "Yoshie2000/PlentyChess" \
        ghPatterns $plentyPatterns \
        ghFallbackUrl $plentyFallback \
        name "PlentyChess" \
        version "8.0.0 (Latest)" \
        releaseDate "2026-06-27" \
        owner "Patrick Leonhardt" \
        elo 3642 \
        size "~51 MB" \
        source "GitHub (GPL-3.0)" \
        available $plentyAvail \
        website "https://github.com/Yoshie2000/PlentyChess" \
        installDir "plentychess" \
        description [expr {$plentyAvail \
            ? "Top-4 open-source C++ engine featuring threat-input NNUE evaluation for sharp tactical vision. Supports Chess960." \
            : "Prebuilt PlentyChess binaries on GitHub support Linux (x86_64/arm64), Windows x86_64, and Apple Silicon macOS. Visit GitHub to build from source."}]]

    # 4. pawnocchio (Linux x86_64/arm64, Windows x86_64/arm64, macOS x86_64/arm64; GPL-3.0)
    set pawnAvail 0
    set pawnPatterns {}
    set pawnFallback ""
    if {$isLinux && $isX64} {
        set pawnAvail 1
        set pawnPatterns [expr {$hasAvx2 ? {pawnocchio-*-linux-x86_64_v3 pawnocchio-*-linux-x86_64_v2 pawnocchio-*-linux-x86_64} : {pawnocchio-*-linux-x86_64}}]
        set pawnFallback "https://github.com/JonathanHallstrom/pawnocchio/releases/download/v2.0.1/[expr {$hasAvx2 ? "pawnocchio-2.0.1-linux-x86_64_v3" : "pawnocchio-2.0.1-linux-x86_64"}]"
    } elseif {$isLinux && $isArm64} {
        set pawnAvail 1
        set pawnPatterns {pawnocchio-*-linux-aarch64}
        set pawnFallback "https://github.com/JonathanHallstrom/pawnocchio/releases/download/v2.0.1/pawnocchio-2.0.1-linux-aarch64"
    } elseif {$isWin && $isX64} {
        set pawnAvail 1
        set pawnPatterns [expr {$hasAvx2 ? {pawnocchio-*-windows-x86_64_v3.exe pawnocchio-*-windows-x86_64.exe} : {pawnocchio-*-windows-x86_64.exe}}]
        set pawnFallback "https://github.com/JonathanHallstrom/pawnocchio/releases/download/v2.0.1/[expr {$hasAvx2 ? "pawnocchio-2.0.1-windows-x86_64_v3.exe" : "pawnocchio-2.0.1-windows-x86_64.exe"}]"
    } elseif {$isWin && $isArm64} {
        set pawnAvail 1
        set pawnPatterns {pawnocchio-*-windows-aarch64.exe}
        set pawnFallback "https://github.com/JonathanHallstrom/pawnocchio/releases/download/v2.0.1/pawnocchio-2.0.1-windows-aarch64.exe"
    } elseif {$isMac && $isArm64} {
        set pawnAvail 1
        set pawnPatterns {pawnocchio-*-macos-aarch64-apple_m1 pawnocchio-*-macos-aarch64*}
        set pawnFallback "https://github.com/JonathanHallstrom/pawnocchio/releases/download/v2.0.1/pawnocchio-2.0.1-macos-aarch64-apple_m1"
    } elseif {$isMac && $isX64} {
        set pawnAvail 1
        set pawnPatterns {pawnocchio-*-macos-x86_64}
        set pawnFallback "https://github.com/JonathanHallstrom/pawnocchio/releases/download/v2.0.1/pawnocchio-2.0.1-macos-x86_64"
    }
    lappend items [dict create \
        key pawnocchio \
        installKind github_binary \
        ghRepo "JonathanHallstrom/pawnocchio" \
        ghPatterns $pawnPatterns \
        ghFallbackUrl $pawnFallback \
        name "pawnocchio" \
        version "2.0.1 (Latest)" \
        releaseDate "2026-06-29" \
        owner "Jonathan Hallström" \
        elo 3641 \
        size "~67 MB" \
        source "GitHub (GPL-3.0)" \
        available $pawnAvail \
        website "https://github.com/JonathanHallstrom/pawnocchio" \
        installDir "pawnocchio" \
        description "Top-5 open-source NNUE chess engine written from scratch in Zig, offering strong independent analysis across Linux, Windows, and macOS."]

    # 5. Obsidian (Windows x86_64 AVX2 prebuilt; GPL-3.0)
    set obsAvail [expr {$isWin && $isX64 && $hasAvx2}]
    lappend items [dict create \
        key obsidian \
        installKind github_binary \
        ghRepo "gab8192/Obsidian" \
        ghPatterns {Obsidian*-avx2.exe Obsidian*-avx2-pext.exe} \
        ghFallbackUrl "https://github.com/gab8192/Obsidian/releases/download/v16.0/Obsidian160-avx2.exe" \
        name "Obsidian" \
        version "16.0 (Latest)" \
        releaseDate "2025-05-21" \
        owner "Gabriele Lombardo" \
        elo 3637 \
        size "~31 MB" \
        source "GitHub (GPL-3.0)" \
        available $obsAvail \
        website "https://github.com/gab8192/Obsidian" \
        installDir "obsidian" \
        description [expr {$obsAvail \
            ? "Lightweight, fast-scaling open-source C++ NNUE chess engine (~3637 CCRL) with strong multi-core performance." \
            : "Open-source C++ NNUE engine (~3637 CCRL). GitHub Releases currently ships Windows x86_64 AVX2 binaries only; other platforms/CPUs can build from source via Open Website."}]]

    # 6. Gaia (Linux x86_64/arm64, Windows x86_64, macOS arm64; GPL-3.0)
    set gaiaAvail 0
    set gaiaPatterns {}
    set gaiaFallback ""
    if {$isLinux && $isX64} {
        set gaiaAvail 1
        set gaiaPatterns {gaiachess-linux-universal gaiachess-linux-compat}
        set gaiaFallback "https://github.com/jromang/gaiachess/releases/download/v4.5.1/gaiachess-linux-universal"
    } elseif {$isLinux && $isArm64} {
        set gaiaAvail 1
        set gaiaPatterns {gaiachess-linux-neon}
        set gaiaFallback "https://github.com/jromang/gaiachess/releases/download/v4.5.1/gaiachess-linux-neon"
    } elseif {$isWin && $isX64} {
        set gaiaAvail 1
        set gaiaPatterns {gaiachess-windows-universal.exe gaiachess-windows-compat.exe}
        set gaiaFallback "https://github.com/jromang/gaiachess/releases/download/v4.5.1/gaiachess-windows-universal.exe"
    } elseif {$isMac && $isArm64} {
        set gaiaAvail 1
        set gaiaPatterns {gaiachess-macos-apple-silicon}
        set gaiaFallback "https://github.com/jromang/gaiachess/releases/download/v4.5.1/gaiachess-macos-apple-silicon"
    }
    lappend items [dict create \
        key gaia \
        installKind github_binary \
        ghRepo "jromang/gaiachess" \
        ghPatterns $gaiaPatterns \
        ghFallbackUrl $gaiaFallback \
        name "Gaia" \
        version "4.5.1 (Latest)" \
        releaseDate "2026-12-04" \
        owner "Jean-François Romang & David Rabel" \
        elo 3635 \
        size "~87 MB" \
        source "GitHub (GPL-3.0)" \
        available $gaiaAvail \
        website "https://github.com/jromang/gaiachess" \
        installDir "gaia" \
        description [expr {$gaiaAvail \
            ? "Open-source Rust + NNUE chess engine with embedded GaiaTB tablebases, automatic runtime CPU SIMD detection (AVX2/AVX-512/VNNI/NEON), and 20 skill levels." \
            : "Prebuilt Gaia binaries on GitHub support Linux (x86_64/arm64), Windows x86_64, and Apple Silicon macOS. Visit GitHub to build from source."}]]

    # 7. Viridithas (Linux x86_64-v3/arm64, Windows x86_64-v3, macOS arm64; GPL-3.0 / MIT)
    set viriAvail 0
    set viriPatterns {}
    set viriFallback ""
    if {$isLinux && $isX64 && $hasAvx2} {
        set viriAvail 1
        set viriPatterns {viridithas-*-linux-x86-64-v3}
        set viriFallback "https://github.com/cosmobobak/viridithas/releases/download/v20.0.0/viridithas-20-linux-x86-64-v3"
    } elseif {$isLinux && $isArm64} {
        set viriAvail 1
        set viriPatterns {viridithas-*-linux-aarch64-generic}
        set viriFallback "https://github.com/cosmobobak/viridithas/releases/download/v20.0.0/viridithas-20-linux-aarch64-generic"
    } elseif {$isWin && $isX64 && $hasAvx2} {
        set viriAvail 1
        set viriPatterns {viridithas-*-win-x86-64-v3.exe}
        set viriFallback "https://github.com/cosmobobak/viridithas/releases/download/v20.0.0/viridithas-20-win-x86-64-v3.exe"
    } elseif {$isMac && $isArm64} {
        set viriAvail 1
        set viriPatterns {viridithas-*-macos-aarch64}
        set viriFallback "https://github.com/cosmobobak/viridithas/releases/download/v20.0.0/viridithas-20-macos-aarch64"
    }
    lappend items [dict create \
        key viridithas \
        installKind github_binary \
        ghRepo "cosmobobak/viridithas" \
        ghPatterns $viriPatterns \
        ghFallbackUrl $viriFallback \
        name "Viridithas" \
        version "20.0.0 (Latest)" \
        releaseDate "2026-06-27" \
        owner "Cosmo Bobak" \
        elo 3630 \
        size "~55 MB" \
        source "GitHub (MIT / GPL-3.0)" \
        available $viriAvail \
        website "https://github.com/cosmobobak/viridithas" \
        installDir "viridithas" \
        description [expr {$viriAvail \
            ? "Open-source Rust + NNUE chess engine trained on 100% original self-generated data, providing a genuinely distinct evaluation perspective." \
            : "Prebuilt Viridithas x86_64 binaries require AVX2 (x86-64-v3), or ARM64 Linux / Apple Silicon macOS. Visit GitHub to build from source for this CPU."}]]

    # 8. Caissa (Windows x86_64 prebuilt; MIT)
    set caissaAvail [expr {$isWin && $isX64}]
    lappend items [dict create \
        key caissa \
        installKind github_binary \
        ghRepo "Witek902/Caissa" \
        ghPatterns [expr {$hasAvx2 ? {caissa-*-x64-avx2.exe caissa-*-x64-sse4-popcnt.exe caissa-*-x64-sse2.exe} : {caissa-*-x64-sse4-popcnt.exe caissa-*-x64-sse2.exe}}] \
        ghFallbackUrl "https://github.com/Witek902/Caissa/releases/download/2.0/[expr {$hasAvx2 ? "caissa-2.0-x64-avx2.exe" : "caissa-2.0-x64-sse4-popcnt.exe"}]" \
        name "Caissa" \
        version "2.0 (Latest)" \
        releaseDate "2026-09-19" \
        owner "Michał Witanowski" \
        elo 3628 \
        size "~76 MB" \
        source "GitHub (MIT)" \
        available $caissaAvail \
        website "https://github.com/Witek902/Caissa" \
        installDir "caissa" \
        description [expr {$caissaAvail \
            ? "Permissively licensed (MIT) C++ NNUE engine trained on 20.5B+ self-play positions, optimized for standard chess, Chess960 (FRC), and DFRC." \
            : "MIT-licensed C++ NNUE engine optimized for Chess960/DFRC. GitHub Releases currently ships Windows x86_64 binaries only; Linux/macOS users can build from source via Open Website."}]]

    # 9. Berserk (Windows x86_64 prebuilt; GPL-3.0)
    set berserkAvail [expr {$isWin && $isX64}]
    lappend items [dict create \
        key berserk \
        installKind github_binary \
        ghRepo "jhonnold/berserk" \
        ghPatterns [expr {$hasAvx2 ? {berserk-*-avx2.exe berserk-*-sse41.exe berserk-*-x86-64.exe} : {berserk-*-x86-64.exe}}] \
        ghFallbackUrl "https://github.com/jhonnold/berserk/releases/download/14/[expr {$hasAvx2 ? "berserk-14-avx2.exe" : "berserk-14-x86-64.exe"}]" \
        name "Berserk" \
        version "14 (Latest)" \
        releaseDate "2026-05-24" \
        owner "Jay Honnold" \
        elo 3628 \
        size "~25 MB" \
        source "GitHub (GPL-3.0)" \
        available $berserkAvail \
        website "https://github.com/jhonnold/berserk" \
        installDir "berserk" \
        description [expr {$berserkAvail \
            ? "Fast, clean open-source C-based NNUE chess engine (~3628 CCRL) and regular TCEC Premier Division competitor." \
            : "Fast open-source C-based NNUE engine (~3628 CCRL). GitHub Releases currently ships Windows x86_64 binaries only; Linux/macOS users can build from source via Open Website."}]]

    # 10. Fairy-Stockfish (Linux x86_64, Windows x86_64; GPL-3.0)
    set fairyAvail [expr {($isLinux || $isWin) && $isX64}]
    set fairyPatterns {}
    set fairyFallback ""
    if {$isLinux && $isX64} {
        set fairyPatterns {fairy-stockfish-largeboard_x86-64-modern fairy-stockfish-largeboard_x86-64}
        set fairyFallback "https://github.com/fairy-stockfish/Fairy-Stockfish/releases/download/fairy_sf_14/fairy-stockfish-largeboard_x86-64-modern"
    } elseif {$isWin && $isX64} {
        set fairyPatterns {fairy-stockfish-largeboard_x86-64-modern.exe fairy-stockfish-largeboard_x86-64.exe}
        set fairyFallback "https://github.com/fairy-stockfish/Fairy-Stockfish/releases/download/fairy_sf_14/fairy-stockfish-largeboard_x86-64-modern.exe"
    }
    lappend items [dict create \
        key fairystockfish \
        installKind github_binary \
        ghRepo "fairy-stockfish/Fairy-Stockfish" \
        ghPatterns $fairyPatterns \
        ghFallbackUrl $fairyFallback \
        name "Fairy-Stockfish" \
        version "14 (Latest)" \
        releaseDate "2021-09-10" \
        owner "Fabian Fichter" \
        elo 3500 \
        size "~2.4 MB" \
        source "GitHub (GPL-3.0)" \
        available $fairyAvail \
        website "https://fairy-stockfish.github.io/" \
        installDir "fairy-stockfish" \
        description [expr {$fairyAvail \
            ? "Specialized open-source Stockfish variant supporting Chess960, Crazyhouse, Atomic, King of the Hill, Three-Check, Horde, Antichess, Shogi, and Xiangqi." \
            : "Prebuilt Fairy-Stockfish binaries on GitHub support x86_64 Linux and Windows. macOS and ARM64 users can install via Homebrew or build from source."}]]

    # 11. Leela Chess Zero (Lc0, GPL-3.0)
    set lc0Avail [expr {($isLinux || $isWin) && $isX64}]
    set lc0Note "Open-source deep neural-network chess engine (Lc0 0.32 + 791556 neural network weights and OpenBLAS runtime, GPL-3.0)."
    if {$isMac} {
        set lc0Note "Prebuilt macOS binaries are not hosted in the automatic catalog. Install via Homebrew (`brew install lc0`) or visit lczero.org."
    } elseif {!$isX64} {
        set lc0Note "Automatic Lucas Chess R package is x86_64 only. Visit lczero.org to install or build Lc0 for this architecture."
    }
    lappend items [dict create \
        key lc0 \
        installKind lucas \
        name "Leela Chess Zero (Lc0)" \
        version [expr {$isWin ? "0.32.1" : "0.32.0"}] \
        releaseDate [expr {$isWin ? "2025-11-23" : "2025-08-21"}] \
        owner "The LCZero Authors" \
        elo 3332 \
        size "~55 MB" \
        source [expr {$lc0Avail ? "Lucas Chess R (GPL-3.0)" : "Homebrew / lczero.org"}] \
        available $lc0Avail \
        website "https://lczero.org/play/download/" \
        installDir "lc0" \
        lucasFolder "lc0" \
        lucasExe [expr {$isWin ? "lc0.exe" : "Lc0-0.32.0"}] \
        description $lc0Note]

    # 12. Maia Chess (Human-like sparring engine, GPL-3.0 / MIT)
    set maiaAvail [expr {($isLinux || $isWin) && $isX64}]
    set maiaNote "Human-like sparring neural engine by CSSLab (University of Toronto) trained on millions of Lichess games. Installs Lc0 CPU backend plus all Maia weights (1100-1900 & 2200 Elo; defaults to 1500, switchable via UCI WeightsFile option)."
    if {!$maiaAvail} {
        set maiaNote "Automatic Maia bundle (Lc0 + 1100-2200 weights) is available for x86_64 Linux and Windows. On macOS/ARM64, install Lc0 and download Maia weights from GitHub."
    }
    lappend items [dict create \
        key maia \
        installKind lucas \
        name "Maia Chess (Human-Like)" \
        version "1.0 (1100-2200)" \
        releaseDate "2021-01-14" \
        owner "CSSLab (Univ. of Toronto)" \
        elo 1500 \
        size "~14 MB" \
        source [expr {$maiaAvail ? "Lucas Chess R / CSSLab (MIT)" : "GitHub (CSSLab/maia-chess)"}] \
        available $maiaAvail \
        website "https://github.com/CSSLab/maia-chess" \
        installDir "maia" \
        lucasFolder "maia" \
        lucasExe [expr {$isWin ? "lc0.exe" : "Lc0-0.27.0"}] \
        description $maiaNote]

    return $items
}

# Returns list of dicts describing cloud engines.
proc ::enginedl::cloudCatalog {} {
    if {[llength [info commands ::cloudengine::providers]]} {
        return [::cloudengine::providers]
    }
    return [list \
        [dict create key lichess name "Lichess Cloud" cmd "cloud://lichess" \
            url "https://lichess.org" description "Lichess Cloud Evaluation API"] \
        [dict create key chessdb name "ChessDB" cmd "cloud://chessdb" \
            url "https://chessdb.cn" description "ChessDB Cloud Evaluation API"]]
}

proc ::enginedl::findLocalItem {key {platformInfo ""}} {
    foreach item [::enginedl::localCatalog $platformInfo] {
        if {[dict get $item key] eq $key} { return $item }
    }
    return {}
}

proc ::enginedl::findCloudItem {key} {
    foreach item [::enginedl::cloudCatalog] {
        if {[dict get $item key] eq $key} { return $item }
    }
    return {}
}

# Verified metadata (owner, releaseDate, version, website) for non-duplicate
# Lucas Chess R6 engines (derived from lucaschessR6 OSEngines.py & upstream releases).
variable ::enginedl::lucasMeta
array set ::enginedl::lucasMeta {
    alaric       {"Peter Fendrich"                           "2007-08-29" "707"        "https://alaric.fendrich.se/index.html"}
    amoeba       {"Richard Delorme"                          "2017-09-22" "2.6"        "https://github.com/abulmo/amoeba"}
    amyan        {"Antonio Dieguez R."                       "2010-05-03" "1.72"       "https://www.pincha.cl/amyan/amyane.html"}
    andscacs     {"Daniel José Queraltó"                     "2019-01-13" "0.95"       "https://www.andscacs.com/"}
    arasan       {"Jon Dart"                                 "2020-11-29" "22.2"       "https://www.arasanchess.org/"}
    arminius     {"Volker Annus"                             "2017-01-01" "2017-01-01" "https://github.com/lukasmonk/lucaschessR6"}
    asymptote    {"Maximilian Lupke"                         "2020-05-02" "0.8"        "https://github.com/malu/asymptote"}
    beef         {"Jonathan Tseng"                           "2020-09-25" "0.36"       "https://github.com/jtseng20/Beef"}
    bikjump      {"Aart J.C. Bik"                            "2008-05-11" "2.01"       "https://www.aartbik.com/strategy.php"}
    cassandre    {"Jean-François Romang & Contributors"      "2009"       "0.24"       "https://sourceforge.net/projects/cassandre/"}
    cdrill-1800  {"Ferdinand Mosca"                          "2019"       "1800"       "https://sites.google.com/view/cdrill"}
    cdrill-2000  {"Ferdinand Mosca"                          "2019"       "2000"       "https://sites.google.com/view/cdrill"}
    ceechess     {"Tom Reinitz"                              "2020-02-24" "1.3.2"      "https://github.com/bctboi23/CeeChess"}
    cheng        {"Martin Sedlák"                            "2020-10-16" "4.40"       "https://www.vlasak.biz/cheng"}
    chessika     {"Laurent Chea"                             "2020"       "2.21"       "https://gitlab.com/MrPingouin/chessika"}
    chispa       {"Federico Corigliano"                      "2005"       "4.0.3"      "https://chispachess.blogspot.com/"}
    cinnamon     {"Giuseppe Cannella"                        "2014-08-12" "1.2b"       "https://cinnamonchess.altervista.org/"}
    clarabit     {"Salvador Pallares Bejarano"               "2007-12-07" "1.00"       "https://sites.google.com/site/sapabe/"}
    counter      {"Vadim Chizhov"                            "2021"       "3.7"        "https://github.com/ChizhovVadim/CounterGo"}
    critter      {"Richard Vida"                             "2012-05-06" "1.6a"       "https://www.vlasak.biz/critter"}
    ct800        {"Rasmus Althoff"                           "2024-03-18" "1.46"       "https://www.ct800.net/"}
    cyrano       {"Harald Johnsen"                           "2008-04-12" "0.6b17"     "https://sites.estvideo.net/tipunch/cyrano/"}
    daydreamer   {"Aaron Becker"                             "2010-04-28" "1.75"       "https://github.com/AaronBecker/daydreamer"}
    delfi        {"Fabio Cavicchio"                          "2008-07-14" "5.4"        "https://www.msbsoftware.it/delfi/"}
    delocto      {"Moritz Terink"                            "2021"       "0.61n"      "https://github.com/moterink/Delocto"}
    demolito     {"Lucas Braesch"                            "2021-10-07" "2021"       "https://github.com/lucasart/Demolito"}
    discocheck   {"Lucas Braesch"                            "2014"       "5.2.1"      "https://github.com/lucasart/"}
    dragon       {"Komodo Chess (Dailey, Kaufman, Lefler)"   "2020-11-11" "1.0"        "https://komodochess.com/"}
    dragontooth  {"Dylan Hunn"                               "2017-05-24" "0.2"        "https://github.com/dylhunn/dragontooth"}
    drofa        {"Rhys Rustad-Elliott & Alexander Litov"    "2022-01-23" "3.3.0"      "https://github.com/justNo4b/Drofa"}
    eguzki       {"Lucas Monge"                              "2020"       "1.0"        "https://github.com/lukasmonk/lucaschessR6"}
    eguzkilore   {"Lucas Monge"                              "2020"       "1.0"        "https://github.com/lukasmonk/lucaschessR6"}
    ethereal     {"Andrew Grant, Alayan & Laldon"            "2020-10-09" "12.75"      "https://github.com/AndyGrant/Ethereal"}
    fractal      {"Visan Alexandru"                          "2020-06-19" "1.0"        "https://github.com/visanalexandru/FracTal-ChessEngine"}
    fruit        {"Fabien Letouzey"                          "2005-06-17" "2.1"        "https://www.fruitchess.com/"}
    gambitfruit  {"Ryan Benitez, Thomas Gaksch, F. Letouzey" "2006"       "1.0"        "https://github.com/lazydroid/gambit-fruit"}
    garbochess   {"Gary Linscott"                            "2009"       "2.20"       "https://forwardcoding.com/projects/chess/chess.html"}
    gaviota      {"Miguel Ballicora"                         "2011-06-29" "0.84"       "https://sites.google.com/site/gaviotachessengine/Home"}
    glaurung     {"Tord Romstad"                             "2008-12-21" "2.2"        "https://www.glaurungchess.com/"}
    godel        {"Juan Manuel Vazquez"                      "2020-08-29" "7.0"        "https://sites.google.com/site/godelchessengine"}
    goldfish     {"Bendik Samseth"                           "2019-04-09" "1.13.0"     "https://github.com/bsamseth/Goldfish"}
    greko        {"Vladimir Medvedev"                        "2020-03-01" "2020.03"    "https://greko.su/index_en.html"}
    greko98      {"Vladimir Medvedev"                        "2012-08-19" "9.8"        "https://sourceforge.net/projects/greko"}
    gull         {"Vadim Demichev"                           "2014-01-12" "3"          "https://sourceforge.net/projects/gullchess/"}
    gunborg      {"Torbjorn Nilsson"                         "2015-07-15" "1.35"       "https://github.com/torgnil/gunborg"}
    hactar       {"Jost Triller"                             "2018-01-13" "0.9.0"      "https://github.com/tsoj/hactar"}
    hamsters     {"Alessandro Scotti"                        "2007-09-21" "0.5"        "https://walkofmind.com/programming/chess/hamsters.htm"}
    hannibal     {"Samuel N. Hamilton & Edsel G. Apostol"    "2013-08-01" "1.4b"       "https://sites.google.com/site/edapostol/hannibal"}
    houdini      {"Robert Houdart"                           "2011-01-15" "1.5a"       "https://www.cruxis.com/chess/houdini.htm"}
    igel         {"Volodymyr Shcherbyna"                     "2021-04-04" "3.0.0"      "https://github.com/vshcherbyna/igel"}
    irina        {"Lucas Monge"                              "2017"       "0.23"       "https://github.com/lukasmonk/irina"}
    jabba        {"Richard Allbert"                          "2010-06-26" "1.0"        "https://jabbachess.blogspot.com/"}
    k2           {"Sergey Meus"                              "2021-01-01" "0.99"       "https://github.com/serg-meus/k2"}
    komodo       {"Komodo Chess (Dailey, Kaufman, Lefler)"   "2020-11-11" "1.0"        "https://komodochess.com/"}
    laser        {"Jeffrey An & Michael An"                  "2019-02-07" "1.7"        "https://github.com/jeffreyan11/laser-chess-engine"}
    lime         {"Richard Allbert"                          "2008"       "v66"        "https://github.com/lukasmonk/lucaschessR6"}
    marvin       {"Martin Danielsson"                        "2021-01-12" "5.0.0"      "https://github.com/bmdanielsson/marvin-chess"}
    monarch      {"Steve Maughan"                            "2006-05-09" "1.7"        "https://www.monarchchess.com/"}
    monochrome   {"Dan Ravensloft & Contributors"            "2019-03-13" "1.0"        "https://github.com/cpirc/Monochrome"}
    monolith     {"Jonas Mayr"                               "2020-05-03" "2.01"       "https://github.com/cimarronOST/Monolith"}
    octochess    {"Tim Kosse"                                "2013-07-07" "r5190"      "https://octochess.org/"}
    paladin      {"Ankan Banerjee"                           "2016-07-11" "0.1"        "https://github.com/ankan-ban/chess_cpu"}
    patricia     {"Adam Kulju"                               "2024-12-03" "4 v2"       "https://github.com/Adam-Kulju/Patricia"}
    pawny        {"Mincho Georgiev"                          "2014-09-10" "1.2"        "https://pawny.netii.net/"}
    pigeon       {"Stuart Riffle"                            "2016-10-25" "1.5.1"      "https://github.com/StuartRiffle/pigeon"}
    pulse        {"Phokham Nonava"                           "2015-07-06" "1.6.1"      "https://github.com/fluxroot/pulse"}
    quokka       {"Matt Palmer"                              "2015"       "2.1"        "https://github.com/mattbruv/Quokka"}
    rhetoric     {"Alberto Sanjuan"                          "2015-05-12" "1.4.3"      "https://www.chessrhetoric.com/"}
    roce         {"Roman Hartmann"                           "2009-09-09" "0.0390"     "https://www.rocechess.ch/rocee.html"}
    rocinante    {"Antonio Torrecillas"                      "2010-08-22" "2.0"        "https://sites.google.com/site/barajandotrebejos/"}
    rodentii     {"Pawel Koziol"                             "2016-03-11" "0.9.64"     "https://www.pkoziol.cal24.pl/rodent/rodent.htm"}
    rybka        {"Vasik Rajlich"                            "2007-06-29" "2.3.2a"     "https://rybkachess.com/"}
    shallow-blue {"Rhys Rustad-Elliott"                      "2019-01-16" "2.0.0"      "https://github.com/GunshipPenguin/shallow-blue"}
    simplex      {"Antonio Torrecillas"                      "2012-01-17" "0.9.8"      "https://sites.google.com/site/barajandotrebejos"}
    sissa        {"Christophe J. Mandin"                     "2013"       "2.0"        "https://devzero.fr/~mnc/SISSA/fr/index_fr.html"}
    spacedog     {"Eric Silverman"                           "2019-03-24" "0.97.7"     "https://github.com/thorsilver/SpaceDog"}
    stash        {"Morgan Houppin"                           "2021-02-07" "29.0"       "https://gitlab.com/mhouppin/stash-bot"}
    supernova    {"Minkai Yang"                              "2021-01-06" "2.3"        "https://github.com/MichaeltheCoder7/Supernova"}
    tarrasch     {"Bill Forster"                             "2012"       "0.906"      "https://www.triplehappy.com/"}
    teki         {"Manik Charan"                             "2018-03-29" "2"          "https://github.com/Mk-Chan/Teki"}
    texel        {"Peter Österlund"                          "2023-06-10" "1.08"       "https://github.com/peterosterlund2/texel"}
    toga         {"W. H. Mowery Jr., T. Gaksch, F. Letouzey" "2010"       "1.9.6nps"   "https://github.com/lukasmonk/lucaschessR6"}
    tucano       {"Alcides Schulz"                           "2020-11-01" "9.00"       "https://sites.google.com/site/tucanochess"}
    tunguska     {"Fernando Tenorio"                         "2021"       "1.1"        "https://github.com/fernandotenorio/Tunguska"}
    ufim         {"Niyas Khasanov"                           "2007-07-05" "8.02"       "https://wbec-ridderkerk.nl/html/details1/Ufim.html"}
    umko         {"Borko Boskovic"                           "2010-07-15" "0.7"        "https://umko.sourceforge.net/"}
    velvet       {"Martin Honert"                            "2021-02-19" "1.2.0"      "https://github.com/mhonert/velvet-chess"}
    weiss        {"Terje Kirstihagen"                        "2020-10-17" "1.2"        "https://github.com/TerjeKir/weiss"}
    wildcat      {"Igor Korshunov"                           "2008-02-01" "8"          "https://github.com/lukasmonk/lucaschessR6"}
    wowl         {"Eric Yip"                                 "2018-09-24" "1.3.7"      "https://github.com/eric-ycw/wowl"}
    wyldchess    {"Manik Charan"                             "2017-07-03" "1.51"       "https://github.com/Mk-Chan/WyldChess"}
    zappa        {"Anthony Cozzie"                           "2005-09-12" "1.1"        "https://www.acoz.net/zappa/"}
    zurichess    {"Alexandru Mosoi"                          "2016-10-01" "1.7.4"      "https://bitbucket.org/zurichess/zurichess/"}
}

# Returns list of dicts describing archive / sparring engines from the
# Lucas Chess R collection, excluding entries already covered by the curated
# Local FOSS catalog (Stockfish, Lc0, Maia, Gaia).
proc ::enginedl::lucasOtherCatalog {{platformInfo ""}} {
    variable lucasExcludedFolders
    variable lucasMeta
    if {$platformInfo eq ""} {
        set pInfo [::enginedl::currentPlatform]
    } else {
        set pInfo $platformInfo
    }
    lassign $pInfo platform os machine
    set m [string tolower $machine]
    set isWin   [expr {$platform eq "windows"}]
    set isMac   [expr {$os eq "Darwin"}]
    set isLinux [expr {$platform eq "unix" && !$isMac}]
    set isX64   [expr {[string match "*x86_64*" $m] || [string match "*amd64*" $m] || [string match "*x64*" $m]}]
    set avail   [expr {($isLinux || $isWin) && $isX64}]

    set rawList {}
    if {$platformInfo eq "" && [info exists ::lucaschess::engines]} {
        set rawList $::lucaschess::engines
    } elseif {$isWin && [info exists ::lucaschess::enginesWindows]} {
        set rawList $::lucaschess::enginesWindows
    } elseif {[info exists ::lucaschess::enginesLinux]} {
        set rawList $::lucaschess::enginesLinux
    } elseif {[info exists ::lucaschess::engines]} {
        set rawList $::lucaschess::engines
    }
    if {[llength $rawList] == 0} { return {} }

    set sorted [lsort -integer -decreasing -index 2 $rawList]
    set items {}
    foreach e $sorted {
        lassign $e key name elo exe folder nodes_comp lelo_min lelo_max config
        set lowFolder [string tolower $folder]
        if {$lowFolder in $lucasExcludedFolders} { continue }

        # Resolve base key for depth-calibrated variants (e.g. fruit-d4 -> fruit)
        set baseKey $key
        regsub -- {-d\d+$} $baseKey "" baseKey
        set owner "Lucas Chess R6"
        set relDate ""
        set ver ""
        set site "https://github.com/lukasmonk/lucaschessR6"
        if {[info exists lucasMeta($baseKey)]} {
            lassign $lucasMeta($baseKey) owner relDate ver site
        } elseif {[info exists lucasMeta($lowFolder)]} {
            lassign $lucasMeta($lowFolder) owner relDate ver site
        }
        # Adjust Windows-specific version differences where distinct from Linux
        if {$isWin} {
            switch -- $baseKey {
                komodo   { set ver "13.02"; set relDate "2019-09-23" }
                cheng    { set ver "4.41"; set relDate "2021-01-19" }
                gaviota  { set ver "1.0"; set relDate "2014-03-09" }
                fruit    { set ver "2.3.1"; set relDate "2007-06-21" }
                greko    { set ver "12.9"; set relDate "2016-01-01" }
                pawny    { set ver "0.3.1"; set relDate "2011" }
                cinnamon { set ver "1.2c"; set relDate "2014-09-01" }
            }
        }
        if {[regexp {\(depth (\d+)\)} $name -> dNum]} {
            set ver [expr {$ver ne "" ? "$ver (d$dNum)" : "d$dNum"}]
        }

        set lucasElo ""
        if {$lelo_min ne "" && $lelo_max ne ""} {
            set lucasElo "$lelo_min - $lelo_max"
            if {$config ne ""} { append lucasElo "  ($config)" }
        } elseif {$config ne ""} {
            set lucasElo $config
        }

        if {$avail} {
            set desc "Archive / sparring UCI engine by $owner from the Lucas Chess R6 collection (ELO $elo)."
            if {$config ne ""} {
                append desc " Lucas ELO config: $config."
            }
        } else {
            set desc "Lucas Chess R6 provides prebuilt binaries for x86_64 Linux and Windows only (not macOS/ARM64)."
        }

        lappend items [dict create \
            key $key \
            installKind lucas_other \
            name $name \
            version $ver \
            releaseDate $relDate \
            owner $owner \
            source "Lucas Chess R6" \
            elo $elo \
            lucasElo $lucasElo \
            lucasConfig $config \
            available $avail \
            website $site \
            installDir [file join "lucaschess" $folder] \
            lucasFolder $folder \
            lucasExe $exe \
            description $desc]
    }
    return $items
}

proc ::enginedl::findLucasOtherItem {key {platformInfo ""}} {
    foreach item [::enginedl::lucasOtherCatalog $platformInfo] {
        if {[dict get $item key] eq $key} { return $item }
    }
    return {}
}

# ########################################################################
# Installed detection & engine list registration
# ########################################################################

proc ::enginedl::enginesRootDir {} {
    if {[info exists ::scidUserDir] && $::scidUserDir ne ""} {
        return [file join $::scidUserDir "engines"]
    }
    return [file join "." "engines"]
}

# True when $path is located strictly inside directory $dir (component-wise).
proc ::enginedl::pathInDir_ {path dir} {
    set dParts [file split [file normalize $dir]]
    set pParts [file split [file normalize $path]]
    set dLen [llength $dParts]
    if {[llength $pParts] <= $dLen} { return 0 }
    if {[info exists ::windowsOS] && $::windowsOS} {
        return [string equal -nocase [lrange $pParts 0 [expr {$dLen - 1}]] $dParts]
    }
    return [expr {[lrange $pParts 0 [expr {$dLen - 1}]] eq $dParts}]
}

# True when preset $name is $expected, or $expected with the " (N)" suffix
# ::enginecfg::uniquename adds when that name was already taken.
proc ::enginedl::presetNameMatches_ {name expected} {
    if {$name eq $expected} { return 1 }
    set prefix "$expected ("
    if {[string first $prefix $name] != 0} { return 0 }
    return [regexp {^\d+\)$} [string range $name [string length $prefix] end]]
}

# Returns the preset name if installed in ::engines(list), or "" otherwise.
# Pass optional $item dict to avoid rebuilding catalogs per row during refreshes.
proc ::enginedl::installedPresetName {kind key {item ""}} {
    if {![info exists ::engines(list)]} { return "" }
    if {$kind eq "cloud"} {
        if {[dict size $item] == 0} { set item [::enginedl::findCloudItem $key] }
        if {[dict size $item] == 0} { return "" }
        set targetCmd [string tolower [dict get $item cmd]]
        foreach e $::engines(list) {
            if {[lindex $e 7] == 3 && [string tolower [lindex $e 1]] eq $targetCmd} {
                return [lindex $e 0]
            }
        }
        return ""
    }

    if {$kind eq "lucas_other"} {
        if {[dict size $item] == 0} { set item [::enginedl::findLucasOtherItem $key] }
        if {[dict size $item] == 0} { return "" }
        set expectedDir [file normalize [file join [::enginedl::enginesRootDir] [dict get $item installDir]]]
        set itemName [dict get $item name]
        set expectedName "Lucas Chess $itemName"
        set isDepthVariant [string match "depth=*" [dict get $item lucasConfig]]
        foreach e $::engines(list) {
            set cmd [lindex $e 1]
            if {$cmd eq ""} { continue }
            set normCmd ""
            catch { set normCmd [file normalize $cmd] }
            if {$normCmd ne "" && [::enginedl::pathInDir_ $normCmd $expectedDir] && [file exists $normCmd]} {
                set presetName [lindex $e 0]
                if {$isDepthVariant} {
                    if {[::enginedl::presetNameMatches_ $presetName $expectedName] ||
                        [::enginedl::presetNameMatches_ $presetName $itemName]} {
                        return $presetName
                    }
                } else {
                    if {![string match "*(depth *)" $presetName]} {
                        return $presetName
                    }
                }
            }
        }
        return ""
    }

    if {[dict size $item] == 0} { set item [::enginedl::findLocalItem $key] }
    if {[dict size $item] == 0} { return "" }
    set expectedDir [file normalize [file join [::enginedl::enginesRootDir] [dict get $item installDir]]]
    foreach e $::engines(list) {
        set cmd [lindex $e 1]
        if {$cmd eq ""} { continue }
        set normCmd ""
        catch { set normCmd [file normalize $cmd] }
        if {$normCmd ne "" && [::enginedl::pathInDir_ $normCmd $expectedDir] && [file exists $normCmd]} {
            return [lindex $e 0]
        }
    }
    return ""
}

# Register (or update) a local UCI engine in ::engines(list) and save engines.lis.
# When $matchByName is 1, only updates an existing entry matching both $exePath and $name
# (allowing depth-calibrated variants sharing one binary to coexist as distinct presets).
# A non-empty $limits dict (e.g. {depth 4}) is stored as the preset's search
# limits (element 9, see tcl/tools/engine_limits.tcl).
# Rolls back ::engines(list) if ::enginecfg::write fails.
proc ::enginedl::registerLocalEngine {name exePath workDir elo {uciOptions {}} {matchByName 0} {limits {}}} {
    set prevList $::engines(list)
    set existingIdx -1
    set normExe [file normalize $exePath]
    set i 0
    foreach e $::engines(list) {
        if {[lindex $e 7] == 1} {
            set cur ""
            catch { set cur [file normalize [lindex $e 1]] }
            if {$cur eq $normExe} {
                if {!$matchByName || [::enginedl::presetNameMatches_ [lindex $e 0] $name]} {
                    set existingIdx $i
                    break
                }
            }
        }
        incr i
    }
    if {$existingIdx >= 0} {
        set existing [lindex $::engines(list) $existingIdx]
        lset existing 3 $workDir
        if {$elo > 0} { lset existing 4 $elo }
        lset existing 5 [clock seconds]
        if {[llength $uciOptions] > 0} { lset existing 8 $uciOptions }
        if {[dict size $limits] > 0} {
            while {[llength $existing] < 10} { lappend existing {} }
            lset existing 9 $limits
        }
        lset ::engines(list) $existingIdx $existing
        set resultName [lindex $existing 0]
    } else {
        if {[llength [info commands ::enginecfg::uniquename]]} {
            set uniqueName [::enginecfg::uniquename $name]
        } else {
            set uniqueName $name
        }
        set entry [list $uniqueName $exePath {} $workDir $elo [clock seconds] {} 1 $uciOptions]
        if {[dict size $limits] > 0} { lappend entry $limits }
        lappend ::engines(list) $entry
        set resultName $uniqueName
    }
    if {[llength [info commands ::enginecfg::write]]} {
        if {[catch {::enginecfg::write} err]} {
            set ::engines(list) $prevList
            error "Could not save engine configuration: $err"
        }
    }
    if {[llength [info commands ::enginelist::sort]]} { catch { ::enginelist::sort } }
    return $resultName
}

# Register a cloud engine (UCI = 3) in ::engines(list). Returns preset name.
# Rolls back ::engines(list) if ::enginecfg::write fails.
proc ::enginedl::addCloudEngine {key} {
    set item [::enginedl::findCloudItem $key]
    if {[dict size $item] == 0} {
        error "Unknown cloud engine: $key"
    }
    set existing [::enginedl::installedPresetName cloud $key]
    if {$existing ne ""} {
        return $existing
    }
    set name [dict get $item name]
    set cmd [dict get $item cmd]
    if {[llength [info commands ::enginecfg::uniquename]]} {
        set name [::enginecfg::uniquename $name]
    }
    set prevList $::engines(list)
    # Format: {Name Cmd Args Dir Elo Time URL UCI UCIoptions}
    set entry [list $name $cmd {} "." 0 [clock seconds] {} 3 {}]
    lappend ::engines(list) $entry
    if {[llength [info commands ::enginecfg::write]]} {
        if {[catch {::enginecfg::write} err]} {
            set ::engines(list) $prevList
            error "Could not save engine configuration: $err"
        }
    }
    if {[llength [info commands ::enginelist::sort]]} { catch { ::enginelist::sort } }
    return $name
}

# Smoke-test a local UCI engine binary ("uci" -> "uciok" -> "quit") with timeout.
# Returns dict {ok 0|1 name <id name> author <id author> error <msg>}.
proc ::enginedl::probeUciEngine {exePath {timeoutMs ""} {workDir ""}} {
    if {$timeoutMs eq ""} { set timeoutMs $::enginedl::probeTimeoutMs }
    if {$exePath eq "" || ![file exists $exePath] || [file isdirectory $exePath]} {
        return [dict create ok 0 name "" author "" error "Executable not found: $exePath"]
    }
    set oldPwd [pwd]
    set changedDir 0
    if {$workDir ne "" && [file isdirectory $workDir]} {
        if {![catch {cd $workDir}]} { set changedDir 1 }
    }
    set chan ""
    set openErr ""
    if {[catch {open [list | $exePath] r+} chan]} {
        set openErr $chan
        set chan ""
    }
    if {$changedDir} { catch {cd $oldPwd} }
    if {$chan eq ""} {
        return [dict create ok 0 name "" author "" error "Failed to launch engine: $openErr"]
    }

    set ::enginedl::probeState(done) ""
    set ::enginedl::probeState(name) ""
    set ::enginedl::probeState(author) ""
    set ::enginedl::probeState(err) ""

    fconfigure $chan -blocking 0 -buffering line
    fileevent $chan readable [list ::enginedl::onProbeReadable_ $chan]
    set tid [after $timeoutMs {
        if {$::enginedl::probeState(done) eq ""} {
            set ::enginedl::probeState(err) "Timed out waiting for uciok"
            set ::enginedl::probeState(done) "timeout"
        }
    }]
    if {[catch {puts $chan "uci"; flush $chan} wErr]} {
        set ::enginedl::probeState(err) $wErr
        set ::enginedl::probeState(done) "error"
    } else {
        vwait ::enginedl::probeState(done)
    }
    after cancel $tid
    catch {fileevent $chan readable {}}
    if {$::enginedl::probeState(done) eq "ok"} {
        catch {puts $chan "quit"; flush $chan}
    }
    ::enginedl::killChan_ $chan
    catch {close $chan}

    set ok [expr {$::enginedl::probeState(done) eq "ok"}]
    return [dict create \
        ok $ok \
        name $::enginedl::probeState(name) \
        author $::enginedl::probeState(author) \
        error $::enginedl::probeState(err)]
}

proc ::enginedl::onProbeReadable_ {chan} {
    while {[gets $chan line] >= 0} {
        set t [string trim $line]
        if {[regexp {^id\s+name\s+(.+)$} $t -> n]} {
            set ::enginedl::probeState(name) [string trim $n]
        } elseif {[regexp {^id\s+author\s+(.+)$} $t -> a]} {
            set ::enginedl::probeState(author) [string trim $a]
        } elseif {$t eq "uciok"} {
            set ::enginedl::probeState(done) "ok"
            return
        }
    }
    if {[eof $chan]} {
        if {$::enginedl::probeState(done) eq ""} {
            set ::enginedl::probeState(err) "Engine exited before uciok"
            set ::enginedl::probeState(done) "eof"
        }
    }
}

# Register an already-downloaded local UCI binary selected via file picker.
# Probes UCI first to verify the binary runs and read its id name.
# Returns {ok presetName exePath} | {error message}.
proc ::enginedl::registerUserLocalEngine {exePath} {
    ::enginedl::resetCancel
    set normExe [file normalize $exePath]
    if {![file exists $normExe] || [file isdirectory $normExe]} {
        return [list error "Selected file does not exist: $normExe"]
    }
    if {![info exists ::windowsOS] || !$::windowsOS} {
        if {![file executable $normExe]} {
            catch {file attributes $normExe -permissions 0755}
        }
    }
    set workDir [file dirname $normExe]
    set probe [::enginedl::probeUciEngine $normExe "" $workDir]
    if {$::enginedl::cancelRequested} { return {cancel ""} }
    if {![dict get $probe ok]} {
        return [list error "UCI check failed for [file tail $normExe]: [dict get $probe error]"]
    }
    set engName [dict get $probe name]
    if {$engName eq ""} {
        set engName [file rootname [file tail $normExe]]
    }
    if {[catch {::enginedl::registerLocalEngine $engName $normExe $workDir 0} preset]} {
        return [list error $preset]
    }
    return [list ok $preset $normExe]
}

# Return the managed engine directory if $presetName points to a binary inside
# ::enginedl::enginesRootDir and no other preset shares that directory, or "".
proc ::enginedl::canDeleteEngineFiles {presetName} {
    if {![info exists ::engines(list)] || $presetName eq ""} { return "" }
    set idx [lsearch -exact -index 0 $::engines(list) $presetName]
    if {$idx < 0} { return "" }
    set rec [lindex $::engines(list) $idx]
    if {[lindex $rec 7] == 3} { return "" }
    set cmd [lindex $rec 1]
    if {$cmd eq ""} { return "" }
    set rootDir [file normalize [::enginedl::enginesRootDir]]
    set normCmd ""
    catch { set normCmd [file normalize $cmd] }
    if {$normCmd eq "" || ![::enginedl::pathInDir_ $normCmd $rootDir]} {
        return ""
    }
    set engDir [file dirname $normCmd]
    # Walk up if binary lives in a subfolder under engines/lucaschess/<folder>/...
    set lucasRoot [file join $rootDir "lucaschess"]
    if {[::enginedl::pathInDir_ $normCmd $lucasRoot]} {
        set rootParts [file split $lucasRoot]
        set cmdParts [file split $normCmd]
        if {[llength $cmdParts] > [llength $rootParts] + 1} {
            set engDir [file join {*}[lrange $cmdParts 0 [llength $rootParts]]]
        }
    }
    if {$engDir eq $rootDir || $engDir eq $lucasRoot} { return "" }
    # Do not offer disk deletion if another preset still uses this directory.
    set i 0
    foreach e $::engines(list) {
        if {$i != $idx} {
            set otherCmd ""
            catch { set otherCmd [file normalize [lindex $e 1]] }
            if {$otherCmd ne "" && [::enginedl::pathInDir_ $otherCmd $engDir]} {
                return ""
            }
        }
        incr i
    }
    return $engDir
}

# Remove an engine preset from ::engines(list) and save engines.lis (rolling back
# on write failure). When $deleteFiles is 1, also deletes the managed engine dir
# if ::enginedl::canDeleteEngineFiles permits it. Returns the folder that was to
# be deleted but is still on disk (e.g. Windows holds a running engine's .exe
# open), or "" - the preset is removed either way.
proc ::enginedl::removeEnginePreset {presetName {deleteFiles 0}} {
    if {![info exists ::engines(list)] || $presetName eq ""} {
        error "Engine preset not found: $presetName"
    }
    set idx [lsearch -exact -index 0 $::engines(list) $presetName]
    if {$idx < 0} {
        error "Engine preset not found: $presetName"
    }
    set deleteDir ""
    if {$deleteFiles} {
        set deleteDir [::enginedl::canDeleteEngineFiles $presetName]
    }
    set prevList $::engines(list)
    set ::engines(list) [lreplace $::engines(list) $idx $idx]
    if {[llength [info commands ::enginecfg::write]]} {
        if {[catch {::enginecfg::write} err]} {
            set ::engines(list) $prevList
            error "Could not save engine configuration: $err"
        }
    }
    if {[llength [info commands ::enginecfg::dropRefs]]} {
        catch { ::enginecfg::dropRefs $presetName }
    }
    if {[llength [info commands ::enginelist::sort]]} {
        catch { ::enginelist::sort }
    }
    if {$deleteDir ne "" && [file isdirectory $deleteDir]} {
        catch { file delete -force $deleteDir }
        if {[file exists $deleteDir]} { return $deleteDir }
    }
    return ""
}

# ########################################################################
# Async HTTP, process runner & archive extraction
# ########################################################################

proc ::enginedl::resolveTool {name} {
    set exe [auto_execok $name]
    if {$exe ne ""} { return $exe }
    if {[info exists ::scidExeDir] && $::scidExeDir ne ""} {
        foreach cand [list "$name.exe" $name] {
            set p [file join $::scidExeDir $cand]
            if {[file executable $p]} { return [list $p] }
        }
    }
    return ""
}

proc ::enginedl::reportProgress_ {progressCmd text fraction} {
    if {$progressCmd ne ""} {
        catch { {*}$progressCmd $text $fraction }
    }
}

proc ::enginedl::resetCancel {} {
    variable cancelRequested
    set cancelRequested 0
}

proc ::enginedl::cancel {} {
    variable activeJob
    variable cancelRequested
    set cancelRequested 1
    if {[info exists activeJob(cancel)] && $activeJob(cancel) ne ""} {
        catch { uplevel #0 $activeJob(cancel) }
    }
    set activeJob(done) "cancel"
    # A UCI check waits on its own variable; wake it so Stop does not have to
    # sit out probeTimeoutMs, and so the install is not registered after Stop.
    if {[info exists ::enginedl::probeState(done)] && $::enginedl::probeState(done) eq ""} {
        set ::enginedl::probeState(err) "Cancelled"
        set ::enginedl::probeState(done) "cancel"
    }
}

proc ::enginedl::runAsync_ {cmd {poll ""}} {
    variable activeJob
    variable cancelRequested
    if {$cancelRequested} { return {cancel ""} }
    if {[catch {open [list | {*}$cmd 2>@1] r} chan]} {
        return [list error $chan]
    }
    fconfigure $chan -blocking 0 -translation auto
    set activeJob(chan) $chan
    set activeJob(output) ""
    set activeJob(done) ""
    set activeJob(poll) $poll
    set activeJob(cancel) [list ::enginedl::killChan_ $chan]
    fileevent $chan readable [list ::enginedl::onChanReadable_ $chan]
    ::enginedl::tick_
    vwait ::enginedl::activeJob(done)
    after cancel ::enginedl::tick_
    set activeJob(cancel) ""
    if {$activeJob(done) eq "cancel"} {
        catch {close $chan}
        return {cancel ""}
    }
    fconfigure $chan -blocking 1
    if {[catch {close $chan} err]} {
        return [list error [string trim "$activeJob(output)\n$err"]]
    }
    return [list ok $activeJob(output)]
}

proc ::enginedl::onChanReadable_ {chan} {
    variable activeJob
    append activeJob(output) [read $chan]
    if {[eof $chan]} {
        fileevent $chan readable {}
        if {$activeJob(done) eq ""} { set activeJob(done) "eof" }
    }
}

proc ::enginedl::tick_ {} {
    variable activeJob
    if {[info exists activeJob(poll)] && $activeJob(poll) ne ""} {
        catch { uplevel #0 $activeJob(poll) }
    }
    after 250 ::enginedl::tick_
}

proc ::enginedl::killChan_ {chan} {
    foreach p [pid $chan] {
        if {[info exists ::windowsOS] && $::windowsOS} {
            catch {exec taskkill /F /T /PID $p}
        } else {
            catch {exec kill $p}
        }
    }
}

# Extract Location header from ::http::meta (case-insensitive).
proc ::enginedl::httpLocation_ {meta} {
    foreach {k v} $meta {
        if {[string equal -nocase $k "location"]} {
            return [string trim $v]
        }
    }
    return ""
}

# Register strict peer-verifying HTTPS socket handler for Tcl http fallback.
proc ::enginedl::registerHttps_ {} {
    package require http
    package require tls
    ::http::register https 443 [list ::tls::socket -autoservername true -require 1]
}

proc ::enginedl::fetchTextAsync_ {url headers progressCmd label} {
    variable activeJob
    variable cancelRequested
    variable userAgent
    if {$cancelRequested} { return {cancel ""} }
    ::enginedl::reportProgress_ $progressCmd $label -1
    set curl [::enginedl::resolveTool curl]
    if {$curl ne ""} {
        set cmd [list {*}$curl -L -f -sS --max-time 30 -A $userAgent]
        foreach h $headers { lappend cmd -H $h }
        lappend cmd $url
        return [::enginedl::runAsync_ $cmd]
    }
    set wget [::enginedl::resolveTool wget]
    if {$wget ne ""} {
        set cmd [list {*}$wget -q -O - --timeout=30 --user-agent=$userAgent]
        foreach h $headers { lappend cmd --header=$h }
        lappend cmd $url
        return [::enginedl::runAsync_ $cmd]
    }
    # Async, cancellable Tcl http + tls fallback with strict TLS and redirect following.
    if {[catch {::enginedl::registerHttps_} err]} {
        return [list error "curl/wget unavailable and Tcl TLS could not be loaded: $err"]
    }
    set reqHeaders [list User-Agent $userAgent]
    foreach h $headers {
        set idx [string first ":" $h]
        if {$idx > 0} {
            lappend reqHeaders [string trim [string range $h 0 [expr {$idx - 1}]]] \
                [string trim [string range $h [expr {$idx + 1}] end]]
        }
    }
    set curUrl $url
    for {set hop 0} {$hop < 6} {incr hop} {
        set activeJob(done) ""
        set activeJob(cancel) ""
        if {[catch {
            set tok [::http::geturl $curUrl -timeout 30000 -headers $reqHeaders \
                -command [list ::enginedl::httpDone_]]
        } err]} {
            return [list error $err]
        }
        set activeJob(cancel) [list ::http::reset $tok cancel]
        vwait ::enginedl::activeJob(done)
        set activeJob(cancel) ""
        set st [::http::status $tok]
        set code [::http::ncode $tok]
        set body [::http::data $tok]
        set meta [::http::meta $tok]
        set herr [::http::error $tok]
        ::http::cleanup $tok
        if {$activeJob(done) eq "cancel" || $st eq "cancel"} {
            return {cancel ""}
        }
        if {$st eq "ok" && $code in {301 302 303 307 308}} {
            set loc [::enginedl::httpLocation_ $meta]
            if {$loc ne "" && [string match -nocase "https://*" $loc]} {
                set curUrl $loc
                continue
            }
        }
        if {$st ne "ok" || $code != 200} {
            return [list error [expr {$herr ne "" ? $herr : "HTTP $code"}]]
        }
        return [list ok $body]
    }
    return [list error "Too many HTTP redirects"]
}

proc ::enginedl::downloadFileAsync {url destFile label {expectedBytes 0} {progressCmd ""} {extraCurlArgs {}} {extraHeaders {}}} {
    variable activeJob
    variable cancelRequested
    variable userAgent
    if {$cancelRequested} { return {cancel ""} }
    if {[file isdirectory $destFile]} {
        return [list error "Destination path is a directory: $destFile"]
    }
    file mkdir [file dirname $destFile]
    set tmpFile "${destFile}.part"
    catch {file delete -force $tmpFile}

    ::enginedl::reportProgress_ $progressCmd "Downloading $label..." -1
    set curl [::enginedl::resolveTool curl]
    if {$curl ne ""} {
        set poll [list ::enginedl::pollDownload_ $tmpFile $expectedBytes $label $progressCmd]
        set cmd [list {*}$curl -L -f -sS --retry 2 --max-time 600 -A $userAgent]
        if {[llength $extraCurlArgs] > 0} { lappend cmd {*}$extraCurlArgs }
        lappend cmd -o $tmpFile $url
        lassign [::enginedl::runAsync_ $cmd $poll] status output
    } else {
        lassign [::enginedl::httpDownloadAsync_ $url $tmpFile $label $progressCmd $extraHeaders] status output
    }
    if {$status eq "cancel"} {
        catch {file delete -force $tmpFile}
        return {cancel ""}
    }
    if {$status ne "ok"} {
        catch {file delete -force $tmpFile}
        return [list error [expr {$output eq "" ? "Download failed" : $output}]]
    }
    if {![file exists $tmpFile] || [file size $tmpFile] == 0} {
        catch {file delete -force $tmpFile}
        return [list error "Downloaded file is empty"]
    }
    if {[file isdirectory $destFile]} {
        catch {file delete -force $tmpFile}
        return [list error "Destination path is a directory: $destFile"]
    }
    file rename -force $tmpFile $destFile
    return {ok ""}
}

proc ::enginedl::pollDownload_ {tmpFile expectedBytes label progressCmd} {
    set got [expr {[file exists $tmpFile] ? [file size $tmpFile] : 0}]
    set gotMb [format "%.1f MB" [expr {$got / 1048576.0}]]
    if {$expectedBytes > 0} {
        set totMb [format "%.1f MB" [expr {$expectedBytes / 1048576.0}]]
        set frac [expr {double($got) / double($expectedBytes)}]
        if {$frac > 1.0} { set frac 1.0 }
        ::enginedl::reportProgress_ $progressCmd "Downloading $label ($gotMb / $totMb)..." $frac
    } else {
        ::enginedl::reportProgress_ $progressCmd "Downloading $label ($gotMb)..." -1
    }
}

proc ::enginedl::urlHost_ {url} {
    if {[regexp -nocase {^https?://([^/:]+)} $url -> host]} {
        return [string tolower $host]
    }
    return ""
}

proc ::enginedl::httpDownloadAsync_ {url destFile label progressCmd {extraHeaders {}}} {
    variable activeJob
    variable cancelRequested
    variable userAgent
    if {$cancelRequested} { return {cancel ""} }
    if {[catch {::enginedl::registerHttps_} err]} {
        return [list error "curl is not available and Tcl TLS could not be loaded: $err"]
    }
    set origHost [::enginedl::urlHost_ $url]
    set curUrl $url
    for {set hop 0} {$hop < 6} {incr hop} {
        set hdrs [list User-Agent $userAgent]
        if {[llength $extraHeaders] > 0} {
            set curHost [::enginedl::urlHost_ $curUrl]
            foreach {hk hv} $extraHeaders {
                if {[string equal -nocase $hk "Authorization"] && $curHost ne $origHost} {
                    continue
                }
                lappend hdrs $hk $hv
            }
        }
        if {[catch {open $destFile wb} fd]} {
            return [list error $fd]
        }
        set activeJob(done) ""
        set activeJob(cancel) ""
        if {[catch {
            set tok [::http::geturl $curUrl -channel $fd -binary 1 -timeout 300000 \
                -headers $hdrs \
                -progress [list ::enginedl::httpProgress_ $label $progressCmd] \
                -command [list ::enginedl::httpDone_]]
        } err]} {
            catch {close $fd}
            return [list error $err]
        }
        set activeJob(cancel) [list ::http::reset $tok cancel]
        set closeErr ""
        try {
            vwait ::enginedl::activeJob(done)
            set activeJob(cancel) ""
            if {[catch {close $fd} cErr]} {
                set closeErr $cErr
            }
            set st [::http::status $tok]
            set code [::http::ncode $tok]
            set meta [::http::meta $tok]
            set err [::http::error $tok]
        } finally {
            set activeJob(cancel) ""
            catch {::http::cleanup $tok}
        }
        if {$activeJob(done) eq "cancel" || $st eq "cancel"} { return {cancel ""} }
        if {$closeErr ne ""} {
            return [list error "Failed to write $destFile: $closeErr"]
        }
        if {$st eq "ok" && $code in {301 302 303 307 308}} {
            set loc [::enginedl::httpLocation_ $meta]
            if {$loc ne "" && [string match -nocase "https://*" $loc]} {
                catch {file delete -force $destFile}
                set curUrl $loc
                continue
            }
        }
        if {$st ne "ok" || $code != 200} {
            return [list error [expr {$err ne "" ? $err : "HTTP $code"}]]
        }
        return {ok ""}
    }
    return [list error "Too many HTTP redirects"]
}

proc ::enginedl::httpProgress_ {label progressCmd token total current} {
    set gotMb [format "%.1f MB" [expr {$current / 1048576.0}]]
    if {$total > 0} {
        set totMb [format "%.1f MB" [expr {$total / 1048576.0}]]
        ::enginedl::reportProgress_ $progressCmd "Downloading $label ($gotMb / $totMb)..." \
            [expr {double($current) / double($total)}]
    } else {
        ::enginedl::reportProgress_ $progressCmd "Downloading $label ($gotMb)..." -1
    }
}

proc ::enginedl::httpDone_ {token} {
    variable activeJob
    if {$activeJob(done) eq ""} { set activeJob(done) "ok" }
}

# Return the shell command list to extract $archive into $destDir, or "".
proc ::enginedl::extractCommand {archive destDir} {
    set lower [string tolower $archive]
    if {[string match "*.tar.gz" $lower] || [string match "*.tgz" $lower]} {
        set tar [::enginedl::resolveTool tar]
        if {$tar ne ""} {
            return [list {*}$tar -xzf $archive -C $destDir]
        }
    }
    if {[string match "*.zip" $lower]} {
        set unzip [::enginedl::resolveTool unzip]
        if {$unzip ne ""} {
            return [list {*}$unzip -q -o $archive -d $destDir]
        }
        set tar [::enginedl::resolveTool tar]
        if {$tar ne ""} {
            return [list {*}$tar -xf $archive -C $destDir]
        }
        if {[info exists ::windowsOS] && $::windowsOS} {
            set ps [::enginedl::resolveTool powershell]
            if {$ps ne ""} {
                set psArchive [string map {' ''} $archive]
                set psDest [string map {' ''} $destDir]
                return [list {*}$ps -NoLogo -NoProfile -Command \
                    "Expand-Archive -Force -LiteralPath '$psArchive' -DestinationPath '$psDest'"]
            }
        }
    }
    if {[llength [info commands ::dbdownload::unpackCommand]]} {
        return [::dbdownload::unpackCommand $archive $destDir]
    }
    return ""
}

# Recursively locate files under $dir.
proc ::enginedl::listFilesRecursive_ {dir} {
    set found {}
    foreach f [glob -nocomplain -directory $dir -type f *] {
        lappend found $f
    }
    foreach sub [glob -nocomplain -directory $dir -type d *] {
        lappend found {*}[::enginedl::listFilesRecursive_ $sub]
    }
    return $found
}

# Locate the Stockfish binary inside an unpacked release directory.
proc ::enginedl::findStockfishBinary {dir isWin} {
    set candidates {}
    foreach f [::enginedl::listFilesRecursive_ $dir] {
        set tail [string tolower [file tail $f]]
        set ext [string tolower [file extension $f]]
        if {![string match "stockfish*" $tail]} { continue }
        if {$ext in {.txt .md .pdf .nnue .c .cpp .h .hpp .o .obj .zip .gz .tar .sh}} { continue }
        if {$isWin && $ext ne ".exe"} { continue }
        if {!$isWin && $ext eq ".exe"} { continue }
        lappend candidates $f
    }
    if {[llength $candidates] == 0} { return "" }
    # Prefer the largest matching binary (universal / main executable).
    set best [lindex $candidates 0]
    set bestSz [file size $best]
    foreach c [lrange $candidates 1 end] {
        set sz [file size $c]
        if {$sz > $bestSz} {
            set best $c
            set bestSz $sz
        }
    }
    return $best
}

# ########################################################################
# High-level installers
# Returns {ok presetName exePath} | {cancel ""} | {error message}
# ########################################################################

proc ::enginedl::installLocalEngine {key {progressCmd ""}} {
    ::enginedl::resetCancel
    set item [::enginedl::findLocalItem $key]
    if {[dict size $item] == 0} {
        return [list error "Unknown engine: $key"]
    }
    if {![dict get $item available]} {
        return [list error [dict get $item description]]
    }
    set kind [expr {[dict exists $item installKind] ? [dict get $item installKind] : "lucas"}]
    switch -- $kind {
        stockfish_archive {
            return [::enginedl::installStockfish_ $item $progressCmd]
        }
        github_binary {
            return [::enginedl::installGithubBinary_ $item $progressCmd]
        }
        default {
            return [::enginedl::installLucasBacked_ $item $progressCmd]
        }
    }
}

proc ::enginedl::installLucasOtherEngine {key {progressCmd ""}} {
    ::enginedl::resetCancel
    set item [::enginedl::findLucasOtherItem $key]
    if {[dict size $item] == 0} {
        return [list error "Unknown Lucas Chess engine: $key"]
    }
    if {![dict get $item available]} {
        return [list error [dict get $item description]]
    }
    return [::enginedl::installLucasBacked_ $item $progressCmd]
}

# Download and register a single-file binary engine from GitHub Releases.
proc ::enginedl::installGithubBinary_ {item progressCmd} {
    lassign [::enginedl::currentPlatform] platform os machine
    set isWin [expr {$platform eq "windows"}]
    set repo [dict get $item ghRepo]
    set patterns [dict get $item ghPatterns]
    set fallbackUrl [dict get $item ghFallbackUrl]
    set displayName [dict get $item name]

    set apiUrl "https://api.github.com/repos/$repo/releases/latest"
    set relUrl ""
    set relSize 0
    set assetName ""
    set relLabel $displayName

    lassign [::enginedl::fetchTextAsync_ $apiUrl \
        [list "Accept: application/vnd.github+json"] $progressCmd \
        "Checking latest $displayName release..."] st body
    if {$st eq "cancel"} { return {cancel ""} }
    if {$st eq "ok"} {
        set parsed [::enginedl::parseGithubRelease $body $patterns]
        if {[dict size $parsed] > 0} {
            set relUrl [dict get $parsed url]
            set relSize [dict get $parsed size]
            set assetName [dict get $parsed asset]
            set rName [dict get $parsed name]
            if {$rName ne ""} { set relLabel $rName }
        }
    }
    if {$relUrl eq ""} {
        if {$fallbackUrl eq ""} {
            return [list error "No matching prebuilt binary found for $displayName on this platform."]
        }
        set relUrl $fallbackUrl
        set assetName [file tail $fallbackUrl]
    }

    set destDir [file join [::enginedl::enginesRootDir] [dict get $item installDir]]
    file mkdir $destDir
    set finalBin [file join $destDir $assetName]

    lassign [::enginedl::downloadFileAsync $relUrl $finalBin $relLabel $relSize $progressCmd] st err
    if {$st ne "ok"} { return [list $st $err] }
    if {$::enginedl::cancelRequested} { return {cancel ""} }

    if {!$isWin} {
        catch {file attributes $finalBin -permissions 0755}
    }
    ::enginedl::reportProgress_ $progressCmd "Verifying $relLabel (UCI)..." -1
    set probe [::enginedl::probeUciEngine $finalBin "" $destDir]
    if {$::enginedl::cancelRequested} { return {cancel ""} }
    if {![dict get $probe ok]} {
        return [list error "Downloaded binary failed UCI startup test: [dict get $probe error]"]
    }
    if {[catch {::enginedl::registerLocalEngine $relLabel $finalBin $destDir [dict get $item elo]} preset]} {
        return [list error $preset]
    }
    ::enginedl::reportProgress_ $progressCmd "Installed $preset" 1.0
    return [list ok $preset $finalBin]
}

proc ::enginedl::installStockfish_ {item progressCmd} {
    variable stockfishApi
    variable stockfishFallbackVersion

    lassign [::enginedl::currentPlatform] platform os machine
    set isWin [expr {$platform eq "windows"}]
    set assetName [::enginedl::stockfishAssetName $platform $os $machine]

    set relUrl ""
    set relSize 0
    set relName "Stockfish $stockfishFallbackVersion"

    lassign [::enginedl::fetchTextAsync_ $stockfishApi \
        [list "Accept: application/vnd.github+json"] $progressCmd \
        "Checking latest Stockfish release..."] st body
    if {$st eq "cancel"} { return {cancel ""} }
    if {$st eq "ok"} {
        set parsed [::enginedl::parseStockfishRelease $body $assetName]
        if {[dict size $parsed] > 0} {
            set relUrl [dict get $parsed url]
            set relSize [dict get $parsed size]
            set relName [dict get $parsed name]
        }
    }
    if {$relUrl eq ""} {
        set relUrl [::enginedl::stockfishFallbackUrl $assetName]
    }

    set destDir [file join [::enginedl::enginesRootDir] [dict get $item installDir]]
    set workDir [file join $destDir "_tmp_[pid]_[clock seconds]"]
    file mkdir $workDir
    set archive [file join $workDir $assetName]

    try {
        lassign [::enginedl::downloadFileAsync $relUrl $archive $relName $relSize $progressCmd] st err
        if {$st ne "ok"} { return [list $st $err] }

        set extractDir [file join $workDir "unpacked"]
        file mkdir $extractDir
        set cmd [::enginedl::extractCommand $archive $extractDir]
        if {$cmd eq ""} {
            return [list error "No archive extractor (tar/unzip/7z) found for $assetName"]
        }
        ::enginedl::reportProgress_ $progressCmd "Extracting $assetName..." -1
        lassign [::enginedl::runAsync_ $cmd] st output
        if {$st ne "ok"} {
            return [list $st [expr {$output eq "" ? "Extraction failed" : $output}]]
        }
        if {$::enginedl::cancelRequested} { return {cancel ""} }

        set binSrc [::enginedl::findStockfishBinary $extractDir $isWin]
        if {$binSrc eq ""} {
            return [list error "Could not locate Stockfish binary inside $assetName"]
        }
        set finalBin [file join $destDir [file tail $binSrc]]
        if {[file isdirectory $finalBin]} {
            return [list error "Destination path is a directory: $finalBin"]
        }
        file copy -force $binSrc $finalBin
        if {!$isWin} {
            catch {file attributes $finalBin -permissions 0755}
        }
        ::enginedl::reportProgress_ $progressCmd "Verifying $relName (UCI)..." -1
        set probe [::enginedl::probeUciEngine $finalBin "" $destDir]
        if {$::enginedl::cancelRequested} { return {cancel ""} }
        if {![dict get $probe ok]} {
            return [list error "Downloaded Stockfish binary failed UCI startup test: [dict get $probe error]"]
        }
        if {[catch {::enginedl::registerLocalEngine $relName $finalBin $destDir [dict get $item elo]} preset]} {
            return [list error $preset]
        }
        ::enginedl::reportProgress_ $progressCmd "Installed $preset" 1.0
        return [list ok $preset $finalBin]
    } finally {
        catch {file delete -force $workDir}
    }
}

proc ::enginedl::installLucasBacked_ {item progressCmd} {
    variable lucasGithubApi
    variable lucasGithubBase

    lassign [::enginedl::currentPlatform] platform os machine
    set isWin [expr {$platform eq "windows"}]
    set osDir [expr {$isWin ? "win32" : "linux"}]
    set folder [dict get $item lucasFolder]
    set exeName [dict get $item lucasExe]
    set displayName [dict get $item name]
    set key [dict get $item key]
    set installKind [expr {[dict exists $item installKind] ? [dict get $item installKind] : "lucas"}]
    set destDir [file join [::enginedl::enginesRootDir] [dict get $item installDir]]

    set apiUrl "$lucasGithubApi/bin/OS/$osDir/Engines/$folder"
    lassign [::enginedl::fetchTextAsync_ $apiUrl \
        [list "Accept: application/vnd.github+json"] $progressCmd \
        "Fetching file list for $displayName..."] st json
    if {$st eq "cancel"} { return {cancel ""} }

    set filesToDl {}
    set skipExts {.7z .zip .tar.gz .tar .tgz .sh .md}
    if {$st eq "ok"} {
        set objPat {\{[^\}]*"name"\s*:\s*"([^"]+)"[^\}]*"size"\s*:\s*(\d+)[^\}]*"download_url"\s*:\s*("null"|"([^"]+)")[^\}]*\}}
        foreach {_ fname fsize nullOrUrl dlUrl} [regexp -all -inline $objPat $json] {
            if {$nullOrUrl eq "null" || $dlUrl eq ""} { continue }
            set skip 0
            foreach ext $skipExts {
                if {[string match -nocase "*$ext" $fname]} { set skip 1; break }
            }
            # Skip Lucas Chess opening books when downloading Maia weights.
            if {$key eq "maia" && [string match -nocase "*.bin" $fname]} { set skip 1 }
            if {!$skip} { lappend filesToDl [list $fname $dlUrl $fsize] }
        }
    } elseif {$installKind eq "lucas_other"} {
        foreach pat {%f.rc %f.ini %f.cfg %f.bin} {
            set cf [string map [list %f $folder] $pat]
            set encCf [string map {" " "%20"} $cf]
            lappend filesToDl [list $cf "$lucasGithubBase/$osDir/Engines/$folder/$encCf" 0]
        }
    }

    # Ensure primary executable (which may live in a subfolder like Windows/...)
    # and required weights/libs are included even if GitHub API was rate-limited.
    set hasExe 0
    foreach fInfo $filesToDl {
        if {[lindex $fInfo 0] eq $exeName} { set hasExe 1; break }
    }
    if {!$hasExe} {
        set encExe [string map {" " "%20"} $exeName]
        lappend filesToDl [list $exeName "$lucasGithubBase/$osDir/Engines/$folder/$encExe" 0]
        if {$key eq "lc0" && !$isWin} {
            foreach extra {791556.pb.gz liblc0_lib.so libopenblas_pthreads.so.0 libgfortran.so.4 libquadmath.so.0} {
                lappend filesToDl [list $extra "$lucasGithubBase/$osDir/Engines/$folder/$extra" 0]
            }
        } elseif {$key eq "maia"} {
            foreach eloTag {1100 1200 1300 1400 1500 1600 1700 1800 1900 2200} {
                set wf "maia-${eloTag}.pb.gz"
                lappend filesToDl [list $wf "$lucasGithubBase/$osDir/Engines/$folder/$wf" 0]
            }
        }
    }

    file mkdir $destDir
    set exePath ""
    set weightsPath ""
    set maiaDefaultWeights ""
    set failedRequired {}
    set idx 0
    set totalFiles [llength $filesToDl]
    foreach fInfo $filesToDl {
        incr idx
        lassign $fInfo fname dlUrl fsize
        set destFile [file join $destDir {*}[file split $fname]]
        set lowerName [string tolower $fname]
        set isExe [expr {$fname eq $exeName || [file tail $fname] eq $exeName}]
        set isRuntimeLib [expr {[string match "*.dll" $lowerName] || [string match "*.so" $lowerName] || [string match "*.so.*" $lowerName]}]
        if {[file isdirectory $destFile]} {
            if {$isExe} { return [list error "Destination path is a directory: $destFile"] }
            continue
        }
        set label "$displayName ($idx/$totalFiles: $fname)"
        lassign [::enginedl::downloadFileAsync $dlUrl $destFile $label $fsize $progressCmd] st err
        if {$st eq "cancel"} { return {cancel ""} }
        if {$st ne "ok"} {
            if {$isExe} { return [list error "$fname: $err"] }
            if {($key eq "lc0" && ($isRuntimeLib || [string match "*.pb.gz" $lowerName])) || \
                ($key eq "maia" && ($isRuntimeLib || [string match "*.pb.gz" $lowerName]))} {
                lappend failedRequired "$fname ($err)"
            }
            continue
        }
        if {$isExe} {
            set exePath $destFile
            if {!$isWin} { catch {file attributes $destFile -permissions 0755} }
        }
        if {[string match "*.pb.gz" $lowerName]} {
            if {$weightsPath eq ""} { set weightsPath $destFile }
            if {[string tolower [file tail $fname]] eq "maia-1500.pb.gz"} {
                set maiaDefaultWeights $destFile
            }
        }
    }

    if {$::enginedl::cancelRequested} { return {cancel ""} }
    if {$exePath eq "" || ![file exists $exePath]} {
        return [list error "Could not download engine binary: $exeName"]
    }
    if {[llength $failedRequired] > 0} {
        return [list error "Missing required $displayName bundle files: [join $failedRequired {, }]"]
    }
    if {$key in {lc0 maia} && ($weightsPath eq "" || ![file exists $weightsPath])} {
        return [list error "Could not download neural network weights (.pb.gz) for $displayName."]
    }

    set uciOpts {}
    set launchPath $exePath
    if {$key eq "lc0"} {
        if {!$isWin} {
            # Create a self-contained POSIX launcher so bundled OpenBLAS/lc0 shared libs
            # and weights resolve without requiring system-wide installation.
            set wrapper [file join $destDir "lc0-run.sh"]
            set fh [open $wrapper w]
            fconfigure $fh -translation lf
            puts $fh "#!/bin/sh"
            puts $fh {DIR="$(cd "$(dirname "$0")" && pwd)"}
            puts $fh {export LD_LIBRARY_PATH="$DIR${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"}
            set wTail [file tail $weightsPath]
            puts $fh "exec \"\$DIR/[file tail $exePath]\" \"--weights=\$DIR/$wTail\" \"\$@\""
            close $fh
            catch {file attributes $wrapper -permissions 0755}
            set launchPath $wrapper
        } else {
            lappend uciOpts [list WeightsFile $weightsPath]
        }
    } elseif {$key eq "maia"} {
        set chosenWeights [expr {$maiaDefaultWeights ne "" ? $maiaDefaultWeights : $weightsPath}]
        lappend uciOpts [list WeightsFile $chosenWeights]
        if {!$isWin && [llength [glob -nocomplain -directory $destDir *.so *.so.*]] > 0} {
            set wrapper [file join $destDir "maia-run.sh"]
            set fh [open $wrapper w]
            fconfigure $fh -translation lf
            puts $fh "#!/bin/sh"
            puts $fh {DIR="$(cd "$(dirname "$0")" && pwd)"}
            puts $fh {export LD_LIBRARY_PATH="$DIR${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"}
            puts $fh "exec \"\$DIR/[file tail $exePath]\" \"\$@\""
            close $fh
            catch {file attributes $wrapper -permissions 0755}
            set launchPath $wrapper
        }
    }

    set regName $displayName
    set regWorkDir [file dirname $launchPath]
    ::enginedl::reportProgress_ $progressCmd "Verifying $displayName (UCI)..." -1
    set probe [::enginedl::probeUciEngine $launchPath "" $regWorkDir]
    if {$::enginedl::cancelRequested} { return {cancel ""} }
    if {![dict get $probe ok]} {
        return [list error "Downloaded binary failed UCI startup test: [dict get $probe error]"]
    }
    set matchByName 0
    set limits {}
    if {$installKind eq "lucas_other"} {
        set regName "Lucas Chess $displayName"
        set matchByName 1
        # A depth=N variant's Elo is calibrated at that depth: without the
        # limit the preset would play at the engine's full strength.
        if {[regexp {^depth=(\d+)$} [dict get $item lucasConfig] -> depth]} {
            set limits [dict create depth $depth]
        }
    }
    if {[catch {::enginedl::registerLocalEngine $regName $launchPath $regWorkDir \
        [dict get $item elo] $uciOpts $matchByName $limits} preset]} {
        return [list error $preset]
    }
    ::enginedl::reportProgress_ $progressCmd "Installed $preset" 1.0
    return [list ok $preset $launchPath]
}
