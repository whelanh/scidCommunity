// Annotation and comment cue classification, matching desktop scidCommunity
// (::utils::sound::CuesFor in tcl/utils/sound.tcl).

export type MoveQualityCue =
  | "cue_brilliant"
  | "cue_good"
  | "cue_interesting"
  | "cue_dubious"
  | "cue_mistake"
  | "cue_blunder";

export type AnnotationCueName = MoveQualityCue | "cue_comment";

export interface MoveAnnotationSummary {
  qualityCue: MoveQualityCue | null;
  hasComment: boolean;
  cues: AnnotationCueName[];
}

const NAG_CODE_TO_CUE: Readonly<Record<number, MoveQualityCue>> = {
  3: "cue_brilliant",
  1: "cue_good",
  5: "cue_interesting",
  6: "cue_dubious",
  2: "cue_mistake",
  4: "cue_blunder",
};

const GLYPH_TO_CUE: Readonly<Record<string, MoveQualityCue>> = {
  "!!": "cue_brilliant",
  "!": "cue_good",
  "!?": "cue_interesting",
  "?!": "cue_dubious",
  "?": "cue_mistake",
  "??": "cue_blunder",
};

/**
 * Return the cue for the first move-quality NAG (!!, !, !?, ?!, ?, ??, or
 * numeric codes $1-$6 / 1-6). Positional or non-move NAGs (e.g. +-, $18, 0)
 * are ignored.
 */
export function qualityCueForNags(
  nags: readonly string[] | undefined | null
): MoveQualityCue | null {
  if (!nags || nags.length === 0) return null;
  for (const raw of nags) {
    const token = raw.trim();
    if (!token) continue;
    const byGlyph = GLYPH_TO_CUE[token];
    if (byGlyph) return byGlyph;
    const match = /^\$?([0-9]+)$/.exec(token);
    if (match) {
      const cue = NAG_CODE_TO_CUE[Number(match[1])];
      if (cue) return cue;
    }
  }
  return null;
}

/**
 * True when a comment holds human-readable text after stripping PGN command
 * tags such as [%clk ...], [%eval ...], [%cal ...], and [%csl ...].
 */
export function hasHumanComment(comment: string | undefined | null): boolean {
  if (!comment) return false;
  // Same result as desktop's regsub of {\[%[^\]]*\]}, in one pass: each
  // "[%" command runs to the next "]" (its value may contain "["). Once no "]"
  // is left, nothing later can match either, so the rest is kept as text.
  let text = "";
  let pos = 0;
  for (;;) {
    const open = comment.indexOf("[%", pos);
    if (open < 0) break;
    const close = comment.indexOf("]", open + 2);
    if (close < 0) break;
    text += comment.slice(pos, open);
    pos = close + 1;
  }
  return (text + comment.slice(pos)).trim().length > 0;
}

/**
 * Compute the ordered cues for a move: at most one move-quality cue followed
 * by the comment cue if human comment text is present.
 */
export function classifyMoveAnnotations(
  nags: readonly string[] | undefined | null,
  comment: string | undefined | null
): MoveAnnotationSummary {
  const qualityCue = qualityCueForNags(nags);
  const hasComment = hasHumanComment(comment);
  const cues: AnnotationCueName[] = [];
  if (qualityCue) cues.push(qualityCue);
  if (hasComment) cues.push("cue_comment");
  return { qualityCue, hasComment, cues };
}

/**
 * True when navigation stepped forward by one ply within the same game
 * (child of the previous cursor node), as opposed to loading a game, stepping
 * backward, jumping arbitrarily, or switching sibling variations.
 */
export function isForwardStep(
  prevGameEpoch: number,
  prevNodeId: string | null,
  nextGameEpoch: number,
  nextNode: { id: string; parentId: string | null } | null | undefined
): boolean {
  if (prevGameEpoch !== nextGameEpoch) return false;
  if (prevNodeId === null || !nextNode) return false;
  return nextNode.id !== prevNodeId && nextNode.parentId === prevNodeId;
}
