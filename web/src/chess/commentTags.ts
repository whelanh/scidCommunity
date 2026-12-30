import type { DrawShape } from "chessground/draw";
import type { Key } from "chessground/types";
import type { GameTree, TreeMoveNode } from "./tree";

export interface ParsedEval {
  cp?: number;
  mate?: number;
}

export interface MainlinePoint {
  nodeId: string;
  ply: number;
  san: string;
  isWhite: boolean;
  eval: ParsedEval | null;
  clkSec: number | null;
}

export interface MainlineSeries {
  points: MainlinePoint[];
  hasEvals: boolean;
  hasClocks: boolean;
  maxClockSec: number;
}

const BRUSH_BY_CODE: Readonly<Record<string, string>> = {
  G: "green",
  R: "red",
  Y: "yellow",
  B: "blue",
};

const SQUARE_RE = /^[a-h][1-8]$/;

/**
 * Extract PGN command tag bodies for a given tag name (e.g. "cal", "csl",
 * "eval", "clk") in linear time. "[" is excluded inside a tag so an unclosed
 * "[%" never causes quadratic rescanning.
 */
function extractTagValues(
  comment: string | undefined | null,
  tagName: string
): string[] {
  if (!comment || !comment.includes("[%")) return [];
  const results: string[] = [];
  const lowerTag = tagName.toLowerCase();
  let pos = 0;
  while (pos < comment.length) {
    // Search original string for "[%" so Unicode length changes (e.g. "İ")
    // cannot shift tag offsets.
    const start: number = comment.indexOf("[%", pos);
    if (start < 0) break;
    const nameStart: number = start + 2;
    const afterName: number = nameStart + lowerTag.length;
    if (afterName >= comment.length) break;
    const candidate = comment.slice(nameStart, afterName);
    if (candidate.toLowerCase() !== lowerTag) {
      pos = nameStart;
      continue;
    }
    const sep = comment[afterName];
    if (sep !== " " && sep !== "\t" && sep !== "\n" && sep !== "\r") {
      pos = afterName;
      continue;
    }
    const end = comment.indexOf("]", afterName);
    const nextOpen = comment.indexOf("[", afterName);
    if (end < 0 || (nextOpen >= 0 && nextOpen < end)) {
      // Unclosed tag: advance past this "[" without rescanning past next "[".
      pos = nextOpen >= 0 ? nextOpen : afterName;
      continue;
    }
    const body = comment.slice(afterName + 1, end).trim();
    if (body) results.push(body);
    pos = end + 1;
  }
  return results;
}

/**
 * Parse [%cal ...] arrows and [%csl ...] colored squares from a PGN comment
 * into Chessground DrawShape entries. Supports G/R/Y/B color prefixes
 * (Lichess / ChessBase / SCID convention). Malformed tokens are skipped.
 */
export function parseCommentShapes(
  comment: string | undefined | null
): DrawShape[] {
  if (!comment || !comment.includes("[%")) return [];
  const shapes: DrawShape[] = [];
  const seen = new Set<string>();

  for (const body of extractTagValues(comment, "cal")) {
    for (const raw of body.split(/[,\s]+/)) {
      if (raw.length !== 5) continue;
      const brush = BRUSH_BY_CODE[raw[0].toUpperCase()];
      const orig = raw.slice(1, 3).toLowerCase();
      const dest = raw.slice(3, 5).toLowerCase();
      if (!brush || !SQUARE_RE.test(orig) || !SQUARE_RE.test(dest)) continue;
      const dedupeKey = `a:${brush}:${orig}:${dest}`;
      if (seen.has(dedupeKey)) continue;
      seen.add(dedupeKey);
      shapes.push({ orig: orig as Key, dest: dest as Key, brush });
    }
  }

  for (const body of extractTagValues(comment, "csl")) {
    for (const raw of body.split(/[,\s]+/)) {
      if (raw.length !== 3) continue;
      const brush = BRUSH_BY_CODE[raw[0].toUpperCase()];
      const orig = raw.slice(1, 3).toLowerCase();
      if (!brush || !SQUARE_RE.test(orig)) continue;
      const dedupeKey = `s:${brush}:${orig}`;
      if (seen.has(dedupeKey)) continue;
      seen.add(dedupeKey);
      shapes.push({ orig: orig as Key, brush });
    }
  }

  return shapes;
}

/**
 * Parse the first [%eval ...] tag from a PGN comment. Handles pawn decimals
 * (e.g. "0.45", "-2.10", "+1.2") and mate scores ("#3", "#-2", "M3", "-M2").
 * Scores are always from White's perspective per the PGN [%eval] standard.
 */
export function parseCommentEval(
  comment: string | undefined | null
): ParsedEval | null {
  const bodies = extractTagValues(comment, "eval");
  if (bodies.length === 0) return null;
  const raw = bodies[0].split(/[,\s]+/)[0]?.trim() ?? "";
  if (!raw) return null;

  const mateHash = /^#([+-]?\d+)$/.exec(raw);
  if (mateHash) {
    const mate = Number(mateHash[1]);
    return Number.isFinite(mate) ? { mate } : null;
  }

  const mateLetter = /^([+-]?)M(\d+)$/i.exec(raw);
  if (mateLetter) {
    const sign = mateLetter[1] === "-" ? -1 : 1;
    const dist = Number(mateLetter[2]);
    return Number.isFinite(dist) ? { mate: sign * dist } : null;
  }

  const num = /^([+-]?(?:\d+(?:\.\d*)?|\.\d+))$/.exec(raw);
  if (num) {
    const pawns = parseFloat(num[1]);
    if (!Number.isFinite(pawns)) return null;
    return { cp: Math.round(pawns * 100) };
  }

  return null;
}

/**
 * Parse the first [%clk ...] tag from a PGN comment into seconds.
 * Accepts H:MM:SS(.d), M:SS(.d), or SS(.d).
 */
export function parseCommentClock(
  comment: string | undefined | null
): number | null {
  const bodies = extractTagValues(comment, "clk");
  if (bodies.length === 0) return null;
  const raw = bodies[0].split(/[,\s]+/)[0]?.trim() ?? "";
  if (!raw) return null;

  const parts = raw.split(":");
  if (parts.length < 1 || parts.length > 3) return null;
  const INT_RE = /^\d+$/;
  const SEC_RE = /^\d+(?:\.\d+)?$/;
  const lastIdx = parts.length - 1;
  if (!SEC_RE.test(parts[lastIdx])) return null;
  for (let i = 0; i < lastIdx; i++) {
    if (!INT_RE.test(parts[i])) return null;
  }
  const nums = parts.map((p) => Number(p));
  if (nums.some((n) => !Number.isFinite(n) || n < 0)) return null;

  if (nums.length === 3) {
    const [h, m, s] = nums;
    if (m >= 60 || s >= 60) return null;
    return h * 3600 + m * 60 + s;
  }
  if (nums.length === 2) {
    const [m, s] = nums;
    if (s >= 60) return null;
    return m * 60 + s;
  }
  return nums[0];
}

/**
 * Map a parsed eval into [-1, 1] using a smooth logistic curve matching
 * BoardPane's evaluation bar, so mate and huge advantages stay readable.
 * For mate-in-0 (#0, checkmate on the board), `whiteToMove` decides who
 * was mated (true => Black delivered mate => -1, false => White won => +1).
 */
export function evalToChartValue(ev: ParsedEval, whiteToMove?: boolean): number {
  if (ev.mate !== undefined) {
    if (ev.mate === 0) {
      return whiteToMove === true ? -1 : whiteToMove === false ? 1 : 0;
    }
    return ev.mate > 0 ? 1 : -1;
  }
  const cp = Math.max(-1200, Math.min(1200, ev.cp ?? 0));
  return 2 / (1 + Math.exp(-0.0038 * cp)) - 1;
}

/**
 * Format a parsed eval for compact chart labels / tooltips.
 */
export function formatEvalLabel(ev: ParsedEval | null): string {
  if (!ev) return "—";
  if (ev.mate !== undefined) {
    return ev.mate >= 0 ? `#${ev.mate}` : `#-${Math.abs(ev.mate)}`;
  }
  const pawns = (ev.cp ?? 0) / 100;
  return `${pawns > 0 ? "+" : ""}${pawns.toFixed(2)}`;
}

/**
 * Format clock seconds as M:SS or H:MM:SS.
 */
export function formatClockLabel(seconds: number | null): string {
  if (seconds === null || !Number.isFinite(seconds) || seconds < 0) return "—";
  const total = Math.floor(seconds);
  const h = Math.floor(total / 3600);
  const m = Math.floor((total % 3600) / 60);
  const s = total % 60;
  const mm = h > 0 ? String(m).padStart(2, "0") : String(m);
  const ss = String(s).padStart(2, "0");
  return h > 0 ? `${h}:${mm}:${ss}` : `${mm}:${ss}`;
}

/**
 * Return `comment` with rendered PGN command tags ([%cal], [%csl], [%eval],
 * and [%clk]) removed for inline display, while preserving paragraph breaks.
 */
export function stripDisplayCommandTags(
  comment: string | undefined | null
): string {
  if (!comment || !comment.includes("[%")) return comment ?? "";
  // Only strip tags we visually render on the board / graph. Exclude "["
  // inside a tag body so unclosed "[%" stays linear-time.
  return comment
    .replace(/\[%(?:cal|csl|eval|clk)\s+[^\][]*\]/gi, "")
    .replace(/[ \t]{2,}/g, " ")
    .replace(/[ \t]+\n/g, "\n")
    .replace(/\n[ \t]+/g, "\n")
    .replace(/\n{3,}/g, "\n\n")
    .trim();
}

/**
 * Walk a GameTree's mainline and collect per-ply [%eval] and [%clk] values.
 */
export function extractMainlineSeries(tree: GameTree): MainlineSeries {
  const points: MainlinePoint[] = [];
  let hasEvals = false;
  let hasClocks = false;
  let maxClockSec = 0;

  const root = tree.nodes[tree.rootId];
  if (!root) return { points, hasEvals, hasClocks, maxClockSec };

  let curId: string | undefined = root.children[0];
  while (curId) {
    const node: TreeMoveNode | undefined = tree.nodes[curId];
    if (!node) break;
    const ev = parseCommentEval(node.comment);
    const clkSec = parseCommentClock(node.comment);
    if (ev) hasEvals = true;
    if (clkSec !== null) {
      hasClocks = true;
      if (clkSec > maxClockSec) maxClockSec = clkSec;
    }
    points.push({
      nodeId: node.id,
      ply: node.ply,
      san: node.san,
      isWhite: node.ply % 2 === 1,
      eval: ev,
      clkSec,
    });
    curId = node.children[0];
  }

  return { points, hasEvals, hasClocks, maxClockSec };
}
