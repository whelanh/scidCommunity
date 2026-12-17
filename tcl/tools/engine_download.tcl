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

# Returns list of dicts describing archive / sparring engines from the
# Lucas Chess R collection, excluding entries already covered by the curated
# Local FOSS catalog (Stockfish, Lc0, Maia, Gaia).
proc ::enginedl::lucasOtherCatalog {{platformInfo ""}} {
    variable lucasExcludedFolders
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

        set lucasElo ""
        if {$lelo_min ne "" && $lelo_max ne ""} {
            set lucasElo "$lelo_min - $lelo_max"
            if {$config ne ""} { append lucasElo "  ($config)" }
        } elseif {$config ne ""} {
            set lucasElo $config
        }

        if {$avail} {
            set desc "Archive / sparring UCI engine from the Lucas Chess R6 collection (ELO $elo)."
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
            elo $elo \
            lucasElo $lucasElo \
            lucasConfig $config \
            available $avail \
            website "https://github.com/lukasmonk/lucaschessR6" \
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
