import {
  useEffect,
  useMemo,
  useRef,
  useState,
  type CSSProperties,
  type DragEvent,
} from "react";
import { useVirtualizer } from "@tanstack/react-virtual";
import { api } from "../api/client";
import type { GameRow } from "../api/types";
import {
  applyColumnPreset,
  buildGridTemplate,
  computeMinTableWidth,
  createDefaultColumnsState,
  GAMELIST_COLUMN_MAP,
  GAMELIST_COLUMN_PRESETS,
  getVisibleColumns,
  loadGameListColumns,
  moveColumn,
  moveColumnByOffset,
  saveGameListColumns,
  toggleColumnVisibility,
  type ColumnPresetId,
  type GameListColumnDef,
  type GameListColumnId,
  type GameListColumnsState,
} from "../layout/gameListColumns";
import { PaneDragHandle } from "./DockWorkspace";
import { NameAutocompleteInput } from "./NameAutocompleteInput";
import {
  gameListColumnScale,
  gameListRowHeight,
  type ResolvedUiScale,
} from "../layout/uiScale";

interface GameListPaneProps {
  baseId: number | null;
  filterId: string;
  filterVersion: number;
  sort: string;
  onSortChange: (nextSort: string) => void;
  onMatchedChange?: (matched: number) => void;
  selectedGameNum: number | null;
  onSelectGame: (gameNum: number, listIndex?: number) => void;
  onQuickPlayerSearch: (player: string) => void;
  onOpenHeaderSearch: () => void;
  uiScale: ResolvedUiScale;
  collapsed: boolean;
  onToggleCollapse?: () => void;
}

const PAGE_SIZE = 100;
const WINDOW_ROWS = 250_000; // Keeps CSS virtual height <= 7M px across 13M+ DBs
const COL_DRAG_MIME = "application/x-scid-gamelist-col";

function toneStyle(tone?: GameListColumnDef["tone"]): CSSProperties | undefined {
  if (tone === "muted") return { color: "var(--text-muted)" };
  if (tone === "accent") return { color: "var(--accent)" };
  if (tone === "warn") return { color: "var(--warn)" };
  return undefined;
}

export function GameListPane({
  baseId,
  filterId,
  filterVersion,
  sort,
  onSortChange,
  onMatchedChange,
  selectedGameNum,
  onSelectGame,
  onQuickPlayerSearch,
  onOpenHeaderSearch,
  uiScale,
  collapsed,
  onToggleCollapse,
}: GameListPaneProps) {
  const rowHeight = gameListRowHeight(uiScale);
  const [windowIndex, setWindowIndex] = useState(0);
  const [matched, setMatched] = useState(0);
  const [total, setTotal] = useState(0);
  const onMatchedChangeRef = useRef(onMatchedChange);
  onMatchedChangeRef.current = onMatchedChange;
  const [initialLoading, setInitialLoading] = useState(false);
  const [pageError, setPageError] = useState<string | null>(null);
  const [quickPlayer, setQuickPlayer] = useState("");
  const [cacheVersion, setCacheVersion] = useState(0);
  const [retryNonce, setRetryNonce] = useState(0);

  // User-customizable column visibility & order (persisted in localStorage)
  const [columnsState, setColumnsState] = useState<GameListColumnsState>(() =>
    loadGameListColumns()
  );
  const [draggedColId, setDraggedColId] = useState<GameListColumnId | null>(null);
  const [dropTargetColId, setDropTargetColId] = useState<GameListColumnId | null>(
    null
  );

  useEffect(() => {
    saveGameListColumns(columnsState);
  }, [columnsState]);

  const visibleColumns = useMemo(
    () => getVisibleColumns(columnsState),
    [columnsState]
  );
  const visibleSet = useMemo(
    () => new Set<GameListColumnId>(columnsState.visible),
    [columnsState.visible]
  );
  const colScale = gameListColumnScale(uiScale);
  const gridTemplate = useMemo(
    () => buildGridTemplate(visibleColumns, colScale),
    [visibleColumns, colScale]
  );
  const minTableWidth = useMemo(
    () => computeMinTableWidth(visibleColumns, colScale),
    [visibleColumns, colScale]
  );
  const activePresetId = useMemo<ColumnPresetId | null>(() => {
    for (const preset of GAMELIST_COLUMN_PRESETS) {
      if (
        preset.visible.length === columnsState.visible.length &&
        preset.visible.every((id, idx) => columnsState.visible[idx] === id)
      ) {
        return preset.id;
      }
    }
    return null;
  }, [columnsState.visible]);

  const pageCacheRef = useRef<Map<number, GameRow[]>>(new Map());
  const inflightRef = useRef<Set<number>>(new Set());
  const failedPagesRef = useRef<Set<number>>(new Set());
  const lazyAbortRef = useRef<AbortController | null>(null);
  const scrollRef = useRef<HTMLDivElement | null>(null);

  // Reset cache, counts, and in-flight lazy fetches when base, filter, or sort changes
  useEffect(() => {
    lazyAbortRef.current?.abort();
    lazyAbortRef.current = new AbortController();
    pageCacheRef.current.clear();
    inflightRef.current.clear();
    failedPagesRef.current.clear();
    setMatched(0);
    setTotal(0);
    onMatchedChangeRef.current?.(0);
    setPageError(null);
    setInitialLoading(baseId !== null);
    setWindowIndex(0);
    setCacheVersion((v) => v + 1);
    if (scrollRef.current) scrollRef.current.scrollTop = 0;
    return () => {
      lazyAbortRef.current?.abort();
    };
  }, [baseId, filterId, filterVersion, sort]);

  // Fetch initial page to discover matched/total counts
  useEffect(() => {
    if (baseId === null) {
      setMatched(0);
      setTotal(0);
      onMatchedChangeRef.current?.(0);
      setPageError(null);
      setInitialLoading(false);
      return;
    }
    const ctrl = new AbortController();
    const absStart = windowIndex * WINDOW_ROWS;
    setInitialLoading(true);
    setPageError(null);
    api
      .listGames(
        baseId,
        { filterId, sort, start: absStart, count: PAGE_SIZE },
        ctrl.signal
      )
      .then((res) => {
        setMatched(res.matched);
        setTotal(res.total);
        onMatchedChangeRef.current?.(res.matched);
        pageCacheRef.current.set(Math.floor(absStart / PAGE_SIZE), res.games);
        setInitialLoading(false);
        setCacheVersion((v) => v + 1);
      })
      .catch((err) => {
        if (err?.name !== "AbortError") {
          setPageError(err instanceof Error ? err.message : "Failed to load games");
          setInitialLoading(false);
        }
      });
    return () => ctrl.abort();
  }, [baseId, filterId, filterVersion, sort, windowIndex, retryNonce]);

  const windowOffset = windowIndex * WINDOW_ROWS;
  const rowsInWindow = Math.max(0, Math.min(WINDOW_ROWS, matched - windowOffset));
  const totalWindows = Math.max(1, Math.ceil(matched / WINDOW_ROWS));

  const virtualizer = useVirtualizer({
    count: collapsed ? 0 : rowsInWindow,
    getScrollElement: () => scrollRef.current,
    estimateSize: () => rowHeight,
    overscan: 15,
  });

  useEffect(() => {
    virtualizer.measure();
  }, [rowHeight, virtualizer]);

  const virtualItems = virtualizer.getVirtualItems();

  // Fetch visible pages lazily without aborting on unrelated re-renders
  const missingPages: number[] = [];
  if (baseId !== null && !collapsed && virtualItems.length > 0) {
    const seen = new Set<number>();
    for (const item of virtualItems) {
      const absRow = windowOffset + item.index;
      const page = Math.floor(absRow / PAGE_SIZE);
      if (
        !seen.has(page) &&
        !pageCacheRef.current.has(page) &&
        !inflightRef.current.has(page) &&
        !failedPagesRef.current.has(page)
      ) {
        seen.add(page);
        missingPages.push(page);
      }
    }
  }
  const missingPagesKey = missingPages.join(",");

  useEffect(() => {
    if (baseId === null || !missingPagesKey) return;
    const pages = missingPagesKey.split(",").map(Number);
    const signal = lazyAbortRef.current?.signal;
    for (const page of pages) {
      if (
        pageCacheRef.current.has(page) ||
        inflightRef.current.has(page) ||
        failedPagesRef.current.has(page)
      ) {
        continue;
      }
      inflightRef.current.add(page);
      api
        .listGames(
          baseId,
          { filterId, sort, start: page * PAGE_SIZE, count: PAGE_SIZE },
          signal
        )
        .then((res) => {
          pageCacheRef.current.set(page, res.games);
          failedPagesRef.current.delete(page);
          if (failedPagesRef.current.size === 0) {
            setPageError(null);
          }
          // Bound page cache to ~80 pages (8,000 rows)
          if (pageCacheRef.current.size > 80) {
            const firstKey = pageCacheRef.current.keys().next().value;
            if (firstKey !== undefined) pageCacheRef.current.delete(firstKey);
          }
          setCacheVersion((v) => v + 1);
        })
        .catch((err) => {
          if (!signal?.aborted) {
            failedPagesRef.current.add(page);
            setPageError(err instanceof Error ? err.message : "Failed to load games");
            setCacheVersion((v) => v + 1);
          }
        })
        .finally(() => {
          if (!signal?.aborted) {
            inflightRef.current.delete(page);
          }
        });
    }
  }, [baseId, filterId, filterVersion, sort, missingPagesKey]);

  const toggleSort = (col: GameListColumnDef) => {
    if (!col.sortCode) return;
    const curField = sort[0];
    const curDir = sort[1] as "+" | "-";
    if (curField === col.sortCode) {
      onSortChange(`${col.sortCode}${curDir === "+" ? "-" : "+"}`);
    } else {
      onSortChange(`${col.sortCode}${col.defaultDir ?? "+"}`);
    }
  };

  const handleColDragStart = (
    e: DragEvent<HTMLElement>,
    colId: GameListColumnId
  ) => {
    e.stopPropagation();
    setDraggedColId(colId);
    e.dataTransfer.effectAllowed = "move";
    e.dataTransfer.setData(COL_DRAG_MIME, colId);
    e.dataTransfer.setData("text/plain", colId);
  };

  const handleColDragOver = (
    e: DragEvent<HTMLElement>,
    targetId: GameListColumnId
  ) => {
    if (!draggedColId && !e.dataTransfer.types.includes(COL_DRAG_MIME)) return;
    e.preventDefault();
    e.stopPropagation();
    e.dataTransfer.dropEffect = "move";
    if (targetId !== dropTargetColId) {
      setDropTargetColId(targetId);
    }
  };

  const handleColDrop = (
    e: DragEvent<HTMLElement>,
    targetId: GameListColumnId
  ) => {
    e.preventDefault();
    e.stopPropagation();
    const sourceId =
      draggedColId ??
      (e.dataTransfer.getData(COL_DRAG_MIME) as GameListColumnId);
    if (sourceId && sourceId in GAMELIST_COLUMN_MAP && sourceId !== targetId) {
      setColumnsState((prev) => moveColumn(prev, sourceId, targetId));
    }
    setDraggedColId(null);
    setDropTargetColId(null);
  };

  const handleColDragEnd = () => {
    setDraggedColId(null);
    setDropTargetColId(null);
  };

  void cacheVersion;

  const tableFrameStyle = {
    "--gamelist-cols": gridTemplate,
    "--gamelist-min-width": `${minTableWidth}px`,
  } as CSSProperties;

  return (
    <section
      className="pane pane-contained gamelist-pane"
      aria-label="Database Game List"
    >
      <div className="pane-header gamelist-header">
        <div className="gamelist-controls">
          <div className="gamelist-title-group">
            <PaneDragHandle paneId="gamelist" />
            {onToggleCollapse && (
              <button
                type="button"
                className="btn btn-icon"
                onClick={onToggleCollapse}
                title={collapsed ? "Expand Game List" : "Collapse Game List"}
              >
                {collapsed ? "▲" : "▼"}
              </button>
            )}
            <span className="pane-title">Games</span>
            <span className="badge num">
              {matched.toLocaleString()} / {total.toLocaleString()}
            </span>
          </div>

          <form
            className="gamelist-search-form"
            onSubmit={(e) => {
              e.preventDefault();
              onQuickPlayerSearch(quickPlayer);
            }}
          >
            <NameAutocompleteInput
              baseId={baseId}
              nameType="player"
              inputType="search"
              className="quick-input"
              placeholder="Player (e.g. Tal, M*)…"
              value={quickPlayer}
              onChange={setQuickPlayer}
              onSelectSuggestion={(val) => onQuickPlayerSearch(val)}
              disabled={baseId === null}
              aria-label="Quick player filter"
            />
            <button type="submit" className="btn" disabled={baseId === null}>
              Find
            </button>
          </form>

          <div className="gamelist-actions">
            <button
              type="button"
              className="btn"
              onClick={onOpenHeaderSearch}
              disabled={baseId === null}
            >
              Advanced…
            </button>

            <button
              type="button"
              className="btn"
              popoverTarget="gamelist-columns-popover"
              title="Show, hide, and reorder game list columns"
            >
              Columns
            </button>
          </div>
        </div>

        {totalWindows > 1 && !collapsed && (
          <div className="gamelist-pager" role="group" aria-label="250k game blocks">
            <span className="num text-muted-sm gamelist-pager-label">
              Block {windowIndex + 1} / {totalWindows}
            </span>
            <div className="gamelist-pager-btns">
              <button
                type="button"
                className="btn"
                disabled={windowIndex === 0}
                onClick={() => {
                  setWindowIndex((w) => Math.max(0, w - 1));
                  if (scrollRef.current) scrollRef.current.scrollTop = 0;
                }}
              >
                ‹ Prev 250k
              </button>
              <button
                type="button"
                className="btn"
                disabled={windowIndex + 1 >= totalWindows}
                onClick={() => {
                  setWindowIndex((w) => Math.min(totalWindows - 1, w + 1));
                  if (scrollRef.current) scrollRef.current.scrollTop = 0;
                }}
              >
                Next 250k ›
              </button>
            </div>
          </div>
        )}
      </div>

      <div
        id="gamelist-columns-popover"
        popover="auto"
        className="columns-popover"
      >
        <div className="layout-popover-head">
          <h3>Game List Columns</h3>
          <button
            type="button"
            className="btn"
            onClick={() => setColumnsState(createDefaultColumnsState())}
          >
            Reset
          </button>
        </div>
        <p className="layout-popover-hint">
          Toggle columns, pick a preset, or drag headers (or rows below) to reorder.
        </p>

        <div className="columns-preset-bar" role="group" aria-label="Column presets">
          {GAMELIST_COLUMN_PRESETS.map((preset) => (
            <button
              key={preset.id}
              type="button"
              className={`btn ${activePresetId === preset.id ? "btn-active" : ""}`}
              title={preset.description}
              onClick={() => setColumnsState(applyColumnPreset(preset.id))}
            >
              {preset.label}
            </button>
          ))}
        </div>

        <div className="columns-picker-list" role="list">
          {columnsState.order.map((colId, idx) => {
            const col = GAMELIST_COLUMN_MAP[colId];
            const isVisible = visibleSet.has(colId);
            const isLastVisible = isVisible && visibleSet.size <= 1;
            const isDropTarget =
              dropTargetColId === colId && draggedColId !== colId;
            return (
              <div
                key={colId}
                role="listitem"
                draggable
                className={`columns-picker-item ${
                  isDropTarget ? "drop-target" : ""
                } ${draggedColId === colId ? "dragging" : ""}`}
                onDragStart={(e) => handleColDragStart(e, colId)}
                onDragOver={(e) => handleColDragOver(e, colId)}
                onDrop={(e) => handleColDrop(e, colId)}
                onDragEnd={handleColDragEnd}
              >
                <span className="columns-drag-grip" aria-hidden="true">
                  ⋮⋮
                </span>
                <label className="columns-picker-label">
                  <input
                    type="checkbox"
                    checked={isVisible}
                    disabled={isLastVisible}
                    onChange={() =>
                      setColumnsState((prev) =>
                        toggleColumnVisibility(prev, colId)
                      )
                    }
                  />
                  <span>{col.fullLabel}</span>
                  {col.label !== col.fullLabel && (
                    <span className="columns-picker-short">{col.label}</span>
                  )}
                </label>
                <div className="columns-picker-move">
                  <button
                    type="button"
                    className="btn btn-icon"
                    disabled={idx === 0}
                    aria-label={`Move ${col.fullLabel} up`}
                    title="Move up"
                    onClick={() =>
                      setColumnsState((prev) =>
                        moveColumnByOffset(prev, colId, -1)
                      )
                    }
                  >
                    ↑
                  </button>
                  <button
                    type="button"
                    className="btn btn-icon"
                    disabled={idx === columnsState.order.length - 1}
                    aria-label={`Move ${col.fullLabel} down`}
                    title="Move down"
                    onClick={() =>
                      setColumnsState((prev) =>
                        moveColumnByOffset(prev, colId, 1)
                      )
                    }
                  >
                    ↓
                  </button>
                </div>
              </div>
            );
          })}
        </div>
      </div>

      {!collapsed && (
        <div
          className="gamelist-scroll-x"
          role="region"
          aria-label="Games table"
        >
          <div
            className="gamelist-table-frame"
            style={tableFrameStyle}
            role="table"
            aria-label="Games"
            aria-rowcount={matched + 1}
          >
            <div className="virtual-head" role="row" aria-rowindex={1}>
              {visibleColumns.map((col) => {
                const active = Boolean(col.sortCode && sort[0] === col.sortCode);
                const ariaSort = active
                  ? sort[1] === "+"
                    ? "ascending"
                    : "descending"
                  : undefined;
                const isDropTarget =
                  dropTargetColId === col.id && draggedColId !== col.id;
                return (
                  <div
                    key={col.id}
                    role="columnheader"
                    aria-sort={ariaSort}
                    draggable
                    className={`virtual-head-cell ${
                      isDropTarget ? "drop-target" : ""
                    } ${draggedColId === col.id ? "dragging" : ""}`}
                    onDragStart={(e) => handleColDragStart(e, col.id)}
                    onDragOver={(e) => handleColDragOver(e, col.id)}
                    onDrop={(e) => handleColDrop(e, col.id)}
                    onDragEnd={handleColDragEnd}
                  >
                    {col.sortCode ? (
                      <button
                        type="button"
                        aria-description="Sortable"
                        onClick={() => toggleSort(col)}
                        title={`Sort by ${col.fullLabel} (drag to reorder)`}
                      >
                        <span>{col.label}</span>
                        {active && (
                          <span aria-hidden="true">
                            {sort[1] === "+" ? " ↑" : " ↓"}
                          </span>
                        )}
                      </button>
                    ) : (
                      <span
                        className="col-header-static"
                        title={`${col.fullLabel} (drag to reorder)`}
                      >
                        {col.label}
                      </span>
                    )}
                  </div>
                );
              })}
            </div>

            {pageError && (
              <div
                role="row"
                className="empty-state"
                style={{
                  display: "flex",
                  alignItems: "center",
                  justifyContent: "space-between",
                  gap: 8,
                  padding: "4px 10px",
                  color: "var(--danger)",
                }}
              >
                <span role="cell">Error loading games: {pageError}</span>
                <span role="cell">
                  <button
                    type="button"
                    className="btn"
                    onClick={() => {
                      failedPagesRef.current.clear();
                      setPageError(null);
                      setRetryNonce((n) => n + 1);
                      setCacheVersion((v) => v + 1);
                    }}
                  >
                    Retry
                  </button>
                </span>
              </div>
            )}

            <div ref={scrollRef} className="virtual-body" role="rowgroup">
              {baseId === null ? (
                <div className="empty-state" role="row">
                  <span role="cell">No database open.</span>
                </div>
              ) : initialLoading && rowsInWindow === 0 ? (
                <div className="empty-state" role="row">
                  <span role="cell">Loading…</span>
                </div>
              ) : rowsInWindow === 0 ? (
                <div className="empty-state" role="row">
                  <span role="cell">No matching games.</span>
                </div>
              ) : (
                <div
                  role="presentation"
                  style={{
                    blockSize: `${virtualizer.getTotalSize()}px`,
                    inlineSize: "100%",
                    position: "relative",
                  }}
                >
                  {virtualItems.map((vi) => {
                    const absRow = windowOffset + vi.index;
                    const page = Math.floor(absRow / PAGE_SIZE);
                    const row = pageCacheRef.current.get(page)?.[
                      absRow % PAGE_SIZE
                    ];
                    const isSelected = row && row.gameNum === selectedGameNum;
                    const isDeleted = Boolean(row?.deleted);
                    return (
                      <div
                        key={vi.key}
                        role="row"
                        aria-rowindex={absRow + 2}
                        className={`virtual-row ${
                          isSelected ? "selected" : ""
                        } ${isDeleted ? "deleted" : ""}`}
                        style={{
                          blockSize: `${rowHeight}px`,
                          transform: `translateY(${vi.start}px)`,
                        }}
                        onClick={() => row && onSelectGame(row.gameNum, absRow)}
                      >
                        {row ? (
                          visibleColumns.map((col) => {
                            const text = col.text(row);
                            const tip = col.tooltip ? col.tooltip(row) : undefined;
                            return (
                              <span
                                key={col.id}
                                role="cell"
                                className={`cell-trunc ${col.mono ? "num" : ""}`}
                                style={toneStyle(col.tone)}
                                title={tip}
                              >
                                {text}
                              </span>
                            );
                          })
                        ) : (
                          <span
                            role="cell"
                            className="cell-trunc"
                            style={{
                              gridColumn: "1 / -1",
                              color: "var(--text-muted)",
                            }}
                          >
                            Loading…
                          </span>
                        )}
                      </div>
                    );
                  })}
                </div>
              )}
            </div>
          </div>
        </div>
      )}
    </section>
  );
}
