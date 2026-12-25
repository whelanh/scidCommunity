// Copyright (C) 2026 Tommaso Bergamasco
// SPDX-License-Identifier: GPL-2.0-or-later

/** @file
 * Merges a game into another one, adding only what the other does not have.
 */

#ifndef SCID_GAMEMERGE_H
#define SCID_GAMEMERGE_H

#include "game.h"
#include "scidbase.h"
#include <algorithm>
#include <cstring>
#include <functional>
#include <limits>
#include <sstream>
#include <string>
#include <string_view>
#include <unordered_map>
#include <vector>

namespace gamemerge {

/// The `[%name value]` tags of a comment, and its text without them.
inline std::pair<std::vector<std::string>, std::string>
splitComment(std::string_view comment) {
  std::vector<std::string> tags;
  std::string text;
  size_t begin;
  while ((begin = comment.find("[%")) != comment.npos) {
    const auto end = comment.find(']', begin);
    if (end == comment.npos)
      break;
    text += comment.substr(0, begin);
    tags.emplace_back(comment.substr(begin, end + 1 - begin));
    comment.remove_prefix(end + 1);
    if (text.empty() || text.back() == ' ')
      comment.remove_prefix(
          std::min(comment.find_first_not_of(' '), comment.size()));
  }
  text += comment;
  text.erase(text.find_last_not_of(' ') + 1);
  return {tags, text};
}

/// @return the comment without the times of the game that was played.
inline std::string withoutClocks(std::string comment) {
  for (auto name : {"[%clk ", "[%emt ", "[%egt "}) {
    size_t begin;
    while ((begin = comment.find(name)) != comment.npos) {
      auto end = comment.find(']', begin);
      if (end == comment.npos)
        break;
      end = std::min(comment.find_first_not_of(' ', end + 1), comment.size());
      comment.erase(begin, end - begin);
      if (begin == comment.size())
        comment.erase(comment.find_last_not_of(' ') + 1);
    }
  }
  return comment;
}

/// Removes from the text of a comment what a program wrote about the game.
using CommentFilter = std::function<std::string(const std::string &)>;

/// @return @e text without what @e filter, if there is one, removes.
inline std::string filtered(const std::string &text,
                            const CommentFilter &filter) {
  return filter && !text.empty() ? filter(text) : text;
}

/// @return @e comment with its tags, but without the text @e filter removes.
inline std::string filteredComment(const std::string &comment,
                                   const CommentFilter &filter) {
  const auto [tags, text] = splitComment(comment);
  const auto newText = filtered(text, filter);
  if (newText == text)
    return comment;
  std::string newTags;
  for (auto const &tag : tags)
    newTags += tag;
  return newTags + (newTags.empty() || newText.empty() ? "" : " ") + newText;
}

/// Join two comments to the same move without repeating what both say.
/// @param filter: what it removes from @e mine does not make a text different.
/// @return @e mine unchanged if @e other has nothing to add.
inline std::string mergeComments(const std::string &mine,
                                 const std::string &other,
                                 const CommentFilter &filter = {}) {
  if (mine.empty() || other.empty())
    return mine.empty() ? other : mine;

  const auto [myTags, myText] = splitComment(mine);
  const auto [otherTags, otherText] = splitComment(other);
  std::string res;
  if (myText.find(otherText) != myText.npos ||
      filtered(myText, filter).find(otherText) != myText.npos) {
    res = mine;
  } else if (otherText.find(myText) != otherText.npos) {
    for (auto const &tag : myTags)
      res += tag;
    res += (res.empty() ? "" : " ") + otherText;
  } else {
    res = mine + " " + otherText;
  }

  std::string newTags;
  for (auto const &tag : otherTags) {
    // The name with its delimiters: "[%eval ".
    const auto name = tag.substr(0, tag.find(' ') + 1);
    const bool isList = name == "[%csl " || name == "[%cal ";
    const bool isSingle = name == "[%eval " || name == "[%evp ";
    std::string known = ",";
    for (auto const &myTag : myTags) {
      if (isList && myTag.compare(0, name.size(), name) == 0)
        known.append(myTag, name.size(), myTag.size() - name.size() - 1) += ",";
    }
    if (known.size() > 1) {
      // Coloured squares or arrows: add the missing ones to the list.
      known.erase(std::remove(known.begin(), known.end(), ' '), known.end());
      std::istringstream entries(
          tag.substr(name.size(), tag.size() - name.size() - 1));
      for (std::string entry; std::getline(entries, entry, ',');) {
        entry.erase(std::remove(entry.begin(), entry.end(), ' '), entry.end());
        if (entry.empty() || known.find("," + entry + ",") != known.npos)
          continue;
        known += entry + ",";
        res.insert(res.find(']', res.find(name)), "," + entry);
      }
    } else if ((isSingle ? res + newTags : res).find(isSingle ? name : tag) ==
               res.npos) {
      newTags += tag;
    }
  }
  return newTags.empty() ? res : newTags + (res.empty() ? "" : " ") + res;
}

/// @return true if @e nag can be added to @e move next to the NAGs it has: a
/// move holds one judgement of itself and one of the position.
inline bool hasRoomForNag(const moveT &move, byte nag) {
  auto judgement = [](byte n) {
    return n >= 1 && n <= 6 ? 1 : n >= 10 && n <= 21 ? 2 : 0;
  };
  for (const byte *n = move.nags; *n; ++n) {
    if (judgement(nag) && judgement(*n) == judgement(nag))
      return false;
  }
  return move.nagCount + 1 < MAX_NAGS;
}

/// The text that stands for a NAG in the comment of a move without room for it:
/// its symbol if it can be typed, otherwise its number.
inline std::string nagAsComment(byte nag) {
  char symbol[32];
  game_printNag(nag, symbol, true, PGN_FORMAT_Color);
  const std::string_view text = symbol;
  if (text.empty() || text == "<lt>" ||
      std::any_of(text.begin(), text.end(), [](byte c) { return c > 127; }))
    game_printNag(nag, symbol, false, PGN_FORMAT_Plain);
  return "(" + std::string(symbol) + ")";
}

/// @return true if @e nags and @e comment have nothing to add to @e move.
inline bool holdsAnnotations(const moveT &move, const byte *nags,
                             const std::string &comment,
                             const CommentFilter &filter) {
  for (const byte *nag = nags; *nag; ++nag) {
    if (!std::strchr(reinterpret_cast<const char *>(move.nags), *nag) &&
        (hasRoomForNag(move, *nag) ||
         move.comment.find(nagAsComment(*nag)) == std::string::npos))
      return false;
  }
  return mergeComments(move.comment, comment, filter) == move.comment;
}

/// Add to the last move of @e dst what it does not have of @e nags and
/// @e other. At the start of a line it is the comment before it.
inline void addAnnotations(const byte *nags, const std::string &other,
                           const CommentFilter &filter, Game &dst) {
  const moveT &move = *dst.GetCurrentMoveNode()->prev;
  auto &comment = dst.accessMoveComment();
  comment = mergeComments(comment, other, filter);
  for (const byte *nag = nags; *nag; ++nag) {
    if (std::strchr(reinterpret_cast<const char *>(move.nags), *nag))
      continue;
    if (hasRoomForNag(move, *nag))
      dst.AddNag(*nag);
    else if (const auto text = nagAsComment(*nag);
             comment.find(text) == std::string::npos)
      comment += (comment.empty() ? "" : " ") + text;
  }
}

/// @return true if they are the same move, or both the end of a line.
inline bool isSameMove(const moveT &a, const moveT &b) {
  if (a.endMarker() || b.endMarker())
    return a.endMarker() == b.endMarker();
  const auto &m = a.moveData;
  const auto &n = b.moveData;
  return m.from == n.from && m.to == n.to && m.promote == n.promote &&
         m.castling == n.castling;
}

/// A place in a game is identified by its next move. The same moves can lead to
/// several places, when a variation repeats them: what is in one of them does
/// not have to be added to the others.
using Places = std::vector<const moveT *>;

/// Add to @e res each line from the position before @e next, which is not the
/// end of a line, that starts with @e move. The alternatives to the first move
/// of a variation leave the same position as the variation itself.
/// An end marker as @e move stands for an empty variation.
inline void findLines(const moveT &move, const moveT &next, Places &res) {
  if (isSameMove(move, next))
    res.push_back(&next);
  for (auto var = next.varChild; var; var = var->varChild)
    findLines(move, *var->next, res);
}

inline Places findLines(const moveT &move, const Places &places) {
  Places res;
  for (auto place : places) {
    if (!place->endMarker())
      findLines(move, *place, res);
  }
  return res;
}

class GameMerge {
  Game &dst_;
  const uint maxPly_; // How much of the main line is merged.
  const CommentFilter &filter_;
  // Where the position after each ply of that line occurs in dst_. A position
  // the line has already been in is skipped: that is a repetition, and going
  // on from there would leave out the moves in between.
  std::vector<Places> positions_;
  // The main line of a finished game is what was played: do not extend it.
  const moveT *finishedEnd_ = nullptr;

public:
  bool changed = false;
  bool lastMoveIsNew = false; // The last main line move was added.
  const moveT *firstNewMove = nullptr; // The place where a move was added.

  GameMerge(Game &src, Game &dst, uint maxPly, const CommentFilter &filter)
      : dst_(dst), maxPly_(std::min<uint>(maxPly, src.GetNumHalfMoves())),
        filter_(filter), positions_(maxPly_ + 1) {
    auto key = [](Game &game) {
      char board[36];
      game.GetCurrentPos()->PrintCompactStr(board);
      return std::string(board);
    };
    std::unordered_map<std::string, uint> plies;
    src.MoveToStart();
    for (uint ply = 0; ply <= maxPly_; ++ply, src.MoveForward())
      plies.emplace(key(src), ply);

    dst_.MoveToStart();
    do {
      if (dst_.AtVarStart() && !dst_.AtStart())
        continue; // The position before the move the variation replaces.
      if (auto it = plies.find(key(dst_)); it != plies.end())
        positions_[it->second].push_back(dst_.GetCurrentMoveNode());
    } while (dst_.MoveForwardInPGN() == OK);
    if (dst_.GetResult() != RESULT_None && dst_.GetNumHalfMoves() != 0)
      finishedEnd_ = dst_.GetCurrentMoveNode();
  }

  /// Merge the main line that starts with @e start.
  /// @return the places of dst_ after its last move.
  Places mergeMainLine(const moveT &start) {
    annotate(start.nags, shared(start), {dst_.movetree()});
    return mergeLine(start.next, {dst_.movetree()->next}, maxPly_, true);
  }

  /// Add @e nags and @e comment to the first of @e moves, unless one of them
  /// has all.
  void annotate(const byte *nags, const std::string &comment,
                const Places &moves) {
    if (std::any_of(moves.begin(), moves.end(), [&](auto move) {
          return holdsAnnotations(*move, nags, comment, filter_);
        }))
      return;
    goTo(moves.front()->next);
    addAnnotations(nags, comment, filter_, dst_);
    changed = true;
  }

  /// Make @e next the current place of dst_.
  void goTo(const moveT *next) {
    if (dst_.GetCurrentMoveNode() == next)
      return;
    Places moves;
    for (auto m = next->getPrevMove(); m; m = m->getPrevMove())
      moves.push_back(m);
    dst_.MoveToStart();
    auto location = dst_.currentLocation();
    for (auto it = moves.rbegin(); it != moves.rend(); ++it)
      location.pos.DoSimpleMove((*it)->moveData);
    for (auto m = next->getParent().first; m; m = m->getParent().first)
      ++location.varDepth;
    location.move = const_cast<moveT *>(next); // It is in dst_.
    dst_.restoreLocation(location);
  }

private:
  /// @return the comment of @e move for a move that dst_ has too: the clocks
  /// belong to the game that was played.
  std::string shared(const moveT &move) const {
    return filteredComment(withoutClocks(move.comment), filter_);
  }

  /// @return true if the main line can go to a later position without @e move:
  /// it has no variation, no NAG, and no comment except those of a program.
  bool canSkip(const moveT &move) const {
    return !move.varChild && !*move.nags && isAutomaticComment(shared(move));
  }

  /// @return how many of the next @e maxMoves moves of the main line have to be
  /// skipped to reach the last position that dst_ has, if none of them has
  /// something to merge.
  uint countTransposed(const moveT *move, uint maxMoves) const {
    uint res = 0;
    for (uint n = 1; n <= maxMoves && canSkip(*move); ++n, move = move->next) {
      if (!positions_[maxPly_ - maxMoves + n].empty())
        res = n;
    }
    return res;
  }

  /// Add @e move, with its comment, to the first of @e places.
  /// @return the move added.
  const moveT *addMove(const moveT &move, Places &places) {
    changed = true;
    auto place = std::find_if(places.begin(), places.end(),
                              [&](auto p) { return p != finishedEnd_; });
    const bool isFinished = place == places.end();
    goTo(isFinished ? finishedEnd_ : *place);
    if (!firstNewMove)
      firstNewMove = dst_.GetCurrentMoveNode();
    if (isFinished) {
      // Repeat the last move in a variation.
      const auto last = finishedEnd_->prev->moveData;
      dst_.AddVariation();
      dst_.AddMove(last);
      places.push_back(dst_.GetCurrentMoveNode());
    }

    if (!dst_.AtVarEnd()) {
      dst_.MoveForward();
      dst_.AddVariation();
    }
    // The two games can have reached the position with different piece lists.
    simpleMoveT sm = move.moveData;
    dst_.currentPos()->fillMove(sm);
    dst_.AddMove(sm);
    dst_.accessMoveComment() = filteredComment(move.comment, filter_);
    return dst_.GetCurrentMoveNode()->prev;
  }

  /// Merge the line of @e move, up to @e maxMoves moves, with their annotations
  /// and whole variations.
  /// @param places: where dst_ has the position before @e move.
  /// @return the places of dst_ after the last move.
  Places mergeLine(const moveT *move, Places places, uint maxMoves,
                   bool isMainLine) {
    std::vector<std::pair<const moveT *, Places>> branches;
    bool canTranspose = isMainLine;
    for (; maxMoves && !move->endMarker(); --maxMoves, move = move->next) {
      auto lines = findLines(*move, places);
      if (isMainLine)
        lastMoveIsNew = lines.empty();
      if (lines.empty() && canTranspose) {
        if (const uint n = countTransposed(move, maxMoves)) {
          for (uint i = 1; i < n; ++i)
            move = move->next;
          maxMoves -= n - 1;
          places = positions_[maxPly_ - maxMoves + 1];
          lastMoveIsNew = false;
          continue;
        }
      }
      if (lines.empty()) {
        lines.push_back(addMove(*move, places));
        canTranspose = false;
        annotate(move->nags, filteredComment(move->comment, filter_), lines);
      } else {
        annotate(move->nags, shared(*move), lines);
      }
      if (move->varChild)
        branches.emplace_back(move, std::move(places));
      places.clear();
      for (auto line : lines)
        places.push_back(line->next);
    }

    // After the line, so that a variation that repeats its moves cannot take
    // its place.
    for (auto const &[replaced, from] : branches) {
      for (auto var = replaced->varChild; var; var = var->varChild) {
        mergeLine(var->next, from, std::numeric_limits<uint>::max(), false);
        mergeStart(*var, from);
      }
    }
    return places;
  }

  /// Merge what precedes the variation @e start, whose moves dst_ now has at
  /// @e places. Only a variation has a place for it: in the main line it goes
  /// to the first move.
  void mergeStart(const moveT &start, const Places &places) {
    auto lines = findLines(*start.next, places);
    for (auto &line : lines) {
      if (line->prev->startMarker() && line->prev->prev)
        line = line->prev;
    }
    const auto comment = shared(start);
    if (lines.empty() && !comment.empty()) {
      // Only a comment.
      goTo(*std::find_if(places.begin(), places.end(),
                         [](auto place) { return !place->endMarker(); }));
      dst_.MoveForward();
      dst_.AddVariation();
      lines.push_back(dst_.GetCurrentMoveNode()->prev);
    }
    if (!lines.empty())
      annotate(start.nags, comment, lines);
  }
};

} // namespace gamemerge

/// Merge the main line of @e src up to @e maxPly, with all that belongs to it,
/// into @e dst. Moves, comments and NAGs that @e dst has are not repeated.
/// The current location of @e dst becomes that of the first move added, if any.
/// @param reference: a comment for the last move merged. It can be empty.
/// @param always: add the reference also if @e dst already had that move.
/// @param filter: what it removes from the comments of @e src is not copied.
/// @return true if @e dst was changed.
inline bool mergeGame(Game &src, Game &dst, uint maxPly,
                      const std::string &reference, bool always,
                      const gamemerge::CommentFilter &filter = {}) {
  const auto location = dst.currentLocation();
  gamemerge::GameMerge merge(src, dst, maxPly, filter);
  auto lastMoves = merge.mergeMainLine(*src.movetree());
  for (auto &move : lastMoves)
    move = move->prev;
  if ((always || merge.lastMoveIsNew) && !lastMoves.front()->startMarker()) {
    const byte noNags[] = {0};
    merge.annotate(noNags, reference, lastMoves);
  }
  if (merge.firstNewMove)
    merge.goTo(merge.firstNewMove);
  else
    dst.restoreLocation(location);
  return merge.changed;
}

#endif
