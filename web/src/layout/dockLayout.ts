export type PaneId = "board" | "engine" | "notation" | "explorer" | "gamelist";

export const ALL_PANES: readonly PaneId[] = [
  "board",
  "engine",
  "notation",
  "explorer",
  "gamelist",
] as const;

export const PANE_LABELS: Record<PaneId, string> = {
  board: "Board",
  engine: "Engine",
  notation: "Notation",
  explorer: "Explorer",
  gamelist: "Games",
};

export type SplitDirection = "row" | "column";
export type DropZone = "top" | "bottom" | "left" | "right" | "center";

export interface LeafNode {
  type: "leaf";
  id: PaneId;
}

export interface SplitNode {
  type: "split";
  id: string;
  direction: SplitDirection;
  sizes: number[];
  children: DockNode[];
}

export type DockNode = LeafNode | SplitNode;

export type LayoutPresetId = "classic" | "analysis" | "study" | "wide-board";

export interface LayoutPreset {
  id: LayoutPresetId;
  label: string;
  description: string;
  create: () => DockNode;
}

export const LAYOUT_STORAGE_KEY = "scid-web-layout-v1";

let nextSplitSeq = 1;
function makeSplitId(prefix = "s"): string {
  return `${prefix}_${nextSplitSeq++}_${Math.random().toString(36).slice(2, 6)}`;
}

export const LAYOUT_PRESETS: readonly LayoutPreset[] = [
  {
    id: "classic",
    label: "Classic",
    description: "Board | Engine & Notation | Explorer, Games bottom",
    create: () => ({
      type: "split",
      id: "root_col",
      direction: "column",
      sizes: [0.71, 0.29],
      children: [
        {
          type: "split",
          id: "top_row",
          direction: "row",
          sizes: [0.37, 0.29, 0.34],
          children: [
            { type: "leaf", id: "board" },
            {
              type: "split",
              id: "center_col",
              direction: "column",
              sizes: [0.36, 0.64],
              children: [
                { type: "leaf", id: "engine" },
                { type: "leaf", id: "notation" },
              ],
            },
            { type: "leaf", id: "explorer" },
          ],
        },
        { type: "leaf", id: "gamelist" },
      ],
    }),
  },
  {
    id: "analysis",
    label: "Analysis",
    description: "Large Board | Engine & Explorer | Notation, Games bottom",
    create: () => ({
      type: "split",
      id: "root_col",
      direction: "column",
      sizes: [0.72, 0.28],
      children: [
        {
          type: "split",
          id: "top_row",
          direction: "row",
          sizes: [0.44, 0.32, 0.24],
          children: [
            { type: "leaf", id: "board" },
            {
              type: "split",
              id: "mid_col",
              direction: "column",
              sizes: [0.36, 0.64],
              children: [
                { type: "leaf", id: "engine" },
                { type: "leaf", id: "explorer" },
              ],
            },
            { type: "leaf", id: "notation" },
          ],
        },
        { type: "leaf", id: "gamelist" },
      ],
    }),
  },
  {
    id: "study",
    label: "Two-Column",
    description: "Board & Games left | Engine, Notation & Explorer right",
    create: () => ({
      type: "split",
      id: "root_row",
      direction: "row",
      sizes: [0.48, 0.52],
      children: [
        {
          type: "split",
          id: "left_col",
          direction: "column",
          sizes: [0.68, 0.32],
          children: [
            { type: "leaf", id: "board" },
            { type: "leaf", id: "gamelist" },
          ],
        },
        {
          type: "split",
          id: "right_col",
          direction: "column",
          sizes: [0.25, 0.75],
          children: [
            { type: "leaf", id: "engine" },
            {
              type: "split",
              id: "right_bot_row",
              direction: "row",
              sizes: [0.46, 0.54],
              children: [
                { type: "leaf", id: "notation" },
                { type: "leaf", id: "explorer" },
              ],
            },
          ],
        },
      ],
    }),
  },
  {
    id: "wide-board",
    label: "Full-Height Board",
    description: "Full-height Board left | Tools & Games right",
    create: () => ({
      type: "split",
      id: "root_row",
      direction: "row",
      sizes: [0.45, 0.55],
      children: [
        { type: "leaf", id: "board" },
        {
          type: "split",
          id: "right_col",
          direction: "column",
          sizes: [0.64, 0.36],
          children: [
            {
              type: "split",
              id: "right_top_row",
              direction: "row",
              sizes: [0.46, 0.54],
              children: [
                {
                  type: "split",
                  id: "tools_col",
                  direction: "column",
                  sizes: [0.38, 0.62],
                  children: [
                    { type: "leaf", id: "engine" },
                    { type: "leaf", id: "notation" },
                  ],
                },
                { type: "leaf", id: "explorer" },
              ],
            },
            { type: "leaf", id: "gamelist" },
          ],
        },
      ],
    }),
  },
];

export function createDefaultLayout(): DockNode {
  return LAYOUT_PRESETS[0].create();
}

function normalizeSizes(sizes: number[], count: number): number[] {
  if (count <= 0) return [];
  const safe = Array.from({ length: count }, (_, i) => {
    const v = sizes[i];
    return typeof v === "number" && Number.isFinite(v) && v > 0.001
      ? v
      : 1 / count;
  });
  const total = safe.reduce((acc, n) => acc + n, 0);
  if (total <= 0) return Array.from({ length: count }, () => 1 / count);
  return safe.map((n) => n / total);
}

/**
 * Unwraps 1-child splits, merges same-direction nested splits while preserving
 * exact proportional sizes, and ensures all split weights sum to 1.
 */
export function normalizeLayout(node: DockNode): DockNode {
  if (node.type === "leaf") return node;

  const normChildren: DockNode[] = [];
  const normSizes: number[] = [];
  const rawSizes = normalizeSizes(node.sizes, node.children.length);

  for (let i = 0; i < node.children.length; i++) {
    const child = normalizeLayout(node.children[i]);
    const weight = rawSizes[i];
    if (child.type === "split" && child.direction === node.direction) {
      for (let j = 0; j < child.children.length; j++) {
        normChildren.push(child.children[j]);
        normSizes.push(weight * child.sizes[j]);
      }
    } else {
      normChildren.push(child);
      normSizes.push(weight);
    }
  }

  if (normChildren.length === 1) {
    return normChildren[0];
  }

  return {
    type: "split",
    id: node.id || makeSplitId(),
    direction: node.direction,
    sizes: normalizeSizes(normSizes, normChildren.length),
    children: normChildren,
  };
}

function collectLeafIds(node: DockNode, out: PaneId[] = []): PaneId[] {
  if (node.type === "leaf") {
    out.push(node.id);
    return out;
  }
  for (const child of node.children) {
    collectLeafIds(child, out);
  }
  return out;
}

function isValidNode(value: unknown): value is DockNode {
  if (!value || typeof value !== "object") return false;
  const v = value as Record<string, unknown>;
  if (v.type === "leaf") {
    return typeof v.id === "string" && (ALL_PANES as readonly string[]).includes(v.id);
  }
  if (v.type === "split") {
    if (v.direction !== "row" && v.direction !== "column") return false;
    if (!Array.isArray(v.children) || v.children.length < 1) return false;
    if (!Array.isArray(v.sizes) || v.sizes.length !== v.children.length) return false;
    return v.children.every(isValidNode);
  }
  return false;
}

export function loadSavedLayout(): DockNode {
  try {
    const raw = localStorage.getItem(LAYOUT_STORAGE_KEY);
    if (!raw) return createDefaultLayout();
    const parsed: unknown = JSON.parse(raw);
    if (!isValidNode(parsed)) return createDefaultLayout();
    const leaves = collectLeafIds(parsed);
    const unique = new Set(leaves);
    if (leaves.length !== ALL_PANES.length || unique.size !== ALL_PANES.length) {
      return createDefaultLayout();
    }
    return normalizeLayout(parsed);
  } catch {
    return createDefaultLayout();
  }
}

export function saveLayout(root: DockNode): void {
  try {
    localStorage.setItem(LAYOUT_STORAGE_KEY, JSON.stringify(root));
  } catch {
    // ignore quota/private-mode storage errors
  }
}

/**
 * Adjusts the boundary between child `index` and `index + 1` in split `splitId`.
 */
export function resizeSplit(
  root: DockNode,
  splitId: string,
  index: number,
  nextSizesPair: [number, number]
): DockNode {
  if (root.type === "leaf") return root;
  if (root.id === splitId && index >= 0 && index + 1 < root.sizes.length) {
    const sizes = [...root.sizes];
    sizes[index] = nextSizesPair[0];
    sizes[index + 1] = nextSizesPair[1];
    return {
      ...root,
      sizes: normalizeSizes(sizes, sizes.length),
    };
  }
  let changed = false;
  const children = root.children.map((child) => {
    const next = resizeSplit(child, splitId, index, nextSizesPair);
    if (next !== child) changed = true;
    return next;
  });
  return changed ? { ...root, children } : root;
}

/**
 * Equalizes the two adjacent children at boundary `index` in split `splitId`.
 */
export function equalizeSplitBoundary(
  root: DockNode,
  splitId: string,
  index: number
): DockNode {
  if (root.type === "leaf") return root;
  if (root.id === splitId && index >= 0 && index + 1 < root.sizes.length) {
    const combined = root.sizes[index] + root.sizes[index + 1];
    return resizeSplit(root, splitId, index, [combined / 2, combined / 2]);
  }
  let changed = false;
  const children = root.children.map((child) => {
    const next = equalizeSplitBoundary(child, splitId, index);
    if (next !== child) changed = true;
    return next;
  });
  return changed ? { ...root, children } : root;
}

function swapLeaves(node: DockNode, a: PaneId, b: PaneId): DockNode {
  if (node.type === "leaf") {
    if (node.id === a) return { type: "leaf", id: b };
    if (node.id === b) return { type: "leaf", id: a };
    return node;
  }
  let changed = false;
  const children = node.children.map((child) => {
    const next = swapLeaves(child, a, b);
    if (next !== child) changed = true;
    return next;
  });
  return changed ? { ...node, children } : node;
}

function removeLeaf(node: DockNode, target: PaneId): DockNode | null {
  if (node.type === "leaf") {
    return node.id === target ? null : node;
  }
  const nextChildren: DockNode[] = [];
  const nextSizes: number[] = [];
  let changed = false;

  for (let i = 0; i < node.children.length; i++) {
    const child = node.children[i];
    const res = removeLeaf(child, target);
    if (res === null) {
      changed = true;
    } else {
      if (res !== child) changed = true;
      nextChildren.push(res);
      nextSizes.push(node.sizes[i]);
    }
  }

  if (!changed) return node;
  if (nextChildren.length === 0) return null;
  if (nextChildren.length === 1) return nextChildren[0];
  return {
    ...node,
    children: nextChildren,
    sizes: normalizeSizes(nextSizes, nextChildren.length),
  };
}

function insertRelativeToLeaf(
  node: DockNode,
  source: PaneId,
  target: PaneId,
  zone: Exclude<DropZone, "center">
): DockNode {
  const desiredDir: SplitDirection =
    zone === "left" || zone === "right" ? "row" : "column";
  const placeBefore = zone === "left" || zone === "top";

  if (node.type === "leaf") {
    if (node.id !== target) return node;
    const sourceLeaf: LeafNode = { type: "leaf", id: source };
    return {
      type: "split",
      id: makeSplitId(desiredDir === "row" ? "row" : "col"),
      direction: desiredDir,
      sizes: [0.5, 0.5],
      children: placeBefore ? [sourceLeaf, node] : [node, sourceLeaf],
    };
  }

  // If the target is a direct child and this split matches the drop axis,
  // splice directly into this split so all siblings stay cleanly aligned.
  if (node.direction === desiredDir) {
    const idx = node.children.findIndex(
      (c) => c.type === "leaf" && c.id === target
    );
    if (idx !== -1) {
      const half = node.sizes[idx] / 2;
      const nextChildren = [...node.children];
      const nextSizes = [...node.sizes];
      const sourceLeaf: LeafNode = { type: "leaf", id: source };
      nextSizes[idx] = half;
      const insertAt = placeBefore ? idx : idx + 1;
      nextChildren.splice(insertAt, 0, sourceLeaf);
      nextSizes.splice(insertAt, 0, half);
      return {
        ...node,
        children: nextChildren,
        sizes: normalizeSizes(nextSizes, nextChildren.length),
      };
    }
  }

  let changed = false;
  const children = node.children.map((child) => {
    const next = insertRelativeToLeaf(child, source, target, zone);
    if (next !== child) changed = true;
    return next;
  });
  return changed ? { ...node, children } : node;
}

/**
 * Relocates `sourceId` relative to `targetId` according to `zone`:
 * - `"center"` swaps the two panes in-place (preserving all split sizes).
 * - `"left" | "right" | "top" | "bottom"` docks `sourceId` along that edge of `targetId`.
 */
export function movePane(
  root: DockNode,
  sourceId: PaneId,
  targetId: PaneId,
  zone: DropZone
): DockNode {
  if (sourceId === targetId) return root;
  if (zone === "center") {
    return swapLeaves(root, sourceId, targetId);
  }
  const withoutSource = removeLeaf(root, sourceId);
  if (!withoutSource) return root;
  const inserted = insertRelativeToLeaf(withoutSource, sourceId, targetId, zone);
  return normalizeLayout(inserted);
}
