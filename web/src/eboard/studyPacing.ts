// Pure helpers for paced Guided OTB Replay and e-board LED annotation alerts.

import { Chess, normalizeMove } from "chessops/chess";
import { parseFen } from "chessops/fen";
import { makeSquare, parseUci, squareFile, squareRank } from "chessops/util";
import type { Key } from "chessground/types";
import type { MoveAnnotationSummary } from "../chess/annotationCues";
import type { EboardLedTone } from "./types";

export type AnnotationLedMode = "off" | "corners" | "destination";

export const ANNOTATION_CORNER_SQUARES: readonly Key[] = [
  "a1",
  "h1",
  "a8",
  "h8",
];

export const GUIDE_DELAY_OPTIONS: readonly number[] = [
  0, 1000, 2000, 3000, 5000,
];

const MAX_GUIDE_DELAY_MS = 15_000;
const SQUARE_RE = /^[a-h][1-8]$/;

export function parseAnnotationLedMode(val: unknown): AnnotationLedMode {
  if (val === "corners" || val === "destination" || val === "off") return val;
  return "off";
}

export function sanitizeGuideDelayMs(val: unknown): number {
  if (typeof val !== "number" || !Number.isFinite(val) || val <= 0) return 0;
  return Math.min(Math.round(val), MAX_GUIDE_DELAY_MS);
}

/**
 * Choose the semantic LED tone for a move's annotation summary, or null when
 * the move has neither a move-quality NAG nor a human comment.
 */
export function annotationLedToneFor(
  summary: MoveAnnotationSummary
): EboardLedTone | null {
  if (summary.cues.length === 0) return null;
  switch (summary.qualityCue) {
    case "cue_brilliant":
    case "cue_good":
      return "annotation-good";
    case "cue_interesting":
    case "cue_dubious":
      return "annotation-mixed";
    case "cue_mistake":
    case "cue_blunder":
      return "annotation-bad";
    case null:
      return summary.hasComment ? "annotation-comment" : null;
  }
}

/**
 * Resolve a move's destination square, normalizing PGN-imported king-to-rook
 * castling UCI (e.g. "e1h1") to the king's landing square ("g1") when
 * `preMoveFen` is supplied. Returns `null` if no valid destination square
 * exists (e.g. null move "0000").
 */
export function resolveDestinationSquare(
  lastMoveUci: string | undefined | null,
  preMoveFen?: string | null
): Key | null {
  if (!lastMoveUci || lastMoveUci.length < 4 || lastMoveUci === "0000") {
    return null;
  }
  if (preMoveFen) {
    const setup = parseFen(preMoveFen);
    const parsed = parseUci(lastMoveUci);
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
            return makeSquare(kingDest) as Key;
          }
          return makeSquare(normalized.to) as Key;
        }
      }
    }
  }
  const dest = lastMoveUci.slice(2, 4);
  if (SQUARE_RE.test(dest)) {
    return dest as Key;
  }
  return null;
}

/**
 * Determine which squares to pulse for an annotation/comment LED alert.
 * Falls back to the four corner squares if no valid destination square is
 * available (e.g. null move).
 */
export function annotationLedSquares(
  mode: AnnotationLedMode,
  lastMoveUci: string | undefined | null,
  preMoveFen?: string | null
): Key[] {
  if (mode === "off") return [];
  if (mode === "corners") return [...ANNOTATION_CORNER_SQUARES];
  const dest = resolveDestinationSquare(lastMoveUci, preMoveFen);
  return dest ? [dest] : [...ANNOTATION_CORNER_SQUARES];
}
