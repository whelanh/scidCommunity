import type { GameRow } from "../api/types";

export type GameListColumnId =
  | "gameNum"
  | "white"
  | "whiteElo"
  | "black"
  | "blackElo"
  | "avgElo"
  | "result"
  | "date"
  | "year"
  | "eco"
  | "plyCount"
  | "event"
  | "round"
  | "site"
  | "eventDate"
  | "flags"
  | "comments"
  | "variations"
  | "nags"
  | "endMaterial"
  | "customStart"
  | "deleted"
  | "rating";

export interface GameListColumnDef {
  id: GameListColumnId;
  /** Short header label shown in the table */
  label: string;
  /** Descriptive label shown in the Columns picker */
  fullLabel: string;
  /** SCID SortCache field code (omit if column is not sortable in SortCache) */
  sortCode?: string;
  defaultDir?: "+" | "-";
  /** CSS grid track size */
  track: string;
  /** Minimum track width in px used to prevent columns from collapsing */
  minPx: number;
  /** Render in monospace tabular-nums */
  mono?: boolean;
  /** Optional tone class for semantic styling */
  tone?: "muted" | "accent" | "warn";
  /** Extract display text from a GameRow */
  text: (row: GameRow) => string;
  /** Optional tooltip text (defaults to display text when set) */
  tooltip?: (row: GameRow) => string | undefined;
}

function formatDateOrEmpty(val: string | undefined): string {
  if (!val || val === "????.??.??") return "";
  return val;
}

function formatFlagsCell(row: GameRow): string {
  const parts: string[] = [];
  if (row.flags) parts.push(row.flags);
  if (row.comments > 0) parts.push("C");
  if (row.variations > 0) parts.push("V");
  return parts.join(" ");
}

export const GAMELIST_COLUMNS: readonly GameListColumnDef[] = [
  {
    id: "gameNum",
    label: "#",
    fullLabel: "Game Number",
    sortCode: "N",
    defaultDir: "+",
    track: "68px",
    minPx: 68,
    mono: true,
    tone: "muted",
    text: (r) => String(r.gameNum),
  },
  {
    id: "white",
    label: "White",
    fullLabel: "White Player",
    sortCode: "w",
    defaultDir: "+",
    track: "minmax(120px, 1.35fr)",
    minPx: 120,
    text: (r) => r.white,
    tooltip: (r) => r.white,
  },
  {
    id: "whiteElo",
    label: "W.Elo",
    fullLabel: "White Elo",
    sortCode: "W",
    defaultDir: "-",
    track: "54px",
    minPx: 54,
    mono: true,
    text: (r) => (r.whiteElo ? String(r.whiteElo) : ""),
  },
  {
    id: "black",
    label: "Black",
    fullLabel: "Black Player",
    sortCode: "b",
    defaultDir: "+",
    track: "minmax(120px, 1.35fr)",
    minPx: 120,
    text: (r) => r.black,
    tooltip: (r) => r.black,
  },
  {
    id: "blackElo",
    label: "B.Elo",
    fullLabel: "Black Elo",
    sortCode: "B",
    defaultDir: "-",
    track: "54px",
    minPx: 54,
    mono: true,
    text: (r) => (r.blackElo ? String(r.blackElo) : ""),
  },
  {
    id: "avgElo",
    label: "Avg.Elo",
    fullLabel: "Average Elo",
    sortCode: "R",
    defaultDir: "-",
    track: "60px",
    minPx: 60,
    mono: true,
    text: (r) => {
      const avg =
        r.avgElo !== undefined
          ? r.avgElo
          : r.whiteElo > 0 && r.blackElo > 0
            ? Math.floor((r.whiteElo + r.blackElo) / 2)
            : 0;
      return avg > 0 ? String(avg) : "";
    },
  },
  {
    id: "result",
    label: "Res",
    fullLabel: "Result",
    sortCode: "r",
    defaultDir: "-",
    track: "64px",
    minPx: 64,
    mono: true,
    text: (r) => r.result,
  },
  {
    id: "date",
    label: "Date",
    fullLabel: "Date",
    sortCode: "d",
    defaultDir: "-",
    track: "88px",
    minPx: 88,
    mono: true,
    text: (r) => r.date,
  },
  {
    id: "year",
    label: "Year",
    fullLabel: "Year",
    sortCode: "y",
    defaultDir: "-",
    track: "52px",
    minPx: 52,
    mono: true,
    text: (r) => {
      const y = r.year ?? (parseInt(r.date.slice(0, 4), 10) || 0);
      return y > 0 ? String(y) : "";
    },
  },
  {
    id: "eco",
    label: "ECO",
    fullLabel: "ECO Code",
    sortCode: "o",
    defaultDir: "+",
    track: "50px",
    minPx: 50,
    mono: true,
    tone: "accent",
    text: (r) => r.eco,
  },
  {
    id: "plyCount",
    label: "Moves",
    fullLabel: "Length (Moves)",
    sortCode: "m",
    defaultDir: "-",
    track: "54px",
    minPx: 54,
    mono: true,
    text: (r) => String(Math.ceil(r.plyCount / 2)),
  },
  {
    id: "event",
    label: "Event",
    fullLabel: "Event",
    sortCode: "e",
    defaultDir: "+",
    track: "minmax(110px, 1.2fr)",
    minPx: 110,
    text: (r) => r.event,
    tooltip: (r) => r.event,
  },
  {
    id: "round",
    label: "Round",
    fullLabel: "Round",
    sortCode: "n",
    defaultDir: "+",
    track: "minmax(68px, 0.7fr)",
    minPx: 68,
    text: (r) => r.round,
    tooltip: (r) => r.round,
  },
  {
    id: "site",
    label: "Site",
    fullLabel: "Site",
    sortCode: "s",
    defaultDir: "+",
    track: "minmax(100px, 1fr)",
    minPx: 100,
    text: (r) => r.site,
    tooltip: (r) => r.site,
  },
  {
    id: "eventDate",
    label: "Ev.Date",
    fullLabel: "Event Date",
    sortCode: "E",
    defaultDir: "-",
    track: "88px",
    minPx: 88,
    mono: true,
    text: (r) => formatDateOrEmpty(r.eventDate),
  },
  {
    id: "flags",
    label: "Flags",
    fullLabel: "Flags",
    track: "58px",
    minPx: 58,
    mono: true,
    tone: "warn",
    text: formatFlagsCell,
    tooltip: (r) => formatFlagsCell(r) || undefined,
  },
  {
    id: "comments",
    label: "Com",
    fullLabel: "Comments Count",
    sortCode: "C",
    defaultDir: "-",
    track: "48px",
    minPx: 48,
    mono: true,
    text: (r) => (r.comments > 0 ? String(r.comments) : ""),
  },
  {
    id: "variations",
    label: "Vars",
    fullLabel: "Variations Count",
    sortCode: "V",
    defaultDir: "-",
    track: "48px",
    minPx: 48,
    mono: true,
    text: (r) => (r.variations > 0 ? String(r.variations) : ""),
  },
  {
    id: "nags",
    label: "NAGs",
    fullLabel: "Annotations (NAGs)",
    sortCode: "A",
    defaultDir: "-",
    track: "50px",
    minPx: 50,
    mono: true,
    text: (r) => (r.nags > 0 ? String(r.nags) : ""),
  },
  {
    id: "endMaterial",
    label: "End Mat",
    fullLabel: "End Material",
    track: "74px",
    minPx: 74,
    mono: true,
    text: (r) => r.endMaterial || "",
    tooltip: (r) => r.endMaterial || undefined,
  },
  {
    id: "customStart",
    label: "Start",
    fullLabel: "Custom Start Position",
    track: "48px",
    minPx: 48,
    mono: true,
    text: (r) => (r.customStart ? "S" : ""),
    tooltip: (r) => (r.customStart ? "Custom starting FEN" : undefined),
  },
  {
    id: "deleted",
    label: "Del",
    fullLabel: "Deleted Flag",
    sortCode: "D",
    defaultDir: "-",
    track: "42px",
    minPx: 42,
    mono: true,
    tone: "warn",
    text: (r) => (r.deleted ? "D" : ""),
  },
  {
    id: "rating",
    label: "Rating",
    fullLabel: "Game Rating",
    sortCode: "i",
    defaultDir: "-",
    track: "54px",
    minPx: 54,
    mono: true,
    text: (r) => (r.rating ? String(r.rating) : ""),
  },
] as const;

export const GAMELIST_COLUMN_MAP: Record<GameListColumnId, GameListColumnDef> =
  Object.fromEntries(
    GAMELIST_COLUMNS.map((c) => [c.id, c])
  ) as Record<GameListColumnId, GameListColumnDef>;

export const ALL_COLUMN_IDS: readonly GameListColumnId[] = GAMELIST_COLUMNS.map(
  (c) => c.id
);

export type ColumnPresetId = "default" | "compact" | "openings" | "full";

export interface ColumnPreset {
  id: ColumnPresetId;
  label: string;
  description: string;
  visible: readonly GameListColumnId[];
}

export const DEFAULT_VISIBLE_COLUMNS: readonly GameListColumnId[] = [
  "gameNum",
  "white",
  "whiteElo",
  "black",
  "blackElo",
  "result",
  "date",
  "eco",
  "plyCount",
  "event",
  "round",
  "flags",
];

export const GAMELIST_COLUMN_PRESETS: readonly ColumnPreset[] = [
  {
    id: "default",
    label: "Default",
    description: "Standard players, ratings, result, date, ECO, event, round, flags",
    visible: DEFAULT_VISIBLE_COLUMNS,
  },
  {
    id: "compact",
    label: "Compact",
    description: "Narrow view: #, players, result, date, ECO, round",
    visible: ["gameNum", "white", "black", "result", "date", "eco", "round"],
  },
  {
    id: "openings",
    label: "Openings",
    description: "ECO and Round up front for repertoire & opening databases",
    visible: [
      "gameNum",
      "eco",
      "round",
      "white",
      "black",
      "result",
      "plyCount",
      "date",
      "event",
    ],
  },
  {
    id: "full",
    label: "Full",
    description: "All available SCID index columns",
    visible: ALL_COLUMN_IDS,
  },
];

export interface GameListColumnsState {
  /** All known columns in display/picker order */
  order: GameListColumnId[];
  /** Currently visible column IDs (subset of order) */
  visible: GameListColumnId[];
}

export const GAMELIST_COLUMNS_STORAGE_KEY = "scid-web-gamelist-columns-v1";

function isColumnId(val: unknown): val is GameListColumnId {
  return typeof val === "string" && Object.prototype.hasOwnProperty.call(GAMELIST_COLUMN_MAP, val);
}

export function createColumnsStateFromVisible(
  visibleIds: readonly GameListColumnId[]
): GameListColumnsState {
  const validVisible: GameListColumnId[] = [];
  const seen = new Set<GameListColumnId>();
  for (const id of visibleIds) {
    if (isColumnId(id) && !seen.has(id)) {
      seen.add(id);
      validVisible.push(id);
    }
  }
  const rest = ALL_COLUMN_IDS.filter((id) => !seen.has(id));
  return {
    order: [...validVisible, ...rest],
    visible:
      validVisible.length > 0 ? validVisible : [...DEFAULT_VISIBLE_COLUMNS],
  };
}

export function createDefaultColumnsState(): GameListColumnsState {
  return {
    order: [...ALL_COLUMN_IDS],
    visible: [...DEFAULT_VISIBLE_COLUMNS],
  };
}

export function applyColumnPreset(presetId: ColumnPresetId): GameListColumnsState {
  if (presetId === "default") return createDefaultColumnsState();
  const preset = GAMELIST_COLUMN_PRESETS.find((p) => p.id === presetId);
  if (!preset) return createDefaultColumnsState();
  return createColumnsStateFromVisible(preset.visible);
}

export function loadGameListColumns(): GameListColumnsState {
  try {
    const raw = localStorage.getItem(GAMELIST_COLUMNS_STORAGE_KEY);
    if (!raw) return createDefaultColumnsState();
    const parsed = JSON.parse(raw) as Partial<GameListColumnsState>;
    if (!Array.isArray(parsed.order) || !Array.isArray(parsed.visible)) {
      return createDefaultColumnsState();
    }

    const order: GameListColumnId[] = [];
    const seenOrder = new Set<GameListColumnId>();
    for (const id of parsed.order) {
      if (isColumnId(id) && !seenOrder.has(id)) {
        seenOrder.add(id);
        order.push(id);
      }
    }
    // Append any newly added columns from future releases
    for (const id of ALL_COLUMN_IDS) {
      if (!seenOrder.has(id)) {
        seenOrder.add(id);
        order.push(id);
      }
    }

    const visibleSet = new Set<GameListColumnId>();
    for (const id of parsed.visible) {
      if (isColumnId(id)) visibleSet.add(id);
    }
    const visible = order.filter((id) => visibleSet.has(id));
    if (visible.length === 0) {
      return createDefaultColumnsState();
    }
    return { order, visible };
  } catch {
    return createDefaultColumnsState();
  }
}

export function saveGameListColumns(state: GameListColumnsState): void {
  try {
    localStorage.setItem(GAMELIST_COLUMNS_STORAGE_KEY, JSON.stringify(state));
  } catch {
    // ignore storage quota / privacy mode errors
  }
}

export function getVisibleColumns(
  state: GameListColumnsState
): GameListColumnDef[] {
  const visibleSet = new Set(state.visible);
  return state.order
    .filter((id) => visibleSet.has(id))
    .map((id) => GAMELIST_COLUMN_MAP[id]);
}

export function toggleColumnVisibility(
  state: GameListColumnsState,
  id: GameListColumnId
): GameListColumnsState {
  const visibleSet = new Set(state.visible);
  if (visibleSet.has(id)) {
    if (visibleSet.size <= 1) return state; // always keep at least one column
    visibleSet.delete(id);
  } else {
    visibleSet.add(id);
  }
  return {
    order: state.order,
    visible: state.order.filter((cid) => visibleSet.has(cid)),
  };
}

export function moveColumn(
  state: GameListColumnsState,
  sourceId: GameListColumnId,
  targetId: GameListColumnId
): GameListColumnsState {
  if (sourceId === targetId) return state;
  const fromIdx = state.order.indexOf(sourceId);
  const toIdx = state.order.indexOf(targetId);
  if (fromIdx < 0 || toIdx < 0) return state;

  const nextOrder = [...state.order];
  const [moved] = nextOrder.splice(fromIdx, 1);
  nextOrder.splice(toIdx, 0, moved);

  const visibleSet = new Set(state.visible);
  return {
    order: nextOrder,
    visible: nextOrder.filter((cid) => visibleSet.has(cid)),
  };
}

export function moveColumnByOffset(
  state: GameListColumnsState,
  id: GameListColumnId,
  delta: -1 | 1
): GameListColumnsState {
  const idx = state.order.indexOf(id);
  if (idx < 0) return state;
  const targetIdx = idx + delta;
  if (targetIdx < 0 || targetIdx >= state.order.length) return state;
  return moveColumn(state, id, state.order[targetIdx]);
}

export function buildGridTemplate(
  cols: readonly GameListColumnDef[],
  scale = 1
): string {
  if (scale === 1) {
    return cols.map((c) => c.track).join(" ");
  }
  return cols
    .map((c) =>
      c.track.replace(
        /(\d+(?:\.\d+)?)px/g,
        (_, n: string) => `${Math.round(Number(n) * scale)}px`
      )
    )
    .join(" ");
}

export function computeMinTableWidth(
  cols: readonly GameListColumnDef[],
  scale = 1
): number {
  // 16px horizontal padding plus 18px reserved for the body's stable
  // scrollbar gutter so the last column is never clipped on narrow panes
  return cols.reduce((sum, c) => sum + Math.round(c.minPx * scale), 16 + 18);
}
