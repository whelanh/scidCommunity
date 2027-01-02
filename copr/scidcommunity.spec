# Commit hash from github branch
# (the macros must be defined before Release uses shortcommit)
%global commit 9a497a581a9d49f28ece07f058b952b5ef1c0133
%global shortcommit %(c=%{commit}; echo ${c:0:7})

Name:           scidcommunity
Version:        5.1.5.03
Release:        1.git%{shortcommit}%{?dist}
Summary:        Chess database application with play and training functionality

License:        GPL-2.0-or-later
URL:            https://github.com/whelanh/scidCommunity
Source0:        https://github.com/whelanh/scidCommunity/archive/%{commit}/scidCommunity-%{commit}.tar.gz
# The scid-web page, built from web/ by the release workflow (COPR builds have
# no network, so npm cannot run here).
Source1:        https://github.com/whelanh/scidCommunity/releases/download/v%{version}/scid-web-frontend-%{version}.tar.gz

BuildRequires:  cmake
BuildRequires:  gcc-c++
BuildRequires:  tcl-devel >= 8.6
BuildRequires:  tk-devel >= 8.6
BuildRequires:  desktop-file-utils
BuildRequires:  libappstream-glib
# scid-web, the browser interface
BuildRequires:  cpp-httplib-devel
BuildRequires:  json-devel

Requires:       tcl >= 8.6
Requires:       tk >= 8.6
# curl is used for HTTPS requests to the Lichess/Chess.com APIs
Requires:       curl

%description
ScidCommunity is a chess database application based on Scid (Shane's Chess
Information Database). With ScidCommunity you can maintain a database of chess
games, search games by many criteria, view graphical trends, and produce
printable reports on players and openings. 

ScidCommunity offers enhancements including improved header search with saved
layouts, engine depth and move time controls, TWIC game downloads, and
integration with online chess platforms like Chess.com and Lichess.

%prep
# GitHub archive creates directory named: scidCommunity-<commit>
%autosetup -n scidCommunity-%{commit}
mkdir -p web/dist
tar -xzf %{SOURCE1} -C web/dist

%build
%cmake \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_CXX_FLAGS="%{optflags}" \
    -DBUILD_SHARED_LIBS=OFF \
    -DCPACK_PACKAGE_VERSION=%{version} \
    -DCMAKE_INSTALL_PREFIX=/usr \
    -DBUILD_WEB_UI=ON
%cmake_build

%install
%cmake_install

%check
desktop-file-validate %{buildroot}%{_datadir}/applications/io.github.whelanh.scidCommunity.desktop
appstream-util validate-relax --nonet %{buildroot}%{_metainfodir}/io.github.whelanh.scidCommunity.appdata.xml

%files
%license COPYING
%doc README.md
%{_bindir}/scidCommunity
%{_bindir}/phalanx-scid
%{_bindir}/scid-web
%{_datadir}/scid/
%{_datadir}/applications/io.github.whelanh.scidCommunity.desktop
# CMakeLists.txt installs data/icons/hicolor (PNG sizes; the scalable SVG is
# not installed because appstreamcli cannot read it). Accept any icon size or
# format the build produces instead of hard-coding one path.
%{_datadir}/icons/hicolor/*/apps/io.github.whelanh.scidCommunity.*
%{_metainfodir}/io.github.whelanh.scidCommunity.appdata.xml

%changelog
* Sat Jan 02 2027 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.5-03
- "New Quick Search feature; Game Review and other refinements"
* Thu Dec 31 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.5-02
- "Faster windows; graph and web enhancements"
* Wed Dec 30 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.5-01
- "New annotator and eco search features; bug fixes"
* Mon Dec 28 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.5-00
- "New Opening Builder, various UI enhancements"
* Sat Dec 26 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-99
- "Copy-paste, search from Game List enhancement"
* Fri Dec 25 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-98
- "Game Review Coach enhancement and bug fixes"
* Thu Dec 24 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-97
- "UI improvements"
* Wed Dec 23 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-96
- "Coach, theme, translations improvements and bug fixes"
* Tue Dec 22 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-95
- "Small fixes"
* Sun Dec 20 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-94
- "Multi-DB search and e-board refinements"
* Sat Dec 19 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-93
- "New feature follow-ups"
* Fri Dec 18 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-92
- "Download Manager, scid-web enhancements, others"
* Mon Dec 14 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-91
- "Web, e-board, Game Review enhancements"
* Sun Dec 13 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-90
- "Various enhancements and fixes"
* Sat Dec 12 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-89
- "Web interface (scid-web) from Tony Acero; opening book fixes; translations"
* Fri Dec 11 2026 Hugh Whelan <brickhousedevelopers@gmail.com. - 5.1.4-88
- "Search refinements; e-board support"
* Thu Dec 10 2026 Hugh Whelan <brickhousedevelopers@gmail.com. - 5.1.4-87
- "Various enhancements and fixes"
* Tue Dec 08 2026 Hugh Whelan <brickhousedevelopers@gmail.com. - 5.1.4-86
- "Startup speed; Chess 960 tags; Lichess Tournament fix"
* Mon Dec 07 2026 Hugh Whelan <brickhousedevelopers@gmail.com. - 5.1.4-85
- ".2cbh Chess 960 exports; various UI refinements; translations"
* Sat Dec 05 2026 Hugh Whelan <brickhousedevelopers@gmail.com. - 5.1.4-84
- "Export .scid DB to ChessBase .c2bh; misc. enhancements"
* Fri Dec 04 2026 Hugh Whelan <brickhousedevelopers@gmail.com. - 5.1.4-83
- "Enhancements for multiple DB search; theme display improvements etc."
* Thu Dec 03 2026 Hugh Whelan <brickhousedevelopers@gmail.com. - 5.1.4-82
- "Game Review refinements; new Database button for multiple DB searches"
* Wed Dec 02 2026 Hugh Whelan <brickhousedevelopers@gmail.com. - 5.1.4-81
- "CQL search across multiple databases; PGN compliant export for columns; Edit Info button"
* Mon Nov 30 2026 Hugh Whelan <brickhousedevelopers@gmail.com. - 5.1.4-80
- "Header search across multiple DBs; Woodpecker refinements; Import from ChessBase files"
* Sat Nov 28 2026 Hugh Whelan <brickhousedevelopers@gmail.com. - 5.1.4-79
- "More Woodpecker options; translations; fixes"
* Fri Nov 27 2026 Hugh Whelan <brickhousedevelopers@gmail.com. - 5.1.4-78
- "Add position search to the headless API"
* Thu Nov 26 2026 Hugh Whelan <brickhousedevelopers@gmail.com. - 5.1.4-77
- "Woodpecker focus fix"
* Thu Nov 26 2026 Hugh Whelan <brickhousedevelopers@gmail.com. - 5.1.4-76
- "Woodpecker refinements; 3 new themes"
* Tue Nov 24 2026 Hugh Whelan <brickhousedevelopers@gmail.com. - 5.1.4-75
- "Improved language translations; bug fixes"
* Sun Nov 22 2026 Hugh Whelan <brickhousedevelopers@gmail.com. - 5.1.4-74
- "Danish translation added by eborgbjerg; assign engines to Engine Windows"
* Sat Nov 21 2026 Hugh Whelan <brickhousedevelopers@gmail.com. - 5.1.4-73
- "New Woodpecker training method feature under the Play menu"
* Thu Nov 19 2026 Hugh Whelan <brickhousedevelopers@gmail.com. - 5.1.4-72
- "CQL tabbed query builder; database load speed up"
* Wed Nov 18 2026 Hugh Whelan <brickhousedevelopers@gmail.com. - 5.1.4-71
- "Variations Window shows only 1 plie if Hide Next Move is on"
* Wed Nov 18 2026 Hugh Whelan <brickhousedevelopers@gmail.com. - 5.1.4-70
- "Board Screenshot includes user drawn arrows, squares; CQL fix for variations"
* Tue Nov 17 2026 Hugh Whelan <brickhousedevelopers@gmail.com. - 5.1.4-69
- "CQL search; Board Screenshot; Game Review refinements, etc."
* Mon Nov 16 2026 Hugh Whelan <brickhousedevelopers@gmail.com. - 5.1.4-68
- "new search sequence search capability; elo calibration"
* Sun Nov 15 2026 Hugh Whelan <brickhousedevelopers@gmail.com. - 5.1.4-67
- "Tree View speed; load last mask; epd rework; cleanup"
* Sat Nov 14 2026 Hugh Whelan <brickhousedevelopers@gmail.com. - 5.1.4-66
- "Engine line display enhancement; misc. refinements"
* Fri Nov 13 2026 Hugh Whelan <brickhousedevelopers@gmail.com. - 5.1.4-65
- "CTG to .obr converter; various refinements"
* Thu Nov 12 2026 Hugh Whelan <brickhousedevelopers@gmail.com. - 5.1.4-64
- ".obr reader; PGN options; various fixes"
* Thu Nov 12 2026 Hugh Whelan <brickhousedevelopers@gmail.com. - 5.1.4-63
- "Game Review and epd analysis enhancements"
* Wed Nov 11 2026 Hugh Whelan <brickhousedevelopers@gmail.com. - 5.1.4-62
- "New Lichess Study uploader; retire Analysis Engine window"
* Mon Nov 9 2026 Hugh Whelan <brickhousedevelopers@gmail.com. - 5.1.4-60
- "Various bug fixes"
* Sun Nov 8 2026 Hugh Whelan <brickhousedevelopers@gmail.com. - 5.1.4-58
- "Add additional sound move themes from Lichess, etc."
* Sat Nov 7 2026 Hugh Whelan <brickhousedevelopers@gmail.com. - 5.1.4-57
- "Fixes: color display; repetition notifications; Windows downloader"
* Fri Nov 6 2026 Hugh Whelan <brickhousedevelopers@gmail.com. - 5.1.4-56
- "Play-from-here button in Engine Window; engine noted in comments/PGN header"
* Thu Nov 5 2026 Hugh Whelan <brickhousedevelopers@gmail.com. - 5.1.4-55
- "Update checker; option to strip imported comments; multi-colored Review comments"
* Wed Nov 4 2026 Hugh Whelan <brickhousedevelopers@gmail.com. - 5.1.4-54
- "Translations added for Game Summary/Coach Comments"
* Tue Nov 3 2026 Hugh Whelan <brickhousedevelopers@gmail.com. - 5.1.4-53
- "Hot-key fix for non-US keyboards"
* Sun Nov 1 2026 Hugh Whelan <brickhousedevelopers@gmail.com. - 5.1.4-52
- "Fix focus of Move Comment button to highlighted move"
* Sat Oct 31 2026 Hugh Whelan <brickhousedevelopers@gmail.com. - 5.1.4-50
- "No take-back if Coach not watching in Play vs. Engine"
* Tue Oct 27 2026 Hugh Whelan <brickhousedevelopers@gmail.com. - 5.1.4-49
- "Improved database lock; Fresca pieces added; Paste Fen button fix"
* Sun Oct 25 2026 Hugh Whelan <brickhousedevelopers@gmail.com. - 5.1.4-48
- "Update translations"
* Sat Oct 24 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-47
- "Enable saving multiple custom board color sets; enhance training in Tree View"
* Fri Oct 23 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-46
- "Various bug fixes"
* Thu Oct 22 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-45
- "New feature: Search Comments under the Search menu (includes searching variations)"
* Wed Oct 21 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-44
- "Fix Tree View training bug; Ctrl+Alt+0 enters null move; Left+click hold lifts piece"
* Wed Oct 21 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-43
- "Add a Presentation Board that syncs with the main Board Display"
* Wed Oct 21 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-42
- "Ctrl+Shift+A instantly annotates game from Engine Windows"
* Tue Oct 20 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-41
- "Fix Lichess upload bug for long games"
* Sun Oct 18 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-40
- "More options to resize Lichess Opening Explorer; Shift+click to toggle drawn arrows/square highlights"
* Sat Oct 17 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-38
- "Fix broken hot key assignments; don't hide scidCommunity when using the eyedropper color choosers"
* Fri Oct 16 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-37
- "Keyboard focus and marker persistence enhancements"
* Tue Oct 13 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-35
- "Change icons in PGN Window; add vertical scrollbars to Header Search window"
* Mon Oct 12 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-34
- "Minor fixes/enhancements"
* Sun Oct 11 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-32
- "Minor fixes"
* Sat Oct 10 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-31
- "Adjust color control keys; spacebar makes running engine move; user preference for PV length display"
* Fri Oct 9 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-30
- "Adopt Lichess style hot keys for square and arrow colors"
* Thu Oct 8 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-29
- "Adopt hollow square outline as default chessboard marker"
* Fri Oct 2 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-28
- "Fix Import my Lichess feature"
* Thu Oct 1 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-27
- "KDE/X11 fix for color picker to set board square colors"
* Sun Sep 27 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-25
- "Add color picker to set board square colors"
* Fri Sep 25 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-24
- "Reorganize arrow preferences and colors of multi-PV engine arrows"
* Thu Sep 24 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-23
- "Add diagrams to rtf export and fix Lichess Tournament monitoring"
* Thu Sep 24 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-22
- "Fix chess.com import"
* Wed Sep 23 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-21
- "Improve Game Comment and fix html plus java export"
* Wed Sep 23 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-20
- "Add extensive formatting options to Comment Editor window; export & import to .rtf files"
* Tue Sep 22 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-19
- "Fix training move feature in Tree Window to make it easier to go back to earlier moves"
* Tue Sep 22 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-18
- "Fix training move feature in Tree Window"
* Sat Sep 19 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-17
- "Adopt Player Name setup from Scid vs. PC"
* Thu Sep 10 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-15
- "Add a strip comments, not annotations option to right-click menu in the Game List Window"
* Wed Sep 09 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-14
- "Enable importing chess.com, Lichess, and PGN games into existing database; no duplicates"
* Wed Sep 09 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-13
- "Update AI model choices and queries for AI generated commentary"
* Tue Sep 08 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-12
- "Enable right-clicking multiple games in the Game List window to strip comments/variations"
* Sun Sep 06 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-10
- "Enable viewing up to 3 books in the Book Window"
* Fri Sep 04 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-09
- "Combine Analysis Graph/Time Analysis Graph"
* Wed Sep 02 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-08
- "Bug fix for adding games/database to masks"
* Wed Sep 02 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-07
- "Bug fix for chess.com and Lichess game importers"
* Sat Aug 29 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-06
- "Bug fix for pawn promotion"
* Fri Aug 28 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-05
- "Add additional board colors and 3D pieces from https://codeberg.org/scid/scid.git"
* Thu Aug 27 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-03
- "Bug fix: in Play vs. Engine feature"
* Mon Aug 24 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-02
- "Enable NAG search from the Tree View menu by right-clicking a move showing annotations"
* Mon Aug 24 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-01
- "Bug fix: lighter fonts for dark themes"
* Sun Aug 23 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.4-00
- "Add column to epd analyze positions report showing time reported best move found"
* Mon Aug 17 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-99
- "Adopt Arena-style multiPV output in the Analysis Engine Window"
* Thu Aug 13 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-97
- "Further improvements to the LSS and ICCF game lists"
* Wed Aug 12 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-96
- "Improvements to the LSS and ICCF game lists"
* Tue Aug 11 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-95
- "Adds a new feature to play on the ICCF Server"
* Tue Aug 11 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-94
- "Adds a new feture to play on the Lechenicher SchachServer (LSS)"
* Mon Aug 03 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-93
- "Make Lichess Eval window moves clickable and auto-refresh (if window left open)"
* Sun Aug 02 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-92
- "Add ability to toggle on NAG annotations in the Tree Window"
* Sat Aug 01 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-91
- "Add average length to Tree Window"
* Thu Jul 30 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-89
- "Fix variations window behavior for conventional WMs"
* Wed Jul 29 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-88
- "Fix variations window behavior for tiling WMs"
* Tue Jul 28 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-87
- "Improve pop up window behavior for tiling WMs"
* Mon Jul 27 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-86
- "Engine Window layout save"
* Fri Jul 24 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-85
- "Restore repetition check"
* Thu Jul 23 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-84
- "Add ability to undock main Board; easily re-dock all windows"
* Tue Jul 21 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-83
- "Code cleanup; add Board to Windows menu"
* Mon Jul 20 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-82
- "Add 3D piece set; enable saving undocked board layout"
* Sun Jul 19 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-81
- "Enable drag and drop of database, PGN and epd files into scidCommunity"
* Sat Jul 18 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-80
- "Fix coaching in Play versus Engine"
* Fri Jul 17 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-78
- "More Epd window and Play versus Engine refinements"
* Fri Jul 17 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-77
- "Epd window and Play versus Engine refinements"
* Thu Jul 16 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-76
- "Speed up program start up"
* Thu Jul 16 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-74
- "Various refinements and bug fixes (for Windows)"
* Wed Jul 15 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-72
- "Add Lucas Chess engine installs; consolidate Tactical and Serious Game play"
* Sun Jul 12 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-70
- "EPD report fix"
* Sat Jul 11 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-69
- "Fix bug in .epd txt report"
* Sat Jul 11 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-68
- "Restore translated Tips of the Day"
* Fri Jul 10 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-67
- "Add dedicated .epd analysis window"
* Thu Jul 09 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-65
- "Add translated help files"
* Wed Jul 08 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-64
- "Improve Polish translations and add Polish help file"
* Mon Jul 06 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-63
- "Fix arrow display if engine started from evaluation bar"
* Sun Jul 05 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-61
- "Fix engine reporting issue (integer overflow)"
* Sun Jun 28 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-59
- "Include translated Tip of The Day"
* Fri Jun 26 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-58
- "Include user-corrected Polish translation file"
* Tue Jun 23 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-57
- "Allow multiple simultaneous Analysis Windows"
* Tue Jun 16 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-56
- "Add new 3D Board window"
* Sat Jun 13 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-53
- "Enable engine settings to be save for Serious Game"
* Sat Jun 13 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-52
- "Add new Lichess Puzzles feature under Play menu"
* Thu Jun 11 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-51
- "Restore caching of local evaluations in engine window"
* Thu Jun 11 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-50
- "Add repeat reverse, draw and resign options for engine tournaments"
* Tue Jun 09 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-48
- "Improve engine config and adopt PGN Viewer from Uwe"
* Sun Jun 07 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-44
- "Add Tablebase window; Add engine tournament from Uwe"
* Sat Jun 06 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-43
- "Add missing theme files"
* Sat Jun 06 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-42
- "Bug fixes"
* Fri Jun 05 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-41
- "Bundle Uwe's dark themes and icons"
* Fri Jun 05 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-40
- "Import some board display improvements from Uwe/codeberg/myscid"
* Tue May 26 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-38
- "Enable local language sounds if they exist; tied to language choice"
* Fri May 22 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-36
- "Fix saving Tree depth preference"
* Thu May 21 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-35
- "Translation updates"
* Mon May 18 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-34
- "Add Delete/Cntrl + x to Game menu"
* Sun May 17 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-33
- "Assign Cntrl + x to delete games in Game List window"
* Wed May 13 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-32
- "Add translations for Lichess OpenExplore button"
* Tue May 12 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-31
* Tue May 12 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-30
- "Refine Lichess OpenExplore button in the PGN"
* Mon May 11 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-29
- "Add Lichess OpenExplore button to PGN window to access Lichess Opening Explorer data"
* Sat May 9 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-27
- "Add Berlin piece set"
* Fri May 8 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-26
- "Add Bulgarian language translation"
* Thu May 7 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-25
- "Translation completions"
* Thu May 7 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-24
- "Allow users to choose FICS background and text color in the Options/Preferences menu"
* Wed May 6 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-23
- "Allow users to rename and delete custom Game List window layouts"
* Fri May 1 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-22
- "Change language encodings"
* Thu Apr 30 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-20
- "Improve word wrap in Board comment box; update Portuguese translation"
* Thu Apr 30 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-19
- "Add new Win graph to Rel. Filter Graph suite"
* Wed Apr 29 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-18
- "Bring Batch Annotation output inline with Analysis window output"
* Tue Apr 28 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-17
- "Refine batch annotation feature"
* Mon Apr 27 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-16
- "Add batch annotation feature; update dark theme cursor"
* Sat Apr 25 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-14
- "Fix evaluation bar when Engine Window open"
* Thu Apr 23 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-12
- "Improve help; allow reference database in Opening Report; bug fixes"
* Wed Apr 22 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-11
- "Add 3 new language options"
* Wed Apr 22 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-10
- "Fix ratings column labels in FICS Players tab"
* Tue Apr 21 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-09
- "Fix crosstable flags, file dialog, 'best move' notation in Lichess Table Base dialog"
* Sun Apr 19 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-08
- "Add language"
* Fri Apr 17 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-07
- "Fix crash when no games loaded on open"
* Fri Apr 17 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-06
- "Fix Load Next and Previous Game in Game List window"
* Thu Apr 16 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-05
- "Improved translations; Rel. Graph axis formatting"
* Sat Apr 11 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-04
- "Revise Relative Filter Graph"
* Fri Apr 10 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-03
- "Rel. Filter graph fix + improved translations"
* Fri Apr 10 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.3-02
- "Improved translations"
* Thu Apr 9 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-97
- "Fix gamelist ordering on auto-load"
* Wed Apr 8 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-96
- "Simplify manual time entry; improve German translation"
* Tue Apr 7 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-95
- "Fix mouse wheel bindings in Board display"
* Tue Apr 7 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-93
- "Security enhancements (no functional change)"
* Mon Apr 6 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-92
- "Remove auto-scroll on double-click in the Gamelist window"
* Mon Apr 6 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-90
- "Speed enhancements + game selection fix"
* Sun Apr 5 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-89
- "Fix issue with multi-game select in Gamelist Window"
* Sat Apr 4 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-88
- "Persist multiple game choices in Gamelist Window; revert no compaction while Engine Window open"
* Sat Apr 4 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-87
- "Allow Ctrl + mouse click and Shift + mouse click to select multiple games in Gamelist Window"
* Fri Apr 3 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-86
- "Minor fixes to time recording in Serious games and Time Analysis graph labels"
* Tue Mar 31 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-85
- "Fix loading of informant values"
* Mon Mar 30 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-84
- "Add rotate board button; add default informant labels to Preferences menu"
* Sat Mar 28 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-83
- "Add ability to use wildcards in custom photo names"
* Sat Mar 28 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-81
- "Simplify custom photo usage (png and gif)"
* Thu Mar 26 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-80
- "Complete overhaul and update of Opening Report"
* Thu Mar 26 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-79
- "Add ability to show evaluation symbols; update Help files"
* Thu Mar 26 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-78
- "Add Invert Search button to the Header Search window"
* Wed Mar 25 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-77
- "Fix mask feature in the Tree Window"
* Tue Mar 24 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-73
- "Enable THP support for Linux users"
* Mon Mar 23 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-72
- "Security hardening"
* Mon Mar 23 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-69
- "Link Load Game features to the Game List Window"
* Sat Mar 21 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-68
- "Expand .lock message + translate"
* Fri Mar 20 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-67
- "Various fixes, local language translations"
* Thu Mar 19 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-65
- "Add new themes and modularize theme handling"
* Wed Mar 18 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-63
- "Add time analysis graphs and time input; add base corruption safeguard"
* Tue Mar 17 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-62
- "Added options for Tactical Game play"
* Sat Mar 14 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-61
- "Improved Portuguese translation and improved AI comment prompts"
* Fri Mar 13 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-52
- "Fix navigation issue with the board arrow keys at variations"
* Thu Mar 12 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-51
- "Move AI comment buttons to Engine Window and add Portuguese piece encoding"
* Thu Mar 12 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-50
- "Restore in-memory caching of engine results in the Engine Window"
* Wed Mar 11 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-49
- "Engine score regraph redrawn when user selects a new game"
* Wed Mar 11 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-48
- "Added Game Accuracy labels in the Engine Score chart in the Engine Window"
* Mon Mar 09 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-44
- "Add move navigation from the score graph in the Engine Window"
* Mon Mar 09 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-41
- "Add Scid score graph to the Engine Window"
* Sun Mar 08 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-40
- "Honor user preference for no arrows in analysis/engine windows; add move sounds"
* Sat Mar 07 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-39
- "Added tree information to Auto Comment prompts and incorporated upstream changes"
* Thu Mar 05 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-38
- "Added local language support for Auto Comment buttons"
* Thu Mar 05 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-37
- "Final improvements for prompts used for the Auto Comment buttons"
* Wed Mar 04 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-36
- "Refinements to prompts used in Auto Comment buttons"
* Tue Mar 03 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-35
- "Add Auto Comment buttons to the PGN and Analysis Engine windows"
* Fri Feb 27 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-33
- "Added stored evaluations panel to top of the Engine Window"
* Thu Feb 26 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-32
- "Added new Lichess Eval button in PGN window to look up stored evals"
* Tue Feb 24 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-31
- "Changes made for Flatpak version"
* Sun Feb 22 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-25
- "Add more audio packages to Snap build, translation additions"
* Sat Feb 21 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-24
- "Fix audio set up for move announcements/move sounds"
* Tue Feb 17 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-23
- "Update Tip Of The Day"
* Wed Feb 11 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-22
- "Continue to correct outdated and inaccurate help files"
* Wed Feb 11 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-21
- "Update help files for new features"
* Mon Feb 9 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-20
- "Add headless API: no impact to GUI users"
* Sun Feb 8 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-19
- "Refine Lichess Table Base button reporting of partial 8-man tablebase results"
* Thu Feb 5 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-18
- "Add column to Tree View window showing gross percentage of wins for side to move"
* Wed Feb 4 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-17
- "fix translations for new features"
* Wed Feb 4 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-16
- "Update language files for new functions"
* Tue Feb 3 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-14
- "Allow multiple move sequences in the Tree Window"
* Tue Feb 3 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-13
- "Improved HTML and HTML+JavaScript Exports"
* Mon Feb 2 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-10
- "Removed out of date LaTex code, modernized cpp code and updated help files"
* Sun Feb 1 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-09
- "Cleanup Export game to HTML options and remove Latex option"
* Tue Jan 27 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-08
- "Change Options/Language list to local words for language"
* Mon Jan 26 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-07
- "Add Japanese and Romanian language .tcl files"
* Sun Jan 25 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-06
- "Add Turkish and Serbian Cyrillic and update other language .tcl files"
* Sat Jan 24 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-05
- "Additional translation additions"
* Fri Jan 23 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-04
- "Add machine-translated chinese.tcl file"
* Thu Jan 22 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-03
- "Add missing translations to german, spanish, italian and french language files"
* Thu Jan 22 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-02
- "Fix highlighting in sand and cobalt2 themes"
* Tue Jan 20 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-01
- "Better handling of user moves in a live Lichess Tournament game if the Pause button has been pressed"
* Sat Jan 17 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.2-0
- "User moves in a live Lichess tournament game get moved to a comment when new actually played moves are updated"
* Fri Jan 16 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.1-99
- "Various additional fixes to Flatpak About, translation and arrow navigation"
* Fri Jan 16 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.1-98
- "Various fixes to About, translation and arrow navigation"
* Thu Jan 15 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.1-97
- "Add option to toggle engine variation arrows off"
* Thu Jan 15 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.1-96
- "Correct deutsch.tcl language file"
* Wed Jan 14 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.1-95
- "Further refinements of down arrow when more than one variation for a move"
* Wed Jan 14 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.1-94
- "Allow down arrow in PGN Window to enter a variation (right arrow continues in variation), up arrow returns to main line"
* Wed Jan 14 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.1-83
- "Add Lichess/ChessBase format for arrows and symbols as default"
* Wed Jan 14 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.1-82
- "Add multi-colored arrows for engine analysis: green (Best), yellow (2nd), red (3rd+)"
* Mon Jan 12 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.1-81
- "Extend automatic repetition detection to new moves"
* Mon Jan 12 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.1-80
- "Update COPYING file"
* Mon Jan 12 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.1-79
- "Implement automatic 2-fold and 3-fold repetition detection in PGN Window"
* Sat Jan 10 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.1-78
- "Allow the Play/Tactical Game function to use any engine the user has configured, eliminating dependency on Phalanx/Toga"
* Sun Jan 4 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.1-77
- "Have the Best Games button honor the state of the all_games checkbox"
* Fri Jan 2 2026 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.1-76
- "Incorporate upstream patches and update copyright years"
* Tue Dec 30 2025 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.1-75
- "Add pause button to PGN Window only for Lichess Tournament games"
* Fri Dec 26 2025 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.1-74
- Align Engine Window variation hover pop up with Board perspective
* Thu Dec 25 2025 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.1-73
- Simplify Lichess live tournament monitoring and auto jump to last move
* Wed Dec 24 2025 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.1-72
- Lichess live tournament monitoring
- Button in PGN Window for chessdb.cn engine based tree web page
* Tue Dec 09 2025 Hugh Whelan <brickhousedevelopers@gmail.com> - 5.1.1-1
- Initial COPR package
- Chess database application with enhanced features
- Includes Header Search layouts, engine controls, TWIC downloads
- Integration with Chess.com and Lichess platforms
