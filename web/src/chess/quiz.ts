// Pure Quiz mode helpers: guess classification, first-attempt scoring,
// optional auto-step-1-ply drill loading, and Evo LED confirmation tone mapping.

import type { GameTree } from "./tree";
import type { EboardLedTone } from "../eboard/types";

export type QuizGuessOutcome =
  | "correct"
  | "hinted"
  | "sideline"
  | "off-mainline";

export interface QuizFeedback {
  /** Monotonic id so CSS flash animation re-triggers on consecutive guesses. */
  id: number;
  outcome: QuizGuessOutcome;
  playedSan: string;
  playedUci: string;
  fromNodeId: string;
  toNodeId: string;
  preMoveFen: string;
}

export interface QuizScoreState {
  /** First-attempt outcome keyed by quizzed parent nodeId. */
  outcomesByNodeId: Record<string, QuizGuessOutcome>;
}

export interface QuizScoreTotals {
  correct: number;
  hinted: number;
  sideline: number;
  offMainline: number;
  attempts: number;
  accuracyPct: number | null;
}

export function createQuizScore(): QuizScoreState {
  return { outcomesByNodeId: {} };
}

/**
 * True for imported reference move nodes (`n_*` from DB, `pgn_*` from PGN);
 * false for user-created guess/exploration branches (`local_*` from `playUciMove`).
 */
export function isReferenceMoveNodeId(nodeId: string): boolean {
  return !nodeId.startsWith("local_");
}

/**
 * Return the first imported (non-local) mainline child ID for a node, if any.
 */
export function firstReferenceChildId(
  children: readonly string[]
): string | undefined {
  return children.find(isReferenceMoveNodeId);
}

/**
 * Classify a move played from a quizzed node by comparing the resulting
 * `nextNodeId` from `playUciMove` against the node's pre-move `existingChildren`
 * list, ignoring user-created `local_*` branches so exploring past the end of
 * a loaded line never fabricates a reference answer. Because `playUciMove`
 * already resolves castling equivalence (e.g. `e1g1` vs PGN-imported `e1h1`),
 * matching by resolved child id stays exact for all legal moves.
 *
 * Returns `null` when the pre-move position had no imported reference
 * continuation to quiz against.
 */
export function classifyQuizMove(
  existingChildren: readonly string[],
  nextNodeId: string,
  hintRevealed: boolean
): QuizGuessOutcome | null {
  const referenceChildren = existingChildren.filter(isReferenceMoveNodeId);
  if (referenceChildren.length === 0) return null;

  if (referenceChildren[0] === nextNodeId) {
    return hintRevealed ? "hinted" : "correct";
  }

  for (let i = 1; i < referenceChildren.length; i++) {
    if (referenceChildren[i] === nextNodeId) {
      return "sideline";
    }
  }

  return "off-mainline";
}

/**
 * Record the first-attempt outcome for `fromNodeId`. Subsequent retries at the
 * same position (after taking back) do not overwrite the first attempt, so
 * replaying the mainline after a miss or hint never inflates the score.
 */
export function recordQuizOutcome(
  state: QuizScoreState,
  fromNodeId: string,
  outcome: QuizGuessOutcome
): QuizScoreState {
  if (Object.prototype.hasOwnProperty.call(state.outcomesByNodeId, fromNodeId)) {
    return state;
  }
  return {
    outcomesByNodeId: {
      ...state.outcomesByNodeId,
      [fromNodeId]: outcome,
    },
  };
}

export function summarizeQuizScore(state: QuizScoreState): QuizScoreTotals {
  let correct = 0;
  let hinted = 0;
  let sideline = 0;
  let offMainline = 0;

  for (const outcome of Object.values(state.outcomesByNodeId)) {
    switch (outcome) {
      case "correct":
        correct++;
        break;
      case "hinted":
        hinted++;
        break;
      case "sideline":
        sideline++;
        break;
      case "off-mainline":
        offMainline++;
        break;
    }
  }

  const attempts = correct + hinted + sideline + offMainline;
  const accuracyPct =
    attempts > 0 ? Math.round((correct / attempts) * 100) : null;

  return {
    correct,
    hinted,
    sideline,
    offMainline,
    attempts,
    accuracyPct,
  };
}

/**
 * Resolve the starting node when loading a game in Quiz mode.
 *
 * When `autoStepFirstPly` is enabled and the load targets the game's root,
 * step 1 ply forward so Chessground highlights the opponent's prior move
 * (`from -> to`) — useful both for blunder drills exported 1 ply early and
 * for quizzing Black from move 1. Skipped if move 1 has no continuation so
 * single-move drills are never spoiled.
 */
export function resolveQuizInitialNodeId(
  tree: GameTree,
  requestedNodeId: string,
  autoStepFirstPly: boolean
): string {
  if (!autoStepFirstPly) return requestedNodeId;
  if (requestedNodeId !== tree.rootId) return requestedNodeId;
  const root = tree.nodes[tree.rootId];
  const firstChildId = root?.children[0];
  if (!firstChildId) return requestedNodeId;
  const firstChild = tree.nodes[firstChildId];
  if (!firstChild || firstChild.children.length === 0) {
    return requestedNodeId;
  }
  return firstChildId;
}

/**
 * Build a stable per-position key for Quiz session scoring so scores can
 * persist cleanly across games (e.g. stepping through a blunder drill deck)
 * without double-counting retries or revisited games.
 */
export function quizPositionKey(
  tree: Pick<GameTree, "baseId" | "gameNum">,
  gameEpoch: number,
  nodeId: string
): string {
  const scope =
    tree.baseId !== undefined && tree.gameNum !== undefined
      ? `db:${tree.baseId}:${tree.gameNum}`
      : `ep:${gameEpoch}`;
  return `${scope}:${nodeId}`;
}

/**
 * Compute the 0-based target index for stepping to the previous (-1) or next
 * (+1) game in the active database list, or `null` when out of bounds.
 * When no game is selected yet (`currentIndex === null`), stepping forward
 * starts at index 0 while stepping backward is disabled.
 */
export function resolveStepGameIndex(
  currentIndex: number | null,
  total: number,
  delta: -1 | 1
): number | null {
  if (total <= 0) return null;
  if (currentIndex === null) {
    return delta > 0 ? 0 : null;
  }
  const next = currentIndex + delta;
  if (next < 0 || next >= total) return null;
  return next;
}

export const RANDOM_HISTORY_LIMIT = 10_000;

/**
 * Pick a random 0-based game index in `[0, total - 1]` for the active database
 * list, avoiding `currentIndex` whenever another game exists.
 *
 * For small/medium lists (`total <= RANDOM_HISTORY_LIMIT`), prefers indices not
 * yet present in `visitedIndices` so drill decks shuffle without repeats until
 * every game has been seen, then starts a fresh cycle (still excluding
 * `currentIndex`). For very large databases (>10k games), uses O(1) uniform
 * sampling over all indices other than `currentIndex`.
 */
export function pickRandomGameIndex(
  total: number,
  currentIndex: number | null,
  visitedIndices?: ReadonlySet<number>,
  rng: () => number = Math.random
): number | null {
  if (total <= 0) return null;
  if (total === 1) {
    return currentIndex === 0 ? null : 0;
  }

  const raw = rng();
  const unit = Number.isFinite(raw)
    ? Math.min(0.9999999999999999, Math.max(0, raw))
    : 0;

  if (total <= RANDOM_HISTORY_LIMIT && visitedIndices && visitedIndices.size > 0) {
    const unvisited: number[] = [];
    for (let i = 0; i < total; i++) {
      if (i !== currentIndex && !visitedIndices.has(i)) {
        unvisited.push(i);
      }
    }
    if (unvisited.length > 0) {
      return unvisited[Math.floor(unit * unvisited.length)];
    }
  }

  const hasValidCurrent =
    currentIndex !== null && currentIndex >= 0 && currentIndex < total;
  if (!hasValidCurrent) {
    return Math.floor(unit * total);
  }
  const pick = Math.floor(unit * (total - 1));
  return pick >= currentIndex ? pick + 1 : pick;
}

/**
 * Choose the Chessnut Evo RGB confirmation LED tone for a Quiz guess, or
 * `null` when no confirmation flash is needed (e.g. a hinted move whose guide
 * LEDs were already lit).
 */
export function quizFeedbackLedToneFor(
  outcome: QuizGuessOutcome
): EboardLedTone | null {
  switch (outcome) {
    case "correct":
      return "quiz-hit";
    case "sideline":
    case "off-mainline":
      return "quiz-miss";
    case "hinted":
      return null;
  }
}
