import type { GameTree } from "./tree";

export interface TreeSnapshot {
  tree: GameTree;
  nodeId: string;
  isDirty: boolean;
}

export interface TreeHistory {
  past: TreeSnapshot[];
  future: TreeSnapshot[];
  lastCoalesceKey: string | null;
}

export const DEFAULT_HISTORY_LIMIT = 100;

export function createTreeHistory(): TreeHistory {
  return { past: [], future: [], lastCoalesceKey: null };
}

/**
 * Record the current tree/cursor before applying an edit.
 * When `coalesceKey` matches the previous recorded edit (for instance while
 * typing a comment on the same node), the existing snapshot is reused so a
 * single Undo reverts the whole burst of typing instead of one character.
 */
export function pushHistory(
  history: TreeHistory,
  snapshot: TreeSnapshot,
  coalesceKey: string | null = null,
  limit = DEFAULT_HISTORY_LIMIT
): TreeHistory {
  if (
    coalesceKey !== null &&
    history.lastCoalesceKey === coalesceKey &&
    history.past.length > 0
  ) {
    return {
      past: history.past,
      future: [],
      lastCoalesceKey: coalesceKey,
    };
  }
  const past =
    history.past.length >= limit
      ? [...history.past.slice(history.past.length - limit + 1), snapshot]
      : [...history.past, snapshot];
  return {
    past,
    future: [],
    lastCoalesceKey: coalesceKey,
  };
}

export function undoHistory(
  history: TreeHistory,
  current: TreeSnapshot
): { history: TreeHistory; snapshot: TreeSnapshot } | null {
  if (history.past.length === 0) return null;
  const snapshot = history.past[history.past.length - 1];
  return {
    history: {
      past: history.past.slice(0, -1),
      future: [current, ...history.future],
      lastCoalesceKey: null,
    },
    snapshot,
  };
}

export function redoHistory(
  history: TreeHistory,
  current: TreeSnapshot
): { history: TreeHistory; snapshot: TreeSnapshot } | null {
  if (history.future.length === 0) return null;
  const snapshot = history.future[0];
  return {
    history: {
      past: [...history.past, current],
      future: history.future.slice(1),
      lastCoalesceKey: null,
    },
    snapshot,
  };
}

/**
 * Reconcile snapshot dirty flags after an in-flight replace save completes
 * while newer edits are already in the open tree: only the exact snapshot
 * matching `savedTree` stays clean; all other retained snapshots are dirty.
 */
export function reconcileSavedTree(
  history: TreeHistory,
  savedTree: GameTree
): TreeHistory {
  const update = (snap: TreeSnapshot): TreeSnapshot => {
    const nextDirty = snap.tree !== savedTree;
    return snap.isDirty === nextDirty ? snap : { ...snap, isDirty: nextDirty };
  };
  return {
    ...history,
    past: history.past.map(update),
    future: history.future.map(update),
  };
}
