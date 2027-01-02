# Copyright (C) 2025-2026 Hugh Whelan
# SPDX-License-Identifier: GPL-2.0-or-later

# Text for menu names and status bar help messages in Japanese.
# Part of Scid (Shane's Chess Information Database).
#
# Instructions for adding a new language:
#
# (1) Choose a letter code for the language. Currently assigned codes are:
#      E=English, D=Deutsch, F=Francais, S=Spanish, B=Brasil Portuguese,
#      P=Polish, N=Nederlands, W=Swedish, O=Norsk, C=Czech, H=Hungarian,
#      Y=Serbian, J=Serbian Cyrillic.
#
# (2) Edit the code below that has the lines "addLanguage ..." and add your
#     new language. The final digit in each line is the index of the
#     letter to underline in the menu, counting from 0 as the first letter.
#
# (3) Copy the section of English menu and help message details below (all
#     the commands that start "menuText E ..." or "helpMsg E ..." or
#     "translate E ...") and change all the "E" letters to the letter you
#     assigned for the new language.
#
# (4) Write the translations. This involves changing anything "in quotes"
#     or {in braces} for the menuText, helpMsg and translate commands.
#
#     A menu command has the format:
#         menuText L tag "Name..." underline {HelpMessage...}
#
#     A status bar help message for a button has the format:
#         helpMsg L tag {HelpMessage...}
#
#     A general word or message translation has the format:
#         translate L tag {message...}
#
#     where "L" is the language letter, "tag" is the name of the menu entry
#     or the button widget name, and "underline" is the index of the letter
#     to underline, counting from zero as the first letter. Two menu entries
#     that appear in the same menu should have a different underlined letter.
#     If in doubt, just make them all "0" and I'll assign sensible underlined
#     letters when your translations are incorporated into Scid.
#
# Additions, corrections? Email: sgh@users.sourceforge.net

proc setLanguage_k {} {

# File menu:
menuText k File "파일" 0
menuText k FileNew "새로..." 0 {새 Scid 데이터베이스 생성}
menuText k FileOpen "맛있는..." 0 {기존 Scid 데이터베이스}
menuText k FileClose "뭐" 0 {활성 Scid 데이터베이스를 닫습니다.}
menuText k FileFinder "찾기" 0 {파일 찾기 창구}
menuText k FileBookmarks "북마크" 0 {북마크 메뉴}
menuText k FileBookmarksAdd "북마크 추가" 0 \
  {현재 데이터베이스 게임 및 위치를 북마크에 추가하세요.}
menuText k FileBookmarksFile "파일북마크" 0 \
  {현재 게임 및 위치에 대한 북마크 파일}
menuText k FileBookmarksEdit "북마크 편집..." 0 \
  {북마크 메뉴 편집}
menuText k FileBookmarksList "폴더를 목록으로 표시" 0 \
  {북마크 폴더를 하위 메뉴가 아닌 단일 목록으로 표시합니다.}
menuText k FileBookmarksSub "폴더 하위 메뉴 표시" 0 \
  {북마크 폴더를 단일 목록이 아닌 하위 메뉴로 표시}
menuText k FileMaint "유지" 0 {Scid 데이터베이스 유지 관리 도구}
menuText k FileMaintWin "유지기간 관리" 0 \
  {Scid 데이터베이스 유지 관리 창구/닫기}
menuText k FileMaintCompact "단위 데이터베이스..." 0 \
  {데이터베이스 파일, 삭제된 게임 및 사용하지 않는 이름 제거}
menuText k FileMaintClass "ECO 특별한 게임..." 2 \
  {모든 게임의 ECO 코드를 다시 계산합니다.}
menuText k FileMaintSort "데이터베이스 대신..." 0 \
  {데이터베이스의 모든 게임 대신}
menuText k FileMaintDelete "트윈 게임 삭제..." 0 \
  {쌍둥이 게임을 찾아 삭제하도록 설정하세요.}
menuText k FileMaintTwin "트윈 체커 창" 0 \
  {트윈 체커 창구/업데이트}
menuText k FileMaintName "이름 철자법" 0 {이름 편집 및 철자 도구}
menuText k FileMaintNameEditor "이름 편집자" 0 \
  {이름 편집자 창구/닫기}
menuText k FileMaintNamePlayer "맞춤법 관리자 이름..." 11 \
  {맞춤법 검사 파일을 사용하는 맞춤법 검사 플레이어 이름}
menuText k FileMaintNameEvent "맞춤법 검사 사건 이름..." 11 \
  {맞춤법 검사 파일을 사용하여 맞춤법 검사 이벤트 이름}
menuText k FileMaintNameSite "맞춤법 검사 사이트 이름..." 11 \
  {맞춤법 검사 파일을 사용하는 맞춤법 검사 사이트 이름}
menuText k FileMaintNameRound "맞춤법 검사관 이름..." 11 \
  {맞춤법 검사 파일을 사용하는 맞춤법 검사 이름}
menuText k FileReadOnly "알고보니..." 0 \
  {현재 데이터베이스를 정렬하여 처리하는 것을 방지합니다.}
menuText k FileSwitch "데이터베이스로 전환" 0 \
  {다른 데이터베이스로 전환됩니다}
menuText k FileOpenLichessTournament "오픈형 리치" 0 {라이브 Lichess 토너먼트 게임을 다운로드하고 열어보세요.}
menuText k FileImportLichess "내 리치를 가져오세요" 0 {Lichess 계정에서 게임 가져오기}
menuText k FileImportChessCom "내 chess.com을 가져오세요" 0 {chess.com 계정에서 게임을 가져오기}
menuText k FileExit "종료" 1 {Scid 종료}
menuText k FileMaintFixBase "수리 장소" 0 {대신에 수리해 보세요}

# Edit menu:
menuText k Edit "편집" 0
menuText k EditAdd "변형 추가" 0 {게임에서 동작에 변형을 추가하세요.}
menuText k EditDelete "변형 삭제" 0 {이 변형의 변형 삭제}
menuText k EditFirst "첫 번째 변형 만들기" 5 \
  {변형을 목록의 첫 번째 항목으로 승격}
menuText k EditMain "변형을 메인 라인으로 승격" 21 \
  {변형을 메인 라인으로 승격}
menuText k EditStrip "조각" 3 {이 게임의 댓글이나 변형을 제거하세요.}
menuText k EditUndo "실행 취소" 0 {현재 변경 취소}
menuText k EditRedo "다시 실행" 0 {마지막 게임 변경 다시 실행}
menuText k EditStripComments "댓글" 0 \
  {이 게임의 모든 댓글과 설명을 제거합니다.}
menuText k EditStripCommentsNotAnnos "댓글만 제거" 0 \
  {이 게임에서 댓글은 제거하지만 주석(NAG)은 유지합니다.}
menuText k EditStripVars "변형" 0 {이 게임의 모든 변형 제거}
menuText k EditStripAll "의견 및 변형" 0 \
  {이 게임의 모든 댓글, 주석 및 변형을 제거합니다.}
menuText k EditStripBegin "처음부터 포맷인다" 1 \
  {게임시작부터 Strip입니다.}
menuText k EditStripEnd "끝으로 이동합니다" 0 \
  {Strip은 게임이 끝날 때까지 이동합니다.}
menuText k EditReset "빈 클립베이스" 0 \
  {Clip베이스를 완전히 비우도록 포함됩니다.}
menuText k EditCopy "이 게임을 Clipbase에 복사" 0 \
  {이 게임을 Clipbase 데이터베이스에 복사하세요}
menuText k EditPaste "마지막 Clipbase 게임 코팅 삽입기" 0 \
  {여기 적극적으로 Clipbase 게임을 도입하시기 바랍니다.}
menuText k EditPastePGN "클립보드 텍스트를 PGN 게임으로 코팅..." 18 \
  {PGN 이름표법으로 클립보드 텍스트를 게임으로 해석해서 여기에 포인트를 넣으세요}
menuText k EditNullMove "널 이동" 0 {Null 이동 삽입(이동 건너뛰기)}
menuText k EditSetup "보드 설정 시작..." 0 \
  {이 게임의 시작 위치를 설정하세요}
menuText k EditCopyBoard "위치 복사" 6 \
  {FEN 표지법으로 현재 보드를 텍스트 항목(클립보드)으로 복사합니다.}
menuText k EditPasteBoard "스타트 보드 헤드폰 배치기" 12 \
  {현재 선택 텍스트(클립보드)에서 시작 보드 설정}
menuText k ConfigureScid "환경 설정..." 0 {SCID에 대한 모든 옵션 구성}

# Game menu:
menuText k Game "게임" 0
menuText k GameNew "새로운 게임" 0 {온 게임으로 회원}
menuText k GameFirst "첫 번째 게임 로드" 5 {첫 번째 섹션이 시작되었습니다.}
menuText k GamePrev "이전 게임로드" 5 {기존의 이전 게임 로드}
menuText k GameReload "현재 게임 다시 로드" 3 \
  {이 게임을 다시 로드하고 변경된 점을 모두 취소합니다.}
menuText k GameNext "다음 게임 로드" 7 {부품화된 다음 게임 로드}
menuText k GameLast "마지막 게임 로드" 8 {마지막으로 게임 로드}
menuText k GameRandom "게임로드" 8 {사용자로 등록된 게임 로드}
menuText k GameNumber "게임 코드 로드..." 5 \
  {해당번호를 입력하여 게임을 다운로드하세요.}
menuText k GameReplace "저장: 게임 교체..." 6 \
  {이 게임을 생성하고 이전 버전을 교체하세요.}
menuText k GameAdd "저장: 새 게임 추가..." 6 \
  {이 게임을 데이터베이스에 새 게임으로 저장하세요.}
menuText k GameDelete "게임 삭제" 0 {현재 게임의 삭제 플래그를 전환합니다.}
menuText k GameDeepest "정의" 0 \
  {ECO Book에 가장 깊은 게임 위치로 이동}
menuText k GameGotoMove "이동번호로 이동..." 5 \
  {현재 게임에서 이동번호로 이동}
menuText k GameNovelty "참신함을 찾아보세요..." 7 \
  {이전에 플레이한 적이 없는 이 게임의 첫 번째 수를 찾아보세요.}
menuText k PlayTournament "토너먼트 플레이..." 0 \
    {엔진 토너먼트 플레이}

# Search Menu:
menuText k Search "찾다" 0
menuText k SearchQuickFind "빠른 찾기..." 0 {검색 명령, 창, 데이터베이스, 개구부, 엔진, 기본 설정 및 도움말}
menuText k SearchReset "필터 부분" 0 {모든 게임이 포함되어 있는지 확인하세요.}
menuText k SearchResetAll "열려 있는 모든 데이터베이스에서 필터 재설정" 0 {각 공개 데이터베이스의 필터에 모든 게임을 포함합니다.}
menuText k SearchNegate "낚시 분야" 0 {제외된 게임만을 포함하여 낚시를 재개하세요.}
menuText k SearchCurrent "현재 보드..." 0 {현재 보드 위치 검색}
menuText k SearchHeader "헤더..." 0 {헤더(플레이어, 이벤트 등) 정보로 검색}
menuText k SearchMaterial "있다/패턴..." 0 {재료 또는 보드 검색}
menuText k SearchMoves "이동..." 0 {메인 라인에서 일련의 동작 검색}
menuText k SearchCQL "CQL..." 0 {Chess Query Language 쿼리로 검색}
menuText k SearchComments "댓글 검색..." 0 {현재 필터에서 게임의 댓글을 검색하세요.}
menuText k SearchUsing "파일 검색 사용 중..." 0 {SearchOptions 파일을 사용하여 검색}

# Windows menu:
menuText k Windows "다루다" 0
menuText k WindowsComment "댓글 편집자" 0 {댓글 편집자/닫기}
menuText k WindowsGList "게임 목록" 0 {게임 목록 창구/닫기}
menuText k WindowsPGN "PGN 창" 0 \
  {PGN(게임 표기법) 창찾기/닫기}
menuText k WindowsPList "플레이어 찾기" 2 {플레이어 찾기/닫기}
menuText k WindowsTmt "반대의 경우" 2 {대안 찾기/닫기}
menuText k WindowsSwitcher "데이터베이스 전환기" 0 \
  {데이터베이스 전환기 창으로/닫기}
menuText k WindowsMaint "유지기간 관리" 0 \
  {유지 관리 창구/닫기}
menuText k WindowsECO "친환경 검색" 0 {ECO 브라우저 창구/닫기}
menuText k WindowsStats "통계 창" 0 \
  {낚시 측정 창구/닫기}
menuText k WindowsTree "트리창" 0 {트리 창가/닫기}
menuText k WindowsBook "책 창" 0 {책 창구/닫기}
menuText k WindowsCorrChess "대응창구" 0 {서신창고/닫기}
menuText k WindowsGraph "분석 그래프" 0 {이동 시간 및 평가가 포함된 그래프 창 비교}
menuText k WindowsWebInterface "웹 인터페이스" 0 {웹 인터페이스를 시작하고 웹 브라우저에서 엽니다(기본 폴더와 최근에 사용한 데이터베이스를 제공합니다).}
menuText k WindowsWebStop "웹 인터페이스 중지" 1 {웹 인터페이스 중지}
menuText k WindowsPresentationBoard "프리젠테이션 보드" 0 {프로젝터 또는 보조 스크린을 위해 메인보드 뒤에 있는 보드 전용 창을 열고 닫습니다.}
menuText k WindowsPresentationFreeze "프리즈 프리젠테이션 보드" 0 {프레젠테이션 보드를 중지/재개하여 청중이 보지 않고도 게임을 탐색할 수 있습니다.}
translate k PresentationFrozen {겨울왕국 - 프레젠테이션 보드가 팔로우하지 않습니다.}

menuText k WindowsEPD "EPD 창..." 0 {EPD(위치 파일) 편집기 창 열기}

# EPD window:
translate k EpdPasteAnal {페이스트 분석}
translate k EpdSortOpcodes {Opcode 정렬}
translate k EpdAddPosition {직책 추가}
translate k EpdFindPos {게임 내 위치 찾기}
translate k EpdAnalPosition {위치 분석...}
translate k EpdStripOpcodes {스트립 Opcode...}
translate k EpdAnnotateTime {위치당 초}
translate k EpdCountBestMoves {최고의 움직임을 계산}
translate k EpdSaveLog {결과를 파일로 저장}
# EPD headless analysis: status text and the reasons the session reports.
# The EpdEngine* strings are fragments shown after the "%s" above them.
translate k EpdAnalysisTitle {EPD 분석}
translate k EpdAnalysisRunning {다른 EPD 분석이 이미 실행 중입니다.}
translate k EpdAnalysisMinTime {분석 시간은 1초 이상이어야 합니다.}
translate k EpdAnalysisStartFailed {분석 엔진을 시작하지 못했습니다: %s}
translate k EpdAnalysisError {EPD 분석 오류: %s}
translate k EpdAnalysisStopped {분석이 중지되었습니다.}
translate k EpdAnalysisStopping {멎는...}
translate k EpdEngineNotStarted {엔진이 검색을 시작하지 않았습니다}
translate k EpdEngineNoResult {엔진이 결과를 반환하지 않았습니다.}
translate k EpdSearchAlreadyRunning {검색이 이미 실행 중입니다.}
translate k EpdNoEngineConfigured {엔진이 구성되지 않았습니다}
translate k EpdOnlyUci {UCI 엔진만 지원됨}
translate k EpdEngineDisconnected {엔진이 끊어졌다}
translate k EpdEngineNoAnswer {엔진이 대답하지 않았다}
translate k EpdDontSave {저장하지 않음}
translate k EpdReadOnly {읽기 전용}
translate k EpdAltered {변경된}
translate k EpdNoMoves {움직임 없음}
translate k positions {위치}
translate k EpdDeleteRow {행 삭제}
translate k EpdCloseWarning {이 EPD 파일은 변경되었습니다.\n저장하시겠습니까?}
translate k EpdDeletePosition {위치 삭제}
translate k EpdCopyRecord {기록 복사}
translate k EpdPasteRecord {기록 붙여넣기}

# Tools menu:
menuText k Tools "도구" 0
menuText k ToolsConfigureEngines "엔진 구성" 10 {엔진 구성 관리}
menuText k ToolsEngineWindow "엔진 창..." 0 {체스 엔진 창 열기}
menuText k ToolsCross "크로스테이블" 0 {이 게임의 크로스테이블 표시}
menuText k ToolsFilterGraph "반대. 파이핑 그래프" 12 {상대값에 대한 분석 그래프 창 비교/닫기}
menuText k ToolsAbsFilterGraph "절대. 파이핑 그래프" 7 {절대값에 대한 그래프 그래프 창 비교/닫기}
menuText k ToolsOpReport "가격" 0 {현재 위치에 대한 내용을 작성하세요}
menuText k ToolsOpenBaseAsTree "나무처럼 리본..." 0   {팝을 열어 트리창에서 사용하기}
menuText k ToolsOpenRecentBaseAsTree "앞으로는 트리로" 0   {기지를 유지하는 나무 창에서 사용하세요}
menuText k ToolsTracker "조각 추적기"  6 {조각 추적기 창구}
menuText k ToolsTraining "훈련"  0 {훈련도구(전술, 부활,...)}
menuText k ToolsPlayVsEngine "플레이 대 엔진"  0 {체스 엔진과 게임을 해보세요}
menuText k ToolsTrainOpenings "재개"  0 {레퍼토리로 훈련하기}
menuText k ToolsTrainTactics "전술"  0 {문제 해결 전술}
menuText k ToolsTrainFindBestMove "최선의 운동 찾기"  0 {최선의 운동 찾기}
menuText k ToolsTrainFics "FICS에서 플레이"  0 {freechess.org에서 플레이하세요}
menuText k ToolsEngineTournament "엔진으로"  0 {체스 엔진 간 토너먼트 시작}
menuText k ToolsTimeAnalysis "시간분석" 0 {현재 게임의 시계 시간 그래프 표시}
menuText k ToolsBookTuning "책은" 0 {책은}
menuText k ToolsCtgConvert "CTG를 OBR로 변환..." 0 {ChessBase CTG 책을 OpenBook Rich(.obr) 책으로 변환}
menuText k ToolsOpeningBuilder "빌더를 여는 중..." 0 {오픈 게임에 보드 위치에서 공부할 레퍼토리 라인을 추가하세요.}
menuText k ToolsRapidAnnotate "점수 그래프에 주석 달기" 0 {엔진 점수 그래프의 평가 및 주석을 현재 게임에 기록합니다(Ctrl+Shift+A).}
menuText k ToolsDownloadTWIC "TWIC 다운로드" 0 {최신 The Week In Chess(TWIC) 게임을 다운로드하세요.}
menuText k ToolsConnectHardware "하드웨어 연결" 8 {외부 하드웨어 연결}

menuText k ToolsPInfo "플레이어 정보"  0 \
  {플레이어 정보 창구/업데이트}
menuText k ToolsPlayerReport "플레이어 지정..." 3 \
  {플레이어 의견 생성}
menuText k ToolsRating "평가 그래프" 0 \
  {현재 게임 플레이어의 평가 내 역을 그래프로 표시}
menuText k ToolsExpCurrent "현재 게임 목록" 8 \
  {현재 게임을 텍스트 파일에 입력}
menuText k ToolsExpCurrentPGN "PGN 파일로 게임을..." 15 \
  {현재 게임을 PGN 파일에 쓰기}
menuText k ToolsExpCurrentHTML "게임을 HTML 파일로 사용할 수 있습니다..." 15 \
  {현재 게임을 HTML 파일에 쓰기}
menuText k ToolsExpCurrentHTMLJS "HTML 및 JavaScript 파일로 게임할 수 있는..." 15 {현재 게임을 HTML 및 JavaScript 파일에 작성했습니다.}
menuText k ToolsExpCurrentRTF "게임을 RTF 파일로 내보내기..." 15 \
  {코멘트 형식을 유지하면서 RTF 파일에 현재 게임 쓰기}
menuText k ToolsExpFilter "모든 것이 가능합니다." 1 \
  {모든 게임을 문자 파일에 입력했습니다.}
menuText k ToolsExpFilterPGN "필터를 PGN 파일로 위치..." 17 \
  {모든 게임을 PGN 파일에 작성했습니다.}
menuText k ToolsExpFilterHTML "HTML 파일로 검색..." 17 \
  {모든 게임을 HTML 파일에 작성했습니다.}
menuText k ToolsExpFilterHTMLJS "필터링을 HTML 및 JavaScript 파일로 포함..." 17 {모든 게임을 HTML 및 JavaScript 파일에 작성했습니다.}
menuText k ToolsExpFilterRTF "필터를 RTF 파일로 내보내기..." 17 \
  {댓글 형식을 유지하면서 필터링된 모든 게임을 RTF 파일에 기록합니다.}
menuText k ToolsExpFilterCB "ChessBase로 필터 내보내기..." 17 \
  {필터링된 모든 게임을 새로운 ChessBase 데이터베이스에 기록합니다.}
menuText k ToolsImportOne "하나의 PGN 게임 가져오기..." 0 \
  {PGN 텍스트에서 게임을 가져오기}
menuText k ToolsImportFile "PGN 파일을 가져오려면..." 7 {PGN 파일을 가져오기}
menuText k ToolsImportExportFolder "데이터베이스 폴더 가져오기/내보내기..." 0 \
  {폴더의 각 PGN 및 ChessBase 파일을 Scid 데이터베이스로 변환하거나 각 Scid 데이터베이스를 ChessBase 파일로 변환합니다.}
menuText k DbImportLumbra "Lumbra Gigabase 가져오기" 7 {이미 가지고 있는 게임을 건너뛰고 Lumbra의 Gigabase를 새로운 데이터베이스나 공개 데이터베이스로 가져옵니다.}
menuText k DbImportAjedrezCorr "Ajedrez 서신 가져오기" 8 {Ajedrez Data 통신 게임을 새 데이터베이스나 공개 데이터베이스에 다운로드하고 이미 있는 게임은 건너뜁니다.}
menuText k DbImportAjedrezOTB "Ajedrez OTB 수입" 16 {이미 있는 게임을 건너뛰고 새로운 또는 공개 데이터베이스에 Ajedrez Data 보드 게임을 다운로드하세요.}
menuText k DbImportMillionBase "MillionBase 가져오기" 7 {MillionBase 3.45를 새 데이터베이스나 공개 데이터베이스에 다운로드하고 이미 있는 게임을 건너뜁니다.}
menuText k ToolsDownloadManager "다운로드 관리자..." 0 {엔진, 클라우드 엔진, 데이터베이스 및 연구 다운로드}
menuText k FileImportRTF "RTF 게임 가져오기..." 0 \
  {scidCommunity에서 생성된 RTF 파일에서 게임 가져오기}
menuText k ToolsStartEngine1 "엔진 1 시동" 13  {엔진 1}
menuText k ToolsStartEngine2 "엔진 2 시동" 13  {엔진 2}
menuText k ToolsCaptureBoard "현재 캡처 중..." 5  {현재 보드를 이미지로 생성합니다.}

# Play menu
menuText k Play "플레이" 0
menuText k LichessPuzzles "리치 퍼즐" 0 {Lichess 퍼즐을 대화식으로 해결하세요}
menuText k Woodpecker "딱따구리 방법" 0 {주기에 따른 전술 훈련: 동일한 세트, 매번 더 빨라짐}

# --- Correspondence Chess
menuText k CCResign "기권" 1 {사임(이메일을 통하지 않음)}
menuText k CCClaimDraw "심사위원" 6 {무브를 충전하고 요청하세요(이메일을 통하지 않으세요)}

# menu in cc window:

#  B    GHiJKL    Q  TUV XYZ

# Options menu:
menuText k Options "옵션" 0
menuText k OptionsBoardGraphics "사각형..." 0 {키보드의 컨트롤러 선택}
translate k OptionsBGW {키보드의 컨트롤러 선택}
translate k OptionsBoardGraphicsText {및 검은색 사각형에 대한 흰색 파일을 선택합니다.}
menuText k OptionsBoardNames "내 플레이어 이름..." 0 {내 플레이어 이름 편집}
menuText k OptionsExport "." 0 {대응 옵션 변경}
menuText k OptionsExportPGNText "PGN 파일 텍스트" 0
menuText k OptionsExportHTMLText "HTML 파일 텍스트" 0
menuText k OptionsFonts "에" 0 {변경되었습니다}
menuText k OptionsFontsRegular "행동인" 0 {일반 변경}
menuText k OptionsFontsMenu "메뉴" 0 {메뉴 변경}
menuText k OptionsFontsSmall "작은" 0 {약간 변경됨}
menuText k OptionsFontsTiny "매우 작은" 0 {약간 변경됨}
menuText k OptionsFontsFixed "결정된" 0 {고정폭이 변경되었습니다.}
menuText k OptionsGInfo "게임정보" 0 {경기정보옵션}
menuText k OptionsLanguage "언어" 0 {메뉴 언어 선택}
menuText k OptionsMovesTranslatePieces "특정 예" 0 {조각의 첫 번째 문자}
menuText k OptionsMovesHighlightLastMove "마지막 이동 강조" 0 {마지막 이동 강조}
menuText k OptionsMovesHighlightLastMoveDisplay "쇼 쇼 쇼" 0 {마지막 이동 알림 표시}
menuText k OptionsMovesHighlightLastMoveWidth "나는" 0 {선의 크기}
menuText k OptionsMovesHighlightLastMoveColor "색상" 0 {선의 색상}
menuText k OptionsMovesHighlightLastMoveArrow "화살표 표시" 0 {강조표시가 있는 화살표 표시}
menuText k OptionsMovesHighlightLastMoveNag "기호 표시" 0
menuText k OptionsMovesHighlightLastMoveEval "평가 표시" 0
menuText k OptionsMoves "이동" 0 {항목 이동 옵션}
menuText k OptionsGamelist "게임 목록" 0 {게임 목록 옵션}
menuText k OptionsMovesAnimate "애니메이션 시간" 1 \
  {움직임을 애니메이션하는 데 사용되는 시간 설정}
menuText k OptionsMovesDelay "복구속도 지연..." 1 \
  {자동 게임 모드의 시간 지연 설정}
menuText k OptionsMovesCoord "학문이동 항목" 0 \
  {냄비 스타일 이동 항목 허용(예: "g1f3")}
menuText k OptionsMovesSuggest "제안된 기능 표시" 0 \
  {이동에 포인트기/끄기}
menuText k OptionsShowVarPopup "변형 창표시" 0 {변형 창표시기/끄기}
menuText k OptionsRepetitionAlert "반복 알림" 0 {반복되는 입장을 발표하는 방법}
menuText k OptionsRepetitionOff "끄다" 0 {반복해서 알리지 마세요.}
menuText k OptionsRepetitionBanner "기치" 0 {저절로 사라지는 비차단 배너 표시}
menuText k OptionsRepetitionDialog "팝업 대화상자" 0 {닫아야 하는 모달 대화 상자 표시}
translate k RepetitionTwice {2겹 반복}
translate k RepetitionThreefold {그리기 - 3겹 반복}
menuText k OptionsMovesSpace "이동 뒤에 공백 추가" 0 {이동 뒤에 공백 추가}
menuText k OptionsMovesEngineMoveNumbers "엔진 창에서 숫자 이동" 0 {엔진 창 라인에 이동 번호 표시}
menuText k OptionsMovesLichess "Lichess/ChessBase 형식을 사용하여" 0 {마커 및 화살표에 Lichess/ChessBase 형식 사용}
menuText k OptionsMovesKey "키보드 완성" 0 \
  {키보드 이동 자동 완성 장치/끄기}
menuText k OptionsMovesShowVarArrows "변형에 대한 화살표 표시" 0 {변형된 동작을 나타내는 방향기/끄기}
menuText k OptionsMovesShowEngineVariationArrows "엔진 변형에 대한 화살표 표시" 0 {다중 PV 모드에서 엔진 변형 라인을 표시하는 화살기/끄기}
menuText k OptionsMovesGlossOfDanger "색상으로 구분된 위험의 점" 0 {색상으로 구분된 위험 조명기/끄기}
translate k OptionsGlistWheelRows {휠 노치당 행}
translate k OptionsMovesTreeDepth {기본적으로 트리 창 이동 범위}
translate k OptionsMovesEnginePvLength {엔진 PV 표시 길이}
translate k OptionsMovesEngineHistory {엔진 검색 기록 표시}
menuText k OptionsNumbers "숫자 형식" 0 {숫자 형식 선택}
menuText k OptionsTheme "주제" 0 {인터페이스 변경 모양}
menuText k OptionsWindows "다루다" 0 {창옵션}
menuText k OptionsSounds "소리" 2 {이동 알림음 구성}
menuText k OptionsResources "됐습니다..." 0 {파일 및 폴더 선택}
menuText k OptionsWindowsDock "우창" 0 {Dock Window(다시 시작해야 함)}
menuText k OptionsQuickFindBar "빠른 찾기 표시줄 표시" 5 {기본 창 상단에 빠른 찾기 검색 표시줄 표시 또는 숨기기}
menuText k OptionsWindowsSaveLayout "저장하여" 0 {저장하여}
menuText k OptionsWindowsRestoreLayout "대체" 0 {대체}
menuText k OptionsResetGeometry "창 형상 재설정" 0 "Forget every saved window position and size, and put the open windows back to the size their contents need"
menuText k OptionsLayoutDefault "1(기본값)" 0
menuText k OptionsWindowsShowGameInfo "게임 정보 표시" 0 {게임 정보 표시}
menuText k OptionsWindowsAutoLoadLayout "첫 번째 페이지 자동 로드" 0 {시작 시 첫 번째 항목 자동 로드}
menuText k OptionsECO "친환경 파일" 7 {ECO 분류 파일 로드}
menuText k OptionsSpell "맞춤법 검사 파일" 11 \
  {Scid 맞춤법 검사 파일 로드}
menuText k OptionsTable "테이블베이스" 10 \
  {테이블 베이스 파일을 선택하십시오. 해당 분기의 모든 테이블을 기반으로 합니다.}
menuText k OptionsRecent "최근 파일" 0 {파일 메뉴에 표시되는 최근 파일 수 변경}
menuText k OptionsBooksDir "책장" 0 {여는 책을 설정합니다}
menuText k OptionsTacticsBasesDir "키예프" 0 {훈련소에서 훈련을 시작합니다.}
menuText k OptionsPhotosDir "사진의" 0 {기본적으로 사용자를 설정합니다.}
menuText k OptionsThemeDir "주제 파일"  0 {GUI 테마 패키지 파일 로드}
translate k OptionsThemeOmarchy {Omarchy 테마 따르기}
menuText k OptionsSave "저장 옵션" 0 "Save all settable options to the file $::optionsFile"
menuText k OptionsAutoSave "종료 시 자동 절약 옵션" 0 \
  {Scid 종료 시 모든 옵션 자동 저장}

# Help menu:
menuText k Help "돕다" 0
menuText k HelpContents "소모" 0 {도움말 목차 페이지 표시}
menuText k HelpIndex "색깔" 0 {도움말 색인 페이지 표시}
menuText k HelpGuide "빠른 가이드" 0 {빠른 가이드 도움말 페이지 표시}
menuText k HelpHints "힌트" 0 {도움말 도움말 페이지 표시}
menuText k HelpContact "문의사항" 1 {고객님의 정보안내 페이지표시}
menuText k HelpTip "오늘의 팁" 0 {유용한 Scid 팁 보기}
menuText k HelpStartup "시작 창" 0 {시작 창 표시}
menuText k HelpAbout "에 대한" 0 {ScidCommunity에 대한 정보}
menuText k UpdateCheck "업데이트 확인" 0 {scidCommunity의 새 버전을 확인하세요.}
translate k UpdateChecking "업데이트 확인 중..."
translate k UpdateUpToDate "최신 버전의 scidCommunity(%s)를 실행 중입니다."
translate k UpdateAvailable "scidCommunity의 새 버전을 사용할 수 있습니다: %s\n\n현재 %s을(를) 실행 중입니다."
translate k UpdateDownloadInstall "다운로드 및 설치"
translate k UpdateViewRelease "출시 노트 보기"
translate k UpdateNotNow "지금은 아님"
translate k UpdateCheckFailed "scidCommunity가 업데이트를 확인할 수 없습니다. 인터넷 연결을 확인하고 다시 시도해 주세요."
translate k UpdateInstallConfirm "scidCommunity %s가 다운로드되어 설치됩니다.\n\nscidCommunity는 다운로드가 끝나면 닫히고 설치 프로그램을 실행합니다."
translate k UpdateDownloading "scidCommunity %s 다운로드 중..."
translate k UpdateDownloaded "%s 다운로드됨"
translate k UpdateDownloadFailed "업데이트를 다운로드하지 못했습니다. 나중에 다시 시도해 주세요."

# Toolbar tooltips:
menuText k RotateBoard "회전하다" 0 {회전하다}

# Game info box popup menu:
menuText k GInfoHideNext "다음 이동 숨기기" 0
menuText k GInfoMaterial "재료 값 표시" 0
menuText k GInfoFEN "펜 표시주기" 5
menuText k GInfoMarks "컬러 세트 및 화살표 표시" 5
menuText k GInfoWrap "긴 줄 감싸기" 0
menuText k GInfoFullComment "전체 댓글 표시" 10
menuText k GInfoPhotos "사진 표시" 5
menuText k GInfoTBNothing "테이블 베이스: 없음" 12
menuText k GInfoTBResult "테이블 베이스: 결과만" 12
menuText k GInfoTBAll "베이스: 결과 및 최고 수 테이블" 19
menuText k GInfoDelete "(Un) 이 게임 삭제" 4
menuText k GInfoMark "(Un)이 게임을 표시하세요" 4
menuText k GInfoInformant "제보자 값 구성" 0

# General buttons:
translate k QuickFindShortcutHint {Ctrl+K}
translate k QuickFindCatAll {모두}
translate k QuickFindCatCmd {명령}
translate k QuickFindCatWin {윈도우}
translate k QuickFindCatDb {데이터베이스}
translate k QuickFindCatChess {게임 및 에코}
translate k QuickFindCatPlay {플레이 & 엔진}
translate k QuickFindCatPref {환경설정}
translate k QuickFindCatHelp {돕다}
translate k QuickFindSecCmd {명령 및 메뉴}
translate k QuickFindSecWin {창 및 창}
translate k QuickFindSecDb {데이터베이스, 파일 및 북마크}
translate k QuickFindSecChess {게임, 플레이어 및 오프닝(ECO)}
translate k QuickFindSecPlay {엔진, 플레이 및 훈련}
translate k QuickFindSecPref {환경설정}
translate k QuickFindSecHelp {돕다}
translate k QuickFindPrefixCmd {> 명령}
translate k QuickFindPrefixWin {승리: 윈도우}
translate k QuickFindPrefixDb {db: 데이터베이스}
translate k QuickFindPrefixEco {에코: 오프닝}
translate k QuickFindPrefixPlayer {플레이어: 플레이어}
translate k QuickFindPrefixGame {게임: 게임}
translate k QuickFindPrefixEng {영어: 엔진}
translate k QuickFindPrefixPref {pref: 환경설정}
translate k QuickFindPrefixHelp {? 돕다}
translate k QuickFindViewList {목록}
translate k QuickFindViewGrid {그리드}
translate k QuickFindShowMore {더보기 (+%d)}
translate k QuickFindShowLess {간략히 보기}
translate k QuickFindSuggested {제안}
translate k QuickFindScopedPrefixes {범위가 지정된 접두사}
translate k QuickFindRecentSearches {최근 검색}
translate k QuickFindClearHistory {분명한}
translate k QuickFindNoHistory {최근 검색어가 없습니다}
translate k QuickFindNoResults {일치하는 항목이 없습니다.}
translate k QuickFindCountAll {%d 결과}
translate k QuickFindCountTop {맨 위 %d ~의 %d}
translate k QuickFindEmptyHint {일치하는 항목이 없습니다. 다른 키워드를 사용하거나 카테고리를 전환하세요.}
translate k QuickFindFooterHint {↑↓ 탐색 · Enter 열기 · 탭 필터 · Esc 닫기}
translate k QuickFindBadgeOpen {열려 있는}
translate k QuickFindFocusWindow {초점을 맞추거나 보여주세요}
translate k QuickFindOpenWindow {창 열기}
translate k QuickFindActive {활동적인}
translate k QuickFindSearchGamesFmt {현재 데이터베이스에서 게임 검색: %s}
translate k QuickFindSearchGamesSub {현재 데이터베이스 필터링 및 게임 목록 열기}
translate k QuickFindUciEngine {UCI 엔진 · 분석 시작}
translate k QuickFindReasonPlayMode {플레이 모드}
translate k QuickFindReasonNotRunning {실행되지 않음}
translate k QuickFindReasonClipbase {클립베이스}
translate k QuickFindReasonReadOnly {읽기 전용}
translate k QuickFindReasonNoGame {로드된 게임 없음}
translate k QuickFindReasonEmptyDb {빈 데이터베이스}
translate k QuickFindReasonUnavailable {없는}

translate k LichessOpenExplore {Lichess Open탐색}
translate k LichessTitle {Lichess 오프닝 탐색기}
translate k LichessApiTokenReq {Lichess API 토큰(필수):}
translate k LichessDatabase {데이터 베이스:}
translate k LichessMasters {석사}
translate k LichessGames {리치 게임}
translate k LichessPlayer {플레이어}
translate k LichessNumMoves {이동 횟수:}
translate k LichessTopGames {인기 게임:}
translate k LichessRecentGames {최근 게임:}
translate k LichessSinceYear {이후 연도:}
translate k LichessUntilYear {연도까지:}
translate k LichessSinceMonth {이후(YYYY-MM):}
translate k LichessUntilMonth {종료일(YYYY-MM):}
translate k LichessTimeControls {시간 제어}
translate k LichessRatingGroups {평가 그룹}
translate k LichessPlayerName {플레이어 사용자 이름:}
translate k LichessPlayerColor {플레이어 색상:}
translate k LichessWhite {하얀색}
translate k LichessBlack {검은색}
translate k LichessGameModes {게임 모드}
translate k LichessRated {정격}
translate k LichessCasual {평상복}
translate k LichessTokenRequired {Lichess API 토큰이 필요합니다.\n\n2026년 3월부터 Lichess가 오프닝 탐색기에 액세스하려면 API 토큰이 필요합니다. 위의 "Lichess API 토큰" 필드에 토큰을 입력하세요.\n\nhttps://lichess.org/account/oauth/token에서 토큰을 생성할 수 있습니다.}
translate k LichessPlayerRequired {플레이어 데이터베이스의 Lichess 사용자 이름을 입력하세요.}
translate k LichessQuerying {Lichess가 탐색기를 여는 중입니다...}
translate k LichessFailedQuery {Lichess 오프닝 탐색기를 쿼리하지 못했습니다:\n%s}
translate k LichessPositionNotFound {%s 데이터베이스에서 위치를 찾을 수 없습니다.\n\n반환된 API:\n%s}
translate k LichessResultsTitle {Lichess 여는 탐색기 - %s 데이터베이스}
translate k LichessSummaryInfo {전체: %s개의 게임 |  백 승리: %s (%s%%) |  무승부: %s(%s%%) |  흑의 승리: %s(%s%%)}
translate k LichessNoGamesFound {이 포지션에 해당하는 게임을 찾을 수 없습니다.}
translate k LichessMoves {이동:}
translate k LichessColMove {이동하다}
translate k LichessColWhite {하얀색}
translate k LichessColDraws {무승부}
translate k LichessColBlack {검은색}
translate k LichessColTotal {총}
translate k LichessColWinPct {이기다%}
translate k LichessColAvgRating {평균 평점}
translate k LichessColECO {에코}
translate k LichessColOpening {열기}
translate k LichessTopGamesTitle {인기 게임:}
translate k LichessRecentGamesTitle {최근 게임:}
translate k LichessColWinner {우승자}
translate k LichessColWhiteRating {W.등급}
translate k LichessColBlackRating {B.등급}
translate k LichessColDate {날짜}
translate k LichessLoadGameConfirm {게임 %s 대 %s(ID: %s)을 클립베이스에 로드하시겠습니까?}
translate k LichessLoadGameTitle {게임 로드}
translate k LichessFetchGameFailed {%s 게임을 가져오지 못했습니다:\n%s}
translate k LichessGameNotFound {Lichess에서 %s 게임을 찾을 수 없습니다.}
translate k LichessImportFailed {게임을 가져오지 못했습니다:\n%s}
translate k LichessGameLoaded {게임이 클립베이스에 성공적으로 로드되었습니다.}

# Lichess Puzzles
translate k LichessPuzzlesTitle {리치 퍼즐}
translate k LichessPuzzlesDailyTitle {일일 퍼즐}
translate k LichessPuzzlesQuerying {Lichess 퍼즐을 쿼리하는 중...}
translate k LichessPuzzlesFailed {Lichess 퍼즐을 쿼리하지 못했습니다:\n%s}
translate k LichessPuzzlesParseError {퍼즐 데이터를 구문 분석하지 못했습니다.}
translate k LichessPuzzlesLoadError {퍼즐 위치를 로드하지 못했습니다.}
translate k LichessPuzzlesSolve {당신 차례입니다! 최선의 움직임을 찾아보세요.}
translate k LichessPuzzlesCorrect {정답!}
translate k LichessPuzzlesWrong {그건 그런 움직임이 아닙니다. 다른 것을 시도해 보세요.}
translate k LichessPuzzlesBestMove {최고의 움직임!  계속하세요...}
translate k LichessPuzzlesSolved {퍼즐이 풀렸습니다! 축하해요!}
translate k LichessPuzzlesPlaying {퍼즐을 푸는 중...}
translate k LichessPuzzlesStop {멈추다}
translate k LichessPuzzlesNew {새로운 퍼즐}
translate k LichessPuzzlesHint {힌트 얻기}
translate k LichessPuzzlesViewSolution {솔루션 보기}
translate k LichessPuzzlesHintMsg {%s의 작품을 보세요.}
translate k LichessPuzzlesSolutionMsg {해결책:\n%s}
translate k LichessPuzzlesDifficulty {어려움:}
translate k LichessPuzzlesDiffEasiest {매우 쉬움}
translate k LichessPuzzlesDiffEasier {쉬움}
translate k LichessPuzzlesDiffNormal {보통}
translate k LichessPuzzlesDiffHarder {어려움}
translate k LichessPuzzlesDiffHardest {매우 어려움}
translate k LichessPuzzlesColor {다음과 같이 플레이하세요:}
translate k LichessPuzzlesNextColor {다음 퍼즐 색상:}
translate k LichessPuzzlesSideToMove {이동할 면}
translate k LichessPuzzlesSolvedTitle {퍼즐이 풀렸습니다!}
translate k LichessPuzzlesTheme {주제:}
translate k LichessPuzzlesMix {건강한 믹스}
translate k LichessPuzzlesId {퍼즐아이디}
translate k LichessPuzzlesPlays {두기}
translate k LichessPuzzlesThemes {테마}
translate k LichessPuzzlesPerf {유형}
translate k LichessPuzzlesClock {시계}
translate k LichessPuzzlesRated {정격}
translate k LichessPuzzlesGame {게임}
translate k LichessPuzzlesNoNew {이 설정에 대한 새로운 퍼즐을 찾을 수 없습니다.\n\n테마, 난이도 또는 퍼즐 색상을 변경해 보세요.}
# Opening Builder (tcl/tools/opening_builder_ui.tcl)
translate k ObuilderTitle {빌더 열기}
translate k ObuilderIntro {오픈 게임에 보드 위치에서 공부할 필수 라인을 추가합니다. 게임 데이터베이스는 움직임을 제공합니다. 강력한 플레이어가 선택하는 것은 당신의 것이고, 당신이 만날 가능성이 있는 상대는 상대입니다. Lichess 클라우드의 엔진 평가는 이를 확인하고 각 라인이 끝나는 위치를 판단합니다. 이미 게임에 있는 동작은 그대로 유지됩니다.}
translate k ObuilderRepertoire {레퍼토리}
translate k ObuilderLevel {적용 범위}
translate k ObuilderLevelTip {파일에 포함된 상대방의 답변 수입니다. 이는 귀하의 움직임을 선택하지 않습니다. 상대방의 평균 Elo와 스타일이 선택합니다. 빠른 준비: 게임 전에 살펴봐야 할 몇 줄입니다. 클럽: 답변이 가장 자주 만났습니다. 토너먼트: 학습하고 플레이할 수 있는 파일입니다. 백과사전: 드문 답변도 있습니다. 각 선택 사항은 고급 필드를 채웁니다.}
translate k ObuilderLevelDesc_quick {게임 시작 전 살펴보기 위한 주요 답변만: 최대 %s줄, %s는 깊게 이동합니다.}
translate k ObuilderLevelDesc_club {가장 자주 접하게 될 답글: 최대 %s줄, %s가 깊게 이동합니다.}
translate k ObuilderLevelDesc_tournament {또한 덜 일반적인 응답이므로 상대방이 당신을 놀라게 할 수 없습니다. 최대 %s 줄, %s 깊이 이동}
translate k ObuilderLevelDesc_encyclopedic {재생되는 거의 모든 것, 응답도 거의 없음: 최대 %s 줄, %s 깊이 이동}
translate k ObuilderLevel_quick {빠른 준비}
translate k ObuilderLevel_club {클럽}
translate k ObuilderLevel_tournament {토너먼트}
translate k ObuilderLevel_encyclopedic {백과사전}
translate k ObuilderCustom {관습}
translate k ObuilderOppElo {상대의 평균 Elo}
translate k ObuilderOppEloHelp {더 강한 선수도 만날 수 있나요? Elo가 아닌 보장 범위를 높이세요.}
translate k ObuilderOppEloTip {예상하는 상대의 평균 등급: 한 이벤트에 대해 해당 이벤트의; 그렇지 않으면 작년의 상대의 것입니다. 양측을 결정합니다. 그들의 답변은 200점 이내에서 상대팀의 최근 경기를 기준으로 평가됩니다. 이것이 적을수록 전체 데이터베이스의 중요성이 커집니다. 귀하의 움직임은 최소한 이 등급(2400 이상: 최소 2400 이상, 그 이상에서는 게임이 너무 적음)의 플레이어가 선택한 것입니다. 파일은 더 강한 상대에게도 적용됩니다. 그들은 평균적인 상대보다 덜 자주 파일을 떠납니다. 0 = 모든 상대.}
translate k ObuilderStyle {당신의 움직임 스타일}
translate k ObuilderStyle_main {간선}
translate k ObuilderStyleDesc_main {강한 선수들이 가장 많이 하는 동작}
translate k ObuilderStyleTip_main {각 동작마다, 여러분의 팀이 최소한 상대방의 Elo(고급: 내 동작에 대한 최소 Elo)를 평가한 게임에서 가장 자주 플레이한 동작입니다.}
translate k ObuilderStyle_trending {인기 급상승}
translate k ObuilderStyleDesc_trending {최근 몇 년간 강자들이 가장 많이 선택한 것}
translate k ObuilderStyleTip_trending {지난 몇 년간(Advanced: 최근 몇 년간) 강자들의 게임 중 점유율이 가장 높은 행보입니다.}
translate k ObuilderStyle_sidelines {부업}
translate k ObuilderStyleDesc_sidelines {덜 연주되지만 소리가 움직입니다. 상대를 놀라게 합니다.}
translate k ObuilderStyleTip_sidelines {적어도 주요 동작만큼 좋은 게임의 2-15%를 포함하는 동작: 하나가 있는 경우 클라우드 평가(최고의 0.3 이내)에 의해, 그렇지 않으면 녹색 또는 ! /!? 책 이동, 그렇지 않으면 게임 수와 성능에 따라 점수가 높은 것으로 수정됩니다.}
translate k ObuilderStyle_sharp {날카로운}
translate k ObuilderStyleDesc_sharp {복잡한 입장과 결정적인 결과}
translate k ObuilderStyleTip_sharp {무승부가 적고 점수가 최소 45%입니다. 반대편 날개에 성곽을 갖춘 왕들이 유리하게 여겨집니다.}
translate k ObuilderStyle_gambits {갬빗}
translate k ObuilderStyleDesc_gambits {이니셔티브 및 개발을 위해 제공되는 자료}
translate k ObuilderStyleTip_gambits {가장 많이 플레이한 연속 플레이에서 당신의 팀은 몇 번의 반 이동 이내에 최소한 폰다운됩니다. 여전히 42% 이상의 점수를 받아야 하며 클라우드 평가를 통해 약 -0.7보다 나쁘지 않아야 합니다.}
translate k ObuilderStyle_solid {단단한}
translate k ObuilderStyleDesc_solid {조용한 위치, 교환 및 위험이 거의 없음}
translate k ObuilderStyleTip_solid {많은 무승부, 최소 48%의 점수 및 몇 번의 반 이동 내에 조각이 교환되었습니다.}
translate k ObuilderStyleFallback {%s 위치에서는 스타일이 이동되지 않았습니다. 거기에서 메인 라인이 사용되었습니다.}
translate k ObuilderSources {출처}
translate k ObuilderDatabase {참조 데이터베이스}
translate k ObuilderDatabaseTip {통계가 나오는 게임. 열린 트리 창의 데이터베이스가 먼저 선택됩니다.}
translate k ObuilderDatabaseHelp {필수: 모든 움직임과 비율은 게임에서 나옵니다. 규모가 크고 최신일수록 좋습니다.}
translate k ObuilderBook {책}
translate k ObuilderBookTip {OpenBook Rich(.obr) 책은 동작을 판단합니다: 빨간색과 ? /?! 하나는 선택되지 않습니다. 녹색과 ! /!? Sidelines의 사운드로 간주됩니다. 모든 책, Polyglot(.bin)도 데이터베이스에 게임이 없는 행의 마지막 이동을 제공합니다.}
translate k ObuilderNoBook {책 없음}
translate k ObuilderOtherBook {다른...}
translate k ObuilderNoBookHint {게임과 클라우드 평가는 혼자서 결정합니다. Best는 좋은 수와 나쁜 수를 표시하는 ChessBase .ctg 책입니다(도구: CTG를 OBR로 변환). 하나도 없으면 Elo2400.bin이 프로그램과 함께 제공됩니다.}
translate k ObuilderObrHint {나쁘다고 표시된 동작은 선택되지 않으며, 좋은 것으로 표시된 동작은 건전한 부업으로 간주됩니다.}
translate k ObuilderBinHint {데이터베이스에 게임이 없는 줄을 종료합니다: 2400명 이상의 플레이어가 선택한 Elo2400.bin. Best는 좋은 수와 나쁜 수를 표시하는 ChessBase .ctg 책입니다. 도구: CTG를 OBR로 변환합니다.}
translate k ObuilderBookMove {책}
translate k ObuilderCloudEval {Lichess 클라우드 평가}
translate k ObuilderCloudEvalHelp {Sidelines, Gambits 및 각 라인의 끝 부분에 대한 엔진의 의견입니다. 위치(FEN)는 lichess.org로 전송됩니다.}
translate k ObuilderCloudEvalTip {무료이며 계정이 없습니다. Sidelines 및 Gambits의 품질, 각 줄 끝에 있는 평가 기호, 데이터베이스에 게임이 없는 마지막 이동에 사용됩니다. 딥 포지션이 누락되는 경우가 많습니다. 네트워크가 없으면 파일은 어쨌든 빌드됩니다.}
translate k ObuilderEvalDown {Lichess 응답하지 않았습니다. 파일이 클라우드 평가 없이 빌드되었습니다.}
translate k ObuilderEvalMove {클라우드 평가}
translate k ObuilderReplyStats {각 응답이 재생되는 빈도를 기록합니다.}
translate k ObuilderReplyStatsHelp {상대방이 2개 이상의 답변을 한 경우에만 해당됩니다. 예: 3.Bc4 {Nf6 52%, Bc5 43% (52919 게임)}}
translate k ObuilderReplyStatsTip {답변 앞의 설명을 통해 각 답변이 얼마나 자주 재생되는지 한눈에 알 수 있습니다. 숫자는 트리 창에서와 같이 빌드 당일 전체 데이터베이스의 숫자입니다. 순서는 라인의 순서이며, 먼저 오늘 상대로부터 가장 가능성이 높은 응답(Elo 참조)입니다. 과거에 더 많이 플레이한 응답을 앞지른 응답은 "최근에 앞서"라고 말합니다. 예를 들어 파일이 마스크에 들어갈 경우 더 깔끔한 표기를 위해 이 기능을 끄십시오.}
translate k ObuilderAdvanced {고급의}
translate k ObuilderOpt_pCutoff {확률 임계값}
translate k ObuilderOptHelp_pCutoff {상대의 응답은 시작 위치에서 최소한 이 게임 점유율에 도달한 경우에만 포함됩니다. 낮음 = 더 큰 파일.}
translate k ObuilderOptTip_pCutoff {공유는 상대방의 선택만 계산합니다. 자신의 움직임은 공유를 감소시키지 않습니다. 빠른 준비의 가치는 몇 줄의 짧은 줄을 제공하고 토너먼트는 토너먼트 플레이어의 파일을 제공합니다.}
translate k ObuilderOpt_minGames {최소 게임}
translate k ObuilderOptHelp_minGames {더 적은 수의 게임에서 진행된 답변은 입력되지 않습니다. 습관과 우연을 구별하기에는 너무 적습니다.}
translate k ObuilderOptTip_minGames {전체 참조 데이터베이스에서 계산됩니다. 가장 많이 플레이된 응답은 예외입니다. 라인은 이동에 대한 최소 게임까지 이어집니다.}
translate k ObuilderOpt_minGamesMine {이동을 위한 최소 게임}
translate k ObuilderOptHelp_minGamesMine {당신의 움직임 중 하나는 강력한 플레이어가 적어도 이만큼 여러 번 플레이한 경우에만 후보입니다. 게임 수가 줄어들면 줄이 멈춥니다.}
translate k ObuilderOptTip_minGamesMine {강자들의 게임 중 움직임이 없을 경우 데이터베이스에 있는 모든 게임을 사용하게 됩니다.}
translate k ObuilderOpt_maxPly {최대 깊이}
translate k ObuilderOptHelp_maxPly {시작 위치에서 반쯤 이동합니다.}
translate k ObuilderOptTip_maxPly {당신의 차례에 멈추는 라인은 마지막에 당신의 움직임을 가져옵니다.}
translate k ObuilderOpt_maxLines {최대 라인}
translate k ObuilderOptHelp_maxLines {줄 수 제한: 가장 가능성이 높은 줄이 유지됩니다.}
translate k ObuilderOptTip_maxLines {선은 가장 가능성이 높은 위치부터 먼저 자라므로 캡은 어디에 있든 가장 희귀한 선을 자릅니다.}
translate k ObuilderOpt_maxReplies {직위별 답변}
translate k ObuilderOptHelp_maxReplies {각 포지션에 대해 최대 몇 명의 상대가 응답하는지입니다.}
translate k ObuilderOptTip_maxReplies {가장 많이 재생된 답변이 먼저 표시됩니다.}
translate k ObuilderOpt_myAlternatives {당신의 대안}
translate k ObuilderOptHelp_myAlternatives {주요 수 옆에 있는 두 번째 선택입니다.}
translate k ObuilderOptTip_myAlternatives {0 = 한 번만 이동합니다. 대안은 확률에 아래 가중치를 곱하는 것으로 시작하므로 선이 더 짧습니다.}
translate k ObuilderOpt_altFactor {대안의 무게}
translate k ObuilderOptHelp_altFactor {0과 1 사이: 낮을수록 두 번째 선택 항목의 줄이 짧아집니다.}
translate k ObuilderOptTip_altFactor {대안의 확률은 위치의 확률에 이 가중치를 곱한 값입니다.}
translate k ObuilderOpt_theoryElo {내 움직임에 대한 최소 Elo}
translate k ObuilderOptHelp_theoryElo {귀하의 동작은 이 등급 이상인 플레이어의 게임에서 선택됩니다. 0 = 상대방의 Elo.}
translate k ObuilderOptTip_theoryElo {0이면 상대방의 평균 Elo(최대 2400)를 따릅니다. 당신이 만나는 플레이어보다 더 강한 플레이어에게서 배울 수 있는 숫자를 쓰십시오.}
translate k ObuilderOpt_trendYears {최근 몇 년}
translate k ObuilderOptHelp_trendYears {상대의 답변과 인기 스타일에 대해 최근 몇 년이 현재로 간주되는지입니다.}
translate k ObuilderOptTip_trendYears {올해부터 다시 계산됩니다. 패션은 변합니다. 20년 전에는 흔했던 대답이 오늘날에는 거의 충족되지 않을 수도 있습니다.}
translate k ObuilderOpt_modelGames {모델 게임}
translate k ObuilderOptHelp_modelGames {모든 라인은 배울 수 있는 게임으로 끝납니다. 당신 편이 승리합니다(승리할 가치가 없는 무승부).}
translate k ObuilderOptTip_modelGames {무엇보다도 당신의 편이고 상대보다 훨씬 약하지 않은 최근 몇 년간의 강력한 플레이어가 선호됩니다. 패배한 게임은 표시되지 않습니다.}
translate k ObuilderOpt_extendMain {줄 계속하기}
translate k ObuilderOptHelp_extendMain {임계값 아래에서는 중지하는 대신 가장 많이 재생된 응답으로 라인이 계속됩니다.}
translate k ObuilderOpt_extendFloor {선이 얼마나 계속 이어지는지}
translate k ObuilderOptHelp_extendFloor {선은 임계값 아래로 계속 진행되며 그 확률은 임계값의 이 비율 이상입니다.}
translate k ObuilderOptTip_extendFloor {희귀한 줄은 가까이에서 시작하여 주요 줄보다 빨리 끝납니다. 높을수록 줄이 짧아집니다. 0 = 최대 깊이까지.}
translate k ObuilderOptTip_extendMain {그런 다음 임계값은 파일이 분기되는 위치를 결정합니다. 줄이 한동안 계속될수록 그럴 가능성이 높아집니다.}
translate k ObuilderCriticals {드물지만 위험한 답변을 추가하세요.}
translate k ObuilderCriticalsHelp {함정, 자연스러운 대답이 처리할 수 없는 움직임, 처벌할 실수: "까다로움" 또는 "실수"로 표시된 짧은 줄}
translate k ObuilderCriticalsTip {함정(자신의 평가보다 높은 점수를 얻음), 자연스러운 대답이 실패하는 대답, 좋은 대답이 하나만 있는 대답, 처벌할 가치가 있는 실수(빠르고 명백하지 않은 승리 또는 날카로운 위치). 마지막 두 개는 클라우드 평가가 필요합니다.}
translate k ObuilderCritTrap {까다로움: 플레이어가 평점보다 높은 %s Elo 점수를 얻습니다.}
translate k ObuilderCritNatural {까다로움: 자연스러운 %s 점수 %s%%, %s %s%%}
translate k ObuilderCritOnly {까다로움: %s만 보유}
translate k ObuilderCritError {실수: 처벌(%s)}
translate k ObuilderRareLevel {당신의 수준에서는 드물다: %s%% 최근 게임 중 %s-%s, %s%% 모든 게임의}
translate k ObuilderRareNow {이제 희귀함: 최근 게임 중 %s%%, 모든 게임 중 %s%%}
translate k ObuilderStyled {스타일: %s}
translate k ObuilderRefMain {주요 라인: %s%%, %s 게임}
translate k ObuilderRefBest {엔진 최고: %s, %s 깊이 %s에서 다음 이동보다 앞서}
translate k ObuilderRefOtb {전반적으로 최고: 점수 %s%% 다른 동작에 비해 플레이어의 평가가 예측하는 것보다 더 높습니다(%s 계략)}
translate k ObuilderBuild {짓다}
translate k ObuilderSearching {데이터베이스 검색 중...}
translate k ObuilderProgress {위치: %s, 행: %s}
translate k ObuilderCancelled {취소됨: 게임에 아무것도 추가되지 않았습니다.}
translate k ObuilderMoved {빌드 중에 보드가 변경되었습니다. 게임에 아무것도 추가되지 않았습니다.}
translate k ObuilderSummary {이제 게임에서: %s 라인, %s 이동, %s 반 깊이 이동}
translate k ObuilderFromStart {시작 위치에서}
translate k ObuilderGames {%s 게임}
translate k ObuilderAhead {최근 %s보다 앞서}
# Woodpecker Method trainer (tcl/tools/woodpecker_ui.tcl)
translate k WoodpeckerTitle {딱따구리 방법}
translate k WoodpeckerColName {세트}
translate k WoodpeckerColExercises {수업 과정}
translate k WoodpeckerColCycle {주기}
translate k WoodpeckerColProgress {이번 사이클}
translate k WoodpeckerColLast {마지막 세션}
translate k WoodpeckerColDays {날}
translate k WoodpeckerColTime {해결 시간}
translate k WoodpeckerColResults {해결/실패}
translate k WoodpeckerColPct {점수}
translate k WoodpeckerColDate {날짜}
translate k WoodpeckerColDuration {지속}
translate k WoodpeckerColPoints {전철기}
translate k WoodpeckerNew {새로운 세트...}
translate k WoodpeckerOpenDatabase {퍼즐 데이터베이스 열기}
translate k WoodpeckerTrain {기차}
translate k WoodpeckerEvaluate {평가하다...}
translate k WoodpeckerStats {통계}
translate k WoodpeckerDelete {삭제}
translate k WoodpeckerContinue {계속(Enter)}
translate k WoodpeckerSessionOptions {세션}
translate k WoodpeckerAutoPause {각 운동 후에 일시 중지}
translate k WoodpeckerNoIdlePause {유휴 상태일 때 멈추지 마세요(시계는 계속 작동합니다)}
translate k WoodpeckerPausedAfter {운동 후 일시 중지되었습니다. 솔루션을 단계별로 진행한 다음 계속(Enter)을 누르십시오.}
translate k WoodpeckerPause {정지시키다}
translate k WoodpeckerResume {재개하다}
translate k WoodpeckerEnd {세션 종료}
translate k WoodpeckerNoSets {아직 설정되지 않음: Scid에 포함된 퍼즐로 시작하거나 Lichess에서 더 많은 퍼즐을 다운로드하거나 PGN 책을 사용하려면 New set을 누르십시오.}
translate k WoodpeckerUnrated {%d 중 %d 연습문제에는 ! / !! 점수: 보너스를 얻기 위해 세트를 평가합니다(이전 세션도 다시 채점됩니다).}
translate k WoodpeckerCycleOver {사이클 %d이 완료되었습니다. %s까지 휴식을 취한 후 반나절로 다음 주기가 시작됩니다.}
translate k WoodpeckerCycleLine {주기 %d: %d/%d 완료, %d일 계획, 마감일 %s.}
translate k WoodpeckerQuotaLine {오늘: %d 중 %d 운동.}
translate k WoodpeckerQuotaRaised {조금 뒤쳐졌네요. 오늘의 목표는 %d 대신에 %d.}
translate k WoodpeckerDeadlineMoved {휴식 시간 이후 마감일은 %d일씩 %s로 변경되었습니다. 일일 목표는 %d입니다.}
translate k WoodpeckerOverStretch {주기가 계획된 길이의 두 배에 도달했습니다. 마감일은 %s에 유지되고 일일 목표는 %d입니다.}
translate k WoodpeckerDeleteAsk {세트 삭제 "%s" 데이터베이스와 통계로?}
translate k WoodpeckerNewTitle {새로운 딱따구리 세트}
translate k WoodpeckerName {이름}
translate k WoodpeckerFromLichess {Lichess의 퍼즐}
translate k WoodpeckerFromPuzzles {Scid에 포함된 퍼즐(등급 Lichess 퍼즐)}
translate k WoodpeckerAdvanced {고급의}
translate k WoodpeckerUseLichess {포함된 세트 대신 Lichess에서 퍼즐을 받으세요}
translate k WoodpeckerPicking {퍼즐을 고르는 중...}
translate k WoodpeckerShortAsk {오직 %d ~의 %d 요청된 퍼즐은 Scid에 포함된 퍼즐 중 귀하의 레벨에 남아 있습니다.

다른 것을 다운로드하세요 %d 리체스에서?

아니요: 발견된 퍼즐로 세트가 생성됩니다.}
translate k WoodpeckerNoPuzzles {이 레벨, 테마 및 측면에는 퍼즐이 남아 있지 않습니다.}
translate k WoodpeckerCount {수업 과정}
translate k WoodpeckerDifficulty {어려움}
translate k WoodpeckerTheme {주제}
translate k WoodpeckerThemeMix {혼합(권장)}
translate k WoodpeckerColor {옆}
translate k WoodpeckerColor_both {둘 다}
translate k WoodpeckerColor_white {하얀색}
translate k WoodpeckerColor_black {검은색}
translate k WoodpeckerToken {Lichess 토큰}
translate k WoodpeckerFromFile {PGN 또는 Scid 데이터베이스(예: 책)}
translate k WoodpeckerFileHelp {셋업 포지션에서 시작하는 각 게임은 연습이 됩니다. 메인 라인이 솔루션이고 변형은 무시됩니다. 작가님! 그리고 !! 보관됩니다.}
translate k WoodpeckerDays1 {첫 번째 주기(일)}
translate k WoodpeckerRestDays {주기 사이의 휴식(일)}
translate k WoodpeckerDaysHelp {각각의 이후 주기는 이전 주기의 절반을 차지합니다. 목표는 매 주기마다 해결 시간을 절반으로 줄이는 것입니다.}
translate k WoodpeckerLoad {에 대한 %d 하루에 운동하기 %d 날.}
translate k WoodpeckerLoadOneDay {하루 동안 모든 %d 운동을 수행합니다.}
translate k WoodpeckerLoadLeft {에 대한 %d 위해 하루에 운동을 한다 %d 일 남았습니다.}
translate k WoodpeckerCircle {내부 원...}
translate k WoodpeckerCircleTitle {내부 서클}
translate k WoodpeckerCircleIntro {전체 세트를 볼 시간이 충분하지 않나요? 첫 번째 운동만 유지하세요. 이 운동은 주기가 되며 일반적인 휴식일과 통계를 사용하여 원하는 만큼 자주 반복할 수 있습니다. 아무것도 삭제되지 않습니다. 다른 연습은 사용자가 무엇을 할지 결정할 때까지 기다립니다.}
translate k WoodpeckerCircleSize {서클에서의 운동}
translate k WoodpeckerCircleOf {%d의}
translate k WoodpeckerCircleDaysLeft {주기의 남은 일수 %d}
translate k WoodpeckerCircleDaysNext {주기 %d의 일수}
translate k WoodpeckerCircleRest {다른 %d 연습:}
translate k WoodpeckerCircleKeep {이 세트에 넣어두세요}
translate k WoodpeckerCircleMove {지금 새 세트로 옮기세요}
translate k WoodpeckerCircleGive {포함된 퍼즐로 돌려주세요}
translate k WoodpeckerCircleKeepHelp {추천합니다. 그들은 ! 그리고 !! 그리고 사이클에서 제외됩니다. 나중에 Inner Circle을 사용하여 엽니다...: 그런 다음 서클 뒤에 옵니다.}
translate k WoodpeckerCircleMoveHelp {그들은 그들 자신의 일정에 따라 훈련을 받은 그들 자신의 집합이 됩니다. 이 세트는 원만 유지합니다.}
translate k WoodpeckerCircleGiveHelp {그들은 이 세트를 영원히 남겨두고 새로운 세트가 그들을 다시 그릴 수 있습니다. 그들에 대한 귀하의 통계는 그대로 유지됩니다.}
translate k WoodpeckerCircleOpenNow {이 주기는 원을 마친 다음 %d 열린 연습을 계속합니다. 이후의 모든 주기는 그 순서를 유지합니다. 즉, 원이 먼저, 그 다음이 다른 것입니다.}
translate k WoodpeckerCircleOpenNext {사이클 %d부터 모든 사이클에는 모든 %d 운동이 포함됩니다. 먼저 원을 그린 다음 열린 운동을 합니다.}
translate k WoodpeckerCircleNewName {새 세트의 이름}
translate k WoodpeckerCircleStart {서클을 시작하세요}
translate k WoodpeckerCircleState {이 세트는 내부 서클, 즉 첫 번째 %d 운동을 훈련합니다. 다른 %d은 잠겨 있습니다. 그들에게 무슨 일이 일어나야 할까요?}
translate k WoodpeckerCircleOpenHere {원 뒤에 이 세트로 열어보세요.}
translate k WoodpeckerCircleOpenMove {새 세트로 이동}
translate k WoodpeckerCircleOpenGive {포함된 퍼즐로 돌려주세요}
translate k WoodpeckerCircleOpen {열려 있는}
translate k WoodpeckerCircleGiveAsk {%d 연습문제를 포함된 퍼즐에 다시 제공하시겠습니까? 그들은 이 세트를 영원히 남겨두고(통계는 유지됨) 새 세트에서 다시 그릴 수 있습니다.}
translate k WoodpeckerCirclePart {%s, 파트 2}
translate k WoodpeckerCircleNote {내부 서클: 첫 번째 %d 운동을 훈련합니다. %d 더 많은 항목이 잠겨 있습니다(내부 원... 열려면).}
translate k WoodpeckerCircleNone {이 사이클에는 내부 서클에 대한 운동 수가 너무 적습니다.}
translate k WoodpeckerCircleMoved {%d 운동이 새로운 세트 "%s"로 이동되었습니다.}
translate k WoodpeckerDanger {위험지대}
translate k WoodpeckerReset {통계 재설정...}
translate k WoodpeckerResetTitle {통계 재설정}
translate k WoodpeckerResetAsk {마치 새로운 것처럼 사이클 1부터 "%s"를 다시 시작하시겠습니까?

지금까지의 통계(%d 플레이한 운동)는 삭제되지 않고 세트의 폴더에 보관됩니다. "통계 복원"을 통해 다시 가져옵니다. 연습과 그들의! 그리고 !! 그대로 있어라. 내부 원이 제거되므로 사이클이 다시 전체 세트가 됩니다.}
translate k WoodpeckerResetDo {다시 놓기}
translate k WoodpeckerRestore {%s의 통계 복원...}
translate k WoodpeckerRestoreAsk {%s에 남겨두었던 통계를 다시 가져오시겠습니까?}
translate k WoodpeckerRestoreSwap {현재 실행된 운동(%d 운동)은 제자리에 보관되므로 다시 전환할 수 있습니다.}
translate k WoodpeckerCreate {만들다}
translate k WoodpeckerBadNumber {유효한 숫자가 아닙니다: %s}
translate k WoodpeckerNoDifficulty {최소한 하나의 난이도와 여러 가지 연습을 선택하십시오.}
translate k WoodpeckerDownloading {Lichess에서 퍼즐을 다운로드하는 중...}
translate k WoodpeckerBuilding {세트의 데이터베이스 구축 중...}
translate k WoodpeckerCreateFailed {세트를 생성할 수 없습니다:
%s}
translate k WoodpeckerCreated {생성된 세트: %d 운동.}
translate k WoodpeckerFewer {리치가 준 %d ~의 %d 퍼즐이 요청되었습니다.}
translate k WoodpeckerNoFile {%s을(를) 읽을 수 없습니다.}
translate k WoodpeckerSkipped {%d 게임을 건너뛰었습니다(설정 위치가 없거나 이동이 없음).}
translate k WoodpeckerMarksIncluded {열쇠가 움직인다! 그리고 !! 이미 표시되어 있으므로 시작할 수 있습니다. 메뉴에서 자체 엔진을 사용하여 세트를 계속 평가할 수 있습니다.}
translate k WoodpeckerEvalRecommended {지금 리뷰로 평가해 보시겠어요? 적극 권장합니다. 키 동작을 표시합니다! 및 !!는 보너스 포인트를 획득합니다. 운동당 약 1초가 소요되며 나중에 수행할 수도 있습니다.}
translate k WoodpeckerLevel_easiest {가장 쉬운}
translate k WoodpeckerLevel_easier {더 쉽게}
translate k WoodpeckerLevel_normal {정상}
translate k WoodpeckerLevel_harder {더 세게}
translate k WoodpeckerLevel_hardest {가장 어렵다}
translate k WoodpeckerEvalBusy {평가가 이미 실행 중입니다.}
translate k WoodpeckerSomeAnnotated {주석이 이미 에 있습니다. %d ~의 %d 수업 과정. 리뷰로 다른 항목을 완료하시겠습니까, 아니면 리뷰로 모든 항목을 덮어쓰시겠습니까?}
translate k WoodpeckerComplete {리뷰를 완료하세요}
translate k WoodpeckerOverwrite {리뷰로 덮어쓰기}
translate k WoodpeckerAllAnnotated {모든 %d 운동에는 이미 주석이 달려 있으므로 검토는 선택 사항입니다. 작성자의 표시를 리뷰의 표시로 덮어쓰시겠습니까?}
translate k WoodpeckerKeep {주석을 유지하세요}
translate k WoodpeckerEvaluating {세트 평가 중...}
translate k WoodpeckerEvalPhase_deep {검토: 솔루션 검색}
translate k WoodpeckerEvalPhase_shallow {검토: 어떤 움직임이 분명한지}
translate k WoodpeckerEvalPhase_write {마크 쓰기}
translate k WoodpeckerEvalDone {평가 완료: %d 연습; %d 표시된 움직임 ! !!로 표시된 %d는 %d 중에서 찾기로 이동합니다.}
translate k WoodpeckerNoEngine {UCI 엔진이 구성되지 않았습니다(도구 > 엔진).}
translate k WoodpeckerEvalAsk {이 엔진을 사용하여 %d 연습을 평가합니다.}
translate k WoodpeckerOtherMode {또 다른 훈련이나 게임은 보드를 사용하는 것입니다.}
translate k WoodpeckerDatabaseBusy {다른 게임이나 훈련이 보드를 사용하는 동안에는 세트의 데이터베이스를 읽을 수 없습니다. 완료한 후 다시 시도하세요.}
translate k WoodpeckerDatabaseUnsaved {세트의 데이터베이스에 저장되지 않은 변경사항이 있습니다. 계속하기 전에 저장하거나 삭제하세요.}
translate k WoodpeckerNoSlot {세션에 사용 가능한 데이터베이스 슬롯이 없습니다. 데이터베이스를 닫고 다시 시도하세요.
(%s)}
translate k WoodpeckerRestAsk {나머지 날은 %s에 끝납니다. 어쨌든 %d 사이클을 시작하시겠습니까?}
translate k WoodpeckerUnratedShort {%d 연습은 평가되지 않습니다. 줄 수만 계산됩니다.}
translate k WoodpeckerRes1 {해결됨}
translate k WoodpeckerRes2 {실패한}
translate k WoodpeckerPaceHead {평균}
translate k WoodpeckerPacePer {운동마다}
translate k WoodpeckerPaceTarget {대상 %s s}
translate k WoodpeckerCardStreak {줄}
translate k WoodpeckerCardPoints {전철기}
translate k WoodpeckerCardDeadline {사선}
translate k WoodpeckerStreakSub {연속으로 청소하다}
translate k WoodpeckerPointsSub {가능한}
translate k WoodpeckerDaysLeft {일 남음}
translate k WoodpeckerExercise {운동 %d ~의 %d}
translate k WoodpeckerWhiteToMove {흰색으로 이동}
translate k WoodpeckerBlackToMove {이동하려면 검정색}
translate k WoodpeckerYourMove {당신의 움직임.}
translate k WoodpeckerSolved {해결되었습니다!}
translate k WoodpeckerFailed {실패한.}
translate k WoodpeckerPoints {+%s / %s}
translate k WoodpeckerNoMarks {(평가되지 않음: 아직 없음 ! / !! 보너스)}
translate k WoodpeckerQuotaDone {오늘 목표달성! 계속하거나 세션을 종료하세요.}
translate k WoodpeckerSolutionShown {보드나 카드에 있는 솔루션을 단계별로 진행한 다음 Enter 키를 누릅니다.}
translate k WoodpeckerPaused {일시중지되었습니다.}
translate k WoodpeckerAutoPaused {일시 중지됨: 2분 동안 움직이지 않습니다. 떨어져 있는 시간은 포함되지 않습니다.}
translate k WoodpeckerSessionOver {세션 종료}
translate k WoodpeckerCycleComplete {사이클 %d 완료!}
translate k WoodpeckerSumDate {날짜}
translate k WoodpeckerSumDuration {지속}
translate k WoodpeckerSumExercises {운동 완료}
translate k WoodpeckerSumPoints {%s ~의 %s 전철기}
translate k WoodpeckerSumAvg {운동당 평균}
translate k WoodpeckerSumQuota {오늘의 목표}
translate k WoodpeckerSumCompare {이전 주기에 비해: %d 더 빠르고, %d 더 느리고, %d 오류가 수정되었으며, %d 새로운 오류가 발생했습니다.}
translate k WoodpeckerSumReview {검토하려면: 운동 %s}
translate k WoodpeckerCyclesTitle {사이클}
translate k WoodpeckerSessionsTitle {세션}
translate k WoodpeckerStatsNote {포인트는 평가 표시 %d를 사용합니다. 이전 세션은 동일한 점수로 다시 채점되므로 주기가 공정하게 비교됩니다.}
translate k WoodpeckerNoData {아직 주기가 없습니다.}
translate k WoodpeckerChartLegend {막대: 해결 시간 점선: 목표(이전 주기가 반으로 줄임)}
translate k WoodpeckerTagline {같은 세트를 계속해서 더 빠르게 풀어보세요.}
translate k WoodpeckerExit {세션에서 나가기}
translate k WoodpeckerMore {더 많은 연습}
translate k WoodpeckerToday {오늘}
translate k WoodpeckerCycleShort {사이클 %d}
translate k WoodpeckerDaysPlanned {%d일 예정}
translate k WoodpeckerExercisesShort {수업 과정}
translate k WoodpeckerDeadline {마감일 %s}
translate k WoodpeckerHidden {여기에 해결책이 나타납니다.}
translate k WoodpeckerSumCycle {주기}
translate k WoodpeckerTokenSave {저장하고 확인하세요}
translate k WoodpeckerTokenCreate {토큰 생성(범위 퍼즐:읽기)}
translate k WoodpeckerTokenOk {✓ 토큰 작동: %s.}
translate k WoodpeckerTokenRating {퍼즐 등급 %s.}
translate k WoodpeckerTokenNoScope {이 토큰에는 puzzle:read 범위가 없습니다. 위의 링크를 사용하여 토큰을 만드세요.}
translate k WoodpeckerTokenInvalid {Lichess는 이 토큰을 모릅니다.}
translate k WoodpeckerTokenUnchecked {토큰을 확인할 수 없습니다(연결이 없습니까?). 그대로 사용됩니다.}
translate k WoodpeckerTokenChecking {토큰 확인 중...}
translate k WoodpeckerTokenMissing {토큰이 없나요? 위에 입력된 퍼즐 등급(Lichess 프로필, 퍼즐)으로도 작동합니다. 다운로드 속도가 느려지고 Lichess에서 이미 해결한 퍼즐이 나타날 수 있습니다. 토큰을 사용하면 더 빠릅니다.}
translate k WoodpeckerPreset_automatic {자동(더 쉬움)}
translate k WoodpeckerPreset_standard {표준(권장)}
translate k WoodpeckerPreset_challenge {도전적이다}
translate k WoodpeckerPreset_tough {힘들다 (대부분 당신의 수준 이상)}
translate k WoodpeckerPreset_custom {관습...}
translate k WoodpeckerPresetHelp_automatic {대부분 간단한 전술, 한 번에 보는 것이 이 책의 첫 번째 목표이다.}
translate k WoodpeckerPresetHelp_standard {4분의 1은 더 쉬우며, 대부분은 귀하의 수준에 가깝고, 몇 가지 더 어려운 것은 책의 초급 및 중급 섹션의 비율입니다.}
translate k WoodpeckerPresetHelp_challenge {자신의 레벨 주변 및 그 이상, 강력한 플레이어를 위한 것입니다(책의 고급 섹션과 같은).}
translate k WoodpeckerPresetHelp_tough {스트레칭을 원하는 강력한 플레이어의 경우 대부분 레벨보다 훨씬 높습니다.}
translate k WoodpeckerPresetHelp_custom {각 Lichess 레벨의 점유율을 직접 선택하세요.}
translate k WoodpeckerPresetRating {레벨은 Lichess 퍼즐 등급(%s)을 기준으로 합니다.}
translate k WoodpeckerPresetNoRating {레벨은 Lichess 퍼즐 등급에 따라 달라집니다.}
translate k WoodpeckerRatingAsk {당신의 Lichess 퍼즐 평가}
translate k WoodpeckerBadRating {Lichess 퍼즐 등급(400-3200)을 입력하세요. 이는 퍼즐 아래의 Lichess 프로필에 있습니다.}
translate k WoodpeckerPresetStated {레벨은 입력한 등급(%s)을 기준으로 합니다.}
translate k WoodpeckerDataDir {Woodpecker Method 데이터 폴더(비어 있음: Scid 자체)}
translate k WoodpeckerNoDataDir {딱따구리 데이터 폴더를 찾을 수 없습니다.\n%s\n\n드라이브가 연결되어 있습니까? 폴더는 옵션 > 리소스에서 설정됩니다.}
translate k WoodpeckerDataDirMove {%d 딱따구리 세트는 이전 데이터 폴더에 있습니다:\n%s\n\n새 폴더로 이동하시겠습니까?\n%s\n\n아니요: 새 폴더는 비어 있게 시작되고 세트는 그대로 유지됩니다.}
translate k WoodpeckerDataDirHasSets {새 데이터 폴더에는 이미 %d 세트가 있습니다(다른 컴퓨터에서 동기화되었나요?):\n%s\n\nScid는 이를 사용합니다. 이전 폴더 세트는 다음 위치에 유지됩니다.\n%s}

# Board screenshot
menuText k ToolsScreenshot "보드 스크린샷" 0 \
  {현재 보드 위치를 PNG 이미지로 저장}
translate k ScreenshotTitle {보드 스크린샷}
translate k ScreenshotFileType {PNG 이미지}
translate k ScreenshotOverwrite {해당 이름의 파일이 이미 존재합니다. 덮어쓰시겠습니까?}
translate k ScreenshotError {스크린샷을 저장할 수 없습니다.}
translate k ScreenshotSaved {보드 스크린샷이 저장되었습니다:}

# Lichess study publishing
# Publish database games as chapters of a Lichess study.
# Designed by TBergh98 (https://github.com/TBergh98).
menuText k ToolsPublishLichessStudy "현재 게임을 Lichess 연구에 게시..." 0 \
  {현재 게임을 Lichess 연구 중 하나의 새로운 장으로 게시하세요.}
translate k LichessStudyTitle {Lichess 연구에 게시}
translate k LichessStudyToPublish {게시하려면: %s (게임당 하나의 챕터)}
translate k LichessStudyToken {Lichess 토큰:}
translate k LichessStudyCreateToken {토큰 만들기(범위 study:read 및 study:write)}
translate k LichessStudySearch {검색 연구:}
translate k LichessStudyChapterSettings {챕터 설정}
translate k LichessStudyOrientation {정위:}
translate k LichessStudyOrientationAuto {오토매틱}
translate k LichessStudyAnalysisMode {분석 모드:}
translate k LichessStudyModeNormal {정규분석}
translate k LichessStudyModeConceal {다음 동작 숨기기}
translate k LichessStudyModePractice {컴퓨터로 연습하기}
translate k LichessStudyModeGamebook {대화형 수업}
translate k LichessStudyCreateNew {또는 새로운 연구를 생성하세요}
translate k LichessStudyName {이름:}
translate k LichessStudyVisibility {시계:}
translate k LichessStudyVisPrivate {사적인}
translate k LichessStudyVisUnlisted {미등록}
translate k LichessStudyVisPublic {공공의}
translate k LichessStudyCreateAndPublish {생성 및 게시}
translate k LichessStudyAddByLink {귀하가 기여한 연구(링크):}
translate k LichessStudyUnnamed {연구 %s}
translate k LichessStudyAddButton {추가하다}
translate k LichessStudyReload {목록 새로고침}
translate k LichessStudyPublishButton {게시}
translate k LichessStudyPublishGames {Lichess 연구(%s)에 게시...}
translate k LichessStudyAddedByLink {링크로 추가됨}

translate k LichessStudyNeedToken {Lichess 토큰을 붙여넣고 "저장"을 누르세요.}
translate k LichessStudyLoading {연구 로드 중...}
translate k LichessStudyAccountStatus {계정 %s: %s 연구. 하나를 선택하고 "게시"를 누르세요.}
translate k LichessStudyTokenInvalid {토큰에 잘못된 문자가 포함되어 있습니다. Lichess에서 다시 복사하세요.}
translate k LichessStudySaveTokenFirst {먼저 Lichess 토큰을 저장하세요.}
translate k LichessStudyChecking {연구 %s 확인 중...}
translate k LichessStudyPickStudy {먼저 목록에서 연구를 선택하세요.}
translate k LichessStudyAddLinkPrompt {연구 링크를 붙여넣으세요. https://lichess.org/study/AbCd1234}
translate k LichessStudyNameLength {연구 이름은 2~100자여야 합니다.}
translate k LichessStudyCreating {연구 만들기 "%s"...}
translate k LichessStudyCreateFailed {"%s" 연구를 만들 수 없습니다: %s\n\n아무것도 게시되지 않았습니다.}
translate k LichessStudyDbClosed {데이터베이스가 더 이상 열려 있지 않습니다.}
translate k LichessStudyTooManyGames {%s 게임을 선택했지만 Lichess 연구에는 최대 %s개의 챕터가 포함됩니다.}
translate k LichessStudyNoGame {보드에 게임이 없습니다.\n\n데이터베이스에서 게임을 게시하려면 게임 목록에서 게임을 선택하고 마우스 오른쪽 버튼 클릭 메뉴를 사용하세요.}
translate k LichessStudyNoUsername {Lichess 답변에서 사용자 이름을 읽을 수 없습니다.}
translate k LichessStudyCurlNotFound {curl 찾을 수 없음: Lichess과(와) 대화해야 합니다.}
translate k LichessStudyGameNotFound {데이터베이스에서 게임 %s을(를) 찾을 수 없습니다.}
translate k LichessStudyCannotRead {게임 %s을(를) 읽을 수 없습니다: %s}

translate k LichessStudyFull {연구가 가득 찼습니다. Lichess 연구는 최대 %s 장을 보유합니다.}
translate k LichessStudyNoAnswer {Lichess에서 응답이 없습니다. 인터넷 연결을 확인하세요.}
translate k LichessStudy401 {토큰이 잘못되었거나 만료되었습니다(401).}
translate k LichessStudy403 {권한 거부됨(403): 토큰에 study:read/study:write 범위가 부족하거나 이 연구에 쓸 수 없습니다.}
translate k LichessStudy404 {연구를 찾을 수 없음(404) 또는 비공개이며 회원이 아닙니다.}
translate k LichessStudy429 {Lichess(429)에 대한 요청이 너무 많습니다. 잠시 기다렸다가 다시 시도하세요.}
translate k LichessStudyHttpError {Lichess (HTTP %s): %s}
translate k LichessStudyUnexpected {Lichess (HTTP %s)에서 예상치 못한 답변이 나왔습니다. %s}
translate k LichessStudyNetworkError {네트워크 오류: %s}

translate k LichessStudyOvfFree {"%s"밖에 없어요 %s 무료 챕터 %s (Lichess 제한), 하지만 게시하고 싶습니다. %s 계략.}
translate k LichessStudyOvfFull {"%s"이(가) 꽉 찼습니다. Lichess 연구는 최대 %s개의 챕터를 보유합니다.}
translate k LichessStudyOvfQuestion {%s\n\n무엇을 하고 싶으신가요?}
translate k LichessStudyOvfFirst {여기에 첫 번째 %s 게임만 게시하세요. (%s은(는) 게시되지 않습니다.)}
translate k LichessStudyOvfSplit {첫 번째 %s 게임을 여기에 게시하고 다른 %s 게임을 새 연구에 게시하세요.}
translate k LichessStudyOvfAllNew {새로운 연구를 통해 모든 %s 게임 게시}
translate k LichessStudyOvfName {새 연구 이름:}

translate k LichessStudyCancelled {게시 취소됨: 게시된 내용이 없습니다.}
translate k LichessStudyCheckingFree {"%s"에서 사용 가능한 챕터를 확인하는 중...}
translate k LichessStudyPublishing {%s 게임을 "%s"에 게시하는 중...}
translate k LichessStudyGamesNotPublished {연구가 가득 차서 게시되지 않은 게임: %s.}
translate k LichessStudyEmptyNew {새 연구 "%s"가 생성되었지만 게임(%s)이 포함되어 있지 않습니다.}
translate k LichessStudyNothingPublished {게시된 내용이 없습니다.%s}
translate k LichessStudyReport {생성됨 %s ~의 %s 장(%s).%s\n\n브라우저에서 연구를 여시겠습니까?}
translate k LichessStudyReportItem {%s 안에 "%s"}
translate k LichessStudyNoChapters {생성된 챕터가 없습니다.%s}
translate k LichessStudyReports {Lichess 보고: %s}

translate k About {에 대한}
translate k AboutConfigDir {구성 디렉터리: %s}
translate k Back {뒤로}
translate k Apply {적용하다}
translate k Browse {찾아보기}
translate k Cancel {취소}
translate k Continue {계속하다}
translate k Clear {지우기}
translate k Close {뭐}
translate k Contents {소모}
translate k Defaults {그랬어요}
translate k InvertSearch {검색 반전}
translate k Delete {삭제}
translate k Graph {그래프}
translate k Help {돕다}
translate k Hide {숨다}
translate k Import {가져오다}
translate k Index {색깔}
translate k LoadGame {게임로드}
translate k PgnOpenInViewer {PGN 뷰어에서 열기}
translate k MergeGame {긴급 경기}
translate k MergeVariation {변형 병합}
translate k MergeVariationIn {변형 병합}
translate k MergeGames {긴급 경기}
translate k MergeIncludeVars {변형 및 의견 포함}
translate k MergeUpToMove {이동까지:}
translate k MergeUnsavedGame {아직 저장되지 않은 오픈 게임}
translate k MergeChooseGame {목록에서 병합할 게임을 선택하세요.}
translate k MergeNothingNew {이 게임에는 이미 이러한 동작이 모두 포함되어 있습니다.}
translate k Preview {미리보기}
translate k Revert {되돌리기}
translate k Rename {이름이}
translate k Save {저장}
translate k Presets {사전 설정}
translate k SavePreset {검색 사전 설정 저장}
translate k PresetName {사전 설정 이름:}
translate k Search {찾다}
translate k Stop {정지}
translate k Store {저장}
translate k Update {업데이트}
translate k ChangeOrient {창 변경}
translate k ShowIcons {아이콘 표시}
translate k None {없음}
translate k First {첫 번째}
translate k Current {현재의}
translate k Last {마지막}

# General messages:
translate k game {게임}
translate k games {게임}
translate k move {이동하다}
translate k moves {운동}
translate k all {모두}
translate k Yes {예}
translate k No {아니요}
translate k AreYouSure {확실합니까?}
translate k Both {둘 다}
translate k King {킹}
translate k Queen {퀸}
translate k Rook {룩}
translate k Bishop {비숍}
translate k Knight {나이트}
translate k Pawn {전화}
translate k White {백}
translate k Black {흑}
translate k Player {플레이어}
translate k Rating {평가}
translate k RatingDiff {등급 차이(백색 - 흑색)}
translate k AverageRating {평균적으로}
translate k Event {이벤트}
translate k Site {장소}
translate k Country {국가}
translate k IgnoreColors {색상을 무시하세요}
translate k Date {데이트}
translate k EventDate {행사 날짜}
translate k Decade {10년}
translate k Year {년도}
translate k Month {월}
translate k Months {1월 2월 3월 4월 5월 6월 7월 8월 9월 10월 11월 12월}
translate k Days {일월 화 수 목 금 토}
translate k YearToToday {-1년}
translate k YearToTodayTooltip {1년 전 오늘부터 데이트를 설정하세요.}
translate k Result {결과}
translate k Round {라운드}
translate k Length {길이}
translate k ECOCode {에코코드}
translate k ECO {에코}
translate k Deleted {삭제됨}
translate k SearchResults {검색결과}
translate k OpeningTheDatabase {데이터베이스}
translate k Database {변수}
translate k MenuDatabaseSlot {베이스 %d: %s}
translate k MenuImportIntoSlot {%d로: %s}
translate k Filter {핀}
translate k noGames {게임 없음}
translate k allGames {모든 게임}
translate k empty {없어}
translate k clipbase {클립베이스}
translate k score {점수}
translate k StartPos {시작 위치}
translate k Total {총}
translate k readonly {인구의 승리}

# Import a game collection (Database > Import Lumbra Gigabase, Import Ajedrez ...):
translate k DbDlBusy {게임 컬렉션을 이미 가져오는 중입니다. 완료될 때까지 기다려 주십시오.}
translate k DbDlTarget {게임을 다음 위치에 넣으세요:}
translate k DbDlNewBase {새로운 데이터베이스}
translate k DbDlNoDuplicates {공개 데이터베이스에 이미 있는 게임(동일한 플레이어, 날짜, 결과 및 동작)은 건너뛰므로 나중에 다시 가져오면 새 게임만 추가됩니다.}
translate k DbDlNewBaseTitle {새 데이터베이스 이름 지정}
translate k DbDlBaseOpen {데이터베이스 %s가 열려 있습니다. 닫거나 다른 이름을 선택하세요.}
translate k DbDlConfirm {%d 파일, %s 파일이 모두 다운로드되고 압축이 풀립니다. 압축을 풀면 게임을 가져오는 동안 게임에 몇 배의 여유 디스크 공간이 필요합니다. 계속하다?}
translate k DbDlDownloading {%s 다운로드 중: %s 중 %s}
translate k DbDlDownloadingNoSize {%s 다운로드 중: %s}
translate k DbDlUnpacking {%s 압축을 푸는 중...}
translate k DbDlFailed {%s을(를) 다운로드할 수 없습니다:
%s}
translate k DbDlUnreachable {서버에 연결할 수 없거나 더 이상 파일이 없습니다.}
translate k DbDlIncomplete {전체 파일이 도착하기 전에 다운로드가 중지되었습니다.}
translate k DbDlNoDownloader {다운로드하려면 curl 또는 Tcl tls 패키지가 필요합니다.}
translate k DbDlNo7z {.7z 파일의 압축을 풀려면 7-Zip(7zz, 7z 또는 7za) 또는 bsdtar가 필요합니다. 그 중 하나를 설치하거나 파일의 압축을 직접 풀고 그 안에 있는 .pgn 또는 .si5 파일을 선택하세요.}
translate k DbDlUnpackFailed {%s 압축을 풀 수 없습니다.
%s}
translate k DbDlNoGames {%s에서 PGN 파일이나 Scid 데이터베이스를 찾을 수 없습니다.}
translate k DbDlNeedPgn {이 파일은 새 데이터베이스만 될 수 있는 Scid 데이터베이스입니다. 공개 데이터베이스에 게임을 추가하려면 대신 PGN 파일 중 하나를 다운로드하세요.}
translate k DbDlExists {%s이(가) 이미 존재합니다. 새 데이터베이스의 다른 이름을 선택하십시오.}
translate k DbDlLumbraBrowser {Lumbra의 Gigabase는 웹 페이지에서만 다운로드할 수 있으며 이제 브라우저에서 열립니다.}
translate k DbDlLumbraNew {새 데이터베이스의 경우 "Lumbra's Gigabase OTB, si5 - Scid 5.0"(또는 "온라인") 또는 PGN 파일 중 하나를 다운로드하세요.}
translate k DbDlLumbraUpdate {데이터베이스를 최신 상태로 유지하려면 "OTB 부분 %d"와 같은 PGN 파일을 다운로드하세요. 데이터베이스에 이미 있는 게임은 건너뜁니다.}
translate k DbDlLumbraThenChoose {다운로드가 완료되면 다운로드한 파일을 선택하게 됩니다.}
translate k DbDlLumbraWaiting {다운로드가 완료되면 확인을 클릭한 다음 다운로드한 파일을 선택합니다.}
translate k DbDlLumbraFiles {Lumbra의 Gigabase 파일}
translate k DbDlChooseFile {다운로드한 Lumbra의 Gigabase 파일을 선택하세요.}
translate k DbImportTwicLatest {TWIC 가져오기(최신)}
translate k DbImportTwicCurrentYear {TWIC(현재 연도) 가져오기}
translate k DbImportTwicAll {TWIC 가져오기(모든 이슈)}
translate k DbDlTwicChecking {최신 TWIC 문제를 확인하는 중...}
translate k DbDlTwicProgress {TWIC #%d (%d of %d) 다운로드 중...}
translate k DbDlTwicUnpacking {TWIC #%d (%d of %d) 압축 풀기 및 병합 중...}
translate k DbDlTwicMissing {%d 중 %d TWIC 문제를 다운로드할 수 없습니다.
%s

다운로드한 이슈를 가져오시겠습니까?}

# Import games (skip duplicates):
translate k ImportInto {다음으로 가져오기:}
translate k ImportStripComments {수입 게임에서 댓글 제거}
translate k Clipbase {클립베이스}
translate k NoWritableDatabases {쓰기 가능한 데이터베이스가 열려 있지 않습니다. 먼저 데이터베이스를 열거나 생성하세요.}
translate k Imported {수입됨}
translate k Updated {업데이트됨}
translate k Into {~ 안으로}
translate k Skipped {건너뛰었습니다.}
translate k DuplicateGame {중복 게임}
translate k DuplicateGames {중복 게임}
translate k PgnErrorsWarnings {PGN 오류/경고:}
translate k NoPgnErrorsWarnings {PGN 오류나 경고가 없습니다.}
translate k NoPgnGameFound {붙여넣을 텍스트에는 PGN 게임이 포함되어 있지 않습니다.}
translate k AddGamesConfirm {%1$d 게임을 "%2$s" 데이터베이스에 추가하시겠습니까?}
translate k NoGameSelected {목록에서 선택된 게임이 없습니다.}
translate k GameCopied {게임이 클립보드에 복사되었습니다.}
translate k GamesCopied {%d 게임이 클립보드에 복사되었습니다.}
translate k GamePasted {클립보드에서 붙여넣은 게임}
translate k GamesPasted {%d 게임을 클립보드에서 붙여넣었습니다.}

# Standard error messages:
translate k ErrNotOpen {이는 공개 데이터베이스가 아닙니다.}
translate k ErrReadOnly {이 데이터베이스는 선두입니다. 대응할 수 없습니다.}
translate k ErrSearchInterrupted {중단되었습니다. 결과가 잘못되었습니다.}
translate k ErrNoClockComments {이 게임에는 [%clk] 시계 댓글이 없습니다.  이 기능을 사용하려면 설명 창(Ctrl+E)을 통해 감시 시간을 추가하세요.}
translate k WebInterfaceMissing {웹 인터페이스(scid-web)는 이 설치의 일부가 아닙니다. 버전 5.1.4.88 이후 릴리스 패키지와 함께 제공됩니다.}
translate k WebInterfaceFailed {웹 인터페이스를 시작할 수 없습니다:}
translate k WebInterfaceOpenBases {scidCommunity에서 열리는 데이터베이스는 웹 인터페이스에서 읽기 전용으로 열립니다. 브라우저에서 게임을 저장하려면 먼저 여기에서 데이터베이스를 닫으세요.\n\n브라우저에서 열린 데이터베이스는 웹 인터페이스가 중지될 때까지 여기에서 열 수 없습니다.}
translate k WebInterfaceOpenBasesWin {scidCommunity에서 열린 데이터베이스는 웹 인터페이스에서 열 수 없습니다. 브라우저에서 사용하려면 먼저 여기를 닫으세요.\n\n브라우저에서 열린 데이터베이스는 웹 인터페이스가 중지될 때까지 여기에서 열 수 없습니다.}
translate k ErrFileInUse {오류: 파일이 이미 사용 중입니다. 이 데이터베이스를 사용하는 다른 응용 프로그램을 닫으십시오.}

# Drag and drop
translate k DndCannotOpenUri {URI를 열 수 없습니다.}
translate k DndInvalidUri {잘못된 URI}
translate k DndUriRejected {URI가 거부됨}
translate k DndUriRejectedDetail {Scid 데이터베이스(.si5, .si4, .si3) 또는 PGN/EPD 파일.}
translate k DndEmptyUriList {삭제된 URI 목록에서 파일을 찾을 수 없습니다.}
translate k DndOwnerDidntRespond {삭제 실패: 선택 소유자가 응답하지 않았습니다.}




# Game information:
translate k twin {예비}
translate k deleted {삭제됨}
translate k comment {평}
translate k hidden {숨겨진}
translate k LastMove {마지막 움직임}
translate k NextMove {다음}
translate k GameStart {게임 시작}
translate k LineStart {줄의 시작}
translate k GameEnd {게임 종료}
translate k LineEnd {줄 끝}

# Player information:
translate k PInfoAll {<b>모든</b> 게임에 대한 결과}
translate k PInfoFilter {<b>필터</b> 게임에 대한 결과}
translate k PInfoAgainst {향후 결과}
translate k PInfoMostWhite {흰색으로 재개 일반}
translate k PInfoMostBlack {블랙으로 가장 일반적인}
translate k PInfoRating {내역을 평가해}
translate k PInfoBio {전기}
translate k PInfoEditInfo {정보 편집}
translate k PInfoEloFile {파일}

# Tablebase information:
translate k Draw {무승부}
translate k with {~와 함께}
translate k only {리니}
translate k lose {옷장}
translate k loses {옷장}

# Tip of the day:
translate k Tip {팁}
translate k TipAtStartup {시작 시 팁}
translate k TipConvertPGN {PGN 파일을 변환하면 더 나은 성능을 얻을 수 있습니다.}

# Tree window menus:
menuText k TreeFile "파일" 0
menuText k TreeFileFillWithBase "코스프레를 기록해 보세요." 0 {현재 원하는 모든 게임으로 캐시 파일을 채울 수 있습니다.}
menuText k TreeFileFillWithGame "게임으로 기록" 0 {현재 현재 게임으로 캐시 파일을 채집하고 있습니다.}
menuText k TreeFileSetCacheSize "사진 크기" 0 {캐시설정}
menuText k TreeFileCacheInfo "쿠키정보" 0 {센세이션에 대한 정보}
menuText k TreeFileSave "멕시코 파일 생성" 0 {트리멕시코(.stc) 파일 저장}
menuText k TreeFileFill "캐시 파일 기록" 0 \
  {세션 시작 위치로 기록 파일 기록}
menuText k TreeFileBest "최고의 게임 목록" 0 {최고의 나무 게임 목록표시}
menuText k TreeFileGraph "그래프 창" 0 {이 트리 분기에 대한 그래프 표시}
menuText k TreeFileCopy "트리를 클립보드로 복사" 1 \
  {트리 통계를 클립보드에 복사}
menuText k TreeFileClose "트리 창 닫기" 0 {트리 창 닫기}
menuText k TreeMask "마스크" 0
menuText k TreeMaskNew "새로운" 0 {새로운 마스크}
menuText k TreeMaskOpen "레스토랑이 있어요" 0 {마스크를 찾아오다}
menuText k TreeMaskOpenRecent "최근" 0 {최근 마스크}
menuText k TreeMaskSave "구하다" 0 {마스크 저장}
menuText k TreeMaskClose "뭐" 0 {마스크 닫기}
menuText k TreeMaskFillWithGame "게임으로 표시다" 0 {마스크를 게임으로 기록}
menuText k TreeMaskFillWithBase "사과로 기록" 0 {녹음에 있는 모든 게임에 기록을 남겨두세요}
menuText k TreeMaskInfo "정보" 0 {현재 마스크에 대한 통계 표시}
menuText k TreeMaskDisplay "마스크 마커 표시" 0 {마스크 데이터를 트리밍하여 표시}
menuText k TreeMaskSearch "찾다" 0 {현재 마스크에서 검색}
menuText k TreeSort "종류" 0
menuText k TreeSortAlpha "숫자순" 0
menuText k TreeSortECO "에코코드" 0
menuText k TreeSortFreq "그들" 0
menuText k TreeSortScore "점수" 0
menuText k TreeOpt "옵션" 0
menuText k TreeOptSlowmode "저속 모드" 0 {업데이트를 강화하는 방식(높은 자세)}
menuText k TreeOptFastmode "빠른 모드" 0 {업데이트를 빠른 편집할 수 있는 모드(이동 전치 없음)}
menuText k TreeOptFastAndSlowmode "빠른 속도감 있는 모드" 0 {빠른 모드, 업데이트를 수축하는 모드}
menuText k TreeOptStartStop "자동 새로고침" 0 {Tree Window의 자동 새로 고침을 전환합니다.}
menuText k TreeOptLock "잠그다" 0 {현재 데이터베이스에 대한 트리 잠금/잠금 해제}
menuText k TreeOptAutoLoadMask "마지막 마스크 자동 로드" 0 \
  {트리 창이 열리면 가장 최근에 사용한 마스크를 자동으로 엽니다.}
menuText k TreeOptTraining "훈련" 0 {트리 훈련 모드기/끄기}
menuText k TreeOptDepth "치수 이동" 0 {트리에 표시할 반 이동 전화(1-4)}
menuText k TreeOptAutosave "자동 저장 파일" 0 \
  {나무 창을 닫을 때 XML 파일 자동 저장}
menuText k TreeHelp "돕다" 0
menuText k TreeHelpTree "나무 도움말" 0
menuText k TreeHelpIndex "도움말 색인" 0
menuText k TreeFindGames "주석이 있는 대국 찾기" 0 {이 수가 주석과 함께 두어진 대국 목록을 생성합니다}
translate k SaveCache {쿠키 저장}
translate k Training {훈련}
translate k PlayFromHere {여기에서 재생}
translate k PlayFromHereHelp {시간 또는 수심 제한에 먼저 도달하면 엔진이 응답합니다. 0은 해당 필드에 제한이 없음을 의미합니다.}
translate k PlayFromHereLimit {시간 및 깊이 제한 설정}
translate k PlayFromHereBusy {현재 검토를 완료하거나 먼저 게임을 완료하세요.}
translate k TreeTrainingEndOfLine {줄의 끝에 도달했습니다.}
translate k TreeTrainingMoveNotInBase {이 이동은 데이터베이스에 없습니다.}
translate k LockTree {잠그다}
translate k TreeDepth {트리(반쯤 이동):}
translate k TreeLocked {잠긴}
translate k TreeTimingSearch {찾다}
translate k TreeTimingStats {통계}
translate k TreeBest {의}
translate k TreeBestGames {최고의 나무 게임}
translate k TreeFindAnyAnn {모든 주석}
translate k TreeFindStalePos {현재 포지션이 트리의 주석 포지션과 더 이상 일치하지 않습니다.\n해당 포지션으로 돌아가서 다시 시도하십시오.}
# Note: the next message is the tree window title row. After editing it,
# check the tree window to make sure it lines up with the actual columns.
translate k TreeTitleRow \
  {이동 ECO 체력 AvElo Perf avLen AvYear %무승부 %승리}
translate k TreeTotal {총}
translate k TreeWindowTitle {나무}
translate k DoYouWantToSaveFirst {먼저 입력하시겠습니까?}
translate k AddToMask {마스크에 추가}
translate k RemoveFromMask {마스크에서 제거}
translate k AddThisMoveToMask {이 동작을 마스크에 추가하세요}
translate k SearchMask {마스크에서 검색}
translate k DisplayMask {경찰 마스크}
translate k Nag {잔소리 코드}
translate k Marker {채점자}
translate k Include {포함하다}
translate k Exclude {괜히 방해가 되네}
translate k MainLine {본선}
translate k Bookmark {서표}
translate k NewLine {새로운 라인}
translate k ToBeVerified {확인하기}
translate k ToTrain {훈련하다}
translate k Dubious {모호한}
translate k ToRemove {제거하려면}
translate k NoMarker {마커 없음}
translate k ColorMarker {색상}
translate k WhiteMark {하얀색}
translate k GreenMark {녹색}
translate k YellowMark {노란색}
translate k BlueMark {v}
translate k RedMark {옳다}
translate k CommentMove {댓글 이동}
translate k CommentPosition {댓글 위치}
translate k AddMoveToMaskFirst {먼저 마스크에 이동 추가}
translate k OpenAMaskFileFirst {먼저 마스크 파일을 시험해 보세요.}
translate k Positions {직위}
translate k Moves {이동}

# Finder window:
menuText k FinderFile "파일" 0
menuText k FinderFileSubdirs "하위권에서 보기" 0
menuText k FinderFileClose "파일 찾기" 0
menuText k FinderSort "종류" 0
menuText k FinderSortType "에" 0
menuText k FinderSortSize "크기" 0
menuText k FinderSortMod "수정됨" 0
menuText k FinderSortName "이름" 0
menuText k FinderSortPath "길" 0
menuText k FinderTypes "에" 0
menuText k FinderTypesScid "Scid 데이터베이스" 0
menuText k FinderTypesOld "이전 형식 Scid 데이터베이스" 0
menuText k FinderTypesPGN "PGN 파일" 0
menuText k FinderTypesEPD "EPD 파일" 0
menuText k FinderTypesRep "레퍼토리 파일" 0
menuText k FinderHelp "돕다" 0
menuText k FinderHelpFinder "파일 찾기 도움말" 0
menuText k FinderHelpIndex "도움말 색인" 0
translate k FileFinder {파일 찾기}
translate k FinderDir {가려서 규제하다}
translate k FinderDirs {의 출발}
translate k FinderFiles {파일}
translate k FinderUpDir {위로}
translate k FinderCtxOpen {레스토랑이 있어요}
translate k FinderCtxBackup {지원}
translate k FinderCtxCopy {복사}
translate k FinderCtxMove {이동하다}
translate k FinderCtxDelete {삭제}

# Player finder:
menuText k PListFile "파일" 0
menuText k PListFileUpdate "업데이트" 0
menuText k PListFileClose "플레이어 찾기" 0
menuText k PListSort "종류" 0
menuText k PListSortName "이름" 0
menuText k PListSortElo "엘로" 0
menuText k PListSortGames "계략" 0
menuText k PListSortOldest "가장 오래된" 0
menuText k PListSortNewest "최신" 2

# Tournament finder:
menuText k TmtFile "파일" 0
menuText k TmtFileUpdate "업데이트" 0
menuText k TmtFileClose "반대하다 찾기" 0
menuText k TmtSort "종류" 0
menuText k TmtSortDate "데이트" 0
menuText k TmtSortPlayers "플레이어" 0
menuText k TmtSortGames "계략" 0
menuText k TmtSortElo "엘로" 0
menuText k TmtSortSite "대지" 0
menuText k TmtSortEvent "이벤트" 1
menuText k TmtSortWinner "근로자" 0
translate k TmtLimit "목록 제한"
translate k TmtMeanElo "비열한 엘로"
translate k TmtNone "일치하는 것은 없습니다."

# Graph windows:
menuText k GraphFile "파일" 0
menuText k GraphFileColor "컬러 포스트후기 저장..." 8
menuText k GraphFileGrey "그레이스케일 포스트기록 저장..." 8
menuText k GraphFileClose "창 닫기" 6
menuText k GraphOptions "옵션" 0
menuText k GraphOptionsWhite "하얀색" 0
menuText k GraphOptionsBlack "검은색" 0
menuText k GraphOptionsBoth "둘 다" 1
menuText k GraphOptionsPInfo "플레이어 정보플레이어" 0
menuText k GraphOptionsEloFile "평가 파일의 Elo" 0
menuText k GraphOptionsEloDB "데이터베이스의 Elo" 0
translate k GraphFilterTitle "분석 그래프: 순위에 따른 게임의 형태"
translate k GraphAbsFilterTitle "필터 그래프: 게임용"
translate k GraphWinPctTitle "분석 그래프: 연도별 현재 위치에서 승률(1-0 및 0-1)"
translate k ConfigureFilter "연도, 등급 및 이동에 대한 X축 구성"
translate k FilterEstimate "최종"
translate k TitleFilterGraph "scidCommunity: 그래프 분석"
translate k WinPct "기다립니다 %"
translate k GraphLine "꺾은선형 차트"
translate k GraphBar "막대 차트"
translate k GraphPopup "팝업보드"
translate k PgnVarClose {모든 변형 닫기}
translate k PgnVarOpen {모든 변형 열기}
translate k PgnEvaluate {평가하다}
translate k PgnSaveEval {평가 저장}
translate k PgnOptShort "짧은(3줄) 헤더"
translate k PgnOptSymbols "기호 주석"
translate k PgnOptIndentC "주석 들여쓰기"
translate k PgnOptIndentV "들여쓰기 변형"
translate k PgnOptColumn "열 스타일(한 줄에 한 번씩 이동)"
translate k PgnOptSpace "이동 번호 뒤의 공백"
translate k PgnOptStripMarks "컬러 사각형/화살표 코드 제거"
translate k PgnOptBoldMainLine "메인 라인 이동에 굵은 텍스트 사용"
translate k PgnOptCenter "중심 현재 이동"

# Analysis window:
translate k AddAllVariations {모든 변형}
translate k AddMove {이동 추가}
translate k RemoveMove {이동 제거}
translate k Annotate {달기}
translate k FinishGame {게임 종료}
translate k StartEngine {엔진의 변화}
translate k LockEngine {엔진을 현재 위치로 고정}
translate k AnalysisCommand {분석}
translate k PreviousChoices {이전 선택}
translate k AnnotateTime {이동당시간(초)}
translate k AnnotateAll {측면으로 이동하는 경우}
translate k AnnotateWhite {흰색 이동에만 해당}
translate k AnnotateBlack {검정색 이동에만 해당}
translate k AnnotateBlundersOnlyScoreChange {설문조사에 오류가 발생하여 다음과 같이 변경되었습니다.}
translate k LowPriority {CPU 우선순위}
translate k ConfigureInformant {제보자 가치}
translate k Informant!? {특히 운동}
translate k Informant? {운동하는}
translate k Informant?? {빅데이터}
translate k Informant?! {모호한 움직임}
translate k Informant+= {흰색이 유리함}
translate k Informant+/- {사실은 확실한 장점이 있습니다}
translate k Informant+- {이 결정적인 이점을 가지고 있습니다.}
translate k Informant+-- {유니폼에는 장점이 있습니다.}
translate k AnalysisAutoCommentTooltip {전체 게임에 대한 AI 설명 생성}
translate k MoveLabelBest {최선}
translate k MoveLabelExcellent {훌륭함}
translate k MoveLabelGood {좋음}
translate k MoveLabelInaccuracy {부정확}
translate k MoveLabelMistake {실수}
translate k MoveLabelBlunder {큰 실수}
translate k MoveLabelBrilliant {훌륭한 수}
translate k MoveLabelGreat {좋은 수}
translate k MoveLabelMiss {놓친 수}
translate k MoveLabelForced {강제}
translate k MoveLabelBook {정석}
translate k GameComment {게임 코멘트}
translate k GameCommentTooltip {이를 찾기 위해 게임을 검사하고 AI 요약을 생성합니다.}
translate k ReviewGameButton {게임 검토}
translate k ReviewGameButtonTooltip {현재 라인의 모든 수를 검토하고 평가하세요}
translate k ReviewMoveButton {수 코멘트}
translate k ReviewMoveButtonTooltip {여기서 둔 수를 평가하고 기록하세요}
translate k ReviewSettings {검토 설정}
translate k ReviewSettingsTooltip {Configure the review settings}
translate k ToolsWhatThreat {위협은 무엇입니까?}
translate k ToolsWhatThreatTooltip {차례인 쪽이 무엇을 위협하는지 엔진에 묻습니다}
translate k WhatThreatRunning {위협 분석이 이미 실행 중입니다.}
translate k WhatThreatNoEngine {설정된 엔진이 없습니다. 도구 -> 엔진 목록에서 선택하거나 먼저 엔진 창을 여십시오.}
translate k WhatThreatNoPosition {볼 수 있는 국면이 없습니다.}
translate k WhatThreatNoMove {여기에 설명할 수가 없습니다. 먼저 대국의 한 수로 이동하세요.}
translate k WhatThreatFailed {위협 분석을 실행할 수 없습니다: %s}
translate k WhatThreatNothingForcing {%s에게는 여기서 강제하는 수가 없습니다: 기물을 얻거나 체크를 거는 수가 없습니다.}
translate k ReviewVerifier {검증 엔진}
translate k ReviewVerifierOff {끄 (검증 없음)}
translate k ReviewVarLines {기록할 변화}
translate k ReviewVarCp {변화 폭 (cp)}
translate k ReviewReplaceMarks {상충되는 점수 및 평가 교체}
translate k ReviewLabelsTab {라벨}
translate k ReviewLabelsIntro {이는 리뷰가 게임의 이동 설명(게임 리뷰, 일괄 주석 및 이동 설명 모두)에 기록할 단어를 선택합니다. [%eval …]은 항상 기록됩니다. 보드 표시는 이 상자에 의해 변경되지 않습니다.}
translate k ReviewLabelDescBest {최고의 움직임, 엔진의 첫 번째 선택}
translate k ReviewLabelDescExcellent {전표, 2% 미만의 승률 상실}
translate k ReviewLabelDescGood {실수, 2~5%의 승률 상실}
translate k ReviewLabelDescInaccuracy {오류, 5~10%의 승률 상실}
translate k ReviewLabelDescMistake {오류, 10~20%의 승률 상실}
translate k ReviewLabelDescBlunder {오류, 20% 이상의 당첨 확률 상실}
translate k ReviewLabelDescBrilliant {건전한 희생, 최고의 움직임, 아직 이기지 못한 상황}
translate k ReviewLabelDescGreat {유일한 움직임, 게임을 유지하거나 잃어버린 위치를 저장}
translate k ReviewLabelDescMiss {승리의 이점이 사라졌다}
translate k ReviewLabelDescForced {유일한 합법적인 움직임이며, 다른 움직임은 플레이할 수 없습니다.}
translate k ReviewLabelDescBook {책 이동, 오프닝 책을 따릅니다.}
translate k ReviewMoveWait {검토 깊이를 기다림}
translate k ReviewMovetime {시간 한도 (ms)}
translate k ReviewCloudAdopted {%s from the cloud}
translate k ReviewCloudEval {Cloud pre-pass}
translate k ReviewEstimatedRating {퍼포먼스 레이팅 (이 대국 기준)}
translate k ReviewOpeningMoves {오프닝 동작}
translate k ReviewFromPreset {%s (엔진 프리셋에서)}
translate k ReviewProgress {국면 %s / %s 검토 중}
translate k ReviewWaitForDepth {깊이 %s 대기 중}
translate k ReviewFailed {검토 실패: %s}
translate k ReviewCoach {코치 해설}
translate k ReviewCoachProgress {%s / %s 표시 · 해설 %s / %s}
translate k ReviewCoachStreamWaiting {답변을 기다리고 있습니다...}
translate k ReviewWriting {리뷰를 쓰는 중...}
translate k ReviewCoachSettings {코치 설정...}
translate k ReviewTab {검토}
translate k ReviewCoachTab {코치}
translate k CoachRequestCeilingLabel {총 시간 제한(초):}
translate k CoachRequestCeilingHint {이 시간이 지나면 응답이 계속되는 동안에도 전체 요청이 중지됩니다. 제한이 없으면 느린 모델이 필요한 만큼 오래 완료될 수 있습니다.}
translate k CoachCeilingNoLimit {제한 없음}
translate k CoachIdleTimeoutLabel {(분) 동안 응답이 없으면 포기:}
translate k CoachIdleTimeoutHint {이 시간 동안 데이터가 도착하지 않으면 요청이 중지되고 다시 시도됩니다(0은 요청을 끕니다). 위의 총 시간 제한으로 인해 아직 도착 중인 응답이 중지될 수 있습니다.}
translate k CoachEffortLabel {추론 노력:}
translate k CoachEffortOllamaHint {이 모델에 대한 Ollama의 생각 설정.}
translate k CoachEffortOllamaUnreadHint {모델의 사고 제어를 읽을 수 없습니다. 참 또는 거짓이 Ollama의 생각 설정으로 전송됩니다.}
translate k CoachEffortOpenAIHint {이 엔드포인트가 이 모델에 대해 허용하는 값입니다. 허용되지 않는 값은 요청에 실패할 수 있습니다.}
translate k CoachEffortOpenAIUnknownHint {이 끝점은 추론 수준을 광고하지 않습니다. 이는 일반적인 이름이며 보장된 목록은 아닙니다.}
translate k CoachEffortPGSHint {Reasoning_effort로 전송됩니다. 모델 기본값은 아무것도 보내지 않습니다. 모델이 지원하는 부분에서는 어느 누구도 생각을 끄지 않으며, 더 높은 수준에서는 더 많은 생각을 요구합니다.}
translate k CoachEffortPGSThinkOff {이 모델에 대해 문서화되어 있습니다. 기본적으로 생각하지 않습니다. 생각을 켜려면 높음 또는 최대를 선택하십시오.}
translate k CoachEffortPGSThinkOn {이 모델에 대해 문서화되었습니다. 기본적으로 생각합니다. 빠르고 직접적인 답변을 원하시면 없음을 선택하세요.}
translate k CoachThinkingLevelLabel {사고 수준:}
translate k CoachThinkingBudgetLabel {생각하는 예산:}
translate k CoachEffortGeminiLevelHint {모델이 응답하기 전에 얼마나 생각할 수 있는지입니다.}
translate k CoachEffortGeminiBudgetHint {모델이 생각하는 데 사용할 수 있는 토큰, 또는 모델이 허용하는 경우 생각을 끄는 데 0입니다.}
translate k CoachEffortDeepSeekHint {이 요청에 대한 DeepSeek의 추론 노력.}
translate k CoachModelsLoading {모델 로드 중...}
translate k CoachModelsNeedKey {모델 목록을 로드하려면 먼저 API 키를 입력하세요.}
translate k CoachModelsNeedEndpoint {모델 목록을 로드하려면 먼저 엔드포인트를 입력하세요.}
translate k CoachModelsFailed {다음에서 모델 목록을 로드할 수 없습니다.}
translate k CoachPresetLabel {사전 설정:}
translate k CoachPresetSaveAs {다른 이름으로 저장...}
translate k CoachPresetUpdate {업데이트}
translate k CoachPresetDelete {삭제}
translate k CoachPresetName {사전 설정 이름:}
translate k CoachPresetSaveTitle {사전 설정 저장}
translate k ReviewCoachNoModel {코치 해설이 켜져 있지만 모델이 설정되지 않았습니다. 리뷰 설정을 열고 Coach 탭을 선택하여 공급자와 모델을 선택하십시오.}
translate k ReviewCoachKept {리뷰가 취소되었습니다: 코치 해설 %s / %s개를 유지했습니다.}
translate k ReviewCoachFailed {코치 산문: %s 중 %s 답변이 실패했습니다. %s가 산문으로 돌아왔습니다. 첫 번째 실패는 다음과 같습니다: %s}
translate k ReviewCoachDiscarded {리뷰가 완료되었지만 코치 해설은 버려졌습니다: 모델이 쓰는 동안 다른 게임이 열렸습니다.}
translate k ReviewCoachSummaryLabel {요약}
translate k ReviewCoachLevelLabel {수준}
translate k ReviewCoachOpeningLabel {열기}
translate k ReviewCoachOpeningPhase {오프닝 단계}
translate k ReviewCoachMiddlegamePhase {중간게임 단계}
translate k ReviewCoachEndgamePhase {엔드게임 단계}
translate k ReviewCoachPhase {%d-%d 이동 - 정확도 W %.1f%% B %.1f%%, ACPL W %d B %d.}
translate k ReviewReportMarker {게임 리뷰}
translate k ReviewReportSide {%s: %s%% 정확도, ACPL %d}
translate k ReviewReportKeyMoments {주요 순간: %s}
translate k ReviewReportPhases {단계: %s}
translate k ReviewReportPhase {%s 이동 %d-%d(%s %.1f / %s %.1f)}
translate k ReviewReportOpening {열기}
translate k ReviewReportMiddlegame {중간 게임}
translate k ReviewReportEndgame {최종회}
translate k TimeMs {시간(ms)}


# Book window
translate k Book {책}
translate k OtherBookMoves {반대의 책}
translate k OtherBookMovesTooltip {상대방이 대답장을 한 동작}
translate k Alphabetical {알파벳순}
translate k BookCount {서적}

# OpenBook Rich (.obr) book columns, shown in the Book window for a .obr book.
translate k ObrBookMove {이동하다}
translate k ObrBookGames {계략}
translate k ObrBookFrequency {빈도}
translate k ObrBookScore {점수}
translate k ObrBookWDB {W/D/B%}
translate k ObrBookElo {엘로}
translate k ObrBookPerf {성능}
translate k ObrBookNoStats {(통계 없음)}
translate k ObrBookDetail {%s %d 게임(주파수 %.1f%%): +%d =%d -%d (흰색/무승부/검정색) 점수 %.1f%% Elo %s 성능 %s 색상 %s 플래그 0x%02X}
translate k ObrColourRed {빨간색}
translate k ObrColourBlue {파란색}
translate k ObrColourGreen {녹색}
# Tools > Convert CTG book: ChessBase CTG book to OpenBook Rich (.obr)
translate k CtgChooseSource {CTG 책(.ctg)을 선택하십시오. 해당 .cto 및 .ctb 파일은 동일한 폴더에 있어야 합니다.}
translate k CtgChooseDest {OBR 책(.obr)을 저장할 위치를 선택하세요.}
translate k CtgConverting {변환 중}
translate k CtgConvertDone {저장된 책:}

# Configure Engines dialog:
translate k EngineList {엔진 구성}
translate k EngineName {이름}
translate k EngineCmd {컴파운드}
translate k EngineArgs {다양하게}
translate k EngineLimits {제한}
translate k EngineLimitsHint {비워 두면 제한 없음입니다.}
translate k EngineLimitsInvalid {깊이는 1-500, 시간 제한은 1-3600000ms여야 합니다. 비워 두면 제한 없음입니다.}
translate k EngineDir {가려서 규제하다}
translate k EngineElo {엘로}
translate k EngineTime {데이트}
translate k EngineNew {새로운}
translate k EngineEdit {편집하다}
translate k EngineRequired {항구의 필드는 필수입니다. 다른 것들은 선택 사항입니다}
translate k EngineNameInUse {%s 이름의 엔진이 이미 있습니다. 이 엔진을 %s(으)로 저장하시겠습니까?}
translate k EngineProtocol {통신사}
translate k EngineNotation {운동의 표기}
translate k EngineFlipEvaluation {평가를 뒤집다}
translate k EngineShowLog {통신 로그인 표시}
translate k EboardGuideReplay {전자보드: 안내 재생}
translate k EboardGuideReplayTip {이동을 완료하면 보드에 불이 들어오고 게임의 다음 이동으로 넘어갑니다.}
translate k EboardGuidePause {전자보드: 다음 이동 전 일시 정지(초)}
translate k EboardGuidePauseTip {움직인 후 보드가 다음 보드에 불을 켜기 전에 생각할 시간입니다.}
translate k EboardGuidePauseAnnotated {전자보드: 주석이 달린 동작에서 중지}
translate k EboardGuidePauseAnnotatedTip {동작에 설명이나 주석 표시(!!, !, !?, ?!, ?, ??)가 있는 경우 다음 동작을 켜기 전에 Forward를 기다립니다.}
translate k EngineNetworkd {원격 연결 제조업}
translate k EngineSelect {현재 엔진을 선택하세요}
translate k EngineAddLocal {위치 엔진 추가}
translate k EngineAddRemote {원격 엔진 추가}
translate k EngineReload {현재 엔진을 다시 로드합니다.}
translate k EngineClone {현재 엔진의 활동을 참여합니다.}
translate k EngineDuplicate {복제}
translate k EngineDelete {현재 엔진 삭제}
translate k EngineOpenWindow {엔진 창 열기}
translate k EngineShortcut {지름길}
translate k EngineShortcutNone {없음}
translate k EngineShortcutWindow {창 %s (%s)}
translate k EngineShortcutKeys {단축키}
translate k EngineShortcutKeysHelp {각 엔진 창을 시작하는 키를 선택하세요. 변경...을 누른 다음 원하는 키 조합을 누르세요. 다른 명령에서 이미 사용된 키는 거부됩니다.}
translate k EngineShortcutChange {변화...}
translate k EngineShortcutReset {F2 및 F3으로 재설정}
translate k EngineShortcutPress {엔진 창 %s에 대한 새 키 조합을 누르십시오.\nEscape가 취소됩니다.}
translate k EngineShortcutInUse {%s 키는 이미 다른 명령에서 사용되었습니다. 다른 것을 선택하세요.}
translate k EngineShortcutUnsafe {기능 키 또는 Ctrl, Alt 또는 Command가 포함된 키 조합을 선택합니다.}
translate k EngineShortcutReserved {해당 키는 운영 체제나 텍스트 편집을 위해 예약되어 있습니다. 다른 것을 선택하세요.}

# PGN window menus:
menuText k PgnFile "파일" 0
menuText k PgnFileCopy "게임을 클립보드에 복사" 0
menuText k PgnFilePrint "파일로인쇄..." 0
menuText k PgnFileClose "PGN 창 닫기" 10
menuText k PgnOpt "표시하다" 0
menuText k PgnOptColor "컬러 디스플레이" 0
menuText k PgnOptShort "간략한(3줄) 헤더" 0
menuText k PgnOptSymbols "칙칙하다" 1
menuText k PgnOptIndentC "프레스 인쇄" 0
menuText k PgnOptIndentV "성형 변형" 7
menuText k PgnOptColumn "열 스타일(한 라인에 한 쪽으로 이동)" 1
menuText k PgnOptSpace "이동번호 뒤의 공백" 1
menuText k PgnOptStripMarks "컬러 바코드/화살표 코드 제거" 1
menuText k PgnOptBoldMainLine "메인 라인 이동에 대한 내용" 4
menuText k PgnOptCenter "중심 현재 이동" 7
menuText k PgnColor "그림 물감" 0
menuText k PgnColorHeader "헤더..." 0
menuText k PgnColorAnno "이해가 안가..." 0
menuText k PgnColorComments "댓글..." 0
menuText k PgnColorVars "변형..." 0
menuText k PgnColorBackground "배경..." 0
menuText k PgnColorMain "메인라인..." 0
menuText k PgnColorCurrent "현재 이동 배경..." 1
menuText k PgnHelp "돕다" 0
menuText k PgnHelpPgn "PGN 도움말" 0
menuText k PgnHelpIndex "색깔" 0
translate k PgnWindowTitle {표법 - 게임%u}

# Notation pane (PGN window) button tooltips:
translate k TBLookupTooltip {Lichess에 대한 테이블베이스 조회}
translate k LichessEvalTooltip {현재 위치에 대한 Lichess 클라우드 평가}
translate k LichessUploadTooltip {Lichess.org에 게임 업로드}
translate k ChessComTooltip {Chess.com 분석 게시판에서 게임 열기}
translate k ChessDBTooltip {ChessDB.cn에서 현재 위치 열기}
translate k LichessOpenExTooltip {Lichess 현재 위치에 대한 탐색기 열기}
translate k LichessMonitorTooltip {실시간 업데이트 일시중지/재개}

# Crosstable window menus:
menuText k CrosstabFile "파일" 0
menuText k CrosstabFileText "텍스트 파일로 인쇄..." 9
menuText k CrosstabFileHtml "HTML 파일로인쇄..." 9
menuText k CrosstabFileClose "크로스테이블 창 닫기" 0
menuText k CrosstabEdit "편집하다" 0
menuText k CrosstabEditEvent "이벤트" 0
menuText k CrosstabEditSite "대지" 0
menuText k CrosstabEditDate "데이트" 0
menuText k CrosstabOpt "표시하다" 0
menuText k CrosstabOptAll "올 플레이 올" 0
menuText k CrosstabOptSwiss "스위스" 0
menuText k CrosstabOptKnockout "녹아웃" 0
menuText k CrosstabOptAuto "자동" 1
menuText k CrosstabOptAges "연도" 8
menuText k CrosstabOptNats "색채" 0
menuText k CrosstabOptRatings "평가" 0
menuText k CrosstabOptTitles "제목" 0
menuText k CrosstabOptBreaks "트리브레이크 점수" 4
menuText k CrosstabOptDeleted "삭제된 게임 포함" 8
menuText k CrosstabOptColors "색상(스위스테이블만 해당)" 0
menuText k CrosstabOptColumnNumbers "숫자가 매겨진 열(올 플레이 올테이블만 해당)" 2
menuText k CrosstabOptGroup "그룹 점수" 0
menuText k CrosstabSort "종류" 0
menuText k CrosstabSortName "이름" 0
menuText k CrosstabSortRating "평가" 0
menuText k CrosstabSortScore "점수" 0
menuText k CrosstabColor "색상" 0
menuText k CrosstabColorPlain "일반 내용" 0
menuText k CrosstabColorHyper "하이퍼텍스트" 0
menuText k CrosstabHelp "돕다" 0
menuText k CrosstabHelpCross "크로스테이블 도움말" 0
menuText k CrosstabHelpIndex "도움말 색인" 0
translate k SetFilter {필터 설정}
translate k AddToFilter {핀에 추가}
translate k Swiss {스위스}
translate k Category {유형}

# Opening report window menus:
menuText k OprepFile "파일" 0
menuText k OprepFileText "텍스트 파일로 인쇄..." 9
menuText k OprepFileHtml "HTML 파일로인쇄..." 9
menuText k OprepFileOptions "옵션..." 0
menuText k OprepFileClose "보상 창 닫기" 0
menuText k OprepFavorites "즐겨 찾기" 1
menuText k OprepFavoritesAdd "추가 답변..." 0
menuText k OprepFavoritesEdit "즐겨찾는 편집..." 0
menuText k OprepFavoritesGenerate "보상 생성..." 0
menuText k OprepHelp "돕다" 0
menuText k OprepHelpReport "견적상담" 0
menuText k OprepHelpIndex "도움말 색인" 0

# Header search:
translate k HeaderSearch {헤더검색}
translate k EndSideToMove {게임이 관련되는 쪽}
translate k GamesWithNoECO {ECO가 없는 게임?}
translate k GameLength {게임 길이}
translate k FindGamesWith {플래그가 있는 게임 찾기}
translate k StdStart {비표준 시작}
translate k Promotions {프로모션}
translate k Variations {변형}
translate k Annotations {해석하다}
translate k DeleteFlag {명령어 삭제}
translate k WhiteOpFlag {흰색으로 재개}
translate k BlackOpFlag {블랙 형식}
translate k MiddlegameFlag {간략한 게임}
translate k EndgameFlag {최종 결정}
translate k NoveltyFlag {징기함}
translate k PawnFlag {전화구조}
translate k TacticsFlag {전술}
translate k QsideFlag {퀸사이드 플레이}
translate k KsideFlag {킹사이드 플레이}
translate k BrilliancyFlag {광휘}
translate k BlunderFlag {빅데이터}
translate k UserFlag {사용자}
translate k PgnContains {PGN에 텍스트가 포함되어 있습니다.}
translate k PgnTag {꼬리표}
translate k TagContains {포함}
translate k TagValuesTip {이 태그의 모든 값(예: 모든 주석자)과 각 태그의 게임 수를 나열합니다.}
translate k TagValuesNone {"%s" 태그가 있는 게임이 없습니다.}
translate k TagValuesTotal {%1$s 이름, %2$s 게임}
translate k EcoCodesTotal {%1$s 코드, %2$s 게임}
translate k TagValuesWritten {텍스트 포함}
translate k TagValuesReplaceTip {목록에서 하나 이상의 이름을 선택하고 이 이름으로 바꿉니다.}
translate k TagValuesConfirm {%2$s 게임의 "%1$s" 태그를 "%3$s"로 변경하시겠습니까?}
translate k Variant {변종}
translate k Annotator {자}
translate k Cmnts {해당 사건 관련 내용}

# Game list window:
translate k GlistNumber {숫자}
translate k GlistWhite {하얀색}
translate k GlistBlack {검은색}
translate k GlistWElo {W-엘로}
translate k GlistBElo {B-엘로}
translate k GlistEvent {이벤트}
translate k GlistSite {대지}
translate k GlistRound {탑}
translate k GlistDate {데이트}
translate k GlistYear {년도}
translate k GlistEDate {행사 날짜}
translate k GlistResult {결과}
translate k GlistLength {길이}
translate k GlistCountry {국가}
translate k GlistECO {에코}
translate k GlistOpening {당신에게}
translate k GlistEndMaterial {재료 최종 결정}
translate k GlistDeleted {삭제됨}
translate k GlistFlags {명칭}
translate k GlistVars {변형}
translate k GlistComments {댓글}
translate k GlistAnnos {해석하다}
translate k GlistStart {시작}
translate k GlistGameNumber {게임번호}
translate k GlistAverageElo {평균 엘로}
translate k GlistRating {평가}
translate k GlistFindText {찾기}
translate k GlistMoveField {이동하다}
translate k GlistEditField {구성}
translate k GlistAddField {추가하다}
translate k GlistDeleteField {제거하다}
translate k GlistWidth {나는}
translate k GlistAlign {맞추다}
translate k GlistAlignL {대신: 왼쪽}
translate k GlistAlignR {반대: 오른쪽}
translate k GlistAlignC {반대: 가운데}
translate k GlistColor {색상}
translate k GlistSep {구분}
translate k GlistCurrentSep {-- 현재의 --}
translate k GlistNewSort {새로운}
translate k GlistAddToSort {추가하다}

# base sorting
translate k GsortSort {일종의...}
translate k GsortDate {데이트}
translate k GsortYear {년도}
translate k GsortEvent {이벤트}
translate k GsortSite {대지}
translate k GsortRound {탑}
translate k GsortWhiteName {이름 흰색}
translate k GsortBlackName {블랙네임}
translate k GsortECO {에코}
translate k GsortResult {결과}
translate k GsortMoveCount {이동이 불편해요}
translate k GsortAverageElo {평균 엘로}
translate k GsortCountry {국가}
translate k GsortDeleted {삭제됨}
translate k GsortEventDate {행사 날짜}
translate k GsortWhiteElo {하얀 엘로}
translate k GsortBlackElo {블랙 엘로}
translate k GsortComments {댓글}
translate k GsortVariations {변형}
translate k GsortNAGs {잔소리}
translate k GsortAscending {오름차순}
translate k GsortDescending {내림차순}
translate k GsortAdd {추가하다}
translate k GsortStore {가게}
translate k GsortLoad {잼}

# menu shown with right mouse button down on game list.
translate k GlistRemoveSelectedFromFilter {필터에서 선택한 게임 제거}
translate k GlistExportSelected {선택한 게임 내보내기...}
translate k GlistRemoveThisGameFromFilter  {이 게임을 제거하세요}
translate k GlistRemoveGameAndAboveFromFilter  {게임에서(및 그 밖의 모든 것)를 제거합니다.}
translate k GlistRemoveGameAndBelowFromFilter  {게임(그리고 그 아래의 모든 항목)을 제거합니다.}
translate k GlistDeleteGame {(Un) 이 게임을 삭제하세요}
translate k GlistDeleteAllGames {필터에 있는 모든 게임 삭제}
translate k GlistUndeleteAllGames {핀의 모든 게임 삭제 취소}
translate k GlistMergeGameInBase {경기용 밸브}

# Maintenance window:
translate k DatabaseName {데이터베이스 이름:}
translate k TypeIcon {유형 아이콘:}
translate k NumOfGames {계략:}
translate k NumDeletedGames {삭제된 게임:}
translate k NumFilterGames {필터에 포함된 게임:}
translate k YearRange {연도 범위:}
translate k RatingRange {평가범위:}
translate k Description {설명}
translate k Flag {다음}
translate k CustomFlags {맞춤 표기}
translate k DeleteCurrent {현재 게임 삭제}
translate k DeleteFilter {핀 게임 삭제}
translate k DeleteAll {모든 게임 삭제}
translate k UndeleteCurrent {현재 게임 삭제 취소}
translate k UndeleteFilter {핀 게임 삭제 취소}
translate k UndeleteAll {모든 게임 삭제 취소}
translate k DeleteTwins {트윈 게임 삭제}
translate k MarkCurrent {현재 게임표시}
translate k MarkFilter {마크 핀 게임}
translate k MarkAll {모든 게임 표시}
translate k UnmarkCurrent {현재 게임플레이}
translate k UnmarkFilter {게임플레이를 떠나}
translate k UnmarkAll {모든 게임을 떠나세요}
translate k Spellchecking {맞춤법검사}
translate k Players {플레이어}
translate k Events {이벤트}
translate k Sites {사이트}
translate k Rounds {라운드}
translate k DatabaseOps {데이터베이스 작업}
translate k ReclassifyGames {ECO를 특별하게}
translate k CompactDatabase {기능성 데이터베이스}
translate k SortDatabase {데이터베이스 대신}
translate k AddEloRatings {Elo 추가 등급}
translate k AutoloadGame {게임번호 자동로드}
translate k StripTags {PGN 태그 제거}
translate k StripTag {스트립 태그}
translate k Cleaner {정원}
translate k CleanerHelp {Scid Cleaner는 현재 데이터베이스에 대해 아래 목록에서 제외됩니다. 모든 유지 관리 작업을 수행합니다.
해당 항목을 선택하면 ECO 분류 및 쌍둥이 삭제 대화 상자의 현재 기능 설정이 적용됩니다.}
translate k CleanerConfirm {Cleaner 유지 관리는 한 번만 시작하면 중단할 수 없습니다!

예외와 현재 설정에 따라 데이터베이스에서는 시간이 오래 걸릴 수 있습니다.

대신 유지 관리 기능을 시작하시겠습니까?}
# Twinchecker
translate k TwinCheckUndelete {뒤집다; "u"는 둘 다 삭제 취소합니다)}
translate k TwinCheckprevPair {이전 예비}
translate k TwinChecknextPair {다음다음}
translate k TwinChecker {scidCommunity: 트윈 게임 체커}
translate k TwinCheckTournament {반대 게임:}
translate k TwinCheckNoTwin {트윈 없음}
translate k TwinCheckNoTwinfound {이 게임에서는 트윈 게임이 존재하지 않았습니다.\n이 창을 사용하여 트윈을 표시하지 않으면 먼저 "트윈 게임 삭제..." 기능을 전달했습니다.}
translate k TwinCheckTag {태그 공유...}
translate k TwinCheckFound1 {Scid가 $result 트윈 게임을 찾았습니다.}
translate k TwinCheckFound2 {삭제 등록을 설정합니다.}
translate k TwinCheckNoDelete {이 데이터베이스에는 중복 게임이 없습니다.}
translate k TwinCriteria1 {게임을 찾기 설정으로 인해 비슷한 동작을 하는 쌍둥이가 아닌 게임이 쌍둥이로 연결될 가능성이 높습니다.}
translate k TwinCriteria2 {"같은 동작"에 "아니오"를 선택했다면 색상, 이벤트, 사이트, 순환, 연도 및 월 설정에 "예"를 선택하는 것이었죠.\n계속해서 트윈을 삭제하여 Enter?}
translate k TwinCriteria3 {"동일 사이트", "동일 라운드" 및 "동일 연도" 설정 중 최소 2개에 대해 "예"를 경고하는 것이 좋습니다.\n그래도 계속해서 보안을 삭제하시겠습니까?}
translate k TwinCriteriaConfirm {scidCommunity: 트윈 설정 확인}
translate k TwinChangeTag "다음 게임 태그를 변경하시기 바랍니다:\n\n"
translate k AllocRatingDescription "이 복합은 현재 맞춤법 검사 파일을 사용하여 이 데이터베이스의 게임에 Elo 등급을 추가합니다. 플레이어에게 현재 등급이 있는 경우에는 게임 등급이 맞춤법 검사 파일에 포함되는 경우 해당 등급이 추가됩니다."
translate k RatingOverride "0이 아닌 고유 등급 쓰기"
translate k AddRatings "향후 평가를 추가하세요:"
translate k AddedRatings {Scid는 $g 게임에 $r Elo 등급을 추가했습니다.}

#Bookmark editor
translate k NewSubmenu "새 하위 메뉴"

# Comment editor:
translate k AnnotationSymbols  {기호:}
translate k NagSymbolsNotStored  {Not every annotation symbol could be stored on this move; the field shows the symbols the game holds.}
translate k Comment {평:}
translate k Format {체재}
translate k Bold {용감한}
translate k Italic {이탤릭체}
translate k Underline {밑줄}
translate k TextColor {텍스트 색상...}
translate k CommentDefaultColor {기본 댓글 색상...}
translate k CommentFont {세례반...}
translate k RemoveFormatting {서식 제거}
translate k Family {가족}
translate k Size {크기}
translate k FontSizeWarning {글꼴 크기는 양의 정수여야 합니다.}
translate k Green {녹색}
translate k Blue {파란색}
translate k Red {빨간색}
translate k Brown {갈색}
translate k CustomColor {맞춤 색상...}
translate k InsertMark {삽입 마크}
translate k InsertMarkHelp {표시 삽입/제거: 색상, 표시, 사각형을 선택합니다.
삽입/제거 화살표: 두 개의 사각형을 마우스 오른쪽 버튼으로 클릭했습니다.}

# Nag buttons in comment editor:
translate k GoodMove {소나무}
translate k PoorMove {운동하는}
translate k ExcellentMove {훌륭한 움직임}
translate k Blunder {빅데이터}
translate k InterestingMove {특히 운동}
translate k DubiousMove {모호한 움직임}
translate k WhiteDecisiveAdvantage {이 결정적인 이점을 가지고 있습니다.}
translate k BlackDecisiveAdvantage {흑이 결정적인 우월성을 갖는다}
translate k WhiteClearAdvantage {사실은 확실한 장점이 있습니다}
translate k BlackClearAdvantage {검정색이 확실히 유리해요}
translate k WhiteSlightAdvantage {흰색이 유리함}
translate k BlackSlightAdvantage {검정색이 약간 유리함}
translate k WhiteCrushing {유니폼에는 장점이 있습니다.}
translate k BlackCrushing {검은색이 악마는 점하고 존재하지 않습니다}
translate k Equality {부품}
translate k Unclear {불명확}
translate k Diagram {그렇지}
translate k OnlyMove {이동만 하세요}
translate k ActiveEquality {기회 균등, 활동적 위치}
translate k WhiteInitiative {화이트가 주도권을 갖고 있다}
translate k BlackInitiative {흑이 주도권을 갖고 있다}
translate k WhiteAttack {백이 공격한다}
translate k BlackAttack {흑이 공격한다}
translate k BetterIs {더 나은 것은}
translate k WorseMove {더 나쁜 움직임}
translate k EquivalentMove {등가 이동}

# Board search:
translate k BoardSearch {보드 검색}
translate k FilterOperation {현재 핀에 대한 작업:}
translate k SearchAllOpenDatabases {열려 있는 모든 데이터베이스}
translate k SearchAllSkipped {오류가 발생하여 검색이 중지되었습니다. %d 열려 있는 데이터베이스가 검색되지 않았습니다.}

# Choosing the databases a search runs on:
translate k SelectDatabases {데이터베이스}
translate k DBSelectTitle {검색할 데이터베이스}
translate k SelectDBPreset {사전 설정:}
translate k DBColumnName {이름}
translate k DBColumnStatus {상태}
translate k DBColumnGames {계략}
translate k DBColumnMemory {메모리}
translate k DBColumnFile {파일}
translate k DBColumnFolder {접는 사람}
translate k DBStatusOpen {#%s 열기}
translate k DBStatusClosed {열리지 않음}
translate k DBSelectNone {선택한 데이터베이스가 없습니다.}
translate k DBSelectOne {%s (데이터베이스 %s)}
translate k DBSelectOneClosed {%s (열리지 않음)}
translate k DBSelectMany {%s 데이터베이스 — %s 열리지 않음}
translate k DBSelectPicked {%s 선택됨 — %s 열리지 않음}
translate k DBSelectSearchMany {%s 데이터베이스의 필터를 검색하는 중입니다.}
translate k DBSelectFailedOpen {%s 데이터베이스를 열 수 없어 검색할 수 없습니다. %s}
translate k DBSelectSets {조회수}
translate k DBSelectSetsHint {보기는 여러 데이터베이스에 대한 하나의 검색 결과를 표시합니다. 내부를 다시 검색하여 이용하세요.}
translate k DBSelectSet {보다}
translate k DBSelectSetUse {이 보기 검색}
translate k DBSelectSetClose {보기 닫기}
translate k MergedListTitle {긴장된 게임 목록}
translate k MergedViewTitle {%s 보기}
translate k MergedPrev {이전 페이지}
translate k MergedNext {다음 페이지}
translate k MergedStatus {%s 데이터베이스, %s 게임; %s표시 중}
translate k Number {숫자}
translate k MergedCopyPgn {게임을 PGN으로 복사}
translate k MergedOneList {기본적으로 하나의 목록}
translate k MergedDatabases {데이터베이스(%s)}
translate k MergedPagerAuto {자동(%s 위치)}
translate k MergedPagerAll {모든 게임}
translate k MergedPagerCustom {맞춤… %s}
translate k MergedPagerCustomAsk {규정…}
translate k MergedPagerRows {페이지당 게임 수:}
translate k MergedPagerPage {페이지 %s ~의 %s}
translate k MergedMembersTitle {데이터베이스}
translate k MergedMembersAdd {데이터베이스 추가…}
translate k MergedMembersRemove {제거하다}
translate k MergedNoSet {이 보기는 검색 결과가 아니므로 편집할 데이터베이스가 없습니다.}
translate k MergedChainGone {이 보기를 만든 검색은 더 이상 사용할 수 없어 데이터베이스에서 동일한 결과를 추가할 수 없습니다.}
translate k MergedReplay {%s에 적용}
translate k MergedStaleDatabase {이 목록의 데이터베이스가 뒤에서 찍혔습니다. 목록을 새로 시작하려면 다시 검색하세요.}
translate k MergedFlagFailed {%s 중 %s 게임을 실행할 수 없습니다: %s}
translate k SearchSetName {%s · %s 보기}
translate k DBPresetReplace {이 이름을 가진 사전 설정이 존재합니다. 저장하면 해당 사전 설정이 대체됩니다.}
translate k DBPresetHint {선택한 데이터베이스에서 미리 채워집니다. 동일한 데이터베이스에 두 번째 사전 설정을 저장하려면 이름을 편집하세요.}
translate k DBPresetDelete {사전 설정 삭제 "%s"?}
translate k SearchResultGone {이 결과가 나온 대국은 더 이상 해당 데이터베이스에 없습니다.}
translate k FilterAnd {AND(필터 제한)}
translate k FilterOr {또는(필터에 추가)}
translate k FilterIgnore {무시(필터링)}
translate k FilterInvert {거꾸로 하다}
translate k SearchType {검색방법:}
translate k SearchBoardExact {그렇지 않으면(모든 조각이 같은 자리에 있음)}
translate k SearchBoardPawns {휴대폰(동일한 재질, 일치하는 모든 휴대폰)}
translate k SearchBoardFiles {파일(동일한 자료, 동일한 파일의 모든 전화)}
translate k SearchBoardAny {모두(동일한 재질, 휴대폰 및 부품 어디에서나 가능)}
translate k SearchInRefDatabase {참고자료 데이터베이스에서 검색}
translate k LookInVars {다양한 변형 보기}

# Moves search:
translate k MovesSearchHint {SAN은 순서대로 이동합니다. e4 e5 Nf3. "?" 모든 단일 동작과 일치합니다.}
translate k LastMoveIsMate {마지막 수는 메이트}

# Material search:
translate k MaterialSearch {자료검색}
translate k Material {재료}
translate k Patterns {패턴}
translate k Zero {영}
translate k Any {어느}
translate k CurrentBoard {현재 보드}
translate k CommonEndings {두 번째 끝}
translate k CommonPatterns {일반적인 패턴}
translate k MaterialDiff {위치 비교}
translate k squares {광장}
translate k SameColor {같은 색}
translate k OppColor {반대색}
translate k Either {어느 하나}
translate k MoveNumberRange {숫자 범위 이동}
translate k MatchForAtLeast {소소한 일치}
translate k HalfMoves {반만 외계인}

# Common endings in material search:
translate k EndingPawns {전화 끝}
translate k EndingRookVsPawns {루크대폰(들)}
translate k EndingRookPawnVsRook {루크와 전화 1개 대 루크}
translate k EndingRookPawnsVsRook {루크와 전화(들) 대 루크}
translate k EndingRooks {루크 대 루크 결말}
translate k EndingRooksPassedA {루크 대 루크는 휴대전화를 건네주고 끝이 났습니다.}
translate k EndingRooksDouble {더블 루크 결말}
translate k EndingBishops {비숍 대 비숍 결론}
translate k EndingBishopVsKnight {비숍 대댓글}
translate k EndingKnights {기사 대 기사 결론}
translate k EndingQueens {퀸 대 퀸 끝}
translate k EndingQueenPawnVsQueen {퀸과폰 1개 대 퀸}
translate k BishopPairVsKnightPair {비숍(Two Bishops) 대 투 나이츠(Two Knights) 미들게임}

# Common patterns in material search:
translate k PatternWhiteIQP {화이트 IQP}
translate k PatternWhiteIQPBreakE6 {화이트 IQP: d4-d5 브레이크 대 e6}
translate k PatternWhiteIQPBreakC6 {백색 IQP: d4-d5 중단 대 c6}
translate k PatternBlackIQP {블랙 IQP}
translate k PatternWhiteBlackIQP {화이트 IQP 대 블랙 IQP}
translate k PatternCoupleC3D4 {c3+d4 고립된 백인전화}
translate k PatternHangingC5D5 {c5 및 d5에 검은색 전화}
translate k PatternMaroczy {Maroczy Center(c4 및 e4에 폰 포함)}
translate k PatternRookSacC3 {c3의 루크 파워}
translate k PatternKc1Kg8 {O-O-O 대 O-O(Kc1 대 Kg8)}
translate k PatternKg1Kc8 {OO 대 O-O-O(Kg1 대 Kc8)}
translate k PatternLightFian {밝은 광장 피안체토(Bishop-g2 대 Bishop-b7)}
translate k PatternDarkFian {다크스퀘어 피안체토(Bishop-b2 vs. Bishop-g7)}
translate k PatternFourFian {네 명의 피안체토(b2,g2,b7,g7의 주교)}

# Game saving:
translate k SaveExtraTagsHint {추가 태그: (예제 형식: 주석자 "Anand, V")}
translate k Today {오늘}
translate k ClassifyGame {게임을 구분하다}

# Setup position:
translate k EmptyBoard {빈 보드}
translate k InitialBoard {초기 보드}
translate k Chess960Position: {Chess960 위치(0-959):}
translate k SideToMove {이동면책}
translate k MoveNumber {번호 이동}
translate k Castling {캐슬링}
translate k EnPassantFile {엔파상 파일}
translate k ClearFen {펜 지우기}
translate k PasteFen {펜 코팅 배치기}

translate k SaveAndContinue {저장하고 계속하세요}
translate k DiscardChangesAndContinue {변경사항을 취소하고 계속하세요.}
translate k GoBack {돌아가기}

# Replace move dialog:
translate k ReplaceMove {이동 교체}
translate k AddNewVar {새로운 변형}
translate k NewMainLine {새로운 본선}
translate k ReplaceMoveMessage {여기 이미 이동 중입니다.

이를 교체하거나 그 이후의 모든 동작을 삭제하거나 새로운 변형으로 동작을 추가할 수 있습니다.

(옵션: 이동 메뉴에서 "이동 교체 전 확인" 옵션을 잠시 쉬고 나중에 이 메시지를 표시할 수 있습니다.)}

# Make database read-only dialog:
translate k ReadOnlyDialog {이 데이터베이스를 변경하면 변경되지 않습니다.
게임을 저장하거나 교체할 수 있으며 삭제된 플래그를 붙일 수 없습니다.
모든 것을 분류하거나 ECO를 분류하는 명령은 귀하입니다.

데이터베이스를 닫고 다시 열어서 쉽게 데이터베이스를 다시 만들 수 있을 것 같습니다.

정말로 이 데이터베이스를 읽으면서 작성할까요?}

# Clear game dialog:
translate k ClearGameDialog {이 게임이 변경되었습니다.

계속 진행하고 변경사항을 취소하시겠습니까?}

# Exit dialog:
translate k ExitDialog {정말 Scid를 종료할 수 있나요?}
translate k ExitUnsaved {다음 데이터베이스에는 저장되지 않은 작업 변경 사항이 있습니다. 지금 종료하면 이러한 변경 사항이 삭제되었습니다.}

# Import window:
translate k PasteCurrentGame {현재 게임 플레이스토어}
translate k ImportHelp1 {위 프레임에 PGN 형식의 게임을 입력하거나 공격을 입력하세요.}
translate k ImportHelp2 {게임을 가져오는 중 오류가 발생하면 여기에 표시됩니다.}
translate k OverwriteExistingMoves {생산 업무를 담당할 의향이 있나요?}

# ECO Browser:
translate k ECOAllSections {모든 ECO 섹션}
translate k ECOSection {ECO 섹션}
translate k ECOSummary {요약}
translate k ECOFrequency {다음으로 하위 그룹}

# Opening Report:
translate k OprepReportFor {보고대상}
translate k OprepTitle {가격}
translate k OprepReport {반대}
translate k OprepGenerated {창작자}
translate k OprepStatsHist {통계 및 역사}
translate k OprepStats {측정}
translate k OprepStatAll {모든 것을 다루는 게임}
translate k OprepStatBoth {두 다 평가됨}
translate k OprepStatSince {에서}
translate k OprepOldest {가장 오래된 게임}
translate k OprepNewest {최신 게임}
translate k OprepPopular {현재 인기}
translate k OprepFreqAll {모든 연도의 경우:}
translate k OprepFreq1   {오늘부터 1년동안:}
translate k OprepFreq5   {현재까지 5년동안:}
translate k OprepFreq10  {현재까지 10년 동안:}
translate k OprepEvery {%u 게임마다 한 쪽}
translate k OprepUp {모든 연도보다 %u%s 증가}
translate k OprepDown {모든 연도에서 %u%s 설명}
translate k OprepSame {몇 년 동안 없어졌어}
translate k OprepMostFrequent {가장 빈번한 플레이어}
translate k OprepMostFrequentOpponents {가장 자주 반대하는 상대}
translate k OprepRatingsPerf {평가 및 성과}
translate k OprepAvgPerf {양해해 주시기 바랍니다.}
translate k OprepWRating {하얀색}
translate k OprepBRating {블랙 등급}
translate k OprepWPerf {화이트 퍼포먼스}
translate k OprepBPerf {블랙 퍼포먼스}
translate k OprepHighRating {평균이 가장 높은 게임}
translate k OprepTrends {결과 동향}
translate k OprepResults {결과 길이 및}
translate k OprepLength {게임 길이}
translate k OprepFrequency {그들}
translate k OprepWWins {백의 승리:}
translate k OprepBWins {흑의 승리:}
translate k OprepDraws {무승부:}
translate k OprepWholeDB {전체 데이터베이스}
translate k OprepShortest {최단 승리}
translate k OprepMovesThemes {동작 및 테마}
translate k OprepMoveOrders {보고 위치에 도달한 이동버튼}
translate k OprepMoveOrdersOne \
  {이 위치에 도달한 이동 숫자는 단 하나뿐이었습니다.}
translate k OprepMoveOrdersAll \
  {이 위치에 도달한 %u개의 이동 주문이 확인되었습니다:}
translate k OprepMoveOrdersMany \
  {이 위치에 도달하는 이동 주문이 %u개 확인되었습니다. 상위 %u는 다음과 같습니다.}
translate k OprepMovesFrom {보고 위치에서 이동합니다.}
translate k OprepMostFrequentEcoCodes {가장 자주 사용되는 ECO 코드}
translate k OprepThemes {위치 테마}
translate k OprepThemeDescription {각 게임의 첫 번째 %u 동작의 테마}
translate k OprepThemeSameCastling {같은 쪽 캐슬링}
translate k OprepThemeOppCastling {형식}
translate k OprepThemeNoCastling {두 왕 모두 캐슬링되지 않음}
translate k OprepThemeKPawnStorm {킹사이드폰 스톰}
translate k OprepThemeQueenswap {퀸즈 교환}
translate k OprepThemeWIQP {흰색으로 확인되지 않은 여왕의 전화번호}
translate k OprepThemeBIQP {블랙색이 꺼진 여왕 전화}
translate k OprepThemeWP567 {5/6/7위 화이트폰}
translate k OprepThemeBP234 {2/3/4위 블랙폰}
translate k OprepThemeOpenCDE {c/d/e 파일 배송}
translate k OprepTheme1BishopPair {오직 비숍만 비교 가능합니다.}
translate k OprepEndgames {엔드게임}
translate k OprepReportGames {게임 처리}
translate k OprepAllGames    {모든 게임}
translate k OprepEndClass {각 게임 종료 시 자료}
translate k OprepTheoryTable {운동표}
translate k OprepTableComment {%u개의 최고 게임을 제작했습니다.}
translate k OprepExtraMoves {추가 메모가 테이블에서 이동합니다.}
translate k OprepMaxGames {이론 테이블의 최대 게임}
translate k OprepMergeMoves {긴장된 게임의 이동 제한}
translate k OprepMergeUnique {독립형 밸브}
translate k OprepViewHTML {HTML 보기}

# Player Report:
translate k PReportTitle {플레이어 관리}
translate k PReportColorWhite {흰색 조각으로}
translate k PReportColorBlack {검은색 조각으로}
translate k PReportMoves {%s 이후}
translate k PReportOpenings {재개}
translate k PReportClipbase {Clips베이스를 비우고 일치하는 게임을 여기에서 복사하세요.}

# Piece Tracker window:
translate k TrackerSelectSingle {마우스 왼쪽 버튼을 이 부분으로 설정합니다.}
translate k TrackerSelectPair {마우스가 왼쪽 버튼으로 표시됩니다. 오른쪽 버튼은 형제와 동일합니다.}
translate k TrackerSelectPawn {왼쪽 버튼은 이 전화기로 로그인됩니다. 오른쪽 버튼은 8개의 전화기를 모두 선택합니다.}
translate k TrackerStat {통계량}
translate k TrackerGames {반대로 이동하는 % 게임}
translate k TrackerTime {각 코너의 % 시간}
translate k TrackerMoves {이동}
translate k TrackerMovesStart {추적을 시작하려면 이동번호를 입력하세요.}
translate k TrackerMovesStop {추적을 종료해야 이동번호를 입력하세요.}

# Game selection dialogs:
translate k SelectAllGames {데이터베이스의 모든 게임}
translate k SelectFilterGames {채굴에 게임만 있음}
translate k SelectTournamentGames {현재 대결의 게임만}
translate k SelectOlderGames {오래된 게임만 가능}

# Delete Twins window:
translate k TwinsNote {좋아하는 사람이 되려면 두 개의 게임에 흥미를 갖는 두 명의 플레이어가 있어야 하며 기준에서 접근할 수 있습니다. 한쌍의 쌍이 발견되면 더 짧은 게임이 삭제됩니다. 힌트: 끌어오기를 도와주면서 삭제하기 전에 데이터베이스의 맞춤법을 검사하는 것이 좋습니다.}
translate k TwinsCriteria {기준: 트윈 게임에는 다음이 있어야 합니다.}
translate k TwinsWhich {어떤 활동인지 참여자}
translate k TwinsColors {같은 플레이어 색상}
translate k TwinsEvent {같은 이벤트}
translate k TwinsSite {같은 사이트}
translate k TwinsRound {같은 라운드}
translate k TwinsYear {같은 해}
translate k TwinsMonth {같은 달}
translate k TwinsDay {같은 날}
translate k TwinsResult {같은 결과}
translate k TwinsECO {같은 ECO 코드}
translate k TwinsMoves {같은 동작}
translate k TwinsPlayers {플레이어 이름 비교}
translate k TwinsPlayersExact {정확히 일치}
translate k TwinsPlayersPrefix {처음 4글자만}
translate k TwinsWhen {트윈삭제게임시}
translate k TwinsSkipShort {5 동작하는 모든 게임을 무시합니다.}
translate k TwinsUndelete {먼저 모든 게임 삭제 취소}
translate k TwinsSetFilter {삭제된 모든 트윈 게임에 대한 설정}
translate k TwinsComments {협력 댓글로 게임을 유지하세요}
translate k TwinsVars {변화 변형된 운영 유지}
translate k TwinsDeleteWhich {게임 삭제}
translate k TwinsDeleteShorter {게임 지하철}
translate k TwinsDeleteOlder {더 작은 게임 수}
translate k TwinsDeleteNewer {더 큰 게임 번호}
translate k TwinsDelete {게임 삭제}

# Name editor window:
translate k NameEditType {편집할 이름의 종류}
translate k NameEditSelect {편집할 게임}
translate k NameEditReplace {분리다}
translate k NameEditWith {~와 함께}
translate k NameEditMatches {찾기 항목: Ctrl+1~Ctrl+9를 입력 선택}
translate k NameEditWildcard {이름 와일드카드: * = 모든 문자(1* = 1로 시작, *Whelan = Whelan으로 끝남)}

# Check games window:
translate k CheckGames {게임 확인}
translate k CheckGamesWhich {게임 확인}
translate k CheckAll {모든 게임}
translate k CheckSelectFilterGames {금융에는 게임만 있음}

# Classify window:
translate k Classify {하다}
translate k ClassifyWhich {ECO가 어떤 게임을 할 것인지}
translate k ClassifyAll {모든 게임(이전 ECO 코드 쓰기)}
translate k ClassifyYear {축하합니다 모든 게임}
translate k ClassifyMonth {달에 일어난 모든 게임}
translate k ClassifyNew {아직 ECO 코드가 없는 게임만 가능}
translate k ClassifyCodes {ECO 코드}
translate k ClassifyBasic {기본 코드만("B12", ...)}
translate k ClassifyExtended {Scid 확장자("B12j", ...)}
translate k ClassifyResult {ECO는 꼭: $result 게임이 업데이트되었습니다.}

# Compaction:
translate k NameFile {이름 파일}
translate k GameFile {게임 파일}
translate k Names {이름}
translate k Unused {미사용}
translate k SizeKb {크기(kb)}
translate k CurrentState {현재 상태}
translate k AfterCompaction {압축 후}
translate k CompactNames {압축 이름 파일}
translate k CompactGames {한정된 게임파일}
translate k NoUnusedNames "사용되지 않은 이름의 이름 파일은 이미 완전히 압축되었습니다."
translate k NoUnusedGames "파일은 이미 완전히 압축되었습니다."
translate k GameFileCompacted {데이터베이스용 파일이 압축되었습니다.}

# Sorting:
translate k SortCriteria {기준}
translate k AddCriteria {기준 추가}
translate k CommonSorts {일반적인 반대}
translate k Sort {종류}

# Exporting:
translate k AddToExistingFile {기존 파일에 추가}
translate k ExportComments {댓글로}
translate k ExportVariations {변형 가능}
translate k IndentComments {프레스 인쇄}
translate k IndentVariations {성형 변형}
translate k ExportColumnStyle {열 스타일(한 라인에 한 쪽으로 이동)}
translate k ExportSymbolStyle {스타일 설명:}
translate k ExportStripMarks {댓글에서 코너/화살표\n코드 제거}
translate k OptionsExportEol {줄 끝:}
translate k OptionsExportEolNative {토종의}
translate k OptionsPGNExport {PGN 내보내기}
translate k OptionsTagOrderIntro {게임 작성 시 나머지 PGN 태그 순서입니다. Seven Tag Roster는 항상 PGN 표준에 따라 먼저 작성됩니다.}
translate k OptionsTagOrderStr {7개의 태그 명단(고정): 이벤트, 사이트, 날짜, 라운드, 흰색, 검정색, 결과}
translate k OptionsTagOrderWhite {화이트 등급}
translate k OptionsTagOrderBlack {블랙 등급}
translate k OptionsTagOrderOthers {기타 태그}
translate k OptionsTagOrderSort {다른 태그를 알파벳순으로 정렬(그렇지 않으면 원래 순서)}
translate k Up {위로}
translate k Down {아래에}

# Goto game/move dialogs:
translate k LoadGameNumber {게임번호를 입력하세요:}
translate k GotoMoveNumber {이동번호로 이동:}

# Copy games dialog:
translate k CopyAllGames {모든 게임을 다음으로 복사합니다.}
translate k CopyGames {게임 복사}
translate k CopyConfirm {정말로 입력하세요?
 [::utils::thousands $nGamesToCopy] 부근의 게임입니다
 데이터베이스 "$fromName"에서
 데이터베이스 "$targetName"에?}
translate k CopyErr {게임을 복사할 수 없습니다}
translate k CopyErrSource {소스 데이터베이스}
translate k CopyErrTarget {대상 데이터베이스}
translate k CopyErrNoGames {채굴에는 게임이 없습니다}
translate k CopyErrReadOnly {알고있습니다}
translate k CopyErrNotOpen {이기적이지 않아요}

# Colors:
translate k LightSquares {의자}
translate k DarkSquares {어두운 의자}
translate k PickColorFromScreen {화면에서 색상 선택}
translate k SaveCurrentColors {현재 색상 저장}
translate k SaveCurrentColorsHint {현재 보드 색상을 사전 설정 목록에 추가}
translate k RemoveSavedColor {저장된 색상 사전 설정 삭제}
translate k ColorPresetExists {해당 색상은 이미 사전 설정 %d에 저장되어 있습니다.}
translate k SelectedSquares {선택 코너}
translate k SuggestedSquares {제안된 이동 코너}
translate k WhitePieces {조각}
translate k BlackPieces {검은 조각}
translate k WhiteBorder {흰색}
translate k BlackBorder {검은색}

# Novelty window:
translate k FindNovelty {참신함 찾기}
translate k Novelty {징기함}
translate k NoveltyInterrupt {참신한 검색이 중단되었습니다.}
translate k NoveltyNone {이 게임에 대한 참신함을 찾을 수 없습니다.}
translate k NoveltyHelp {Scid는 제외나 ECO 회수 원본에서 찾을 수 없는 위치에 도달하는 현재 게임의 첫 번째 이동을 데이터베이스를 찾고 있습니다.}

# Sounds configuration:
translate k SoundsFolder {문자열 파일 폴더}
translate k SoundsFolderHelp {폴더에는 King.wav, a.wav, 1.wav 등의 파일이 포함되어야 합니다.}
translate k SoundsTheme {사운드 테마}
translate k SoundsThemeDefault {기본값(Scid)}
translate k SoundsThemeHelp {이동/이벤트 사운드는 선택한 테마에서 나옵니다. 사용자 정의 테마를 추가하려면 자신의 사운드 폴더를 테마 디렉토리에 복사하세요.}
translate k SoundsAnnounceOptions {공지사항 옵션 이동}
translate k SoundsAnnounceNew {새로운 움직임이 만들어 발표하세요.}
translate k SoundsMoveSoundOnly {소리만 이동(공지사항 문의)}
translate k SoundsAnnounceForward {앞으로 나아갈 수 있음을 알립니다.}
translate k SoundsAnnounceBack {후퇴하거나 한 곳으로 이동할 때 알림}
translate k SoundsAnnotationCues {앞으로 나아갈 때 주석(!!, !, !?, ?!, ?, ??) 및 설명에 대한 소리 신호}
translate k SoundsSoundDisabled {Scid가 시작되었습니다. Snack 오디오 패키지를 찾을 수 있는 부품이 없습니다.\n사운드가 문의해 보세요.}

# Upgrading databases:
translate k Upgrading {업그레이드 중}
translate k ConfirmOpenNew {Scid 4에서 열 수 없는 이전 형식(Scid 3) 데이터베이스이지만 새 형식(Scid 4) 버전이 이미 생성되었습니다.

새로운 형식의 데이터베이스 버전을 제출하려고 합니까?}
translate k ConfirmUpgrade {이전 형식(Scid 3) 데이터베이스입니다. Scid 4에서 사용하려면 먼저 새로운 형식의 데이터베이스 버전을 생성해야 합니다.

업그레이드하면 새 버전의 데이터베이스가 생성되고 나면 원본 파일이 제거됩니다.

이 작업은 작업 시간이 할당될 수 있지만 한 번만 수행하면 됩니다. 너무 오래 걸리면 취소할 수 있습니다.

지금 이 데이터베이스를 추가하시겠습니까?}

# Recent files options:
translate k RecentFilesMenu {파일 메뉴의 최근 파일 수}
translate k RecentFilesExtra {추가 하위 메뉴의 최신 파일 수}

# My Player Names options:
translate k MyPlayerNamesDescription {아래에 선호하는 플레이어 이름 목록을 한 줄에 입력하세요. 애니메이션 캐릭터(예: 단일 경우의 문자 "?", 소속의 문자의 "*")가 해당됩니다.
목록에 플레이어가 있는 게임이 로드될 때마다 해당 플레이어의 관점에서 게임을 표시하기 위해 필요한 경우 기본 창 체스판이 회전합니다.}

# Computer Tournament:
translate k configComp {토너먼트 구성}
translate k Tournament {토너먼트}
translate k Available {사용 가능}
translate k Selected {선택된}
translate k RoundRobin {라운드 로빈}
translate k Gauntlet {긴 장갑}
translate k CompGameNext {다음 게임:}
translate k TimeperGame {게임당 시간}
translate k TimeperMove {이동당 시간}
translate k compStoreTime {매장 시간:}
translate k Clock {시계}
translate k compConcurrent {동시 게임:}
translate k compShowBoards {보드 표시}
translate k compCarousel {캐러셀 시스템}
translate k compSaveEval {평가 저장}
translate k compCanceledGames {취소되거나 시간 초과된 게임:}
translate k Replay {다시 하다}
translate k compStart {시작}
translate k compSave {매 경기 후 저장}
translate k compStop {행위 종료 후 중지합니다. 게임}
translate k compRunning {토너먼트 진행 중}
translate k Restart {다시 시작}
translate k compFinished {토너먼트 종료}
translate k compStopped {토너먼트가 중단되었습니다}
translate k compForceDraw {포스 드로우}
translate k compForceResign {강제 사임}
translate k compAfterMove {이동 후:}
translate k compNumMoves {이동 횟수:}
translate k compScoreLess {점수 <:}
translate k compScoreGreater {점수 >:}
translate k compRepeatReverse {역방향 반복}

#Coach
translate k showblunderexists {함께가 존재함을 보여라}
translate k showblundervalue {전투의 꼴을 보여줘}
translate k showscore {점수 표시}
translate k coachgame {코치게임}
translate k white {하얀색}
translate k black {검은색}
translate k both {둘 다}
translate k configurePlayEngine {플레이 대 엔진}
translate k UseChessClock {체스 시계 사용}
translate k Play {놀다}
translate k Noblunder {ㅇ 없음}
translate k blunder {빅데이터}
translate k Noinfo {-- 정보 없음 --}
translate k moveblunderthreshold {손실이 다음보다 크면 이동은 선택입니다.}
translate k limitanalysis {엔진 분석 시간 제한}
translate k seconds {초}
translate k Abort {중단}
translate k Resume {재개하다}
translate k OutOfOpening {종료 종료}
translate k NotFollowedLine {당신은 선을 반대했습니다.}
translate k DoYouWantContinue {계속해서 입력하시겠습니까?}
translate k CoachIsWatching {코코가 지켜주고 있다}
translate k Ponder {군데없는 사고}
translate k LimitELO {ELO 강제 제한}
translate k DubiousMovePlayedTakeBack {의심스러운 움직임이 실행되었습니다. 다시 가져오시겠습니까?}
translate k WeakMovePlayedTakeBack {당신을 사용할 수 있었습니다. 뒤돌리시?}
translate k BadMovePlayedTakeBack {승인되지 않은 사용이 가능했습니다. 취소하시겠습니까?}
translate k Iresign {나는 사임한다}
translate k ResultSaved {결과가 저장되었습니다}
translate k yourmoveisnotgood {네 말이 맞지 않아}
translate k EndOfVar {변형 끝}
translate k Openingtrainer {부활 트레이너}
translate k DisplayCM {대신할 수 있는 표시}
translate k DisplayCMValue {대신 이동 값 표시}
translate k DisplayOpeningStats {측정 표시}
translate k ShowReport {반대표시}
translate k NumberOfGoodMovesPlayed {좋은 움직임을 보여주어}
translate k NumberOfDubiousMovesPlayed {모호한 움직임이 재생되었습니다.}
translate k NumberOfMovesPlayedNotInRepertoire {레퍼토리에 없는 동작}
translate k NumberOfTimesPositionEncountered {시간 위치가 발생했습니다.}
translate k PlayerBestMove  {최고의 행동만 허용}
translate k OpponentBestMove {상대가 가장 좋을 것 같다}
translate k OnlyFlaggedLines {심판이 지정되었습니다}
translate k resetStats {통계 구성}
translate k Repertoiretrainingconfiguration {레퍼토리 훈련 구성}
translate k Loadingrepertoire {레퍼토리 로드 중}
translate k Movesloaded {로드된 동작}
translate k Repertoirenotfound {레퍼토리를 찾을 수 없습니다.}
translate k Openfirstrepertoirewithtype {먼저 오른쪽에 아이콘/유형이 있도록 레퍼토리 데이터베이스를 테스트합니다.}
translate k Movenotinrepertoire {레퍼토리에 포함되지 않은 동작}
translate k PositionsInRepertoire {레퍼토리 위치}
translate k PositionsNotPlayed {플레이하지 않은 곳}
translate k PositionsPlayed {플레이한}
translate k Success {성공}
translate k DubiousMoves {모호한 움직임}
translate k OutOfRepertoire {레퍼토리 외}
translate k ConfigureTactics {구성 전술}
translate k ResetScores {점수}
translate k LoadingBase {로드로드}
translate k Tactics {전술}
translate k ShowSolution {솔루션 표시}
translate k NextExercise {다음 운동}
translate k PrevExercise {이전 운동}
translate k StopTraining {훈련 중단}
translate k Next {다음}
translate k ResettingScore {점수}
translate k LoadingGame {게임 로드 중}
translate k MateFound {친구를 찾았습니다}
translate k BestSolutionNotFound {최고의 솔루션을 찾을 수 없습니다!}
translate k MateNotFound {메이트를 찾을 수 없습니다.}
translate k ShorterMateExists {더 짧은 메이트가 존재합니다.}
translate k ScorePlayed {플레이한 점수}
translate k Expected {예상되는}
translate k ChooseTrainingBase {리프 훈련 선택}
translate k Thinking {생각해요}
translate k AnalyzeDone {분석하기}
translate k WinWonGame {승리한게임}
translate k TacticsEngineStartFail {전술 엔진을 시작할 수 없습니다: %s}
translate k TacticsEngineGone {전술 엔진이 중지되었습니다: %s}
translate k TacticsNoAssessment {엔진이 이 국면에 대한 평가를 반환하지 않았습니다}
translate k Lines {부분}
translate k ConfigureUCIengine {UCI 엔진 구성}
translate k SpecificOpening {특정개시}
translate k StartNewGame {새로운 게임 시작}
translate k Opening {당신에게}
translate k StartFromCurrentPosition {현재 위치에서 시작}
translate k ShowDigitalClock {Show digital clock}
translate k ClockFromGame {Start from the time recorded in the game}
translate k ClocksContinued {Clocks continued from the game}
translate k ClocksRestarted {Clocks restarted}
translate k FixedDepth {고정된 크기}
translate k Nodes {구분}
translate k Depth {규모}
translate k Time {시간}
translate k SecondsPerMove {이동당 초}
translate k Engine {엔진}
translate k TimeMode {시간 모드}
translate k TimeBonus {시간 + 비싸}
translate k TimeMin {분}
translate k TimeSec {비서}
translate k AllExercisesDone {모든 운동을 다해}
translate k FindOpeningErrors {찾을 수 없는 사람}
translate k MarkTacticalExercises {훈련 전술}
translate k UseBook {도서 이용}
translate k MultiPV {다양한 변형}
translate k Hash {임시 메모리}
translate k OwnBook {엔진북 사용}
translate k BookFile {복구북}
translate k AddScoreToShortAnnotations {추가 점수를 찾았습니다}
translate k AddScoreToAllMoves {모든 동작에 점수 추가}
translate k Export {다}
translate k BookPartiallyLoaded {책이 부분적으로 읽혔어요}
# Opening names used in tacgame.tcl
translate k Reti {레티}
translate k English {한국어}
translate k d4Nf6Miscellaneous {1.d4 Nf6 기타}
translate k Trompowsky {트롬포스키}
translate k Budapest {찾아}
translate k OldIndian {인도}
translate k BenkoGambit {벤코 갬빗}
translate k ModernBenoni {요즘 베노니}
translate k DutchDefence {버려진 국방 국방}
translate k Scandinavian {스칸디나비아 사람}
translate k AlekhineDefence {알레킨 디펜스}
translate k Pirc {피르크}
translate k CaroKann {카로칸}
translate k CaroKannAdvance {카로칸 어드벤스}
translate k Sicilian {시칠리아 사람}
translate k SicilianAlapin {시칠리아 알라핀}
translate k SicilianClosed {시칠리아 공식}
translate k SicilianRauzer {시칠리아 아우저}
translate k SicilianDragon {시칠리아 드래곤}
translate k SicilianScheveningen {시칠리아 스헤베닝겐}
translate k SicilianNajdorf {시칠리아 나이도르프}
translate k OpenGame {오픈 게임}
translate k Vienna {처리}
translate k KingsGambit {왕의 계략}
translate k RussianGame {러시아 게임}
translate k ItalianTwoKnights {이탈리아/두 명의 기사}
translate k Spanish {스페인 사람}
translate k SpanishExchange {교환하다}
translate k SpanishOpen {스페인 오픈}
translate k SpanishClosed {지금 휴무}
translate k FrenchDefence {프랑스 국방}
translate k FrenchAdvance {프렌치 어드밴스}
translate k FrenchTarrasch {프렌치 타라쉬}
translate k FrenchWinawer {프렌치 위나워}
translate k FrenchExchange {포르투갈어 교환}
translate k QueensPawn {여왕의 전화}
translate k Slav {슬라브 사람}
translate k QGA {QGA}
translate k QGD {QGD}
translate k QGDExchange {QGD 거래소}
translate k SemiSlav {반슬라브어}
translate k QGDwithBg5 {Bg5를 사용하여 QGD}
translate k QGDOrthodox {QGD 정교회}
translate k Grunfeld {그륀펠트}
translate k GrunfeldExchange {그륀펠트 거래소}
translate k GrunfeldRussian {그륀펠트 런}
translate k Catalan {카탈로니아 사람}
translate k CatalanOpen {카탈로니아 오픈}
translate k CatalanClosed {카탈로니아어 기록}
translate k QueensIndian {여왕의 퀸}
translate k NimzoIndian {님조-인디언}
translate k NimzoIndianClassical {Nico-인영화}
translate k NimzoIndianRubinstein {Nim 조인시아 루빈스타인}
translate k KingsIndian {킹스 킹}
translate k KingsIndianSamisch {킹스 킹 새미쉬}
translate k KingsIndianMainLine {킹스 킹 본선}

# FICS
translate k ConfigureFics {FICS 구성}
translate k FICSGuest {게스트로 로그인}
translate k FICSServerPort {서버용}
translate k FICSServerAddress {IP 주소}
translate k FICSRefresh {새로 고치다}
translate k FICSTimesealPort {타임씰 포트}
translate k FICSSilence {콘솔 핀}
translate k FICSOffers {제안}
translate k FICSConsole {콘솔}
translate k FICSGames {계략}
translate k FICSUnobserve {감시 경기중지}
translate k FICSProfile {기록 및 프로필 표시}
translate k FICSRelayedGames {중계된 게임}
translate k FICSFindOpponent {상대 찾기}
translate k FICSTakeback {회수}
translate k FICSTakeback2 {회수 2}
translate k FICSInitTime {초기 시간(분)}
translate k FICSIncrement {증분(초)}
translate k FICSRatedGame {게임에 대한}
translate k FICSAutoColour {오토매틱}
translate k FICSManualConfirm {수동으로 확인}
translate k FICSFilterFormula {수식으로}
translate k FICSIssueSeek {이슈 탐색 중}
translate k FICSChallenge {반대하다}
translate k FICSAccept {당신은 동의합니까?}
translate k FICSDecline {설명}
translate k FICSColour {색상}
translate k FICSSend {보내다}
translate k FICSConnect {연결하다}
translate k FICSdefaultuservars {효과적으로 활용하기}
translate k FICSObserveconfirm {이벤트를 종료하시겠습니까?}
translate k FICSpremove {사전 이동 활성화}
translate k FICSObserve {관찰하다}
translate k FICSRatedGames {평가된 게임}
translate k FICSUnratedGames {등급이 없는 게임}
translate k FICSRated {등급}
translate k FICSUnrated {등급 없음}
translate k FICSRegisteredPlayer {등록된 플레이어만}
translate k FICSFreePlayer {무료 플레이어만 해당}
translate k FICSNetError {시스템 오류\n연결은 불가능합니다.}
translate k OptionsFICS {FICS}
translate k FICSTerminalColor {단자 색상}
translate k FICSTextColor {텍스트 색상}

# Game review

# Correspondence Chess Dialogs:
translate k CCDlgCGeneraloptions {일반 옵션}
translate k CCDlgLoginName  {로그인 이름:}
translate k CCDlgPassword   {포스틱:}
translate k CCDlgShowPassword {포스틱 표시}

# Rotate the board (board context menu)
translate k IERotate  {회전}

translate k Board {판자}
translate k showGameInfo {게임 정보 표시}
translate k autoResizeBoard {보드 자동 크기 조정}
translate k DockTop {맨 위로 이동}
translate k DockBottom {맨 아래로 이동}
translate k DockLeft {왼쪽으로 이동}
translate k DockRight {오른쪽으로 이동}
translate k Undock {도킹하다}
translate k Dock {독}

# Switcher window
translate k AboutDatabase {이 데이터베이스 정보}
translate k ChangeIcon {데이터베이스 아이콘을 선택하세요...}
translate k NewGameListWindow {새 게임 목록 창}
translate k LoadatStartup {시작 시 로드}

# Gamelist window
translate k ShowHideDB {데이터베이스 표시/숨기기}
translate k ChangeFilter {필터 변경}
translate k ChangeLayout {대신 기준 및 열 보기 로드/저장/변경}
translate k ShowHideStatistic {통계/숨기기}
translate k BoardFilter {현재 보드 위치와 일치하는 게임만 표시}
translate k CopyGameTo {게임을 다음으로 복사하기}
translate k FindBar {바 찾기}
translate k FindCurrentGame {현재 게임 찾기}
translate k DeleteGame {게임 삭제}
translate k UndeleteGame {게임 삭제 취소}
translate k ResetSort {대신에}
translate k LayoutExists {'%s'이(가) 이미 존재합니다.}
translate k ConfirmDeleteLayout {정말 '%s' 입력을 삭제하시겠습니까?}
translate k NoSavedLayout {No saved layout yet: keeping this arrangement. Options -> Save layout changes it.}
translate k ConfirmStripGames {선택한 %d개의 게임에서 주석과 변형을 제거하시겠습니까?}

translate k ConvertNullMove {null 이동을 댓글로 변환}
translate k ExportNagComments {기호 쓰기 Lichess는 (더 나은 움직임, 나쁜 움직임...)을 무시합니다.}
translate k SetupBoard {설정 보드}
translate k Rotate {회전}
translate k SwitchColors {색상 전환}
translate k FlipBoard {플립보드}
translate k Board3D {3D 보드}
translate k Board3DReset {다시 놓기}
translate k Board3DResetTip {카메라를 기본 보기로 재설정}
translate k Board3DZoomIn {확대}
translate k Board3DZoomOut {축소}
translate k Board3DDragToRotate {드래그하여 회전}
translate k Board3DScrollToZoom {스크롤하여 확대/축소}
translate k ImportPGN {PGN 게임 가져오기}
translate k ImportingFiles {PGN 파일 가져오기}
translate k ImportingFrom {다음에서 가져오기}
translate k ImportingIn {게임 가져오기}
translate k ChessBaseDatabases {체스베이스 데이터베이스}
translate k ExportToChessBase {체스베이스로 내보내기}
translate k ChessBaseExportNote {ChessBase 17(2022) 이상에서 열리는 2CBH 형식의 ChessBase 데이터베이스를 생성합니다.}
translate k ExportingTo {다음으로 내보내기}
translate k Exported {수출됨}
translate k ExportLeftOut {제외하면 ChessBase는 다음 항목을 저장할 수 없습니다: %d 태그, %d 추가 NAG, %d 녹색, 노란색 또는 빨간색이 아닌 사각형 또는 화살표.}
translate k ImportExportFolderTitle {데이터베이스 가져오기 또는 내보내기}
translate k SourceFolder {소스 폴더:}
translate k DestinationFolder {대상 폴더:}
translate k KeepFolderStructure {폴더 구조 유지}
translate k KeepFolderStructureHelp {소스의 각 하위 폴더는 대상에서 동일한 하위 폴더를 갖습니다.}
translate k AllInOneFolder {하나의 폴더에 모두 포함}
translate k AllInOneFolderHelp {모든 데이터베이스는 대상 폴더로 바로 이동됩니다. 반복되는 이름은 _2, _3...을 얻습니다.}
translate k ConvertFolderNote {하위 폴더를 포함한 모든 .pgn, .2cbh 및 .cbh 파일은 새로운 Scid 데이터베이스(.si5)가 됩니다. 이미 대상에 있는 데이터베이스는 그대로 유지됩니다.}
translate k FolderImport {가져오기: PGN 및 ChessBase 파일이 Scid 데이터베이스가 됩니다.}
translate k FolderExport {내보내기: Scid 데이터베이스는 ChessBase 데이터베이스(2CBH)가 됩니다.}
translate k ExportFolderNote {하위 폴더를 포함한 모든 Scid 데이터베이스(.si5)는 새로운 ChessBase 데이터베이스(.2cbh)가 됩니다. 이미 대상에 있는 데이터베이스는 그대로 유지됩니다.}
translate k Convert {전환하다}
translate k ChooseBothFolders {기존 소스 폴더와 기존 대상 폴더를 선택합니다.}
translate k AlreadyExistsSkipped {건너뛰었습니다. 이미 존재합니다.}
translate k CannotRemoveFile {부분 데이터베이스 파일을 제거할 수 없습니다.}
translate k ConvertFolderDone {생성된 데이터베이스: %d, 건너뛰기: %d, 실패: %d.}
translate k PgnAndChessBase {PGN 및 ChessBase 파일}
translate k ImportErrorsWarnings {오류/경고:}
translate k NoImportErrorsWarnings {오류나 경고가 없습니다.}
translate k UseLastTag {이름\n게임의 태그 사용}
translate k Random {종류의}
translate k BackToMainline {메인라인으로 복귀기}
translate k LeaveVariant {변형하기}
translate k Autoplay {자동재생}
translate k ShowHideCoords {사냥꾼표시/숨기기.}
translate k ShowHideEvalBar {평가표시줄표시/숨기기}
translate k ShowHideMaterial {재료표시/숨기기}
translate k SelectMarker {마커 선택}
translate k FullScreen {전체 화면}
translate k FilterStatistic {측정항목}
translate k MakeCorrections {수정하기}
translate k Surnames {성}
translate k Ambiguous {모호한}

#Preferences Dialog
translate k OptionsToolbar "도구바"
translate k OptionsBoard "체스판"
translate k OptionsAnalysis {분석}
translate k OptionsSearch {찾다}
translate k OptionsSearchKeepAbove {검색 창을 기본 창 위에 유지}
translate k OptionsSearchCloseAfter {검색 후 검색창 닫기}
translate k OptionsMisc {기타}
translate k OptionsQuickFindOwnRow {빠른 찾기 막대를 별도의 행에 배치}
translate k OptionsQuickFindOwnRowDesc {상단 표시줄의 도움말 옆이 아닌 메뉴 표시줄 아래 별도의 행에 빠른 찾기 검색 표시줄을 표시합니다.}
translate k OptionsEvalBarRange {평가 막대 범위}
translate k OptionsBoardSize "보드 크기"
translate k OptionsBoardPieces "조각 스타일"
translate k OptionsInternationalization "국제화"
translate k OptionsTablebaseDir "최대 4개의 테이블 기본 폴더를 선택하세요."

# Evaluation bar
translate k BestMoveArrow "최고의 이동방향"
translate k NewLocalEngine "+ 새로운 엔진 ..."

# Batch Annotate
translate k BatchAnnotate {알아요 달기}
translate k BatchEngineSelection {엔진 선택}
translate k BatchChessEngine {체스 엔진:}
translate k BatchNumberOfInstances {대응할 수 있음:}
translate k BatchTimePerMove {이동당 시간(초):}
translate k BatchAnnotateBlunders {길만으로 달기}
translate k BatchBlunderThreshold {적용 기준:}
translate k BatchVariationLength {변형길이(이동):}
translate k BatchOpeningBook {개막북}
translate k BatchUseBook {도서 이용}
translate k BatchAnnotateVariations {변형에 달기}
translate k BatchShortAnnotations {지하철}
translate k BatchAddScoreToShort {단기간에 점수 추가 확인}
translate k BatchClearOld {이전 댓글과 같은 콘텐츠 삭제}
translate k BatchInitializingEngines {엔진 기어 중...}
translate k BatchAnalyzingGames {경기 분석 중...}
translate k BatchProgress {치료를 진행하지 못함}
translate k BatchComplete {꼭꼭!}
translate k BatchCancelled {취소가 되었습니다.}
translate k BatchStart {시작}
translate k BatchCancel {취소}
translate k BatchCompleted {완전한}
translate k BatchGames {계략}
translate k BatchProcessed {처리됨}
translate k BatchUnscoredPlies {판정 없는 반수: %s}
translate k TablebaseWindow {테이블베이스 창}
translate k TBWinMoves {--- 승리 동작 ---}
translate k TBDrawMoves {--- 그리기 동작 ---}
translate k TBLossMoves {--- 잃어버린 움직임 ---}
translate k TBUnknownMoves {--- 알 수 없는 움직임 ---}
translate k TBNoMoves {법적 움직임이 발견되지 않았습니다.}
translate k TBTooMany {조각이 너무 많습니다. Lichess 테이블베이스는 최대 7개까지 지원합니다.}
translate k TBQuerying {Lichess API 쿼리 중...}
translate k TBError {Lichess를 쿼리하기 위해 컬을 실행하는 중에 오류가 발생했습니다.}
translate k TBQueryError {테이블베이스 API의 응답이 잘못되었습니다.}
translate k TBNotFound {테이블베이스 또는 API 오류에서 위치를 찾을 수 없습니다.}
translate k TBCategory {직위 범주:}
translate k TBTrainingHidden {(훈련 모드, 결과는 숨겨짐)}
translate k TBRefresh {새로 고치다}
translate k TBLookupTitle {테이블베이스 조회}
translate k TBResultTitle {Lichess 게임 종료 테이블베이스 결과}
translate k TBPosition {위치:}
translate k TBBestMove {최고의 수: %s}
translate k TBLookupFailed {테이블베이스를 쿼리하지 못했습니다: %s}
translate k TBEmptyResponse {테이블베이스가 빈 응답을 반환했습니다.\n\n이는 일반적으로 요청이 차단되었거나(프록시, 방화벽 또는 바이러스 백신) 네트워크 연결이 실패했음을 의미합니다. 다시 시도해 주세요.}
translate k TBUnexpectedResponse {테이블베이스에서 예기치 않은 응답이 발생했습니다.}
translate k TBNoCategory {테이블 베이스 응답을 읽을 수 없습니다(카테고리 필드 없음):}
translate k TBWin {이 포지션은 %s에서 **승리**입니다.}
translate k TBWinDTZ {위치는 %s에서 다음 캡처 또는 폰 이동으로 절반 이동하여 획득할 수 있습니다.}
translate k TBWinMate {%s의 강제 메이트가 반쯤 움직입니다.}
translate k TBLoss {이 포지션은 %s에 대한 **패배**입니다(%s에 대한 승리).}
translate k TBLossDTZ {%s는 %s에서 다음 포획 또는 폰 이동으로 절반 이동하여 승리할 수 있습니다.}
translate k TBLossMate {%s는 %s 반이동에 강제 짝이 있습니다.}
translate k TBDraw {이 포지션은 완벽한 플레이가 가능한 **무승부**입니다.}
translate k TBCursedWin {이 위치는 %s의 **저주받은 승리**입니다.}
translate k TBCursedWinWhy {기술적으로는 승리하지만 상대가 실수하지 않는 한 전환 전에 50수 규칙이 적용됩니다.}
translate k TBBlessedLoss {이 위치는 %s에게 **축복받은 손실**입니다.}
translate k TBBlessedLossWhy {기술적으로는 패배하지만 %s는 완벽한 수비로 50수 규칙에 따라 무승부를 강제할 수 있습니다.}
translate k TBMaybeWin {이 포지션은 %s의 **승리 가능성**입니다(부분적인 8인 분석).}
translate k TBMaybeWinWhy {이 8인 포지션에 대한 테이블 기반 분석은 불완전하지만 사용 가능한 데이터는 승리 포지션을 제안합니다.}
translate k TBMaybeLoss {이 포지션은 %s에 대한 **손실 가능성**입니다(부분 8인 분석).}
translate k TBMaybeLossWhy {이 8인 포지션에 대한 테이블 기반 분석은 불완전하지만 사용 가능한 데이터에 따르면 손실이 있는 포지션이 있음을 시사합니다.}
translate k TBDistanceToConversion {변환까지의 거리: %s 반이동합니다.}
translate k TBOutsideCoverage {이 위치는 테이블베이스 적용 범위를 벗어납니다.}
translate k TBSyzygyWin {이 포지션은 %s에서 **승리**이지만 50회 이동 규칙에 따라 무승부가 허용될 수도 있습니다.}
translate k TBSyzygyWinWhy {다음 캡처 또는 폰 이동까지 테이블 베이스의 거리는 반올림되므로 승리가 제 시간에 도달하는지 여부를 알 수 없습니다.}
translate k TBSyzygyLoss {이 포지션은 %s에서 **패배**했지만 50회 이동 규칙에 따라 무승부가 허용될 수도 있습니다.}
translate k TBSyzygyLossWhy {다음 캡처 또는 폰 이동까지의 테이블 베이스 거리는 반올림되므로 %s이 제 시간에 승리하는지 여부를 알 수 없습니다.}

# ICCF (International Correspondence Chess Federation)
menuText k ToolsTrainICCF "ICCF에서 플레이" 0 {ICCF에서 플레이}
translate k ICCFTitle {ICCF에서 플레이}
translate k ICCFLogin {사용자 이름}
translate k ICCFPassword {비밀번호}
translate k ICCFConnect {연결하다}
translate k ICCFClose {닫다}
translate k ICCFUpdateGames {게임 업데이트}
translate k ICCFSendMoves {움직임 보내기}
translate k ICCFEvaluate {평가하다}
translate k ICCFEvaluating {게임을 평가하는 중 %s ~의 %s...}
translate k ICCFEvaluated {평가됨: %s 동작 추가됨, %s 건너뛰음, %s 실패함}
translate k ICCFEvaluateNoEngine {사용할 수 있는 엔진이 없습니다. 먼저 엔진 구성에서 F2 바로가기에 엔진을 할당하세요.}
translate k ICCFYourMessage {귀하의 메시지}
translate k ICCFGameID {게임}
translate k ICCFOpponent {상대}
translate k ICCFEvent {이벤트}
translate k ICCFLastMove {마지막 이동}
translate k ICCFSent {전송된}
translate k ICCFYourMove {당신의 움직임}
translate k ICCFOfferDraw {제안 추첨}
translate k ICCFResign {사직하다}
translate k ICCFWaiting {대기 중}
translate k ICCFYourTurn {당신의 차례}
translate k ICCFCredentialsNeeded {ICCF 사용자 이름과 비밀번호를 입력하세요.}
translate k ICCFUpdating {ICCF 서버에서 게임을 가져오는 중...}
translate k ICCFGamesUpdated {게임: %s 추가됨, %s 동작 업데이트됨, %s 최신 상태임}
translate k ICCFSendingMoves {ICCF 서버로 이동을 보내는 중...}
translate k ICCFMovesSent {이동 전송됨: %s 성공, %s 실패}
translate k ICCFNoGamesFound {게임을 찾을 수 없습니다.}
translate k ICCFFilterError {필터 오류입니다.}
translate k ICCFConnectionFailed {ICCF 서버에 연결하지 못했습니다. 네트워크를 확인하세요.}
translate k ICCFAuthFailed {인증에 실패했습니다. 사용자 이름과 비밀번호를 확인하세요.}
translate k ICCFNeedUpdate {서버에서 현재 게임 데이터를 가져오려면 먼저 "게임 업데이트"를 누르십시오.}
translate k ICCFNoDatabase {현재 열려 있는 데이터베이스가 없습니다. 먼저 데이터베이스를 열어주세요.}
translate k ICCFMyTime {내 시계}
translate k ICCFOppTime {opp 시계}
translate k ICCFDrawOffered {추첨 제공}
# LSS (Lechenicher SchachServer)
menuText k ToolsTrainLSS "LSS에서 플레이" 0 {Lechenicher SchachServer에서 플레이}
translate k LSSTitle {LSS에서 플레이 - Lechenicher SchachServer}
translate k LSSConfigure {LSS 구성}
translate k LSSServer {LSS 서버}
translate k LSSLogin {사용자 이름}
translate k LSSPassword {비밀번호}
translate k LSSConnect {연결하다}
translate k LSSClose {닫다}
translate k LSSUpdateGames {게임 업데이트}
translate k LSSSendMoves {움직임 보내기}
translate k LSSEvaluate {평가하다}
translate k LSSEvaluating {게임을 평가하는 중 %s ~의 %s...}
translate k LSSEvaluated {평가됨: %s 동작 추가됨, %s 건너뛰음, %s 실패함}
translate k LSSEvaluateNoEngine {사용할 수 있는 엔진이 없습니다. 먼저 엔진 구성에서 F2 바로가기에 엔진을 할당하세요.}
translate k LSSGamesList {게임 목록}
translate k LSSOpponentMessage {상대방의 메시지}
translate k LSSYourMessage {귀하의 메시지}
translate k LSSGameID {게임}
translate k LSSOpponent {상대}
translate k LSSTime {시간}
translate k LSSWhiteElo {WElo}
translate k LSSBlackElo {벨로}
translate k LSSEvent {이벤트}
translate k LSSLastMove {마지막 이동}
translate k LSSSent {전송된}
translate k LSSYourMove {당신의 움직임}
translate k LSSOfferDraw {제안 추첨}
translate k LSSResign {사직하다}
translate k LSSWaiting {대기 중}
translate k LSSYourTurn {당신의 차례}
translate k LSSCredentialsNeeded {LSS 사용자 이름과 비밀번호를 입력하세요.}
translate k LSSUpdating {LSS 서버에서 게임을 가져오는 중...}
translate k LSSGamesUpdated {게임: %s 추가됨, %s 동작 업데이트됨, %s 최신 상태임}
translate k LSSSendingMoves {LSS 서버로 이동을 보내는 중...}
translate k LSSMovesSent {이동 전송됨: %s 성공, %s 실패}
translate k LSSNoGamesFound {게임을 찾을 수 없습니다.}
translate k LSSFilterError {필터 오류입니다.}
translate k LSSConnectionFailed {LSS 서버에 연결하지 못했습니다. 네트워크를 확인하세요.}
translate k LSSAuthFailed {인증에 실패했습니다. 사용자 이름과 비밀번호를 확인하세요.}
translate k LSSNeedUpdate {서버에서 현재 게임 데이터를 가져오려면 먼저 "게임 업데이트"를 누르십시오.}
translate k LSSNoDatabase {현재 열려 있는 데이터베이스가 없습니다. 먼저 데이터베이스를 열어주세요.}
translate k LSSGameNumber {LSS}
translate k LSSMyTime {나의 시간}
translate k LSSOppTime {기회 시간}
translate k LSSDrawOffered {추첨 제공}

# RTF Export and Import
translate k RtfExportTitle {RTF 파일로 내보내기}
translate k RtfExportError {RTF로 내보내는 중 오류가 발생했습니다.}
translate k RtfImportTitle {RTF 파일 가져오기}
translate k RtfImportError {RTF 파일을 가져오는 중 오류가 발생했습니다.}
translate k RtfNotScidFile {이 파일은 scidCommunity에서 설명 형식으로 내보내지 않았거나 손상되었습니다.}
translate k RtfImportSuccess {게임을 클립보드 데이터베이스로 성공적으로 가져왔습니다.}
translate k RtfImportSuccessMulti {%d개의 게임을 클립보드 데이터베이스로 성공적으로 가져왔습니다.}

# Review progress pane (#422 item 3).
# Keep this block before the CQL entries: the language files carry it there,
# and tcl/lang/propagatelang.tcl compares entry positions.
translate k ReviewProgressTitle {진행상황 검토}
translate k ReviewProgressIdle {실행 중인 검토가 없습니다.}
translate k ReviewProgressGameOf {게임 %s/%s}
translate k ReviewProgressEngineWindow {엔진 창 %s}
translate k ReviewProgressRapid {신속한 주석 달기}
translate k FinishGameGameChanged {Finish Game이 실행되는 동안 게임이 변경되었습니다. 아무것도 쓰여있지 않았어}
translate k FinishGameAtEnd {마무리 게임은 메인 라인 끝에서 시작됩니다. 먼저 게임 끝으로 가세요}
# CQL search:
translate k CQLQuery {CQL 쿼리}
translate k CQLQueryHint {CQL 쿼리(예: cql() mate, cql(:gamenumber 1 10) K). Ctrl+Enter로 검색합니다.}
translate k CQLQueryEmpty {검색하기 전에 CQL 쿼리를 입력하십시오.}
translate k CQLSearchFailed {CQL 검색에 실패했습니다:}
translate k CQLUnreadableGames {%d개 게임을 읽을 수 없습니다}

# A refused annotation symbol on a full move (addNag says so in the info line).
translate k NagLimitReached {This move already carries the maximum number of annotation symbols}

translate k StackTitle {스택 편집}
translate k StackEdit {스택 편집}
translate k StackChain {체인}
translate k StackWholeChain {체인 전체에 적용}
translate k StackEvaluates {다음과 같이 평가합니다.}
translate k StackStep {단계}
translate k StackOperator {연산자}
translate k StackGroup {그룹}
translate k StackUngroup {그룹 해제}
translate k StackGroupNeeds {그룹은 동일한 목록에 있는 단계를 래핑합니다. 이들은 다른 괄호 안에 있습니다. 먼저 그룹을 해제하세요.}
translate k StackMatchInverted {거꾸로 된 일치}
translate k StackNegate {스택 부정}
translate k StackApply {적용하고 다시 실행하세요.}
translate k StackInvert {거꾸로 하다}
translate k StackInvertHint {위 결과의 보완}
translate k StackRemoved {%s 게임이 삭제되었습니다.}
translate k StackRemovedOne {1경기}
translate k StackRemove {제거하다}
translate k StackNone {전체 체인에는 아무것도 적용되지 않습니다.}
translate k StackNothing {다시 실행할 것이 없습니다.}
translate k StackFreeTip {다시 실행할 것이 없습니다. 팁 이전 단계는 이미 %s 데이터베이스에 있습니다.}
translate k StackRerun {재실행 %s ~의 %s 단계 %s 데이터베이스.}
translate k StackReplaying {스택 다시 적용}
translate k StackReplayingBase {%s에 스택을 다시 적용하는 중입니다.}
translate k StackReapplying {재적용 단계 %s ~의 %s: %s}
translate k StackEarlier {… %s 이전}
translate k StackInvertLine {그 전체 결과를 반전}
translate k StackRemoveLine {그런 다음 %s 게임을 삭제하세요.}
translate k StackRemoveLineOne {그런 다음 게임 1개를 삭제하세요.}
translate k StackHeader {헤더 검색}
translate k StackPosition {위치}
translate k StackCQL {CQL}
translate k StackTags {태그}
translate k MergedRemoveFromFilter {필터에서 제거}

# Download Manager
translate k DmTabEngines {엔진}
translate k DmTabDatabases {데이터베이스}
translate k DmTabStudies {연구}
translate k DmTabLocal {현지의}
translate k DmTabCloud {구름}
translate k DmTabOtherLucas {기타(루카스 체스)}
translate k DmTabEndgames {엔드게임}
translate k DmTabOpenings {오프닝}
translate k DmTabMiddlegames {중간 게임}
translate k DmTabGameCollections {게임 컬렉션}
translate k DmTabTournaments {토너먼트 게임}
translate k DmDetails {세부}
translate k DmOpenWebsite {웹사이트 열기}
translate k DmFilter {필터}
translate k DmShowAvailOnly {표시만 가능}
translate k DmLoadLocalEngine {로컬 엔진 로드...}
translate k DmOpenLocalDb {로컬 파일 열기...}
translate k DmOpenLocalPgn {로컬 PGN 열기...}
translate k DmCloudHint {엔진 목록(F2/F3) 내에서 직접 위치를 분석하려면 클라우드 평가 서비스를 엔진 목록에 추가하세요.}
translate k DmCloudEngine {클라우드 엔진}
translate k DmColName {이름}
translate k DmColVersion {버전}
translate k DmColReleaseDate {출시일}
translate k DmColOwner {소유자}
translate k DmColSize {크기}
translate k DmColSource {원천}
translate k DmColStatus {상태}
translate k DmColLucasElo {루카스 ELO 설정}
translate k DmColProvider {제공업체 URL}
translate k DmColType {유형}
translate k DmColGames {계략}
translate k DmColPlayers {플레이어}
translate k DmColMethod {방법}
translate k DmColTitle {제목}
translate k DmColAuthor {작가}
translate k DmStatusInstalled {설치됨}
translate k DmStatusAdded {추가됨}
translate k DmStatusAvailable {사용 가능}
translate k DmStatusUnavailable {없는}
translate k DmInstall {설치하다}
translate k DmReinstall {재설치}
translate k DmRemove {제거하다}
translate k DmAdd {추가하다}
translate k DmReady {준비가 된.}
translate k DmCancelling {멎는...}
translate k DmSelectItemHint {위에서 항목을 선택하여 세부정보를 확인하고 설치하세요.}
translate k DmBrowseLichess {Lichess 찾아보기...}
translate k DmBrowseListudy {목록 찾아보기...}
translate k DmDirectImport {URL/ID 또는 Lichess 사용자 이름으로 가져오기}
translate k DmStudyUrlLabel {연구 URL/ID:}
translate k DmImportUrl {수입}
translate k DmLichessUserLabel {Lichess 사용자:}
translate k DmFetchUser {술책}
translate k DmCloudAdded {클라우드 엔진 "%s"를 추가했습니다.}
translate k DmCloudAddedMsg {클라우드 엔진 "%s"이(가) 엔진 목록에 추가되었습니다.

도구 > 엔진 구성에서 열거나 "엔진 창 열기" 버튼을 통해 직접 열 수 있습니다.}
translate k DmEngineInstalledMsg {"%s" 엔진이 설치되어 엔진 목록에 추가되었습니다.

위치: %s}
translate k DmLocalEngineLoadedMsg {로컬 UCI 엔진 "%s"를 로드하고 엔진 목록에 추가했습니다.

위치: %s}
translate k DmRemoveConfirm {제거하다 "%s"를 엔진 목록에서 삭제하시겠습니까?}
translate k DmRemoveConfirmFiles {제거하다 "%s"를 엔진 목록에서 삭제하시겠습니까?

디스크에 다운로드한 엔진 폴더도 삭제하려면 예를 클릭하세요.
%s

엔진 목록 사전 설정만 제거하려면 아니요를 클릭하고, 유지하려면 취소를 클릭하세요.}
translate k DmRemoved {제거됨 "%s".}
translate k DmRemovedFolderLeft {제거됨 "%s"를 엔진 목록에서 삭제했지만 해당 폴더를 삭제할 수 없습니다(엔진이 아직 실행 중입니까?). 직접 삭제할 수 있습니다.
%s}
translate k DmInstallFailed {"%s" 설치 실패:

%s}
translate k DmStudyUrlEmpty {Lichess 연구 URL/ID(예: https://lichess.org/study/ZkCxh0nB) 또는 Listudy 연구 URL을 입력하세요.}
translate k DmStudyUrlInvalid {인식할 수 없는 연구 링크 또는 ID입니다. Lichess 연구 URL/ID 또는 Listudy 연구 URL(https://listudy.org/en/studies/...)을 붙여넣습니다.}
translate k DmLichessUserEmpty {공개 연구를 나열하려면 Lichess 사용자 이름을 입력하세요.}
translate k DmLichessUserNone {Lichess 사용자 "%s"에 대한 공개 연구를 찾을 수 없습니다.}
translate k DmLichessUserFound {짐을 실은 %d 공공 연구 %s.}
translate k DmCancelCloseConfirm {현재 다운로드가 진행 중입니다. 중지하고 다운로드 관리자를 닫으시겠습니까?}
}
# end of english.tcl


############################################################
#
# Korean tip of the day
# Machine-translated scaffold - please review and correct.

set tips(k) {
  {
    scidCommunity에는 40개 이상의 <a Index>도움말 페이지</a>가 있으며 대부분의 scidCommunity 창에서 <b>F1</b> 키를 누르면 해당 창에 대한 도움말 페이지가 생성됩니다.
  }
  {
    일부 scidCommunity 창(예: 게임 정보 영역, 데이터베이스 <a Switcher>전환기</a>)에는 마우스 오른쪽 버튼 메뉴가 있습니다. 각 창에서 마우스 오른쪽 버튼을 눌러 창에 창이 있는지, 어떤 기능을 사용할 수 있는지 확인해 보세요.
  }
  {
    scidCommunity는 체스 동작을 입력하는 여러 가지 방법을 제공하여 가장 적합한 방법을 선택할 수 있습니다. 마우스(이동 제안 포함 또는 제외) 또는 키보드(이동 완료 포함 또는 제외)를 사용할 수 있습니다. 자세한 내용은 <a Moves>체스 이동 입력</a> 도움말 페이지를 읽어보세요.
  }
  {
    자주 여는 데이터베이스가 여러 개인 경우 각 데이터베이스에 <a Bookmarks>북마크</a>를 추가하면 북마크 메뉴를 사용하여 더 빠르게 열 수 있습니다.
  }
  {
    <b>파일</b> 메뉴의 <b>오픈 리치 토너먼트</b> 기능을 사용하여 주요 체스 토너먼트를 실시간으로 팔로우할 수 있습니다. scidCommunity는 라이브 게임을 자동으로 모니터링하고 업데이트합니다.
  }
  {
    <a PGN>PGN 창</a>을 사용하면 현재 게임의 모든 동작(변형 및 설명 포함)을 볼 수 있습니다. PGN 창에서 마우스 왼쪽 버튼을 클릭하여 이동하거나 마우스 가운데 또는 오른쪽 버튼을 사용하여 해당 위치의 미리보기를 볼 수 있습니다.
  }
  {
    <a Switcher>데이터베이스 전환기</a> 창에서 마우스 왼쪽 버튼으로 끌어서 놓기를 사용하여 한 데이터베이스에서 다른 데이터베이스로 게임을 복사할 수 있습니다.
  }
  {
    scidCommunity는 Gzip(.gz 파일 이름 접미사 포함)으로 압축된 경우에도 PGN 파일을 열 수 있습니다. PGN 파일은 읽기 전용으로 열리므로 scidCommunity에서 PGN 파일을 편집하려면 새 scidCommunity 데이터베이스를 만들고 <a Switcher>데이터베이스 전환기</a>를 사용하여 PGN 파일 게임을 여기에 복사하세요.
  }
  {
    <a Tree>트리</a> 창을 자주 사용하는 대용량 데이터베이스가 있는 경우 트리 창의 파일 메뉴에서 <b>캐시 파일 채우기</b>를 선택하는 것이 좋습니다. 이는 많은 일반적인 시작 위치에 대한 트리 통계를 기억하여 데이터베이스에 대한 트리 액세스를 더 빠르게 만듭니다.
  }
  {
    <a Tree>트리</a> 창은 현재 위치에서 진행된 모든 동작을 표시할 수 있지만, 이 위치에 도달한 모든 동작 순서도 보려면 <a OpReport>개시 보고서</a>를 생성하여 찾을 수 있습니다.
  }
  {
    온라인 사이트에서 자신의 게임을 빠르게 가져오려면 <b>파일</b> 메뉴에서 <b>내 Lichess 가져오기</b> 또는 <b>내 chess.com 가져오기</b>를 사용하세요. 전체 메타데이터와 함께 게임을 다운로드하려면 사용자 이름과 시작 날짜를 입력하기만 하면 됩니다.
  }
  {
    <a GameList>게임 목록</a> 창에서 각 열의 제목을 마우스 왼쪽 또는 오른쪽 버튼으로 누르면 너비를 조정할 수 있습니다.
  }
  {
    와 함께 <a PInfo>플레이어 정보</a> 창(메인 창 체스판 아래의 게임 정보 영역에서 플레이어 이름 중 하나를 클릭하면 열 수 있음)을 쉽게 설정할 수 있습니다. <a Searches Filter>필터</a> 표시된 값을 클릭하여 특정 결과를 가진 특정 플레이어의 모든 게임을 포함합니다. <red>빨간색 텍스트로</red>.
  }
  {
    오프닝을 공부할 때 다음을 수행하는 것이 매우 유용할 수 있습니다. <a Searches Board>게시판 검색</a> 와 함께 <b>폰</b> 또는 <b>파일</b> 중요한 오프닝 위치에 대한 옵션입니다. 동일한 폰 구조에 도달하는 다른 오프닝이 드러날 수 있기 때문입니다.
  }
  {
    게임 정보 영역(체스판 아래)에서 마우스 오른쪽 버튼을 누르면 맞춤 설정을 위한 메뉴가 생성됩니다. 예를 들어, 동작을 추측하는 게임을 통해 scidCommunity가 훈련에 유용한 다음 동작을 숨기도록 할 수 있습니다.
  }
  {
    대규모 데이터베이스에서 데이터베이스 <a Maintenance>유지 관리</a>를 자주 수행하는 경우 <a Maintenance Cleaner>클리너</a>를 사용하여 여러 유지 관리 작업을 한 번에 수행할 수 있습니다.
  }
  {
    <a PGN>PGN 창</a>에는 현재 게임을 <b>Lichess.org</b> 또는 <b>Chess.com</b>에 업로드할 수 있는 빠른 액세스 버튼이 있습니다. 이를 통해 강력한 클라우드 기반 엔진 분석 및 공유 기능을 즉시 사용할 수 있습니다.
  }
  {
    대부분의 게임에 EventDate가 있는 대규모 데이터베이스가 있고 게임을 날짜 순서로 정렬하려면 날짜, 이벤트 대신 EventDate, 이벤트 순으로 <a Sorting>정렬</a>하는 것이 좋습니다. 이렇게 하면 게임을 서로 다른 날짜로 동일한 토너먼트에 유지하는 데 도움이 됩니다(물론 모두 동일한 EventDate를 갖는다고 가정).
  }
  {
    <a Maintenance Twins>트윈 게임</a>을 삭제하기 전에 데이터베이스를 <a Maintenance Spellcheck>철자 검사</a>하는 것이 좋습니다. 이렇게 하면 scidCommunity에서 더 많은 트윈을 찾아 삭제 표시를 할 수 있기 때문입니다.
  }
  {
    <a Flags>플래그</a>는 폰 구조, 전술 등과 같이 나중에 검색하고 싶은 특성이 있는 데이터베이스 게임을 표시하는 데 유용합니다. <a Searches Header>헤더 검색</a>을 사용하여 플래그별로 검색할 수 있습니다.
  }
  {
    특정 순위에 도달한 가장 눈에 띄는 게임(높은 평가를 받은 상대와 함께)을 찾으려면 <a Tree>트리</a> 창을 열고 거기에서 최고의 게임 목록을 엽니다. 특정 결과가 나온 게임만 표시하도록 최고의 게임 목록을 제한할 수도 있습니다.
  }
  {
    사용 <b>chessdb 엔진 트리</b> 버튼을 <a PGN>PGN 창</a> 상담하다 <b>체스DB.cn</b> 클라우드 데이터베이스. 여기에는 거의 모든 채용 공고에 대해 수십억 개의 사전 분석된 위치와 컴퓨터 평가가 포함되어 있습니다.
  }
  {
    대규모 게임 데이터베이스를 사용하여 오프닝을 연구하는 가장 좋은 방법은 <a Tree>트리</a> 창에서 훈련 모드를 켜고 데이터베이스에 대해 플레이하여 어떤 라인이 자주 발생하는지 확인하는 것입니다.
  }
  {
    두 개의 데이터베이스가 열려 있고 두 번째 데이터베이스의 게임을 검사하는 동안 첫 번째 데이터베이스의 <a Tree>트리</a> 통계를 보려면 트리 창에서 <b>잠금</b> 버튼을 눌러 첫 번째 데이터베이스에 잠근 다음 두 번째 데이터베이스로 전환하면 됩니다.
  }
  {
    <a Tmt>토너먼트 검색기</a>는 특정 토너먼트를 찾는 데 유용할 뿐만 아니라 특정 플레이어가 최근에 어떤 토너먼트에 참가했는지 확인하거나 특정 국가에서 플레이한 상위 토너먼트를 검색하는 데에도 사용할 수 있습니다.
  }
  {
    <a Searches Material>재료/패턴</a> 검색 창에는 오프닝이나 중간 게임 연구에 유용할 수 있는 여러 가지 공통 패턴이 정의되어 있습니다.
  }
  {
    <a Searches Material>재료/패턴</a> 검색 창에서 특정 재료 상황을 검색할 때, 검색된 상황이 잠깐 발생한 게임을 제거하기 위해 최소한 몇 번의 반 동작과 일치하는 게임으로 검색을 제한하는 것이 유용한 경우가 많습니다.
  }
  {
    7개 이하의 조각으로 최종 게임에 도달한 경우 <b>테이블 베이스</b> 버튼을 <a PGN>PGN 창</a> Lichess 최종 게임 테이블베이스에서 완벽한 분석을 얻으려면
  }
  {
    실수로 변경하고 싶지 않은 중요한 데이터베이스가 있는 경우 <b>파일</b> 메뉴에서 <b>읽기 전용...</b>을 연 후 선택하거나 파일 권한을 읽기 전용으로 변경하세요.
  }
  {
    XBoard 또는 WinBoard(또는 표준 FEN 표기법으로 체스 위치를 클립보드에 복사할 수 있는 다른 체스 프로그램)를 사용하고 현재 체스 위치를 scidCommunity에 복사하려는 경우, 가장 빠르고 쉬운 방법은 XBoard/WinBoard의 파일 메뉴에서 <b> 위치 복사</b>를 선택한 다음 scidCommunity의 편집 메뉴에서 <b> 시작 보드 붙여넣기</b>를 선택하는 것입니다.
  }
  {
    <a Searches Header>헤더 검색</a>에서 플레이어/이벤트/사이트/라운드 이름은 대소문자를 구분하지 않으며 이름의 어느 위치에서나 일치합니다. 대신 검색 텍스트 "따옴표"를 입력하여 대소문자 구분 와일드카드 검색을 수행하도록 선택할 수 있습니다(여기서 "?" = 단일 문자, "*" = 0개 이상의 문자). 예를 들어, 사이트 필드에 "*BEL"(따옴표 포함)을 입력하면 벨기에에서 플레이된 모든 게임을 찾을 수 있지만 베오그라드는 제외됩니다.
  }
  {
    게임에서 이후의 모든 동작을 잃지 않고 동작을 수정하려면 <a Import>가져오기</a> 창을 열고 <b>현재 게임 붙여넣기</b> 버튼을 누르고 잘못된 동작을 편집한 다음 <b>가져오기</b>를 누르세요.
  }
  {
    ECO 분류 파일이 로드되어 있는 경우 <b>게임</b> 메뉴(단축키: Ctrl+Shift+D)에서 <b>열기 식별</b>을 사용하여 현재 게임에서 가장 깊은 기밀 위치로 이동할 수 있습니다.
  }
  {
    <b>도구</b> 메뉴에서 <b>TWIC 게임</b> 다운로드를 사용하여 전 세계 최신 게임을 최신 상태로 유지하세요. <b>The Week In Chess</b>에서 최신 주간 PGN을 자동으로 다운로드하고 엽니다.
  }
  {
    파일을 열기 전에 파일의 크기나 마지막 수정 날짜를 확인하고 싶다면 <a Finder>파일 찾기</a>를 사용하여 열어보세요.
  }
  {
    <a OpReport>개시 보고서</a>는 특정 직책에 대해 자세히 알아보는 데 유용합니다. 점수가 얼마나 좋은지, 숏 드로우가 자주 발생하는지, 일반적인 위치 테마가 발생하는지 확인할 수 있습니다.
  }
  {
    <a Comment>설명 편집기</a>를 사용할 필요 없이 키보드 단축키를 사용하여 가장 일반적인 주석 기호(!, !?, += 등)를 현재 이동 또는 위치에 추가할 수 있습니다. 예를 들어 "!"를 입력합니다. 그런 다음 Return 키를 눌러 "!" 주석 기호. 자세한 내용은 <a Moves>체스 이동 입력</a> 도움말 페이지를 참조하세요.
  }
  {
    <a Tree>트리</a>를 사용하여 데이터베이스의 오프닝을 탐색하는 경우 통계 창(단축키: Ctrl+I)을 열어 현재 오프닝이 최근에 그리고 높은 평가를 받은 플레이어들 사이에서 얼마나 잘 득점하고 있는지에 대한 유용한 개요를 볼 수 있습니다.
  }
  {
    <a Searches>검색</a> 후에 <b>Ctrl</b>을 누른 상태에서 <b>위</b> 또는 <b>아래</b> 키를 눌러 이전 또는 다음<a Searches Filter>필터</a> 게임을 로드하면 일치하는 모든 게임을 쉽게 탐색할 수 있습니다.
  }
  {
    옵션 메뉴에서 해당 항목을 확인하여 Windows를 도킹할 수 있습니다. 탭은 한 노트북에서 다른 노트북으로 끌어서 놓을 수 있으며 탭 위젯을 마우스 오른쪽 버튼으로 클릭하여 배치할 수 있습니다.
  }
}
