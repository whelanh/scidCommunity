import { Chess, normalizeMove } from "chessops/chess";
import { INITIAL_FEN, makeFen, parseFen } from "chessops/fen";
import {
  parsePgn,
  startingPosition,
  type ChildNode,
  type PgnNodeData,
} from "chessops/pgn";
import { makeSan, parseSan } from "chessops/san";
import { makeSquare, makeUci, parseUci } from "chessops/util";
import { chessgroundDests } from "chessops/compat";
import type { Key } from "chessground/types";
import type { GameDetailResponse, RawMoveNode } from "../api/types";

export const START_FEN = INITIAL_FEN;

export interface TreeMoveNode {
  id: string;
  parentId: string | null;
  ply: number;
  san: string;
  uci: string;
  fen: string;
  nags: string[];
  comment: string;
  preComment?: string;
  children: string[];
  isLocal?: boolean;
}

export interface GameTree {
  rootId: string;
  nodes: Record<string, TreeMoveNode>;
  tags: Record<string, string>;
  baseId?: number;
  gameNum?: number;
  pgn: string;
}

export function createEmptyTree(startFen = START_FEN): GameTree {
  const rootId = "root";
  return {
    rootId,
    nodes: {
      [rootId]: {
        id: rootId,
        parentId: null,
        ply: 0,
        san: "",
        uci: "",
        fen: startFen,
        nags: [],
        comment: "",
        children: [],
      },
    },
    tags: {},
    pgn: "",
  };
}

export function buildGameTree(detail: GameDetailResponse): GameTree {
  const rootId = "root";
  const nodes: Record<string, TreeMoveNode> = {
    [rootId]: {
      id: rootId,
      parentId: null,
      ply: detail.initialPly || 0,
      san: "",
      uci: "",
      fen: detail.startFen || START_FEN,
      nags: [],
      comment: detail.rootComment || "",
      children: [],
    },
  };

  function insertLine(parentId: string, line: RawMoveNode[]) {
    let curParent = parentId;
    for (const raw of line) {
      const id = `n_${raw.id}`;
      const node: TreeMoveNode = {
        id,
        parentId: curParent,
        ply: raw.ply,
        san: raw.san,
        uci: raw.uci,
        fen: raw.fen,
        nags: (raw.nags || []).map(glyphForNagToken),
        comment: raw.comment || "",
        preComment: raw.preComment,
        children: [],
      };
      nodes[id] = node;
      nodes[curParent].children.push(id);

      // Alternative variations share curParent (they replace this move)
      if (raw.variations && raw.variations.length > 0) {
        for (const varLine of raw.variations) {
          insertLine(curParent, varLine);
        }
      }
      curParent = id;
    }
  }

  insertLine(rootId, detail.moves || []);

  return {
    rootId,
    nodes,
    tags: detail.tags || {},
    baseId: detail.baseId,
    gameNum: detail.gameNum,
    pgn: detail.pgn || "",
  };
}

export function playUciMove(
  tree: GameTree,
  currentNodeId: string,
  uci: string
): { tree: GameTree; nextNodeId: string } | null {
  const cur = tree.nodes[currentNodeId];
  if (!cur) return null;

  // Reuse existing child if move already exists at this branch
  const existingId = cur.children.find((cid) => tree.nodes[cid]?.uci === uci);
  if (existingId) {
    return { tree, nextNodeId: existingId };
  }

  const setup = parseFen(cur.fen);
  if (setup.isErr) return null;
  const pos = Chess.fromSetup(setup.value);
  if (pos.isErr) return null;

  const move = parseUci(uci);
  if (!move || !pos.value.isLegal(move)) return null;

  // Match castling in chessops' canonical form so e1g1 matches an imported e1h1 child.
  const canonicalUci = makeUci(normalizeMove(pos.value, move));
  const equivalentId = cur.children.find((cid) => {
    const childUci = tree.nodes[cid]?.uci;
    const childMove = childUci ? parseUci(childUci) : undefined;
    return (
      Boolean(childMove) &&
      makeUci(normalizeMove(pos.value, childMove!)) === canonicalUci
    );
  });
  if (equivalentId) {
    return { tree, nextNodeId: equivalentId };
  }

  const san = makeSan(pos.value, move);
  pos.value.play(move);
  const nextFen = makeFen(pos.value.toSetup());

  const newId = `local_${Date.now()}_${Math.random().toString(36).slice(2, 7)}`;
  const nextNode: TreeMoveNode = {
    id: newId,
    parentId: currentNodeId,
    ply: cur.ply + 1,
    san,
    uci,
    fen: nextFen,
    nags: [],
    comment: "",
    children: [],
    isLocal: true,
  };

  const updatedParent: TreeMoveNode = {
    ...cur,
    children: [...cur.children, newId],
  };

  return {
    tree: {
      ...tree,
      nodes: {
        ...tree.nodes,
        [currentNodeId]: updatedParent,
        [newId]: nextNode,
      },
    },
    nextNodeId: newId,
  };
}

export function playUciMoves(
  tree: GameTree,
  currentNodeId: string,
  ucis: string[]
): { tree: GameTree; nextNodeId: string } | null {
  let curTree = tree;
  let curId = currentNodeId;
  let played = 0;
  for (const uci of ucis) {
    const res = playUciMove(curTree, curId, uci);
    if (!res) break;
    curTree = res.tree;
    curId = res.nextNodeId;
    played++;
  }
  return played > 0 ? { tree: curTree, nextNodeId: curId } : null;
}

const NAG_GLYPHS: Record<number, string> = {
  1: "!",
  2: "?",
  3: "!!",
  4: "??",
  5: "!?",
  6: "?!",
  8: "□",
  10: "=",
  13: "∞",
  14: "⩲",
  15: "⩱",
  16: "±",
  17: "∓",
  18: "+-",
  19: "-+",
  20: "+--",
  21: "--+",
  201: "D", // Scid diagram marker
};

export const QUICK_MOVE_NAGS = ["!", "?", "!!", "??", "!?", "?!"] as const;
export const QUICK_EVAL_NAGS = ["=", "⩲", "⩱", "±", "∓", "+-", "-+", "∞"] as const;

const GLYPH_TO_NAG_CODE: Record<string, number> = Object.fromEntries(
  Object.entries(NAG_GLYPHS).map(([k, v]) => [v, Number(k)])
);

function nagToPgnToken(nag: string): string {
  const trimmed = nag.trim();
  if (!trimmed) return "";
  if (/^\$\d+$/.test(trimmed)) return trimmed;
  const code = GLYPH_TO_NAG_CODE[trimmed];
  return code !== undefined ? `$${code}` : "";
}

// The server reports NAGs outside $1..$6 as plain "$N" tokens (so saved PGN
// stays valid). Show the glyph where we have one; unknown codes stay "$N".
function glyphForNagToken(token: string): string {
  const m = /^\$(\d+)$/.exec(token);
  return m ? (NAG_GLYPHS[Number(m[1])] ?? token) : token;
}

function formatNags(nags?: number[]): string[] {
  if (!nags || nags.length === 0) return [];
  return nags.map((n) => NAG_GLYPHS[n] ?? `$${n}`);
}

function initialPlyFromFen(fen: string): number {
  const parts = fen.trim().split(/\s+/);
  const turn = parts[1] === "b" ? 1 : 0;
  const fullmove = Math.max(1, parseInt(parts[5] || "1", 10) || 1);
  return (fullmove - 1) * 2 + turn;
}

export function createTreeFromFen(
  fenInput: string
): { tree: GameTree } | { error: string } {
  const trimmed = fenInput.trim();
  if (!trimmed) return { error: "Please enter a FEN string." };
  const setup = parseFen(trimmed);
  if (setup.isErr) {
    return { error: `Invalid FEN: ${setup.error.message}` };
  }
  const pos = Chess.fromSetup(setup.value);
  if (pos.isErr) {
    return { error: `Illegal chess position: ${pos.error.message}` };
  }
  const normalizedFen = makeFen(pos.value.toSetup());
  const rootId = "root";
  return {
    tree: {
      rootId,
      nodes: {
        [rootId]: {
          id: rootId,
          parentId: null,
          ply: initialPlyFromFen(normalizedFen),
          san: "",
          uci: "",
          fen: normalizedFen,
          nags: [],
          comment: "",
          children: [],
        },
      },
      tags: normalizedFen === START_FEN ? {} : { SetUp: "1", FEN: normalizedFen },
      pgn: "",
    },
  };
}

export function createTreeFromPgn(
  pgnInput: string
): { tree: GameTree } | { error: string } {
  const trimmed = pgnInput.trim();
  if (!trimmed) return { error: "Please paste a PGN game." };

  const games = parsePgn(trimmed);
  if (games.length === 0) {
    return { error: "Could not parse any PGN game from the input." };
  }
  const game = games[0];
  const startRes = startingPosition(game.headers);
  if (startRes.isErr) {
    return { error: `Invalid starting position in PGN: ${startRes.error.message}` };
  }

  const startPos = startRes.value;
  const startFen = makeFen(startPos.toSetup());
  const rootId = "root";
  const nodes: Record<string, TreeMoveNode> = {
    [rootId]: {
      id: rootId,
      parentId: null,
      ply: initialPlyFromFen(startFen),
      san: "",
      uci: "",
      fen: startFen,
      nags: [],
      comment: (game.comments ?? []).join(" ").trim(),
      children: [],
    },
  };

  let seq = 1;
  let totalMoves = 0;
  let illegalError: string | null = null;

  function walkChildren(
    parentId: string,
    parentPos: Chess,
    children: ChildNode<PgnNodeData>[]
  ) {
    for (const child of children) {
      if (illegalError) return;
      const posCopy = parentPos.clone();
      const move = parseSan(posCopy, child.data.san);
      if (!move) {
        const parentNode = nodes[parentId];
        const moveNum = Math.floor((parentNode.ply + 2) / 2);
        illegalError = `Illegal move "${child.data.san}" in PGN (move ${moveNum}).`;
        return;
      }
      const san = makeSan(posCopy, move);
      const uci = makeUci(move);
      posCopy.play(move);
      const nextFen = makeFen(posCopy.toSetup());

      const id = `pgn_${seq++}`;
      const parentNode = nodes[parentId];
      nodes[id] = {
        id,
        parentId,
        ply: parentNode.ply + 1,
        san,
        uci,
        fen: nextFen,
        nags: formatNags(child.data.nags),
        comment: (child.data.comments ?? []).join(" ").trim(),
        preComment: (child.data.startingComments ?? []).join(" ").trim() || undefined,
        children: [],
      };
      parentNode.children.push(id);
      totalMoves++;

      if (child.children.length > 0) {
        walkChildren(id, posCopy, child.children);
      }
    }
  }

  if (game.moves.children.length > 0) {
    walkChildren(rootId, startPos as Chess, game.moves.children);
  }
  if (illegalError) {
    return { error: illegalError };
  }

  const tags: Record<string, string> = {};
  for (const [k, v] of game.headers.entries()) {
    tags[k] = v;
  }

  if (totalMoves === 0 && Object.keys(tags).length === 0) {
    return {
      error: "No valid moves or PGN headers found. Check the PGN syntax (or use Paste FEN).",
    };
  }

  return {
    tree: {
      rootId,
      nodes,
      tags,
      pgn: trimmed,
    },
  };
}

export function legalDestsForFen(fen: string): {
  dests: Map<Key, Key[]>;
  turnColor: "white" | "black";
  inCheck: boolean;
  kingSquare?: Key;
} {
  const setup = parseFen(fen);
  if (setup.isErr) {
    return { dests: new Map(), turnColor: "white", inCheck: false };
  }
  const pos = Chess.fromSetup(setup.value);
  if (pos.isErr) {
    return { dests: new Map(), turnColor: "white", inCheck: false };
  }
  const chess = pos.value;
  const dests = chessgroundDests(chess);
  const inCheck = chess.isCheck();
  const kSq = chess.board.kingOf(chess.turn);
  return {
    dests,
    turnColor: chess.turn,
    inCheck,
    kingSquare: kSq !== undefined ? (makeSquare(kSq) as Key) : undefined,
  };
}

export function uciToKeys(uci: string): [Key, Key] | undefined {
  if (!uci || uci.length < 4 || uci === "0000") return undefined;
  return [uci.slice(0, 2) as Key, uci.slice(2, 4) as Key];
}

export function getEndOfLine(tree: GameTree, startId: string): string {
  let id = startId;
  while (tree.nodes[id]?.children.length) {
    id = tree.nodes[id].children[0];
  }
  return id;
}

export function switchSiblingVariation(
  tree: GameTree,
  currentNodeId: string,
  delta: number
): string | null {
  const node = tree.nodes[currentNodeId];
  if (!node || !node.parentId) return null;
  const parent = tree.nodes[node.parentId];
  if (!parent || parent.children.length <= 1) return null;
  const idx = parent.children.indexOf(currentNodeId);
  if (idx === -1) return null;
  const nextIdx = (idx + delta + parent.children.length) % parent.children.length;
  return parent.children[nextIdx];
}

export function findNodeAtMainlinePly(tree: GameTree, targetPly: number): string {
  let id = tree.rootId;
  while (id) {
    const node = tree.nodes[id];
    if (!node || node.ply >= targetPly || node.children.length === 0) break;
    id = node.children[0];
  }
  return id;
}

export function setNodeComment(
  tree: GameTree,
  nodeId: string,
  comment: string
): GameTree {
  const node = tree.nodes[nodeId];
  if (!node) return tree;
  const next: GameTree = {
    ...tree,
    nodes: {
      ...tree.nodes,
      [nodeId]: { ...node, comment },
    },
  };
  return { ...next, pgn: serializeTreeToPgn(next) };
}

export function toggleNodeNag(
  tree: GameTree,
  nodeId: string,
  glyph: string
): GameTree {
  const node = tree.nodes[nodeId];
  if (!node || nodeId === tree.rootId) return tree;
  const moveSet = new Set<string>(QUICK_MOVE_NAGS);
  const evalSet = new Set<string>(QUICK_EVAL_NAGS);
  const has = node.nags.includes(glyph);
  let nextNags: string[];
  if (has) {
    nextNags = node.nags.filter((n) => n !== glyph);
  } else if (moveSet.has(glyph)) {
    nextNags = [glyph, ...node.nags.filter((n) => !moveSet.has(n))];
  } else if (evalSet.has(glyph)) {
    nextNags = [...node.nags.filter((n) => !evalSet.has(n)), glyph];
  } else {
    nextNags = [...node.nags, glyph];
  }
  const next: GameTree = {
    ...tree,
    nodes: {
      ...tree.nodes,
      [nodeId]: { ...node, nags: nextNags },
    },
  };
  return { ...next, pgn: serializeTreeToPgn(next) };
}

export function canPromoteVariation(tree: GameTree, nodeId: string): boolean {
  let cur: TreeMoveNode | undefined = tree.nodes[nodeId];
  while (cur && cur.parentId) {
    const parent: TreeMoveNode | undefined = tree.nodes[cur.parentId];
    if (!parent) break;
    if (parent.children.indexOf(cur.id) > 0) return true;
    cur = parent;
  }
  return false;
}

export function promoteVariation(tree: GameTree, nodeId: string): GameTree {
  let cur: TreeMoveNode | undefined = tree.nodes[nodeId];
  while (cur && cur.parentId) {
    const parent: TreeMoveNode | undefined = tree.nodes[cur.parentId];
    if (!parent) break;
    const idx = parent.children.indexOf(cur.id);
    if (idx > 0) {
      const nextChildren = [...parent.children];
      nextChildren.splice(idx, 1);
      nextChildren.unshift(cur.id);
      const next: GameTree = {
        ...tree,
        nodes: {
          ...tree.nodes,
          [parent.id]: { ...parent, children: nextChildren },
        },
      };
      return { ...next, pgn: serializeTreeToPgn(next) };
    }
    cur = parent;
  }
  return tree;
}

function collectSubtreeIds(
  nodes: Record<string, TreeMoveNode>,
  startId: string,
  out: Set<string>
) {
  out.add(startId);
  const node = nodes[startId];
  if (!node) return;
  for (const cid of node.children) {
    collectSubtreeIds(nodes, cid, out);
  }
}

export function deleteFromNode(
  tree: GameTree,
  nodeId: string
): { tree: GameTree; nextNodeId: string } {
  if (nodeId === tree.rootId) {
    return { tree: truncateAfterNode(tree, tree.rootId), nextNodeId: tree.rootId };
  }
  const node = tree.nodes[nodeId];
  if (!node || !node.parentId) return { tree, nextNodeId: nodeId };
  const parent = tree.nodes[node.parentId];
  if (!parent) return { tree, nextNodeId: tree.rootId };

  const toRemove = new Set<string>();
  collectSubtreeIds(tree.nodes, nodeId, toRemove);
  const nextNodes: Record<string, TreeMoveNode> = {};
  for (const [k, v] of Object.entries(tree.nodes)) {
    if (!toRemove.has(k)) nextNodes[k] = v;
  }
  nextNodes[parent.id] = {
    ...parent,
    children: parent.children.filter((cid) => cid !== nodeId),
  };
  const next: GameTree = { ...tree, nodes: nextNodes };
  return {
    tree: { ...next, pgn: serializeTreeToPgn(next) },
    nextNodeId: parent.id,
  };
}

export function truncateAfterNode(tree: GameTree, nodeId: string): GameTree {
  const node = tree.nodes[nodeId];
  if (!node || node.children.length === 0) return tree;
  const toRemove = new Set<string>();
  for (const cid of node.children) {
    collectSubtreeIds(tree.nodes, cid, toRemove);
  }
  const nextNodes: Record<string, TreeMoveNode> = {};
  for (const [k, v] of Object.entries(tree.nodes)) {
    if (!toRemove.has(k)) nextNodes[k] = v;
  }
  nextNodes[nodeId] = { ...node, children: [] };
  const next: GameTree = { ...tree, nodes: nextNodes };
  return { ...next, pgn: serializeTreeToPgn(next) };
}

export function updateGameTags(
  tree: GameTree,
  tags: Record<string, string>
): GameTree {
  const cleaned: Record<string, string> = {};
  for (const [k, v] of Object.entries(tags)) {
    const trimmed = v.trim();
    if (trimmed) cleaned[k] = trimmed;
  }
  const next: GameTree = { ...tree, tags: cleaned };
  return { ...next, pgn: serializeTreeToPgn(next) };
}

function escapePgnTagValue(val: string): string {
  return val.replace(/\\/g, "\\\\").replace(/"/g, '\\"');
}

function sanitizeComment(c: string): string {
  return c.replace(/\}/g, ")").replace(/\{/g, "(").trim();
}

export function serializeTreeToPgn(tree: GameTree): string {
  const root = tree.nodes[tree.rootId];
  const startFen = root?.fen || START_FEN;
  const tags: Record<string, string> = { ...tree.tags };

  const rosterKeys = [
    "Event",
    "Site",
    "Date",
    "Round",
    "White",
    "Black",
    "Result",
  ] as const;
  const defaults: Record<string, string> = {
    Event: "?",
    Site: "?",
    Date: "????.??.??",
    Round: "?",
    White: "?",
    Black: "?",
    Result: "*",
  };

  if (startFen !== START_FEN) {
    tags.SetUp = "1";
    tags.FEN = startFen;
  } else {
    delete tags.SetUp;
    delete tags.FEN;
  }

  const headerLines: string[] = [];
  const emitted = new Set<string>();
  for (const k of rosterKeys) {
    const val = (tags[k] || defaults[k]).trim() || defaults[k];
    headerLines.push(`[${k} "${escapePgnTagValue(val)}"]`);
    emitted.add(k);
  }
  for (const [k, v] of Object.entries(tags)) {
    if (emitted.has(k) || !v.trim()) continue;
    headerLines.push(`[${k} "${escapePgnTagValue(v.trim())}"]`);
  }

  const tokens: string[] = [];
  const rootComment = sanitizeComment(root?.comment || "");
  if (rootComment) tokens.push(`{${rootComment}}`);

  function emitLine(startId: string) {
    let curId: string | undefined = startId;
    let forceDots = true;
    while (curId) {
      const node: TreeMoveNode | undefined = tree.nodes[curId];
      if (!node) break;
      const parent = node.parentId ? tree.nodes[node.parentId] : null;
      const pre = sanitizeComment(node.preComment || "");
      if (pre) tokens.push(`{${pre}}`);

      const fullMove = Math.floor((node.ply + 1) / 2);
      const isWhite = node.ply % 2 === 1;
      if (isWhite) {
        tokens.push(`${fullMove}.`);
      } else if (forceDots) {
        tokens.push(`${fullMove}...`);
      }
      tokens.push(node.san);

      for (const nag of node.nags) {
        const tok = nagToPgnToken(nag);
        if (tok) tokens.push(tok);
      }

      const comment = sanitizeComment(node.comment || "");
      if (comment) tokens.push(`{${comment}}`);

      if (parent && parent.children[0] === node.id && parent.children.length > 1) {
        for (let i = 1; i < parent.children.length; i++) {
          tokens.push("(");
          emitLine(parent.children[i]);
          tokens.push(")");
        }
        forceDots = true;
      } else {
        forceDots = Boolean(comment);
      }

      curId = node.children[0];
    }
  }

  if (root && root.children.length > 0) {
    emitLine(root.children[0]);
  }

  const resultVal = (tags.Result || "*").trim() || "*";
  tokens.push(resultVal);

  // Join tokens cleanly without extra spaces inside parens
  let moveText = "";
  for (const tok of tokens) {
    if (!moveText) {
      moveText = tok;
    } else if (tok === ")" || moveText.endsWith("(")) {
      moveText += tok;
    } else {
      moveText += " " + tok;
    }
  }

  return `${headerLines.join("\n")}\n\n${moveText}\n`;
}
