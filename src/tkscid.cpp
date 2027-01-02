//////////////////////////////////////////////////////////////////////
//
//  FILE:       tkscid.cpp
//              Scid extensions to Tcl/Tk interpreter
//
//  Part of:    Scid (Shane's Chess Information Database)
//
//  Notice:     Copyright (c) 1999-2004 Shane Hudson.  All rights reserved.
//              Copyright (c) 2006-2007 Pascal Georges
//              Copyright (c) 2013-2014 Benini Fulvio
//
//  Scid is free software: you can redistribute it and/or modify
//  it under the terms of the GNU General Public License as published by
//  the Free Software Foundation.
//
//  Scid is distributed in the hope that it will be useful,
//  but WITHOUT ANY WARRANTY; without even the implied warranty of
//  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
//  GNU General Public License for more details.
//
//  You should have received a copy of the GNU General Public License
//  along with Scid.  If not, see <http://www.gnu.org/licenses/>.
//
//////////////////////////////////////////////////////////////////////

#include "cb2_writer.h"
#include "cql/cql_pgnparse_adapter.h"
#include "crosstab.h"
#include "cloudfetch.h"
#include "httppost.h"
#include "httppost_redirect.h"
#include "menu_popup.h"
#include "dbasepool.h"
#include "dstring.h"
#include "engine.h"
#include "game.h"
#include "gamemerge.h"
#include "optable.h"
#include "pbook.h"
#include "epdbook.h"
#include "pgnparse.h"
#include "polyglot.h"
#include "polyglot/ctg2obr.h"
#include "position.h"
#include "scidbase.h"
#include "searchboard.h"
#include "searchpos.h"
#include "spellchk.h"
#include "stored.h"
#include "timer.h"
#include "tree.h"
#include "ui.h"
#include <algorithm>
#include <atomic>
#if defined(SCID_HAVE_CURL)
#include <curl/curl.h>
#endif
#include <chrono>
#include <condition_variable>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <deque>
#include <filesystem>
#include <future>
#include <limits>
#include <memory>
#include <mutex>
#include <numeric>
#include <set>
#include <string>
#include <thread>
#include <unordered_map>
#include <unordered_set>
#include <vector>

// Tcl 8.6/9.0 compatibility: Tcl_Size introduced in 9.0
#ifndef TCL_MAJOR_VERSION
#error "TCL_MAJOR_VERSION not defined"
#elif TCL_MAJOR_VERSION < 9
typedef int Tcl_Size;
#endif

// TODO: delete
#include "tkscid.h"

// TODO: delete
extern scidBaseT *db;
/// The number of databases the Ctrl+1..9 shortcuts can address. The pool itself
/// is not bounded by it: databases opened beyond this can be reached through the
/// Switcher window and the Database menu.
const int BASE_SHORTCUT_SLOTS = 9;
/////////////////

static Game *scratchGame = nullptr;       // "scratch" game for searches, etc.
static std::unique_ptr<PBook> ecoBook; // eco classification pbook.
static SpellChecker *spellChk;         // Name correction.
static std::future<SpellChecker*> spellChkFuture; // async load future
static std::atomic<bool> spellChkLoading{false};  // true while async load in progress
static OpTable *reports[2] = {nullptr, nullptr};

static void checkSpellChkReady(bool block = false);

const int MAX_EPD = 4;                  // Max simultaneously open EPD windows.
static EpdBook *epdBooks[MAX_EPD] = {nullptr, nullptr, nullptr, nullptr};

void scid_Exit(void *) {
  if (spellChkFuture.valid()) {
    SpellChecker* newChk = spellChkFuture.get();
    if (newChk) delete newChk;
  }
  DBasePool::closeAll();
  if (scratchGame != nullptr)
    delete scratchGame;
  if (spellChk != nullptr)
    delete spellChk;
  for (size_t i = 0, n = sizeof(reports) / sizeof(reports[0]); i < n; i++) {
    if (reports[i] != nullptr)
      delete reports[i];
  }
  for (int i = 0; i < MAX_EPD; i++) {
    delete epdBooks[i];
    epdBooks[i] = nullptr;
  }
}

/*! \mainpage
 * Scid is an open source software released under the GPL licence.
 * The core database library is written in c++ and the GUI uses
 * <a href="http://core.tcl.tk"> the tcl/tk framework</a>.
 *
 * \section Tests
 * Link to <a href="../gcov/index.html">code coverage</a>
 */
#include "api_headless.h"

int main(int argc, char *argv[]) {
  bool headless = false;
  for (int i = 1; i < argc; ++i) {
    if (std::string(argv[i]) == "--headless") {
      headless = true;
      break;
    }
  }

  scratchGame = new Game;
  DBasePool::init();

  if (headless) {
    HeadlessMainLoop(argc, argv);
    scid_Exit(nullptr);
    return 0;
  }

  return UI_Main(argc, argv, scid_Exit);
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// Global variables:
static const char *reportTypeName[2] = {"opening", "player"};
static const uint REPORT_OPENING = 0;
static const uint REPORT_PLAYER = 1;

static char decimalPointChar = '.';
static uint htmlDiagStyle = 0;

//////////////////////////////////////////////////////////////////////
//
// Inline routines for setting Tcl result strings:
//

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// setResult():
//    Inline function to set the Tcl interpreter result to a
//    constant string.
inline int setResult(Tcl_Interp *ti, const char *str) {
  Tcl_SetResult(ti, (char *)str, TCL_STATIC);
  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// setIntResult():
//    Inline function to set the Tcl interpreter result to a
//    signed integer value.
inline int setIntResult(Tcl_Interp *ti, int i) {
  char temp[20];
  sprintf(temp, "%d", i);
  Tcl_SetResult(ti, temp, TCL_VOLATILE);
  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// setUintResult():
//    Inline function to set the Tcl interpreter result to an
//    unsigned integer value.
inline int setUintResult(Tcl_Interp *ti, uint i) {
  char temp[20];
  sprintf(temp, "%u", i);
  Tcl_SetResult(ti, temp, TCL_VOLATILE);
  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// appendUintResult:
//    Inline function to append the specified unsigned value to the
//    Tcl interpreter result.
inline int appendUintResult(Tcl_Interp *ti, uint i) {
  char temp[20];
  sprintf(temp, "%u", i);
  Tcl_AppendResult(ti, temp, nullptr);
  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// appendUintElement:
//    Inline function to append the specified unsigned value to the
//    Tcl interpreter list result.
inline uint appendUintElement(Tcl_Interp *ti, uint i) {
  char temp[20];
  sprintf(temp, "%u", i);
  Tcl_AppendElement(ti, temp);
  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// setUintWidthResult():
//    Inline function to set the Tcl interpreter result to an
//    unsigned integer value, with zeroes to pad to the desired width.
inline int setUintWidthResult(Tcl_Interp *ti, uint i, uint width) {
  char temp[20];
  sprintf(temp, "%0*u", width, i);
  Tcl_SetResult(ti, temp, TCL_VOLATILE);
  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// appendCharResult:
//    Inline function to append the specified character value to the
//    Tcl interpreter result.
inline int appendCharResult(Tcl_Interp *ti, char ch) {
  char tempStr[4];
  tempStr[0] = ch;
  tempStr[1] = 0;
  Tcl_AppendResult(ti, tempStr, nullptr);
  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// translate:
//    Return the translation for a phrase.
//
inline const char *translate(Tcl_Interp *ti, const char *name,
                             const char *defaultText) {
  const char *str = Tcl_GetVar2(ti, "tr", (char *)name, TCL_GLOBAL_ONLY);
  if (str == nullptr) {
    str = defaultText;
  }
  return str;
}

inline const char *translate(Tcl_Interp *ti, const char *name) {
  return translate(ti, name, name);
}

inline int errorResult(Tcl_Interp *ti, errorT err, const char *errorMsg = 0) {
  if (errorMsg != 0)
    Tcl_SetResult(ti, (char *)errorMsg, TCL_STATIC);
  ASSERT(err != OK);
  Tcl_SetObjErrorCode(ti, Tcl_NewIntObj(err));
  return TCL_ERROR;
}
inline int errorResult(Tcl_Interp *ti, const char *errorMsg) {
  return errorResult(ti, ERROR_BadArg, errorMsg);
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// InvalidCommand():
//    Given a Tcl Interpreter, a major command name (e.g. "sc_base") and
//    a null-terminated array of minor commands, this function sets
//    the interpreter's result to a useful error message listing the
//    available subcommands.
//    Returns TCL_ERROR, so caller can simply:
//        return InvalidCommand (...);
//    instead of:
//        InvalidCommand (...);
//        return TCL_ERROR;
int InvalidCommand(Tcl_Interp *ti, const char *majorCmd,
                   const char **minorCmds) {
  ASSERT(majorCmd != nullptr);
  Tcl_AppendResult(ti, "Invalid command: ", majorCmd,
                   " has the following minor commands:\n", nullptr);
  while (*minorCmds != nullptr) {
    Tcl_AppendResult(ti, "   ", *minorCmds, "\n", nullptr);
    minorCmds++;
  }
  return TCL_ERROR;
}

/************ End of Tcl result routines ***********/

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// Standard error messages:
//
const char *errMsgNotOpen(Tcl_Interp *ti) {
  return translate(ti, "ErrNotOpen", "This is not an open database.");
}

const char *errMsgSearchInterrupted(Tcl_Interp *ti) {
  return translate(ti, "ErrSearchInterrupted",
                   "[Interrupted search; results are incomplete]");
}

/////////////////////////////////////////////////////////////////////
//  MISC functions
/////////////////////////////////////////////////////////////////////

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// str_is_prefix:
//    Provides a fast Tcl command "strIsPrefix" for checking if the
//    first string provided is a prefix of the second string, without
//    needing the standard slower [string match] or [string range]
//    routines.
int str_is_prefix(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  if (argc != 3) {
    return errorResult(ti, "Usage: strIsPrefix <shortStr> <longStr>");
  }

  return UI_Result(ti, OK, strIsPrefix(argv[1], argv[2]));
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// str_prefix_len:
//    Tcl command that returns the length of the common text at the start
//    of two strings.
int str_prefix_len(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  if (argc != 3) {
    return errorResult(ti, "Usage: strPrefixLen <str> <str>");
  }

  return setUintResult(ti, strPrefix(argv[1], argv[2]));
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_base_inUse
//  Returns 1 if the database slot is in use; 0 otherwise.
int sc_base_inUse(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  auto basePtr = db;
  if (argc > 2) {
    basePtr = DBasePool::getBase(strGetUnsigned(argv[2]));
    if (basePtr == 0)
      return UI_Result(ti, OK, false);
  }

  return UI_Result(ti, OK, basePtr->inUse);
}

// Whether a given EOL mode should be written as CRLF. Non-plain formats keep
// the historical text-mode behavior (platform native).
static inline bool eolIsCrlf(int eol, gameFormatT format) {
  if (format != PGN_FORMAT_Plain) {
#ifdef _WIN32
    return true;
#else
    return false;
#endif
  }
  if (eol == PGN_EOL_CRLF)
    return true;
  if (eol == PGN_EOL_LF)
    return false;
#ifdef _WIN32
  return true; // native on Windows
#else
  return false; // native elsewhere
#endif
}

// Write `n` bytes from `s`, translating "\n" to "\r\n" when crlf is set.
static void fwriteEol(FILE *f, const char *s, size_t n, bool crlf) {
  if (!crlf) {
    fwrite(s, 1, n, f);
    return;
  }
  const char *p = s;
  const char *end = s + n;
  while (p < end) {
    const char *nl = static_cast<const char *>(memchr(p, '\n', end - p));
    if (nl == nullptr) {
      fwrite(p, 1, end - p, f);
      return;
    }
    fwrite(p, 1, nl - p, f);
    fwrite("\r\n", 1, 2, f);
    p = nl + 1;
  }
}

// fputs() variant honoring the requested line ending.
static void fputsEol(FILE *f, const char *s, bool crlf) {
  fwriteEol(f, s, std::strlen(s), crlf);
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
//  exportGame:
//    Called by sc_base_export() to export a single game.
void exportGame(Game *g, FILE *exportFile, gameFormatT format, uint pgnStyle,
                bool crlf) {
  char old_language = language;

  g->ResetPgnStyle(pgnStyle);
  g->SetPgnFormat(format);

  // Format-specific settings:
  if (format == PGN_FORMAT_HTML) {
    g->AddPgnStyle(PGN_STYLE_SHORT_HEADER);
  } else {
    language = 0;
  }

  g->SetHtmlStyle(htmlDiagStyle);
  std::pair<const char *, unsigned> pgn = g->WriteToPGN(75, true, true);
  fwriteEol(exportFile, pgn.first, pgn.second, crlf);
  language = old_language;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// exportCB2:
//    Called by sc_base_export() to write the current game or the filter
//    games into a new ChessBase 2CBH database. Returns
//    {nExported warnings {tags n nags n colours n chess960 n}}: the
//    warnings name the skipped games, the counts what was not written.
//    Stop removes the partial database and ends with ERROR_UserCancel.
static int exportCB2(Tcl_Interp *ti, bool exportFilter, const char *path) {
  cb2::Writer writer;
  std::string why;
  if (auto err = writer.open(path, why))
    return UI_Result(ti, err, why);

  std::string warnings;
  auto add = [&](const Game &g, gamenumT gnum) {
    if (auto skipped = writer.add(g))
      warnings += "Game " + std::to_string(gnum + 1) + ": " + skipped + "\n";
  };
  if (!exportFilter) {
    add(*db->game, db->gameNumber);
  } else {
    Progress progress = UI_CreateProgress(ti);
    uint numSeen = 0;
    uint numToExport = db->dbFilter->Count();
    Game *g = scratchGame;
    for (gamenumT i = 0, n = db->numGames(); i < n; i++) {
      if (!db->dbFilter->Get(i))
        continue;
      if (++numSeen % 1024 == 0 && !progress.report(numSeen, numToExport))
        return UI_Result(ti, ERROR_UserCancel); // ~Writer removes the files
      const IndexEntry *ie = db->getIndexEntry(i);
      if (ie->GetLength() == 0 || db->getGame(*ie, *g) != OK) {
        warnings += "Game " + std::to_string(i + 1) + ": cannot be read\n";
        continue;
      }
      add(*g, i);
      // A full disk: stop here, close() reports it and removes the files.
      if (writer.failed())
        break;
    }
    if (!progress.report(1, 1))
      return UI_Result(ti, ERROR_UserCancel);
  }
  if (auto err = writer.close(why))
    return UI_Result(ti, err, why);

  const auto &lost = writer.losses();
  UI_List losses(8);
  losses.push_back("tags");
  losses.push_back(static_cast<long long>(lost.tags));
  losses.push_back("nags");
  losses.push_back(static_cast<long long>(lost.nags));
  losses.push_back("colours");
  losses.push_back(static_cast<long long>(lost.colours));
  losses.push_back("chess960");
  losses.push_back(static_cast<long long>(lost.chess960));
  UI_List res(3);
  res.push_back(writer.count());
  res.push_back(warnings);
  res.push_back(losses);
  return UI_Result(ti, OK, res);
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_base_export:
//    Exports the current game or all filter games in the database
//    to a PGN, HTML or LaTeX file, or to a new ChessBase 2CBH database.
int sc_base_export(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  bool exportFilter = false;
  bool appendToFile = false;
  gameFormatT outputFormat = PGN_FORMAT_Plain;
  const char *startText = "";
  const char *endText = "";
  const char *usage = "Usage: sc_base export current|filter PGN|HTML|2CBH "
                      "<pgn_filename> options...";
  uint pgnStyle = PGN_STYLE_TAGS;
  int eolMode = PGN_EOL_NATIVE;

  const char *options[] = {"-append",   "-starttext",      "-endtext",
                           "-comments", "-variations",     "-spaces",
                           "-symbols",  "-indentComments", "-indentVariations",
                           "-column",   "-noMarkCodes",    "-convertNullMoves",
                           "-diagrams", "-eol", "-nagComments", nullptr};
  enum {
    OPT_APPEND,
    OPT_STARTTEXT,
    OPT_ENDTEXT,
    OPT_COMMENTS,
    OPT_VARIATIONS,
    OPT_SPACES,
    OPT_SYMBOLS,
    OPT_INDENTC,
    OPT_INDENTV,
    OPT_COLUMN,
    OPT_NOMARKS,
    OPT_CONVERTNULL,
    OPT_DIAGRAMS,
    OPT_EOL,
    OPT_NAGCOMMENTS
  };

  if (argc < 5) {
    return errorResult(ti, usage);
  }

  if (strIsPrefix(argv[2], "current")) {
    exportFilter = false;
  } else if (strIsPrefix(argv[2], "filter")) {
    exportFilter = true;
  } else {
    return errorResult(ti, usage);
  }

  if (strCaseCompare(argv[3], "2CBH") == 0) {
    if (argc != 5) {
      return errorResult(ti, "Usage: sc_base export current|filter 2CBH "
                             "<file.2cbh>");
    }
    if (!db->inUse) {
      return errorResult(ti, errMsgNotOpen(ti));
    }
    return exportCB2(ti, exportFilter, argv[4]);
  }

  if (!Game::PgnFormatFromString(argv[3], &outputFormat)) {
    return errorResult(ti, usage);
  }

  if (!db->inUse) {
    return errorResult(ti, errMsgNotOpen(ti));
  }

  // Check for an even number of optional parameters:
  if ((argc % 2) != 1) {
    return errorResult(ti, usage);
  }

  // Parse all optional parameters:
  for (int arg = 5; arg < argc; arg += 2) {
    const char *value = argv[arg + 1];
    bool flag = strGetBoolean(value);
    int option = strUniqueMatch(argv[arg], options);

    switch (option) {
    case OPT_APPEND:
      appendToFile = flag;
      break;

    case OPT_STARTTEXT:
      startText = value;
      break;

    case OPT_ENDTEXT:
      endText = value;
      break;

    case OPT_COMMENTS:
      if (flag) {
        pgnStyle |= PGN_STYLE_COMMENTS;
      }
      break;

    case OPT_VARIATIONS:
      if (flag) {
        pgnStyle |= PGN_STYLE_VARS;
      }
      break;

    case OPT_SPACES:
      if (flag) {
        pgnStyle |= PGN_STYLE_MOVENUM_SPACE;
      }
      break;

    case OPT_SYMBOLS:
      if (flag) {
        pgnStyle |= PGN_STYLE_SYMBOLS;
      }
      break;

    case OPT_INDENTC:
      if (flag) {
        pgnStyle |= PGN_STYLE_INDENT_COMMENTS;
      }
      break;

    case OPT_INDENTV:
      if (flag) {
        pgnStyle |= PGN_STYLE_INDENT_VARS;
      }
      break;

    case OPT_COLUMN:
      if (flag) {
        pgnStyle |= PGN_STYLE_COLUMN;
      }
      break;

    case OPT_NOMARKS:
      if (flag) {
        pgnStyle |= PGN_STYLE_STRIP_MARKS;
      }
      break;

    case OPT_CONVERTNULL:
      if (flag) {
        pgnStyle |= PGN_STYLE_NO_NULL_MOVES;
      }
      break;

    case OPT_NAGCOMMENTS:
      if (flag) {
        pgnStyle |= PGN_STYLE_NAG_COMMENTS;
      }
      break;

    case OPT_DIAGRAMS:
      // Plain PGN only: the board of a move carrying a D symbol is written
      // into the file. The HTML format draws its diagrams regardless of this
      // bit, so the switch cannot take them away there.
      if (flag) {
        pgnStyle |= PGN_STYLE_DIAGRAM;
      }
      break;

    case OPT_EOL:
      if (strIsCasePrefix(value, "crlf")) {
        eolMode = PGN_EOL_CRLF;
      } else if (strIsCasePrefix(value, "lf")) {
        eolMode = PGN_EOL_LF;
      } else {
        eolMode = PGN_EOL_NATIVE;
      }
      break;

    default:
      return InvalidCommand(ti, "sc_base export", options);
    }
  }

  auto exportFile = fopenUtf8(argv[4], (appendToFile ? "r+b" : "wb"));
  if (exportFile == nullptr) {
    return errorResult(ti, "Error opening file for exporting games.");
  }
  const bool crlf = eolIsCrlf(eolMode, outputFormat);
  // Write start text or find the place in the file to append games:
  if (appendToFile) {
    if (outputFormat == PGN_FORMAT_Plain) {
      fseek(exportFile, 0, SEEK_END);
    } else {
      fseek(exportFile, 0, SEEK_SET);
      const char *endMarker = "";
      if (outputFormat == PGN_FORMAT_HTML) {
        endMarker = "</body>";
      }
      char line[1024];
      uint pos = 0;
      while (1) {
        char *err = fgets(line, 1024, exportFile);
        if (err == 0 || feof(exportFile))
          break;
        const char *s = strTrimLeft(line, " ");
        if (strIsCasePrefix(endMarker, s)) {
          // We have seen the line to stop at, so break out
          break;
        }
        pos = ftell(exportFile);
      }
      fseek(exportFile, pos, SEEK_SET);
    }
  } else {
    fputsEol(exportFile, startText, crlf);
  }

  if (!exportFilter) {
    exportGame(db->game, exportFile, outputFormat, pgnStyle, crlf);
  } else { // TODO: remove this (duplicate of sc_filter export)
    Progress progress = UI_CreateProgress(ti);
    uint numSeen = 0;
    uint numToExport = db->dbFilter->Count();
    Game *g = scratchGame;
    for (gamenumT i = 0, n = db->numGames(); i < n; i++) {
      if (db->dbFilter->Get(i)) {    // Export this game:
        if (++numSeen % 1024 == 0) { // Update the percentage done bar:
          if (!progress.report(numSeen, numToExport))
            break;
        }

        // Print the game, skipping any corrupt games:
        const IndexEntry *ie = db->getIndexEntry(i);
        if (ie->GetLength() == 0) {
          continue;
        }
        if (db->getGame(*ie, *g) != OK) {
          continue;
        }
        exportGame(g, exportFile, outputFormat, pgnStyle, crlf);
      }
    }
    progress.report(1, 1);
  }
  fputsEol(exportFile, endText, crlf);
  fclose(exportFile);
  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_base_piecetrack:
//    Examines games in the filter of the current database and
//    returns a list of 64 integers indicating how frequently
//    the specified piece moves to each square.
int sc_base_piecetrack(ClientData, Tcl_Interp *ti, int argc,
                       const char **argv) {
  const char *usage = "Usage: sc_base piecetrack [-g|-t] <minMoves> <maxMoves> "
                      "<startSquare ...>";

  if (argc < 5) {
    return errorResult(ti, usage);
  }

  // Check for optional mode parameter:
  bool timeOnSquareMode = false;
  int arg = 2;
  if (argv[arg][0] == '-') {
    if (argv[arg][1] == 'g' && strIsPrefix(argv[arg], "-games")) {
      timeOnSquareMode = false;
      arg++;
    } else if (argv[arg][1] == 't' && strIsPrefix(argv[arg], "-time")) {
      timeOnSquareMode = true;
      arg++;
    } else {
      return errorResult(ti, usage);
    }
  }

  // Read the two move-number parameters:
  uint minPly = strGetUnsigned(argv[arg]) * 2;
  arg++;
  uint maxPly = strGetUnsigned(argv[arg]) * 2;
  arg++;

  // Convert moves to plycounts, e.g. "5-10" -> "9-20"
  if (minPly < 2) {
    minPly = 2;
  }
  if (maxPly < minPly) {
    maxPly = minPly;
  }
  minPly--;

  // Parse the variable number of tracked square arguments:
  uint sqFreq[64] = {0};
  bool trackSquare[64] = {false};
  int nTrackSquares = 0;
  for (int a = arg; a < argc; a++) {
    squareT sq = strGetSquare(argv[a]);
    if (sq == NULL_SQUARE) {
      return errorResult(ti, usage);
    }
    if (!trackSquare[sq]) {
      // Seen another starting square to track.
      trackSquare[sq] = true;
      nTrackSquares++;
    }
  }

  // If current base is unused, filter is empty, or no track
  // squares specified, then just return a zero-filled list:

  if (!db->inUse || db->dbFilter->Count() == 0 || nTrackSquares == 0) {
    for (uint i = 0; i < 64; i++) {
      appendUintElement(ti, 0);
    }
    return TCL_OK;
  }

  // Examine every filter game and track the selected pieces:

  Progress progress = UI_CreateProgress(ti);
  const auto filter = db->getFilter("dbfilter");
  const size_t filterCount = filter->size();
  size_t filterSeen = 0;
  for (const auto gnum : filter) {
    if (++filterSeen % 1024 == 0) {
      if (!progress.report(filterSeen, filterCount)) {
        return UI_Result(ti, ERROR_UserCancel);
      }
    }

    const IndexEntry *ie = db->getIndexEntry(gnum);

    // Skip games with non-standard start or no moves:
    if (ie->GetStartFlag()) {
      continue;
    }
    if (ie->GetLength() == 0) {
      continue;
    }

    // Skip games too short to be useful:
    if (ie->GetNumHalfMoves() < minPly) {
      continue;
    }

    // Set up piece tracking for this game:
    bool movedTo[64] = {false};
    bool track[64];
    int ntrack = nTrackSquares;
    for (uint sq = 0; sq < 64; sq++) {
      track[sq] = trackSquare[sq];
    }

    // Process each game move until the maximum ply or end of
    // the game is reached:
    uint plyCount = 0;
    db->getGame(ie).mainLine([&](auto move) {
      if (plyCount++ >= maxPly)
        return false;

      squareT toSquare = move.getTo();
      squareT fromSquare = move.getFrom();

      // Special hack for castling:
      if (move.isCastle()) {
        if (toSquare == H1) {
          if (track[H1]) {
            fromSquare = H1;
            toSquare = F1;
          } else {
            toSquare = G1;
          }
        } else if (toSquare == A1) {
          if (track[A1]) {
            fromSquare = A1;
            toSquare = D1;
          } else {
            toSquare = C1;
          }
        } else if (toSquare == H8) {
          if (track[H8]) {
            fromSquare = H8;
            toSquare = F8;
          } else {
            toSquare = G8;
          }
        } else if (toSquare == A8) {
          if (track[A8]) {
            fromSquare = A8;
            toSquare = D8;
          } else {
            toSquare = C8;
          }
        }
      }

      // TODO: Special hack for en-passant capture?

      if (track[toSquare]) {
        // A tracked piece has been captured:
        track[toSquare] = false;
        ntrack--;
        if (ntrack <= 0)
          return false;

      } else if (track[fromSquare]) {
        // A tracked piece is moving:
        track[fromSquare] = false;
        track[toSquare] = true;
        if (plyCount >= minPly) {
          // If not time-on-square mode, and this
          // new target square has not been moved to
          // already by a tracked piece in this game,
          // increase its frequency now:
          if (!timeOnSquareMode && !movedTo[toSquare]) {
            sqFreq[toSquare]++;
          }
          movedTo[toSquare] = true;
        }
      }

      if (timeOnSquareMode && plyCount >= minPly) {
        // Time-on-square mode: find all tracked squares
        // (there are ntrack of them) and increment the
        // frequency of each.
        int nleft = ntrack;
        for (uint i = 0; i < 64; i++) {
          if (track[i]) {
            sqFreq[i]++;
            nleft--;
            // We can stop early when all tracked
            // squares have been found:
            if (nleft <= 0)
              return false;
          }
        }
      }

      return true;
    }); // while (plyCount < maxPly)
  } // foreach game

  progress.report(1, 1);

  // Now return the 64-integer list: if in time-on-square mode,
  // the value for each square is the number of plies when a
  // tracked piece was on it, so halve it to convert to moves:

  for (uint i = 0; i < 64; i++) {
    appendUintElement(ti, timeOnSquareMode ? sqFreq[i] / 2 : sqFreq[i]);
  }
  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_base_duplicates:
//    Finds duplicate games and marks them deleted.
//    A pair of games are considered duplicates if the Event, Site,
//    White, Black, and Round values all match identically, and the
//    Date matches to within 2 days (that is, the same year, the same
//    month, and the days of month differ by 2 at most).
//
//    Furthermore, the moves of one game should, after truncating, be the
//    same as the moves of the other game, for them to be duplicates.

struct gNumListT {
  uint64_t hash;
  uint gNumber;
  bool operator<(const gNumListT &a) const { return hash < a.hash; }
};

struct dupCriteriaT {
  bool exactNames;
  bool sameColors;
  bool sameEvent;
  bool sameSite;
  bool sameRound;
  bool sameResult;
  bool sameYear;
  bool sameMonth;
  bool sameDay;
  bool sameEcoCode;
  bool sameMoves;
};

bool checkDuplicate(scidBaseT *base, const IndexEntry *ie1,
                    const IndexEntry *ie2, dupCriteriaT *cr) {
  if (ie1->GetDeleteFlag() || ie2->GetDeleteFlag()) {
    return false;
  }
  if (cr->sameEvent) {
    if (ie1->GetEvent() != ie2->GetEvent()) {
      return false;
    }
  }
  if (cr->sameSite) {
    if (ie1->GetSite() != ie2->GetSite()) {
      return false;
    }
  }
  if (cr->sameRound) {
    if (ie1->GetRound() != ie2->GetRound()) {
      return false;
    }
  }
  if (cr->sameYear) {
    if (ie1->GetYear() != ie2->GetYear()) {
      return false;
    }
  }
  if (cr->sameMonth) {
    if (ie1->GetMonth() != ie2->GetMonth()) {
      return false;
    }
  }
  if (cr->sameDay) {
    if (ie1->GetDay() != ie2->GetDay()) {
      return false;
    }
  }
  if (cr->sameResult) {
    if (ie1->GetResult() != ie2->GetResult()) {
      return false;
    }
  }
  if (cr->sameEcoCode) {
    ecoStringT a;
    ecoStringT b;
    eco_ToBasicString(ie1->GetEcoCode(), a);
    eco_ToBasicString(ie2->GetEcoCode(), b);
    if (a[0] != b[0] || a[1] != b[1] || a[2] != b[2]) {
      return false;
    }
  }

  // There are a lot of "place-holding" games in some database, that have
  // just one (usually wrong) move and a result, that are then replaced by
  // the full version of the game. Therefore, if we reach here and one
  // of the games (or both) have only one move or no moves, return true
  // as long as they have the same year, site and round:

  if (ie1->GetNumHalfMoves() <= 2 || ie2->GetNumHalfMoves() <= 2) {
    if (ie1->GetYear() == ie2->GetYear() && ie1->GetSite() == ie2->GetSite() &&
        ie1->GetRound() == ie2->GetRound()) {
      return true;
    }
  }

  // Now check that the games contain the same moves, up to the length
  // of the shorter game:

  if (cr->sameMoves) {
    const byte *hpData1 = ie1->GetHomePawnData();
    const byte *hpData2 = ie2->GetHomePawnData();
    if (!hpSig_Prefix(hpData1, hpData2)) {
      return false;
    }
    // Now we have to check the actual moves of the games:
    uint length = std::min(ie1->GetNumHalfMoves(), ie2->GetNumHalfMoves());
    std::string a = base->getGame(ie1).getMoveSAN(0, length);
    std::string b = base->getGame(ie2).getMoveSAN(0, length);
    return (a == b);
  }
  return true;
}

UI_res_t sc_base_duplicates(scidBaseT *dbase, UI_handle_t ti, int argc,
                            const char **argv) {
  dupCriteriaT criteria;
  criteria.exactNames = false;
  criteria.sameColors = true;
  criteria.sameEvent = true;
  criteria.sameSite = true;
  criteria.sameRound = true;
  criteria.sameYear = true;
  criteria.sameMonth = true;
  criteria.sameDay = false;
  criteria.sameResult = false;
  criteria.sameEcoCode = false;
  criteria.sameMoves = true;

  bool skipShortGames = false;
  bool keepAllCommentedGames = true;
  bool keepAllGamesWithVars = true;
  bool setFilterToDups = false;
  bool onlyFilterGames = false;

  // Deletion strategy: delete the shorter game, the game with the
  // smaller game number, or the game with the larger game number.
  enum deleteStrategyT { DELETE_SHORTER, DELETE_OLDER, DELETE_NEWER };
  deleteStrategyT deleteStrategy = DELETE_SHORTER;

  // Parse command options in pairs of arguments:

  const char *options[] = {
      "-players",   "-colors",    "-event",    "-site",       "-round",
      "-year",      "-month",     "-day",      "-result",     "-eco",
      "-moves",     "-skipshort", "-comments", "-variations", "-setfilter",
      "-usefilter", "-delete",    nullptr};
  enum {
    OPT_PLAYERS,
    OPT_COLORS,
    OPT_EVENT,
    OPT_SITE,
    OPT_ROUND,
    OPT_YEAR,
    OPT_MONTH,
    OPT_DAY,
    OPT_RESULT,
    OPT_ECO,
    OPT_MOVES,
    OPT_SKIPSHORT,
    OPT_COMMENTS,
    OPT_VARIATIONS,
    OPT_SETFILTER,
    OPT_USEFILTER,
    OPT_DELETE
  };

  for (int arg = 3; arg < argc; arg += 2) {
    const char *optStr = argv[arg];
    const char *valueStr = argv[arg + 1];
    bool b = strGetBoolean(valueStr);
    int index = strUniqueMatch(optStr, options);
    switch (index) {
    case OPT_PLAYERS:
      criteria.exactNames = b;
      break;
    case OPT_COLORS:
      criteria.sameColors = b;
      break;
    case OPT_EVENT:
      criteria.sameEvent = b;
      break;
    case OPT_SITE:
      criteria.sameSite = b;
      break;
    case OPT_ROUND:
      criteria.sameRound = b;
      break;
    case OPT_YEAR:
      criteria.sameYear = b;
      break;
    case OPT_MONTH:
      criteria.sameMonth = b;
      break;
    case OPT_DAY:
      criteria.sameDay = b;
      break;
    case OPT_RESULT:
      criteria.sameResult = b;
      break;
    case OPT_ECO:
      criteria.sameEcoCode = b;
      break;
    case OPT_MOVES:
      criteria.sameMoves = b;
      break;
    case OPT_SKIPSHORT:
      skipShortGames = b;
      break;
    case OPT_COMMENTS:
      keepAllCommentedGames = b;
      break;
    case OPT_VARIATIONS:
      keepAllGamesWithVars = b;
      break;
    case OPT_SETFILTER:
      setFilterToDups = b;
      break;
    case OPT_USEFILTER:
      onlyFilterGames = b;
      break;
    case OPT_DELETE:
      if (dbase->isReadOnly())
        return UI_Result(ti, ERROR_FileReadOnly);
      if (strIsCasePrefix(valueStr, "shorter")) {
        deleteStrategy = DELETE_SHORTER;
      } else if (strIsCasePrefix(valueStr, "older")) {
        deleteStrategy = DELETE_OLDER;
      } else if (strIsCasePrefix(valueStr, "newer")) {
        deleteStrategy = DELETE_NEWER;
      } else {
        return UI_Result(ti, ERROR_BadArg, "Invalid option.");
      }
      break;
    default:
      return UI_Result(ti, ERROR_BadArg, "Invalid option.");
    }
  }
  const gamenumT numGames = dbase->numGames();

  // Setup duplicates array:
  auto duplicates = std::make_unique<gamenumT[]>(numGames);

  // We use a hashtable to limit duplicate game comparisons; each game
  // is only compared to others that hash to the same value.
  // The hash incorporates White+Black players, and optionally Event, Site,
  // and Year when those criteria are required to match — this dramatically
  // reduces the size of comparison buckets for prolific players.
  std::vector<gNumListT> hash(numGames);
  size_t n_hash = 0;
  const std::vector<uint32_t> &hashMap =
      (criteria.exactNames)
          ? std::vector<uint32_t>()
          : dbase->getNameBase()->generateHashMap(NAME_PLAYER);
  for (gamenumT i = 0; i < numGames; i++) {
    const IndexEntry *ie = dbase->getIndexEntry(i);
    if (!ie->GetDeleteFlag() /* &&  !ie->GetStartFlag() */
        && (!skipShortGames || ie->GetNumHalfMoves() >= 10) &&
        (!onlyFilterGames || dbase->dbFilter->Get(i) > 0)) {

      uint32_t wh = ie->GetWhite();
      uint32_t bl = ie->GetBlack();
      if (!criteria.exactNames) {
        wh = hashMap[wh];
        bl = hashMap[bl];
      }
      if (!criteria.sameColors && bl > wh) {
        std::swap(wh, bl);
      }
      uint64_t h = (uint64_t(wh) << 32) | bl;

      // Mix in additional fields when they are required to match.
      // Using distinct multipliers avoids systematic cancellation.
      if (criteria.sameEvent)
        h ^= uint64_t(ie->GetEvent()) * 0x9e3779b97f4a7c15ULL;
      if (criteria.sameSite)
        h ^= uint64_t(ie->GetSite()) * 0xbf58476d1ce4e5b9ULL;
      if (criteria.sameYear)
        h ^= uint64_t(ie->GetYear()) * 0x94d049bb133111ebULL;

      gNumListT *node = &(hash[n_hash++]);
      node->hash = h;
      node->gNumber = i;
    }
  }
  hash.resize(n_hash);
  std::sort(hash.begin(), hash.end());

  Filter tmp_filter(numGames);
  HFilter filter =
      setFilterToDups ? dbase->getFilter("dbfilter") : HFilter(&tmp_filter);
  filter.clear();
  Progress progress = UI_CreateProgress(ti);
  // Now check same-hash games for duplicates:
  for (size_t i = 0; i < n_hash; i++) {
    if ((i % 1024) == 0) {
      if (!progress.report(i, numGames))
        break;
    }
    const gNumListT &head = hash[i];
    const IndexEntry *ieHead = dbase->getIndexEntry(head.gNumber);

    for (size_t comp = i + 1; comp < n_hash; comp++) {
      const gNumListT &compare = hash[comp];
      if (compare.hash != head.hash)
        break;

      const IndexEntry *ieComp = dbase->getIndexEntry(compare.gNumber);

      if (checkDuplicate(dbase, ieHead, ieComp, &criteria)) {
        duplicates[head.gNumber] = compare.gNumber + 1;
        duplicates[compare.gNumber] = head.gNumber + 1;

        auto isImmune = [&](const IndexEntry *ie) {
          if (keepAllCommentedGames && ie->GetCommentsFlag())
            return true;
          return keepAllGamesWithVars && ie->GetVariationsFlag();
        };

        // Decide which game should get deleted:
        bool deleteHead = false;
        if (deleteStrategy == DELETE_OLDER) {
          deleteHead = (head.gNumber < compare.gNumber);
        } else if (deleteStrategy == DELETE_NEWER) {
          deleteHead = (head.gNumber > compare.gNumber);
        } else {
          ASSERT(deleteStrategy == DELETE_SHORTER);
          uint a = ieHead->GetNumHalfMoves();
          uint b = ieComp->GetNumHalfMoves();
          deleteHead = (a <= b);
          if (a == b && isImmune(ieHead))
            deleteHead = false;
        }

        gamenumT gnumDelete = compare.gNumber;
        const IndexEntry *ieDelete = ieComp;
        if (deleteHead) {
          gnumDelete = head.gNumber;
          ieDelete = ieHead;
        }
        // Delete whichever game is to be deleted:
        if (!isImmune(ieDelete)) {
          filter->set(gnumDelete, 1);
        }
      }
    }
  }
  auto [err, nDel] = dbase->transformIndex(filter, {}, [](IndexEntry &ie) {
    ie.SetDeleteFlag(true);
    return true;
  });
  dbase->setDuplicates(std::move(duplicates));
  progress.report(1, 1);
  return (err == OK) ? UI_Result(ti, OK, nDel) : UI_Result(ti, err);
}

//////////////////////////////////////////////////////////////////////
/// CLIPBASE functions
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_clipbase:
//    Game clipbase functions.
//    Copies a game to, or pastes from, the clipbase database.
int sc_clipbase(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  auto clipbase = DBasePool::getBase(DBasePool::getClipBase());
  ASSERT(clipbase);

  static const char *options[] = {"clear", "paste", nullptr};
  enum { CLIP_CLEAR, CLIP_PASTE };
  int index = -1;

  if (argc > 1) {
    index = strUniqueMatch(argv[1], options);
  }

  switch (index) {
  case CLIP_CLEAR:
    if (clipbase->isBusy()) {
      return UI_Result(ti, ERROR_BadArg,
                       "Cannot clear the clipbase while a tree operation is "
                       "running.");
    }
    clipbase->Close();
    DBasePool::clearClipBase();
    break;

  case CLIP_PASTE: // Paste the active clipbase game
    if (db != clipbase) {
      delete db->game;
      db->game = clipbase->game->clone();
      db->gameNumber = -1;
      db->gameAltered = true;
    }
    break;

  default:
    return InvalidCommand(ti, "sc_clipbase", options);
  }

  return UI_Result(ti, OK);
}

//////////////////////////////////////////////////////////////////////
/// ECO Classification functions

// ecoTranslateT:
//    Structure for a linked list of ECO opening name translations.
//
struct ecoTranslateT {
  char language;
  char *from;
  char *to;
  ecoTranslateT *next;
};

static ecoTranslateT *ecoTranslations = nullptr;
void translateECO(Tcl_Interp *ti, const char *strFrom, DString *dstrTo);

int sc_eco(ClientData cd, Tcl_Interp *ti, int argc, const char **argv) {
  int index = -1;
  static const char *options[] = {"base",    "game",      "read", "reset",
                                  "summary", "translate", nullptr};
  enum { ECO_BASE, ECO_GAME, ECO_READ, ECO_RESET, ECO_SUMMARY, ECO_TRANSLATE };

  if (argc > 1) {
    index = strUniqueMatch(argv[1], options);
  }

  switch (index) {
  case ECO_BASE:
    return sc_eco_base(cd, ti, argc, argv);

  case ECO_GAME:
    return sc_eco_game(cd, ti, argc, argv);

  case ECO_READ:
    return sc_eco_read(cd, ti, argc, argv);

  case ECO_RESET:
    if (ecoBook) {
      ecoBook = nullptr;
    }
    break;

  case ECO_SUMMARY:
    return sc_eco_summary(cd, ti, argc, argv);

  case ECO_TRANSLATE:
    return sc_eco_translate(cd, ti, argc, argv);

  default:
    return InvalidCommand(ti, "sc_eco", options);
  }

  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_eco_base:
//    Reclassifies all games in the current base by ECO code.
//
//    The first parameter indicates if all games (not only those
//    with no existing ECO code) should be classified.
//       "0" or "nocode": only games with no ECO code.
//       "1" or "all": classify all games.
//       "date:yyyy.mm.dd": only games since date.
//    The second boolean parameter indicates if Scid-specific ECO
//    extensions (e.g. "B12j" instead of just "B12") should be used.
//
//    If the database is read-only, games can still be classified but
//    the results will not be stored to the database file.
int sc_eco_base(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  if (argc != 4) {
    return errorResult(ti,
                       "Usage: sc_eco base <bool:all_games> <bool:extensions>");
  }
  if (!ecoBook) {
    return errorResult(ti, "No ECO Book is loaded.");
  }
  if (!db->inUse)
    return errorResult(ti, ERROR_FileNotOpen);

  int option = -1;
  enum { ECO_NOCODE, ECO_ALL, ECO_DATE, ECO_FILTER };

  switch (argv[2][0]) {
  case '0':
  case 'n':
    option = ECO_NOCODE;
    break;
  case 'd':
    option = ECO_DATE;
    break;
  case 'f':
    option = ECO_FILTER;
    break;
  default:
    option = ECO_ALL;
    break;
  }

  bool extendedCodes = strGetBoolean(argv[3]);
  dateT startDate = ZERO_DATE;
  if (option == ECO_DATE) {
    startDate = date_EncodeFromString(&(argv[2][5]));
  }

  scidBaseT &dbase = *db;

  // Collect the list of game numbers to classify (respecting the filter).
  std::string filterName =
      (option == ECO_FILTER) ? "dbfilter" : dbase.newFilter();
  auto hf = dbase.getFilter(filterName);

  std::vector<gamenumT> gameNums;
  gameNums.reserve(hf->size());
  for (auto gnum : hf)
    gameNums.push_back(gnum);

  if (option != ECO_FILTER)
    dbase.deleteFilter(filterName.c_str());

  const gamenumT total = static_cast<gamenumT>(gameNums.size());
  if (total == 0)
    return UI_Result(ti, OK, 0);

  // Sentinel meaning "game not processed / no change needed".
  // ecoT is uint16_t; 0xFFFF is not a valid ECO code.
  constexpr ecoT kNoChange = static_cast<ecoT>(0xFFFF);

  // Pre-compute ECO codes in parallel.
  // Each worker thread uses its own Game object (Game is not thread-safe).
  // PBook::findECO is read-only on an unordered_multimap → concurrent reads OK.
  // scidBaseT::getGame() uses mmap → concurrent reads OK.
  const unsigned nThreads =
      std::max(1u, std::min(std::thread::hardware_concurrency(), 8u));
  const gamenumT chunkSize = (total + nThreads - 1) / nThreads;

  // results[i] == kNoChange → no update needed for gameNums[i].
  // results[i] == some ECO  → set that ECO code for gameNums[i].
  std::vector<ecoT> results(total, kNoChange);

  auto classify_chunk = [&](gamenumT begin, gamenumT end) {
    Game g; // Per-thread Game object
    for (gamenumT i = begin; i < end; ++i) {
      const gamenumT gnum = gameNums[i];
      const IndexEntry *ie = dbase.getIndexEntry(gnum);

      if (ie->GetLength() == 0)
        continue;
      if (option == ECO_NOCODE && ie->GetEcoCode() != 0)
        continue;
      if (option == ECO_DATE && ie->GetDate() < startDate)
        continue;

      auto bbuf = dbase.getGame(*ie);
      if (g.DecodeSkipTags(&bbuf) != OK)
        continue;

      ecoT ecoCode = ECO_None;
      for (;;) {
        auto pos = g.GetCurrentPos();
        if (pos->TotalMaterial() < ecoBook->FewestPieces())
          break;

        const auto eco = ecoBook->findECO(pos);
        if (eco != ECO_None)
          ecoCode = eco;

        simpleMoveT sm;
        if (g.DecodeNextMove(&bbuf, sm) != OK)
          break;

        g.GetCurrentPos()->DoSimpleMove(sm);
      }

      if (!extendedCodes)
        ecoCode = eco_BasicCode(ecoCode);

      // Record only if the computed code differs from what is stored.
      if (ie->GetEcoCode() != ecoCode)
        results[i] = ecoCode;
    }
  };

  // Launch worker futures (all but the last chunk).
  std::vector<std::future<void>> futures;
  futures.reserve(nThreads - 1);
  for (unsigned t = 0; t + 1 < nThreads; ++t) {
    const gamenumT begin = t * chunkSize;
    const gamenumT end = std::min(begin + chunkSize, total);
    if (begin >= total)
      break;
    futures.push_back(
        std::async(std::launch::async, classify_chunk, begin, end));
  }
  // Process the last chunk on the calling thread while workers run.
  {
    const gamenumT begin = (nThreads - 1) * chunkSize;
    if (begin < total)
      classify_chunk(begin, total);
  }
  for (auto &f : futures)
    f.get();

  // Build sorted (gnum, new_eco) pairs for the games that need updating.
  // gameNums is in ascending order (HFilter iterates in gnum order), so
  // changes will also be in ascending order — matching transformIndex_ order.
  std::vector<std::pair<gamenumT, ecoT>> changes;
  changes.reserve(total / 4);
  for (gamenumT i = 0; i < total; ++i) {
    if (results[i] != kNoChange)
      changes.emplace_back(gameNums[i], results[i]);
  }

  if (changes.empty())
    return UI_Result(ti, OK, 0);

  // Build a filter containing only the games that need updating, then apply
  // the pre-computed ECO codes serially via transformIndex.
  // The lambda uses a positional counter: transformIndex_ iterates in
  // ascending gnum order over the filter, which matches the order of changes.
  std::string applyFilterName = dbase.newFilter();
  auto applyHf = dbase.getFilter(applyFilterName);
  applyHf->clear();
  for (const auto &[gnum, eco] : changes)
    applyHf->set(gnum, 1);

  size_t changeIdx = 0;
  auto entry_op = [&](IndexEntry &ie) -> bool {
    ie.SetEcoCode(changes[changeIdx++].second);
    return true;
  };

  auto res = dbase.transformIndex(applyHf, UI_CreateProgress(ti), entry_op);
  dbase.deleteFilter(applyFilterName.c_str());
  return UI_Result(ti, res.first, res.second);
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_eco_game:
//    Returns ECO code for the current game. If the optional
//    parameter <ply> is passed, it returns the ply depth of the
//    deepest match instead of the ECO code.
int sc_eco_game(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  uint returnPly = 0;
  if (argc > 2) {
    if (argc == 3 && strIsPrefix(argv[2], "ply")) {
      returnPly = 1;
    } else {
      return errorResult(ti, "Usage: sc_game eco [ply]");
    }
  }
  if (!ecoBook) {
    return TCL_OK;
  }

  auto location = db->game->currentLocation();
  db->game->MoveToEnd();
  ecoT ecoCode = ECO_None;
  do {
    ecoCode = ecoBook->findECO(db->game->GetCurrentPos());
  } while (ecoCode == ECO_None && db->game->MoveBackup() == OK);

  auto ply = db->game->GetCurrentPly();
  db->game->restoreLocation(location);

  if (ecoCode == ECO_None)
    return UI_Result(ti, OK);

  if (returnPly)
    return UI_Result(ti, OK, ply);

  ecoStringT extEco;
  eco_ToExtendedString(ecoCode, extEco);
  return UI_Result(ti, OK, extEco);
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_eco_read:
//    Reads a book file for ECO classification.
//    Returns the book size (number of positions).
int sc_eco_read(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  if (argc < 3) {
    return TCL_OK;
  }
  ecoBook = nullptr;
  auto book = PBook::ReadEcoFile(argv[2]);
  if (book.first != OK) {
    if (book.first == ERROR_FileOpen) {
      Tcl_AppendResult(ti, "Unable to open the ECO file:\n", argv[2], nullptr);
    } else {
      Tcl_AppendResult(ti, "Unable to load the ECO file:\n", argv[2], nullptr);
    }
    return book.first;
  }
  ecoBook = std::move(book.second);
  return UI_Result(ti, OK, ecoBook->Size());
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_eco_summary:
//    Returns a listing of positions for the specified ECO prefix,
//    in plain text or color (Scid hypertext) format.
int sc_eco_summary(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  bool color = true;
  if (argc != 3 && argc != 4) {
    return errorResult(ti, "Usage: sc_eco summary <ECO-prefix> [<bool:color>]");
  }
  if (argc == 4) {
    color = strGetBoolean(argv[3]);
  }
  if (!ecoBook) {
    return TCL_OK;
  }
  DString *dstr = new DString;
  DString *temp = new DString;
  bool inMoveList = false;
  translateECO(ti, ecoBook->EcoSummary(argv[2]).c_str(), dstr);
  if (color) {
    DString *oldstr = dstr;
    dstr = new DString;
    const char *s = oldstr->Data();
    while (*s) {
      char ch = *s;
      switch (ch) {
      case '[':
        dstr->Append("<tab>");
        dstr->AddChar(ch);
        break;
      case ']':
        dstr->AddChar(ch);
        dstr->Append("<blue><run importMoveList {");
        inMoveList = true;
        temp->Clear();
        break;
      case '\n':
        if (inMoveList) {
          dstr->Append("}>", temp->Data());
          inMoveList = false;
        }
        dstr->Append("</run></blue></tab><br>");
        break;
      default:
        dstr->AddChar(ch);
        if (inMoveList) {
          temp->AddChar(transPiecesChar(ch));
        } //{ temp->AddChar (ch); }
      }
      s++;
    }
    delete oldstr;
  }
  Tcl_AppendResult(ti, dstr->Data(), nullptr);
  delete temp;
  delete dstr;
  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_eco_translate:
//    Adds a new ECO openings phrase translation.
int sc_eco_translate(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  if (argc != 5) {
    return errorResult(ti, "Usage: sc_eco translate <lang> <from> <to>");
  }

  ecoTranslateT *trans = new ecoTranslateT;
  trans->next = ecoTranslations;
  trans->language = argv[2][0];
  trans->from = strDuplicate(argv[3]);
  trans->to = strDuplicate(argv[4]);
  ecoTranslations = trans;
  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// translateECO:
//    Translates an ECO opening name into the current language.
//
void translateECO(Tcl_Interp *ti, const char *strFrom, DString *dstrTo) {
  ecoTranslateT *trans = ecoTranslations;
  dstrTo->Clear();
  dstrTo->Append(strFrom);
  const char *language = Tcl_GetVar(ti, "language", TCL_GLOBAL_ONLY);
  if (language == nullptr) {
    return;
  }
  char lang = language[0];
  while (trans != nullptr) {
    if (trans->language == lang && strContains(dstrTo->Data(), trans->from)) {
      // Translate this phrase in the string:
      char *temp = strDuplicate(dstrTo->Data());
      dstrTo->Clear();
      char *in = temp;
      while (*in != 0) {
        if (strIsPrefix(trans->from, in)) {
          dstrTo->Append(trans->to);
          in += strLength(trans->from);
        } else {
          dstrTo->AddChar(*in);
          in++;
        }
      }
      delete[] temp;
    }
    trans = trans->next;
  }
}

//////////////////////////////////////////////////////////////////////
///  FILTER functions
namespace {

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_filter_freq:
//    Returns a list showing how many filter games,
//    and how many total database games, meet the specified
//    date or mean rating range criteria, plus a breakdown of
//    the results of the filtered games.
//    Usage:
//        sc_filter freq baseId filterName date <startdate> [<endDate>]
//    or  sc_filter freq baseId filterName elo <lowerMeanElo> [<upperMeanElo>]
// Klimmek: or sc_filter freq baseId filterName moves <lowerhalfMove>
// <higherhalfMove>
//         add mode to count games with specified movenumber
//    where the final parameter defaults to the maximum allowed
//    date or Elo rating.
//    Note for rating queries: only the rating values in the game
//    are used; estimates from other games or the spelling file
//    will be ignored. Also, if one player has an Elo rating but
//    the other does not, the other rating will be assumed to be
//    same as the nonzero rating, up to a maximum of 2200.
//
//    The returned Tcl list contains:
//        filteredCount  - games in the filter within the range
//        allCount       - all DB games within the range
//        filteredWhite  - filtered games with result 1-0
//        filteredBlack  - filtered games with result 0-1
//        filteredDraw   - filtered games with result 1/2-1/2
//    The trailing result counters are appended unconditionally; existing
//    callers that use only lindex 0/1 are unaffected.
int sc_filter_freq(scidBaseT *dbase, const HFilter &filter, Tcl_Interp *ti,
                   int argc, const char **argv) {
  const char *usage = "Usage: sc_filter freq baseId filterName date|elo|move "
                      "<startDate|minElo|lowerhalfMove> "
                      "[<endDate|maxElo|higherhalfMove>] [GuessElo]";

  bool eloMode = false;
  bool moveMode = false;
  bool guessElo = true;
  const char *options[] = {"date", "elo", "move", nullptr};
  enum { OPT_DATE, OPT_ELO, OPT_MOVE };
  int option = -1;

  if (argc >= 6 && argc <= 8) {
    option = strUniqueMatch(argv[4], options);
  }
  switch (option) {
  case OPT_DATE:
    eloMode = false;
    break;
  case OPT_ELO:
    eloMode = true;
    break;
  case OPT_MOVE:
    moveMode = true;
    break;
  default:
    return errorResult(ti, usage);
  }

  dateT startDate = date_EncodeFromString(argv[5]);
  dateT endDate = DATE_MAKE(YEAR_MAX, 12, 31);
  uint minElo = strGetUnsigned(argv[5]);
  uint maxElo = MAX_ELO;
  uint maxMove, minMove;

  minMove = minElo;
  maxMove = minMove + 1;
  if (argc >= 7) {
    endDate = date_EncodeFromString(argv[6]);
    maxMove = maxElo = strGetUnsigned(argv[6]);
  }
  if (argc == 8) {
    guessElo = strGetUnsigned(argv[7]);
  }
  if (guessElo) {
    // Double min/max Elos to avoid halving every mean Elo:
    minElo = minElo + minElo;
    maxElo = maxElo + maxElo + 1;
  }
  // Calculate frequencies in the specified date or rating range:
  uint filteredCount = 0;
  uint allCount = 0;
  uint filteredWhite = 0;
  uint filteredBlack = 0;
  uint filteredDraw = 0;

  // Helper lambda to record a game that is inside the requested range.
  // Tallies the totals and, if the game is in the filter, the per-result
  // breakdown used by graphs that compare wins vs losses.
  auto recordGame = [&](const IndexEntry *ie, uint gnum) {
    allCount++;
    if (filter.get(gnum) != 0) {
      filteredCount++;
      switch (ie->GetResult()) {
      case RESULT_White:
        filteredWhite++;
        break;
      case RESULT_Black:
        filteredBlack++;
        break;
      case RESULT_Draw:
        filteredDraw++;
        break;
      default:
        break;
      }
    }
  };

  if (eloMode) {
    for (uint gnum = 0, n = dbase->numGames(); gnum < n; gnum++) {
      const IndexEntry *ie = dbase->getIndexEntry(gnum);
      if (guessElo) {
        uint wElo = ie->GetWhiteElo();
        uint bElo = ie->GetBlackElo();
        uint bothElo = wElo + bElo;
        if (wElo == 0 && bElo != 0) {
          bothElo += (bElo > 2200 ? 2200 : bElo);
        } else if (bElo == 0 && wElo != 0) {
          bothElo += (wElo > 2200 ? 2200 : wElo);
        }
        if (bothElo >= minElo && bothElo <= maxElo) {
          recordGame(ie, gnum);
        }
      } else {
        // Klimmek: if lowest Elo in the Range: count them
        uint mini = ie->GetWhiteElo();
        if (mini > ie->GetBlackElo())
          mini = ie->GetBlackElo();
        if (mini < minElo || mini >= maxElo)
          continue;
        recordGame(ie, gnum);
      }
    }
  } else if (moveMode) {
    // Klimmek: count games with x Moves minMove=NumberHalfmove and maxMove
    // Numberhalfmove+1
    for (uint gnum = 0, n = dbase->numGames(); gnum < n; gnum++) {
      const IndexEntry *ie = dbase->getIndexEntry(gnum);
      uint move = ie->GetNumHalfMoves();
      if (move >= minMove && move <= maxMove) {
        recordGame(ie, gnum);
      }
    }
  } else { // datemode
    for (uint gnum = 0, n = dbase->numGames(); gnum < n; gnum++) {
      const IndexEntry *ie = dbase->getIndexEntry(gnum);
      dateT date = ie->GetDate();
      if (date >= startDate && date <= endDate) {
        recordGame(ie, gnum);
      }
    }
  }
  appendUintElement(ti, filteredCount);
  appendUintElement(ti, allCount);
  appendUintElement(ti, filteredWhite);
  appendUintElement(ti, filteredBlack);
  appendUintElement(ti, filteredDraw);
  return TCL_OK;
}

// TODO:
// This functions do not works because they do not specify the base, the filter
// and the sort criteria So for the moment we assume base=db, filter=dbFilter
// and sort=N+

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_filter_first:
//    Returns the game number of the first game in the filter,
//    or 0 if the filter is empty.
int sc_filter_first(ClientData, Tcl_Interp *ti, int, const char **) {
  for (uint gnum = 0; gnum < db->numGames(); gnum++) {
    if (db->dbFilter->Get(gnum) == 0)
      continue;
    return setUintResult(ti, gnum + 1);
  }
  return setUintResult(ti, 0);
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_filter_last:
//    Returns the game number of the last game in the filter,
//    or 0 if the filter is empty.
int sc_filter_last(ClientData, Tcl_Interp *ti, int, const char **) {
  long gnum = db->numGames();
  for (gnum--; gnum >= 0; gnum--) {
    if (db->dbFilter->Get(gnum) == 0)
      continue;
    return setUintResult(ti, gnum + 1);
  }
  return setUintResult(ti, 0);
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_filter_next:
//    Returns number of next game in the filter.
int sc_filter_next(ClientData, Tcl_Interp *ti, int, const char **) {
  if (db->inUse) {
    uint nextNumber = db->gameNumber + 1;
    while (nextNumber < db->numGames()) {
      if (db->dbFilter->Get(nextNumber) > 0) {
        return setUintResult(ti, nextNumber + 1);
      }
      nextNumber++;
    }
  }
  return setUintResult(ti, 0);
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_filter_prev:
//    Returns number of previous game in the filter.
int sc_filter_prev(ClientData, Tcl_Interp *ti, int, const char **) {
  if (db->inUse) {
    int prevNumber = db->gameNumber - 1;
    while (prevNumber >= 0) {
      if (db->dbFilter->Get(prevNumber) > 0) {
        return setIntResult(ti, prevNumber + 1);
      }
      prevNumber--;
    }
  }
  return setUintResult(ti, 0);
}

// END TODO

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_filter_stats:
//    Returns statistics about the filter.
int sc_filter_stats(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  enum { STATS_ALL, STATS_ELO, STATS_YEAR };

  if (argc < 2 || argc > 5) {
    return errorResult(ti,
                       "Usage: sc_filter stats [all | elo <xx> | year <xx>]");
  }
  int statType = STATS_ALL;
  uint min = 0;
  uint max = 0;
  uint inv_max = 0;
  if (argc > 2) {
    if (argv[2][0] == 'e') {
      statType = STATS_ELO;
    }
    if (argv[2][0] == 'y') {
      statType = STATS_YEAR;
    }
  }
  if (statType == STATS_ELO || statType == STATS_YEAR) {
    if (argc < 4) {
      return errorResult(ti, "Incorrect number of parameters.");
    }
    min = strGetUnsigned(argv[3]);
    max = strGetUnsigned(argv[4]);
    // Klimmek: +10000 workaround to trigger max elo in filter function
    if (max > 10000) {
      max -= 10000;
      inv_max = 1;
    }
  }
  uint results[4] = {0, 0, 0, 0};
  uint total = 0;
  const HFilter filter = db->getFilter("dbfilter");
  for (uint i = 0, n = db->numGames(); i < n; i++) {
    const IndexEntry *ie = db->getIndexEntry(i);
    if (filter.get(i)) {
      if (max == 0) { // Old Statistic :
        if (statType == STATS_ELO &&
            (ie->GetWhiteElo() < min || ie->GetBlackElo() < min)) {
          continue;
        }
        if (statType == STATS_YEAR && date_GetYear(ie->GetDate()) < min) {
          continue;
        }
      } else { // Klimmek:  new statistic: evaluation in intervals
        // count all games where player with highest Elo is in the specific
        // range
        if (statType == STATS_ELO) {
          if (inv_max) {
            uint maxi = ie->GetWhiteElo();
            if (maxi < ie->GetBlackElo())
              maxi = ie->GetBlackElo();
            if (maxi < min || maxi >= max)
              continue;
          } else {
            // count all games where player with lowest Elo is in the specific
            // range
            uint mini = ie->GetWhiteElo();
            if (mini > ie->GetBlackElo())
              mini = ie->GetBlackElo();
            if (mini < min || mini >= max)
              continue;
          }
        }
        if (statType == STATS_YEAR && (date_GetYear(ie->GetDate()) < min ||
                                       date_GetYear(ie->GetDate()) >= max)) {
          continue;
        }
      }
      results[ie->GetResult()]++;
      total++;
    }
  }
  char temp[80];
  uint percentScore =
      results[RESULT_White] * 2 + results[RESULT_Draw] + results[RESULT_None];
  percentScore = total ? percentScore * 500 / total : 0;
  sprintf(temp, "%7u %7u %7u %7u   %3u%c%u%%", total, results[RESULT_White],
          results[RESULT_Draw], results[RESULT_Black], percentScore / 10,
          decimalPointChar, percentScore % 10);
  Tcl_AppendResult(ti, temp, nullptr);
  return TCL_OK;
}

} // namespace

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_filter: filter commands.  Valid minor commands:
//    count:     returns the number of games in the filter.
//    reset:     resets the filter so all games are included.
//    remove:    removes game number <x> from the filter.
//    stats:     prints filter statistics.
int sc_filter_old(ClientData cd, Tcl_Interp *ti, int argc, const char **argv) {
  int index = -1;
  static const char *options[] = {
      "count",    "first", "frequency", "last",    "negate",    "next",
      "previous", "stats", "search",    "release", "treestats", "export",
      "copy",     "and",   "or",        "new",     nullptr};
  enum {
    FILTER_COUNT,
    FILTER_FIRST,
    FILTER_FREQ,
    FILTER_LAST,
    FILTER_NEGATE,
    FILTER_NEXT,
    FILTER_PREV,
    FILTER_STATS,
    FILTER_SEARCH,
    FILTER_RELEASE,
    FILTER_TREESTATS,
    FILTER_EXPORT,
    FILTER_COPY,
    FILTER_AND,
    FILTER_OR,
    FILTER_NEW
  };

  if (argc > 1) {
    index = strUniqueMatch(argv[1], options);
  }

  switch (index) {
  case FILTER_COUNT:
    if (argc == 2) {
      size_t res = db->getFilter("dbfilter")->size();
      return UI_Result(ti, OK, res);
    }
    break;

  case FILTER_NEW:
    if (argc == 3) {
      if (auto dbase = DBasePool::getBase(strGetUnsigned(argv[2])))
        return UI_Result(ti, OK, dbase->newFilter());

      return UI_Result(ti, ERROR_BadArg, "sc_filter: invalid baseId");
    }
    return UI_Result(ti, ERROR_BadArg, "Usage: sc_filter new baseId");

  case FILTER_FIRST:
    return sc_filter_first(cd, ti, argc, argv);

  case FILTER_LAST:
    return sc_filter_last(cd, ti, argc, argv);

  case FILTER_NEXT:
    return sc_filter_next(cd, ti, argc, argv);

  case FILTER_PREV:
    return sc_filter_prev(cd, ti, argc, argv);

  case FILTER_STATS:
    return sc_filter_stats(cd, ti, argc, argv);
  }

  if (argc < 4)
    return errorResult(ti, "Usage: sc_filter <cmd> baseId filterName");
  auto dbase = DBasePool::getBase(strGetUnsigned(argv[2]));
  if (dbase == nullptr)
    return errorResult(ti, "sc_filter: invalid baseId");
  HFilter filter = dbase->getFilter(argv[3]);
  if (filter == 0)
    return errorResult(ti, "sc_filter: invalid filterName");
  switch (index) {
  case FILTER_AND:
    if (argc == 5) {
      const HFilter f = dbase->getFilter(argv[4]);
      if (f != 0) {
        filter.andWith(f);
        return UI_Result(ti, OK);
      }
    }
    return errorResult(ti, "Usage: sc_filter and baseId filterName filterAnd");

  case FILTER_OR:
    if (argc == 5) {
      const HFilter f = dbase->getFilter(argv[4]);
      if (f != 0) {
        filter.orWith(f);
        return UI_Result(ti, OK);
      }
    }
    return errorResult(ti, "Usage: sc_filter or baseId filterName filterOr");

  case FILTER_COPY:
    if (argc == 5) {
      const HFilter f = dbase->getFilter(argv[4]);
      if (f != 0) {
        filter.copyFrom(f);
        return UI_Result(ti, OK);
      }
    }
    return errorResult(ti, "Usage: sc_filter copy baseId filterTo filterFrom");

  case FILTER_FREQ:
    return sc_filter_freq(dbase, filter, ti, argc, argv);

  case FILTER_NEGATE:
    filter.negateAll();
    return UI_Result(ti, OK);

  case FILTER_COUNT:
    return UI_Result(ti, OK, filter->size());

  case FILTER_RELEASE:
    dbase->deleteFilter(argv[3]);
    return TCL_OK;

  case FILTER_SEARCH:
    if (argc >= 5) {
      std::string_view subcmd = argv[4];
      if (subcmd == "header")
        return sc_search_header(cd, ti, dbase, filter, argc - 3, argv + 3);

      if (subcmd == "moves")
        return sc_search_moves(ti, dbase, filter, argc - 4, argv + 4);

      // sc_filter search baseId filter {cql|material|comments} ...
      // These three take no base or filter of their own: the dispatcher
      // supplies both, so any caller can run them against any open database.
      if (subcmd == "cql")
        return sc_search_cql(ti, dbase, filter, argc - 3, argv + 3, false);

      if (subcmd == "material")
        return sc_search_material(ti, dbase, filter, argc - 3, argv + 3);

      if (subcmd == "comments")
        return sc_search_comments(ti, dbase, filter, argc - 3, argv + 3);

      if (subcmd == "board") {
        if (argc == 5 || argc == 6) {
          // sc_filter search baseId filterTo board [filterFrom]
          bool useCache = (argc == 5);

          auto const &pos = *db->game->GetCurrentPos();
          const auto t0 = std::chrono::steady_clock::now();
          const bool cacheHit =
              useCache &&
              dbase->treeCache.cacheRestore(pos, *dbase->treeFilter);
          if (!cacheHit) {
            if (!SearchPos(pos).setFilter(*dbase, filter,
                                          UI_CreateProgress(ti)))
              return UI_Result(ti, ERROR_UserCancel);

            if (useCache)
              dbase->treeCache.cacheAdd(pos, *dbase->treeFilter);
          }
          dbase->treeTiming.search_ms =
              std::chrono::duration_cast<std::chrono::milliseconds>(
                  std::chrono::steady_clock::now() - t0)
                  .count();
          dbase->treeTiming.search_cache_hit = cacheHit;

          return UI_Result(ti, OK);
        }

        if (argc == 10 || argc == 11) {
          // A board search from a search window names the position it was made
          // on, so replaying the step searches that position and not whatever
          // the main window shows by then. Without it, the current position.
          const bool withFen = (argc == 11);
          const char *args[7] = {argv[3], argv[4],
                                 withFen ? argv[10] : argv[9],
                                 argv[5], argv[6], argv[7],
                                 withFen ? argv[8] : nullptr};
          return sc_search_board(ti, dbase, filter, withFen ? 7 : 6, args);
        }
      }
    }
    return errorResult(
        ti,
        "Usage: sc_filter search baseId filterName "
        "<header|moves|board|cql|material|comments> [args]");

  case FILTER_TREESTATS: {
    const auto stats = dbase->getTreeStat(filter);
    UI_List res(stats.size());
    UI_List ginfo(9);
    for (auto const &node : stats) {
      ginfo.clear();
      ginfo.push_back(!node.moves.empty() && node.moves[0]
                          ? node.moves[0].getSAN()
                          : "[end]");
      ginfo.push_back(node.freq[0]);
      ginfo.push_back(node.freq[RESULT_White]);
      ginfo.push_back(node.freq[RESULT_Draw]);
      ginfo.push_back(node.freq[RESULT_Black]);
      ginfo.push_back(node.avgElo());
      ginfo.push_back(node.eloPerformance());
      ginfo.push_back(node.eloCount);
      ginfo.push_back(!node.moves.empty() && node.moves[0]
                          ? (node.moves[0].getColor() == WHITE ? "W" : "B")
                          : "?");
      res.push_back(ginfo);
    }
    return UI_Result(ti, OK, res);
  }

  case FILTER_EXPORT:
    if (argc >= 7 && argc <= 9) {
      auto exportFile = fopenUtf8(argv[5], "wb");
      if (exportFile == nullptr)
        return errorResult(ti, "Error opening file for exporting games.");
      auto old_language = language;
      Game g;
      g.SetPgnFormat(PGN_FORMAT_Plain);
      g.ResetPgnStyle(Game::DefaultPgnStyle());
      language = 0;
      if (argc > 7)
        fprintf(exportFile, "%s", argv[7]);
      Progress progress = UI_CreateProgress(ti);
      size_t count = filter->size();
      gamenumT *idxList = new gamenumT[count];
      count = dbase->listGames(argv[4], 0, count, filter, idxList);
      errorT err = OK;
      for (size_t i = 0; i < count; ++i) {
        const IndexEntry *ie = dbase->getIndexEntry(idxList[i]);
        // Skip any corrupt games:
        if (dbase->getGame(*ie, g) != OK)
          continue;

        std::pair<const char *, unsigned> pgn = g.WriteToPGN(75, true);
        if (pgn.second != fwrite(pgn.first, 1, pgn.second, exportFile)) {
          err = ERROR_FileWrite;
          break;
        }
        if ((i % 1024 == 0) && !progress.report(i, count)) {
          err = ERROR_UserCancel;
          break;
        }
      }
      if (err == OK && argc > 8)
        fprintf(exportFile, "%s", argv[8]);
      language = old_language;
      fclose(exportFile);
      delete[] idxList;
      return UI_Result(ti, err);
    }
    return errorResult(ti, "Usage: sc_filter export baseId filterName sortCrit "
                           "filename <PGN|LaTeX> [header] [footer]");
  }
  return InvalidCommand(ti, "sc_filter", options);
}

//////////////////////////////////////////////////////////////////////
///  GAME functions

int sc_game(ClientData cd, Tcl_Interp *ti, int argc, const char **argv) {
  static const char *options[] = {
      "altered",        "clear",        "crosstable", "eco",
      "find",           "firstMoves",   "import",     "info",
      "load",           "merge",        "moves",      "new",
      "novelty",        "number",       "pgn",        "pop",
      "push",           "SANtoUCI",     "save",       "startBoard",
      "strip",          "tags",         "setTagOrder", "setMoveNumSpace",
      "setPgnEol",      "truncate",     "variant",    "UCI_currentPos",
      "UCI_mainLine",   "undo",         "undoAll",    "undoPoint",
      "redo",           nullptr};
  enum {
    GAME_ALTERED,
    GAME_CLEAR,
    GAME_CROSSTABLE,
    GAME_ECO,
    GAME_FIND,
    GAME_FIRSTMOVES,
    GAME_IMPORT,
    GAME_INFO,
    GAME_LOAD,
    GAME_MERGE,
    GAME_MOVES,
    GAME_NEW,
    GAME_NOVELTY,
    GAME_NUMBER,
    GAME_PGN,
    GAME_POP,
    GAME_PUSH,
    GAME_SANTOUCI,
    GAME_SAVE,
    GAME_STARTBOARD,
    GAME_STRIP,
    GAME_TAGS,
    GAME_SETTAGORDER,
    GAME_SETMOVENUMSPACE,
    GAME_SETPGNEOL,
    GAME_TRUNCATE,
    GAME_VARIANT,
    GAME_UCI_CURRENTPOS,
    GAME_UCI_MAINLINE,
    GAME_UNDO,
    GAME_UNDO_ALL,
    GAME_UNDO_POINT,
    GAME_REDO
  };
  int index = -1;
  char old_language = 0;

  if (argc > 1) {
    index = strUniqueMatch(argv[1], options);
  }

  switch (index) {
  case GAME_ALTERED:
    return UI_Result(ti, OK, db->gameAltered);

  case GAME_CLEAR:
    db->game->Clear();
    return UI_Result(ti, OK);

  case GAME_CROSSTABLE:
    return sc_game_crosstable(cd, ti, argc, argv);

  case GAME_ECO: // "sc_game eco" is equivalent to "sc_eco game"
    return sc_eco_game(cd, ti, argc, argv);

  case GAME_FIND:
    return sc_game_find(cd, ti, argc, argv);

  case GAME_FIRSTMOVES:
    return sc_game_firstMoves(cd, ti, argc, argv);

  case GAME_IMPORT:
    return sc_game_import(cd, ti, argc, argv);

  case GAME_INFO:
    return sc_game_info(cd, ti, argc, argv);

  case GAME_LOAD:
    return sc_game_load(cd, ti, argc, argv);

  case GAME_MERGE:
    return sc_game_merge(cd, ti, argc, argv);

  case GAME_MOVES:
    return sc_game_moves(cd, ti, argc, argv);

  case GAME_NEW:
    db->gameAlterations.clear();
    return sc_game_new(cd, ti, argc, argv);

  case GAME_NOVELTY:
    return sc_game_novelty(cd, ti, argc, argv);

  case GAME_NUMBER:
    return setUintResult(ti, db->gameNumber + 1);

  case GAME_PGN:
    return sc_game_pgn(cd, ti, argc, argv);

  case GAME_POP:
    return sc_game_pop(cd, ti, argc, argv);

  case GAME_PUSH:
    return sc_game_push(cd, ti, argc, argv);

  case GAME_SANTOUCI:
    if (argc == 3) {
      auto pos = db->game->GetCurrentPos();
      simpleMoveT sm;
      auto end = argv[2] + std::strlen(argv[2]);
      if (auto err = pos->ParseMove(&sm, argv[2], end))
        return UI_Result(ti, err);

      char buf[16] = {};
      sm.toLongNotation(buf);
      return UI_Result(ti, OK, buf);
    }
    return errorResult(ti, "usage sc_game SANtoUCI move");

  case GAME_SAVE:
    return sc_game_save(cd, ti, argc, argv);

  case GAME_STARTBOARD:
    return sc_game_startBoard(cd, ti, argc, argv);

  case GAME_STRIP:
    return sc_game_strip(cd, ti, argc, argv);

  case GAME_TAGS:
    return sc_game_tags(cd, ti, argc, argv);

  case GAME_SETTAGORDER:
    if (argc == 4) {
      Game::SetTagOrder(argv[2]);
      Game::SetSortOtherTags(strGetBoolean(argv[3]));
      return TCL_OK;
    }
    return errorResult(ti, "Usage: sc_game setTagOrder <order> <sortOtherTags>");

  case GAME_SETMOVENUMSPACE:
    if (argc == 3) {
      Game::SetMoveNumSpace(strGetBoolean(argv[2]));
      return TCL_OK;
    }
    return errorResult(ti, "Usage: sc_game setMoveNumSpace <0|1>");

  case GAME_SETPGNEOL:
    if (argc != 3)
      return errorResult(ti, "Usage: sc_game setPgnEol native|crlf|lf");
    // "native" and any value this build does not know fall back to the
    // platform's own terminator: a stale preference must not stop the app.
    if (strCaseCompare(argv[2], "crlf") == 0) {
      Game::SetPgnEol(PGN_EOL_CRLF);
    } else if (strCaseCompare(argv[2], "lf") == 0) {
      Game::SetPgnEol(PGN_EOL_LF);
    } else {
      Game::SetPgnEol(PGN_EOL_NATIVE);
    }
    return TCL_OK;

  case GAME_TRUNCATE:
    old_language = language;
    language = 0;
    if (argc > 2 && strIsPrefix(argv[2], "-start")) {
      // "sc_game truncate -start" truncates the moves up to the
      // current position:
      db->game->TruncateStart();
    } else {
      // Truncate from the current position to the end of the game
      db->game->Truncate();
    }
    db->gameAltered = true;
    language = old_language;
    break;

  case GAME_VARIANT:
    return UI_Result(
        ti, OK, db->game->currentPos()->isChess960() ? "chess960" : "standard");

  case GAME_UCI_CURRENTPOS:
    return UI_Result(ti, OK, db->game->currentPosUCI());

  case GAME_UCI_MAINLINE: {
    auto vec = db->game->mainLineUCI();
    UI_List res(vec.size());
    for (auto const &e : vec) {
      res.push_back(e);
    }
    return UI_Result(ti, OK, res);
  }

  case GAME_UNDO:
    if (argc > 2 && strCompare("size", argv[2]) == 0) {
      return UI_Result(ti, OK, (uint)db->gameAlterations.undoSize());
    }
    db->game = db->gameAlterations.undo(db->game);
    return UI_Result(ti, OK);

  case GAME_UNDO_ALL:
    db->gameAltered = false;
    db->gameAlterations.clear();
    if (db->gameNumber < 0) {
      db->game->Clear();
    } else {
      const IndexEntry *ie = db->getIndexEntry(db->gameNumber);
      errorT err = db->getGame(*ie, *db->game);
      if (err != OK)
        return UI_Result(ti, err);
      db->game->MoveToStart();
    }
    return UI_Result(ti, OK);

  case GAME_UNDO_POINT:
    db->gameAlterations.store(db->game);
    break;

  case GAME_REDO:
    if (argc > 2 && strCompare("size", argv[2]) == 0) {
      return UI_Result(ti, OK, (uint)db->gameAlterations.redoSize());
    }
    db->game = db->gameAlterations.redo(db->game);
    return UI_Result(ti, OK);

  default:
    return InvalidCommand(ti, "sc_game", options);
  }

  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// isCrosstableGame:
//    Returns true if the game with the specified index entry
//    is considered a crosstable game. It must have the specified
//    Event and Site, and a Date within the specified range or
//    have the specified non-zero EventDate.
static inline bool isCrosstableGame(const IndexEntry *ie, idNumberT siteID,
                                    idNumberT eventID, dateT eventDate) {
  if (ie->GetSite() != siteID || ie->GetEvent() != eventID) {
    return false;
  }
  dateT EventDate = ie->GetEventDate();
  if (eventDate != 0 && EventDate != 0 && EventDate != eventDate) {
    return false;
  }
  return true;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_game_crosstable:
//    Returns the crosstable for the current game.
int sc_game_crosstable(ClientData, Tcl_Interp *ti, int argc,
                       const char **argv) {
  static const char *options[] = {"plain",  "html",  "hypertext",
                                  "filter", "count", nullptr};
  enum { OPT_PLAIN, OPT_HTML, OPT_HYPERTEXT, OPT_FILTER, OPT_COUNT };
  int option = -1;

  const char *usageMsg =
      "Usage: sc_game crosstable plain|html|hypertext|filter|count "
      "[name|rating|score|country] [allplay|swiss] "
      "[(+|-)(colors|countries|tallies|ratings|titles|groups|breaks|numcolumns)"
      "]";

  static const char *extraOptions[] = {
      "allplay", "knockout", "swiss", "auto", "name", "rating", "score",
      "country", "-ages", "+ages", // Show player ages
      "-breaks", "+breaks",        // Show tiebreak scores
      "-colors", "+colors",        // Show game colors in Swiss table
      "-countries", "+countries",  // Show current countries
      "-flags", "+flags",          // Show flags
      "-tallies", "+tallies", "-ratings", "+ratings", // Show Elo ratings
      "-titles", "+titles",                           // Show FIDE titles
      "-groups", "+groups",         // Separate players into score groups
      "-deleted", "+deleted",       // Include deleted games in table
      "-numcolumns", "+numcolumns", // All-play-all numbered columns
      "-gameNumber", "-threewin", "+threewin", // Give 3 points for win, 1 for
                                               // draw
      nullptr};
  enum {
    EOPT_ALLPLAY,
    EOPT_KNOCKOUT,
    EOPT_SWISS,
    EOPT_AUTO,
    EOPT_SORT_NAME,
    EOPT_SORT_RATING,
    EOPT_SORT_SCORE,
    EOPT_SORT_COUNTRY,
    EOPT_AGES_OFF,
    EOPT_AGES_ON,
    EOPT_BREAKS_OFF,
    EOPT_BREAKS_ON,
    EOPT_COLORS_OFF,
    EOPT_COLORS_ON,
    EOPT_COUNTRIES_OFF,
    EOPT_COUNTRIES_ON,
    EOPT_FLAGS_OFF,
    EOPT_FLAGS_ON,
    EOPT_TALLIES_OFF,
    EOPT_TALLIES_ON,
    EOPT_RATINGS_OFF,
    EOPT_RATINGS_ON,
    EOPT_TITLES_OFF,
    EOPT_TITLES_ON,
    EOPT_GROUPS_OFF,
    EOPT_GROUPS_ON,
    EOPT_DELETED_OFF,
    EOPT_DELETED_ON,
    EOPT_NUMCOLUMNS_OFF,
    EOPT_NUMCOLUMNS_ON,
    EOPT_GNUMBER,
    EOPT_THREEWIN_OFF,
    EOPT_THREEWIN_ON
  };

  int sort = EOPT_SORT_SCORE;
  crosstableModeT mode = CROSSTABLE_AllPlayAll;
  bool showAges = true;
  bool showColors = true;
  bool showCountries = true;
  bool showFlags = true;
  bool showTallies = true;
  bool showRatings = true;
  bool showTitles = true;
  bool showBreaks = false;
  bool scoreGroups = false;
  bool useDeletedGames = false;
  bool numColumns = false; // Numbers for columns in all-play-all table
  uint numTableGames = 0;
  uint gameNumber = 0;
  bool threewin = false;

  if (argc >= 3) {
    option = strUniqueMatch(argv[2], options);
  }
  if (option < 0) {
    return errorResult(ti, usageMsg);
  }

  for (int arg = 3; arg < argc; arg++) {
    int extraOption = strUniqueMatch(argv[arg], extraOptions);
    switch (extraOption) {
    case EOPT_ALLPLAY:
      mode = CROSSTABLE_AllPlayAll;
      break;
    case EOPT_KNOCKOUT:
      mode = CROSSTABLE_Knockout;
      break;
    case EOPT_SWISS:
      mode = CROSSTABLE_Swiss;
      break;
    case EOPT_AUTO:
      mode = CROSSTABLE_Auto;
      break;
    case EOPT_SORT_NAME:
      sort = EOPT_SORT_NAME;
      break;
    case EOPT_SORT_RATING:
      sort = EOPT_SORT_RATING;
      break;
    case EOPT_SORT_SCORE:
      sort = EOPT_SORT_SCORE;
      break;
    case EOPT_SORT_COUNTRY:
      sort = EOPT_SORT_COUNTRY;
      break;
    case EOPT_AGES_OFF:
      showAges = false;
      break;
    case EOPT_AGES_ON:
      showAges = true;
      break;
    case EOPT_BREAKS_OFF:
      showBreaks = false;
      break;
    case EOPT_BREAKS_ON:
      showBreaks = true;
      break;
    case EOPT_COLORS_OFF:
      showColors = false;
      break;
    case EOPT_COLORS_ON:
      showColors = true;
      break;
    case EOPT_COUNTRIES_OFF:
      showCountries = false;
      break;
    case EOPT_COUNTRIES_ON:
      showCountries = true;
      break;
    case EOPT_FLAGS_OFF:
      showFlags = false;
      break;
    case EOPT_FLAGS_ON:
      showFlags = true;
      break;
    case EOPT_TALLIES_OFF:
      showTallies = false;
      break;
    case EOPT_TALLIES_ON:
      showTallies = true;
      break;
    case EOPT_RATINGS_OFF:
      showRatings = false;
      break;
    case EOPT_RATINGS_ON:
      showRatings = true;
      break;
    case EOPT_TITLES_OFF:
      showTitles = false;
      break;
    case EOPT_TITLES_ON:
      showTitles = true;
      break;
    case EOPT_GROUPS_OFF:
      scoreGroups = false;
      break;
    case EOPT_GROUPS_ON:
      scoreGroups = true;
      break;
    case EOPT_DELETED_OFF:
      useDeletedGames = false;
      break;
    case EOPT_DELETED_ON:
      useDeletedGames = true;
      break;
    case EOPT_NUMCOLUMNS_OFF:
      numColumns = false;
      break;
    case EOPT_NUMCOLUMNS_ON:
      numColumns = true;
      break;
    case EOPT_GNUMBER:
      // Game number to print the crosstable for is
      // given in the next argument:
      if (arg + 1 >= argc) {
        return errorResult(ti, usageMsg);
      }
      gameNumber = strGetUnsigned(argv[arg + 1]);
      arg++;
      break;
    case EOPT_THREEWIN_OFF:
      threewin = false;
      break;
    case EOPT_THREEWIN_ON:
      threewin = true;
      break;
    default:
      return errorResult(ti, usageMsg);
    }
  }
  if (!db->inUse) {
    return TCL_OK;
  }

  const char *newlineStr = "";
  switch (option) {
  case OPT_PLAIN:
    newlineStr = "\n";
    break;
  case OPT_HTML:
    newlineStr = "<br>\n";
    break;
  case OPT_HYPERTEXT:
    newlineStr = "<br>";
    break;
  }

  // Load crosstable game if necessary:
  Game *g = db->game;
  if (gameNumber > 0) {
    g = scratchGame;
    g->Clear();
    if (gameNumber > db->numGames()) {
      return setResult(ti, "Invalid game number");
    }
    const IndexEntry *ie = db->getIndexEntry(gameNumber - 1);
    if (ie->GetLength() == 0) {
      return errorResult(ti, "Error: empty game file record.");
    }
    if (db->getGame(*ie, *g) != OK) {
      return errorResult(ti, "Error reading game file.");
    }
  }

  idNumberT eventId = 0, siteId = 0;
  if (db->getNameBase()->FindExactName(NAME_EVENT, g->GetEventStr(),
                                       &eventId) != OK) {
    return TCL_OK;
  }
  if (db->getNameBase()->FindExactName(NAME_SITE, g->GetSiteStr(), &siteId) !=
      OK) {
    return TCL_OK;
  }

  dateT eventDate = g->GetEventDate();
  dateT firstSeenDate = g->GetDate();
  dateT lastSeenDate = g->GetDate();

  Crosstable *ctable = new Crosstable;
  if (sort == EOPT_SORT_NAME) {
    ctable->SortByName();
  }
  if (sort == EOPT_SORT_RATING) {
    ctable->SortByElo();
  }
  if (sort == EOPT_SORT_COUNTRY) {
    ctable->SortByCountry();
  }

  ctable->SetThreeWin(threewin);
  ctable->SetSwissColors(showColors);
  ctable->SetAges(showAges);
  ctable->SetCountries(showCountries);
  ctable->SetFlags(showFlags);
  ctable->SetTallies(showTallies);
  ctable->SetElos(showRatings);
  ctable->SetTitles(showTitles);
  ctable->SetTiebreaks(showBreaks);
  ctable->SetSeparateScoreGroups(scoreGroups);
  ctable->SetDecimalPointChar(decimalPointChar);
  ctable->SetNumberedColumns(numColumns);

  switch (option) {
  case OPT_PLAIN:
    ctable->SetPlainOutput();
    break;
  case OPT_HTML:
    ctable->SetHtmlOutput();
    break;
  case OPT_HYPERTEXT:
    ctable->SetHypertextOutput();
    break;
  }

  // Find all games that should be listed in the crosstable:
  checkSpellChkReady(false);
  const SpellChecker *spell = spellChk;
  bool tableFullMessage = false;
  for (uint i = 0, n = db->numGames(); i < n; i++) {
    const IndexEntry *ie = db->getIndexEntry(i);
    if (ie->GetDeleteFlag() && !useDeletedGames) {
      continue;
    }
    if (!isCrosstableGame(ie, siteId, eventId, eventDate)) {
      continue;
    }
    idNumberT whiteId = ie->GetWhite();
    const char *whiteName = db->getNameBase()->GetName(NAME_PLAYER, whiteId);
    idNumberT blackId = ie->GetBlack();
    const char *blackName = db->getNameBase()->GetName(NAME_PLAYER, blackId);

    // Ensure we have two different players:
    if (whiteId == blackId) {
      continue;
    }

    // If option is OPT_FILTER, adjust the filter and continue &&&
    if (option == OPT_FILTER) {
      db->dbFilter->Set(i, 1);
      continue;
    }

    // If option is OPT_COUNT, increment game count and continue:
    if (option == OPT_COUNT) {
      numTableGames++;
      continue;
    }

    // Add the two players to the crosstable:
    if (ctable->AddPlayer(whiteId, whiteName, ie->GetWhiteElo(), spell) != OK ||
        ctable->AddPlayer(blackId, blackName, ie->GetBlackElo(), spell) != OK) {
      if (!tableFullMessage) {
        tableFullMessage = true;
        Tcl_AppendResult(
            ti, "Warning: Player limit reached; table is incomplete\n\n", nullptr);
      }
      continue;
    }

    uint round =
        strGetUnsigned(db->getNameBase()->GetName(NAME_ROUND, ie->GetRound()));
    dateT date = ie->GetDate();
    resultT result = ie->GetResult();
    ctable->AddResult(i + 1, whiteId, blackId, result, round, date);
    if (date < firstSeenDate) {
      firstSeenDate = date;
    }
    if (date > lastSeenDate) {
      lastSeenDate = date;
    }
  }

  if (option == OPT_COUNT) {
    // Just return a count of the number of tournament games:
    delete ctable;
    return setUintResult(ti, numTableGames);
  }
  if (option == OPT_FILTER) {
    delete ctable;
    return TCL_OK;
  }
  if (ctable->NumPlayers() < 2) {
    delete ctable;
    return setResult(ti, "No crosstable for this game.");
  }

  if (mode == CROSSTABLE_Auto) {
    mode = ctable->BestMode();
  }

  // Limit all-play-all tables to 300 players:
  uint apaLimit = 300;
  if (mode == CROSSTABLE_AllPlayAll && ctable->NumPlayers() > apaLimit &&
      !tableFullMessage) {
    Tcl_AppendResult(ti,
                     "Warning: Too many players for all-play-all; try "
                     "displaying as a swiss tournament.\n\n",
                     nullptr);
  }

  char stemp[256];
  Tcl_AppendResult(ti, g->GetEventStr(), newlineStr, g->GetSiteStr(), ", ",
                   nullptr);
  date_DecodeToString(firstSeenDate, stemp);
  strTrimDate(stemp);
  Tcl_AppendResult(ti, stemp, nullptr);
  if (lastSeenDate != firstSeenDate) {
    date_DecodeToString(lastSeenDate, stemp);
    strTrimDate(stemp);
    Tcl_AppendResult(ti, " - ", stemp, nullptr);
  }
  Tcl_AppendResult(ti, newlineStr, nullptr);

  eloT avgElo = ctable->AvgRating();
  if (avgElo > 0 && showRatings) {
    Tcl_AppendResult(ti, translate(ti, "AverageRating", "Average Rating"), ": ",
                     nullptr);
    appendUintResult(ti, avgElo);
    uint category = ctable->FideCategory(avgElo);
    if (category > 0 && mode == CROSSTABLE_AllPlayAll) {
      std::snprintf(stemp, sizeof(stemp), "  (%s %u)",
                    translate(ti, "Category", "Category"), category);
      Tcl_AppendResult(ti, stemp, nullptr);
    }
    Tcl_AppendResult(ti, newlineStr, nullptr);
  }

  if (mode != CROSSTABLE_AllPlayAll) {
    apaLimit = 0;
  }
  const auto dstr = ctable->PrintTable(mode, apaLimit, db->gameNumber + 1);

  Tcl_AppendResult(ti, dstr.c_str(), nullptr);
  delete ctable;
  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_game_find:
//    Returns the game number of the game in that current database
//    that best matches the specified number, player names, site,
//    round, year and result.
//    This command is used primarily to locate a bookmarked game in
//    a database where the number may be inaccurate due to database
//    sorting or compaction.
int sc_game_find(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  if (argc != 9) {
    return errorResult(ti, "sc_game_find: Incorrect parameters");
  }

  uint gnum = strGetUnsigned(argv[2]);
  if (gnum == 0) {
    return setUintResult(ti, 0);
  }
  gnum--;
  const char *whiteStr = argv[3];
  const char *blackStr = argv[4];
  const char *siteStr = argv[5];
  const char *roundStr = argv[6];
  uint year = strGetUnsigned(argv[7]);
  resultT result = strGetResult(argv[8]);

  idNumberT white, black, site, round;
  white = black = site = round = 0;
  db->getNameBase()->FindExactName(NAME_PLAYER, whiteStr, &white);
  db->getNameBase()->FindExactName(NAME_PLAYER, blackStr, &black);
  db->getNameBase()->FindExactName(NAME_SITE, siteStr, &site);
  db->getNameBase()->FindExactName(NAME_ROUND, roundStr, &round);

  // We give each game a "score" which is 1 for each matching field.
  // So the best possible score is 6.

  // First, check if the specified game number matches all fields:
  if (db->numGames() > gnum) {
    uint score = 0;
    const IndexEntry *ie = db->getIndexEntry(gnum);
    if (ie->GetWhite() == white) {
      score++;
    }
    if (ie->GetBlack() == black) {
      score++;
    }
    if (ie->GetSite() == site) {
      score++;
    }
    if (ie->GetRound() == round) {
      score++;
    }
    if (ie->GetYear() == year) {
      score++;
    }
    if (ie->GetResult() == result) {
      score++;
    }
    if (score == 6) {
      return setUintResult(ti, gnum + 1);
    }
  }

  // Now look for the best matching game:
  uint bestNum = 0;
  uint bestScore = 0;

  for (uint i = 0, n = db->numGames(); i < n; i++) {
    uint score = 0;
    const IndexEntry *ie = db->getIndexEntry(i);
    if (ie->GetWhite() == white) {
      score++;
    }
    if (ie->GetBlack() == black) {
      score++;
    }
    if (ie->GetSite() == site) {
      score++;
    }
    if (ie->GetRound() == round) {
      score++;
    }
    if (ie->GetYear() == year) {
      score++;
    }
    if (ie->GetResult() == result) {
      score++;
    }
    // Update if the best score, favouring the specified game number
    // in the case of a tie:
    if (score > bestScore || (score == bestScore && gnum == i)) {
      bestScore = score;
      bestNum = i;
    }
    // Stop now if the best possible match is found:
    if (score == 6) {
      break;
    }
  }
  return setUintResult(ti, bestNum + 1);
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_game_firstMoves:
//    get the first few moves of the specified game as  a text line.
//    E.g., "sc_game firstMoves 4" might return "1.e4 e5 2.Nf3 Nf6"
int sc_game_firstMoves(ClientData, Tcl_Interp *ti, int argc,
                       const char **argv) {
  if (argc != 3) {
    return errorResult(ti, "Usage: sc_game firstMoves <numMoves>");
  }
  if (!db->inUse) {
    return errorResult(ti, errMsgNotOpen(ti));
  }

  int plyCount = strGetInteger(argv[2]);
  // Check plyCount is a reasonable value, or set it to current plycount.
  if (plyCount < 0)
    plyCount = db->game->GetCurrentPly();
  if (plyCount == 0)
    plyCount = 1;

  DString dstr;
  db->game->GetPartialMoveList(&dstr, plyCount);
  return UI_Result(ti, OK, std::string(dstr.Data()));
}

int sc_game_import(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  if (argc != 3)
    return errorResult(ti, "Usage: sc_game import <pgn-text>");

  db->gameAltered = true;
  bool new_variation = false;
  if (db->game->MoveForward() == OK) {
    new_variation = (db->game->AddVariation() == OK);
  }

  PgnParseLog pgn;
  auto ok = pgnParseGame(argv[2], std::strlen(argv[2]), *db->game, pgn);

  if (new_variation && db->game->AtEmptyVar()) {
    db->game->DeleteVariation();
  }

  if (!ok && pgn.log.empty())
    return UI_Result(ti, OK, "No PGN text found.");

  if (pgn.log.empty())
    return UI_Result(ti, OK, "PGN text imported with no errors or warnings.");

  return UI_Result(ti, OK, "Errors/warnings importing PGN text:\n\n" + pgn.log);
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// isCommentFormattingTag:
//    True for the tags the comment editor writes. htext understands the same
//    names, so the Game Info panel can pass them through and show the colours,
//    bold and italic the editor shows instead of one flat green.
static bool isCommentFormattingTag(const std::string &tag) {
  return tag == "b" || tag == "/b" || tag == "i" || tag == "/i" ||
         tag == "u" || tag == "/u" || tag == "span" || tag == "/span" ||
         tag.rfind("span ", 0) == 0;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// CommentToken:
//    One item of a comment as the editor writes it: either a formatting tag
//    (zero width) or one visible character. Entities are decoded and literal
//    angle brackets stay visible characters.
struct CommentToken {
  bool isTag;
  std::string text;
};

static std::vector<CommentToken> commentTokens(const char *comment) {
  static const struct {
    const char *entity;
    char ch;
  } entities[] = {{"&amp;", '&'}, {"&lt;", '<'}, {"&gt;", '>'}, {"&quot;", '"'}};
  std::vector<CommentToken> tokens;
  while (*comment != 0) {
    if (*comment == '<') {
      const char *gt = std::strchr(comment + 1, '>');
      if (gt != nullptr) {
        std::string tag(comment + 1, gt);
        if (isCommentFormattingTag(tag)) {
          tokens.push_back({true, tag});
          comment = gt + 1;
          continue;
        }
      }
      tokens.push_back({false, "<"});
      ++comment;
      continue;
    }
    bool decoded = false;
    for (const auto &entity : entities) {
      size_t len = std::strlen(entity.entity);
      if (std::strncmp(comment, entity.entity, len) == 0) {
        tokens.push_back({false, std::string(1, entity.ch)});
        comment += len;
        decoded = true;
        break;
      }
    }
    if (!decoded) {
      tokens.push_back({false, std::string(1, *comment++)});
    }
  }
  return tokens;
}

// A literal '<' or '>' in a comment is not a tag: htext shows those with its
// lt/gt tags. Everything else htext takes as plain text.
static void appendCommentChar(Tcl_Interp *ti, char ch) {
  if (ch == '<') {
    Tcl_AppendResult(ti, "<lt>", nullptr);
  } else if (ch == '>') {
    Tcl_AppendResult(ti, "<gt>", nullptr);
  } else {
    appendCharResult(ti, ch);
  }
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// appendCommentAsHtext:
//    Append a comment to the Game Info string as htext markup, keeping the
//    editor's spans and stripping nothing but their visible text. The first
//    commentHeight lines wrap at commentWidth, as before; the remainder
//    follows unwrapped. Any span still open at the end is closed, because
//    htext only applies a tag when it sees the closing tag.
static void appendCommentAsHtext(Tcl_Interp *ti, char *comment, uint width,
                                 uint height) {
  std::vector<CommentToken> tokens = commentTokens(comment);
  std::vector<std::string> openTags;
  auto appendTag = [&](const std::string &tag) {
    // htext only knows an attributed <span ...>; a bare <span> leaves its
    // closing tag reading an unset spanTag. Give it an empty style.
    if (tag == "span") {
      Tcl_AppendResult(ti, "<span style=\"\">", nullptr);
    } else {
      Tcl_AppendResult(ti, "<", tag.c_str(), ">", nullptr);
    }
    if (tag[0] == '/') {
      if (!openTags.empty()) { openTags.pop_back(); }
    } else {
      openTags.push_back(tag.rfind("span ", 0) == 0 ? "span" : tag);
    }
  };
  auto appendVisible = [&](char ch) { appendCommentChar(ti, ch); };
  auto nextVisible = [&](size_t i) -> char {
    for (; i < tokens.size(); ++i) {
      if (!tokens[i].isTag) { return tokens[i].text[0]; }
    }
    return 0;
  };

  size_t i = 0;
  uint lines = 0;
  while (lines < height && i < tokens.size()) {
    uint lineLen = 0;
    while (i < tokens.size()) {
      if (tokens[i].isTag) {
        appendTag(tokens[i].text);
        ++i;
        continue;
      }
      char ch = tokens[i].text[0];
      if (ch == '\n' || lineLen >= width) { break; }
      appendVisible(ch);
      ++i;
      ++lineLen;
    }

    char next = nextVisible(i);
    if (lineLen >= width && next != '\n' && next != 0) {
      // Finish the word the width cut, then mark the truncation.
      while (i < tokens.size()) {
        if (tokens[i].isTag) {
          appendTag(tokens[i].text);
          ++i;
          continue;
        }
        char ch = tokens[i].text[0];
        if (ch == ' ' || ch == '\n') { break; }
        appendVisible(ch);
        ++i;
      }
      Tcl_AppendResult(ti, "...", nullptr);
      // The old renderer dropped only the space or newline that ended the
      // word, then kept wrapping the rest of the line. Dropping to the
      // newline here would hide everything after the cut.
      while (i < tokens.size() && tokens[i].isTag) {
        appendTag(tokens[i].text);
        ++i;
      }
      if (i < tokens.size()) {
        char ch = tokens[i].text[0];
        if (ch == ' ' || ch == '\n') { ++i; }
      }
    } else {
      // Consume the trailing tags and the line break, if any.
      while (i < tokens.size() && tokens[i].isTag) {
        appendTag(tokens[i].text);
        ++i;
      }
      if (i < tokens.size() && tokens[i].text[0] == '\n') { ++i; }
    }

    ++lines;
    if (i < tokens.size() && lines < height) {
      Tcl_AppendResult(ti, "<br>", nullptr);
    }
  }

  // The remainder, as the panel has always shown it.
  if (i < tokens.size()) {
    Tcl_AppendResult(ti, "<br>", nullptr);
    for (; i < tokens.size(); ++i) {
      if (tokens[i].isTag) {
        appendTag(tokens[i].text);
        continue;
      }
      char ch = tokens[i].text[0];
      if (ch == '\n') {
        Tcl_AppendResult(ti, "<br>", nullptr);
      } else {
        appendVisible(ch);
      }
    }
  }

  while (!openTags.empty()) {
    Tcl_AppendResult(ti, "</", openTags.back().c_str(), ">", nullptr);
    openTags.pop_back();
  }
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_game_info:
//    Return the Game Info string for the active game.
//    The returned text includes color codes.
int sc_game_info(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  bool hideNextMove = false;
  bool showMaterialValue = false;
  bool showFEN = false;
  uint commentWidth = 70;
  uint commentHeight = 3;
  bool fullComment = false;
  char temp[1024];

  int arg = 2;
  while (arg < argc) {
    if (strIsPrefix(argv[arg], "-hideNextMove")) {
      if (arg + 1 < argc) {
        arg++;
        hideNextMove = strGetBoolean(argv[arg]);
      }
    } else if (strIsPrefix(argv[arg], "-materialValue")) {
      if (arg + 1 < argc) {
        arg++;
        showMaterialValue = strGetBoolean(argv[arg]);
      }
    } else if (strIsPrefix(argv[arg], "-fen")) {
      if (arg + 1 < argc) {
        arg++;
        showFEN = strGetBoolean(argv[arg]);
      }
    } else if (strIsPrefix(argv[arg], "-cfull")) {
      // Show full comment:
      if (arg + 1 < argc) {
        arg++;
        fullComment = strGetBoolean(argv[arg]);
        if (fullComment) {
          commentWidth = 99999;
          commentHeight = 99999;
        }
      }
    } else if (strIsPrefix(argv[arg], "-cwidth")) {
      if (arg + 1 < argc) {
        arg++;
        commentWidth = strGetBoolean(argv[arg]);
      }
    } else if (strIsPrefix(argv[arg], "-cheight")) {
      if (arg + 1 < argc) {
        arg++;
        commentHeight = strGetBoolean(argv[arg]);
      }
    } else if (strIsPrefix(argv[arg], "white")) {
      Tcl_AppendResult(ti, db->game->GetWhiteStr(), nullptr);
      return TCL_OK;
    } else if (strIsPrefix(argv[arg], "welo")) {
      return setIntResult(ti, db->game->GetWhiteElo());
    } else if (strIsPrefix(argv[arg], "black")) {
      Tcl_AppendResult(ti, db->game->GetBlackStr(), nullptr);
      return TCL_OK;
    } else if (strIsPrefix(argv[arg], "belo")) {
      return setIntResult(ti, db->game->GetBlackElo());
    } else if (strIsPrefix(argv[arg], "event")) {
      Tcl_AppendResult(ti, db->game->GetEventStr(), nullptr);
      return TCL_OK;
    } else if (strIsPrefix(argv[arg], "site")) {
      Tcl_AppendResult(ti, db->game->GetSiteStr(), nullptr);
      return TCL_OK;
    } else if (strIsPrefix(argv[arg], "round")) {
      Tcl_AppendResult(ti, db->game->GetRoundStr(), nullptr);
      return TCL_OK;
    } else if (strIsPrefix(argv[arg], "date")) {
      char dateStr[12];
      date_DecodeToString(db->game->GetDate(), dateStr);
      Tcl_AppendResult(ti, dateStr, nullptr);
      return TCL_OK;
    } else if (strIsPrefix(argv[arg], "year")) {
      return setUintResult(ti, date_GetYear(db->game->GetDate()));
    } else if (strIsPrefix(argv[arg], "result")) {
      return setResult(ti, RESULT_STR[db->game->GetResult()]);
    } else if (strIsPrefix(argv[arg], "nextMove")) {
      db->game->GetSAN(temp);
      transPieces(temp);
      Tcl_AppendResult(ti, temp, nullptr);
      return TCL_OK;
      // nextMoveNT is the same as nextMove, except that the move is not
      // translated
    } else if (strIsPrefix(argv[arg], "nextMoveNT")) {
      db->game->GetSAN(temp);
      Tcl_AppendResult(ti, temp, nullptr);
      return TCL_OK;
      // returns next move played in UCI format
    } else if (strIsPrefix(argv[arg], "nextMoveUCI")) {
      db->game->GetNextMoveUCI(temp);
      Tcl_AppendResult(ti, temp, nullptr);
      return TCL_OK;
    } else if (strIsPrefix(argv[arg], "previousMove")) {
      db->game->GetPrevSAN(temp);
      transPieces(temp);
      Tcl_AppendResult(ti, temp, nullptr);
      return TCL_OK;
      // previousMoveNT is the same as previousMove, except that the move is not
      // translated
    } else if (strIsPrefix(argv[arg], "previousMoveNT")) {
      db->game->GetPrevSAN(temp);
      Tcl_AppendResult(ti, temp, nullptr);
      return TCL_OK;
      // returns previous move played in UCI format
    } else if (strIsPrefix(argv[arg], "previousMoveUCI")) {
      db->game->GetPrevMoveUCI(temp);
      Tcl_AppendResult(ti, temp, nullptr);
      return TCL_OK;
    } else if (strIsPrefix(argv[arg], "duplicate")) {
      uint dupGameNum = db->getDuplicates(db->gameNumber);
      return setUintResult(ti, dupGameNum);
    } else if (strIsPrefix(argv[arg], "ECO")) {
      std::string str;
      if (ecoBook) {
        auto ecoStr = ecoBook->findECOstr(db->game->GetCurrentPos());
        if (!ecoStr.empty())
          str.append(ecoStr);
      }
      return UI_Result(ti, OK, str);
    }
    arg++;
  }

  const char *gameStr = translate(ti, "game");
  std::snprintf(temp, sizeof(temp), "%c%s %u:  <pi %s>%s</pi>",
                toupper(gameStr[0]), gameStr + 1, db->gameNumber + 1,
                db->game->GetWhiteStr(), db->game->GetWhiteStr());
  if (auto whCountry = db->game->FindExtraTag("WhiteCountry"))
    std::snprintf(temp + std::strlen(temp), sizeof(temp) - std::strlen(temp),
                  " (%s)", whCountry);

  Tcl_AppendResult(ti, temp, nullptr);
  eloT elo = db->game->GetWhiteElo();
  if (elo != 0) {
    std::snprintf(temp, sizeof(temp), " <red>%u</red>", elo);
    Tcl_AppendResult(ti, temp, nullptr);
  }
  std::snprintf(temp, sizeof(temp), "  --  <pi %s>%s</pi>",
                db->game->GetBlackStr(), db->game->GetBlackStr());
  if (auto blCountry = db->game->FindExtraTag("BlackCountry"))
    std::snprintf(temp + std::strlen(temp), sizeof(temp) - std::strlen(temp),
                  " (%s)", blCountry);

  Tcl_AppendResult(ti, temp, nullptr);
  elo = db->game->GetBlackElo();
  if (elo != 0) {
    std::snprintf(temp, sizeof(temp), " <red>%u</red>", elo);
    Tcl_AppendResult(ti, temp, nullptr);
  }

  if (hideNextMove) {
    std::snprintf(temp, sizeof(temp), "<br>(%s: %s)", translate(ti, "Result"),
                  translate(ti, "hidden"));
  } else {
    std::snprintf(temp, sizeof(temp), "<br>%s <red>(%u)</red>",
                  RESULT_LONGSTR[db->game->GetResult()],
                  (db->game->GetNumHalfMoves() + 1) / 2);
  }
  Tcl_AppendResult(ti, temp, nullptr);

  if (db->game->GetEco() != 0) {
    ecoStringT fullEcoStr;
    eco_ToExtendedString(db->game->GetEco(), fullEcoStr);
    ecoStringT basicEcoStr;
    strCopy(basicEcoStr, fullEcoStr);
    if (strLength(basicEcoStr) >= 4) {
      basicEcoStr[3] = 0;
    }
    Tcl_AppendResult(ti, "   <blue><run ::windows::eco::Refresh ", basicEcoStr,
                     ">", fullEcoStr, "</run></blue>", nullptr);
  }
  char dateStr[20];
  date_DecodeToString(db->game->GetDate(), dateStr);
  strTrimDate(dateStr);
  Tcl_AppendResult(ti, "   <red>", dateStr, "</red>", nullptr);

  if (db->gameNumber >= 0) {
    // Check if this game is deleted or has other user-settable flags:
    const IndexEntry *ie = db->getIndexEntry(db->gameNumber);
    if (ie->GetDeleteFlag()) {
      Tcl_AppendResult(ti, "   <gray>(", translate(ti, "deleted"), ")</gray>",
                       nullptr);
    }
    char userFlags[16];
    if (ie->GetFlagStr(userFlags, nullptr) != 0) {
      // Print other flags set for this game:
      const char *flagStr = userFlags;
      // Skip over "D" for Deleted, as it is indicated above:
      if (*flagStr == 'D') {
        flagStr++;
      }
      if (*flagStr != 0) {
        Tcl_AppendResult(ti, "   <gray>(", translate(ti, "flags", "flags"),
                         ": ", flagStr, nullptr);
        int flagCount = 0;
        while (*flagStr != 0) {
          const char *flagName = nullptr;
          switch (*flagStr) {
          case 'W':
            flagName = "WhiteOpFlag";
            break;
          case 'B':
            flagName = "BlackOpFlag";
            break;
          case 'M':
            flagName = "MiddlegameFlag";
            break;
          case 'E':
            flagName = "EndgameFlag";
            break;
          case 'N':
            flagName = "NoveltyFlag";
            break;
          case 'P':
            flagName = "PawnFlag";
            break;
          case 'T':
            flagName = "TacticsFlag";
            break;
          case 'Q':
            flagName = "QsideFlag";
            break;
          case 'K':
            flagName = "KsideFlag";
            break;
          case '!':
            flagName = "BrilliancyFlag";
            break;
          case '?':
            flagName = "BlunderFlag";
            break;
          case 'U':
            flagName = "UserFlag";
            break;
          }
          if (flagName != nullptr) {
            Tcl_AppendResult(ti, (flagCount > 0 ? ", " : " - "),
                             translate(ti, flagName), nullptr);
          }
          flagCount++;
          flagStr++;
        }
        Tcl_AppendResult(ti, ")</gray>", nullptr);
      }
    }

    if (db->game->FindExtraTag("Bib") != nullptr) {
      Tcl_AppendResult(
          ti, "  <red><run ::Bibliography::ShowRef>Bib</run></red>", nullptr);
    }

    // Check if this game has a twin (duplicate):
    if (db->getDuplicates(db->gameNumber) != 0) {
      Tcl_AppendResult(ti, "   <blue><run updateTwinChecker>(",
                       translate(ti, "twin"), ")</run></blue>", nullptr);
    }
  }
  std::snprintf(
      temp, sizeof(temp),
      "<br><darkblue><run ::crosstab::Open>%s:  %s</run> (%s)</darkblue><br>",
      db->game->GetSiteStr(), db->game->GetEventStr(), db->game->GetRoundStr());
  Tcl_AppendResult(ti, temp, nullptr);

  char san[20];
  char tempTrans[20];
  byte *nags;
  colorT toMove = db->game->GetCurrentPos()->GetToMove();
  uint moveCount = db->game->GetCurrentPos()->GetFullMoveCount();
  uint prevMoveCount = moveCount;
  if (toMove == WHITE) {
    prevMoveCount--;
  }

  db->game->GetPrevSAN(san);
  strcpy(tempTrans, san);
  transPieces(tempTrans);
  bool printNags = true;
  if (san[0] == 0) {
    strCopy(temp, "(");
    strAppend(temp, db->game->GetVarLevel() == 0
                        ? translate(ti, "GameStart", "Start of game")
                        : translate(ti, "LineStart", "Start of line"));
    strAppend(temp, ")");
    printNags = false;
  } else {
    std::snprintf(temp, sizeof(temp), "<run ::move::Back>%u.%s%s</run>",
                  prevMoveCount, toMove == WHITE ? ".." : "",
                  tempTrans); // san);
    printNags = true;
  }
  Tcl_AppendResult(ti, translate(ti, "LastMove", "Last move"), nullptr);
  Tcl_AppendResult(ti, ": <darkblue>", temp, "</darkblue>", nullptr);
  nags = db->game->GetNags();
  if (printNags && *nags != 0 && !hideNextMove) {
    Tcl_AppendResult(ti, "<red>", nullptr);
    for (uint nagCount = 0; nags[nagCount] != 0; nagCount++) {
      char nagstr[20];
      game_printNag(nags[nagCount], nagstr, true, PGN_FORMAT_Plain);
      if (nagCount > 0 || (nagstr[0] != '!' && nagstr[0] != '?')) {
        Tcl_AppendResult(ti, " ", nullptr);
      }
      Tcl_AppendResult(ti, nagstr, nullptr);
    }
    Tcl_AppendResult(ti, "</red>", nullptr);
  }

  // Now print next move:

  db->game->GetSAN(san);
  strcpy(tempTrans, san);
  transPieces(tempTrans);
  if (san[0] == 0) {
    strCopy(temp, "(");
    strAppend(temp, db->game->GetVarLevel() == 0
                        ? translate(ti, "GameEnd", "End of game")
                        : translate(ti, "LineEnd", "End of line"));
    strAppend(temp, ")");
    printNags = false;
  } else if (hideNextMove) {
    std::snprintf(temp, sizeof(temp), "%u.%s(", moveCount,
                  toMove == WHITE ? "" : "..");
    strAppend(temp, translate(ti, "hidden"));
    strAppend(temp, ")");
    printNags = false;
  } else {
    std::snprintf(temp, sizeof(temp), "<run ::move::Forward>%u.%s%s</run>",
                  moveCount, toMove == WHITE ? "" : "..", tempTrans); // san);
    printNags = true;
  }
  Tcl_AppendResult(ti, "   ", translate(ti, "NextMove", "Next"), nullptr);
  Tcl_AppendResult(ti, ": <darkblue>", temp, "</darkblue>", nullptr);
  nags = db->game->GetNextNags();
  if (printNags && !hideNextMove && *nags != 0) {
    Tcl_AppendResult(ti, "<red>", nullptr);
    for (uint nagCount = 0; nags[nagCount] != 0; nagCount++) {
      char nagstr[20];
      game_printNag(nags[nagCount], nagstr, true, PGN_FORMAT_Plain);
      if (nagCount > 0 || (nagstr[0] != '!' && nagstr[0] != '?')) {
        Tcl_AppendResult(ti, " ", nullptr);
      }
      Tcl_AppendResult(ti, nagstr, nullptr);
    }
    Tcl_AppendResult(ti, "</red>", nullptr);
  }

  if (db->game->GetVarLevel() > 0) {
    Tcl_AppendResult(ti, "   <green><run sc_var exit; updateBoard -animate>",
                     "(<lt>-Var)", "</run></green>", nullptr);
  }

  if (showMaterialValue) {
    uint mWhite = db->game->GetCurrentPos()->MaterialValue(WHITE);
    uint mBlack = db->game->GetCurrentPos()->MaterialValue(BLACK);
    std::snprintf(temp, sizeof(temp), "    <gray>(%u-%u", mWhite, mBlack);
    Tcl_AppendResult(ti, temp, nullptr);
    if (mWhite > mBlack) {
      std::snprintf(temp, sizeof(temp), ":+%u", mWhite - mBlack);
      Tcl_AppendResult(ti, temp, nullptr);
    } else if (mBlack > mWhite) {
      std::snprintf(temp, sizeof(temp), ":-%u", mBlack - mWhite);
      Tcl_AppendResult(ti, temp, nullptr);
    }
    Tcl_AppendResult(ti, ")</gray>", nullptr);
  }

  // Print first few variations if there are any:

  uint varCount = db->game->GetNumVariations();
  if (!hideNextMove && varCount > 0) {
    Tcl_AppendResult(ti, "<br>", translate(ti, "Variations"), ":", nullptr);
    for (uint vnum = 0; vnum < varCount && vnum < 5; vnum++) {
      char s[20];
      db->game->MoveIntoVariation(vnum);
      db->game->GetSAN(s);
      strcpy(tempTrans, s);
      transPieces(tempTrans);
      std::snprintf(temp, sizeof(temp),
                    "   <run sc_var enter %u; updateBoard -animate>v%u", vnum,
                    vnum + 1);
      Tcl_AppendResult(ti, "<green>", temp, "</green>: ", nullptr);
      if (s[0] == 0) {
        std::snprintf(temp, sizeof(temp), "<darkblue>(empty)</darkblue>");
      } else {
        std::snprintf(temp, sizeof(temp), "<darkblue>%u.%s%s</darkblue>",
                      moveCount, toMove == WHITE ? "" : "..", tempTrans); // s);
      }
      Tcl_AppendResult(ti, temp, nullptr);
      byte *firstNag = db->game->GetNextNags();
      if (*firstNag >= NAG_GoodMove && *firstNag <= NAG_DubiousMove) {
        game_printNag(*firstNag, s, true, PGN_FORMAT_Plain);
        Tcl_AppendResult(ti, "<red>", s, "</red>", nullptr);
      }
      Tcl_AppendResult(ti, "</run>", nullptr);
      db->game->MoveExitVariation();
    }
  }

  // Check if this move has a comment:

  if (db->game->GetMoveComment() != nullptr) {
    // commenttext is the reader's own comment colour; a span inside the
    // comment overrides it, so the panel matches the Comment Window.
    Tcl_AppendResult(ti, "<br>", translate(ti, "Comment"),
                     " <commenttext><run makeCommentWin>", nullptr);
    char *str = strDuplicate(db->game->GetMoveComment());
    strTrimMarkCodes(str);
    appendCommentAsHtext(ti, str, commentWidth, commentHeight);
    Tcl_AppendResult(ti, "</run></commenttext>", nullptr);
    delete[] str;
  }

  // Now check ECO book for the current position:
  if (ecoBook) {
    auto ecoStr = ecoBook->findECOstr(db->game->GetCurrentPos());
    if (!ecoStr.empty()) {
      std::string ecoComment(ecoStr);
      ecoT eco = eco_FromString(ecoComment.c_str());
      ecoStringT estr;
      eco_ToExtendedString(eco, estr);
      uint len = strLength(estr);
      if (len >= 4) {
        estr[3] = 0;
      }
      DString tempDStr;
      translateECO(ti, ecoComment.c_str(), &tempDStr);
      Tcl_AppendResult(ti, "<br>ECO:  <blue><run ::windows::eco::Refresh ",
                       estr, ">", tempDStr.Data(), "</run></blue>", nullptr);
    }
  }
  if (showFEN) {
    char boardStr[200];
    db->game->GetCurrentPos()->PrintFEN(boardStr);
    Tcl_AppendResult(ti, "<br><gray>", boardStr, "</gray>", nullptr);
  }
  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_game_load:
//    Takes a game number and loads the game
int sc_game_load(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  if (!db->inUse) {
    return errorResult(ti, errMsgNotOpen(ti));
  }
  if (argc != 3) {
    return errorResult(ti, "Usage: sc_game load <gameNumber>");
  }

  db->gameAlterations.clear();

  uint gnum = strGetUnsigned(argv[2]);

  // Check the game number is valid::
  if (gnum < 1 || gnum > db->numGames()) {
    return errorResult(ti, "Invalid game number.");
  }

  // We number games from 0 internally, so subtract one:
  gnum--;
  const char *corruptMsg = "Sorry, this game appears to be corrupt.";

  const IndexEntry *ie = db->getIndexEntry(gnum);

  if (db->getGame(*ie, *db->game) != OK) {
    return errorResult(ti, corruptMsg);
  }

  if (db->dbFilter->Get(gnum) > 0) {
    db->game->MoveToPly(db->dbFilter->Get(gnum) - 1);
  } else {
    db->game->MoveToStart();
  }

  db->gameNumber = gnum;
  db->gameAltered = false;
  return OK;
}

/// @return a filter that calls the Tcl command prefix @e cmd with the text of a
/// comment. If the command fails the text is kept, and the error is reported
/// in the background.
static gamemerge::CommentFilter tclCommentFilter(Tcl_Interp *ti,
                                                 std::string cmd) {
  if (cmd.empty())
    return {};
  return [ti, cmd = std::move(cmd)](const std::string &text) {
    Tcl_Obj *const call = Tcl_NewStringObj(cmd.c_str(), -1);
    Tcl_IncrRefCount(call);
    std::string res = text;
    int code = Tcl_ListObjAppendElement(ti, call,
                                        Tcl_NewStringObj(text.c_str(), -1));
    if (code == TCL_OK)
      code = Tcl_EvalObjEx(ti, call, TCL_EVAL_GLOBAL);
    if (code == TCL_OK)
      res = Tcl_GetStringResult(ti);
    else
      Tcl_BackgroundException(ti, code);
    Tcl_ResetResult(ti);
    Tcl_DecrRefCount(call);
    return res;
  };
}

/// @return why nothing can be merged into @e game, or nullptr if it can.
static const char *mergeRefusal(const Game &game) {
  if (game.AtStart() && game.AtEnd())
    return "The current game has no moves.";
  if (game.HasNonStandardStart())
    return "The current game has a non-standard start position.";
  return nullptr;
}

/// Give the last move of @e dst the comment and the NAGs of @e move.
/// At the start of a line it is the comment before it.
static void copyAnnotations(const moveT &move, Game &dst) {
  dst.accessMoveComment() = move.comment;
  for (const byte *nag = move.nags; *nag; ++nag)
    dst.AddNag(*nag);
}

/// Add to @e dst the rest of the line @e src is in, exactly as it is: with its
/// annotations and variations. Both games are left at the end of the line.
static void copyLine(Game &src, Game &dst) {
  while (!src.AtVarEnd()) {
    dst.AddMove(*src.GetCurrentMove());
    for (uint i = 0; src.MoveIntoVariation(i) == OK; ++i) {
      dst.AddVariation();
      copyAnnotations(*src.GetCurrentMoveNode()->prev, dst);
      copyLine(src, dst);
      src.MoveExitVariation();
      dst.MoveExitVariation();
      dst.MoveForward();
    }
    src.MoveForward();
    copyAnnotations(*src.GetCurrentMoveNode()->prev, dst);
  }
}

/// @return a game made of the variation @e game is in, whole, after the bare
/// moves that lead to it. The location in @e game does not change.
static std::unique_ptr<Game> copyVariation(Game &game) {
  const auto location = game.currentLocation();
  while (game.MoveBackup() == OK) {
  }
  const moveT &start = *game.GetCurrentMoveNode()->prev;
  std::vector<const moveT *> before;
  for (auto m = start.getPrevMove(); m; m = m->getPrevMove())
    before.push_back(m);

  auto res = std::make_unique<Game>();
  for (auto it = before.rbegin(); it != before.rend(); ++it)
    res->AddMove((*it)->moveData);
  copyLine(game, *res);
  game.restoreLocation(location);

  if (!start.comment.empty() || *start.nags) {
    // Only a variation has a place for what precedes its first move: add one
    // with that move alone, which mergeGame() does not repeat.
    res->MoveToPly(static_cast<int>(before.size()) + 1);
    res->AddVariation();
    copyAnnotations(start, *res);
    res->AddMove(start.next->moveData);
  }
  return res;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_game_merge:
//    Merge the specified game into the current game, adding only the moves
//    that the current game does not have, in its main line or in a variation.
//    By default only the moves of its main line are added. If
//    <includeVars> is true its variations, comments and NAGs are added too.
//    A comment with the players and the event is added to the last move of the
//    main line; with <includeVars> only if the current game did not have it.
//    <commentFilter> is a command prefix. It gets the text of a comment and
//    returns the part to add to the current game. It must not use the sc_
//    commands that change or load games.
int sc_game_merge(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  const char *usage =
      "Usage: sc_game merge <baseNum> <gameNum> "
      "[<endPly> [<includeVars> [<commentFilter>]]]";
  if (argc < 4 || argc > 7) {
    return errorResult(ti, usage);
  }

  const scidBaseT *base = DBasePool::getBase(strGetUnsigned(argv[2]));
  if (base == 0)
    return UI_Result(ti, ERROR_FileNotOpen);

  uint gnum = strGetUnsigned(argv[3]);
  uint endPly = 9999; // Defaults to huge number for all moves.
  if (argc >= 5) {
    endPly = strGetUnsigned(argv[4]);
  }
  const bool includeVars = argc >= 6 && strGetBoolean(argv[5]);

  if (gnum < 1 || gnum > base->numGames()) {
    return errorResult(ti, "Invalid game number.");
  }
  // Number games from 0 internally:
  gnum--;

  // Check that the specified game can be merged:
  if (base == db && (int)gnum == db->gameNumber) {
    return errorResult(ti, "This game cannot be merged into itself.");
  }
  if (auto refusal = mergeRefusal(*db->game)) {
    return errorResult(ti, refusal);
  }

  // Load the merge game:

  const IndexEntry *ie = base->getIndexEntry(gnum);
  auto bbuf = base->getGame(*ie);
  Game *merge = scratchGame;
  const errorT err = includeVars ? base->getGame(*ie, *merge)
                                 : merge->DecodeMovesOnly(bbuf);
  if (err != OK) {
    return errorResult(ti, "Error decoding game.");
  }
  if (merge->HasNonStandardStart()) {
    return errorResult(ti, "The merge game has a non-standard start position.");
  }
  if (!includeVars)
    merge->strip(true, true, true);

  // A comment describing the merge-game details:
  const auto tags = base->tagRoster(*ie);
  const auto welo = ie->GetWhiteElo();
  const auto belo = ie->GetBlackElo();
  auto dstr = DString();
  dstr.Append(RESULT_LONGSTR[ie->GetResult()]);
  if (endPly < merge->GetNumHalfMoves()) {
    dstr.Append("(", (merge->GetNumHalfMoves() + 1) / 2, ")");
  }
  dstr.Append(" ", tags.white);
  if (welo > 0) {
    dstr.Append(" (", welo, ")");
  }
  dstr.Append(" - ");
  dstr.Append(tags.black);
  if (belo > 0) {
    dstr.Append(" (", belo, ")");
  }
  dstr.Append(" / ", tags.event);
  dstr.Append(" (", tags.round, ")");
  dstr.Append(", ", tags.site);
  dstr.Append(" ", ie->GetYear());

  if (mergeGame(*merge, *db->game, endPly, dstr.Data(), !includeVars,
                tclCommentFilter(ti, argc == 7 ? argv[6] : "")))
    db->gameAltered = true;
  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_game_moves:
//    Return a string of the moves reaching the current game position.
//    Optional arguments: "coord" for coordinate notation (1 move per line);
//    "nomoves" for standard algebraic without move numbers.
//    Default output is standard algebraic with move numbers.
int sc_game_moves(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  bool sanFormat = true;
  bool printMoves = true;
  bool listFormat = false;
  const uint MAXMOVES = 500;
  sanStringT *moveStrings = new sanStringT[MAXMOVES];
  uint plyCount = 0;
  Game *g = db->game;
  for (int arg = 2; arg < argc; arg++) {
    if (argv[arg][0] == 'c') {
      sanFormat = false;
    }
    if (argv[arg][0] == 'n') {
      printMoves = false;
    }
    if (argv[arg][0] == 'l') {
      printMoves = false;
    }
  }

  auto location = g->currentLocation();
  while (!g->AtStart()) {
    if (g->AtVarStart()) {
      g->MoveExitVariation();
      continue;
    }
    g->MoveBackup();
    simpleMoveT *sm = g->GetCurrentMove();
    if (sm == nullptr) {
      break;
    }
    char *s = moveStrings[plyCount];
    if (sanFormat) {
      g->GetSAN(s);
    } else {
      s = sm->toLongNotation(s);
      *s = 0;
    }
    plyCount++;
    if (plyCount == MAXMOVES) {
      // Too many moves, just give up:
      g->restoreLocation(location);
      delete[] moveStrings;
      return TCL_OK;
    }
  }
  g->restoreLocation(location);
  uint count = 0;
  for (uint i = plyCount; i > 0; i--, count++) {
    char move[20];
    if (sanFormat) {
      move[0] = 0;
      if (printMoves && (count % 2 == 0)) {
        sprintf(move, "%u.", (count / 2) + 1);
      }
      strAppend(move, moveStrings[i - 1]);
    } else {
      strCopy(move, moveStrings[i - 1]);
    }
    if (listFormat) {
      Tcl_AppendElement(ti, move);
    } else {
      Tcl_AppendResult(ti, (count == 0 ? "" : " "), move, nullptr);
    }
  }
  delete[] moveStrings;
  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_game_new:
//    Clears the current game.
int sc_game_new(ClientData, Tcl_Interp *, int, const char **) {
  db->game->Clear();
  db->gameNumber = -1;
  db->gameAltered = false;
  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_game_novelty:
//    Finds the first move in the current game (after the deepest
//    position found in the ECO book) that reaches a position not
//    found in the selected database. It then moves to that point
//    in the game and returns a text string of the move.
int sc_game_novelty(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  const char *usage = "Usage: sc_game novelty [-older] base";

  bool olderGamesOnly = false;

  int baseArg = 2;
  if (argc >= baseArg && argv[baseArg][0] == '-' && argv[baseArg][1] == 'o' &&
      strIsPrefix(argv[baseArg], "-older")) {
    olderGamesOnly = true;
    baseArg++;
  }
  if (argc < baseArg || argc > baseArg + 1)
    return errorResult(ti, usage);
  auto base = DBasePool::getBase(strGetInteger(argv[baseArg]));
  if (base == 0)
    return UI_Result(ti, ERROR_BadArg);

  // First, move to the deepest ECO position in the game.
  // This code is adapted from sc_eco_game().
  Game *g = base->game;
  if (ecoBook) {
    while (g->MoveForward() == OK) {
    }
    while (ecoBook->findECOstr(g->GetCurrentPos()).empty()) {
      if (g->MoveBackup() != OK)
        break;
    }
  }

  // Now keep doing an exact position search (ignoring the current
  // game) and skipping to the next game position whenever a match
  // is found, until a position not in any database game is reached:
  Progress progress = UI_CreateProgress(ti);
  std::string filtername = base->newFilter();
  HFilter filter = base->getFilter(filtername);
  dateT currentDate = g->GetDate();
  while (g->MoveForward() == OK) {
    SearchPos(*g->GetCurrentPos()).setFilter(*base, filter, Progress());
    int count = 0;
    for (uint i = 0, n = base->numGames(); i < n; i++) {
      if (filter.get(i) == 0)
        continue;

      // Ignore newer games if requested:
      if (olderGamesOnly) {
        if (base->getIndexEntry(i)->GetDate() >= currentDate)
          continue;
      }
      if (count++ != 0)
        break;
    }

    if (count <= 1) { // Novelty found
      base->deleteFilter(filtername.c_str());
      return UI_Result(ti, OK, g->GetCurrentPly());
    }

    auto work_done = g->GetCurrentPly() + 1;
    if (!progress.report(work_done, g->GetNumHalfMoves())) {
      base->deleteFilter(filtername.c_str());
      return UI_Result(ti, ERROR_UserCancel);
    }
  }

  base->deleteFilter(filtername.c_str());
  return UI_Result(ti, OK, -1);
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_game_pgn:
//    Returns the PGN representation of the game.
//    Optional args:
//      -format (plain|html|latex): output format. Default=plain.
//      -shortHeader (0|1): short, 3-line (non-PGN) header. Default=0.
//      -space (0|1): printing a space after move numbers. Default is the
//        global preference (Options/Preferences/Moves).
//      -tags (0|1): printing (nonstandard) tags. Default=1.
//      -comments (0|1): printing nags/comments. Default=1.
//      -variations (0|1): printing variations. Default=1.
//      -indentVars (0|1): indenting variations. Default=0.
//      -indentComments (0|1): indenting comments. Default=0.
//      -width (number): line length for wordwrap. Default=huge (99999),
//        to let a Tk text widget do its own line-breaking.
//      -base (number): Print the game from the numbered base.
//      -gameNumber (number): Print the numbered game instead of the
//        active game.
//      -unicode (0|1): use unicocde characters (e.g. U+2654 for king).
//      Default=0.
//      -showDiagram (0|1) / -diagrams (0|1): emit a diagram after a move
//      marked with the D symbol. Plain PGN writes an ASCII board inside a
//      comment; HTML always draws its own board. Both spellings are accepted
//      and set the same style. Default=0.
//      -nagComments (0|1): plain PGN writes NAGs 141-145 (ChessBase prefix
//      symbols that Lichess drops) as a comment after the move. Default=0.
int sc_game_pgn(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  static const char *options[] = {
      "-column",  "-comments",    "-base",           "-gameNumber",
      "-format",  "-shortHeader", "-indentComments", "-indentVariations",
      "-symbols", "-tags",        "-variations",     "-width",
      "-space",   "-markCodes",   "-unicode",        "-showDiagram",
      "-diagrams", "-english", "-nagComments", nullptr};
  enum {
    OPT_COLUMN,
    OPT_COMMENTS,
    OPT_BASE,
    OPT_GAME_NUMBER,
    OPT_FORMAT,
    OPT_SHORT_HDR,
    OPT_INDENT_COMMENTS,
    OPT_INDENT_VARS,
    OPT_SYMBOLS,
    OPT_TAGS,
    OPT_VARS,
    OPT_WIDTH,
    OPT_SPACE,
    OPT_NOMARKS,
    OPT_UNICODE,
    OPT_SHOWDIAGRAM,
    OPT_DIAGRAMS,
    OPT_ENGLISH,
    OPT_NAGCOMMENTS,
  };

  const scidBaseT *base = db;
  Game *g = db->game;
  uint lineWidth = 99999;
  bool english = false;
  g->ResetPgnStyle();
  g->SetPgnFormat(PGN_FORMAT_Plain);
  g->AddPgnStyle(Game::DefaultPgnStyle());

  // Parse all the command options:
  // Note that every option takes a value so options/values always occur
  // in pairs, which simplifies the code.

  int thisArg = 2;
  while (thisArg < argc) {
    int index = strUniqueMatch(argv[thisArg], options);
    if (index == -1) {
      Tcl_AppendResult(ti, "Invalid option to sc_game pgn: ", argv[thisArg],
                       "; valid options are: ", nullptr);
      for (const char **s = options; *s != nullptr; s++) {
        Tcl_AppendResult(ti, *s, " ", nullptr);
      }
      return TCL_ERROR;
    }

    // Check that our option has a value:
    if (thisArg + 1 == argc) {
      Tcl_AppendResult(ti, "Invalid option value: sc_game pgn ", options[index],
                       " requires a value.", nullptr);
      return TCL_ERROR;
    }

    uint value = strGetUnsigned(argv[thisArg + 1]);

    if (index == OPT_WIDTH) {
      lineWidth = value;

    } else if (index == OPT_BASE) {
      base = DBasePool::getBase(value);
      if (base == 0)
        return UI_Result(ti, ERROR_FileNotOpen);
      g = base->game;

    } else if (index == OPT_GAME_NUMBER) {
      // Print the numbered game instead of the active game:

      g = scratchGame;
      g->Clear();
      if (value < 1 || value > base->numGames()) {
        return setResult(ti, "Invalid game number");
      }
      const IndexEntry *ie = base->getIndexEntry(value - 1);
      if (ie->GetLength() == 0) {
        return errorResult(ti, "Error: empty game file record.");
      }
      if (base->getGame(*ie, *g) != OK) {
        return errorResult(ti, "Error reading game file.");
      }

    } else if (index == OPT_FORMAT) {
      // The option value should be "plain", "html" or "latex".
      if (!g->SetPgnFormatFromString(argv[thisArg + 1])) {
        return errorResult(ti, "Invalid -format option.");
      }

    } else if (index == OPT_ENGLISH) {
      // Force standard (English) piece letters regardless of the UI language,
      // as the PGN export commands do.
      english = value;

    } else {
      // The option is a boolean affecting pgn style:
      uint bitmask = 0;
      switch (index) {
      case OPT_COLUMN:
        bitmask = PGN_STYLE_COLUMN;
        break;
      case OPT_COMMENTS:
        bitmask = PGN_STYLE_COMMENTS;
        break;
      case OPT_SYMBOLS:
        bitmask = PGN_STYLE_SYMBOLS;
        break;
      case OPT_TAGS:
        bitmask = PGN_STYLE_TAGS;
        break;
      case OPT_VARS:
        bitmask = PGN_STYLE_VARS;
        break;
      case OPT_SHORT_HDR:
        bitmask = PGN_STYLE_SHORT_HEADER;
        break;
      case OPT_SPACE:
        bitmask = PGN_STYLE_MOVENUM_SPACE;
        break;
      case OPT_INDENT_VARS:
        bitmask = PGN_STYLE_INDENT_VARS;
        break;
      case OPT_INDENT_COMMENTS:
        bitmask = PGN_STYLE_INDENT_COMMENTS;
        break;
      case OPT_NOMARKS:
        bitmask = PGN_STYLE_STRIP_MARKS;
        break;
      case OPT_UNICODE:
        bitmask = PGN_STYLE_UNICODE;
        break;
      case OPT_SHOWDIAGRAM:
        bitmask = PGN_STYLE_DIAGRAM;
        break;
      case OPT_DIAGRAMS:
        // Plain-PGN spelling of -showDiagram; both set PGN_STYLE_DIAGRAM.
        bitmask = PGN_STYLE_DIAGRAM;
        break;
      case OPT_NAGCOMMENTS:
        bitmask = PGN_STYLE_NAG_COMMENTS;
        break;
      default: // unreachable!
        return errorResult(ti, "Invalid option.");
      };
      if (bitmask > 0) {
        if (value) {
          g->AddPgnStyle(bitmask);
        } else {
          g->RemovePgnStyle(bitmask);
        }
      }
    }
    thisArg += 2;
  }

  char old_language = language;
  if (english)
    language = 0;
  std::pair<const char *, unsigned> pgnBuf = g->WriteToPGN(lineWidth);
  language = old_language;
  Tcl_AppendResult(ti, pgnBuf.first, nullptr);
  return TCL_OK;
}

//~~~~~~~ DEPRECATED ~~~~~~
// sc_game_pop:
//    Restores the last game saved with sc_game_push.
int sc_game_pop(ClientData, Tcl_Interp *, int, const char **) {
  if (db->deprecated_push_pop.game) {
    delete db->game;
    db->game = db->deprecated_push_pop.game;
    db->gameAltered = db->deprecated_push_pop.altered;
    // gameNumber names game: restoring one without the other would answer
    // sc_game number with the game the push borrowed over.
    db->gameNumber = db->deprecated_push_pop.number;
    db->deprecated_push_pop.game = nullptr;
  } else {
    ASSERT(0);
  }
  return TCL_OK;
}

//~~~~~~~ DEPRECATED ~~~~~~
// sc_game_push:
//    Saves the current game and pushes a new empty game onto
//    the game state stack.
//    If the optional argument "copy" is present, the new game will be
//    a copy of the current game.
int sc_game_push(ClientData, Tcl_Interp *, int argc, const char **argv) {
  bool copy = false;

  if (argc > 2 && !strcmp(argv[2], "copy")) {
    copy = true;
  } else if (argc > 2 && !strcmp(argv[2], "copyfast")) {
    copy = true;
  }

  Game *g = (copy) ? db->game->clone() : new Game;
  if (db->deprecated_push_pop.game) {
    ASSERT(0);
    delete db->deprecated_push_pop.game;
  }
  db->deprecated_push_pop = {db->game, db->gameAltered, db->gameNumber};
  db->game = g;
  db->gameAltered = false;
  if (!copy)
    db->gameNumber = -1; // An empty game is not the one that was open.

  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_game_save:
//    Saves the current game. If the parameter is 0, a NEW
//    game is added; otherwise, that game number is REPLACED.
int sc_game_save(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  auto dbase = db;
  Game *currGame = db->game;
  if (argc == 4) {
    dbase = DBasePool::getBase(strGetUnsigned(argv[3]));
    if (dbase == 0)
      return errorResult(ti, "Invalid database number.");
  } else if (argc != 3) {
    return errorResult(ti, "Usage: sc_game save <gameNumber> [targetbaseId]");
  }

  gamenumT gnum = strGetUnsigned(argv[2]);
  if (gnum == 0) {
    gnum = INVALID_GAMEID;
  } else {
    gnum -= 1;
    const IndexEntry *ieOld = dbase->getIndexEntry_bounds(gnum);
    if (ieOld == 0)
      return ERROR_BadArg;
    // User-settable flags were stored in currGame when the game
    // was loaded, but the user may have changed them.
    char buf[IndexEntry::IDX_NUM_FLAGS + 1];
    ieOld->GetFlagStr(buf, "WBMENPTKQ!?U123456");
    currGame->SetScidFlags(buf);
  }
  auto location = currGame->currentLocation();
  errorT res = dbase->saveGame(currGame, gnum);
  currGame->restoreLocation(location);
  if (res == OK) {
    if (gnum == INVALID_GAMEID && db == dbase) {
      // Saved new game, so set gameNumber to the saved game number:
      db->gameNumber = db->numGames() - 1;
    }
    db->gameAltered = false;
  }

  return UI_Result(ti, res);
  ;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_game_startBoard:
//    Sets the starting position from a FEN string.
//    If there is no FEN string argument, a boolean value is
//    returned indicating whether the current game starts with
//    a setup position.
int sc_game_startBoard(ClientData, Tcl_Interp *ti, int argc,
                       const char **argv) {
  if (argc == 2) {
    return UI_Result(ti, OK, db->game->HasNonStandardStart());
  } else if (argc != 3) {
    return errorResult(ti, "Usage: sc_game startBoard <fenString>");
  }
  const char *str = argv[2];
  auto err = db->game->SetStartFen(str);
  if (err != OK)
    return errorResult(ti, "Invalid FEN string.");

  db->gameAltered = true;
  return UI_Result(ti, OK);
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_game_strip:
//    Strips all comments, variations or annotations from a game.
int sc_game_strip(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  if (argc == 3 && !strcmp("variations", argv[2])) {
    db->game->strip(true, false, false);
  } else if (argc == 3 && !strcmp("comments", argv[2])) {
    db->game->strip(false, true, true);
  } else if (argc == 3 && !strcmp("commentsnonag", argv[2])) {
    db->game->strip(false, true, false);
  } else {
    return errorResult(ti, "Usage: sc_game strip [comments|variations|commentsnonag]");
  }
  db->gameAltered = true;
  return UI_Result(ti, OK);
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
//    Returns summary information of the specified game:
//    its players, site, etc; or its moves; or all its boards
//    positions.
UI_res_t sc_base_gamesummary(const scidBaseT &base, UI_handle_t ti, int argc,
                             const char **argv) {
  const char *usage = "Usage: sc_base gamesummary baseId gameNum";
  if (argc != 4)
    return UI_Result(ti, ERROR_BadArg, usage);

  Game *g = scratchGame;
  gamenumT gnum = strGetUnsigned(argv[3]);
  if (gnum > 0) {
    auto ie = base.getIndexEntry_bounds(gnum - 1);
    if (!ie || base.getGame(*ie, *scratchGame) != OK) {
      return UI_Result(ti, ERROR_BadArg, usage);
    }
  } else {
    g = base.game;
  }

  UI_List res(3);

  // Return header summary if requested:
  DString dstr;
  dstr.Append(g->GetWhiteStr());
  eloT elo = g->GetWhiteElo();
  if (elo > 0) {
    dstr.Append(" (", elo, ")");
  }
  dstr.Append("  --  ", g->GetBlackStr());
  elo = g->GetBlackElo();
  if (elo > 0) {
    dstr.Append(" (", elo, ")");
  }
  dstr.Append("\n", g->GetEventStr());
  const char *round = g->GetRoundStr();
  if (!strIsUnknownName(round)) {
    dstr.Append(" (", round, ")");
  }
  dstr.Append("  ", g->GetSiteStr(), "\n");
  char dateStr[20];
  date_DecodeToString(g->GetDate(), dateStr);
  // Remove ".??" or ".??.??" from end of date:
  if (dateStr[4] == '.' && dateStr[5] == '?') {
    dateStr[4] = 0;
  }
  if (dateStr[7] == '.' && dateStr[8] == '?') {
    dateStr[7] = 0;
  }
  dstr.Append(dateStr, "  ");
  dstr.Append(RESULT_LONGSTR[g->GetResult()]);
  ecoT eco = g->GetEco();
  if (eco != 0) {
    ecoStringT ecoStr;
    eco_ToExtendedString(eco, ecoStr);
    dstr.Append("  ", ecoStr);
  }
  res.push_back(dstr.Data());

  // Here, a list of the boards or moves is requested:
  const auto n_moves = g->GetNumHalfMoves() + 1;
  UI_List boards(n_moves);
  UI_List moves(n_moves);
  auto location = g->currentLocation();
  g->MoveToStart();
  do {
    char boardStr[100];
    g->GetCurrentPos()->MakeLongStr(boardStr);
    boards.push_back(boardStr);

    colorT toMove = g->GetCurrentPos()->GetToMove();
    uint moveCount = g->GetCurrentPos()->GetFullMoveCount();
    char san[20];
    g->GetSAN(san);
    if (san[0] != 0) {
      char temp[40];
      if (toMove == WHITE) {
        sprintf(temp, "%u.%s", moveCount, san);
      } else {
        strCopy(temp, san);
      }
      byte *nags = g->GetNextNags();
      if (*nags != 0) {
        for (uint nagCount = 0; nags[nagCount] != 0; nagCount++) {
          char nagstr[20];
          game_printNag(nags[nagCount], nagstr, true, PGN_FORMAT_Plain);
          if (nagCount > 0 || (nagstr[0] != '!' && nagstr[0] != '?')) {
            strAppend(temp, " ");
          }
          strAppend(temp, nagstr);
        }
      }
      moves.push_back(temp);
    } else {
      moves.push_back(RESULT_LONGSTR[g->GetResult()]);
    }

  } while (g->MoveForward() == OK);
  g->restoreLocation(location);

  res.push_back(boards);
  res.push_back(moves);
  return UI_Result(ti, OK, res);
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_game_tags:
//   Get, set or reload the current game tags, or share them
//   with another game.
int sc_game_tags(ClientData cd, Tcl_Interp *ti, int argc, const char **argv) {
  const char *options[] = {"get", "set", "reload", "share", nullptr};
  enum { OPT_GET, OPT_SET, OPT_RELOAD, OPT_SHARE };

  int index = -1;
  if (argc >= 3) {
    index = strUniqueMatch(argv[2], options);
  }

  switch (index) {
  case OPT_GET:
    return sc_game_tags_get(cd, ti, argc, argv);
  case OPT_SET:
    return sc_game_tags_set(cd, ti, argc, argv);
  case OPT_RELOAD:
    return sc_game_tags_reload(cd, ti, argc, argv);
  case OPT_SHARE:
    return sc_game_tags_share(cd, ti, argc, argv);
  default:
    return InvalidCommand(ti, "sc_game tags", options);
  }
  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_game_tags_get:
//    Gets a tag for the active game given its name.
//    Valid names are:  Event, Site, Date, Round, White, Black,
//       WhiteElo, BlackElo, ECO, Extra.
//    All except the last (Extra) return the tag value as a string.
//    For "Extra", the function returns all the extra tags as one long
//    string, in PGN format, one tag per line.
int sc_game_tags_get(ClientData, Tcl_Interp *ti, int argc, const char **argv) {

  static const char *options[] = {
      "Event",      "Site",       "Date",  "Year",   "Month",    "Day",
      "Round",      "White",      "Black", "Result", "WhiteElo", "BlackElo",
      "WhiteRType", "BlackRType", "ECO",   "EDate",  "EYear",    "EMonth",
      "EDay",       "Extra",      nullptr};
  enum {
    T_Event,
    T_Site,
    T_Date,
    T_Year,
    T_Month,
    T_Day,
    T_Round,
    T_White,
    T_Black,
    T_Result,
    T_WhiteElo,
    T_BlackElo,
    T_WhiteRType,
    T_BlackRType,
    T_ECO,
    T_EDate,
    T_EYear,
    T_EMonth,
    T_EDay,
    T_Extra
  };

  const char *usage = "Usage: sc_game tags get [-last] <tagName>";
  const char *tagName;
  Game *g = db->game;

  if (argc < 4 || argc > 5) {
    return errorResult(ti, usage);
  }
  tagName = argv[3];
  if (argc == 5) {
    if (!strEqual(argv[3], "-last")) {
      return errorResult(ti, usage);
    }
    tagName = argv[4];
    if (db->numGames() > 0) {
      g = scratchGame;
      const IndexEntry *ie = db->getIndexEntry(db->numGames() - 1);
      if (db->getGame(*ie, *g) != OK) {
        return errorResult(ti, "Error reading game file.");
      }
    }
  }
  const char *s;
  int index = strExactMatch(tagName, options);

  switch (index) {
  case T_Event:
    s = g->GetEventStr();
    if (!s) {
      s = "?";
    }
    Tcl_AppendResult(ti, s, nullptr);
    break;

  case T_Site:
    s = g->GetSiteStr();
    if (!s) {
      s = "?";
    }
    Tcl_AppendResult(ti, s, nullptr);
    break;

  case T_Date: {
    char dateStr[20];
    date_DecodeToString(g->GetDate(), dateStr);
    Tcl_AppendResult(ti, dateStr, nullptr);
  } break;

  case T_Year:
    return setUintResult(ti, date_GetYear(g->GetDate()));

  case T_Month:
    return setUintWidthResult(ti, date_GetMonth(g->GetDate()), 2);

  case T_Day:
    return setUintWidthResult(ti, date_GetDay(g->GetDate()), 2);

  case T_Round:
    s = g->GetRoundStr();
    if (!s) {
      s = "?";
    }
    Tcl_AppendResult(ti, s, nullptr);
    break;

  case T_White:
    s = g->GetWhiteStr();
    if (!s) {
      s = "?";
    }
    Tcl_AppendResult(ti, s, nullptr);
    break;

  case T_Black:
    s = g->GetBlackStr();
    if (!s) {
      s = "?";
    }
    Tcl_AppendResult(ti, s, nullptr);
    break;

  case T_Result:
    return UI_Result(ti, OK, std::string(1, RESULT_CHAR[g->GetResult()]));

  case T_WhiteElo:
    return setUintResult(ti, g->GetWhiteElo());

  case T_BlackElo:
    return setUintResult(ti, g->GetBlackElo());

  case T_WhiteRType:
    return setResult(ti, ratingTypeNames[g->GetWhiteRatingType()]);

  case T_BlackRType:
    return setResult(ti, ratingTypeNames[g->GetBlackRatingType()]);

  case T_ECO: {
    ecoStringT ecoStr;
    eco_ToExtendedString(g->GetEco(), ecoStr);
    Tcl_AppendResult(ti, ecoStr, nullptr);
    break;
  }

  case T_EDate: {
    char dateStr[20];
    date_DecodeToString(g->GetEventDate(), dateStr);
    Tcl_AppendResult(ti, dateStr, nullptr);
  } break;

  case T_EYear:
    return setUintResult(ti, date_GetYear(g->GetEventDate()));

  case T_EMonth:
    return setUintWidthResult(ti, date_GetMonth(g->GetEventDate()), 2);

  case T_EDay:
    return setUintWidthResult(ti, date_GetDay(g->GetEventDate()), 2);

  case T_Extra:
    for (auto &tag : g->GetExtraTags()) {
      Tcl_AppendResult(ti, tag.first.c_str(), " \"", tag.second.c_str(), "\"\n",
                       nullptr);
    }
    break;

  default: // Not a valid tag name.
    return InvalidCommand(ti, "sc_game tags get", options);
  }

  return TCL_OK;
}

static uint strGetRatingType(const char *name) {
  uint i = 0;
  while (ratingTypeNames[i] != nullptr) {
    if (strEqual(name, ratingTypeNames[i])) {
      return i;
    }
    i++;
  }
  return 0;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_game_tags_set:
//    Set the standard tags for this game.
//    Args are: event, site, date, round, white, black, result,
//              whiteElo, whiteRatingType, blackElo, blackRatingType, Eco,
//              eventdate.
//    Last arg is the non-standard tags, a string of lines in the format:
//        [TagName "TagValue"]
int sc_game_tags_set(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  const char *options[] = {"-event",
                           "-site",
                           "-date",
                           "-round",
                           "-white",
                           "-black",
                           "-result",
                           "-whiteElo",
                           "-whiteRatingType",
                           "-blackElo",
                           "-blackRatingType",
                           "-eco",
                           "-eventdate",
                           "-extra",
                           nullptr};
  enum {
    T_EVENT,
    T_SITE,
    T_DATE,
    T_ROUND,
    T_WHITE,
    T_BLACK,
    T_RESULT,
    T_WHITE_ELO,
    T_WHITE_RTYPE,
    T_BLACK_ELO,
    T_BLACK_RTYPE,
    T_ECO,
    T_EVENTDATE,
    T_EXTRA
  };

  int arg = 3;
  if (((argc - arg) % 2) != 0) {
    return errorResult(ti, "Odd number of parameters.");
  }

  // Process each pair of parameters:
  while (arg + 1 < argc) {
    int index = strUniqueMatch(argv[arg], options);
    const char *value = argv[arg + 1];
    arg += 2;

    switch (index) {
    case T_EVENT:
      db->game->SetEventStr(value);
      break;
    case T_SITE:
      db->game->SetSiteStr(value);
      break;
    case T_DATE:
      db->game->SetDate(date_EncodeFromString(value));
      break;
    case T_ROUND:
      db->game->SetRoundStr(value);
      break;
    case T_WHITE:
      db->game->SetWhiteStr(value);
      break;
    case T_BLACK:
      db->game->SetBlackStr(value);
      break;
    case T_RESULT:
      db->game->SetResult(strGetResult(value));
      break;
    case T_WHITE_ELO:
      db->game->SetWhiteElo(strGetUnsigned(value));
      break;
    case T_WHITE_RTYPE:
      db->game->SetWhiteRatingType(strGetRatingType(value));
      break;
    case T_BLACK_ELO:
      db->game->SetBlackElo(strGetUnsigned(value));
      break;
    case T_BLACK_RTYPE:
      db->game->SetBlackRatingType(strGetRatingType(value));
      break;
    case T_ECO:
      db->game->SetEco(eco_FromString(value));
      break;
    case T_EVENTDATE:
      db->game->SetEventDate(date_EncodeFromString(value));
      break;
    case T_EXTRA: {
      // Add all the nonstandard tags:
      db->game->ClearExtraTags();

      Tcl_Obj *list = Tcl_NewStringObj(value, -1);
      Tcl_IncrRefCount(list);

      decltype(Tcl_GetCharLength(nullptr)) objc; // size type changed with Tcl9
      Tcl_Obj **objv;
      // Usage :: sc_game tags set -extra [ list "Annotator \"boob [sc_pos
      // moveNumber]\"" ]
      if (Tcl_ListObjGetElements(ti, list, &objc, &objv) != TCL_OK) {
        Tcl_DecrRefCount(list);
        return errorResult(ti, "Error parsing extra tags.");
      }
      // Extract each tag-value pair and add it to the game:
      for (auto it = objv, end = objv + objc; it != end; ++it) {
        decltype(objc) n;
        decltype(objv) v;
        // We expect a pair. Invalid entries are ignored.
        if (Tcl_ListObjGetElements(ti, *it, &n, &v) == TCL_OK && n == 2) {
          db->game->addTag(Tcl_GetString(v[0]), Tcl_GetString(v[1]));
        }
      }
      Tcl_DecrRefCount(list);
    } break;
    default:
      return InvalidCommand(ti, "sc_game tags set", options);
    }
  }

  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_game_tags_reload:
//    Reloads the tags (White, Black, Event,Site, etc) for a game.
//    Useful when a name that may occur in the current game has been
//    edited.
int sc_game_tags_reload(ClientData, Tcl_Interp *, int, const char **) {
  if (!db->inUse || db->gameNumber < 0) {
    return TCL_OK;
  }
  const auto ie = db->getIndexEntry(db->gameNumber);
  db->game->LoadStandardTags(*ie, db->tagRoster(*ie));
  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_game_tags_share:
//    Shares tags between two games, updating one where the other
//    has more complete or better information.
//
//    This is mainly useful for combining the header information
//    of a pair of twins before deleting one of them. For example,
//    one may have a less complete date while the other may have
//    no ratings or an unknown ("?") round value.
//
//    If the subcommand parameter is "check", a list is returned
//    with a multiple of four elements, each set of four indicating
//    a game number, the tag that will be changed, the old value,
//    and the new value. If the parameter is "update", the changes
//    will be made and the empty string is returned.
int sc_game_tags_share(ClientData, Tcl_Interp *ti, int argc,
                       const char **argv) {
  const char *usage =
      "Usage: sc_game tags share [check|update] <gameNumber1> <gameNumber2>";
  if (argc != 6) {
    return errorResult(ti, usage);
  }
  bool updateMode = false;
  if (strIsPrefix(argv[3], "check")) {
    updateMode = false;
  } else if (strIsPrefix(argv[3], "update")) {
    updateMode = true;
  } else {
    return errorResult(ti, usage);
  }
  // Get the two game numbers, which should be different and non-zero.
  uint gn1 = strGetUnsigned(argv[4]);
  uint gn2 = strGetUnsigned(argv[5]);
  if (gn1 == 0) {
    return TCL_OK;
  }
  if (gn2 == 0) {
    return TCL_OK;
  }
  if (gn1 == gn2) {
    return TCL_OK;
  }
  if (gn1 > db->numGames()) {
    return TCL_OK;
  }
  if (gn2 > db->numGames()) {
    return TCL_OK;
  }

  // Do nothing if the base is not writable:
  if (!db->inUse || db->isReadOnly()) {
    return TCL_OK;
  }

  // Make a local copy of each index entry:
  IndexEntry ie1 = *(db->getIndexEntry(gn1 - 1));
  IndexEntry ie2 = *(db->getIndexEntry(gn2 - 1));
  bool updated1 = false;
  bool updated2 = false;

  // Share dates if appropriate:
  char dateStr1[16];
  char dateStr2[16];
  dateT date1 = ie1.GetDate();
  dateT date2 = ie2.GetDate();
  date_DecodeToString(date1, dateStr1);
  date_DecodeToString(date2, dateStr2);
  strTrimDate(dateStr1);
  strTrimDate(dateStr2);
  if (date1 == 0) {
    *dateStr1 = 0;
  }
  if (date2 == 0) {
    *dateStr2 = 0;
  }
  // Check if one date is a prefix of the other:
  if (!strEqual(dateStr1, dateStr2) && strIsPrefix(dateStr1, dateStr2)) {
    // Copy date grom game 2 to game 1:
    if (updateMode) {
      ie1.SetDate(date2);
      updated1 = true;
    } else {
      appendUintElement(ti, gn1);
      Tcl_AppendElement(ti, "Date");
      Tcl_AppendElement(ti, dateStr1);
      Tcl_AppendElement(ti, dateStr2);
    }
  }
  if (!strEqual(dateStr1, dateStr2) && strIsPrefix(dateStr2, dateStr1)) {
    // Copy date grom game 1 to game 2:
    if (updateMode) {
      ie2.SetDate(date1);
      updated2 = true;
    } else {
      appendUintElement(ti, gn2);
      Tcl_AppendElement(ti, "Date");
      Tcl_AppendElement(ti, dateStr2);
      Tcl_AppendElement(ti, dateStr1);
    }
  }

  // Check if an event name can be updated:
  idNumberT event1 = ie1.GetEvent();
  idNumberT event2 = ie2.GetEvent();
  const char *eventStr1 = db->getNameBase()->GetName(NAME_EVENT, event1);
  const char *eventStr2 = db->getNameBase()->GetName(NAME_EVENT, event2);
  bool event1empty = strEqual(eventStr1, "") || strEqual(eventStr1, "?");
  bool event2empty = strEqual(eventStr2, "") || strEqual(eventStr2, "?");
  if (event1empty && !event2empty) {
    // Copy event from event 2 to game 1:
    if (updateMode) {
      ie1.SetEvent(event2);
      updated1 = true;
    } else {
      appendUintElement(ti, gn1);
      Tcl_AppendElement(ti, "Event");
      Tcl_AppendElement(ti, eventStr1);
      Tcl_AppendElement(ti, eventStr2);
    }
  }
  if (event2empty && !event1empty) {
    // Copy event from game 1 to game 2:
    if (updateMode) {
      ie2.SetEvent(event1);
      updated2 = true;
    } else {
      appendUintElement(ti, gn2);
      Tcl_AppendElement(ti, "Event");
      Tcl_AppendElement(ti, eventStr2);
      Tcl_AppendElement(ti, eventStr1);
    }
  }

  // Check if a round name can be updated:
  idNumberT round1 = ie1.GetRound();
  idNumberT round2 = ie2.GetRound();
  const char *roundStr1 = db->getNameBase()->GetName(NAME_ROUND, round1);
  const char *roundStr2 = db->getNameBase()->GetName(NAME_ROUND, round2);
  bool round1empty = strEqual(roundStr1, "") || strEqual(roundStr1, "?");
  bool round2empty = strEqual(roundStr2, "") || strEqual(roundStr2, "?");
  if (round1empty && !round2empty) {
    // Copy round from game 2 to game 1:
    if (updateMode) {
      ie1.SetRound(round2);
      updated1 = true;
    } else {
      appendUintElement(ti, gn1);
      Tcl_AppendElement(ti, "Round");
      Tcl_AppendElement(ti, roundStr1);
      Tcl_AppendElement(ti, roundStr2);
    }
  }
  if (round2empty && !round1empty) {
    // Copy round from game 1 to game 2:
    if (updateMode) {
      ie2.SetRound(round1);
      updated2 = true;
    } else {
      appendUintElement(ti, gn2);
      Tcl_AppendElement(ti, "Round");
      Tcl_AppendElement(ti, roundStr2);
      Tcl_AppendElement(ti, roundStr1);
    }
  }

  // Check if Elo ratings can be shared:
  eloT welo1 = ie1.GetWhiteElo();
  eloT belo1 = ie1.GetBlackElo();
  eloT welo2 = ie2.GetWhiteElo();
  eloT belo2 = ie2.GetBlackElo();
  if (welo1 == 0 && welo2 != 0) {
    // Copy White rating from game 2 to game 1:
    if (updateMode) {
      ie1.SetWhiteElo(welo2);
      updated1 = true;
    } else {
      appendUintElement(ti, gn1);
      Tcl_AppendElement(ti, "WhiteElo");
      appendUintElement(ti, welo1);
      appendUintElement(ti, welo2);
    }
  }
  if (welo2 == 0 && welo1 != 0) {
    // Copy White rating from game 1 to game 2:
    if (updateMode) {
      ie2.SetWhiteElo(welo1);
      updated2 = true;
    } else {
      appendUintElement(ti, gn2);
      Tcl_AppendElement(ti, "WhiteElo");
      appendUintElement(ti, welo2);
      appendUintElement(ti, welo1);
    }
  }
  if (belo1 == 0 && belo2 != 0) {
    // Copy Black rating from game 2 to game 1:
    if (updateMode) {
      ie1.SetBlackElo(belo2);
      updated1 = true;
    } else {
      appendUintElement(ti, gn1);
      Tcl_AppendElement(ti, "BlackElo");
      appendUintElement(ti, belo1);
      appendUintElement(ti, belo2);
    }
  }
  if (belo2 == 0 && belo1 != 0) {
    // Copy Black rating from game 1 to game 2:
    if (updateMode) {
      ie2.SetBlackElo(belo1);
      updated2 = true;
    } else {
      appendUintElement(ti, gn2);
      Tcl_AppendElement(ti, "BlackElo");
      appendUintElement(ti, belo2);
      appendUintElement(ti, belo1);
    }
  }

  if (!updateMode)
    return TCL_OK;

  auto duplicates = db->extractDuplicates();
  errorT err1 = OK;
  errorT err2 = OK;
  if (updated1) {
    Game game;
    err1 = db->getGame(ie1, game);
    if (err1 == OK) {
      err1 = db->saveGame(&game, gn1 - 1);
    }
  }
  if (updated2) {
    Game game;
    err2 = db->getGame(ie2, game);
    if (err2 == OK) {
      err2 = db->saveGame(&game, gn2 - 1);
    }
  }
  db->setDuplicates(std::move(duplicates));
  return UI_Result(ti, err1 != OK ? err1 : err2);
}

//////////////////////////////////////////////////////////////////////
///  INFO functions
static bool date_ValidString(const char *str) {
  uint maxValues[3] = {YEAR_MAX, 12, 31};

  // Check year, then month, then day:
  for (uint i = 0; i < 3; i++) {
    uint maxValue = maxValues[i];
    bool seenQuestion, seenDigit, seenOther;
    seenQuestion = seenDigit = seenOther = false;
    const char *start = str;
    while (*str != 0 && *str != '.') {
      char ch = *str;
      if (ch >= '0' && ch <= '9') {
        seenDigit = true;
      } else if (ch == '?') {
        seenQuestion = true;
      } else {
        seenOther = true;
      }
      str++;
    }
    // Here, we should have seen question marks or digits, not both:
    if (seenOther) {
      return false;
    }
    if (seenQuestion && seenDigit) {
      return false;
    }
    if (seenDigit) {
      // Check that the value is not too large:
      uint value = strGetUnsigned(start);
      if (value > maxValue) {
        return false;
      }
    }
    if (*str == 0) {
      return true;
    } else {
      str++;
    }
  }
  return false;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_info:
//    General Scid Information commands.
int sc_info(ClientData cd, Tcl_Interp *ti, int argc, const char **argv) {
  static const char *options[] = {
      "clipbase", "decimal",   "priority", "html",     "limit", "ratings",
      "suffix",   "validDate", "version",  "language", nullptr};
  enum {
    INFO_CLIPBASE,
    INFO_DECIMAL,
    INFO_PRIORITY,
    INFO_HTML,
    INFO_LIMIT,
    INFO_RATINGS,
    INFO_SUFFIX,
    INFO_VALIDDATE,
    INFO_VERSION,
    INFO_LANGUAGE
  };
  int index = -1;

  if (argc > 1) {
    index = strUniqueMatch(argv[1], options);
  }

  switch (index) {
  case INFO_CLIPBASE:
    return UI_Result(ti, OK, DBasePool::getClipBase());

  case INFO_DECIMAL:
    if (argc >= 3) {
      decimalPointChar = argv[2][0];
    } else {
      return UI_Result(ti, OK, std::string(1, decimalPointChar));
    }
    break;

  case INFO_PRIORITY:
    return sc_info_priority(cd, ti, argc, argv);

  case INFO_HTML:
    if (argc >= 3) {
      htmlDiagStyle = strGetUnsigned(argv[2]);
    } else {
      return setUintResult(ti, htmlDiagStyle);
    }
    break;

  case INFO_LIMIT:
    return sc_info_limit(cd, ti, argc, argv);

  case INFO_RATINGS: // List of all recognised rating types.
  {
    uint i = 0;
    while (ratingTypeNames[i] != nullptr) {
      Tcl_AppendElement(ti, (char *)ratingTypeNames[i]);
      i++;
    }
  } break;

  case INFO_VALIDDATE:
    if (argc != 3) {
      return errorResult(ti, "Usage: sc_info validDate <datestring>");
    }
    return UI_Result(ti, OK, date_ValidString(argv[2]));

  case INFO_VERSION:
    if (argc >= 3 && strIsPrefix(argv[2], "date")) {
      setResult(ti, SCID_BUILD_DATE);
    } else {
      setResult(ti, SCID_VERSION_STRING);
    }
    break;
  case INFO_LANGUAGE:
    if (argc != 3) {
      return errorResult(ti, "Usage: sc_info language <lang>");
    }
    if (strcmp(argv[2], "en") == 0) {
      language = 0;
    }
    if (strcmp(argv[2], "fr") == 0) {
      language = 1;
    }
    if (strcmp(argv[2], "es") == 0) {
      language = 2;
    }
    if (strcmp(argv[2], "de") == 0) {
      language = 3;
    }
    if (strcmp(argv[2], "it") == 0) {
      language = 4;
    }
    if (strcmp(argv[2], "ne") == 0) {
      language = 5;
    }
    if (strcmp(argv[2], "cz") == 0) {
      language = 6;
    }
    if (strcmp(argv[2], "hu") == 0) {
      language = 7;
    }
    if (strcmp(argv[2], "no") == 0) {
      language = 8;
    }
    if (strcmp(argv[2], "sw") == 0) {
      language = 9;
    }
    if (strcmp(argv[2], "ca") == 0) {
      language = 10;
    }
    if (strcmp(argv[2], "fi") == 0) {
      language = 11;
    }
    if (strcmp(argv[2], "gr") == 0) {
      language = 12;
    }
    if (strcmp(argv[2], "pt") == 0) {
      language = 13;
    }
    if (strcmp(argv[2], "he") == 0) {
      language = 14;
    }
    if (strcmp(argv[2], "swa") == 0) {
      language = 15;
    }
    if (strcmp(argv[2], "hi") == 0) {
      language = 16;
    }
    if (strcmp(argv[2], "uk") == 0) {
      language = 17;
    }
    if (strcmp(argv[2], "bn") == 0) {
      language = 18;
    }
    if (strcmp(argv[2], "ko") == 0) {
      language = 19;
    }
    if (strcmp(argv[2], "ja") == 0) {
      language = 20;
    }
    if (strcmp(argv[2], "zh") == 0) {
      language = 21;
    }
    if (strcmp(argv[2], "ro") == 0) {
      language = 22;
    }
    if (strcmp(argv[2], "bg") == 0) {
      language = 23;
    }
    if (strcmp(argv[2], "da") == 0) {
      language = 24;
    }

    break;
  default:
    return InvalidCommand(ti, "sc_info", options);
  };

  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_info limit:
//    Limits that Scid imposes.
int sc_info_limit(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  static const char *options[] = {"elo", "year", "bases", "epd", nullptr};
  enum { LIM_ELO, LIM_YEAR, LIM_BASES, LIM_EPD };
  int index = -1;
  int result = 0;

  if (argc == 3) {
    index = strUniqueMatch(argv[2], options);
  }

  switch (index) {
  case LIM_ELO:
    result = MAX_ELO;
    break;

  case LIM_YEAR:
    result = YEAR_MAX;
    break;

  case LIM_BASES:
    // How many databases the Ctrl+digit shortcuts address, not a cap on how
    // many can be open (the pool grows; see dbasepool.cpp).
    result = BASE_SHORTCUT_SLOTS;
    break;

  case LIM_EPD:
    result = MAX_EPD;
    break;

  default:
    return UI_Result(ti, ERROR_BadArg,
                     "Usage: sc_info limit <elo|year|bases|epd>");
  }

  return UI_Result(ti, OK, result);
}

/// EPD functions

// sc_epd_open: Open or create an EPD file.
static int sc_epd_open(Tcl_Interp* ti, int argc, const char** argv, bool create) {
	if (argc != 3) {
		return errorResult(ti, "Usage: sc_epd create|open <filename>");
	}
	const char* filename = argv[2];

	// Check not already open.
	for (int i = 0; i < MAX_EPD; i++) {
		if (epdBooks[i] && strEqual(filename, epdBooks[i]->getFileName())) {
			return errorResult(ti,
			                   "The EPD file you selected is already open.");
		}
	}

	// Find a free slot.
	int freeID = -1;
	for (int i = 0; i < MAX_EPD; i++) {
		if (epdBooks[i] == nullptr) {
			freeID = i;
			break;
		}
	}
	if (freeID == -1) {
		return errorResult(ti,
		                   "Too many EPD files are open; close one first.");
	}

	auto* pb = new EpdBook;
	epdBooks[freeID] = pb;
	pb->setFileName(filename);

	errorT err = create ? pb->writeFile() : pb->readFile();
	if (err != OK) {
		delete pb;
		epdBooks[freeID] = nullptr;
		Tcl_AppendResult(ti, "Unable to ",
		                 create ? "create" : "open",
		                 " EPD file: ", filename, nullptr);
		return TCL_ERROR;
	}
	return setIntResult(ti, freeID + 1);
}

// sc_epd_deepest: Returns the deepest ply matching any EPD position.
static int sc_epd_deepest(Tcl_Interp* ti, int epdID) {
	EpdBook* pb = epdBooks[epdID];
	uint ply = 0;
	auto location = db->game->currentLocation();
	db->game->MoveToStart();
	do {
		if (pb->find(db->game->GetCurrentPos(), nullptr)) {
			ply = db->game->GetCurrentPly();
		}
	} while (db->game->MoveForward() == OK);
	db->game->restoreLocation(location);
	return setUintResult(ti, ply);
}

// sc_epd_moves: Returns legal SAN moves whose destinations exist as entries.
static int sc_epd_moves(Tcl_Interp* ti, int epdID) {
	EpdBook* pb = epdBooks[epdID];
	Position* gamePos = db->game->GetCurrentPos();

	Position scratch = *gamePos;
	MoveList moveList;
	gamePos->GenerateMoves(&moveList);

	for (uint i = 0; i < moveList.Size(); i++) {
		auto* smPtr = moveList.Get(i);
		scratch.DoSimpleMove(smPtr);
		if (pb->find(&scratch, nullptr)) {
			char sanStr[20];
			gamePos->MakeSANString(smPtr, sanStr, SAN_MATETEST);
			Tcl_AppendElement(ti, sanStr);
		}
		scratch.UndoSimpleMove(*smPtr);
	}
	return TCL_OK;
}

static int sc_epd_set(Tcl_Interp*, int epdID, const char* text) {
	EpdBook* pb = epdBooks[epdID];
	pb->insert(db->game->GetCurrentPos(), text);
	return TCL_OK;
}

static int sc_epd_write(Tcl_Interp* ti, int epdID) {
	if (epdBooks[epdID]->writeFile() != OK) {
		return errorResult(ti, "Error writing EPD file.");
	}
	return TCL_OK;
}

// sc_epd: Scid EPD (position) file functions.
int sc_epd(ClientData cd, Tcl_Interp* ti, int argc, const char** argv) {
	static const char* options[] = {"altered", "available", "close",   "create",
	                                "deepest", "get",       "load",    "moves",
	                                "name",    "next",      "open",    "prev",
	                                "readonly","remove",    "set",     "size",
	                                "strip",   "write",     "exists",  "index",
	                                nullptr};
	enum {
		EPD_ALTERED,  EPD_AVAILABLE, EPD_CLOSE,  EPD_CREATE,
		EPD_DEEPEST,  EPD_GET,       EPD_LOAD,   EPD_MOVES,
		EPD_NAME,     EPD_NEXT,      EPD_OPEN,   EPD_PREV,
		EPD_READONLY, EPD_REMOVE,    EPD_SET,    EPD_SIZE,
		EPD_STRIP,    EPD_WRITE,     EPD_EXISTS, EPD_INDEX
	};
	int index = -1;
	if (argc > 1) {
		index = strUniqueMatch(argv[1], options);
	}
	if (index < 0) {
		return InvalidCommand(ti, "sc_epd", options);
	}

	if (index == EPD_AVAILABLE) {
		uint avail = 0;
		for (int i = 0; i < MAX_EPD; i++) {
			if (epdBooks[i] == nullptr) {
				avail++;
			}
		}
		return setUintResult(ti, avail);
	}
	if (index == EPD_OPEN) {
		return sc_epd_open(ti, argc, argv, false);
	}
	if (index == EPD_CREATE) {
		return sc_epd_open(ti, argc, argv, true);
	}

	int epdID = -1;
	if (argc >= 3) {
		epdID = strGetInteger(argv[2]) - 1;
	}
	if (epdID < 0 || epdID >= MAX_EPD || epdBooks[epdID] == nullptr) {
		Tcl_AppendResult(ti, "Error: sc_epd ", options[index],
		                 ": invalid EPD ID number", nullptr);
		return TCL_ERROR;
	}

	switch (index) {
	case EPD_ALTERED:
		return UI_Result(ti, OK, epdBooks[epdID]->isAltered());

	case EPD_CLOSE:
		delete epdBooks[epdID];
		epdBooks[epdID] = nullptr;
		break;

	case EPD_DEEPEST:
		return sc_epd_deepest(ti, epdID);

	case EPD_GET: {
		const char* text = nullptr;
		if (epdBooks[epdID]->find(db->game->GetCurrentPos(), &text)) {
			Tcl_AppendResult(ti, text, nullptr);
		}
		break;
	}

	case EPD_LOAD: {
		if (argc != 4) {
			return errorResult(ti, "Usage: sc_epd load <epdID> <index>");
		}
		int idx = strGetInteger(argv[3]);
		Position pos;
		if (epdBooks[epdID]->loadByIndex(&pos, idx)) {
			db->game->Clear();
			db->gameNumber = -1;
			db->game->SetStartPos(pos);
			db->gameAltered = true;
		}
		break;
	}

	case EPD_MOVES:
		return sc_epd_moves(ti, epdID);

	case EPD_NAME:
		Tcl_AppendResult(ti, epdBooks[epdID]->getFileName(), nullptr);
		break;

	case EPD_NEXT: {
		Position pos;
		if (epdBooks[epdID]->findNext(&pos, true)) {
			db->game->Clear();
			db->gameNumber = -1;
			db->game->SetStartPos(pos);
			db->gameAltered = true;
		}
		break;
	}

	case EPD_PREV: {
		Position pos;
		if (epdBooks[epdID]->findNext(&pos, false)) {
			db->game->Clear();
			db->gameNumber = -1;
			db->game->SetStartPos(pos);
			db->gameAltered = true;
		}
		break;
	}

	case EPD_READONLY:
		return UI_Result(ti, OK, epdBooks[epdID]->isReadOnly());

	case EPD_REMOVE: {
		if (argc != 4) {
			return errorResult(ti,
			    "Usage: sc_epd remove <epdID> <index>");
		}
		int idx = strGetInteger(argv[3]);
		if (idx < 0 || static_cast<uint>(idx) >= epdBooks[epdID]->size()) {
			return errorResult(ti, "Error: sc_epd remove: index out of range");
		}
		epdBooks[epdID]->removeByIndex(static_cast<uint>(idx));
		break;
	}

	case EPD_SET:
		if (argc != 4) {
			return errorResult(ti, "Usage: sc_epd set <epdID> <text>");
		}
		return sc_epd_set(ti, epdID, argv[3]);

	case EPD_SIZE:
		return setUintResult(ti, epdBooks[epdID]->size());

	case EPD_STRIP:
		if (argc != 4) {
			return errorResult(ti,
			                   "Usage: sc_epd strip <epdID> <epdcode>");
		}
		return setUintResult(
		    ti, epdBooks[epdID]->stripOpcode(argv[3]));

	case EPD_WRITE:
		return sc_epd_write(ti, epdID);

	case EPD_EXISTS:
		return UI_Result(
		    ti, OK,
		    epdBooks[epdID]->find(db->game->GetCurrentPos(), nullptr));

	case EPD_INDEX: {
		EpdBook* pb = epdBooks[epdID];
		if (argc == 3) {
			return setIntResult(
			    ti, pb->getIndex(db->game->GetCurrentPos()));
		} else if (argc == 4) {
			return setIntResult(
			    ti, pb->setIndex(strGetUnsigned(argv[3])));
		} else {
			return errorResult(
			    ti, "Usage: sc_epd index <epdID> [<index>]");
		}
	}

	default:
		ASSERT(0);
	}
	return TCL_OK;
}


//////////////////////////////////////////////////////////////////////
//  MOVE functions
int sc_move(ClientData cd, Tcl_Interp *ti, int argc, const char **argv) {
  static const char *options[] = {"add",    "addSan",  "back", "end",
                                  "endVar", "forward", "pgn",  "ply",
                                  "start",  nullptr};
  enum {
    MOVE_ADD,
    MOVE_ADDSAN,
    MOVE_BACK,
    MOVE_END,
    MOVE_ENDVAR,
    MOVE_FORWARD,
    MOVE_PGN,
    MOVE_PLY,
    MOVE_START
  };
  int index = -1;

  if (argc > 1) {
    index = strUniqueMatch(argv[1], options);
  }

  switch (index) {
  case MOVE_ADD:
    return sc_move_add(cd, ti, argc, argv);

  case MOVE_ADDSAN:
    return sc_move_addSan(cd, ti, argc, argv);

  case MOVE_BACK:
    return sc_move_back(cd, ti, argc, argv);

  case MOVE_END:
    db->game->MoveToEnd();
    break;

  case MOVE_ENDVAR:
    while (db->game->MoveForward() == OK) {
    }
    break;

  case MOVE_FORWARD:
    return sc_move_forward(cd, ti, argc, argv);

  case MOVE_PGN:
    return sc_move_pgn(cd, ti, argc, argv);

  case MOVE_PLY:
    if (argc == 3) {
      db->game->MoveToPly(strGetUnsigned(argv[2]));
      return UI_Result(ti, OK);
    }
    return errorResult(ti, "Usage: sc_move ply <plynumber>");

  case MOVE_START:
    db->game->MoveToStart();
    break;

  default:
    return InvalidCommand(ti, "sc_move", options);
  }

  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_move_add: takes a move specified by three parameters
//      (square square promo) and adds it to the game.
int sc_move_add(ClientData, Tcl_Interp *ti, int argc, const char **argv) {

  if (argc != 5) {
    return errorResult(ti, "Usage: sc_move add <sq> <sq> <promo>");
  }

  uint sq1 = strGetUnsigned(argv[2]);
  uint sq2 = strGetUnsigned(argv[3]);
  uint promo = strGetUnsigned(argv[4]);
  if (promo == 0) {
    promo = EMPTY;
  }

  char s[8];
  s[0] = square_FyleChar(sq1);
  s[1] = square_RankChar(sq1);
  s[2] = square_FyleChar(sq2);
  s[3] = square_RankChar(sq2);
  if (promo == EMPTY) {
    s[4] = 0;
  } else {
    s[4] = piece_Char(promo);
    s[5] = 0;
  }
  simpleMoveT sm;
  Position *pos = db->game->GetCurrentPos();
  errorT err = pos->ReadCoordMove(&sm, s, s[4] == 0 ? 4 : 5, true);
  if (err == OK) {
    err = db->game->AddMove(sm);
    if (err == OK) {
      db->gameAltered = true;
      return TCL_OK;
    }
  }
  return errorResult(ti, "Error adding move.");
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_move_addSan:
//    Takes moves in regular SAN (e.g. "e4" or "Nbd2") or UCI (e.g. "e2e4")
//    and adds them to the game. The moves can be in one large string, separate
//    list elements, or a mixture of both. Move numbers are ignored
//    but variations/comments/annotations are parsed and added.
int sc_move_addSan(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  PgnParseLog parser;
  for (int i = 2; i < argc; ++i) {
    db->gameAltered = true;
    if (!pgnParseGame(argv[i], std::strlen(argv[i]), *db->game, parser))
      return UI_Result(ti, ERROR_InvalidMove, argv[i]);
  }
  return UI_Result(ti, OK);
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_move_back:
//    Moves back a specified number of moves (default = 1 move).
int sc_move_back(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  int numMovesTakenBack = 0;
  int count = 1;
  if (argc > 2) {
    count = strGetInteger(argv[2]);
    // if (count < 1) { count = 1; }
  }

  for (int i = 0; i < count; i++) {
    if (db->game->MoveBackup() != OK) {
      break;
    }
    numMovesTakenBack++;
  }

  setUintResult(ti, numMovesTakenBack);
  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_move_forward:
//    Moves forward a specified number of moves (default = 1 move).
int sc_move_forward(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  int numMovesMade = 0;
  int count = 1;
  if (argc > 2) {
    count = strGetInteger(argv[2]);
    // Do we want to allow moving forward 0 moves? Yes, I think so.
    // if (count < 1) { count = 1; }
  }

  for (int i = 0; i < count; i++) {
    if (db->game->MoveForward() != OK) {
      break;
    }
    numMovesMade++;
  }

  setUintResult(ti, numMovesMade);
  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_move_pgn:
//    Get or set the current board to the position closest to
//    the specified place in the PGN output (given as a byte count
//    from the start of the output).
int sc_move_pgn(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  if (argc == 2)
    return UI_Result(ti, OK, db->game->GetLocationInPGN());

  if (argc != 3) {
    return errorResult(ti, "Usage: sc_move pgn [offset]");
  }

  uint offset = strGetUnsigned(argv[2]);
  db->game->MoveToLocationInPGN(offset);
  return TCL_OK;
}

//////////////////////////////////////////////////////////////////////
//  POSITION functions

int sc_pos(ClientData cd, Tcl_Interp *ti, int argc, const char **argv) {
  static const char *options[] = {
      "addNag",    "analyze",        "bestSquare", "board",       "clearNags",
      "fen",       "getComment",     "getNags",    "hash",        "html",
      "isAt",      "isCheck",        "isLegal",    "isPromotion", "moveNumber",
      "pgnOffset", "setComment",     "side",       "moves",       "location",
      "attacks",   "getPrevComment", "coordToSAN", "isMate", nullptr};
  enum {
    POS_ADDNAG,
    POS_ANALYZE,
    POS_BESTSQ,
    POS_BOARD,
    POS_CLEARNAGS,
    POS_FEN,
    POS_GETCOMMENT,
    POS_GETNAGS,
    POS_HASH,
    POS_HTML,
    POS_ISAT,
    POS_ISCHECK,
    POS_ISLEGAL,
    POS_ISPROMO,
    POS_MOVENUM,
    POS_PGNOFFSET,
    POS_SETCOMMENT,
    POS_SIDE,
    POS_MOVES,
    LOCATION,
    POS_ATTACKS,
    POS_GETPREVCOMMENT,
    POS_COORDTOSAN,
    POS_ISMATE
  };

  char boardStr[200];
  int index = -1;
  if (argc > 1) {
    index = strUniqueMatch(argv[1], options);
  }

  switch (index) {
  case POS_ADDNAG:
    return sc_pos_addNag(cd, ti, argc, argv);

  case POS_ANALYZE:
    return sc_pos_analyze(cd, ti, argc, argv);

  case POS_BESTSQ:
    return sc_pos_bestSquare(cd, ti, argc, argv);

  case POS_BOARD:
    if (argc == 2) {
      db->game->currentPos()->MakeLongStr(boardStr);
      return UI_Result(ti, OK, boardStr);
    }
    if (argc == 4) {
      Position pos;
      if (auto err = pos.ReadFromFENorUCI(argv[2]))
        return UI_Result(ti, err);

      auto game = Game();
      game.SetStartPos(pos);
      if (const auto len = std::strlen(argv[3])) {
        PgnParseLog pgn;
        if (!pgnParseGame(argv[3], len, game, pgn))
          return UI_Result(ti, ERROR_InvalidMove);
      }

      game.MoveToEnd();
      game.currentPos()->MakeLongStr(boardStr);
      char lastmove[8] = {};
      game.GetPrevMoveUCI(lastmove);
      UI_List result(2);
      result.push_back(boardStr);
      result.push_back(lastmove);
      return UI_Result(ti, OK, result);
    }
    return UI_Result(ti, ERROR_BadArg, "sc_pos board [startpos moves]");

  case POS_CLEARNAGS:
    db->game->ClearNags();
    db->gameAltered = true;
    break;

  case POS_FEN:
    db->game->GetCurrentPos()->PrintFEN(boardStr);
    Tcl_AppendResult(ti, boardStr, nullptr);
    break;

  case POS_GETCOMMENT:
    const char *tempStr;
    tempStr = db->game->GetMoveComment();
    if (tempStr) {
      Tcl_AppendResult(ti, tempStr, nullptr);
    }
    break;

  case POS_GETPREVCOMMENT: {
    auto comments = db->game->previousComments();
    UI_List res(2);
    res.push_back(comments.first);
    res.push_back(comments.second);
    return UI_Result(ti, OK, res);
  }
  case POS_GETNAGS:
    return sc_pos_getNags(cd, ti, argc, argv);

  case POS_HASH:
    return sc_pos_hash(cd, ti, argc, argv);

  case POS_HTML:
    return sc_pos_html(cd, ti, argc, argv);

  case POS_ISAT:
    return sc_pos_isAt(cd, ti, argc, argv);

  case POS_ISCHECK:
    return UI_Result(ti, OK, db->game->GetCurrentPos()->IsKingInCheck());

  case POS_ISLEGAL:
    return sc_pos_isLegal(cd, ti, argc, argv);

  case POS_ISPROMO:
    return sc_pos_isPromo(cd, ti, argc, argv);

  case POS_MOVES:
    return sc_pos_moves(ti, argc, argv);

  case POS_MOVENUM:
    // This used to return:
    //     (db->game->GetCurrentPly() + 2) / 2
    // but that value is wrong for games with non-standard
    // start positions. The correct value to return is:
    //     db->game->GetCurrentPos()->GetFullMoveCount()
    return setUintResult(ti, db->game->GetCurrentPos()->GetFullMoveCount());

  case POS_PGNOFFSET:
    setUintResult(ti, db->game->GetPgnOffset());
    break;

  case POS_SETCOMMENT:
    return sc_pos_setComment(cd, ti, argc, argv);

  case POS_SIDE:
    setResult(ti, (db->game->GetCurrentPos()->GetToMove() == WHITE) ? "white"
                                                                    : "black");
    break;

  case LOCATION:
    return UI_Result(ti, OK, db->game->GetCurrentPly());

  case POS_ATTACKS: {
    Position pos(*db->game->GetCurrentPos());
    for (colorT c = WHITE; c <= BLACK; c++) {
      for (uint i = 0; i < pos.GetCount(c); i++) {
        squareT sq = pos.GetList(c)[i];
        pos.SetToMove(color_Flip(c));
        int att = pos.TreeCalcAttacks(sq);
        if (att) {
          appendUintElement(ti, sq);
          if (att > 1)
            Tcl_AppendElement(ti, "green");
          else if (att > 0)
            Tcl_AppendElement(ti, "yellow");
          else
            Tcl_AppendElement(ti, "red");
        }
      }
    }
  } break;

  case POS_ISMATE:
    return UI_Result(ti, OK, db->game->GetCurrentPos()->IsKingInMate());

  case POS_COORDTOSAN: {
    if (argc != 4)
      return UI_Result(ti, ERROR_BadArg,
                       "Usage: sc_pos coordToSAN position moves");

    Position pos;
    if (auto err = pos.ReadFromFENorUCI(argv[2]))
      return UI_Result(ti, err);

    std::string sanMoves;
    auto res = pos.MakeCoordMoves(argv[3], std::strlen(argv[3]), &sanMoves);
    if (res != OK) { // If MakeCoordMoves failed, try if pgnParseGame works
      PgnParseLog log;
      Game game;
      if (pos.ReadFromFENorUCI(argv[2]) == OK &&
          (game.SetStartPos(pos), true) &&
          pgnParseGame(argv[3], std::strlen(argv[3]), game, log) &&
          !log.has_errors) {
        std::string moves;
        for (auto m = game.movetree(); !m->endMarker(); m = m->Next()) {
          if (!m->startMarker()) {
            char buf[8] = {' '};
            auto end = m->move().toLongNotation(buf + 1);
            moves.append(buf, end);
          }
        }
        std::string str;
        if (OK == pos.MakeCoordMoves(moves.data(), moves.size(), &str))
          return UI_Result(ti, OK, str);
      }
    }
    return UI_Result(ti, res, sanMoves);
  }

  default:
    return InvalidCommand(ti, "sc_pos", options);
  }

  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_pos_addNag:
//    Adds a NAG (annotation symbol) for the current move, or removes the move
//    mark (X) or the position mark (Y).
//    Returns 1 when the symbol was stored, 0 when the move has no room for it.
//    With -check nothing is written and the answer is whether it would be, so a
//    caller can decide whether to take an undo point before the change.
int sc_pos_addNag(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  const char *usage = "Usage: sc_pos addNag <nagvalue> ?-check?";
  if (argc != 3 && argc != 4) {
    return errorResult(ti, usage);
  }
  bool check = false;
  if (argc == 4) {
    if (strcmp(argv[3], "-check") != 0) {
      return errorResult(ti, usage);
    }
    check = true;
  }
  const char *nagStr = argv[2];
  // -check answers without writing, and the removals are no exception: X and
  // Y report whether a mark of that class is on the move and leave it there.
  if (check && (strcmp(nagStr, "X") == 0 || strcmp(nagStr, "Y") == 0)) {
    const bool isMoveNag = strcmp(nagStr, "X") == 0;
    for (auto nags = db->game->GetNags(); *nags != 0; ++nags) {
      if (isMoveNag ? (*nags >= 1 && *nags <= 6) : (*nags >= 10 && *nags <= 21)) {
        return UI_Result(ti, OK, true);
      }
    }
    return UI_Result(ti, OK, false);
  }
  // A removal that takes a mark alters the game, exactly as an addition does:
  // without that the edit is unsaved and a game switch or an exit loses it.
  if (strcmp(nagStr, "X") == 0) {
    if (db->game->RemoveNag(true)) {
      db->gameAltered = true;
    }
    return TCL_OK;
  }
  if (strcmp(nagStr, "Y") == 0) {
    if (db->game->RemoveNag(false)) {
      db->gameAltered = true;
    }
    return TCL_OK;
  }
  byte nag = game_parseNag({nagStr, nagStr + std::strlen(nagStr)});
  if (nag == 0) {
    return UI_Result(ti, OK, false);
  }
  if (check) {
    return UI_Result(ti, OK, db->game->CanAddNag(nag));
  }
  if (db->game->AddNag(nag) != OK) {
    // The move is full and the symbol is new: nothing was stored, so nothing
    // was changed and no undo point is owed.
    return UI_Result(ti, OK, false);
  }
  db->gameAltered = true;
  return UI_Result(ti, OK, true);
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_pos_analyze:
//    Analyzes the current position for the specified number of
//    milliseconds.
//    Returns a two-element list containing the score in centipawns
//    (from the perspective of the side to move) and the best move.
//    If there are no legal moves, the second element is the empty string.
int sc_pos_analyze(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  const char *usage = "Usage: sc_pos analyze [<option> <value> ...]";

  uint searchTime = 1000;  // Default = 1000 milliseconds
  uint hashTableKB = 1024; // Default: one-megabyte hash table.
  uint pawnTableKB = 32;
  bool postMode = false;
  bool pruning = false;
  uint mindepth = 4; // will not check time until this depth is reached
  uint searchdepth = 0;

  static const char *options[] = {"-time",        "-hashkb",  "-pawnkb",
                                  "-post",        "-pruning", "-mindepth",
                                  "-searchdepth", nullptr};
  enum {
    OPT_TIME,
    OPT_HASH,
    OPT_PAWN,
    OPT_POST,
    OPT_PRUNING,
    OPT_MINDEPTH,
    OPT_SEARCHDEPTH
  };
  int arg = 2;
  while (arg + 1 < argc) {
    const char *option = argv[arg];
    const char *value = argv[arg + 1];
    arg += 2;
    int index = strUniqueMatch(option, options);
    switch (index) {
    case OPT_TIME:
      searchTime = strGetUnsigned(value);
      break;
    case OPT_HASH:
      hashTableKB = strGetUnsigned(value);
      break;
    case OPT_PAWN:
      pawnTableKB = strGetUnsigned(value);
      break;
    case OPT_POST:
      postMode = strGetBoolean(value);
      break;
    case OPT_PRUNING:
      pruning = strGetBoolean(value);
      break;
    case OPT_MINDEPTH:
      mindepth = strGetUnsigned(value);
      break;
    case OPT_SEARCHDEPTH:
      searchdepth = strGetUnsigned(value);
      break;
    default:
      return InvalidCommand(ti, "sc_pos analyze", options);
    }
  }
  if (arg != argc) {
    return errorResult(ti, usage);
  }

  // Generate all legal moves:
  Position *pos = db->game->GetCurrentPos();
  MoveList mlist;
  pos->GenerateMoves(&mlist);

  // Start the engine:
  Engine *engine = new Engine();
  engine->SetSearchTime(searchTime);
  engine->SetHashTableKilobytes(hashTableKB);
  engine->SetPawnTableKilobytes(pawnTableKB);
  engine->SetMinDepthCheckTime(mindepth);
  if (searchdepth > 0)
    engine->SetSearchDepth(searchdepth);
  engine->SetPosition(pos);
  engine->SetPostMode(postMode);
  engine->SetPruning(pruning);
  int score = engine->Think(&mlist);
  delete engine;

  char moveStr[20];
  moveStr[0] = 0;
  if (mlist.Size() > 0) {
    pos->MakeSANString(mlist.Get(0), moveStr, SAN_MATETEST);
  }
  UI_List res(2);
  res.push_back(score);
  res.push_back(moveStr);
  return UI_Result(ti, OK, res);
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_pos_bestSquare:
//    Takes a square and returns the best square that makes a move
//    with the given square. The square can be the from or to part of
//    a move. Used for smart move completion.
//    Returns -1 if no legal moves go to or from the square.
int sc_pos_bestSquare(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  if (argc != 3) {
    return errorResult(ti, "Usage: sc_pos bestSquare <square>");
  }

  Position *pos = db->game->GetCurrentPos();

  // Try to read the square parameter as algebraic ("h8") or numeric (63):
  squareT sq = strGetSquare(argv[2]);
  if (sq == NULL_SQUARE) {
    int sqInt = strGetInteger(argv[2]);
    if (sqInt >= 0 && sqInt <= 63) {
      sq = sqInt;
    }
  }
  if (sq == NULL_SQUARE) {
    return errorResult(ti, "Usage: sc_pos bestSquare <square>");
  }

  // Generate all legal moves:
  MoveList mlist;
  pos->GenerateMoves(&mlist);

  // Restrict the list of legal moves to contain only those that
  // move to or from the specified square:
  auto end = std::remove_if(mlist.begin(), mlist.end(), [&](auto const &sm) {
    return sm.from != sq && sm.to != sq;
  });
  mlist.resize(std::distance(mlist.begin(), end));

  // If no matching legal moves, return -1:
  if (mlist.Size() == 0) {
    return setResult(ti, "-1");
  }

  if (mlist.Size() > 1) {
    // We have more than one move to choose from, so first check
    // the ECO openings book (if it is loaded) to see if any move
    // in the list reaches an ECO position. If so, select the move
    // reaching the largest ECO code as the best move. If no ECO
    // position is found, do a small chess engine search to find
    // the best move.

    ecoT bestEco = ECO_None;
    ecoT secondBestEco = ECO_None;
    if (ecoBook != nullptr) {
      for (uint i = 0; i < mlist.Size(); i++) {
        pos->DoSimpleMove(*mlist.Get(i));
        ecoT eco = ecoBook->findECO(pos);
        pos->UndoSimpleMove(*mlist.Get(i));
        if (eco >= bestEco) {
          secondBestEco = bestEco;
          bestEco = eco;
          std::rotate(mlist.begin(), mlist.begin() + i, mlist.begin() + i + 1);
        }
      }
    }

    if (bestEco == ECO_None || bestEco == secondBestEco) {
      // No matching ECO position found, or a tie. So do a short
      // engine search to find the best move; 25 ms (= 1/40 s)
      // is enough to reach a few ply and select reasonable
      // moves but fast enough to seem almost instant. The
      // search promotes the best move to be first in the list.
      Engine *engine = new Engine();
      engine->SetSearchTime(25); // Do a 25 millisecond search
      engine->SetPosition(pos);
      engine->Think(&mlist);
      delete engine;
    }
  }

  // Now the best move is the first in the list, either because it
  // is the only move, or it reaches the largest ECO code, or because
  // the chess engine search selected it.
  // Find the other square in the best move and return it:

  simpleMoveT *sm = mlist.Get(0);
  ASSERT(sq == sm->from || sq == sm->to);
  squareT bestSq = sm->from;
  if (sm->from == sq) {
    bestSq = sm->to;
  }
  setUintResult(ti, bestSq);

  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_pos_getNags:
//    Get the NAGs for the current move.
int sc_pos_getNags(ClientData, Tcl_Interp *ti, int, const char **) {
  byte *nag = db->game->GetNags();
  if (nag[0] == 0) {
    return setResult(ti, "0");
  }
  while (*nag) {
    char temp[20];
    game_printNag(*nag, temp, true, PGN_FORMAT_Plain);
    Tcl_AppendResult(ti, temp, " ", nullptr);
    nag++;
  }

  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_pos_hash:
//   Returns the 32-bit hash value of the current position.
int sc_pos_hash(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  const char *usage = "Usage: sc_pos hash [full|pawn]";
  bool pawnHashOnly = false;
  if (argc > 3) {
    return errorResult(ti, usage);
  }
  if (argc == 3) {
    switch (argv[2][0]) {
    case 'f':
      pawnHashOnly = false;
      break;
    case 'p':
      pawnHashOnly = true;
      break;
    default:
      return errorResult(ti, usage);
    }
  }
  Position *pos = db->game->GetCurrentPos();
  uint hash = pos->HashValue();
  if (pawnHashOnly) {
    hash = pos->PawnHashValue();
  }
  return setUintResult(ti, hash);
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_pos_html:
//    Returns an HTML table representation of the board.
//    There are two styles: 0 (the default), which has
//    40x40 squares and images in a "bitmaps" subdirectory;
//    and style 1 which has 36x35 squares and images in
//    a "bitmaps/36x35" directory.
//    The directory can be overridden with the "-path" command.
int sc_pos_html(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  const char *usage =
      "Usage: sc_pos html [-flip <boolean>] [-path <path>] [<style:0|1>]";
  uint style = htmlDiagStyle;
  bool flip = false;
  int arg = 2;
  const char *path = nullptr;

  if (argc > arg + 1 && strEqual(argv[arg], "-flip")) {
    flip = strGetBoolean(argv[arg + 1]);
    arg += 2;
  }
  if (argc > arg + 1 && strEqual(argv[arg], "-path")) {
    path = argv[arg + 1];
    arg += 2;
  }
  if (argc < arg || argc > arg + 1) {
    return errorResult(ti, usage);
  }
  if (argc == arg + 1) {
    style = strGetUnsigned(argv[arg]);
  }

  DString *dstr = new DString;
  db->game->GetCurrentPos()->DumpHtmlBoard(dstr, style, path, flip);
  Tcl_AppendResult(ti, dstr->Data(), nullptr);
  delete dstr;
  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_pos_isAt: returns whether the position is at the
//   start or end of a move list, according to the arg value.
//   Valid arguments are: start, end, vstart and vend (or unique
//   abbreviations thereof).
int sc_pos_isAt(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  static const char *options[] = {"start", "end", "vstart", "vend", nullptr};
  enum { OPT_START, OPT_END, OPT_VSTART, OPT_VEND };
  int index = -1;
  if (argc == 3) {
    index = strUniqueMatch(argv[2], options);
  }

  switch (index) {
  case OPT_START:
    return UI_Result(ti, OK, db->game->AtStart());

  case OPT_END:
    return UI_Result(ti, OK, db->game->AtEnd());

  case OPT_VSTART:
    return UI_Result(ti, OK, db->game->AtVarStart());

  case OPT_VEND:
    return UI_Result(ti, OK, db->game->AtVarEnd());

  default:
    return errorResult(ti, "Usage: sc_pos isAt start|end|vstart|vend");
  }
  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_pos_isPromo:
//    Takes two squares (from and to, in either order) and
//    returns true if they represent a pawn promotion move.
int sc_pos_isPromo(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  if (argc != 4) {
    return errorResult(ti, "Usage: sc_pos isPromotion <square> <square>");
  }

  Position *pos = db->game->GetCurrentPos();
  int fromSq = strGetInteger(argv[2]);
  int toSq = strGetInteger(argv[3]);

  if (fromSq < A1 || fromSq > H8 || toSq < A1 || toSq > H8) {
    return errorResult(ti, "Usage: sc_pos isPromotion <square> <square>");
  }

  return UI_Result(ti, OK, pos->IsPromoMove((squareT)fromSq, (squareT)toSq));
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_pos_isLegal: returns true if the move between the two provided
//    squares (either could be the from square) is legal.
int sc_pos_isLegal(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  if (argc != 4) {
    return errorResult(ti, "Usage: sc_pos isLegal <square> <square>");
  }

  int sq1 = strGetInteger(argv[2]);
  int sq2 = strGetInteger(argv[3]);
  if (sq1 < 0 || sq1 > 63 || sq2 < 0 || sq2 > 63) {
    return UI_Result(ti, OK, false);
  }

  auto pos = db->game->GetCurrentPos();
  bool legal =
      pos->IsLegalMove(sq1, sq2, EMPTY) || pos->IsLegalMove(sq2, sq1, EMPTY) ||
      pos->IsLegalMove(sq1, sq2, QUEEN) || pos->IsLegalMove(sq2, sq1, QUEEN);
  return UI_Result(ti, OK, legal);
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_pos_moves: Return the list of legal moves in SAN notation
//
UI_res_t sc_pos_moves(UI_handle_t ti, int argc, const char **argv) {
  const char *usage = "Usage: sc_pos moves [bIncludeLongNotation]";
  if (argc != 2 && argc != 3)
    return UI_Result(ti, ERROR_BadArg, usage);

  bool coordMoves = argc == 3 && strGetBoolean(argv[2]);
  auto pos = db->game->GetCurrentPos();
  MoveList moves;
  pos->GenerateMoves(&moves);
  UI_List res(moves.Size() * (coordMoves ? 2 : 1));
  for (auto &sm : moves) {
    char buf[64];
    pos->MakeSANString(&sm, buf, SAN_CHECKTEST);
    res.push_back(buf);
    if (coordMoves) {
      *sm.toLongNotation(buf) = '\0';
      res.push_back(buf);
    }
  }
  return UI_Result(ti, OK, res);
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_pos_setComment:
//    Set the comment for the current move.
int sc_pos_setComment(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  if (argc != 3) {
    return errorResult(ti, "Usage: sc_pos setComment <comment-text>");
  }
  const char *str = argv[2];
  const char *oldComment = db->game->GetMoveComment();

  if (str[0] == 0 || (isspace((char)str[0]) && str[1] == 0)) {
    // No comment: nullify comment if necessary:
    if (oldComment != nullptr) {
      db->game->SetMoveComment(nullptr);
      db->gameAltered = true;
    }
  } else {
    // Only set the comment if it has actually changed:
    if (oldComment == nullptr || !strEqual(str, oldComment)) {
      db->game->SetMoveComment(str);
      db->gameAltered = true;
    }
  }
  return TCL_OK;
}

//////////////////////////////////////////////////////////////////////
//   NAME commands

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_name_correct:
//    Corrects specified names in the database.
int sc_name_correct(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  nameT nt = NAME_INVALID;
  if (argc == 4) {
    nt = NameBase::NameTypeFromString(argv[2]);
  }

  if (!NameBase::IsValidNameType(nt)) {
    return errorResult(ti, "Usage: sc_name correct p|e|s|r <corrections>");
  }

  const char *str = argv[3];
  char oldName[512];
  char newName[512];
  char birth[128];
  char death[128];
  char line[512];
  uint errorCount = 0;
  uint correctionCount = 0;
  uint badDateCount = 0;

  auto dbase = db;
  const NameBase *nb = dbase->getNameBase();
  std::vector<idNumberT> oldIDs;
  std::vector<std::string> newNames;
  struct Entry {
    idNumberT new_id;
    dateT birth;
    dateT death;
  };
  std::unordered_map<idNumberT, Entry> corrections;

  while (*str != 0) {
    uint length = 0;
    while (*str != 0 && *str != '\n') {
      if (length < 511) {
        line[length++] = *str;
      }
      str++;
    }
    line[length] = 0;
    if (*str == '\n') {
      str++;
    }
    // Now parse oldName and newName out of line, if the
    // line starts with a double-quote:
    char *s = line;
    if (*s != '"') {
      continue;
    }
    birth[0] = 0;
    death[0] = 0;
    int dummyCount = 0;
    if (sscanf(line, "\"%[^\"]\" >> \"%[^\"]\" (%d)  %[0-9.?]--%[0-9.?]",
               oldName, newName, &dummyCount, birth, death) < 2) {
      continue;
    }

    correctionCount++;

    // Find oldName in the NameBase:
    idNumberT oldID = 0;
    if (nb->FindExactName(nt, oldName, &oldID) != OK) {
      errorCount++;
      continue;
    }

    oldIDs.emplace_back(oldID);
    newNames.emplace_back(newName);
    corrections[oldID] = {oldID, date_EncodeFromString(birth),
                          date_EncodeFromString(death)};
  }

  auto initNewIDs = [&](auto const &v_ids) {
    ASSERT(v_ids.size() == oldIDs.size());
    const auto size = std::min(v_ids.size(), oldIDs.size());
    for (size_t i = 0; i < size; ++i) {
      const auto oldID = oldIDs[i];
      corrections[oldID].new_id = v_ids[i];
    }
  };

  auto entry_op = [&](idNumberT oldID, const IndexEntry &ie) {
    auto it = corrections.find(oldID);
    if (it == corrections.end())
      return oldID;

    auto const &el = it->second;
    dateT date = ie.GetDate();
    if (date != ZERO_DATE) {
      if (date < el.birth || (el.death != ZERO_DATE && date > el.death)) {
        ++badDateCount;
        return oldID;
      }
    }
    return el.new_id;
  };

  Progress progress = UI_CreateProgress(ti);
  auto changes = dbase->transformNames(nt, dbase->getFilter("all"), progress,
                                       newNames, initNewIDs, entry_op);

  UI_List res(4);
  res.push_back(correctionCount);
  res.push_back(errorCount);
  res.push_back(changes.second);
  res.push_back(badDateCount);
  return UI_Result(ti, changes.first, res);
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_name_edit: edits a name in the NameBase. This requires
//    writing the entire index file, since the ID number of
//    the edited name will change.
//    A rating, date or eventdate can also be edited.
//
//    1st arg: player|event|site|round|rating|date|edate
//    2nd arg: "all" / "filter" / "crosstable" (which games to edit)
//    3rd arg: name to edit.
//    4th arg: new name -- it might already exist in the namebase.
int sc_name_edit(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  const char *usage = "Usage: sc_name edit <type> <oldName> <newName>";
  const char *options[] = {"player", "event", "site",  "round",
                           "rating", "date",  "edate", nullptr};
  enum {
    OPT_PLAYER,
    OPT_EVENT,
    OPT_SITE,
    OPT_ROUND,
    OPT_RATING,
    OPT_DATE,
    OPT_EVENTDATE
  };

  scidBaseT *dbase = db;
  int option = -1;
  if (argc > 2) {
    option = strUniqueMatch(argv[2], options);
  }

  nameT nt = NAME_PLAYER;
  switch (option) {
  case OPT_PLAYER:
    nt = NAME_PLAYER;
    break;
  case OPT_EVENT:
    nt = NAME_EVENT;
    break;
  case OPT_SITE:
    nt = NAME_SITE;
    break;
  case OPT_ROUND:
    nt = NAME_ROUND;
    break;
  case OPT_RATING:
    break;
  case OPT_DATE:
    break;
  case OPT_EVENTDATE:
    break;
  default:
    return errorResult(ti, usage);
  }

  if (option == OPT_RATING) {
    if (argc != 7) {
      return errorResult(ti, usage);
    }
  } else {
    if (argc != 6) {
      return errorResult(ti, usage);
    }
  }

  enum { EDIT_ALL, EDIT_FILTER, EDIT_CTABLE };
  int editSelection = EDIT_ALL;
  switch (argv[3][0]) {
  case 'a':
    editSelection = EDIT_ALL;
    break;
  case 'f':
    editSelection = EDIT_FILTER;
    break;
  case 'c':
    editSelection = EDIT_CTABLE;
    break;
  default:
    return errorResult(ti, usage);
  }

  const char *oldName = argv[4];
  const char *newName = argv[5];
  dateT oldDate = ZERO_DATE;
  dateT newDate = ZERO_DATE;
  eloT newRating = 0;
  byte newRatingType = 0;
  if (option == OPT_RATING) {
    newRating = strGetUnsigned(argv[5]);
    newRatingType = strGetRatingType(argv[6]);
  }
  if (option == OPT_DATE || option == OPT_EVENTDATE) {
    oldDate = date_EncodeFromString(argv[4]);
    newDate = date_EncodeFromString(argv[5]);
  }

  // Find the existing name(s) in the namebase.  A '*' in oldName is a
  // wildcard: "1*" matches every name starting with 1, "*Whelan" matches
  // every name ending in Whelan, and "*" matches all names.  Matching is
  // case-sensitive, like the exact match.
  idNumberT newID = 0;
  idNumberT oldID = 0;
  bool wildcard = false;
  std::unordered_set<idNumberT> wildcardIDs;
  if (option != OPT_DATE && option != OPT_EVENTDATE) {
    wildcard = (std::strchr(oldName, '*') != nullptr);
    if (wildcard) {
      auto const &names = dbase->getNameBase()->getNames()[nt];
      for (auto const &[name, id] : names) {
        if (strWildcardMatch(oldName, name))
          wildcardIDs.insert(id);
      }
      if (wildcardIDs.empty())
        return UI_Result(ti, OK, 0);
    } else if (dbase->getNameBase()->FindExactName(nt, oldName, &oldID) !=
               OK) {
      return UI_Result(ti, OK, 0);
    }
  }

  // Set up crosstable game criteria if necessary:
  idNumberT eventId = 0, siteId = 0;
  dateT eventDate = 0;
  if (editSelection == EDIT_CTABLE) {
    Game *g = dbase->game;
    auto nb = dbase->getNameBase();
    if (nb->FindExactName(NAME_EVENT, g->GetEventStr(), &eventId) != OK)
      return UI_Result(ti, OK, 0);
    if (nb->FindExactName(NAME_SITE, g->GetSiteStr(), &siteId) != OK)
      return UI_Result(ti, OK, 0);
    eventDate = g->GetEventDate();
  }
  auto inCTable = [&](const IndexEntry &ie) {
    if (editSelection != EDIT_CTABLE)
      return true;
    return isCrosstableGame(&ie, siteId, eventId, eventDate);
  };

  std::string filter =
      (editSelection == EDIT_FILTER) ? "dbfilter" : dbase->newFilter();
  auto hf = dbase->getFilter(filter);
  auto prg = UI_CreateProgress(ti);
  std::pair<errorT, size_t> changes;
  switch (option) {
  case OPT_DATE:
    changes = dbase->transformIndex(hf, prg, [&](IndexEntry &ie) {
      if (ie.GetDate() == oldDate && inCTable(ie)) {
        ie.SetDate(newDate);
        return true;
      }
      return false;
    });
    break;
  case OPT_EVENTDATE:
    changes = dbase->transformIndex(hf, prg, [&](IndexEntry &ie) {
      if (ie.GetEventDate() == oldDate && inCTable(ie)) {
        ie.SetEventDate(newDate);
        return true;
      }
      return false;
    });
    break;

  case OPT_RATING:
    changes = dbase->transformIndex(hf, prg, [&](IndexEntry &ie) {
      bool bTB = inCTable(ie);
      bool bWH = wildcard ? (wildcardIDs.count(ie.GetWhite()) != 0)
                          : (ie.GetWhite() == oldID);
      bool bBK = wildcard ? (wildcardIDs.count(ie.GetBlack()) != 0)
                          : (ie.GetBlack() == oldID);
      if (bTB && (bWH || bBK)) {
        if (bWH) {
          ie.SetWhiteElo(newRating);
          ie.SetWhiteRatingType(newRatingType);
        }
        if (bBK) {
          ie.SetBlackElo(newRating);
          ie.SetBlackRatingType(newRatingType);
        }
        return true;
      }
      return false;
    });
    break;

  default:
    changes = dbase->transformNames(
        nt, hf, prg, std::vector<std::string>(1, newName),
        [&](const std::vector<idNumberT> &v) {
          newID = v.front(); // store the newID
        },
        [&](idNumberT id, const IndexEntry &ie) {
          bool matches = wildcard ? (wildcardIDs.count(id) != 0)
                                  : (id == oldID);
          return (matches && inCTable(ie)) ? newID : id;
        });
  }

  if (editSelection != EDIT_FILTER)
    dbase->deleteFilter(filter.c_str());

  return UI_Result(ti, changes.first, changes.second);
}
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_name_retrievename:
//    Check for the right name in spellcheck and return it.
UI_res_t sc_name_retrievename(UI_handle_t ti, const SpellChecker &sp, int argc,
                              const char **argv) {
  const char *usageStr = "Usage: sc_name retrievename <player>";
  if (argc != 3) {
    return errorResult(ti, usageStr);
  }
  std::vector<const char *> res = sp.find(NAME_PLAYER, argv[argc - 1]);
  return UI_Result(ti, OK, (res.size() == 1) ? res[0] : "");
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_name_elo:
//    Search for Elo-Ratings in spellcheck file.
static UI_res_t sc_name_elo(UI_handle_t ti, const SpellChecker &sp, int argc,
                            const char **argv) {
  auto usage = "Usage: sc_name elo [year] <player>";
  if (argc < 3 || argc > 4)
    return UI_Result(ti, ERROR_BadArg, usage);

  const char *playerName = argv[argc - 1];
  uint startYear = (argc == 4) ? strGetUnsigned(argv[2]) : 1900;

  UI_List res(YEAR_MAX * 12 * 2);
  if (auto vElo = sp.getPlayerElo(playerName)) {
    for (uint year = startYear; year < YEAR_MAX; year++) {
      for (uint month = 1; month < 13; month++) {
        if (eloT elo = vElo->getElo(DATE_MAKE(year, month, 15))) {
          char temp[500];
          std::snprintf(temp, sizeof(temp), "%4u.%02u", year,
                        (month - 1) * 100 / 12);
          res.push_back(temp);
          std::snprintf(temp, sizeof(temp), "%4u", elo);
          res.push_back(temp);
        }
      }
    }
  }
  return UI_Result(ti, OK, res);
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_name_info:
//    Prints information given a player name. Reports on the players
//    success rate with white and black, common openings by ECO code,
int sc_name_info(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  static char *lastPlayerName = nullptr;
  const char *usageStr = "Usage: sc_name info [-htext] <player>";

  if (argc != 3 && argc != 4) {
    return errorResult(ti, usageStr);
  }

  bool htextOutput = false;
  bool setFilter = false;   // Set filter to games by this player
  bool setOpponent = false; // Set filter to games vs this opponent
  bool filter[NUM_COLOR_TYPES][NUM_RESULT_TYPES] = {
      {false, false, false, false}, {false, false, false, false}};

  if (argc == 4) {
    const char *opt = argv[2];
    if (strIsPrefix("-h", opt) && strIsPrefix(opt, "-htext")) {
      htextOutput = true;
    } else if (opt[0] == '-' && (opt[1] == 'f' || opt[1] == 'o')) {
      if (opt[1] == 'f') {
        setFilter = true;
      } else {
        setOpponent = true;
      }
      // Parse filter options: a = all, w = wins, d = draws, l = losses
      // for White, and capitalise those for Black.
      const char *fopt = opt + 2;
      while (*fopt != 0) {
        switch (*fopt) {
        case 'a': // All White games:
          filter[WHITE][RESULT_White] = true;
          filter[WHITE][RESULT_Draw] = true;
          filter[WHITE][RESULT_Black] = true;
          filter[WHITE][RESULT_None] = true;
          break;
        case 'A': // All Black games:
          filter[BLACK][RESULT_White] = true;
          filter[BLACK][RESULT_Draw] = true;
          filter[BLACK][RESULT_Black] = true;
          filter[BLACK][RESULT_None] = true;
          break;
        case 'w': // White wins:
          filter[WHITE][RESULT_White] = true;
          break;
        case 'W': // Black wins:
          filter[BLACK][RESULT_White] = true;
          break;
        case 'd': // White draws:
          filter[WHITE][RESULT_Draw] = true;
          break;
        case 'D': // Black draws:
          filter[BLACK][RESULT_Draw] = true;
          break;
        case 'l': // White losses:
          filter[WHITE][RESULT_Black] = true;
          break;
        case 'L': // Black losses:
          filter[BLACK][RESULT_Black] = true;
          break;
        default:
          return errorResult(ti, usageStr);
        }
        fopt++;
      }
    } else {
      return errorResult(ti, usageStr);
    }
  }

  // Set up player name:
  const char *playerName = argv[argc - 1];
  if (strEqual(playerName, "")) {
    if (lastPlayerName != nullptr) {
      playerName = lastPlayerName;
    }
  } else {
    if (lastPlayerName != nullptr) {
      delete[] lastPlayerName;
    }
    lastPlayerName = strDuplicate(playerName);
  }

  // Try to find player name in this database:
  idNumberT id = 0;
  if (db->getNameBase()->FindExactName(NAME_PLAYER, playerName, &id) != OK) {
    Tcl_AppendResult(ti, "The name \"", playerName,
                     "\" does not exist in this database.", nullptr);
    return TCL_OK;
  }

  // Try to find opponent in this database:
  idNumberT opponentId = 0;
  const char *opponent = nullptr;
  if (strEqual(playerName, db->game->GetWhiteStr())) {
    opponent = db->game->GetBlackStr();
  } else if (strEqual(playerName, db->game->GetBlackStr())) {
    opponent = db->game->GetWhiteStr();
  }

  if (opponent != nullptr) {
    if (db->getNameBase()->FindExactName(NAME_PLAYER, opponent, &opponentId) !=
        OK) {
      opponent = nullptr;
    }
  }

  enum { STATS_ALL = 0, STATS_FILTER, STATS_OPP };

  uint whitescore[3][NUM_RESULT_TYPES];
  uint blackscore[3][NUM_RESULT_TYPES];
  uint bothscore[3][NUM_RESULT_TYPES];
  uint whitecount[3] = {0};
  uint blackcount[3] = {0};
  uint totalcount[3] = {0};
  for (uint stat = STATS_ALL; stat <= STATS_OPP; stat++) {
    for (resultT r = 0; r < NUM_RESULT_TYPES; r++) {
      whitescore[stat][r] = 0;
      blackscore[stat][r] = 0;
      bothscore[stat][r] = 0;
    }
  }

  uint ecoCount[NUM_COLOR_TYPES][50];
  uint ecoScore[NUM_COLOR_TYPES][50];
  for (uint ecoGroup = 0; ecoGroup < 50; ecoGroup++) {
    ecoCount[WHITE][ecoGroup] = ecoCount[BLACK][ecoGroup] = 0;
    ecoScore[WHITE][ecoGroup] = ecoScore[BLACK][ecoGroup] = 0;
  }

  dateT firstGameDate = ZERO_DATE;
  dateT lastGameDate = ZERO_DATE;

  if (setFilter || setOpponent)
    db->dbFilter->Fill(0);

  for (uint i = 0, n = db->numGames(); i < n; i++) {
    const IndexEntry *ie = db->getIndexEntry(i);
    ecoT ecoCode = ie->GetEcoCode();
    int ecoClass = -1;
    if (ecoCode != ECO_None) {
      ecoStringT ecoStr;
      eco_ToBasicString(ecoCode, ecoStr);
      if (ecoStr[0] != 0) {
        ecoClass = ((ecoStr[0] - 'A') * 10) + (ecoStr[1] - '0');
        if (ecoClass < 0 || ecoClass >= 50) {
          ecoClass = -1;
        }
      }
    }

    resultT result = ie->GetResult();
    idNumberT whiteId = ie->GetWhite();
    idNumberT blackId = ie->GetBlack();
    dateT date = ZERO_DATE;

    // Track statistics as white and black:
    if (whiteId == id) {
      date = ie->GetDate();
      if (ecoClass >= 0) {
        ecoCount[WHITE][ecoClass]++;
        ecoScore[WHITE][ecoClass] += RESULT_SCORE[result];
      }
      whitescore[STATS_ALL][result]++;
      bothscore[STATS_ALL][result]++;
      whitecount[STATS_ALL]++;
      totalcount[STATS_ALL]++;
      if (db->dbFilter->Get(i) > 0) {
        whitescore[STATS_FILTER][result]++;
        bothscore[STATS_FILTER][result]++;
        whitecount[STATS_FILTER]++;
        totalcount[STATS_FILTER]++;
      }
      if (opponent != nullptr && blackId == opponentId) {
        whitescore[STATS_OPP][result]++;
        bothscore[STATS_OPP][result]++;
        whitecount[STATS_OPP]++;
        totalcount[STATS_OPP]++;
        if (setOpponent && filter[WHITE][result]) {
          db->dbFilter->Set(i, 1);
        }
      }
      if (setFilter && filter[WHITE][result]) {
        db->dbFilter->Set(i, 1);
      }
    } else if (blackId == id) {
      date = ie->GetDate();
      result = RESULT_OPPOSITE[result];
      if (ecoClass >= 0) {
        ecoCount[BLACK][ecoClass]++;
        ecoScore[BLACK][ecoClass] += RESULT_SCORE[result];
      }
      blackscore[STATS_ALL][result]++;
      bothscore[STATS_ALL][result]++;
      blackcount[STATS_ALL]++;
      totalcount[STATS_ALL]++;
      if (db->dbFilter->Get(i) > 0) {
        blackscore[STATS_FILTER][result]++;
        bothscore[STATS_FILTER][result]++;
        blackcount[STATS_FILTER]++;
        totalcount[STATS_FILTER]++;
      }
      if (opponent != nullptr && whiteId == opponentId) {
        blackscore[STATS_OPP][result]++;
        bothscore[STATS_OPP][result]++;
        blackcount[STATS_OPP]++;
        totalcount[STATS_OPP]++;
        if (setOpponent && filter[BLACK][result]) {
          db->dbFilter->Set(i, 1);
        }
      }
      if (setFilter && filter[BLACK][result]) {
        db->dbFilter->Set(i, 1);
      }
    }

    // Keep track of first and last games by this player:
    if (date != ZERO_DATE) {
      if (firstGameDate == ZERO_DATE || date < firstGameDate) {
        firstGameDate = date;
      }
      if (lastGameDate == ZERO_DATE || date > lastGameDate) {
        lastGameDate = date;
      }
    }
  }

  char temp[500];
  uint score, percent;
  colorT color;
  const char *newline = (htextOutput ? "<br>" : "\n");
  const char *startHeading = (htextOutput ? "<darkblue>" : "");
  const char *endHeading = (htextOutput ? "</darkblue>" : "");
  const char *startBold = (htextOutput ? "<b>" : "");
  const char *endBold = (htextOutput ? "</b>" : "");
  uint wWidth = strLength(translate(ti, "White:"));
  uint bWidth = strLength(translate(ti, "Black:"));
  uint tWidth = strLength(translate(ti, "Total:"));
  uint wbtWidth = wWidth;
  if (bWidth > wbtWidth) {
    wbtWidth = bWidth;
  }
  if (tWidth > wbtWidth) {
    wbtWidth = tWidth;
  }
  const char *fmt =
      "%s  %-*s %3u%c%02u%%   +%s%3u%s  =%s%3u%s  -%s%3u%s  %4u%c%c /%s%4u%s";
  SpellChecker *spChecker = spellChk;

  Tcl_AppendResult(ti, startBold, playerName, endBold, newline, nullptr);

  // Show title, country, etc if listed in player spellcheck file:
  if (spChecker != nullptr) {
    const PlayerInfo *pInfo = spChecker->getPlayerInfo(playerName);
    if (pInfo) {
      Tcl_AppendResult(ti, "  ", pInfo->GetComment(), newline, nullptr);
    }
  }
  sprintf(temp, "  %s%u%s %s (%s: %u)",
          htextOutput
              ? "<red><run sc_name info -faA {}; ::windows::stats::Refresh>"
              : "",
          totalcount[STATS_ALL], htextOutput ? "</run></red>" : "",
          (totalcount[STATS_ALL] == 1 ? translate(ti, "game")
                                      : translate(ti, "games")),
          translate(ti, "Filter"), totalcount[STATS_FILTER]);
  Tcl_AppendResult(ti, temp, nullptr);
  if (firstGameDate != ZERO_DATE) {
    date_DecodeToString(firstGameDate, temp);
    strTrimDate(temp);
    Tcl_AppendResult(ti, ", ", temp, nullptr);
  }
  if (lastGameDate > firstGameDate) {
    date_DecodeToString(lastGameDate, temp);
    strTrimDate(temp);
    Tcl_AppendResult(ti, "--", temp, nullptr);
  }
  Tcl_AppendResult(ti, newline, nullptr);

  // Print biography if applicable:
  if (spChecker != nullptr) {
    std::vector<const char *> bio;
    const PlayerInfo *pInfo = spChecker->getPlayerInfo(playerName, &bio);
    if (pInfo != 0) {
      for (size_t i = 0, n = bio.size(); i < n; i++) {
        if (i == 0) {
          Tcl_AppendResult(ti, newline, startHeading,
                           translate(ti, "Biography"), ":", endHeading, newline,
                           nullptr);
        }
        Tcl_AppendResult(ti, "  ", bio[i], newline, nullptr);
      }
    }
  }
  // Print stats for all games:

  strCopy(temp, translate(ti, "PInfoAll"));
  if (!htextOutput) {
    strTrimMarkup(temp);
  }
  Tcl_AppendResult(ti, newline, startHeading, temp, ":", endHeading, newline,
                   nullptr);

  score = percent = 0;
  if (whitecount[STATS_ALL] > 0) {
    score = whitescore[STATS_ALL][RESULT_White] * 2 +
            whitescore[STATS_ALL][RESULT_Draw] +
            whitescore[STATS_ALL][RESULT_None];
    percent = score * 5000 / whitecount[STATS_ALL];
  }
  sprintf(
      temp, fmt, htextOutput ? "<tt>" : "", wbtWidth, translate(ti, "White:"),
      percent / 100, decimalPointChar, percent % 100,
      htextOutput ? "<red><run sc_name info -fw {}; ::windows::stats::Refresh>"
                  : "",
      whitescore[STATS_ALL][RESULT_White], htextOutput ? "</run></red>" : "",
      htextOutput ? "<red><run sc_name info -fd {}; ::windows::stats::Refresh>"
                  : "",
      whitescore[STATS_ALL][RESULT_Draw], htextOutput ? "</run></red>" : "",
      htextOutput ? "<red><run sc_name info -fl {}; ::windows::stats::Refresh>"
                  : "",
      whitescore[STATS_ALL][RESULT_Black], htextOutput ? "</run></red>" : "",
      score / 2, decimalPointChar, score % 2 ? '5' : '0',
      htextOutput ? "<red><run sc_name info -fa {}; ::windows::stats::Refresh>"
                  : "",
      whitecount[STATS_ALL], htextOutput ? "</run></red></tt>" : "");
  Tcl_AppendResult(ti, temp, newline, nullptr);

  score = percent = 0;
  if (blackcount[STATS_ALL] > 0) {
    score = blackscore[STATS_ALL][RESULT_White] * 2 +
            blackscore[STATS_ALL][RESULT_Draw] +
            blackscore[STATS_ALL][RESULT_None];
    percent = score * 5000 / blackcount[STATS_ALL];
  }
  sprintf(
      temp, fmt, htextOutput ? "<tt>" : "", wbtWidth, translate(ti, "Black:"),
      percent / 100, decimalPointChar, percent % 100,
      htextOutput ? "<red><run sc_name info -fW {}; ::windows::stats::Refresh>"
                  : "",
      blackscore[STATS_ALL][RESULT_White], htextOutput ? "</run></red>" : "",
      htextOutput ? "<red><run sc_name info -fD {}; ::windows::stats::Refresh>"
                  : "",
      blackscore[STATS_ALL][RESULT_Draw], htextOutput ? "</run></red>" : "",
      htextOutput ? "<red><run sc_name info -fL {}; ::windows::stats::Refresh>"
                  : "",
      blackscore[STATS_ALL][RESULT_Black], htextOutput ? "</run></red>" : "",
      score / 2, decimalPointChar, score % 2 ? '5' : '0',
      htextOutput ? "<red><run sc_name info -fA {}; ::windows::stats::Refresh>"
                  : "",
      blackcount[STATS_ALL], htextOutput ? "</run></red></tt>" : "");
  Tcl_AppendResult(ti, temp, newline, nullptr);

  score = percent = 0;
  if (totalcount[STATS_ALL] > 0) {
    score = bothscore[STATS_ALL][RESULT_White] * 2 +
            bothscore[STATS_ALL][RESULT_Draw] +
            bothscore[STATS_ALL][RESULT_None];
    percent = score * 5000 / totalcount[STATS_ALL];
  }
  sprintf(
      temp, fmt, htextOutput ? "<tt>" : "", wbtWidth, translate(ti, "Total:"),
      percent / 100, decimalPointChar, percent % 100,
      htextOutput ? "<red><run sc_name info -fwW {}; ::windows::stats::Refresh>"
                  : "",
      bothscore[STATS_ALL][RESULT_White], htextOutput ? "</run></red>" : "",
      htextOutput ? "<red><run sc_name info -fdD {}; ::windows::stats::Refresh>"
                  : "",
      bothscore[STATS_ALL][RESULT_Draw], htextOutput ? "</run></red>" : "",
      htextOutput ? "<red><run sc_name info -flL {}; ::windows::stats::Refresh>"
                  : "",
      bothscore[STATS_ALL][RESULT_Black], htextOutput ? "</run></red>" : "",
      score / 2, decimalPointChar, score % 2 ? '5' : '0',
      htextOutput ? "<red><run sc_name info -faA {}; ::windows::stats::Refresh>"
                  : "",
      totalcount[STATS_ALL], htextOutput ? "</run></red></tt>" : "");
  Tcl_AppendResult(ti, temp, newline, nullptr);

  // Now print stats for games in the filter:

  strCopy(temp, translate(ti, "PInfoFilter"));
  if (!htextOutput) {
    strTrimMarkup(temp);
  }
  Tcl_AppendResult(ti, newline, startHeading, temp, ":", endHeading, newline,
                   nullptr);
  score = percent = 0;
  if (whitecount[STATS_FILTER] > 0) {
    score = whitescore[STATS_FILTER][RESULT_White] * 2 +
            whitescore[STATS_FILTER][RESULT_Draw] +
            whitescore[STATS_FILTER][RESULT_None];
    percent = score * 5000 / whitecount[STATS_FILTER];
  }
  sprintf(temp, fmt, htextOutput ? "<tt>" : "", wbtWidth,
          translate(ti, "White:"), percent / 100, decimalPointChar,
          percent % 100, "", whitescore[STATS_FILTER][RESULT_White], "", "",
          whitescore[STATS_FILTER][RESULT_Draw], "", "",
          whitescore[STATS_FILTER][RESULT_Black], "", score / 2,
          decimalPointChar, score % 2 ? '5' : '0', "", whitecount[STATS_FILTER],
          htextOutput ? "</tt>" : "");
  Tcl_AppendResult(ti, temp, newline, nullptr);

  score = percent = 0;
  if (blackcount[STATS_FILTER] > 0) {
    score = blackscore[STATS_FILTER][RESULT_White] * 2 +
            blackscore[STATS_FILTER][RESULT_Draw] +
            blackscore[STATS_FILTER][RESULT_None];
    percent = score * 5000 / blackcount[STATS_FILTER];
  }
  sprintf(temp, fmt, htextOutput ? "<tt>" : "", wbtWidth,
          translate(ti, "Black:"), percent / 100, decimalPointChar,
          percent % 100, "", blackscore[STATS_FILTER][RESULT_White], "", "",
          blackscore[STATS_FILTER][RESULT_Draw], "", "",
          blackscore[STATS_FILTER][RESULT_Black], "", score / 2,
          decimalPointChar, score % 2 ? '5' : '0', "", blackcount[STATS_FILTER],
          htextOutput ? "</tt>" : "");
  Tcl_AppendResult(ti, temp, newline, nullptr);

  score = percent = 0;
  if (totalcount[STATS_FILTER] > 0) {
    score = bothscore[STATS_FILTER][RESULT_White] * 2 +
            bothscore[STATS_FILTER][RESULT_Draw] +
            bothscore[STATS_FILTER][RESULT_None];
    percent = score * 5000 / totalcount[STATS_FILTER];
  }
  sprintf(temp, fmt, htextOutput ? "<tt>" : "", wbtWidth,
          translate(ti, "Total:"), percent / 100, decimalPointChar,
          percent % 100, "", bothscore[STATS_FILTER][RESULT_White], "", "",
          bothscore[STATS_FILTER][RESULT_Draw], "", "",
          bothscore[STATS_FILTER][RESULT_Black], "", score / 2,
          decimalPointChar, score % 2 ? '5' : '0', "", totalcount[STATS_FILTER],
          htextOutput ? "</tt>" : "");
  Tcl_AppendResult(ti, temp, newline, nullptr);

  // Now print stats for games against the current opponent:

  if (opponent != nullptr) {
    Tcl_AppendResult(ti, newline, startHeading, translate(ti, "PInfoAgainst"),
                     " ", startBold, opponent, endBold, ":", endHeading,
                     newline, nullptr);

    score = percent = 0;
    if (whitecount[STATS_OPP] > 0) {
      score = whitescore[STATS_OPP][RESULT_White] * 2 +
              whitescore[STATS_OPP][RESULT_Draw] +
              whitescore[STATS_OPP][RESULT_None];
      percent = score * 5000 / whitecount[STATS_OPP];
    }
    sprintf(
        temp, fmt, htextOutput ? "<tt>" : "", wbtWidth, translate(ti, "White:"),
        percent / 100, decimalPointChar, percent % 100,
        htextOutput
            ? "<red><run sc_name info -ow {}; ::windows::stats::Refresh>"
            : "",
        whitescore[STATS_OPP][RESULT_White], htextOutput ? "</run></red>" : "",
        htextOutput
            ? "<red><run sc_name info -od {}; ::windows::stats::Refresh>"
            : "",
        whitescore[STATS_OPP][RESULT_Draw], htextOutput ? "</run></red>" : "",
        htextOutput
            ? "<red><run sc_name info -ol {}; ::windows::stats::Refresh>"
            : "",
        whitescore[STATS_OPP][RESULT_Black], htextOutput ? "</run></red>" : "",
        score / 2, decimalPointChar, score % 2 ? '5' : '0',
        htextOutput
            ? "<red><run sc_name info -oa {}; ::windows::stats::Refresh>"
            : "",
        whitecount[STATS_OPP], htextOutput ? "</run></red></tt>" : "");
    Tcl_AppendResult(ti, temp, newline, nullptr);

    score = percent = 0;
    if (blackcount[STATS_OPP] > 0) {
      score = blackscore[STATS_OPP][RESULT_White] * 2 +
              blackscore[STATS_OPP][RESULT_Draw] +
              blackscore[STATS_OPP][RESULT_None];
      percent = score * 5000 / blackcount[STATS_OPP];
    }
    sprintf(
        temp, fmt, htextOutput ? "<tt>" : "", wbtWidth, translate(ti, "Black:"),
        percent / 100, decimalPointChar, percent % 100,
        htextOutput
            ? "<red><run sc_name info -oW {}; ::windows::stats::Refresh>"
            : "",
        blackscore[STATS_OPP][RESULT_White], htextOutput ? "</run></red>" : "",
        htextOutput
            ? "<red><run sc_name info -oD {}; ::windows::stats::Refresh>"
            : "",
        blackscore[STATS_OPP][RESULT_Draw], htextOutput ? "</run></red>" : "",
        htextOutput
            ? "<red><run sc_name info -oL {}; ::windows::stats::Refresh>"
            : "",
        blackscore[STATS_OPP][RESULT_Black], htextOutput ? "</run></red>" : "",
        score / 2, decimalPointChar, score % 2 ? '5' : '0',
        htextOutput
            ? "<red><run sc_name info -oA {}; ::windows::stats::Refresh>"
            : "",
        blackcount[STATS_OPP], htextOutput ? "</run></red></tt>" : "");
    Tcl_AppendResult(ti, temp, newline, nullptr);

    score = percent = 0;
    if (totalcount[STATS_OPP] > 0) {
      score = bothscore[STATS_OPP][RESULT_White] * 2 +
              bothscore[STATS_OPP][RESULT_Draw] +
              bothscore[STATS_OPP][RESULT_None];
      percent = score * 5000 / totalcount[STATS_OPP];
    }
    sprintf(
        temp, fmt, htextOutput ? "<tt>" : "", wbtWidth, translate(ti, "Total:"),
        percent / 100, decimalPointChar, percent % 100,
        htextOutput
            ? "<red><run sc_name info -owW {}; ::windows::stats::Refresh>"
            : "",
        bothscore[STATS_OPP][RESULT_White], htextOutput ? "</run></red>" : "",
        htextOutput
            ? "<red><run sc_name info -odD {}; ::windows::stats::Refresh>"
            : "",
        bothscore[STATS_OPP][RESULT_Draw], htextOutput ? "</run></red>" : "",
        htextOutput
            ? "<red><run sc_name info -olL {}; ::windows::stats::Refresh>"
            : "",
        bothscore[STATS_OPP][RESULT_Black], htextOutput ? "</run></red>" : "",
        score / 2, decimalPointChar, score % 2 ? '5' : '0',
        htextOutput
            ? "<red><run sc_name info -oaA {}; ::windows::stats::Refresh>"
            : "",
        totalcount[STATS_OPP], htextOutput ? "</run></red></tt>" : "");
    Tcl_AppendResult(ti, temp, newline, nullptr);
  }

  // Now print common openings played:

  for (color = WHITE; color <= BLACK; color++) {
    for (uint count = 0; count < 6; count++) {
      int mostPlayedIdx = -1;
      uint mostPlayed = 0;
      for (uint i = 0; i < 50; i++) {
        if (ecoCount[color][i] > mostPlayed) {
          mostPlayedIdx = i;
          mostPlayed = ecoCount[color][i];
        }
      }
      if (mostPlayed > 0) {
        if (count == 0) {
          const char *s =
              (color == WHITE ? "PInfoMostWhite" : "PInfoMostBlack");
          Tcl_AppendResult(ti, newline, startHeading, translate(ti, s), ":",
                           endHeading, newline, nullptr);
        } else if (count == 3) {
          Tcl_AppendResult(ti, newline, nullptr);
        }
        Tcl_AppendResult(ti, "   ", nullptr);

        temp[0] = mostPlayedIdx / 10 + 'A';
        temp[1] = mostPlayedIdx % 10 + '0';
        temp[2] = 0;
        if (htextOutput) {
          Tcl_AppendResult(ti, "<blue><run ::windows::eco::Refresh ", temp, ">",
                           nullptr);
        }
        Tcl_AppendResult(ti, temp, nullptr);
        if (htextOutput) {
          Tcl_AppendResult(ti, "</run></blue>", nullptr);
        }
        sprintf(temp, ":%3u (%u%%)", mostPlayed,
                ecoScore[color][mostPlayedIdx] * 50 / mostPlayed);
        Tcl_AppendResult(ti, temp, nullptr);
        ecoCount[color][mostPlayedIdx] = 0;
      }
    }
  }

  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_name_match: returns the first N matching names,
//    or fewer if there are not N matches, given a prefix or a wildcard
//    pattern to search for.  In a pattern, '*' matches any sequence of
//    characters, so "1*" is a prefix match and "*Whelan" a suffix match.
//    Output is a Tcl list, to be read in pairs: the first element of
//    each pair is the frequency, the second contains the name.
//
//    1st arg: "p" (player) / "e" (event) / "s" (site) / "r" (round)
//    2nd arg: prefix or wildcard pattern to search for.
//    3rd arg: maximum number of matches to return.
//    Example: sc_nameMatch player "Speel" 10
int sc_name_match(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  const char *usage =
      "Usage: sc_name match [-elo] <nameType> <prefix|pattern> <maxMatches>";

  int arg = 2;
  int argsleft = argc - 2;
  bool eloMode = false; // In elo mode, return player peak ratings.
  if (argsleft < 3) {
    return errorResult(ti, usage);
  }
  if (argv[arg][0] == '-' && strIsPrefix(argv[arg], "-elo")) {
    eloMode = true;
    arg++;
    argsleft--;
  }
  if (argsleft != 3) {
    return errorResult(ti, usage);
  }

  nameT nt = NameBase::NameTypeFromString(argv[arg++]);
  if (nt == NAME_INVALID) {
    return errorResult(ti, usage);
  }

  const char *prefix = argv[arg++];
  uint maxMatches = strGetUnsigned(argv[arg++]);
  if (maxMatches == 0) {
    return TCL_OK;
  }
  auto nb = db->getNameBase();
  std::vector<idNumberT> matches;
  if (std::strchr(prefix, '*') == nullptr) {
    matches = nb->getFirstMatches(nt, prefix, maxMatches);
  } else {
    // Wildcard search: use the literal part before the first '*' to skip to
    // the relevant part of the sorted name index, then filter.  A pattern
    // starting with '*' starts at the beginning of the index.
    std::string_view pattern(prefix);
    std::string literal(prefix, pattern.find('*'));
    auto const &names = nb->getNames()[nt];
    for (auto it = names.lower_bound(literal.c_str());
         it != names.end() && matches.size() < maxMatches; ++it) {
      if (!literal.empty()) {
        const char *name = it->first;
        if (std::strlen(name) < literal.size() ||
            !std::equal(literal.begin(), literal.end(), name))
          break;
      }
      if (strWildcardMatch(prefix, it->first))
        matches.push_back(it->second);
    }
  }

  for (auto nameID : matches) {
    uint freq = db->getNameFreq(nt, nameID);
    const char *str = db->getNameBase()->GetName(nt, nameID);
    appendUintElement(ti, freq);
    Tcl_AppendElement(ti, str);
    if (nt == NAME_PLAYER && eloMode) {
      appendUintElement(ti, db->peakElo(nameID));
    }
  }
  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_name_plist:
//   Returns a list of play data matching selected criteria.
//   The years of a player's first and last game take a pass over every game of
//   the database; "-years 0" skips it and returns 0 for both. Sorting by
//   oldest or newest needs them, so it ignores the option.
struct PlayerActivity {
  dateT firstDate;
  dateT lastDate;

  PlayerActivity() : firstDate(ZERO_DATE), lastDate(ZERO_DATE) {}
  void addDate(dateT date) {
    if (firstDate == ZERO_DATE || date < firstDate)
      firstDate = date;
    if (date > lastDate)
      lastDate = date;
  }
};

class PListSort {
  scidBaseT *dbase_;
  int sort_;
  const std::vector<PlayerActivity> &activity_;
  enum { SORT_ELO, SORT_GAMES, SORT_OLDEST, SORT_NEWEST, SORT_NAME };

public:
  PListSort(scidBaseT *dbase, const std::vector<PlayerActivity> &activity,
            int sortOrder)
      : dbase_(dbase), sort_(sortOrder), activity_(activity) {}
  bool operator()(idNumberT p1, idNumberT p2) {
    int compare = 0;
    switch (sort_) {
    case SORT_ELO:
      compare = dbase_->peakElo(p2) - dbase_->peakElo(p1);
      break;
    case SORT_GAMES:
      compare = dbase_->getNameFreq(NAME_PLAYER, p2) -
                dbase_->getNameFreq(NAME_PLAYER, p1);
      break;
    case SORT_OLDEST:
      // Sort by oldest game year in ascending order:
      compare = date_GetYear(activity_[p1].firstDate) -
                date_GetYear(activity_[p2].firstDate);
      break;
    case SORT_NEWEST:
      // Sort by newest game date in descending order:
      compare = date_GetYear(activity_[p2].lastDate) -
                date_GetYear(activity_[p1].lastDate);
      break;
    }

    // If equal, resolve by comparing names, first case-insensitive and
    // then case-sensitively if still tied:
    if (compare == 0) {
      const NameBase *nb = dbase_->getNameBase();
      const char *name1 = nb->GetName(NAME_PLAYER, p1);
      const char *name2 = nb->GetName(NAME_PLAYER, p2);
      compare = strCaseCompare(name1, name2);
      if (compare == 0) {
        compare = strCompare(name1, name2);
      }
    }
    return compare < 0;
  }
};

int sc_name_plist(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  const char *usage = "Usage: sc_name plist [-<option> <value> ...]";

  auto dbase = db;
  const char *namePrefix = "";
  uint minGames = 0;
  uint maxGames = dbase->numGames();
  uint minElo = 0;
  uint maxElo = MAX_ELO;
  size_t count = 10;

  static const char *options[] = {"-name",     "-minElo",   "-maxElo",
                                  "-minGames", "-maxGames", "-size",
                                  "-sort",     "-years",    nullptr};
  enum {
    OPT_NAME,
    OPT_MINELO,
    OPT_MAXELO,
    OPT_MINGAMES,
    OPT_MAXGAMES,
    OPT_SIZE,
    OPT_SORT,
    OPT_YEARS
  };

  // Valid sort types:
  static const char *sortModes[] = {"elo",    "games", "oldest",
                                    "newest", "name",  nullptr};
  enum { SORT_ELO, SORT_GAMES, SORT_OLDEST, SORT_NEWEST, SORT_NAME };

  int sortMode = SORT_NAME;
  bool years = true;

  // Read parameters in pairs:
  int arg = 2;
  while (arg + 1 < argc) {
    const char *option = argv[arg];
    const char *value = argv[arg + 1];
    arg += 2;
    int index = strUniqueMatch(option, options);
    switch (index) {
    case OPT_NAME:
      namePrefix = value;
      break;
    case OPT_MINELO:
      minElo = strGetUnsigned(value);
      break;
    case OPT_MAXELO:
      maxElo = strGetUnsigned(value);
      break;
    case OPT_MINGAMES:
      minGames = strGetUnsigned(value);
      break;
    case OPT_MAXGAMES:
      maxGames = strGetUnsigned(value);
      break;
    case OPT_SIZE:
      count = strGetUnsigned(value);
      break;
    case OPT_SORT:
      sortMode = strUniqueMatch(value, sortModes);
      break;
    case OPT_YEARS:
      years = strGetBoolean(value);
      break;
    default:
      return InvalidCommand(ti, "sc_name plist", options);
    }
  }

  if (arg != argc) {
    return errorResult(ti, usage);
  }
  if (sortMode == -1)
    return InvalidCommand(ti, "sc_name plist -sort", sortModes);

  const NameBase *nb = dbase->getNameBase();
  idNumberT nPlayers = nb->GetNumNames(NAME_PLAYER);

  std::vector<idNumberT> plist;
  for (idNumberT id = 0; id < nPlayers; id++) {
    const char *name = nb->GetName(NAME_PLAYER, id);
    uint nGames = dbase->getNameFreq(NAME_PLAYER, id);
    eloT elo = dbase->peakElo(id);
    if (nGames < minGames || nGames > maxGames) {
      continue;
    }
    if (elo < minElo || elo > maxElo) {
      continue;
    }
    if (!strIsCasePrefix(namePrefix, name)) {
      continue;
    }
    plist.push_back(id);
  }

  if (sortMode == SORT_OLDEST || sortMode == SORT_NEWEST)
    years = true;
  std::vector<PlayerActivity> activity(nPlayers);
  for (gamenumT gnum = 0, n = years ? dbase->numGames() : 0; gnum < n; gnum++) {
    const IndexEntry *ie = dbase->getIndexEntry(gnum);
    dateT date = ie->GetDate();
    if (date_GetYear(date) > 0) {
      activity[ie->GetWhite()].addDate(date);
      activity[ie->GetBlack()].addDate(date);
    }
  }

  count = std::min(count, plist.size());
  std::partial_sort(plist.begin(), plist.begin() + count, plist.end(),
                    PListSort(dbase, activity, sortMode));

  UI_List res(count);
  UI_List info(5);
  for (size_t i = 0; i < count; i++) {
    idNumberT id = plist[i];
    info.clear();
    info.push_back(dbase->getNameFreq(NAME_PLAYER, id));
    info.push_back(date_GetYear(activity[id].firstDate));
    info.push_back(date_GetYear(activity[id].lastDate));
    info.push_back(dbase->peakElo(id));
    info.push_back(nb->GetName(NAME_PLAYER, id));
    res.push_back(info);
  }

  return UI_Result(ti, OK, res);
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_name_ratings:
//   Scan the current database for games with unrated players who
//   have Elo rating information in the spellcheck file, and fill
//   in the missing Elo ratings.
//
//   Boolean options:
//      -nomonth (default=true): indicates whether games with no month
//           should still have ratings allocated, assuming the month
//           to be January.
//      -update (default=true): indicates whether the database should
//           be updated; if it is false, no actual changes are made.
//      -debug (default=false): for debugging; it dumps all detected
//           rating changes, one per line, to stdout.
//      -test (default=false): tests whether a sspelling file with
//           rating info is loaded and can be used on this database.
//      -overwrite (default=false): if true, existing ratings can be
//           changed.
//
//   Returns a two-integer list: the number of changed ratings, and
//   the number of changed games.
UI_res_t sc_name_ratings(UI_handle_t ti, scidBaseT &dbase,
                         const SpellChecker &sp, int argc, const char **argv) {
  const char *options[] = {"-update", "-test", "-change", "-filter"};
  enum { OPT_UPDATE, OPT_TEST, OPT_CHANGE, OPT_FILTER };

  bool updateIndexFile = true;
  bool testOnly = false;
  bool overwrite = false;
  bool filterOnly = false;

  int arg = 2;
  while (arg + 1 < argc) {
    int option = strUniqueMatch(argv[arg], options);
    bool value = strGetBoolean(argv[arg + 1]);
    switch (option) {
    case OPT_UPDATE:
      updateIndexFile = value;
      break;
    case OPT_TEST:
      testOnly = value;
      break;
    case OPT_CHANGE:
      overwrite = value;
      break;
    case OPT_FILTER:
      filterOnly = value;
      break;
    default:
      return InvalidCommand(ti, "sc_name ratings", options);
    }
    arg += 2;
  }

  if (!sp.hasEloData()) {
    return UI_Result(ti, ERROR,
                     "The current spellcheck file does not have "
                     "Elo rating information.\n\n"
                     "To use this function, you should load "
                     "\"ratings.ssp\" (available from the Scid website) "
                     "as your spellcheck file first.");
  }

  if (testOnly) {
    return UI_Result(ti, OK);
  }

  uint numChangedRatings = 0;
  uint numChangedGames = 0;
  const NameBase *nb = dbase.getNameBase();
  std::vector<bool> cached(nb->GetNumNames(NAME_PLAYER), false);
  std::vector<const PlayerElo *> vElo(nb->namebase_size(NAME_PLAYER), nullptr);

  auto getElo = [&](idNumberT id, dateT date) {
    if (!cached[id]) {
      cached[id] = true;
      vElo[id] = sp.getPlayerElo(nb->GetName(NAME_PLAYER, id));
    }
    return (vElo[id]) ? vElo[id]->getElo(date) : 0;
  };

  auto entry_op = [&](IndexEntry &ie) {
    dateT date = ie.GetDate();
    eloT eloWhite =
        (!overwrite && ie.GetWhiteElo() != 0) ? 0 : getElo(ie.GetWhite(), date);
    eloT eloBlack =
        (!overwrite && ie.GetBlackElo() != 0) ? 0 : getElo(ie.GetBlack(), date);
    unsigned nChanges = (eloWhite != 0) ? 1 : 0;
    nChanges += (eloBlack != 0) ? 1 : 0;
    if (nChanges) {
      numChangedRatings += nChanges;
      numChangedGames++;
      if (updateIndexFile) {
        if (eloWhite != 0) {
          ie.SetWhiteElo(eloWhite);
          ie.SetWhiteRatingType(RATING_Elo);
        }
        if (eloBlack != 0) {
          ie.SetBlackElo(eloBlack);
          ie.SetBlackRatingType(RATING_Elo);
        }
        return true;
      }
    }
    return false;
  };

  std::string filter = (filterOnly) ? "dbfilter" : dbase.newFilter();
  auto hf = dbase.getFilter(filter);
  auto changes = dbase.transformIndex(hf, UI_CreateProgress(ti), entry_op);
  if (!filterOnly)
    dbase.deleteFilter(filter.c_str());

  UI_List res(2);
  res.push_back(numChangedRatings);
  res.push_back(numChangedGames);
  return UI_Result(ti, changes.first, res);
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// checkSpellChkReady:
//   Checks if async spellcheck load completed and swaps it in.
//   When block=true, waits for completion; when false, returns immediately.
static void checkSpellChkReady(bool block) {
  if (!spellChkLoading.load()) return;
  if (!spellChkFuture.valid()) {
    // Defensive: avoid getting stuck in a perpetual "loading" state.
    spellChkLoading.store(false);
    return;
  }

  if (block) {
    spellChkFuture.wait();
  } else {
    if (spellChkFuture.wait_for(std::chrono::seconds(0)) != std::future_status::ready)
      return;
  }

  SpellChecker* newChk = spellChkFuture.get();

  spellChkLoading.store(false);
  if (newChk == nullptr) return;

  if (spellChk != nullptr) delete spellChk;
  spellChk = newChk;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_name_read:
//   Reads a Scid name spelling file into memory, and returns a list of
//   four integers: the number of player, event, site and round names in
//   the file.
//   If there is no filename argument, sc_name_read just returns the same
//   list for the current spellchecker status without reading a new file.
int sc_name_read(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  if (argc > 5) {
    return UI_Result(ti, ERROR_BadArg, "Usage: sc_name read <spellcheck-file>");
  }

  checkSpellChkReady(argc > 2);

  if (argc > 2) {
    const char *filename = argv[2];

    if (!spellChkLoading.load()) {
      spellChkLoading.store(true);
      std::string fname(filename);
      spellChkFuture = std::async(std::launch::async, [fname]() -> SpellChecker* {
        auto result = SpellChecker::Create(fname.c_str(), Progress());
        if (result.first != OK) return nullptr;
        return result.second;
      });
    }
  }

  UI_List res(NUM_NAME_TYPES);
  for (nameT i = 0; i < NUM_NAME_TYPES; i++) {
    size_t n = (spellChk == nullptr) ? 0 : spellChk->numCorrectNames(i);
    res.push_back(n);
  }
  return UI_Result(ti, OK, res);
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_name_spellcheck:
//   Scan the current database for spelling corrections.
UI_res_t sc_name_spellcheck(UI_handle_t ti, scidBaseT &dbase,
                            const SpellChecker &sp, int argc,
                            const char **argv) {
  nameT nt = NAME_INVALID;
  uint maxCorrections = 20000;
  bool doSurnames = false;
  bool ambiguous = true;
  const char *usage =
      "Usage: sc_name spellcheck [-max <integer>] [-surnames <boolean>] "
      "[-ambiguous <boolean>] players|events|sites|rounds";

  const char *options[] = {"-max", "-surnames", "-ambiguous", nullptr};
  enum { OPT_MAX, OPT_SURNAMES, OPT_AMBIGUOUS };

  int arg = 2;
  while (arg + 1 < argc) {
    const char *option = argv[arg];
    const char *value = argv[arg + 1];
    arg += 2;
    int index = -1;
    if (option[0] == '-') {
      index = strUniqueMatch(option, options);
    }

    switch (index) {
    case OPT_MAX:
      maxCorrections = strGetUnsigned(value);
      if (maxCorrections == 0) {
        maxCorrections = (uint)-1;
      }
      break;
    case OPT_SURNAMES:
      doSurnames = strGetBoolean(value);
      break;
    case OPT_AMBIGUOUS:
      ambiguous = strGetBoolean(value);
      break;
    default:
      return InvalidCommand(ti, "sc_name spellcheck", options);
    }
  }
  if (arg + 1 != argc) {
    return errorResult(ti, usage);
  }
  nt = NameBase::NameTypeFromString(argv[arg]);

  if (!NameBase::IsValidNameType(nt)) {
    return errorResult(ti, usage);
  }

  const NameBase *nb = dbase.getNameBase();
  std::vector<std::string> tmpRes;
  char tempStr[1024];
  uint correctionCount = 0;

  Progress progress = UI_CreateProgress(ti);
  // Check every name of the specified type:
  for (idNumberT id = 0, n = nb->GetNumNames(nt); id < n; id++) {
    if (correctionCount >= maxCorrections)
      break;

    if ((id % 1000) == 0) { // Update the percentage done bar:
      if (!progress.report(id, n))
        break;
    }

    uint frequency = db->getNameFreq(nt, id);
    // Do not bother trying to correct unused names:
    if (frequency == 0)
      continue;

    const char *origName = nb->GetName(nt, id);
    // If requested ignore surnames
    if (nt == NAME_PLAYER && !doSurnames && strIsSurnameOnly(origName))
      continue;

    // First, check for a general prefix or suffix correction:
    std::string name = origName;
    size_t nGenCorrections = sp.getGeneralCorrections(nt).normalize(&name);

    // If spellchecking names, remove any country code like " (USA)"
    // in parentheses at the end of the name:
    if (nt == NAME_PLAYER) {
      size_t country = name.rfind(" (");
      if (country != std::string::npos && (country + 6) == name.length()) {
        if (*(name.rbegin()) == ')')
          name.erase(country);
      }
    }

    std::vector<const char *> corrections = sp.find(nt, name.c_str());
    // If requested ignore ambiguous corrections
    if (!ambiguous && corrections.size() > 1)
      continue;

    if (nGenCorrections != 0 && corrections.size() == 0) {
      corrections.push_back(name.c_str());
    }

    std::string correctCmd;
    const char *strAmbiguous = corrections.size() > 1 ? "Ambiguous: " : "";
    for (size_t i = 0; i < corrections.size(); i++) {
      if (strcmp(origName, corrections[i]) == 0) {
        if (corrections.size() != 1) {
          correctCmd.append("ERROR: " + name);
        }
        continue;
      }
      if (i == 0)
        correctionCount++;

      std::snprintf(tempStr, sizeof(tempStr), "%s\"%s\"\t>> \"%s\" (%u)",
                    strAmbiguous, origName, corrections[i], frequency);
      correctCmd += tempStr;

      if (nt == NAME_PLAYER) { // Look for a player birthdate:
        const PlayerInfo *pInfo = sp.getPlayerInfo(corrections[i]);
        dateT birthdate = pInfo->getBirthdate();
        dateT deathdate = pInfo->getDeathdate();
        if (birthdate != ZERO_DATE || deathdate != ZERO_DATE) {
          correctCmd += "  ";
          if (birthdate != ZERO_DATE) {
            date_DecodeToString(birthdate, tempStr);
            correctCmd += tempStr;
          }
          correctCmd += "--";
          if (deathdate != ZERO_DATE) {
            date_DecodeToString(deathdate, tempStr);
            correctCmd += tempStr;
          }
        }
      }
      correctCmd += "\n";
    }

    if (!correctCmd.empty())
      tmpRes.push_back(correctCmd);
  }

  std::sort(tmpRes.begin(), tmpRes.end());

  progress.report(1, 1);

  // Now generate the return message:
  static const char *NAME_TYPE_STRING[] = {"player", "event", "site", "round"};
  sprintf(tempStr, "scidCommunity found %u %s name correction%s.\n",
          correctionCount, NAME_TYPE_STRING[nt], strPlural(correctionCount));
  std::string res = tempStr;
  res += "Edit the list to remove any corrections you do not want.\n"
         "Only lines of the form:\n"
         "   \"Old Name\" >> \"New Name\"\n"
         "(with no spaces before the \"Old Name\") are processed.\n"
         "You can discard a correction you do not want by deleting\n"
         "its line, or simply by adding a space or any other character\n"
         "at the start of the line.\n";
  if (nt == NAME_PLAYER && !doSurnames) {
    res += "Note: player names with a surname only, such as \"Kramnik\",\n"
           "have not been corrected, since such corrections are often\n"
           "wrong. You can choose to also show surname-only corrections\n"
           "using the button below.\n";
  }
  res += "\n";
  std::vector<std::string>::const_iterator it = tmpRes.begin();
  std::vector<std::string>::const_iterator it_Ambiguous =
      std::lower_bound(tmpRes.begin(), tmpRes.end(), "Ambig");
  for (; it != it_Ambiguous; it++) {
    res += *it;
  }
  for (; it != tmpRes.end(); it++) {
    res += "\n";
    res += *it;
  }
  return UI_Result(ti, OK, res);
}

UI_res_t sc_name(UI_extra_t cd, UI_handle_t ti, int argc, const char **argv) {
  static const char *options[] = {
      "correct", "edit",       "info",         "match", "plist", "ratings",
      "read",    "spellcheck", "retrievename", "elo",   nullptr};
  enum {
    OPT_CORRECT,
    OPT_EDIT,
    OPT_INFO,
    OPT_MATCH,
    OPT_PLIST,
    OPT_RATINGS,
    OPT_READ,
    OPT_SPELLCHECK,
    OPT_RETRIEVENAME,
    OPT_ELO
  };

  int index = -1;
  if (argc > 1) {
    index = strUniqueMatch(argv[1], options);
  }

  checkSpellChkReady(false);

  if (!db->inUse) {
    return errorResult(ti, ERROR_FileNotOpen, errMsgNotOpen(ti));
  }

  switch (index) {
  case OPT_INFO:
    return sc_name_info(cd, ti, argc, argv);

  case OPT_MATCH:
    return sc_name_match(cd, ti, argc, argv);

  case OPT_PLIST:
    return sc_name_plist(cd, ti, argc, argv);

  case OPT_READ:
    return sc_name_read(cd, ti, argc, argv);
  }

  if (db->isReadOnly() && index != OPT_RETRIEVENAME) {
    return errorResult(ti, ERROR_FileReadOnly);
  }

  switch (index) {
  case OPT_CORRECT:
    return sc_name_correct(cd, ti, argc, argv);

  case OPT_EDIT:
    return sc_name_edit(cd, ti, argc, argv);
  };

  if (index == OPT_RATINGS || index == OPT_RETRIEVENAME ||
      index == OPT_SPELLCHECK || index == OPT_ELO) {
    if (spellChk == nullptr) {
      checkSpellChkReady(true);
      if (spellChk == nullptr) {
        return UI_Result(ti, ERROR,
                         "A spellcheck file has not been loaded.\n\n"
                         "You can load one from the Options menu.");
      }
    }
  }

  switch (index) {
  case OPT_RATINGS:
    return sc_name_ratings(ti, *db, *spellChk, argc, argv);

  case OPT_RETRIEVENAME:
    return sc_name_retrievename(ti, *spellChk, argc, argv);

  case OPT_SPELLCHECK:
    return sc_name_spellcheck(ti, *db, *spellChk, argc, argv);

  case OPT_ELO:
    return sc_name_elo(ti, *spellChk, argc, argv);

  default:
    return InvalidCommand(ti, "sc_name", options);
  }

  return TCL_OK;
}

//////////////////////////////////////////////////////////////////////
//  OPENING/PLAYER REPORT functions

static uint avgGameLength(resultT result) {
  uint sum = 0;
  uint count = 0;
  for (gamenumT i = 0, n = db->numGames(); i < n; i++) {
    const IndexEntry *ie = db->getIndexEntry(i);
    if (result == ie->GetResult()) {
      count++;
      sum += ((ie->GetNumHalfMoves() + 1) / 2);
    }
  }
  if (count == 0) {
    return 0;
  }
  return (sum + (count / 2)) / count;
}

int sc_report(ClientData cd, Tcl_Interp *ti, int argc, const char **argv) {
  static const char *options[] = {
      "avgLength", "best",        "counts", "create",    "eco",
      "elo",       "endmaterial", "format", "frequency", "line",
      "max",       "moveOrders",  "notes",  "players",   "print",
      "score",     "select",      "themes", nullptr};
  enum {
    OPT_AVGLENGTH,
    OPT_BEST,
    OPT_COUNTS,
    OPT_CREATE,
    OPT_ECO,
    OPT_ELO,
    OPT_ENDMAT,
    OPT_FORMAT,
    OPT_FREQ,
    OPT_LINE,
    OPT_MAX,
    OPT_MOVEORDERS,
    OPT_NOTES,
    OPT_PLAYERS,
    OPT_PRINT,
    OPT_SCORE,
    OPT_SELECT,
    OPT_THEMES
  };

  static const char *usage =
      "Usage: sc_report opening|player <command> [<options...>]";
  OpTable *report = nullptr;
  if (argc < 2) {
    return errorResult(ti, usage);
  }
  switch (argv[1][0]) {
  case 'O':
  case 'o':
    report = reports[REPORT_OPENING];
    break;
  case 'P':
  case 'p':
    report = reports[REPORT_PLAYER];
    break;
  default:
    return errorResult(ti, usage);
  }

  DString *dstr = nullptr;
  int index = strUniqueMatch(argv[2], options);

  if (!db->inUse) {
    return errorResult(ti, errMsgNotOpen(ti));
  }
  if (index >= 0 && index != OPT_CREATE && report == nullptr) {
    return errorResult(ti, "No report has been created yet.");
  }

  auto const &stats = db->getStats();
  switch (index) {
  case OPT_AVGLENGTH:
    if (argc != 4) {
      return errorResult(ti,
                         "Usage: sc_report player|opening avgLength 1|=|0|*");
    } else {
      resultT result = strGetResult(argv[3]);
      appendUintElement(ti, report->AvgLength(result));
      appendUintElement(ti, avgGameLength(result));
    }
    break;

  case OPT_BEST:
    if (argc != 5) {
      return errorResult(
          ti, "Usage: sc_report opening|player best w|b|a|o|n <count>");
    }
    dstr = new DString;
    report->BestGames(dstr, strGetUnsigned(argv[4]), argv[3]);
    Tcl_AppendResult(ti, dstr->Data(), nullptr);
    break;

  case OPT_COUNTS:
    appendUintElement(ti, report->GetTotalCount());
    appendUintElement(ti, report->GetTheoryCount());
    break;

  case OPT_CREATE:
    return sc_report_create(cd, ti, argc, argv);

  case OPT_ECO:
    if (argc > 3) {
      dstr = new DString();
      report->TopEcoCodes(dstr, strGetUnsigned(argv[3]));
      Tcl_AppendResult(ti, dstr->Data(), nullptr);
    } else {
      Tcl_AppendResult(ti, report->GetEco(), nullptr);
    }
    break;

  case OPT_ELO:
    if (argc != 4) {
      return errorResult(ti, "Usage: sc_report opening|player elo white|black");
    } else {
      colorT color = WHITE;
      uint count = 0;
      uint pct = 0;
      uint perf = 0;
      if (argv[3][0] == 'B' || argv[3][0] == 'b') {
        color = BLACK;
      }
      uint avg = report->AvgElo(color, &count, &pct, &perf);
      appendUintElement(ti, avg);
      appendUintElement(ti, count);
      appendUintElement(ti, pct);
      appendUintElement(ti, perf);
    }
    break;

  case OPT_ENDMAT:
    dstr = new DString;
    report->EndMaterialReport(dstr,
                              translate(ti, "OprepReportGames", "Report games"),
                              translate(ti, "OprepAllGames", "All games"));
    Tcl_AppendResult(ti, dstr->Data(), nullptr);
    break;

  case OPT_FORMAT:
    if (argc != 4) {
      return errorResult(
          ti, "Usage: sc_report opening|player format latex|html|text|ctext");
    }
    report->SetFormat(argv[3]);
    break;

  case OPT_FREQ:
    if (argc != 4) {
      return errorResult(ti,
                         "Usage: sc_report opening|player frequency 1|=|0|*");
    } else {
      resultT result = strGetResult(argv[3]);
      appendUintElement(ti, report->PercentFreq(result));
      uint freq = stats.nResults[result] * 1000;
      freq = freq / db->numGames();
      appendUintElement(ti, freq);
    }
    break;

  case OPT_LINE:
    dstr = new DString;
    report->PrintStemLine(dstr);
    Tcl_AppendResult(ti, dstr->Data(), nullptr);
    break;

  case OPT_MAX:
    if (argc == 4 && argv[3][0] == 'g') {
      return setUintResult(ti, OPTABLE_MAX_TABLE_LINES);
    } else if (argc == 4 && argv[3][0] == 'r') {
      return setUintResult(ti, OPTABLE_MAX_ROWS);
    }
    return errorResult(ti, "Usage: sc_report opening|player max games|rows");

  case OPT_MOVEORDERS:
    if (argc != 4) {
      return errorResult(ti,
                         "Usage: sc_report opening|player moveOrders <count>");
    }
    dstr = new DString;
    report->PopularMoveOrders(dstr, strGetUnsigned(argv[3]));
    Tcl_AppendResult(ti, dstr->Data(), nullptr);
    break;

  case OPT_NOTES:
    if (argc < 4 || argc > 5) {
      return errorResult(
          ti, "Usage: sc_report opening|player notes <0|1> [numrows]");
    }
    report->ClearNotes();
    if (strGetBoolean(argv[3]) && report->GetNumLines() > 0) {
      report->GuessNumRows();
      if (argc > 4) {
        uint nrows = strGetUnsigned(argv[4]);
        if (nrows > 0) {
          report->SetNumRows(nrows);
        }
      }
      dstr = new DString;
      // Print the table just to set up notes, but there is
      // no need to return the result:
      report->PrintTable(dstr, "", "");
    }
    break;

  case OPT_PLAYERS:
    if (argc != 5) {
      return errorResult(ti,
                         "Usage: sc_report opening|player players w|b <count>");
    } else {
      colorT color = WHITE;
      if (argv[3][0] == 'B' || argv[3][0] == 'b') {
        color = BLACK;
      }
      dstr = new DString;
      report->TopPlayers(dstr, color, strGetUnsigned(argv[4]));
      Tcl_AppendResult(ti, dstr->Data(), nullptr);
    }
    break;

  case OPT_PRINT:
    if (argc < 3 || argc > 6) {
      return errorResult(
          ti,
          "Usage: sc_report opening|players print [numrows] [title] [comment]");
    }
    report->GuessNumRows();
    if (argc > 3) {
      uint nrows = strGetUnsigned(argv[3]);
      if (nrows > 0) {
        report->SetNumRows(nrows);
      }
    }
    dstr = new DString;
    report->PrintTable(dstr, argc > 4 ? argv[4] : "", argc > 5 ? argv[5] : "");
    Tcl_AppendResult(ti, dstr->Data(), nullptr);
    break;

  case OPT_SCORE:
    appendUintElement(ti, report->PercentScore());
    {
      uint percent = stats.nResults[RESULT_White] * 2;
      percent += stats.nResults[RESULT_Draw];
      percent = percent * 500;
      uint sum = (stats.nResults[RESULT_White] + stats.nResults[RESULT_Draw] +
                  stats.nResults[RESULT_Black]);
      if (sum != 0)
        percent = percent / sum;
      else
        percent = 0;
      appendUintElement(ti, percent);
    }
    break;

  case OPT_SELECT:
    return sc_report_select(cd, ti, argc, argv);

  case OPT_THEMES:
    dstr = new DString;
    report->ThemeReport(dstr, argc - 3, (const char **)argv + 3);
    Tcl_AppendResult(ti, dstr->Data(), nullptr);
    break;

  default:
    return InvalidCommand(ti, "sc_report", options);
  }

  if (dstr != nullptr) {
    delete dstr;
  }
  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_report_create:
//    Creates a new opening table.
//    NOTE: It assumes the filter contains the results
//    of a tree search for the current position, so
//    the Tcl code that calls this need to ensure that
//    is done first.
int sc_report_create(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  uint maxThemeMoveNumber = 20;
  uint maxExtraMoves = 1;
  uint maxLines = OPTABLE_MAX_TABLE_LINES;
  static const char *usage = "Usage: sc_report opening|player create "
                             "[maxExtraMoves] [maxLines] [excludeMove]";

  uint reportType = 0;
  if (argc < 2) {
    return errorResult(ti, usage);
  }

  switch (argv[1][0]) {
  case 'O':
  case 'o':
    reportType = REPORT_OPENING;
    break;
  case 'P':
  case 'p':
    reportType = REPORT_PLAYER;
    break;
  default:
    return errorResult(ti, usage);
  }

  if (argc > 3) {
    maxExtraMoves = strGetUnsigned(argv[3]);
  }
  if (argc > 4) {
    maxLines = strGetUnsigned(argv[4]);
    if (maxLines > OPTABLE_MAX_TABLE_LINES) {
      maxLines = OPTABLE_MAX_TABLE_LINES;
    }
    if (maxLines == 0) {
      maxLines = 1;
    }
  }
  const char *excludeMove = "";
  if (argc > 5) {
    excludeMove = argv[5];
  }
  if (excludeMove[0] == '-') {
    excludeMove = "";
  }

  if (reports[reportType] != nullptr) {
    delete reports[reportType];
  }
  OpTable *report =
      new OpTable(reportTypeName[reportType], db->game, ecoBook.get());
  reports[reportType] = report;
  report->SetMaxTableLines(maxLines);
  report->SetExcludeMove(excludeMove);
  report->SetDecimalChar(decimalPointChar);
  report->SetMaxThemeMoveNumber(maxThemeMoveNumber);

  Progress progress = UI_CreateProgress(ti);

  for (uint gnum = 0, n = db->numGames(); gnum < n; gnum++) {
    if ((gnum % 2000) == 0) { // Update the percentage done bar:
      if (!progress.report(gnum, n))
        break;
    }

    byte ply = db->dbFilter->Get(gnum);
    const IndexEntry *ie = db->getIndexEntry(gnum);
    if (ply != 0) {
      if (db->getGame(*ie, *scratchGame) != OK) {
        return errorResult(ti, "Error reading game file.");
      }
      scratchGame->MoveToPly(ply - 1);
      if (scratchGame->AtEnd())
        ply = 0;
      if (ply != 0) {
        uint moveOrderID = report->AddMoveOrder(scratchGame);
        OpLine *line = new OpLine(scratchGame, ie, gnum + 1, maxExtraMoves,
                                  maxThemeMoveNumber);
        if (report->Add(line)) {
          line->SetMoveOrderID(moveOrderID);
        } else {
          delete line;
        }
      }
    }
    report->AddEndMaterial(ie->GetFinalMatSig(), (ply != 0));
  }
  progress.report(1, 1);

  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_report_select:
//    Restricts the filter to only contain games
//    in the opening report matching the specified
//    opening/endgame theme or note number.
int sc_report_select(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  static const char *usage =
      "Usage: sc_report opening|player select <op|eg|note> <number>";
  if (argc != 5) {
    return errorResult(ti, usage);
  }
  OpTable *report = nullptr;
  switch (argv[1][0]) {
  case 'O':
  case 'o':
    report = reports[REPORT_OPENING];
    break;
  case 'P':
  case 'p':
    report = reports[REPORT_PLAYER];
    break;
  default:
    return errorResult(ti, usage);
  }

  char type = tolower(argv[3][0]);
  uint number = strGetUnsigned(argv[4]);

  uint *matches = report->SelectGames(type, number);
  uint *match = matches;
  db->dbFilter->Fill(0);
  while (*match != 0) {
    uint gnum = *match - 1;
    match++;
    uint ply = *match + 1;
    match++;
    db->dbFilter->Set(gnum, ply);
  }
  delete[] matches;

  return TCL_OK;
}

//////////////////////////////////////////////////////////////////////
//  SEARCH and TREE functions

int sc_tree(ClientData cd, Tcl_Interp *ti, int argc, const char **argv) {
  static const char *options[] = {"stats", "cachesize", "cacheinfo", "nags",
                                  "timing", nullptr};
  enum { TREE_STATS, TREE_CACHESIZE, TREE_CACHEINFO, TREE_NAGS, TREE_TIMING };

  int index = -1;
  if (argc > 1) {
    index = strUniqueMatch(argv[1], options);
  }

  switch (index) {
  case TREE_STATS:
    return sc_tree_stats(cd, ti, argc, argv);

  case TREE_CACHESIZE:
    return sc_tree_cachesize(cd, ti, argc, argv);

  case TREE_CACHEINFO:
    return sc_tree_cacheinfo(cd, ti, argc, argv);

  case TREE_NAGS:
    return sc_tree_nags(cd, ti, argc, argv);

  case TREE_TIMING: {
    if (argc != 3)
      return errorResult(ti, "Usage: sc_tree timing <base>");
    auto base = DBasePool::getBase(strGetUnsigned(argv[2]));
    if (!base)
      return UI_Result(ti, ERROR_BadArg, 0);
    UI_List res(3);
    res.push_back(static_cast<int>(base->treeTiming.search_ms));
    res.push_back(static_cast<int>(base->treeTiming.stats_ms));
    res.push_back(base->treeTiming.search_cache_hit ? 1 : 0);
    return UI_Result(ti, OK, res);
  }

  default:
    return InvalidCommand(ti, "sc_tree", options);
  }

  return TCL_OK;
}

// @returns the tree stats of the specified filter
int sc_tree_stats(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  static const char *usage = "Usage: sc_tree stats baseId filterId [<0|1>] "
                             "[alpha|eco|frequency|score] [moveDepth]";

  // Sort options: these should match the moveSortE enumerated type.
  static const char *sortOptions[] = {"alpha", "eco", "frequency", "score",
                                      nullptr};
  // Enumeration of possible move-sorting methods for tree mode:
  enum moveSortE { SORT_ALPHA, SORT_ECO, SORT_FREQUENCY, SORT_SCORE };

  if (argc < 4)
    return UI_Result(ti, ERROR_BadArg, usage);

  scidBaseT *base = DBasePool::getBase(strGetUnsigned(argv[2]));
  if (!base)
    return UI_Result(ti, ERROR_BadArg, usage);

  HFilter filter = base->getFilter(argv[3]);
  if (filter == nullptr)
    return UI_Result(ti, ERROR_BadArg, usage);

  bool hideMoves = (argc > 4) ? strGetBoolean(argv[4]) : false;
  int sortMethod =
      (argc > 5) ? strUniqueMatch(argv[5], sortOptions) : SORT_FREQUENCY;
  if (sortMethod < 0)
    return UI_Result(ti, ERROR_BadArg, usage);

  // Parse moveDepth parameter (default to 1 for backward compatibility)
  int moveDepth = (argc > 6) ? strGetInteger(argv[6]) : 1;
  if (moveDepth < 1)
    moveDepth = 1;
  if (moveDepth > 4)
    moveDepth = 4;

  Position searchPos = *(db->game->GetCurrentPos());
  const auto t0 = std::chrono::steady_clock::now();
  bool cancelled = false;
  auto tree =
      base->getTreeStat(filter, moveDepth, UI_CreateProgress(ti), &cancelled);
  base->treeTiming.stats_ms =
      std::chrono::duration_cast<std::chrono::milliseconds>(
          std::chrono::steady_clock::now() - t0)
          .count();
  if (cancelled)
    return UI_Result(ti, ERROR_UserCancel);

  // Calculate ECO for a move sequence (use ECO after all moves applied)
  auto calc_eco = [&](auto const &moves) {
    ecoT eco = ECO_None;
    if (ecoBook && !moves.empty()) {
      Position tempPos = searchPos;
      for (auto const &move : moves) {
        if (!move)
          break;
        simpleMoveT sm;
        if (move.isCastle()) {
          auto side = move.getTo() > move.getFrom() ? KING : QUEEN;
          tempPos.makeMove(move.getFrom(), move.getFrom(), side, sm);
        } else {
          auto promo = move.isPromo() ? move.getPromo() : INVALID_PIECE;
          tempPos.makeMove(move.getFrom(), move.getTo(), promo, sm);
        }
        tempPos.DoSimpleMove(sm);
      }
      eco = ecoBook->findECO(&tempPos);
    }
    return eco;
  };

  char tempTrans[256]; // Increased size for move sequences
  // Format move sequence as "move1 move2 move3 ..."
  auto calc_san = [&](auto const &moves) {
    tempTrans[0] = '\0';
    if (moves.empty()) {
      strcpy(tempTrans, "[end]");
      return;
    }
    std::string result;
    static const size_t MAX_RESULT = 1024;
    for (size_t i = 0; i < moves.size(); i++) {
      if (i > 0)
        result += " ";
      if (moves[i]) {
        char moveStr[10];
        strcpy(moveStr, moves[i].getSAN().c_str());
        transPieces(moveStr);
        result += moveStr;
      } else {
        result += "[end]";
      }
      if (result.size() >= MAX_RESULT) {
        result.resize(MAX_RESULT);
        break;
      }
    }
    strncpy(tempTrans, result.c_str(), sizeof(tempTrans) - 1);
    tempTrans[sizeof(tempTrans) - 1] = '\0';
  };

  if (sortMethod == SORT_ALPHA) { // icase alphabetical order
    std::sort(tree.begin(), tree.end(), [&](auto const &a, auto const &b) {
      calc_san(a.moves);
      std::string temp = tempTrans;
      calc_san(b.moves);
      return temp.compare(tempTrans) < 0;
    });

  } else if (sortMethod == SORT_ECO) { // Order by eco code
    std::sort(tree.begin(), tree.end(), [&](auto const &a, auto const &b) {
      return calc_eco(a.moves) < calc_eco(b.moves);
    });

  } else if (sortMethod == SORT_SCORE) { // Order by success
    if (searchPos.GetToMove() == WHITE) {
      std::sort(tree.begin(), tree.end(), [&](auto const &a, auto const &b) {
        return a.score() > b.score();
      });
    } else {
      std::sort(tree.begin(), tree.end(), [&](auto const &a, auto const &b) {
        return a.score() < b.score();
      });
    }
  }

  char temp[512]; // Increased size to accommodate longer move sequences
  std::string output;
  const char *titleRow = "    Move(s)                   ECO       Frequency    "
                         "Score  AvElo Perf avLen AvYear %Draws     %Win";
  titleRow = translate(ti, "TreeTitleRow", titleRow);
  output.append(titleRow);

  auto format_output = [&](auto const &node, auto &dest) {
    const auto avgElo = static_cast<int>(node.avgElo());
    const auto avgYear = static_cast<int>(node.avgYear());
    const auto pctDraws = static_cast<int>(node.percDraws());
    const auto score = node.score();
    const auto perf =
        node.eloCount < 10 ? 0 : static_cast<int>(node.eloPerformance());
    const auto avLen = node.avgLength();

    std::snprintf(temp, sizeof(temp), "  %3d%c%1d%%", score / 10,
                  decimalPointChar, score % 10);
    dest.append(temp);
    if (avgElo == 0) {
      dest.append("      ");
    } else {
      std::snprintf(temp, sizeof(temp), "  %4d", avgElo);
      dest.append(temp);
    }
    if (perf == 0) {
      dest.append("      ");
    } else {
      std::snprintf(temp, sizeof(temp), "  %4d", perf);
      dest.append(temp);
    }
    if (avLen == 0) {
      dest.append("      ");
    } else {
      std::snprintf(temp, sizeof(temp), "  %4d", avLen);
      dest.append(temp);
    }
    if (avgYear == 0) {
      dest.append("      ");
    } else {
      std::snprintf(temp, sizeof(temp), "  %4d", avgYear);
      dest.append(temp);
    }
    std::snprintf(temp, sizeof(temp), "  %3d%%", pctDraws);
    dest.append(temp);

    const auto winPct = node.winPercentage();
    std::snprintf(temp, sizeof(temp), "     %3d%c%02d%%", winPct / 100,
                  decimalPointChar, winPct % 100);
    dest.append(temp);
  };

  if (tree.size() > 0) {
    TreeNode totals({});
    for (auto const &node : tree) { // reduce
      totals.freq[0] += node.freq[0];
      totals.freq[RESULT_White] += node.freq[RESULT_White];
      totals.freq[RESULT_Black] += node.freq[RESULT_Black];
      totals.freq[RESULT_Draw] += node.freq[RESULT_Draw];
      totals.eloWhiteSum += node.eloWhiteSum;
      totals.eloBlackSum += node.eloBlackSum;
      totals.eloCount += node.eloCount;
      totals.yearSum += node.yearSum;
      totals.yearCount += node.yearCount;
      totals.lengthSum += node.lengthSum;
      totals.lengthCount += node.lengthCount;
    }

    // Now we print the list into the return string:
    unsigned count = 0;
    for (auto const &node : tree) {
      calc_san(node.moves);
      ecoT eco = calc_eco(node.moves);
      ecoStringT ecoStr;
      eco_ToExtendedString(eco, ecoStr);
      auto freq = long(1000ll * node.freq[0] / totals.freq[0]);
      // Adjust column width for move sequences: use %-25s for moves to handle
      // longer sequences
      std::snprintf(temp, sizeof(temp), "\n%2u: %-25s %-5s %7u:%3ld%c%1ld%%",
                    ++count, hideMoves ? "---" : tempTrans,
                    hideMoves ? "" : ecoStr, node.freq[0], freq / 10,
                    decimalPointChar, freq % 10);
      output.append(temp);
      format_output(node, output);
    }

    // Print a totals line as well, if there are any moves in the tree:
    const char *totalString = translate(ti, "TreeTotal:", "TOTAL:");
    output.append("\n__________________________________________________________"
                  "______________________________________________\n");
    std::snprintf(temp, sizeof(temp), "%-32s    %7u:100%c0%%", totalString,
                  totals.freq[0], decimalPointChar);
    output.append(temp);
    format_output(totals, output);
    output.append("\n");
  }
  return UI_Result(ti, OK, output);
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_tree_cachesize:
//    set cache size
int sc_tree_cachesize(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  if (argc != 4 && argc != 5) {
    return errorResult(ti,
                       "Usage: sc_tree cachesize <base> <entries> [<bytes>]");
  }
  auto base = DBasePool::getBase(strGetInteger(argv[2]));
  if (base) {
    const size_t maxBytes = (argc == 5)
                                ? strGetUnsigned(argv[4])
                                : TreeCache::DefaultMaxBytes;
    base->treeCache.CacheResize(strGetUnsigned(argv[3]), maxBytes);
  }
  return TCL_OK;
}
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_tree_cacheinfo:
//    returns {maxEntries usedEntries maxBytes usedBytes}
int sc_tree_cacheinfo(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  if (argc != 3) {
    return errorResult(ti, "Usage: sc_tree cacheinfo <base>");
  }
  auto base = DBasePool::getBase(strGetInteger(argv[2]));
  if (!base)
    return UI_Result(ti, OK, 0);

  UI_List res(4);
  res.push_back(static_cast<long long>(base->treeCache.MaxEntries()));
  res.push_back(static_cast<long long>(base->treeCache.Count()));
  res.push_back(static_cast<long long>(base->treeCache.MaxBytes()));
  res.push_back(static_cast<long long>(base->treeCache.UsedBytes()));
  return UI_Result(ti, OK, res);
}
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_tree_nags:
//    Extract evaluation NAGs from games in the tree filter.
//    Returns a Tcl list: { {moveSAN nagSym count ...} ... }
int sc_tree_nags(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  static const char *usage = "Usage: sc_tree nags baseId filterId [minElo]";
  if (argc < 4)
    return UI_Result(ti, ERROR_BadArg, usage);

  scidBaseT *base = DBasePool::getBase(strGetUnsigned(argv[2]));
  if (!base)
    return UI_Result(ti, ERROR_BadArg, usage);

  HFilter filter = base->getFilter(argv[3]);
  if (filter == nullptr)
    return UI_Result(ti, ERROR_BadArg, usage);

  eloT minElo = (argc > 4) ? static_cast<eloT>(strGetUnsigned(argv[4])) : 0;

  auto results = base->getTreeNAGs(filter, minElo);

  UI_List resList(results.size());
  for (auto& entry : results) {
    size_t nPairs = entry.nagFreqs.size();
    UI_List entryInfo(1 + 2 * nPairs);
    entryInfo.push_back(entry.moveSAN);
    for (auto& [nag, count] : entry.nagFreqs) {
      char temp[16];
      game_printNag(nag, temp, true, PGN_FORMAT_Plain);
      entryInfo.push_back(temp);
      entryInfo.push_back(count);
    }
    resList.push_back(entryInfo);
  }
  return UI_Result(ti, OK, resList);
}

// Case-insensitive substring search for comments. strContains() is
// case-sensitive; strIsCasePrefix() folds ASCII letters but leaves UTF-8
// bytes (e.g. German umlauts) as they are.
static bool commentContains(const char *comment, const char *text) {
  while (*comment) {
    if (strIsCasePrefix(text, comment)) return true;
    ++comment;
  }
  return false;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_search_comments:
//    Searches the comments of the games in a filter, including variations.
//    Usage: sc_search comments <text> ?filter?
//           sc_filter search <base> <filter> comments <text>
//    Returns a flat Tcl list: game pgnOffset ply white black move comment ...
int sc_search_comments(Tcl_Interp *ti, const scidBaseT *base, HFilter filter,
                       int argc, const char **argv) {
  if (argc != 3 || filter == nullptr) {
    return errorResult(ti,
                       "Usage: sc_search comments <text> [filter]\n"
                       "       sc_filter search <base> <filter> comments <text>");
  }
  const char *text = argv[2];
  if (text[0] == '\0') {
    return errorResult(ti, "Search text is empty.");
  }
  // The progress callback evaluates Tcl; a script it runs must not close the
  // base this scan is reading.
  BusyGuard busy(*base);

  struct Hit {
    gamenumT game;
    unsigned offset;
    uint ply;
    uint counter;
    std::string white;
    std::string black;
    std::string move;
    std::string comment;
  };
  std::vector<Hit> hits;
  Game game;
  Progress progress = UI_CreateProgress(ti);
  const size_t total = filter.size();
  size_t done = 0;

  for (auto gnum : filter) {
    if ((++done % 1024) == 0 && !progress.report(done, total)) {
      return UI_Result(ti, ERROR_UserCancel);
    }
    const IndexEntry *ie = base->getIndexEntry(gnum);
    if (ie == nullptr) {
      continue;
    }
    // Same index data as the header search's Comments flag: a game with no
    // comments cannot contain a matching comment, so skip loading and
    // parsing it. The count includes comments in variations.
    if (!ie->GetCommentsFlag()) {
      continue;
    }
    if (base->getGame(*ie, game) != OK) {
      continue;
    }

    game.MoveToStart();
    while (true) {
      const char *comment = game.GetMoveComment();
      if (comment != nullptr && comment[0] != '\0' &&
          commentContains(comment, text)) {
        char san[10] = "";
        uint ply = game.GetCurrentPly();
        if (ply > 0) game.GetPrevSAN(san);
        hits.push_back({gnum + 1, game.GetLocationInPGN(), ply,
                        game.GetCurrentPos()->GetPlyCounter(),
                        game.GetWhiteStr(), game.GetBlackStr(), san, comment});
      }
      if (game.MoveForwardInPGN() != OK) break;
    }
  }
  if (total > 0 && !progress.report(total, total)) {
    return UI_Result(ti, ERROR_UserCancel);
  }

  UI_List res(hits.size() * 8);
  for (const auto &hit : hits) {
    res.push_back(hit.game);
    res.push_back(hit.offset);
    res.push_back(hit.ply);
    res.push_back(hit.counter);
    res.push_back(hit.white);
    res.push_back(hit.black);
    res.push_back(hit.move);
    res.push_back(hit.comment);
  }
  return UI_Result(ti, OK, res);
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_search:
//    Search function interface.
int sc_search(ClientData cd, Tcl_Interp *ti, int argc, const char **argv) {
  static const char *options[] = {"board", "comments", "header", "material",
                                  "cql", nullptr};
  enum { OPT_BOARD, OPT_COMMENTS, OPT_HEADER, OPT_MATERIAL, OPT_CQL };

  int index = -1;
  if (argc > 1) {
    index = strUniqueMatch(argv[1], options);
  }
  int ret = TCL_OK;

  if (!db->inUse) {
    return errorResult(ti, errMsgNotOpen(ti));
  }

  switch (index) {
  case OPT_BOARD:
    ret = sc_search_board(ti, db, db->getFilter("dbfilter"), argc, argv);
    break;

  case OPT_COMMENTS: {
    // sc_search comments <text> ?filter? - the filter is resolved here, so the
    // scan itself takes only the text.
    if (argc != 3 && argc != 4)
      return errorResult(ti, "Usage: sc_search comments <text> [filter]");
    HFilter filter = db->getFilter(argc > 3 ? argv[3] : "dbfilter");
    if (filter == nullptr)
      return errorResult(ti, "Invalid filter.");
    ret = sc_search_comments(ti, db, filter, 3, argv);
    break;
  }

  case OPT_HEADER: {
    HFilter filter = db->getFilter("dbfilter");
    ret = sc_search_header(cd, ti, db, filter, argc, argv);
    break;
  }

  case OPT_MATERIAL:
    ret = sc_search_material(ti, db, db->getFilter("dbfilter"), argc, argv);
    break;

  case OPT_CQL:
    ret = sc_search_cql(ti, db, db->getFilter("dbfilter"), argc, argv, true);
    break;

  default:
    return InvalidCommand(ti, "sc_search", options);
  }

  return ret;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_search_board:
//    Searches for exact match for the current position.
//    if <base> is present, search for current position in base <base>,
//    and sets <base> filter accordingly
int sc_search_board(Tcl_Interp *ti, const scidBaseT *dbase, HFilter filter,
                    int argc, const char **argv) {
  ASSERT(dbase != nullptr && filter != nullptr);

  const char *usageStr =
      "Usage: sc_search board <filterOp> <searchType> <searchInVars> <flip> "
      "[<fen>]";

  if (argc != 6 && argc != 7)
    return errorResult(ti, usageStr);

  filterOpT filterOp = strGetFilterOp(argv[2]);

  BoardSearchOptions searchOptions;
  switch (argv[3][0]) {
  case 'E':
    searchOptions.matchType = GAME_EXACT_MATCH_Exact;
    searchOptions.useIndexOptimizations = true;
    break;
  case 'P':
    searchOptions.matchType = GAME_EXACT_MATCH_Pawns;
    searchOptions.useIndexOptimizations = true;
    break;
  case 'F':
    searchOptions.matchType = GAME_EXACT_MATCH_Fyles;
    searchOptions.useIndexOptimizations = false;
    break;
  case 'M':
    searchOptions.matchType = GAME_EXACT_MATCH_Material;
    searchOptions.useIndexOptimizations = false;
    break;
  default:
    return errorResult(ti, usageStr);
  }

  searchOptions.searchInVariations = strGetBoolean(argv[4]);
  searchOptions.ignoreColors = strGetBoolean(argv[5]);

  // If the filter operation is to reset the filter, reset it:
  if (filterOp == FILTEROP_RESET) {
    filter->includeAll();
    filterOp = FILTEROP_AND;
  }
  const size_t startFilterCount = filter->size();

  // Collect the games to search: for AND those currently in the filter,
  // for OR those excluded from it.
  std::vector<gamenumT> candidates;
  const gamenumT numGames = dbase->numGames();
  if (filterOp == FILTEROP_AND) {
    candidates.reserve(filter->size());
    for (auto gnum : filter)
      candidates.push_back(gnum);
  } else {
    candidates.reserve(numGames - filter->size());
    for (gamenumT gnum = 0; gnum < numGames; ++gnum) {
      if (filter.get(gnum) == 0)
        candidates.push_back(gnum);
    }
  }

  Timer timer; // Start timing this search.
  std::vector<Position> positions;
  // An empty FEN is what the search window sends when no game is loaded: it
  // means "the current position", the same as sending none.
  if (argc == 7 && *argv[6] != '\0') {
    // A step a view replays names the position it was searched on. The main
    // window may well show another one by the time the chain is replayed, and
    // the answer has to stay what it was.
    Position pos;
    if (pos.ReadFromFEN(argv[6]) != OK)
      return errorResult(ti, usageStr);
    positions.push_back(pos);
  } else {
    positions.push_back(*db->game->GetCurrentPos());
  }
  BoardSearchResult result = boardSearch(*dbase, candidates, positions,
                                         searchOptions, UI_CreateProgress(ti));
  if (result.status == BoardSearchStatus::Cancelled) {
    return UI_Result(ti, ERROR_UserCancel);
  }

  for (size_t i = 0; i < candidates.size(); ++i) {
    const gamenumT gnum = candidates[i];
    const uint8_t ply = result.ply[i];
    if (filterOp == FILTEROP_AND) {
      filter.set(gnum, ply);
    } else if (ply != 0) {
      filter.set(gnum, ply);
    }
  }

  if (result.readError) {
    return errorResult(ti, "Error reading game file.");
  }

  // Print statistics and time for the search:
  char temp[200];
  int centisecs = timer.CentiSecs();
  sprintf(temp, "%lu / %lu  (%d%c%02d s)",
          static_cast<unsigned long>(filter->size()),
          static_cast<unsigned long>(startFilterCount), centisecs / 100,
          decimalPointChar, centisecs % 100);
  Tcl_AppendResult(ti, temp, nullptr);
  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_search_moves:
//    Searches the main line of the games for a sequence of moves.
//    Usage: sc_filter search <baseId> <filter> moves <moves> <sideToMove>
//           <mateOnly> [-filter <op>]
//      <moves>: a Tcl list of SAN moves; "?" matches any single move
//      <sideToMove>: w, b or wb -- the side that must be to move before the
//                    first move of the sequence
//      <mateOnly>: true if the position after the last move must be checkmate
int sc_search_moves(Tcl_Interp *ti, const scidBaseT *dbase, HFilter filter,
                    int argc, const char **argv) {
  ASSERT(dbase != nullptr && filter != nullptr);

  const char *usageStr =
      "Usage: sc_filter search <baseId> <filter> moves <moves> <sideToMove> "
      "<mateOnly>";
  if (argc < 4)
    return errorResult(ti, usageStr);

  filterOpT filterOp = FILTEROP_AND;
  for (int i = 4; i + 1 < argc; ++i) {
    if (std::strcmp(argv[i], "-filter") == 0) {
      filterOp = strGetFilterOp(argv[i + 1]);
      break;
    }
  }

  std::vector<std::string> moves;
  {
    Tcl_Size n_moves = 0;
    const char **m_argv = nullptr;
    if (Tcl_SplitList(ti, argv[1], &n_moves, &m_argv) != TCL_OK)
      return errorResult(ti, "Error splitting the move list.");
    moves.reserve(n_moves);
    for (Tcl_Size i = 0; i < n_moves; ++i) {
      if (*m_argv[i] != '\0')
        moves.emplace_back(m_argv[i]);
    }
    Tcl_Free((char *)m_argv);
  }
  if (moves.empty())
    return errorResult(ti, "No moves specified.");

  const std::string_view side(argv[2]);
  bool wToMove = (side == "w" || side == "W");
  bool bToMove = (side == "b" || side == "B");
  if (!wToMove && !bToMove) // "wb", "both" or anything else: either side
    wToMove = bToMove = true;
  const bool mateOnly = strGetBoolean(argv[3]);

  Progress progress = UI_CreateProgress(ti);
  Timer timer; // Start timing this search.

  // If filter operation is to reset the filter, reset it:
  if (filterOp == FILTEROP_RESET) {
    filter->includeAll();
    filterOp = FILTEROP_AND;
  }
  const size_t startFilterCount = filter->size();
  const gamenumT totalGames = dbase->numGames();

  // Collect candidates, respecting the filterOp: AND searches the games in the
  // filter, OR the games out of it. Games without a gamefile record are dropped
  // from the filter when searching it, and never added to it.
  std::vector<gamenumT> candidates;
  candidates.reserve(totalGames / 4);
  for (gamenumT gn = 0; gn < totalGames; ++gn) {
    const bool inFilter = (filter.get(gn) != 0);
    if (dbase->getIndexEntry(gn)->GetLength() == 0) {
      if (filterOp == FILTEROP_AND && inFilter)
        filter.set(gn, 0);
      continue;
    }
    if (filterOp == FILTEROP_AND ? !inFilter : inFilter)
      continue;
    candidates.push_back(gn);
  }

  // results[i] is the ply to display for candidates[i]: 0 = no match, the ply
  // of the matched move otherwise. A read failure is recorded separately: the
  // filter value is a byte, so a match in a very long game is capped at 255 and
  // must not be mistaken for an error.
  std::vector<byte> results(candidates.size(), 0);
  std::vector<byte> readErrors(candidates.size(), 0);
  bool readError = false;
  std::atomic<size_t> n_done{0};
  std::atomic<bool> cancelled{false};

  const size_t cand_total = candidates.size();
  const unsigned nThreads =
      std::max(1u, std::min(std::thread::hardware_concurrency(), 8u));
  const size_t chunkSize = (cand_total + nThreads - 1) / nThreads;

  auto search_chunk = [&](size_t begin, size_t end) {
    Game g; // Per-thread Game object
    for (size_t ci = begin; ci < end; ++ci) {
      if (cancelled.load(std::memory_order_relaxed))
        return;

      const gamenumT gameNum = candidates[ci];
      byte res = 0;
      ByteBuffer bbuf = dbase->getGame(*dbase->getIndexEntry(gameNum));
      if (!bbuf) {
        readErrors[ci] = 1;
      } else if (g.DecodeMovesOnly(bbuf) == OK &&
                 g.MoveMatch(moves, wToMove, bToMove, mateOnly)) {
        // The filter value is 1 + the number of half-moves to play before
        // displaying, so the game opens on the position the move is played
        // from.
        const auto ply = g.GetCurrentPly() + 1;
        res = static_cast<byte>(ply > 255 ? 255 : ply);
      }
      results[ci] = res;
      n_done.fetch_add(1, std::memory_order_relaxed);
    }
  };

  std::vector<std::future<void>> futures;
  futures.reserve(nThreads);
  for (unsigned t = 0; t < nThreads; ++t) {
    const size_t begin = t * chunkSize;
    if (begin >= cand_total)
      break;
    const size_t end = std::min(begin + chunkSize, cand_total);
    futures.push_back(std::async(std::launch::async, search_chunk, begin, end));
  }

  // Report progress (and honour the Stop button) while the chunks run.
  size_t lastReport = 0;
  while (n_done.load(std::memory_order_relaxed) < cand_total) {
    const size_t done = n_done.load(std::memory_order_relaxed);
    if (done != lastReport) {
      lastReport = done;
      if (!progress.report(done, cand_total)) {
        cancelled.store(true, std::memory_order_relaxed);
        break;
      }
    }
    std::this_thread::sleep_for(std::chrono::milliseconds(50));
  }
  for (auto &f : futures)
    f.get();

  if (cancelled.load(std::memory_order_relaxed))
    return UI_Result(ti, ERROR_UserCancel);

  // Apply results to the filter serially.
  for (size_t ci = 0; ci < cand_total; ++ci) {
    const gamenumT gameNum = candidates[ci];
    if (readErrors[ci]) {
      readError = true;
      filter.set(gameNum, 0);
      continue;
    }
    const byte ply = results[ci];
    if (filterOp == FILTEROP_AND) {
      // For AND: keep the game at its match ply, or exclude if no match.
      filter.set(gameNum, ply);
    } else if (ply > 0) { // For OR: only add the game if it matched.
      filter.set(gameNum, ply);
    }
  }

  progress.report(1, 1);

  if (readError)
    return errorResult(ti, "Error reading game file.");

  // Print statistics and time for the search:
  char temp[200];
  const int centisecs = timer.CentiSecs();
  sprintf(temp, "%lu / %lu  (%d%c%02d s)",
          static_cast<unsigned long>(filter->size()),
          static_cast<unsigned long>(startFilterCount), centisecs / 100,
          decimalPointChar, centisecs % 100);
  Tcl_AppendResult(ti, temp, nullptr);
  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_search_cql:
//    Searches the database with a Chess Query Language query.
//
//    The CQL engine imported from Scid vs. PC (src/cql/) keeps the parse
//    tree, the "current game" and its error longjmp() target in thread-local
//    storage, and it reports every syntax and runtime error with longjmp().
//    This driver parses the query once to validate it and to read the
//    :gamenumber range, then splits the candidates across worker threads; each
//    worker parses its own copy of the query (the engine cannot share a parse
//    tree) and matches its own games, so a worker's bindings and marks cannot
//    leak into another's. The main thread only polls progress and
//    cancellation while they run, because reporting progress and processing
//    the Stop button evaluate Tcl. Any engine error, wherever it happens,
//    becomes a normal search error string. Games outside a query's
//    :gamenumber range, and games its game-level tag filters reject, are the
//    things it answers from the index entry, skipping a decode the engine
//    would only throw away.
//
//    Usage (the first form is Scid vs. PC's, so its Tcl search code ports
//    unchanged; the second and third are the short and the generic forms):
//      sc_search cql <filterOp> <stripSwitch> <silentSwitch> <cql>
//      sc_search cql <cql>
//      sc_filter search <base> <filter> cql <cql> [-filter <operation>]
// strGetFilterOp() reads the first letter only and falls back to RESET, so a
// unknown word would silently reset the filter. The generic form accepts the
// names it documents and nothing else.
static bool isFilterOpName(const char *s) {
  const auto same = [](const char *text, const char *name) {
    for (; *text != '\0' && *name != '\0'; ++text, ++name) {
      if (tolower(static_cast<unsigned char>(*text)) != *name)
        return false;
    }
    return *text == '\0' && *name == '\0';
  };
  if (s[0] != '\0' && s[1] == '\0')
    return s[0] == '0' || s[0] == '1' || s[0] == '2';
  return same(s, "and") || same(s, "or") || same(s, "reset");
}

int sc_search_cql(Tcl_Interp *ti, const scidBaseT *dbase, HFilter filter,
                  int argc, const char **argv, bool legacyForm) {
  ASSERT(dbase != nullptr && filter != nullptr);

  // The progress callback evaluates Tcl, and a script it runs could try to
  // close the base (sc_base close, sc_clipbase clear) while the workers are
  // still reading its index and game file. Marking it busy for the whole
  // search makes those commands refuse, as they already do for the tree
  // search's callback (see scidbaseT::scanGamePositions()).
  BusyGuard busy(*dbase);

  const char *usageStr =
      "Usage: sc_search cql <filterOp> <stripSwitch> <silentSwitch> <cql>\n"
      "       sc_search cql <cql>\n"
      "       sc_filter search <base> <filter> cql <cql> [-filter <operation>]";
  // The two grammars are chosen by the caller, never inferred from the
  // argument count: a malformed generic call must not slip into the positional
  // one. The generic form is <query> followed by option pairs.
  if (legacyForm) {
    if (argc != 3 && argc != 6)
      return errorResult(ti, usageStr);
  } else if (argc < 3 || ((argc - 3) % 2) != 0) {
    return errorResult(ti, usageStr);
  }

  // argv[0] is "sc_search" and argv[1] is "cql".
  filterOpT filterOp = FILTEROP_AND;
  bool silentSwitch = true;
  const char *query = argv[2];
  if (legacyForm && argc == 6) {
    filterOp = strGetFilterOp(argv[2]);
    // argv[3] (stripSwitch) removes the "MATCH" markers a previous CQL run
    // left in the games. Nothing is written back to the database here - the
    // annotated Game is thrown away with the search - so there is nothing to
    // strip and the switch is accepted but has no effect.
    query = argv[5];
    // argv[4] is Scid vs. PC's "Allow Comments" option, passed as a
    // switch: "1" allows comments, so the engine runs non-silent. This
    // is upstream's silentSwitch, with upstream's polarity.
    silentSwitch = (argv[4][0] != '1');
  } else {
    for (int i = 3; i + 1 < argc; i += 2) {
      if (strcmp(argv[i], "-filter") != 0 || !isFilterOpName(argv[i + 1]))
        return errorResult(ti, usageStr);
      filterOp = strGetFilterOp(argv[i + 1]);
    }
  }
  if (query[0] == '\0')
    return errorResult(ti, "The CQL query is empty.");

  // Take a private copy of the query before anything evaluates Tcl code: the
  // engine keeps a pointer to it for the whole parse (and every token copies
  // from it), and creating the progress bar below runs Tcl.
  const std::string queryText(query);

  // Parse the query. A syntax error is a normal, reportable failure: the
  // engine longjmp()s out of its own parser and the adapter catches it.
  std::string cqlError;
  if (!CqlQueryParse(queryText.c_str(), silentSwitch, &cqlError)) {
    CqlQueryReset();
    Tcl_ResetResult(ti);
    Tcl_AppendResult(ti, cqlError.c_str(), nullptr);
    return errorResult(ti, ERROR_BadArg, nullptr);
  }

  Progress progress = UI_CreateProgress(ti);
  // Creating the progress bar evaluates "::progressCallBack init" and leaves
  // the error in the interpreter result when there is no such Tcl command (a
  // headless run, the test harnesses), so the result is cleared before this
  // command writes its own message into it.
  Tcl_ResetResult(ti);
  Timer timer; // Start timing this search.
  // A reset filter operation starts from every game, but the reset itself is
  // deferred: nothing may touch the filter until the search has succeeded, so a
  // query that fails a parse, fails at runtime or is cancelled leaves dbfilter
  // exactly as it was (the window and the help page promise that, and the game
  // list shows the filter).
  const bool resetFilter = (filterOp == FILTEROP_RESET);
  if (resetFilter)
    filterOp = FILTEROP_AND;
  const gamenumT totalGames = dbase->numGames();
  const size_t startFilterCount =
      resetFilter ? static_cast<size_t>(totalGames) : filter->size();

  // Collect candidates, respecting the filterOp: AND searches the games in the
  // filter, OR the games out of it. Games without a gamefile record are dropped
  // from the filter when searching it, and never added to it; the drop is
  // remembered rather than applied, for the same reason the results are.
  std::vector<gamenumT> candidates;
  std::vector<gamenumT> unreadable; // in the filter, but with no gamefile record
  // Index entries with no game record at all, in either scope. Counted apart
  // from `unreadable`, which also drives the filter drop below and so only
  // holds the games that were in the filter.
  size_t missingRecords = 0;
  candidates.reserve(totalGames / 4);
  for (gamenumT gn = 0; gn < totalGames; ++gn) {
    const bool inFilter = resetFilter || (filter.get(gn) != 0);
    if (dbase->getIndexEntry(gn)->GetLength() == 0) {
      ++missingRecords;
      if (filterOp == FILTEROP_AND && inFilter)
        unreadable.push_back(gn);
      continue;
    }
    if (filterOp == FILTEROP_AND ? !inFilter : inFilter)
      continue;
    candidates.push_back(gn);
  }

  // results[i] is the ply to display for candidates[i]: 0 = no match, the ply
  // of the first matching move otherwise. The filter value is a byte, so a
  // match in a very long game is capped and must not be mistaken for an error.
  const size_t cand_total = candidates.size();
  std::vector<byte> results(cand_total, 0);
  bool engineError = false;
  bool cancelled = false;
  // Games the search had to skip because their record does not decode. The
  // index entries with no record at all are collected in `unreadable` above;
  // both are reported, so a large database holding damaged games does not drop
  // them from the count without saying so. Atomic because the workers each
  // count their own.
  std::atomic<size_t> decodeFailures{0};

  // The game-number bounds of ":gamenumber", when the query has them. They can
  // be answered from the parsed query before a game is decoded: the engine's
  // own check in CqlMatchGame() runs only after a full decode, which is wasted
  // work for every game the query is going to discard.
  int firstQueryGame = 0;
  int lastQueryGame = 0;
  const bool limitsGames =
      CqlQueryGameNumberRange(&firstQueryGame, &lastQueryGame);
  const NameBase *names = dbase->getNameBase();

  // The engine's first error, claimed with an atomic exchange: every thread
  // runs the same query, so the first failure is as good as any, and the
  // message must be copied before the worker that hit it resets the engine.
  std::atomic<bool> errorClaimed{false};
  // Set when a worker fails or the search is cancelled: the other workers stop
  // at their next game instead of finishing a search whose result is known to
  // be discarded.
  std::atomic<bool> stopWorkers{false};

  auto claimError = [&](std::string &message) {
    if (!errorClaimed.exchange(true))
      cqlError = std::move(message);
  };

  // Match one candidate. Every calling thread must have parsed the query: the
  // engine's parse tree, variables and mark state are per thread, so `game`
  // and the engine state belong to the caller.
  auto matchOne = [&](size_t ci, Game &game) {
    const gamenumT gameNum = candidates[ci];

    // Outside the query's game-number range: the engine would discard the game
    // without matching it, so do not decode it. results[ci] stays 0, which the
    // filter update below treats as a non-match (excluded for AND, not added
    // for OR), exactly as the engine's own rejection would.
    if (limitsGames) {
      const long long queryGameNumber = static_cast<long long>(gameNum) + 1;
      if (queryGameNumber < firstQueryGame ||
          queryGameNumber > lastQueryGame)
        return;
    }

    // Game-level tag filters (result, players, event, site, year, Elo) are
    // answered from the index entry, before the decode: the engine checks them
    // first anyway, and their values are exactly the ones Game::Decode() would
    // load from the index and the name base.
    const IndexEntry *indexEntry = dbase->getIndexEntry(gameNum);
    if (CqlQueryIndexRejectsGame(*indexEntry, *names))
      return;

    // The engine caches things about the game it is working on under that
    // game's number (see MarkBoard::getLegalMoves()), and :gamenumber and echo
    // annotations read it, so it has to be set before matching, not after.
    CqlSetGameNumber(gameNum + 1);

    // Game::Decode() starts from Clear(), so reusing one Game per thread
    // cannot leak a position, a comment or a variation from the game before.
    // A record that does not decode is skipped, not fatal: its filter slot is
    // left at 0 below (AND) or simply not added (OR), exactly as the other
    // searches handle a game whose record cannot be read.
    if (dbase->getGame(*indexEntry, game) != OK) {
      decodeFailures.fetch_add(1, std::memory_order_relaxed);
      return;
    }

    unsigned firstPly = 0;
    std::string error;
    const CqlMatchResult res = CqlQueryMatchGame(&game, &firstPly, &error);
    if (res == CqlMatchResult::Error) {
      char where[80];
      snprintf(where, sizeof(where), "CQL error in game %u: ",
               static_cast<unsigned>(gameNum + 1));
      error.insert(0, where);
      claimError(error);
      stopWorkers.store(true, std::memory_order_relaxed);
      return;
    }
    if (res == CqlMatchResult::Match) {
      // The filter value is 1 + the ply of the first match, so the game list
      // opens on the matched position, the same convention sc_search_moves
      // uses for the position its move is played from.
      const unsigned ply = (firstPly > 254 ? 254 : firstPly) + 1;
      results[ci] = static_cast<byte>(ply);
    }
  };

  // Up to 8 threads, and only when the shards are big enough to pay for
  // parsing the query once per thread and for the thread setup: about 1024
  // candidates each. A small search keeps the one-thread path below, which
  // uses the parse already made above.
  const unsigned hardware = std::thread::hardware_concurrency();
  const unsigned maxThreads = std::max(1u, std::min(hardware, 8u));
  const unsigned byWork = static_cast<unsigned>(
      std::max<size_t>(1, (cand_total + 1023) / 1024));
  const unsigned nThreads = std::min(maxThreads, byWork);

  if (nThreads <= 1) {
    Game game;
    for (size_t ci = 0; ci < cand_total; ++ci) {
      if ((ci % 1024) == 0 && !progress.report(ci, cand_total)) {
        cancelled = true;
        break;
      }
      matchOne(ci, game);
      if (stopWorkers.load(std::memory_order_relaxed))
        break;
    }
  } else {
    // Progress the workers have published so far. An atomic per game would
    // bounce one cache line between the workers for the whole scan, so each
    // worker adds its count in batches of 64.
    std::atomic<size_t> processed{0};

    auto worker = [&](size_t begin, size_t end) {
      // The engine cannot share a parse tree between threads, so every worker
      // parses its own: the tree, its variables and its mark cache are what
      // matching mutates, and they are all thread-local.
      std::string parseError;
      if (!CqlQueryParse(queryText.c_str(), silentSwitch, &parseError)) {
        claimError(parseError);
        stopWorkers.store(true, std::memory_order_relaxed);
        CqlQueryReset();
        return;
      }

      Game game;
      size_t localDone = 0;
      for (size_t ci = begin; ci < end; ++ci) {
        if (stopWorkers.load(std::memory_order_relaxed))
          break;
        matchOne(ci, game);
        if (++localDone % 64 == 0)
          processed.fetch_add(64, std::memory_order_relaxed);
      }
      processed.fetch_add(localDone % 64, std::memory_order_relaxed);
      // Release this thread's parse tree and engine state, whatever happened:
      // the thread exits after this call.
      CqlQueryReset();
    };

    std::vector<std::future<void>> futures;
    futures.reserve(nThreads);
    const size_t chunkSize = (cand_total + nThreads - 1) / nThreads;
    for (unsigned t = 0; t < nThreads; ++t) {
      const size_t begin = t * chunkSize;
      const size_t end = std::min(begin + chunkSize, cand_total);
      if (begin >= cand_total)
        break;
      futures.push_back(std::async(std::launch::async, worker, begin, end));
    }

    // The progress bar and the Stop button it polls live on this thread, so
    // keep it free: wait for the workers in 50 ms slices and report what they
    // have done, never calling Tcl from a worker.
    for (;;) {
      bool allReady = true;
      for (auto &future : futures) {
        // Wait on the first unfinished future, then just poll the rest:
        // waiting on each in turn would multiply the delay by the thread count.
        const auto slice = allReady ? std::chrono::milliseconds(0)
                                    : std::chrono::milliseconds(50);
        if (future.wait_for(slice) != std::future_status::ready)
          allReady = false;
      }
      if (!cancelled &&
          !progress.report(processed.load(std::memory_order_relaxed),
                           cand_total)) {
        cancelled = true;
        stopWorkers.store(true, std::memory_order_relaxed);
      }
      if (allReady)
        break;
    }
    for (auto &future : futures)
      future.get();
  }

  engineError = errorClaimed.load(std::memory_order_relaxed);

  if (cancelled) {
    CqlQueryReset();
    return UI_Result(ti, ERROR_UserCancel);
  }

  // The final report is the only one a search over fewer than 1024 candidates
  // ever delivers, so with a small database this is where a queued Stop click
  // is processed. It must cancel like the in-loop report does: reporting the
  // search as done and then applying its results would change the filter
  // despite the click.
  if (!progress.report(1, 1)) {
    CqlQueryReset();
    return UI_Result(ti, ERROR_UserCancel);
  }

  // Release the parse tree and the engine's global state, whether or not the
  // search completed.
  CqlQueryReset();

  if (engineError) {
    Tcl_ResetResult(ti);
    Tcl_AppendResult(ti, cqlError.c_str(), nullptr);
    return errorResult(ti, ERROR_BadArg, nullptr);
  }

  // The search succeeded: only now is the filter changed. Nothing above this
  // line touched it, so a failed or cancelled search cannot leave the database
  // filter holding a partial result while the game list still shows the old
  // one.
  if (resetFilter)
    filter->includeAll();
  for (const gamenumT gnum : unreadable)
    filter.set(gnum, 0);
  for (size_t ci = 0; ci < cand_total; ++ci) {
    const byte ply = results[ci];
    // For AND: keep the game at its match ply, or exclude it if it did not
    // match. For OR: only add the games that matched.
    if (filterOp == FILTEROP_AND || ply > 0)
      filter.set(candidates[ci], ply);
  }

  // Print statistics and time for the search. The games that could not be read
  // come back as a second list element rather than as part of this line: the
  // window says so in the user's language, which only the Tcl side can do.
  char temp[200];
  const int centisecs = timer.CentiSecs();
  sprintf(temp, "%lu / %lu  (%d%c%02d s)",
          static_cast<unsigned long>(filter->size()),
          static_cast<unsigned long>(startFilterCount), centisecs / 100,
          decimalPointChar, centisecs % 100);
  char skipped[24];
  snprintf(skipped, sizeof(skipped), "%lu",
           static_cast<unsigned long>(missingRecords +
                                      decodeFailures.load()));
  Tcl_ResetResult(ti);
  Tcl_Obj *const report = Tcl_NewListObj(0, nullptr);
  Tcl_ListObjAppendElement(ti, report, Tcl_NewStringObj(temp, -1));
  Tcl_ListObjAppendElement(ti, report, Tcl_NewStringObj(skipped, -1));
  Tcl_SetObjResult(ti, report);
  return TCL_OK;
}

void flipPattern(patternT *patt) {
  if (patt->rankMatch != NO_RANK) {
    patt->rankMatch = (RANK_1 + RANK_8) - patt->rankMatch;
  }
  patt->pieceMatch = PIECE_FLIP[patt->pieceMatch];
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// parsePattern:
//    Called by sc_search_material to extract the details of
//    a pattern parameter (e.g "no wp c ?" for no White pawn on
//    the d file).
errorT parsePattern(const char *str, patternT *patt) {
  ASSERT(str != nullptr && patt != nullptr);

  // Set up pointers to the four whitespace-separated pattern
  // parameter values in the string:
  str = strFirstWord(str);
  const char *flagStr = str;
  str = strNextWord(str);
  const char *colorPieceStr = str;
  str = strNextWord(str);
  const char *fyleStr = str;
  str = strNextWord(str);
  const char *rankStr = str;

  // Parse the color parameter: "w", "b", or "?" for no pattern.
  if (*colorPieceStr == '?') {
    // Empty pattern:
    patt->pieceMatch = EMPTY;
    return OK;
  }

  colorT color = WHITE;
  switch (tolower(*colorPieceStr)) {
  case 'w':
    color = WHITE;
    break;
  case 'b':
    color = BLACK;
    break;
  default:
    return ERROR;
  }

  // Parse the piece type parameter for this pattern:
  pieceT p = EMPTY;
  switch (tolower(colorPieceStr[1])) {
  case 'k':
    p = KING;
    break;
  case 'q':
    p = QUEEN;
    break;
  case 'r':
    p = ROOK;
    break;
  case 'b':
    p = BISHOP;
    break;
  case 'n':
    p = KNIGHT;
    break;
  case 'p':
    p = PAWN;
    break;
  default:
    return ERROR;
  }

  patt->pieceMatch = piece_Make(color, p);
  patt->flag = strGetBoolean(flagStr);

  // Parse the fyle parameter for this pattern:
  char ch = *fyleStr;
  if (ch == '?') {
    patt->fyleMatch = NO_FYLE;
  } else if (ch >= 'a' && ch <= 'h') {
    patt->fyleMatch = A_FYLE + (ch - 'a');
  } else {
    return ERROR;
  }

  // Parse the rank parameter for this pattern:
  ch = *rankStr;
  if (ch == '?') {
    patt->rankMatch = NO_RANK;
  } else if (ch >= '1' && ch <= '8') {
    patt->rankMatch = RANK_1 + (ch - '1');
  } else {
    return ERROR;
  }
  return OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_search_material:
//    Searches by material and/or pattern.
int sc_search_material(Tcl_Interp *ti, const scidBaseT *dbase, HFilter filter,
                       int argc, const char **argv) {
  if (!dbase->inUse) {
    return errorResult(ti, "Not an open database.");
  }
  // As in the CQL scan: the progress callback evaluates Tcl, and a script it
  // runs could close the base while this scan is still reading its index and
  // game file.
  BusyGuard busy(*dbase);

  uint minMoves = 0;
  uint minPly = 0;
  uint maxPly = 999;
  uint matchLength = 1;
  byte min[MAX_PIECE_TYPES] = {0};
  byte minFlipped[MAX_PIECE_TYPES] = {0};
  byte max[MAX_PIECE_TYPES] = {0};
  byte maxFlipped[MAX_PIECE_TYPES] = {0};
  max[WM] = max[BM] = 9;
  int matDiff[2];
  matDiff[0] = -40;
  matDiff[1] = 40;
  filterOpT filterOp = FILTEROP_RESET;
  bool flip = false;
  bool oppBishops = true;
  bool sameBishops = true;
  uint hpExcludeMask = HPSIG_Empty;
  uint hpExMaskFlip = HPSIG_Empty;
  std::vector<patternT> patt;
  std::vector<patternT> flippedPatt;
  patternT tempPatt;

  const char *options[] = {"wq",     "bq",      "wr",   "br",      "wb",
                           "bb",     "wn",      "bn",   "wp",      "bp",
                           "wm",     "bm",      "flip", "filter",  "range",
                           "length", "bishops", "diff", "pattern", nullptr};
  enum {
    OPT_WQ,
    OPT_BQ,
    OPT_WR,
    OPT_BR,
    OPT_WB,
    OPT_BB,
    OPT_WN,
    OPT_BN,
    OPT_WP,
    OPT_BP,
    OPT_WM,
    OPT_BM,
    OPT_FLIP,
    OPT_FILTER,
    OPT_RANGE,
    OPT_LENGTH,
    OPT_BISHOPS,
    OPT_DIFF,
    OPT_PATTERN
  };

  int arg = 2;
  while (arg + 1 < argc) {
    const char *option = argv[arg];
    const char *value = argv[arg + 1];
    arg += 2;
    int index = -1;
    if (option[0] == '-') {
      index = strUniqueMatch(&(option[1]), options);
    }
    uint counts[2] = {0, 0};
    if (index >= OPT_WQ && index <= OPT_BM) {
      strGetUnsigneds(value, counts, 2);
    }

    switch (index) {

    case OPT_WQ:
      min[WQ] = counts[0];
      max[WQ] = counts[1];
      break;
    case OPT_BQ:
      min[BQ] = counts[0];
      max[BQ] = counts[1];
      break;
    case OPT_WR:
      min[WR] = counts[0];
      max[WR] = counts[1];
      break;
    case OPT_BR:
      min[BR] = counts[0];
      max[BR] = counts[1];
      break;
    case OPT_WB:
      min[WB] = counts[0];
      max[WB] = counts[1];
      break;
    case OPT_BB:
      min[BB] = counts[0];
      max[BB] = counts[1];
      break;
    case OPT_WN:
      min[WN] = counts[0];
      max[WN] = counts[1];
      break;
    case OPT_BN:
      min[BN] = counts[0];
      max[BN] = counts[1];
      break;
    case OPT_WP:
      min[WP] = counts[0];
      max[WP] = counts[1];
      break;
    case OPT_BP:
      min[BP] = counts[0];
      max[BP] = counts[1];
      break;
    case OPT_WM:
      min[WM] = counts[0];
      max[WM] = counts[1];
      break;
    case OPT_BM:
      min[BM] = counts[0];
      max[BM] = counts[1];
      break;

    case OPT_FLIP:
      flip = strGetBoolean(value);
      break;

    case OPT_FILTER:
      filterOp = strGetFilterOp(value);
      break;

    case OPT_RANGE:
      strGetUnsigneds(value, counts, 2);
      minPly = counts[0];
      maxPly = counts[1];
      break;

    case OPT_LENGTH:
      matchLength = strGetUnsigned(value);
      if (matchLength < 1) {
        matchLength = 1;
      }
      break;

    case OPT_BISHOPS:
      switch (toupper(value[0])) {
      case 'S':
        oppBishops = false;
        sameBishops = true;
        break;
      case 'O':
        oppBishops = true;
        sameBishops = false;
        break;
      default:
        oppBishops = true;
        sameBishops = true;
        break;
      }
      break;

    case OPT_DIFF:
      strGetIntegers(value, matDiff, 2);
      break;

    case OPT_PATTERN:
      if (parsePattern(value, &tempPatt) != OK) {
        Tcl_AppendResult(ti, "Invalid pattern: ", value, nullptr);
        return TCL_ERROR;
      }
      // Only add to lists if a pattern was specified:
      if (tempPatt.pieceMatch == EMPTY) {
        break;
      }
      // Update home-pawn exclude masks if appropriate:
      if (!tempPatt.flag && piece_Type(tempPatt.pieceMatch) == PAWN &&
          tempPatt.rankMatch == NO_RANK && tempPatt.fyleMatch != NO_FYLE) {
        colorT color = piece_Color(tempPatt.pieceMatch);
        colorT flipColor = (color == WHITE ? BLACK : WHITE);
        fyleT fyle = tempPatt.fyleMatch;
        hpExcludeMask = hpSig_AddPawn(hpExcludeMask, color, fyle);
        hpExMaskFlip = hpSig_AddPawn(hpExMaskFlip, flipColor, fyle);
      }
      // Add the pattern and its flipped equivalent:
      // TODO: why not push_back() ?
      patt.insert(patt.begin(), tempPatt);
      flipPattern(&tempPatt);
      flippedPatt.insert(flippedPatt.begin(), tempPatt);
      break;

    default:
      return InvalidCommand(ti, "sc_search material", options);
    }
  }
  if (arg != argc) {
    return errorResult(ti, "Odd number of parameters.");
  }

  // Sanity check of values:
  if (max[WQ] < min[WQ]) {
    max[WQ] = min[WQ];
  }
  if (max[BQ] < min[BQ]) {
    max[BQ] = min[BQ];
  }
  if (max[WR] < min[WR]) {
    max[WR] = min[WR];
  }
  if (max[BR] < min[BR]) {
    max[BR] = min[BR];
  }
  if (max[WB] < min[WB]) {
    max[WB] = min[WB];
  }
  if (max[BB] < min[BB]) {
    max[BB] = min[BB];
  }
  if (max[WN] < min[WN]) {
    max[WN] = min[WN];
  }
  if (max[BN] < min[BN]) {
    max[BN] = min[BN];
  }
  if (max[WP] < min[WP]) {
    max[WP] = min[WP];
  }
  if (max[BP] < min[BP]) {
    max[BP] = min[BP];
  }
  // Minor piece range should be at least the sum of the Bishop
  // and Knight minimums, and at most the sum of the maximums:
  if (min[WM] < min[WB] + min[WN]) {
    min[WM] = min[WB] + min[WN];
  }
  if (min[BM] < max[BB] + min[BN]) {
    min[BM] = min[BB] + min[BN];
  }
  if (max[WM] > max[WB] + max[WN]) {
    max[WM] = max[WB] + max[WN];
  }
  if (max[BM] > max[BB] + max[BN]) {
    max[BM] = max[BB] + max[BN];
  }

  // Swap material difference range values if necessary:
  if (matDiff[0] > matDiff[1]) {
    int temp = matDiff[0];
    matDiff[0] = matDiff[1];
    matDiff[1] = temp;
  }

  // Set up flipped piece counts if necessary:
  if (flip) {
    minFlipped[WQ] = min[BQ];
    maxFlipped[WQ] = max[BQ];
    minFlipped[WR] = min[BR];
    maxFlipped[WR] = max[BR];
    minFlipped[WB] = min[BB];
    maxFlipped[WB] = max[BB];
    minFlipped[WN] = min[BN];
    maxFlipped[WN] = max[BN];
    minFlipped[WP] = min[BP];
    maxFlipped[WP] = max[BP];
    minFlipped[WM] = min[BM];
    maxFlipped[WM] = max[BM];
    minFlipped[BQ] = min[WQ];
    maxFlipped[BQ] = max[WQ];
    minFlipped[BR] = min[WR];
    maxFlipped[BR] = max[WR];
    minFlipped[BB] = min[WB];
    maxFlipped[BB] = max[WB];
    minFlipped[BN] = min[WN];
    maxFlipped[BN] = max[WN];
    minFlipped[BP] = min[WP];
    maxFlipped[BP] = max[WP];
    minFlipped[BM] = min[WM];
    maxFlipped[BM] = max[WM];
  }

  // Convert move numbers to halfmoves (ply counts):
  minMoves = minPly;
  minPly = minPly * 2 - 1;
  maxPly = maxPly * 2;

  // Set up the material Sig: it is the signature of the MAXIMUMs.
  matSigT msig, msigFlipped;
  int checkMsig = 1;
  if (max[WQ] > 3 || max[BQ] > 3 || max[WR] > 3 || max[BR] > 3 || max[WB] > 3 ||
      max[BB] > 3 || max[WN] > 3 || max[BN] > 3) {
    // It is an unusual search, we cannot use material sig!
    checkMsig = 0;
  }
  msig = matsig_Make(max);
  msigFlipped = MATSIG_FlipColor(msig);

  Progress progress = UI_CreateProgress(ti);
  // Creating the progress bar evaluates "::progressCallBack init" and leaves
  // the error in the interpreter result when there is no such Tcl command (a
  // headless run, the test harnesses), so the result is cleared before this
  // command appends its own statistics to it.
  Tcl_ResetResult(ti);
  Timer timer; // Start timing this search.

  char temp[250];
  Game *g = scratchGame;

  // If filter operation is to reset the filter, reset it:
  if (filterOp == FILTEROP_RESET) {
    filter->includeAll();
    filterOp = FILTEROP_AND;
  }
  size_t startFilterCount = filter->size();

  // Here is the loop that searches on each game:
  gamenumT gameNum = 0, n = dbase->numGames();
  for (; gameNum < n; gameNum++) {
    if ((gameNum % 1000) == 0) { // Update the percentage done bar:
      if (!progress.report(gameNum, n))
        break;
    }
    // First, apply the filter operation:
    if (filterOp == FILTEROP_AND) { // Skip any games not in the filter:
      if (filter.get(gameNum) == 0) {
        continue;
      }
    } else /* filterOp == FILTEROP_OR*/ { // Skip any games in the filter:
      if (filter.get(gameNum) != 0) {
        continue;
      }
      // OK, this game is NOT in the filter.
      // Add it so filterCounts are kept up to date:
      filter.set(gameNum, 1);
    }

    const IndexEntry *ie = dbase->getIndexEntry(gameNum);
    if (ie->GetLength() == 0) { // Skip games with no gamefile record
      filter.set(gameNum, 0);
      continue;
    }

    if (ie->GetNumHalfMoves() < minMoves && !ie->GetStartFlag()) {
      // Skip games without enough moves to match, if they
      // have the standard starting position:
      filter.set(gameNum, 0);
      continue;
    }

    bool possibleMatch = true;
    bool possibleFlippedMatch = flip;

    // First, eliminate games that cannot match from their final
    // material signature:
    if (checkMsig &&
        !matsig_isReachable(msig, ie->GetFinalMatSig(), ie->GetPromotionsFlag(),
                            ie->GetUnderPromoFlag())) {
      possibleMatch = false;
    }
    if (flip && checkMsig &&
        !matsig_isReachable(msigFlipped, ie->GetFinalMatSig(),
                            ie->GetPromotionsFlag(), ie->GetUnderPromoFlag())) {
      possibleFlippedMatch = false;
    }

    // If the game has a final home pawn that cannot appear in the
    // patterns, exclude it. For example, a White IQP search has no
    // white c or e pawns, so any game that ends with a c2 or e2 pawn
    // at home need not be loaded:

    if (possibleMatch && hpExcludeMask != HPSIG_Empty) {
      uint gameFinalHP = hpSig_Final(ie->GetHomePawnData());
      // If any bit is set in both, this game cannot match:
      if ((gameFinalHP & hpExcludeMask) != 0) {
        possibleMatch = false;
      }
    }
    if (possibleFlippedMatch && hpExMaskFlip != HPSIG_Empty) {
      uint gameFinalHP = hpSig_Final(ie->GetHomePawnData());
      // If any bit is set in both, this game cannot match:
      if ((gameFinalHP & hpExMaskFlip) != 0) {
        possibleFlippedMatch = false;
      }
    }

    if (!possibleMatch && !possibleFlippedMatch) {
      filter.set(gameNum, 0);
      continue;
    }

    // Now, the game must be loaded and searched:
    auto bbuf = dbase->getGame(*ie);
    if (!bbuf) {
      continue;
    }

    bool result = false;
    if (possibleMatch) {
      auto bbuf_clone = bbuf;
      bool hasPromo = ie->GetPromotionsFlag() || ie->GetUnderPromoFlag();
      result = g->MaterialMatch(
          hasPromo, bbuf_clone, min, max, patt.data(), patt.size(), minPly,
          maxPly, matchLength, oppBishops, sameBishops, matDiff[0], matDiff[1]);
    }
    if (result == 0 && possibleFlippedMatch) {
      bool hasPromo = ie->GetPromotionsFlag() || ie->GetUnderPromoFlag();
      result = g->MaterialMatch(hasPromo, bbuf, minFlipped, maxFlipped,
                                flippedPatt.data(), flippedPatt.size(), minPly,
                                maxPly, matchLength, oppBishops, sameBishops,
                                matDiff[0], matDiff[1]);
    }

    if (result) {
      // update the filter value to the current ply:
      uint plyOfMatch = g->GetCurrentPly() + 1 - matchLength;
      byte b = (byte)(plyOfMatch + 1);
      if (b == 0) {
        b = 1;
      }
      filter.set(gameNum, b);
    } else {
      // This game did NOT match:
      filter.set(gameNum, 0);
    }
  }

  progress.report(1, 1);

  int centisecs = timer.CentiSecs();

  if (gameNum != n) {
    Tcl_AppendResult(ti, errMsgSearchInterrupted(ti), "  ", nullptr);
  }
  sprintf(temp, "%lu / %lu  (%d%c%02d s)",
          static_cast<unsigned long>(filter->size()),
          static_cast<unsigned long>(startFilterCount), centisecs / 100,
          decimalPointChar, centisecs % 100);
  Tcl_AppendResult(ti, temp, nullptr);
  return TCL_OK;
}

const uint NUM_TITLES = 8;
enum {
  TITLE_GM,
  TITLE_IM,
  TITLE_FM,
  TITLE_WGM,
  TITLE_WIM,
  TITLE_WFM,
  TITLE_W,
  TITLE_NONE
};
const char *titleStr[NUM_TITLES] = {"gm",  "im",  "fm", "wgm",
                                    "wim", "wfm", "w",  "none"};

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// parseTitles:
//    Called from sc_search_header to parse a list
//    of player titles to be searched for. The provided
//    string should have some subset of the elements
//    gm, im, fm, wgm, wim, w and none, each separated
//    by whitespace. Example: "gm wgm" would indicate
//    to only search for games by a GM or WIM.
bool *parseTitles(const char *str) {
  bool *titles = new bool[NUM_TITLES];

  for (uint t = 0; t < NUM_TITLES; t++) {
    titles[t] = false;
  }

  str = strFirstWord(str);
  while (*str != 0) {
    for (uint i = 0; i < NUM_TITLES; i++) {
      if (strIsCasePrefix(titleStr[i], str)) {
        titles[i] = true;
        break;
      }
    }
    str = strNextWord(str);
  }
  return titles;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_search_header:
//    Searches by header information.
int sc_search_header(ClientData, Tcl_Interp *ti, scidBaseT *base,
                     HFilter &filter, int argc, const char **argv) {
  ASSERT(argc >= 2);
  Progress progress = UI_CreateProgress(ti);
  errorT res = search_index(base, filter, argc - 2, argv + 2, progress);
  if (res != OK)
    return UI_Result(ti, res);

  // TODO: the old options that follows do not work with FILTEROP_OR
  //       at the moment there is no tcl code that use them with FILTEROP_OR

  bool *wTitles = nullptr;
  bool *bTitles = nullptr;

  bool wToMove = true;
  bool bToMove = true;

  Tcl_Size pgnTextCount = 0;
  const char **sPgnText = nullptr;

  const char *options[] = {"wtitles", "btitles", "toMove", "pgn", nullptr};
  enum { OPT_WTITLES, OPT_BTITLES, OPT_TOMOVE, OPT_PGN };

  int arg = 2;
  while (arg + 1 < argc) {
    const char *option = argv[arg];
    const char *value = argv[arg + 1];
    arg += 2;
    int index = -1;
    if (option[0] == '-') {
      index = strUniqueMatch(&(option[1]), options);
    }

    switch (index) {
    case OPT_WTITLES:
      delete[] wTitles;
      wTitles = parseTitles(value);
      break;

    case OPT_BTITLES:
      delete[] bTitles;
      bTitles = parseTitles(value);
      break;

    case OPT_TOMOVE:
      wToMove = false;
      if (strFirstChar(value, 'w') || strFirstChar(value, 'W')) {
        wToMove = true;
      }
      bToMove = false;
      if (strFirstChar(value, 'b') || strFirstChar(value, 'B')) {
        bToMove = true;
      }
      break;

    case OPT_PGN:
      if (Tcl_SplitList(ti, (char *)value, &pgnTextCount, &sPgnText) !=
          TCL_OK) {
        delete[] wTitles;
        delete[] bTitles;
        return TCL_ERROR;
      }
      break;
    }
  }

  // Set up White name matches array:
  std::vector<bool> mWhite;
  checkSpellChkReady(false);
  if (wTitles != nullptr && spellChk != nullptr) {
    bool allTitlesOn = true;
    for (uint t = 0; t < NUM_TITLES; t++) {
      if (!wTitles[t]) {
        allTitlesOn = false;
        break;
      }
    }
    if (!allTitlesOn) {
      idNumberT i;
      idNumberT numNames = base->getNameBase()->GetNumNames(NAME_PLAYER);
      mWhite.resize(numNames, true);
      for (i = 0; i < numNames; i++) {
        const char *name = base->getNameBase()->GetName(NAME_PLAYER, i);
        const PlayerInfo *pInfo = spellChk->getPlayerInfo(name);
        const char *title = (pInfo) ? pInfo->getTitle() : "";
        if ((!wTitles[TITLE_GM] && strEqual(title, "gm")) ||
            (!wTitles[TITLE_GM] && strEqual(title, "hgm")) ||
            (!wTitles[TITLE_IM] && strEqual(title, "im")) ||
            (!wTitles[TITLE_FM] && strEqual(title, "fm")) ||
            (!wTitles[TITLE_WGM] && strEqual(title, "wgm")) ||
            (!wTitles[TITLE_WIM] && strEqual(title, "wim")) ||
            (!wTitles[TITLE_WFM] && strEqual(title, "wfm")) ||
            (!wTitles[TITLE_W] && strEqual(title, "w")) ||
            (!wTitles[TITLE_NONE] && strEqual(title, "")) ||
            (!wTitles[TITLE_NONE] && strEqual(title, "cgm")) ||
            (!wTitles[TITLE_NONE] && strEqual(title, "cim"))) {
          mWhite[i] = false;
        }
      }
    }
  }

  // Set up Black name matches array:
  std::vector<bool> mBlack;
  if (bTitles != nullptr && spellChk != nullptr) {
    bool allTitlesOn = true;
    for (uint t = 0; t < NUM_TITLES; t++) {
      if (!bTitles[t]) {
        allTitlesOn = false;
        break;
      }
    }
    if (!allTitlesOn) {
      idNumberT i;
      idNumberT numNames = base->getNameBase()->GetNumNames(NAME_PLAYER);
      mBlack.resize(numNames, true);
      for (i = 0; i < numNames; i++) {
        const char *name = base->getNameBase()->GetName(NAME_PLAYER, i);
        const PlayerInfo *pInfo = spellChk->getPlayerInfo(name);
        const char *title = (pInfo) ? pInfo->getTitle() : "";
        if ((!bTitles[TITLE_GM] && strEqual(title, "gm")) ||
            (!bTitles[TITLE_GM] && strEqual(title, "hgm")) ||
            (!bTitles[TITLE_IM] && strEqual(title, "im")) ||
            (!bTitles[TITLE_FM] && strEqual(title, "fm")) ||
            (!bTitles[TITLE_WGM] && strEqual(title, "wgm")) ||
            (!bTitles[TITLE_WIM] && strEqual(title, "wim")) ||
            (!bTitles[TITLE_WFM] && strEqual(title, "wfm")) ||
            (!bTitles[TITLE_W] && strEqual(title, "w")) ||
            (!bTitles[TITLE_NONE] && strEqual(title, "")) ||
            (!bTitles[TITLE_NONE] && strEqual(title, "cgm")) ||
            (!bTitles[TITLE_NONE] && strEqual(title, "cim"))) {
          mBlack[i] = false;
        }
      }
    }
  }

  bool skipSearch = false;
  if (mWhite.empty() && mBlack.empty() && wToMove == true && bToMove == true &&
      pgnTextCount == 0) {
    skipSearch = true;
  }

  // Here is the loop that searches on each game:
  errorT result = OK;
  if (!skipSearch)
    for (uint i = 0, n = base->numGames(); i < n; i++) {
      if ((i % 5000) == 0) { // Update the percentage done bar:
        if (!progress.report(i, n)) {
          result = ERROR_UserCancel;
          break;
        }
      }
      // Skip any games not in the filter:
      if (filter.get(i) == 0)
        continue;

      const IndexEntry *ie = base->getIndexEntry(i);

      auto matchGameHeader = [&]() {
        // TODO: this trick does not work if there is a custom start position
        uint halfmoves = ie->GetNumHalfMoves();
        if ((halfmoves % 2) == 0) { // This game ends with White to move
          if (!wToMove) {
            return false;
          }
        } else { // This game ends with Black to move
          if (!bToMove) {
            return false;
          }
        }

        // Last, we check the players
        if (!mWhite.empty() && !mWhite[ie->GetWhite()]) {
          return false;
        }
        if (!mBlack.empty() && !mBlack[ie->GetBlack()]) {
          return false;
        }

        // If we reach here, this game matches all criteria.
        return true;
      };
      bool match = matchGameHeader();

      // Now try to match the comment text if applicable:
      // Note that it is not worth using a faster staring search
      // algorithm like Boyer-Moore or Knuth-Morris-Pratt since
      // profiling showed most that most of the time is spent
      // generating the PGN representation of each game.

      if (match && pgnTextCount > 0) {
        if (base->getGame(*ie, *scratchGame) != OK) {
          match = false;
        } else {
          scratchGame->ResetPgnStyle();
          scratchGame->AddPgnStyle(PGN_STYLE_TAGS);
          scratchGame->AddPgnStyle(PGN_STYLE_COMMENTS);
          scratchGame->AddPgnStyle(PGN_STYLE_VARS);
          scratchGame->AddPgnStyle(PGN_STYLE_SYMBOLS);
          scratchGame->SetPgnFormat(PGN_FORMAT_Plain);
          const char *buf = scratchGame->WriteToPGN().first;
          for (int m = 0; m < pgnTextCount; m++) {
            if (match) {
              match = strContains(buf, sPgnText[m]);
            }
          }
        }
      }

      if (match) {
        filter.set(i, 1);
      } else {
        // This game did NOT match:
        filter.set(i, 0);
      }
    }
  if (wTitles != nullptr) {
    delete[] wTitles;
  }
  if (bTitles != nullptr) {
    delete[] bTitles;
  }
  Tcl_Free((char *)sPgnText);

  progress.report(1, 1);

  return UI_Result(ti, result);
  ;
}

//////////////////////////////////////////////////////////////////////
//  VARIATION creation/deletion/navigation functions.

int sc_var(ClientData cd, Tcl_Interp *ti, int argc, const char **argv) {
  static const char *options[] = {
      "copy",  "count", "number", "create",   "delete", "enter",   "exit",
      "first", "level", "list",   "moveInto", "paste",  "promote", nullptr};
  enum {
    VAR_COPY,
    VAR_COUNT,
    VAR_NUMBER,
    VAR_CREATE,
    VAR_DELETE,
    VAR_ENTER,
    VAR_EXIT,
    VAR_FIRST,
    VAR_LEVEL,
    VAR_LIST,
    VAR_MOVEINTO,
    VAR_PASTE,
    VAR_PROMOTE
  };
  int index = -1;

  if (argc > 1) {
    index = strUniqueMatch(argv[1], options);
  }

  switch (index) {
  case VAR_COPY:
    return sc_var_copy(cd, ti, argc, argv);

  case VAR_COUNT:
    return setUintResult(ti, db->game->GetNumVariations());

  case VAR_NUMBER:
    return setUintResult(ti, db->game->GetVarNumber());

  case VAR_CREATE:
    if (!(db->game->AtVarStart() && db->game->AtVarEnd())) {
      db->game->MoveForward();
      db->game->AddVariation();
      db->gameAltered = true;
    }
    break;

  case VAR_DELETE:
    return sc_var_delete(cd, ti, argc, argv);

  case VAR_ENTER:
    return sc_var_enter(cd, ti, argc, argv);

  case VAR_EXIT:
    db->game->MoveExitVariation();
    break;

  case VAR_FIRST:
    return sc_var_first(cd, ti, argc, argv);

  case VAR_LEVEL:
    return setUintResult(ti, db->game->GetVarLevel());

  case VAR_LIST:
    return sc_var_list(cd, ti, argc, argv);

  case VAR_MOVEINTO:
    return sc_var_enter(cd, ti, argc, argv);

  case VAR_PASTE:
    return sc_var_paste(cd, ti, argc, argv);

  case VAR_PROMOTE:
    db->gameAltered = true;
    return UI_Result(ti, db->game->MainVariation());

  default:
    return InvalidCommand(ti, "sc_var", options);
  }

  return TCL_OK;
}

/// The variation that sc_var copy keeps for sc_var paste.
static std::unique_ptr<Game> copiedVariation;

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_var_copy:
//    Keeps a copy of the variation that contains the current move, whole and
//    annotated, until another one is copied. The current game does not change.
int sc_var_copy(ClientData, Tcl_Interp *ti, int, const char **) {
  if (db->game->GetVarLevel() == 0) {
    return errorResult(ti, "The current move is not in a variation.");
  }
  if (db->game->AtEmptyVar()) {
    return errorResult(ti, "The variation has no moves.");
  }
  if (auto refusal = mergeRefusal(*db->game)) {
    return errorResult(ti, refusal);
  }
  copiedVariation = copyVariation(*db->game);
  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_var_paste:
//    Merges the copied variation into the current game, adding only what it
//    does not have. If <includeVars> is false only the moves of the variation
//    are added, without its sub-variations, comments and NAGs.
//    For <commentFilter> see sc_game_merge.
int sc_var_paste(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  if (argc > 4) {
    return errorResult(ti,
                       "Usage: sc_var paste [<includeVars> [<commentFilter>]]");
  }
  if (!copiedVariation) {
    return errorResult(ti, "No variation has been copied.");
  }
  if (auto refusal = mergeRefusal(*db->game)) {
    return errorResult(ti, refusal);
  }
  std::unique_ptr<Game> variation(copiedVariation->clone());
  if (argc >= 3 && !strGetBoolean(argv[2]))
    variation->strip(true, true, true);

  if (mergeGame(*variation, *db->game, std::numeric_limits<uint>::max(), "",
                false, tclCommentFilter(ti, argc == 4 ? argv[3] : "")))
    db->gameAltered = true;
  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_var_delete:
//    Deletes a specified variation.
int sc_var_delete(ClientData, Tcl_Interp *ti, int, const char **) {
  auto err = db->game->DeleteVariation();
  if (err != ERROR_NoVariation)
    db->gameAltered = true;
  return UI_Result(ti, err);
}
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_var_first:
//    Promotes the specified variation of the current to be the
//    first in the list.
int sc_var_first(ClientData, Tcl_Interp *ti, int, const char **) {
  auto err = db->game->FirstVariation();
  if (err != ERROR_NoVariation)
    db->gameAltered = true;
  return UI_Result(ti, err);
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_var_list:
//    Returns a Tcl list of the variations for the current move.
int sc_var_list(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  bool uci = (argc > 2) && !strCompare("UCI", argv[2]);
  uint varCount = db->game->GetNumVariations();
  char s[100];
  for (uint varNumber = 0; varNumber < varCount; varNumber++) {
    db->game->MoveIntoVariation(varNumber);
    if (uci)
      db->game->GetNextMoveUCI(s);
    else
      db->game->GetSAN(s);
    // if (s[0] == 0) { strCopy (s, "(empty)"); }
    Tcl_AppendElement(ti, s);
    db->game->MoveExitVariation();
  }
  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_var_enter:
//    Moves into a specified variation.
int sc_var_enter(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  if (argc != 3) {
    return errorResult(ti, "Usage: sc_var enter <number>");
  }

  uint varNumber = strGetUnsigned(argv[2]);
  if (varNumber >= db->game->GetNumVariations()) {
    return errorResult(ti, "No such variation!");
  }

  db->game->MoveIntoVariation(varNumber);
  // Should moving into a variation also automatically play
  // the first variation move? Maybe it should depend on
  // whether there is a comment before the first move.
  // Uncomment the following line to auto-play the first move:
  db->game->MoveForward();

  return TCL_OK;
}

//////////////////////////////////////////////////////////////////////
///  BOOK functions

int sc_book(ClientData cd, Tcl_Interp *ti, int argc, const char **argv) {
  static const char *options[] = {"load",        "close",  "moves",    "positions",
                                  "movesupdate", "update", "obrmoves", "ctg2obr",
                                  nullptr};
  enum {
    BOOK_LOAD,
    BOOK_CLOSE,
    BOOK_MOVE,
    BOOK_POSITIONS,
    BOOK_MOVES_UPDATE,
    BOOK_UPDATE,
    BOOK_OBRMOVES,
    BOOK_CTG2OBR,
  };
  int index = -1;

  if (argc > 1) {
    index = strUniqueMatch(argv[1], options);
  }

  switch (index) {
  case BOOK_LOAD:
    return sc_book_load(cd, ti, argc, argv);

  case BOOK_CLOSE:
    return sc_book_close(cd, ti, argc, argv);

  case BOOK_MOVE:
    return sc_book_moves(cd, ti, argc, argv);

  case BOOK_POSITIONS:
    return sc_book_positions(cd, ti, argc, argv);

  case BOOK_UPDATE:
    return sc_book_update(cd, ti, argc, argv);

  case BOOK_MOVES_UPDATE:
    return sc_book_movesupdate(cd, ti, argc, argv);

  case BOOK_OBRMOVES:
    return sc_book_obrmoves(cd, ti, argc, argv);

  case BOOK_CTG2OBR:
    return sc_book_ctg2obr(cd, ti, argc, argv);

  default:
    return InvalidCommand(ti, "sc_book", options);
  }

  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_book_load:
//    Opens and loads a .bin book (fruit format)
int sc_book_load(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  if (argc != 4) {
    return errorResult(ti, "Usage: sc_book load bookfile slot");
  }

  uint slot = strGetUnsigned(argv[3]);

  int bookstate = polyglot_open(argv[2], slot);

  if (bookstate == -1) {
    return errorResult(ti, "Unable to load book");
  }
  if (bookstate > 0) {
    // state == 1: book is read only
    return setIntResult(ti, bookstate);
  }
  return TCL_OK;

  //--//    if (polyglot_open(argv[2], slot) == -1 ) {
  //--//			return errorResult (ti, "Unable to load book");
  //--//		}
  //--//    return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_book_close:
//    Closes the previously loaded book
int sc_book_close(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  if (argc != 3) {
    return errorResult(ti, "Usage: sc_book close slot");
  }
  uint slot = strGetUnsigned(argv[2]);
  if (polyglot_close(slot) == -1) {
    return errorResult(ti, "Error closing book");
  }
  return TCL_OK;
}
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_book_moves:
//    returns a list of all moves contained in opened book and their probability
//    in a TCL list
int sc_book_moves(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  if (argc != 3) {
    return errorResult(ti, "Usage: sc_book moves slot");
  }
  uint slot = strGetUnsigned(argv[2]);
  char boardStr[100];
  db->game->GetCurrentPos()->PrintFEN(boardStr);

  char moves[POLYGLOT_MOVES_BUFSIZE] = {};
  auto extra_info = polyglot_moves(moves, boardStr, slot);
  UI_List extra_list(extra_info.size());
  for (auto [score, depth, engine_name_idx] : extra_info) {
    UI_List entry(3);
    entry.push_back(score);
    entry.push_back(depth);
    entry.push_back(engine_name_idx);
    extra_list.push_back(entry);
  }
  UI_List res(2);
  res.push_back(moves);
  res.push_back(extra_list);
  return UI_Result(ti, OK, res);
}
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_positions:
//    returns a TCL list of moves to a position in the book
int sc_book_positions(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  char moves[200] = "";
  char boardStr[100];
  if (argc != 3) {
    return errorResult(ti, "Usage: sc_book positions slot");
  }
  uint slot = strGetUnsigned(argv[2]);
  db->game->GetCurrentPos()->PrintFEN(boardStr);
  polyglot_positions(moves, (const char *)boardStr, slot);
  Tcl_AppendResult(ti, moves, nullptr);
  return TCL_OK;
}
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_book_update:
//    updates the opened book with probability values
int sc_book_update(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  if (argc != 4) {
    return errorResult(ti, "Usage: sc_book update <probs> slot");
  }
  uint slot = strGetUnsigned(argv[3]);
  if (polyglot_is_obr(slot)) {
    return errorResult(ti, "OpenBook Rich books are read-only");
  }
  scid_book_update((char *)argv[2], slot);
  return TCL_OK;
}
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_book_movesupdate:
//    updates the opened book with moves and probability values
int sc_book_movesupdate(ClientData, Tcl_Interp *ti, int argc,
                        const char **argv) {
  if (argc != 6) {
    return errorResult(
        ti, "Usage: sc_book movesupdate <moves> <probs> slot tempfile");
  }
  uint slot = strGetUnsigned(argv[4]);
  if (polyglot_is_obr(slot)) {
    return errorResult(ti, "OpenBook Rich books are read-only");
  }
  if (scid_book_movesupdate((char *)argv[2], (char *)argv[3], slot,
                            (char *)argv[5]) != 0) {
    // A failed rewrite used to report success: ::book::save then deleted the
    // tempfile and refreshed the window as if the book had been written.
    return errorResult(ti,
                       "The book was not saved: the write failed (a book must "
                       "keep at least one entry)");
  }
  return TCL_OK;
}
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_book_ctg2obr:
//    Converts a ChessBase CTG book (.ctg with its .cto and .ctb) to an
//    OpenBook Rich (.obr) book, reporting progress to the UI.
//    Returns a summary of the conversion; raises an error if it fails.
//    Returns {} if the user cancelled it.
int sc_book_ctg2obr(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  if (argc != 4) {
    return errorResult(ti, "Usage: sc_book ctg2obr ctgfile obrfile");
  }
  Progress progress = UI_CreateProgress(ti);
  std::string result;
  if (ctg2obr(argv[2], argv[3],
              [&](size_t done, size_t total) { return progress.report(done, total); },
              result)) {
    return UI_Result(ti, OK, result.c_str());
  }
  if (result.empty()) {
    return TCL_OK;
  }
  return UI_Result(ti, ERROR_BadArg, result);
}

// sc_book_obrmoves:
//    Statistics of the current position in an OpenBook Rich (.obr) book.
//    Returns {} if the slot is not an .obr book or the position is not in it,
//    otherwise {transform posStats moves} where
//      posStats = {games whiteWins draws blackWins avgElo perf recommendation}
//      moves    = list of {san nag flags hasStats score games whiteWins draws
//                          blackWins avgElo perf recommendation}
//    score is the percentage scored by the side that plays the move.
int sc_book_obrmoves(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  if (argc != 3) {
    return errorResult(ti, "Usage: sc_book obrmoves slot");
  }
  uint slot = strGetUnsigned(argv[2]);
  char boardStr[100];
  db->game->GetCurrentPos()->PrintFEN(boardStr);
  PolyglotObrPos pos;
  std::vector<PolyglotObrMove> moves;
  if (!polyglot_obr_moves(boardStr, slot, pos, moves)) {
    return TCL_OK;
  }
  UI_List pstats(7);
  pstats.push_back(static_cast<int>(pos.stats.games));
  pstats.push_back(static_cast<int>(pos.stats.white_wins));
  pstats.push_back(static_cast<int>(pos.stats.draws));
  pstats.push_back(static_cast<int>(pos.stats.black_wins));
  pstats.push_back(pos.stats.avg_rating);
  pstats.push_back(pos.stats.performance);
  pstats.push_back(pos.stats.recommendation);
  UI_List mlist(moves.size());
  for (const auto &m : moves) {
    UI_List e(13);
    e.push_back(m.san.c_str());
    e.push_back(m.nag);
    e.push_back(m.flags);
    e.push_back(m.has_stats ? 1 : 0);
    char sc[32];
    std::snprintf(sc, sizeof sc, "%.1f", m.score);
    e.push_back(static_cast<const char *>(sc));
    e.push_back(static_cast<int>(m.stats.games));
    e.push_back(static_cast<int>(m.stats.white_wins));
    e.push_back(static_cast<int>(m.stats.draws));
    e.push_back(static_cast<int>(m.stats.black_wins));
    e.push_back(m.stats.avg_rating);
    e.push_back(m.stats.performance);
    e.push_back(m.stats.recommendation);
    mlist.push_back(e);
  }
  UI_List res(3);
  res.push_back(pos.transform);
  res.push_back(pstats);
  res.push_back(mlist);
  return UI_Result(ti, OK, res);
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_cloudEval:
//    Fetches a URL away from the Tcl thread.
//
//      sc_cloudEval <url> <callback> ?<group>?
//
//    <group> names a stream of requests whose answers may replace one another:
//    the worker keeps one pending request per group, and a newer request in the
//    same group drops the older one still queued; one already being fetched
//    still answers. That is how the eval pane follows the board without
//    queueing every position it passed through. A
//    caller that must not be dropped by another surface's request passes a group
//    of its own - the review's pre-pass uses "review". With no group, every
//    request shares the default one.
//
//    Returns at once. One worker thread runs curl and queues a Tcl event; on
//    the Tcl thread that event evaluates <callback> with the response body
//    appended as its last word (empty when the request produced nothing).
//    <callback> is a proper Tcl list.
//
//    Why a thread and not Tcl's http package: the shipped Tcl has no TLS
//    module, so an https request has to go through curl, and starting curl is a
//    process spawn. Paying that on the UI thread once per position made the
//    board animation stutter while a reader stepped through a game.
//
//    The worker is created with Tcl_CreateThread, not std::thread: Tcl APIs may
//    only be called from a thread Tcl knows about, and a std::thread calling
//    Tcl_ThreadQueueEvent corrupts the allocator.
namespace {

struct CloudEvalJob {
  std::string url;
  std::string callback;
  // Who asked. One pending request per group: the eval window wants only the
  // newest position, while a review pre-pass and the eval pane are separate
  // consumers and must not cancel each other's request.
  std::string group;
};

// Tcl frees the event itself when its proc returns 1, so the struct is plain
// old data: std::string members would never see their destructors and the
// double free corrupted the Tcl allocator.
struct CloudEvalEvent {
  Tcl_Event ev;  // must stay first: Tcl casts the pointer back to Tcl_Event
  char *body;
  char *callback;
};

std::mutex cloudEvalMutex;
std::condition_variable cloudEvalWake;
std::deque<CloudEvalJob> cloudEvalQueue;
bool cloudEvalStop = false;
bool cloudEvalStarted = false;
Tcl_ThreadId cloudEvalThread = nullptr;
Tcl_Interp *cloudEvalInterp = nullptr;
std::atomic<bool> cloudEvalStopping{false};

void cloudEvalExit(void *) {
  {
    // Under the mutex so the worker's stop check and its Tcl post (below)
    // cannot straddle the start of shutdown.
    std::lock_guard<std::mutex> lock(cloudEvalMutex);
    cloudEvalStopping = true;
    cloudEvalStop = true;
  }
  cloudEvalWake.notify_all();
}

int cloudEvalEventProc(Tcl_Event *evPtr, int) {
  CloudEvalEvent *ev = reinterpret_cast<CloudEvalEvent *>(evPtr);
  if (!cloudEvalStopping && cloudEvalInterp != nullptr) {
    Tcl_Obj *cmd = Tcl_NewStringObj(ev->callback, -1);
    Tcl_IncrRefCount(cmd);
    // Tcl_ListObjAppendElement takes its own reference on the element.
    Tcl_ListObjAppendElement(nullptr, cmd,
                             Tcl_NewStringObj(ev->body, -1));
    Tcl_EvalObjEx(cloudEvalInterp, cmd, TCL_EVAL_GLOBAL);
    Tcl_DecrRefCount(cmd);
    // The callback reports its own errors; do not leave one in the result.
    Tcl_ResetResult(cloudEvalInterp);
  }
  Tcl_Free(ev->body);
  Tcl_Free(ev->callback);
  return 1;  // Tcl frees the event struct
}

#if defined(SCID_HAVE_CURL)
namespace {
size_t cloudEvalWrite(char *data, size_t size, size_t count, void *userdata) {
  static_cast<std::string *>(userdata)->append(data, size * count);
  return size * count;
}
}  // namespace

// libcurl is the one implementation that behaves the same on every platform the
// app is built for, and it is the fastest of the options: one library call, no
// process, connection setup in C, and the TLS backend is the platform's own
// (schannel / OpenSSL / Secure Transport) by virtue of how libcurl was built.
std::string cloudEvalFetch(const std::string &url) {
  std::string body;
  CURL *handle = curl_easy_init();
  if (handle == nullptr) {
    return body;
  }
  curl_easy_setopt(handle, CURLOPT_URL, url.c_str());
  curl_easy_setopt(handle, CURLOPT_WRITEFUNCTION, cloudEvalWrite);
  curl_easy_setopt(handle, CURLOPT_WRITEDATA, &body);
  curl_easy_setopt(handle, CURLOPT_TIMEOUT, 10L);
  curl_easy_setopt(handle, CURLOPT_CONNECTTIMEOUT, 5L);
  curl_easy_setopt(handle, CURLOPT_FOLLOWLOCATION, 1L);
  curl_easy_setopt(handle, CURLOPT_ACCEPT_ENCODING, "");  // ask for gzip
  curl_easy_setopt(handle, CURLOPT_USERAGENT, "scidCommunity");
  const CURLcode result = curl_easy_perform(handle);
  curl_easy_cleanup(handle);
  if (result != CURLE_OK) {
    body.clear();
  }
  return body;
}
#else
// No libcurl in this build: the platform's own client, in cloudfetch_*.cpp.
std::string cloudEvalFetch(const std::string &url) {
  return cloudEvalFetchPlatform(url);
}
#endif

Tcl_ThreadCreateType cloudEvalLoop(ClientData) {
  for (;;) {
    CloudEvalJob job;
    {
      std::unique_lock<std::mutex> lock(cloudEvalMutex);
      cloudEvalWake.wait(
          lock, [] { return cloudEvalStop || !cloudEvalQueue.empty(); });
      if (cloudEvalQueue.empty()) {
        if (cloudEvalStop) {
          break;
        }
        continue;
      }
      job = std::move(cloudEvalQueue.front());
      cloudEvalQueue.pop_front();
    }

    std::string body = cloudEvalFetch(job.url);
    // Tcl_Alloc returns char* in 8.6 and void* in 9.0.
    void *raw = Tcl_Alloc(sizeof(CloudEvalEvent));
    CloudEvalEvent *ev = static_cast<CloudEvalEvent *>(raw);
    ev->ev.proc = cloudEvalEventProc;
    ev->ev.nextPtr = nullptr;
    ev->body = static_cast<char *>(Tcl_Alloc(body.size() + 1));
    std::memcpy(ev->body, body.c_str(), body.size() + 1);
    ev->callback = static_cast<char *>(Tcl_Alloc(job.callback.size() + 1));
    std::memcpy(ev->callback, job.callback.c_str(), job.callback.size() + 1);
    {
      std::lock_guard<std::mutex> lock(cloudEvalMutex);
      if (cloudEvalStopping) {
        Tcl_Free(ev->body);
        Tcl_Free(ev->callback);
        Tcl_Free(reinterpret_cast<char *>(ev));
        break;
      }
      Tcl_ThreadQueueEvent(cloudEvalThread, &ev->ev, TCL_QUEUE_TAIL);
      Tcl_ThreadAlert(cloudEvalThread);
    }
  }
  TCL_THREAD_CREATE_RETURN;
}

}  // namespace

int sc_cloudEval(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  if (argc != 3 && argc != 4) {
    return errorResult(ti, "Usage: sc_cloudEval <url> <callback> ?<group>?");
  }
  // The group is who is asking. Two consumers share this worker - the eval
  // window and a review's pre-pass - and the newest-wins rule below is per
  // group, so a position the eval pane looks up cannot throw away the pre-pass's
  // request for a different one. An empty group is the shared stream.
  const std::string group = argc == 4 ? argv[3] : std::string();
  if (!cloudEvalStarted) {
    cloudEvalThread = Tcl_GetCurrentThread();
    cloudEvalInterp = ti;
    Tcl_CreateExitHandler(cloudEvalExit, nullptr);
#if defined(SCID_HAVE_CURL)
    curl_global_init(CURL_GLOBAL_DEFAULT);
#endif
    Tcl_ThreadId worker;
    if (Tcl_CreateThread(&worker, cloudEvalLoop, nullptr,
                         TCL_THREAD_STACK_DEFAULT, TCL_THREAD_NOFLAGS) !=
        TCL_OK) {
      return errorResult(ti, "sc_cloudEval: cannot start the worker thread");
    }
    cloudEvalStarted = true;
  }
  {
    std::lock_guard<std::mutex> lock(cloudEvalMutex);
    // Only the newest position of a group is worth fetching: an unreachable
    // server can hold the worker for curl's --max-time, and a queue of positions
    // the reader has already left would then arrive long after they moved on.
    // Clearing the whole queue was that rule applied to every caller at once,
    // which silently dropped a review pre-pass's request the moment the eval
    // pane asked about the board: the pre-pass then waited out its deadline and
    // searched every position locally.
    cloudEvalQueue.erase(
        std::remove_if(cloudEvalQueue.begin(), cloudEvalQueue.end(),
                       [&group](const CloudEvalJob &job) {
                         return job.group == group;
                       }),
        cloudEvalQueue.end());
    cloudEvalQueue.push_back(
        CloudEvalJob{std::string(argv[1]), std::string(argv[2]), group});
  }
  cloudEvalWake.notify_one();
  Tcl_ResetResult(ti);
  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_httpPost:
//    POSTs a body to a URL away from the Tcl thread.
//
//      sc_httpPost <url> <headers> <body> <callback> ?<timeout-seconds>? ?<idle-seconds>? ?<progress>?
//
//    timeout-seconds 0 means no limit; otherwise it is bounded by the
//    transport's ceiling range. idle-seconds is the per-read idle bound in
//    seconds: no bytes for that long fails the request with the idle phrase;
//    0 turns the timer off. Both default to a bounded request with no idle
//    timer for a direct caller.
//
//    Returns at once. One worker thread runs the request and queues a Tcl
//    event; on the Tcl thread that event evaluates <callback> with the HTTP
//    status and the response body appended as its last two words. <callback>
//    is a proper Tcl list. <headers> is a list of "Name: value" strings, and
//    may be empty.
//
//    <progress>, when given and not empty, is a Tcl list evaluated on the Tcl
//    thread as it is with each piece of the response body appended: the reply
//    while it is still arriving. The pieces are coalesced on the worker to a
//    few a second, and the last bytes of a short request need not arrive in a
//    piece at all - the completion callback still carries the whole body. The
//    thread evaluating it is the one that called here, never the worker.
//
//    The status is the server's own, so a 401 or a 404 reaches the caller with
//    the endpoint's message in the body: that message is what the user has to
//    see. 0 means no response at all, and the body then carries the transport's
//    reason - libcurl's, WinHTTP's or the curl process's - or is empty when that
//    transport has none.
//
//    One transport per build, chosen at compile time: libcurl when it is part
//    of the build, otherwise the platform's own client - WinHTTP on Windows, a
//    curl process elsewhere. Nothing falls through from one to another.
//
//    Why a thread and not Tcl's http package: the shipped Tcl has no TLS
//    module, so an https request cannot be made from Tcl at all.
//
//    One worker, and a queue that keeps every job: unlike the cloud-eval fetch,
//    whose only-newest rule is about a reader stepping through positions, every
//    POST here is an answer someone is waiting for. Dropping one would be a
//    question that never reports back.
namespace {

struct HttpPostJob {
  std::string url;
  std::vector<std::string> headers;
  std::string body;
  long timeoutSeconds;
  long idleSeconds;
  std::string callback;
  std::string progress;  // a Tcl list called with each piece of the body read
  std::shared_ptr<std::atomic<bool>> cancel;  // set by sc_httpPostCancel
};

// Tcl frees the event itself when its proc returns 1, so the struct is plain
// old data: std::string members would never see their destructors and the
// double free corrupted the Tcl allocator.
struct HttpPostEvent {
  Tcl_Event ev;  // must stay first: Tcl casts the pointer back to Tcl_Event
  char *callback;
  char *body;
  long status;
};

// One piece of the body, on its way to the progress command. Same rules as
// HttpPostEvent: plain old data, Tcl frees the struct.
struct HttpPostChunkEvent {
  Tcl_Event ev;  // must stay first
  char *progress;
  char *chunk;
};

std::mutex httpPostMutex;
std::condition_variable httpPostWake;
std::deque<HttpPostJob> httpPostQueue;
std::unordered_map<std::string, std::shared_ptr<std::atomic<bool>>> httpPostJobs;
bool httpPostStop = false;
bool httpPostStarted = false;
Tcl_ThreadId httpPostThread = nullptr;
Tcl_Interp *httpPostInterp = nullptr;
std::atomic<bool> httpPostStopping{false};

void httpPostExit(void *) {
  {
    // Under the mutex so the worker's stop check and its Tcl post (below)
    // cannot straddle the start of shutdown.
    std::lock_guard<std::mutex> lock(httpPostMutex);
    httpPostStopping = true;
    httpPostStop = true;
  }
  httpPostWake.notify_all();
}

int httpPostEventProc(Tcl_Event *evPtr, int) {
  HttpPostEvent *ev = reinterpret_cast<HttpPostEvent *>(evPtr);
  if (!httpPostStopping && httpPostInterp != nullptr) {
    Tcl_Obj *cmd = Tcl_NewStringObj(ev->callback, -1);
    Tcl_IncrRefCount(cmd);
    // Tcl_ListObjAppendElement takes its own reference on each element. The
    // status goes first, then the body: a caller that only wants to know
    // whether anything came back reads one integer.
    Tcl_ListObjAppendElement(nullptr, cmd, Tcl_NewLongObj(ev->status));
    Tcl_ListObjAppendElement(nullptr, cmd, Tcl_NewStringObj(ev->body, -1));
    Tcl_EvalObjEx(httpPostInterp, cmd, TCL_EVAL_GLOBAL);
    Tcl_DecrRefCount(cmd);
    // The callback reports its own errors; do not leave one in the result.
    Tcl_ResetResult(httpPostInterp);
  }
  Tcl_Free(ev->callback);
  Tcl_Free(ev->body);
  return 1;  // Tcl frees the event struct
}

int httpPostChunkEventProc(Tcl_Event *evPtr, int) {
  HttpPostChunkEvent *ev = reinterpret_cast<HttpPostChunkEvent *>(evPtr);
  if (!httpPostStopping && httpPostInterp != nullptr) {
    Tcl_Obj *cmd = Tcl_NewStringObj(ev->progress, -1);
    Tcl_IncrRefCount(cmd);
    // The piece is one word appended to the caller's command list: a reply can
    // hold braces, quotes and newlines, and only a list element survives all of
    // them as the string the caller wrote.
    Tcl_ListObjAppendElement(nullptr, cmd, Tcl_NewStringObj(ev->chunk, -1));
    Tcl_EvalObjEx(httpPostInterp, cmd, TCL_EVAL_GLOBAL);
    Tcl_DecrRefCount(cmd);
    Tcl_ResetResult(httpPostInterp);
  }
  Tcl_Free(ev->progress);
  Tcl_Free(ev->chunk);
  return 1;  // Tcl frees the event struct
}

// Queue one piece of a response body for the Tcl thread. Called from the worker,
// so the stopping check and the queueing take the same mutex the exit handler
// does: a piece queued while the interpreter is going away is never delivered.
void httpPostPostChunk(const std::string &progress, const std::string &chunk) {
  void *raw = Tcl_Alloc(sizeof(HttpPostChunkEvent));
  HttpPostChunkEvent *ev = static_cast<HttpPostChunkEvent *>(raw);
  ev->ev.proc = httpPostChunkEventProc;
  ev->ev.nextPtr = nullptr;
  ev->chunk = static_cast<char *>(Tcl_Alloc(chunk.size() + 1));
  std::memcpy(ev->chunk, chunk.c_str(), chunk.size() + 1);
  ev->progress = static_cast<char *>(Tcl_Alloc(progress.size() + 1));
  std::memcpy(ev->progress, progress.c_str(), progress.size() + 1);
  {
    std::lock_guard<std::mutex> lock(httpPostMutex);
    if (httpPostStopping) {
      Tcl_Free(ev->chunk);
      Tcl_Free(ev->progress);
      Tcl_Free(reinterpret_cast<char *>(ev));
      return;
    }
    Tcl_ThreadQueueEvent(httpPostThread, &ev->ev, TCL_QUEUE_TAIL);
    Tcl_ThreadAlert(httpPostThread);
  }
}

#if defined(SCID_HAVE_CURL)
namespace {
// Where libcurl's write callback puts each piece of the body, and who to tell
// about it while the request is still running. The sink also tracks the last
// byte activity and the response status so the xferinfo callback can enforce a
// silence gap and a redirect hop's body is never streamed as the answer.
struct HttpPostSink {
  std::string *body;
  const HttpPostChunk *onChunk;
  std::chrono::steady_clock::time_point *lastActivity;
  std::string *location;
  long *status;
  const std::atomic<bool> *cancel;
};

size_t httpPostWrite(char *data, size_t size, size_t count, void *userdata) {
  auto *sink = static_cast<HttpPostSink *>(userdata);
  if (sink->cancel != nullptr && sink->cancel->load()) {
    return 0;  // the transfer callback reports cancellation
  }
  sink->body->append(data, size * count);
  if (sink->lastActivity != nullptr) {
    *sink->lastActivity = std::chrono::steady_clock::now();
  }
  const bool redirect = sink->status != nullptr && *sink->status >= 300 &&
                        *sink->status < 400;
  if (!redirect && sink->onChunk != nullptr && *sink->onChunk) {
    (*sink->onChunk)(std::string(data, size * count));
  }
  return size * count;
}

// Each response line, so that a redirect's Location and the status can be read.
// Only the last status block counted: a 100-continue or an authentication
// exchange sends more than one header block, and it is the final block that
// says where to go next.
size_t httpPostHeader(char *data, size_t size, size_t count, void *userdata) {
  auto *sink = static_cast<HttpPostSink *>(userdata);
  if (sink->lastActivity != nullptr) {
    *sink->lastActivity = std::chrono::steady_clock::now();
  }
  const std::string line(data, size * count);
  if (line.rfind("HTTP/", 0) == 0) {
    long code = 0;
    if (std::sscanf(line.c_str(), "%*s %ld", &code) == 1 && sink->status != nullptr) {
      *sink->status = code;
    }
    if (sink->location != nullptr) { sink->location->clear(); }
    return size * count;
  }
  const auto colon = line.find(':');
  if (colon != std::string::npos &&
      httppost::lowerAscii(line.substr(0, colon)) == "location" &&
      sink->location != nullptr) {
    std::string value = line.substr(colon + 1);
    const auto first = value.find_first_not_of(" \t");
    const auto last = value.find_last_not_of(" \t\r\n");
    *sink->location = first == std::string::npos ? std::string()
                                                 : value.substr(first, last - first + 1);
  }
  return size * count;
}

struct HttpPostWatch {
  std::chrono::steady_clock::time_point *lastActivity = nullptr;
  long idleSeconds = 0;
  const std::atomic<bool> *cancel = nullptr;
  bool idleExpired = false;
  bool cancelled = false;
};

int httpPostXferInfo(void *userdata, curl_off_t, curl_off_t, curl_off_t, curl_off_t) {
  auto *watch = static_cast<HttpPostWatch *>(userdata);
  if (watch->cancel != nullptr && watch->cancel->load()) {
    watch->cancelled = true;
    return 1;
  }
  if (watch->idleSeconds > 0 && watch->lastActivity != nullptr) {
    const auto now = std::chrono::steady_clock::now();
    const auto gap =
        std::chrono::duration_cast<std::chrono::milliseconds>(now - *watch->lastActivity)
            .count();
    if (gap >= static_cast<long long>(watch->idleSeconds) * 1000LL) {
      watch->idleExpired = true;
      return 1;
    }
  }
  return 0;
}

// One request, no redirect following: httppost::httpPostFollow decides whether
// the hop's headers may carry the key and where the next hop goes. CURLOPT_
// FOLLOWLOCATION would follow on its own, and it resends every header the caller
// set - including the key - to whatever host the Location named.
httppost::Hop httpPostOnce(const std::string &url,
                           const std::vector<std::string> &headers,
                           const std::string &body, long timeoutSeconds,
                           long idleSeconds, const HttpPostChunk &onChunk,
                           const std::atomic<bool> *cancel = nullptr) {
  httppost::Hop hop;
  CURL *handle = curl_easy_init();
  if (handle == nullptr) {
    return hop;
  }
  curl_slist *list = nullptr;
  for (const std::string &header : headers) {
    list = curl_slist_append(list, header.c_str());
  }
  curl_easy_setopt(handle, CURLOPT_URL, url.c_str());
  curl_easy_setopt(handle, CURLOPT_POST, 1L);
  // COPYPOSTFIELDS, not POSTFIELDS: the latter keeps the caller's pointer, and
  // a body with a NUL in it would be cut at the NUL by the size-less form.
  curl_easy_setopt(handle, CURLOPT_POSTFIELDSIZE, static_cast<long>(body.size()));
  curl_easy_setopt(handle, CURLOPT_COPYPOSTFIELDS, body.data());
  if (list != nullptr) {
    curl_easy_setopt(handle, CURLOPT_HTTPHEADER, list);
  }
  long status = 0;
  std::chrono::steady_clock::time_point lastActivity =
      std::chrono::steady_clock::now();
  HttpPostSink sink{&hop.reply.body, &onChunk, &lastActivity, &hop.location,
                    &status, cancel};
  curl_easy_setopt(handle, CURLOPT_WRITEFUNCTION, httpPostWrite);
  curl_easy_setopt(handle, CURLOPT_WRITEDATA, &sink);
  curl_easy_setopt(handle, CURLOPT_HEADERFUNCTION, httpPostHeader);
  curl_easy_setopt(handle, CURLOPT_HEADERDATA, &sink);
  // This runs on a worker thread: without NOSIGNAL a build whose libcurl uses
  // the synchronous resolver times out a slow DNS lookup with SIGALRM, which is
  // delivered to the whole process.
  curl_easy_setopt(handle, CURLOPT_NOSIGNAL, 1L);
  curl_easy_setopt(handle, CURLOPT_CONNECTTIMEOUT, 15L);
  // 0 means no limit: the request never times out on its own.
  curl_easy_setopt(handle, CURLOPT_TIMEOUT, timeoutSeconds > 0 ? timeoutSeconds : 0L);
  // The reply timeout is a silence gap between bytes, not curl's average
  // throughput option (LOW_SPEED_LIMIT/LOW_SPEED_TIME abort a slow trickle while
  // bytes keep arriving). The progress callback runs during the transfer and
  // enforces both the gap and cancellation from the Tcl thread.
  HttpPostWatch watch;
  watch.lastActivity = &lastActivity;
  watch.idleSeconds = idleSeconds;
  watch.cancel = cancel;
  if (idleSeconds > 0 || cancel != nullptr) {
    curl_easy_setopt(handle, CURLOPT_NOPROGRESS, 0L);
    curl_easy_setopt(handle, CURLOPT_XFERINFOFUNCTION, httpPostXferInfo);
    curl_easy_setopt(handle, CURLOPT_XFERINFODATA, &watch);
  }
  curl_easy_setopt(handle, CURLOPT_ACCEPT_ENCODING, "");  // ask for gzip
  curl_easy_setopt(handle, CURLOPT_USERAGENT, "scidCommunity");
  const CURLcode result = curl_easy_perform(handle);
  if (result == CURLE_OK) {
    hop.reply.status = status;
  } else {
    // No response was read. The half-received document goes, and the reason
    // replaces it: a caller that reports "nothing came back" and nothing else is
    // reporting the wrong thing, and a transport that knows the reason (a refused
    // connection, a name that does not resolve, a timeout) is the only one that
    // does. The pipe and WinHTTP transports put theirs in the same field.
    if (watch.cancelled) {
      hop.reply.body = "request cancelled";
    } else if (watch.idleExpired) {
      hop.reply.body = idleFailureText(idleSeconds);
    } else if (result == CURLE_OPERATION_TIMEDOUT) {
      double elapsed = 0.0;
      curl_easy_getinfo(handle, CURLINFO_TOTAL_TIME, &elapsed);
      if (timeoutSeconds > 0 &&
          elapsed + 0.05 >= static_cast<double>(timeoutSeconds)) {
        hop.reply.body = "the reply was still arriving when the " +
                         std::to_string(timeoutSeconds) +
                         " s ceiling ran out";
      } else {
        // CURLE_OPERATION_TIMEDOUT before a response arrived is the 15 s connect
        // bound, not the reply silence bound: name it as a send failure so the
        // prose queue retries it instead of reporting "nothing arrived".
        hop.reply.body = "the request could not be sent (the connection timed out)";
      }
    } else {
      hop.reply.body = curl_easy_strerror(result);
    }
    hop.location.clear();
  }
  if (list != nullptr) {
    curl_slist_free_all(list);
  }
  curl_easy_cleanup(handle);
  return hop;
}
}  // namespace

// libcurl is the one implementation that behaves the same on every platform the
// app is built for, and it is the fastest of the options: one library call, no
// process, connection setup in C, and the TLS backend is the platform's own
// (schannel / OpenSSL / Secure Transport) by virtue of how libcurl was built.
HttpPostReply httpPostFetch(const HttpPostJob &job, const HttpPostChunk &onChunk) {
  return httppost::httpPostFollow(
      job.url, job.headers, job.body, job.timeoutSeconds, job.idleSeconds,
      [&](const std::string &url, const std::vector<std::string> &headers,
          const std::string &body, long remaining, long idle) {
        return httpPostOnce(url, headers, body, remaining, idle, onChunk,
                            job.cancel.get());
      });
}
#else
// No libcurl in this build: the platform's own client, in httppost_*.cpp.
HttpPostReply httpPostFetch(const HttpPostJob &job, const HttpPostChunk &onChunk) {
  return httpPostPlatform(job.url, job.headers, job.body, job.timeoutSeconds,
                          job.idleSeconds, onChunk, job.cancel.get());
}
#endif

Tcl_ThreadCreateType httpPostLoop(ClientData) {
  for (;;) {
    HttpPostJob job;
    {
      std::unique_lock<std::mutex> lock(httpPostMutex);
      httpPostWake.wait(
          lock, [] { return httpPostStop || !httpPostQueue.empty(); });
      if (httpPostQueue.empty()) {
        if (httpPostStop) {
          break;
        }
        continue;
      }
      job = std::move(httpPostQueue.front());
      httpPostQueue.pop_front();
    }

    // The body reaches the progress command in pieces, coalesced here: a fast
    // endpoint answers in many reads a millisecond, and every piece as an event
    // of its own would be a Tk loop serving the transport instead of the board.
    // A piece holding a complete line is flushed at once (the live view only
    // reads complete lines anyway), so a short line followed by a pause shows
    // when it arrives instead of waiting for the next chunk or completion.
    // Whatever is still pending when the request ends is in the completion
    // event's body, so nothing is lost by holding a partial line back.
    std::string pending;
    auto lastPost = std::chrono::steady_clock::now() - std::chrono::seconds(1);
    HttpPostChunk onChunk;
    if (!job.progress.empty()) {
      onChunk = [&pending, &lastPost, progress = job.progress](
                    const std::string &chunk) {
        pending += chunk;
        const auto now = std::chrono::steady_clock::now();
        const bool completeLine = pending.find('\n') != std::string::npos;
        if (!completeLine && pending.size() < 512 &&
            now - lastPost < std::chrono::milliseconds(120)) {
          return;
        }
        httpPostPostChunk(progress, pending);
        pending.clear();
        lastPost = now;
      };
    }

    HttpPostReply reply;
    if (job.cancel != nullptr && job.cancel->load()) {
      reply.status = 0;
      reply.body = "request cancelled";
    } else {
      reply = httpPostFetch(job, onChunk);
    }
    {
      std::lock_guard<std::mutex> lock(httpPostMutex);
      auto it = httpPostJobs.find(job.callback);
      if (it != httpPostJobs.end() && it->second == job.cancel) {
        httpPostJobs.erase(it);
      }
    }
    // A cancelled request reports nothing: the Tcl caller dropped its token
    // when it cancelled, and sc_httpPostCancel promises no callback fires.
    if (job.cancel != nullptr && job.cancel->load()) {
      continue;
    }
    // Tcl_Alloc returns char* in 8.6 and void* in 9.0.
    void *raw = Tcl_Alloc(sizeof(HttpPostEvent));
    HttpPostEvent *ev = static_cast<HttpPostEvent *>(raw);
    ev->ev.proc = httpPostEventProc;
    ev->ev.nextPtr = nullptr;
    ev->status = reply.status;
    ev->body = static_cast<char *>(Tcl_Alloc(reply.body.size() + 1));
    std::memcpy(ev->body, reply.body.c_str(), reply.body.size() + 1);
    ev->callback = static_cast<char *>(Tcl_Alloc(job.callback.size() + 1));
    std::memcpy(ev->callback, job.callback.c_str(), job.callback.size() + 1);
    {
      std::lock_guard<std::mutex> lock(httpPostMutex);
      if (httpPostStopping) {
        Tcl_Free(ev->body);
        Tcl_Free(ev->callback);
        Tcl_Free(reinterpret_cast<char *>(ev));
        break;
      }
      Tcl_ThreadQueueEvent(httpPostThread, &ev->ev, TCL_QUEUE_TAIL);
      Tcl_ThreadAlert(httpPostThread);
    }
  }
  TCL_THREAD_CREATE_RETURN;
}

}  // namespace

int sc_httpPost(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  if (argc != 5 && argc != 6 && argc != 7 && argc != 8) {
    return errorResult(ti,
                       "Usage: sc_httpPost <url> <headers> <body> <callback> "
                       "?<timeout-seconds>? ?<idle-seconds>? ?<progress>?");
  }
  long timeout = 180;  // default for a direct caller; the coach passes its own ceiling
  if (argc >= 6) {
    Tcl_Obj *timeoutArg = Tcl_NewStringObj(argv[5], -1);
    Tcl_IncrRefCount(timeoutArg);
    const int ok =
        Tcl_GetLongFromObj(ti, timeoutArg, &timeout) == TCL_OK && timeout >= 0 &&
        timeout <= 3600;
    Tcl_DecrRefCount(timeoutArg);
    if (!ok) {
      return errorResult(ti,
                         "sc_httpPost: the timeout is 0..3600 seconds "
                         "(0 is no limit)");
    }
  }
  // The idle timeout is seconds with no bytes arriving; 0 turns the timer off.
  // It is argv[6] whenever the caller supplied it - with or without the optional
  // progress command at argv[7]: the coach passes both, and reading the idle
  // bound only from the seven-argument shape dropped it silently.
  long idle = 0;
  if (argc >= 7) {
    Tcl_Obj *idleArg = Tcl_NewStringObj(argv[6], -1);
    Tcl_IncrRefCount(idleArg);
    const int ok = Tcl_GetLongFromObj(ti, idleArg, &idle) == TCL_OK &&
                   idle >= 0 && idle <= 86400;
    Tcl_DecrRefCount(idleArg);
    if (!ok) {
      return errorResult(ti,
                         "sc_httpPost: the idle timeout is 0..86400 seconds "
                         "(0 turns it off)");
    }
  }
  // The headers arrive as a Tcl list: split it here, on the Tcl thread, so the
  // worker never touches an interpreter.
  std::vector<std::string> headers;
  Tcl_Size headerCount = 0;
  const char **headerList = nullptr;
  if (Tcl_SplitList(ti, argv[2], &headerCount, &headerList) != TCL_OK) {
    return TCL_ERROR;
  }
  for (Tcl_Size i = 0; i < headerCount; ++i) {
    headers.emplace_back(headerList[i]);
  }
  Tcl_Free((char *)headerList);

  if (!httpPostStarted) {
    httpPostThread = Tcl_GetCurrentThread();
    httpPostInterp = ti;
    Tcl_CreateExitHandler(httpPostExit, nullptr);
#if defined(SCID_HAVE_CURL)
    curl_global_init(CURL_GLOBAL_DEFAULT);
#endif
    Tcl_ThreadId worker;
    if (Tcl_CreateThread(&worker, httpPostLoop, nullptr,
                         TCL_THREAD_STACK_DEFAULT, TCL_THREAD_NOFLAGS) !=
        TCL_OK) {
      return errorResult(ti, "sc_httpPost: cannot start the worker thread");
    }
    httpPostStarted = true;
  }
  // The body leaves the process, so it goes out as external UTF-8, through the
  // same encoder the curl path's request file is written with: Tcl 8.6 keeps a
  // character outside the BMP (an emoji in a game comment) in its internal form,
  // which is not valid UTF-8 and is refused by a JSON endpoint.
  std::string body;
  {
    Tcl_Encoding utf8 = Tcl_GetEncoding(nullptr, "utf-8");
    Tcl_DString external;
    Tcl_UtfToExternalDString(utf8, argv[3], -1, &external);
    body.assign(Tcl_DStringValue(&external), Tcl_DStringLength(&external));
    Tcl_DStringFree(&external);
    if (utf8 != nullptr) {
      Tcl_FreeEncoding(utf8);
    }
  }
  {
    std::lock_guard<std::mutex> lock(httpPostMutex);
    auto cancel = std::make_shared<std::atomic<bool>>(false);
    httpPostJobs[std::string(argv[4])] = cancel;
    httpPostQueue.push_back(HttpPostJob{std::string(argv[1]),
                                        std::move(headers),
                                        std::move(body),
                                        timeout,
                                        idle,
                                        std::string(argv[4]),
                                        argc == 8 ? std::string(argv[7])
                                                  : std::string(),
                                        cancel});
  }
  httpPostWake.notify_one();
  Tcl_ResetResult(ti);
  return TCL_OK;
}

// sc_httpPostCancel <callback>:
//   Ask the worker to stop the request whose completion callback is <callback>.
//   The flag is shared with the job; libcurl's xferinfo callback (or the
//   platform transport's read loop) aborts the in-flight transfer, and a queued
//   job skips its fetch. No callback fires for a cancelled request: the Tcl
//   caller dropped its token before calling this.
int sc_httpPostCancel(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  if (argc != 2) {
    return errorResult(ti, "Usage: sc_httpPostCancel <callback>");
  }
  std::shared_ptr<std::atomic<bool>> cancel;
  {
    std::lock_guard<std::mutex> lock(httpPostMutex);
    auto it = httpPostJobs.find(argv[1]);
    if (it != httpPostJobs.end()) {
      cancel = it->second;
    }
  }
  if (cancel) {
    cancel->store(true);
  }
  Tcl_ResetResult(ti);
  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_menuPopupTree:
//    Tcl list of the visible native menu popup windows in EnumWindows order
//    (topmost first), each entry "{{left top right bottom} parentIndex own}":
//    parentIndex is the list index of the own popup whose HMENU owns this
//    popup's HMENU as a direct submenu, or -1 for a root menu (and for a
//    foreign popup, whose HMENU is never queried); own is 1 when the window
//    belongs to this process and 0 otherwise. Empty when no popup menu is
//    open (or on platforms where Tk draws its own menus).
int sc_menuPopupTree(ClientData, Tcl_Interp *ti, int, const char **) {
  const std::string tree = menuPopupTree();
  Tcl_SetObjResult(ti, Tcl_NewStringObj(tree.c_str(), -1));
  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_menuPopupItemRect <idx> <count> ?popupRect?:
//    The screen rectangle of the active menu item, as "left top right bottom"
//    in screen pixels, or "" when no popup menu is visible, the native item
//    count does not match count, or the item has no rectangle (or on
//    platforms where Tk draws its own menus). idx is the active Tk entry
//    index, count the Tk entry count (end + 1), and popupRect the active Tk
//    menu's native popup rectangle "left top right bottom" (or "" when
//    unknown; the pointer's popup is the fallback then). Used by
//    tcl/menu_help.tcl to key the hover-help popup's vertical position off the
//    active row's real top edge instead of the pointer.
int sc_menuPopupItemRect(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  std::string rect;
  if (argc >= 3) {
    char *endIdx = nullptr;
    char *endCount = nullptr;
    const long idx = std::strtol(argv[1], &endIdx, 10);
    const long count = std::strtol(argv[2], &endCount, 10);
    if (endIdx != argv[1] && *endIdx == '\0' &&
        endCount != argv[2] && *endCount == '\0') {
      rect = menuPopupItemRect(static_cast<int>(idx), static_cast<int>(count),
                               argc >= 4 ? argv[3] : "");
    }
  }
  Tcl_SetObjResult(ti, Tcl_NewStringObj(rect.c_str(), -1));
  return TCL_OK;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// sc_menuWorkArea <rect>:
//    The work area of the monitor holding the native menu rect (or the mouse
//    pointer when rect is ""), as "left top right bottom" in signed desktop
//    pixels, or "" on failure (or on platforms where Tk draws its own menus).
//    Used by tcl/menu_help.tcl to keep the hover-help popup on the active
//    monitor.
int sc_menuWorkArea(ClientData, Tcl_Interp *ti, int argc, const char **argv) {
  const std::string bounds = menuWorkArea(argc >= 2 ? argv[1] : "");
  Tcl_SetObjResult(ti, Tcl_NewStringObj(bounds.c_str(), -1));
  return TCL_OK;
}

//////////////////////////////////////////////////////////////////////
/// END of tkscid.cpp
//////////////////////////////////////////////////////////////////////
