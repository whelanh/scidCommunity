// Pure helpers for paced Guided OTB Replay and e-board LED annotation alerts.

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
 * Determine which squares to pulse for an annotation/comment LED alert.
 * When `mode === "destination"` and no valid destination square is available
 * (e.g. a null move), falls back to the four corner squares so the alert is
 * still visible.
 */
export function annotationLedSquares(
  mode: AnnotationLedMode,
  lastMoveUci: string | undefined | null
): Key[] {
  if (mode === "off") return [];
  if (mode === "corners") return [...ANNOTATION_CORNER_SQUARES];
  if (lastMoveUci && lastMoveUci.length >= 4 && lastMoveUci !== "0000") {
    const dest = lastMoveUci.slice(2, 4);
    if (SQUARE_RE.test(dest)) {
      return [dest as Key];
    }
  }
  return [...ANNOTATION_CORNER_SQUARES];
}
