import { useEffect, useRef, useState } from "react";
import { useVirtualizer } from "@tanstack/react-virtual";
import { api } from "../api/client";
import type { GameRow } from "../api/types";
import { PaneDragHandle } from "./DockWorkspace";
import { NameAutocompleteInput } from "./NameAutocompleteInput";

interface GameListPaneProps {
  baseId: number | null;
  filterId: string;
  filterVersion: number;
  selectedGameNum: number | null;
  onSelectGame: (gameNum: number) => void;
  onQuickPlayerSearch: (player: string) => void;
  onOpenHeaderSearch: () => void;
  collapsed: boolean;
  onToggleCollapse: () => void;
}

const PAGE_SIZE = 100;
const WINDOW_ROWS = 250_000; // Keeps CSS virtual height <= 7M px across 13M+ DBs
const ROW_HEIGHT = 28;

interface SortCol {
  label: string;
  code: string;
  defaultDir: "+" | "-";
}

const COLUMNS: SortCol[] = [
  { label: "#", code: "N", defaultDir: "+" },
  { label: "White", code: "w", defaultDir: "+" },
  { label: "W.Elo", code: "W", defaultDir: "-" },
  { label: "Black", code: "b", defaultDir: "+" },
  { label: "B.Elo", code: "B", defaultDir: "-" },
  { label: "Res", code: "r", defaultDir: "-" },
  { label: "Date", code: "d", defaultDir: "-" },
  { label: "ECO", code: "o", defaultDir: "+" },
  { label: "Plies", code: "m", defaultDir: "-" },
  { label: "Event", code: "e", defaultDir: "+" },
  { label: "Round", code: "n", defaultDir: "+" },
  { label: "Flags", code: "C", defaultDir: "-" },
];

export function GameListPane({
  baseId,
  filterId,
  filterVersion,
  selectedGameNum,
  onSelectGame,
  onQuickPlayerSearch,
  onOpenHeaderSearch,
  collapsed,
  onToggleCollapse,
}: GameListPaneProps) {
  const [sort, setSort] = useState("N+");
  const [windowIndex, setWindowIndex] = useState(0);
  const [matched, setMatched] = useState(0);
  const [total, setTotal] = useState(0);
  const [initialLoading, setInitialLoading] = useState(false);
  const [pageError, setPageError] = useState<string | null>(null);
  const [quickPlayer, setQuickPlayer] = useState("");
  const [cacheVersion, setCacheVersion] = useState(0);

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
  }, [baseId, filterId, filterVersion, sort, windowIndex]);

  const windowOffset = windowIndex * WINDOW_ROWS;
  const rowsInWindow = Math.max(0, Math.min(WINDOW_ROWS, matched - windowOffset));
  const totalWindows = Math.max(1, Math.ceil(matched / WINDOW_ROWS));

  const virtualizer = useVirtualizer({
    count: collapsed ? 0 : rowsInWindow,
    getScrollElement: () => scrollRef.current,
    estimateSize: () => ROW_HEIGHT,
    overscan: 15,
  });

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

  const toggleSort = (col: SortCol) => {
    const curField = sort[0];
    const curDir = sort[1] as "+" | "-";
    if (curField === col.code) {
      setSort(`${col.code}${curDir === "+" ? "-" : "+"}`);
    } else {
      setSort(`${col.code}${col.defaultDir}`);
    }
  };

  void cacheVersion;

  return (
    <section
      className="pane pane-contained gamelist-pane"
      aria-label="Database Game List"
    >
      <div className="pane-header">
        <div className="gamelist-controls">
          <PaneDragHandle paneId="gamelist" />
          <button
            type="button"
            className="btn btn-icon"
            onClick={onToggleCollapse}
            title={collapsed ? "Expand Game List" : "Collapse Game List"}
          >
            {collapsed ? "▲" : "▼"}
          </button>
          <span className="pane-title">Games</span>
          <span className="badge num">
            {matched.toLocaleString()} / {total.toLocaleString()}
          </span>

          <form
            onSubmit={(e) => {
              e.preventDefault();
              onQuickPlayerSearch(quickPlayer);
            }}
            style={{ display: "flex", gap: 4, alignItems: "center" }}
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

          <button
            type="button"
            className="btn"
            onClick={onOpenHeaderSearch}
            disabled={baseId === null}
          >
            Advanced…
          </button>
        </div>

        {totalWindows > 1 && !collapsed && (
          <div className="engine-controls">
            <span className="num" style={{ fontSize: 11.5, color: "var(--text-secondary)" }}>
              Block {windowIndex + 1}/{totalWindows}
            </span>
            <button
              type="button"
              className="btn btn-icon"
              disabled={windowIndex === 0}
              onClick={() => {
                setWindowIndex((w) => Math.max(0, w - 1));
                if (scrollRef.current) scrollRef.current.scrollTop = 0;
              }}
            >
              Prev 250k
            </button>
            <button
              type="button"
              className="btn btn-icon"
              disabled={windowIndex + 1 >= totalWindows}
              onClick={() => {
                setWindowIndex((w) => Math.min(totalWindows - 1, w + 1));
                if (scrollRef.current) scrollRef.current.scrollTop = 0;
              }}
            >
              Next 250k
            </button>
          </div>
        )}
      </div>

      {!collapsed && (
        <>
          <div className="virtual-head" role="row">
            {COLUMNS.map((c) => {
              const active = sort[0] === c.code;
              const arrow = active ? (sort[1] === "+" ? " ↑" : " ↓") : "";
              return (
                <button
                  key={c.code}
                  type="button"
                  onClick={() => toggleSort(c)}
                  title={`Sort by ${c.label}`}
                >
                  {c.label}
                  {arrow}
                </button>
              );
            })}
          </div>

          {pageError && (
            <div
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
              <span>Error loading games: {pageError}</span>
              <button
                type="button"
                className="btn"
                onClick={() => {
                  failedPagesRef.current.clear();
                  setPageError(null);
                  setCacheVersion((v) => v + 1);
                }}
              >
                Retry
              </button>
            </div>
          )}

          <div ref={scrollRef} className="virtual-body">
            {baseId === null ? (
              <div className="empty-state">No database open.</div>
            ) : initialLoading && rowsInWindow === 0 ? (
              <div className="empty-state">Loading…</div>
            ) : rowsInWindow === 0 ? (
              <div className="empty-state">No matching games.</div>
            ) : (
              <div
                style={{
                  blockSize: `${virtualizer.getTotalSize()}px`,
                  inlineSize: "100%",
                  position: "relative",
                }}
              >
                {virtualItems.map((vi) => {
                  const absRow = windowOffset + vi.index;
                  const page = Math.floor(absRow / PAGE_SIZE);
                  const row = pageCacheRef.current.get(page)?.[absRow % PAGE_SIZE];
                  const isSelected = row && row.gameNum === selectedGameNum;
                  return (
                    <div
                      key={vi.key}
                      className={`virtual-row ${isSelected ? "selected" : ""}`}
                      style={{
                        blockSize: `${ROW_HEIGHT}px`,
                        transform: `translateY(${vi.start}px)`,
                      }}
                      onClick={() => row && onSelectGame(row.gameNum)}
                    >
                      {row ? (
                        <>
                          <span className="cell-trunc num" style={{ color: "var(--text-muted)" }}>
                            {row.gameNum}
                          </span>
                          <span className="cell-trunc" title={row.white}>
                            {row.white}
                          </span>
                          <span className="cell-trunc num">
                            {row.whiteElo || ""}
                          </span>
                          <span className="cell-trunc" title={row.black}>
                            {row.black}
                          </span>
                          <span className="cell-trunc num">
                            {row.blackElo || ""}
                          </span>
                          <span className="cell-trunc num">{row.result}</span>
                          <span className="cell-trunc num">{row.date}</span>
                          <span className="cell-trunc num" style={{ color: "var(--accent)" }}>
                            {row.eco}
                          </span>
                          <span className="cell-trunc num">
                            {Math.ceil(row.plyCount / 2)}
                          </span>
                          <span className="cell-trunc" title={row.event}>
                            {row.event}
                          </span>
                          <span className="cell-trunc" title={row.round}>
                            {row.round}
                          </span>
                          <span className="cell-trunc num" style={{ color: "var(--warn)" }}>
                            {row.flags}
                            {row.comments > 0 ? " C" : ""}
                            {row.variations > 0 ? " V" : ""}
                          </span>
                        </>
                      ) : (
                        <span
                          className="cell-trunc"
                          style={{ gridColumn: "1 / -1", color: "var(--text-muted)" }}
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
        </>
      )}
    </section>
  );
}
