import { Chess, normalizeMove } from "chessops/chess";
import { makeBoardFen, parseFen } from "chessops/fen";
import {
  makeSquare,
  makeUci,
  parseUci,
  squareFile,
  squareRank,
} from "chessops/util";
import type { NormalMove, Role } from "chessops/types";
import type { Key } from "chessground/types";

const PROMOTION_ROLES: readonly Role[] = ["queen", "rook", "bishop", "knight"];

export type ReconcileResult =
  | { kind: "synced" }
  | { kind: "move"; uci: string }
  | { kind: "takeback" }
  | { kind: "mismatch"; diffSquares: Key[] };

/** Extract just the 8-rank piece placement part of any FEN string. */
export function extractPlacement(fen: string): string {
  return fen.trim().split(/\s+/)[0] || "";
}

/** Expand a FEN placement string into a 64-element array ordered a8..h8, ..., a1..h1. */
function expandPlacement(placement: string): string[] | null {
  const ranks = placement.split("/");
  if (ranks.length !== 8) return null;
  const cells: string[] = [];
  for (const rank of ranks) {
    for (const ch of rank) {
      if (ch >= "1" && ch <= "8") {
        const n = Number(ch);
        for (let i = 0; i < n; i++) cells.push("");
      } else {
        cells.push(ch);
      }
    }
  }
  return cells.length === 64 ? cells : null;
}

/**
 * Return the list of algebraic squares where the physical board differs from
 * the target screen position.
 */
export function diffPlacements(
  boardPlacement: string,
  screenPlacement: string
): Key[] {
  const a = expandPlacement(boardPlacement);
  const b = expandPlacement(screenPlacement);
  if (!a || !b) return [];
  const diffs: Key[] = [];
  for (let r = 0; r < 8; r++) {
    const rankNum = 8 - r;
    for (let f = 0; f < 8; f++) {
      const idx = r * 8 + f;
      if (a[idx] !== b[idx]) {
        const fileChar = String.fromCharCode(97 + f);
        diffs.push(`${fileChar}${rankNum}` as Key);
      }
    }
  }
  return diffs;
}

/**
 * Convert a chessops NormalMove into standard UCI (normalizing standard-chess
 * castling from king-captures-rook e1h1 -> e1g1 so it matches SCID & tree.ts).
 */
function toStandardUci(pos: Chess, move: NormalMove): string {
  const piece = pos.board.get(move.from);
  const target = pos.board.get(move.to);
  if (
    piece?.role === "king" &&
    target?.role === "rook" &&
    target.color === piece.color
  ) {
    const fromSq = makeSquare(move.from);
    if (fromSq === "e1") {
      return move.to > move.from ? "e1g1" : "e1c1";
    }
    if (fromSq === "e8") {
      return move.to > move.from ? "e8g8" : "e8c8";
    }
  }
  return makeUci(move);
}

/**
 * Compare a physical board's 64-square FEN placement against the current screen
 * position (and optional parent position for physical takebacks).
 */
export function reconcileBoardPlacement(
  boardPlacement: string,
  currentFen: string,
  parentFen?: string | null
): ReconcileResult {
  const screenPlacement = extractPlacement(currentFen);
  if (boardPlacement === screenPlacement) {
    return { kind: "synced" };
  }

  const setup = parseFen(currentFen);
  if (setup.isOk) {
    const posRes = Chess.fromSetup(setup.value);
    if (posRes.isOk) {
      const pos = posRes.value;
      for (const [from, dests] of pos.allDests()) {
        const movingPiece = pos.board.get(from);
        for (const to of dests) {
          const isPromo =
            movingPiece?.role === "pawn" &&
            (squareRank(to) === 0 || squareRank(to) === 7);

          if (isPromo) {
            for (const promotion of PROMOTION_ROLES) {
              const move: NormalMove = { from, to, promotion };
              const next = pos.clone();
              next.play(move);
              if (makeBoardFen(next.board) === boardPlacement) {
                return { kind: "move", uci: makeUci(move) };
              }
            }
          } else {
            const move: NormalMove = { from, to };
            const next = pos.clone();
            next.play(move);
            if (makeBoardFen(next.board) === boardPlacement) {
              return { kind: "move", uci: toStandardUci(pos, move) };
            }
          }
        }
      }
    }
  }

  if (parentFen && boardPlacement === extractPlacement(parentFen)) {
    return { kind: "takeback" };
  }

  return {
    kind: "mismatch",
    diffSquares: diffPlacements(boardPlacement, screenPlacement),
  };
}

/**
 * True when `uci` moves a rook into its castling destination square while
 * castling with that rook is legal in `currentFen` (e.g. h1f1 when O-O is
 * legal, a1d1 when O-O-O is legal). Deferring commit briefly avoids prematurely
 * recording a rook move if the player moves the rook before the king.
 */
export function isPotentialCastleRookMove(
  currentFen: string,
  uci: string
): boolean {
  if (uci.length < 4) return false;
  const setup = parseFen(currentFen);
  if (setup.isErr) return false;
  const posRes = Chess.fromSetup(setup.value);
  if (posRes.isErr) return false;
  const pos = posRes.value;
  const kingSq = pos.board.kingOf(pos.turn);
  if (kingSq === undefined) return false;

  const castlingRookDests: Record<string, string> = {
    h1: "f1",
    a1: "d1",
    h8: "f8",
    a8: "d8",
  };
  const from = uci.slice(0, 2);
  const to = uci.slice(2, 4);
  if (castlingRookDests[from] !== to) return false;

  const kingDests = pos.dests(kingSq);
  for (const dest of kingDests) {
    const target = pos.board.get(dest);
    if (
      target?.role === "rook" &&
      target.color === pos.turn &&
      makeSquare(dest) === from
    ) {
      return true;
    }
  }
  return false;
}

/**
 * Given a UCI move (e.g. "e2e4", "e1g1", or chessops castling "e1h1"), return
 * the board squares to light up. When `currentFen` is supplied, legal castling
 * moves encoded as king-to-rook (e.g. "e1h1") are mapped to the king's actual
 * destination square ("g1").
 */
export function moveHintSquares(
  uci: string | undefined,
  currentFen?: string
): Key[] {
  if (!uci || uci.length < 4 || uci === "0000") return [];
  if (currentFen) {
    const setup = parseFen(currentFen);
    const parsed = parseUci(uci);
    if (setup.isOk && parsed && "from" in parsed) {
      const posRes = Chess.fromSetup(setup.value);
      if (posRes.isOk) {
        const pos = posRes.value;
        const normalized = normalizeMove(pos, parsed);
        if (pos.isLegal(normalized) && "from" in normalized) {
          const fromPiece = pos.board.get(normalized.from);
          const toPiece = pos.board.get(normalized.to);
          if (
            fromPiece?.role === "king" &&
            toPiece?.role === "rook" &&
            toPiece.color === fromPiece.color
          ) {
            const destFile =
              squareFile(normalized.to) > squareFile(normalized.from) ? 6 : 2;
            const kingDest = squareRank(normalized.from) * 8 + destFile;
            return [
              makeSquare(normalized.from) as Key,
              makeSquare(kingDest) as Key,
            ];
          }
          return [
            makeSquare(normalized.from) as Key,
            makeSquare(normalized.to) as Key,
          ];
        }
      }
    }
  }
  const from = uci.slice(0, 2) as Key;
  const to = uci.slice(2, 4) as Key;
  return [from, to];
}

/**
 * True when the physical board matches `screenFen` on 63 squares and the only
 * difference is that `side`'s king has been lifted off its square (used for the
 * Quiz mode "lift your king to reveal a hint" gesture).
 */
export function isOnlySideKingLifted(
  boardPlacement: string,
  screenFen: string,
  side: "white" | "black"
): boolean {
  const phys = expandPlacement(boardPlacement);
  const screen = expandPlacement(extractPlacement(screenFen));
  if (!phys || !screen) return false;

  const targetKing = side === "white" ? "K" : "k";
  let liftedKingCount = 0;
  for (let i = 0; i < 64; i++) {
    if (phys[i] === screen[i]) continue;
    if (screen[i] === targetKing && phys[i] === "") {
      liftedKingCount++;
      if (liftedKingCount > 1) return false;
    } else {
      return false;
    }
  }
  return liftedKingCount === 1;
}
