import { useMemo, useState } from "react";
import type {
  BookMovesResponse,
  CatalogBook,
  OpenBase,
  TreeResponse,
  TreeTopGame,
} from "../api/types";
import { PaneDragHandle } from "./DockWorkspace";

interface ExplorerPaneProps {
  activeTab: "tree" | "book";
  onChangeTab: (tab: "tree" | "book") => void;
  openBases: OpenBase[];
  activeBaseId: number | null;
  treeBaseId: number | null; // null = follow activeBaseId
  onSelectTreeBase: (baseId: number | null) => void;
  tree: TreeResponse | null;
  treeLoading: boolean;
  treeSort: "frequency" | "score" | "alpha";
  onChangeTreeSort: (sort: "frequency" | "score" | "alpha") => void;
  filterByPosition: boolean;
  onToggleFilterByPosition: () => void;
  hasActiveBase: boolean;
  books: CatalogBook[];
  selectedBook: string;
  onSelectBook: (bookId: string) => void;
  bookMoves: BookMovesResponse | null;
  bookLoading: boolean;
  onPlayMove: (uci: string) => void;
  onOpenTopGame: (baseId: number, gameNum: number, ply: number) => void;
}

export function ExplorerPane({
  activeTab,
  onChangeTab,
  openBases,
  activeBaseId,
  treeBaseId,
  onSelectTreeBase,
  tree,
  treeLoading,
  treeSort,
  onChangeTreeSort,
  filterByPosition,
  onToggleFilterByPosition,
  hasActiveBase,
  books,
  selectedBook,
  onSelectBook,
  bookMoves,
  bookLoading,
  onPlayMove,
  onOpenTopGame,
}: ExplorerPaneProps) {
  const [bookSearch, setBookSearch] = useState("");
  const [showTopGames, setShowTopGames] = useState(true);

  const filteredBooks = useMemo(() => {
    const q = bookSearch.trim().toLowerCase();
    const list = !q
      ? books.slice(0, 120)
      : books
          .filter(
            (b) =>
              b.name.toLowerCase().includes(q) ||
              b.id.toLowerCase().includes(q) ||
              b.category.toLowerCase().includes(q)
          )
          .slice(0, 120);
    if (selectedBook && !list.some((b) => b.id === selectedBook)) {
      const current = books.find((b) => b.id === selectedBook);
      if (current) {
        return [current, ...list];
      }
    }
    return list;
  }, [books, bookSearch, selectedBook]);

  const effectiveTreeBaseId = treeBaseId ?? activeBaseId;
  const isCustomRefBase =
    treeBaseId !== null && activeBaseId !== null && treeBaseId !== activeBaseId;
  const moves = tree?.moves ?? [];
  const topGames: TreeTopGame[] = tree?.topGames ?? [];
  const summary = tree?.summary;

  const summaryTotalRes = summary
    ? summary.whiteWins + summary.draws + summary.blackWins || 1
    : 1;
  const sumWPct = summary ? (100 * summary.whiteWins) / summaryTotalRes : 0;
  const sumDPct = summary ? (100 * summary.draws) / summaryTotalRes : 0;
  const sumBPct = summary ? Math.max(0, 100 - sumWPct - sumDPct) : 0;

  return (
    <section
      className="pane pane-contained explorer-pane"
      aria-label="Opening Explorer"
    >
      <div className="pane-header">
        <div className="pane-title-group">
          <PaneDragHandle paneId="explorer" />
          <div className="tab-strip" role="tablist">
            <button
              type="button"
              role="tab"
              aria-selected={activeTab === "tree"}
              className={`tab-btn ${activeTab === "tree" ? "active" : ""}`}
              onClick={() => onChangeTab("tree")}
            >
              Opening Tree
            </button>
            <button
              type="button"
              role="tab"
              aria-selected={activeTab === "book"}
              className={`tab-btn ${activeTab === "book" ? "active" : ""}`}
              onClick={() => onChangeTab("book")}
            >
              Polyglot Book
            </button>
          </div>
        </div>

        {activeTab === "tree" && (
          <div className="engine-controls">
            <select
              aria-label="Tree sort order"
              value={treeSort}
              onChange={(e) =>
                onChangeTreeSort(
                  e.target.value as "frequency" | "score" | "alpha"
                )
              }
            >
              <option value="frequency">Sort: Freq</option>
              <option value="score">Sort: Score</option>
              <option value="alpha">Sort: Alpha</option>
            </select>
            <button
              type="button"
              className={`btn ${filterByPosition ? "btn-active" : ""}`}
              onClick={onToggleFilterByPosition}
              disabled={!hasActiveBase || isCustomRefBase}
              title={
                isCustomRefBase
                  ? "Switch Tree DB back to Follow Active to filter the Game List"
                  : "Restrict bottom Game List to games reaching current board position"
              }
            >
              {filterByPosition ? "Filtered by Pos" : "Filter Games"}
            </button>
          </div>
        )}
      </div>

      {activeTab === "tree" ? (
        <>
          <div className="explorer-toolbar">
            <div style={{ display: "flex", alignItems: "center", gap: 6, flexWrap: "wrap" }}>
              {openBases.length > 1 && (
                <select
                  aria-label="Reference database for Opening Tree"
                  className="explorer-db-select"
                  value={treeBaseId === null ? "active" : String(treeBaseId)}
                  onChange={(e) => {
                    const v = e.target.value;
                    onSelectTreeBase(v === "active" ? null : Number(v));
                  }}
                  title="Choose which open database powers the Opening Tree"
                >
                  <option value="active">Ref: Follow Active</option>
                  {openBases.map((b) => (
                    <option key={b.baseId} value={String(b.baseId)}>
                      Ref: {b.name}
                    </option>
                  ))}
                </select>
              )}
              <span className="num">
                {treeLoading
                  ? "Scanning position…"
                  : tree && !tree.cancelled
                    ? `${(tree.totalGames ?? 0).toLocaleString()} games`
                    : "Open a database to view tree"}
              </span>
              {summary && (tree?.totalGames ?? 0) > 0 && (
                <span
                  className="wdl-bar wdl-bar-sm"
                  title={`Overall: White ${sumWPct.toFixed(1)}% · Draw ${sumDPct.toFixed(1)}% · Black ${sumBPct.toFixed(1)}% (Score ${summary.scoreWhite.toFixed(1)}%${summary.avgElo ? `, Avg Elo ${summary.avgElo}` : ""})`}
                >
                  <span className="wdl-w" style={{ inlineSize: `${sumWPct}%` }} />
                  <span className="wdl-d" style={{ inlineSize: `${sumDPct}%` }} />
                  <span className="wdl-b" style={{ inlineSize: `${sumBPct}%` }} />
                </span>
              )}
              {summary && (tree?.totalGames ?? 0) > 0 && (
                <span className="num" style={{ fontSize: 11.5 }}>
                  {summary.scoreWhite.toFixed(1)}%
                  {summary.avgElo ? ` · ${summary.avgElo}` : ""}
                </span>
              )}
            </div>
            {tree && !tree.cancelled && tree.elapsedMs !== undefined && (
              <span className="badge num">
                {tree.elapsedMs} ms{tree.cached ? " · cached" : ""}
              </span>
            )}
          </div>

          <div className="explorer-scroll">
            {effectiveTreeBaseId === null ? (
              <div className="empty-state">
                Open a database (+ Open DB) to explore the Opening Tree.
              </div>
            ) : moves.length === 0 && !treeLoading ? (
              <div className="empty-state">
                No games in this database reach this position.
              </div>
            ) : (
              <>
                <table className="data-table">
                  <thead>
                    <tr>
                      <th>Move</th>
                      <th>Games</th>
                      <th>W / D / B</th>
                      <th>Score</th>
                      <th className="col-hide-narrow">Elo</th>
                      <th className="col-hide-narrow">Perf</th>
                      <th className="col-hide-narrow">Year</th>
                      <th className="col-hide-narrow">ECO</th>
                    </tr>
                  </thead>
                  <tbody>
                    {moves.map((m) => {
                      const totalRes =
                        m.whiteWins + m.draws + m.blackWins || m.count || 1;
                      const wPct = (100 * m.whiteWins) / totalRes;
                      const dPct = (100 * m.draws) / totalRes;
                      const bPct = Math.max(0, 100 - wPct - dPct);
                      return (
                        <tr
                          key={m.san}
                          onClick={() => {
                            if (m.uci) onPlayMove(m.uci);
                          }}
                          title={
                            m.uci
                              ? `Play ${m.san} (${m.count.toLocaleString()} games)`
                              : "Game ends here"
                          }
                        >
                          <td className="num" style={{ fontWeight: 700 }}>
                            {m.san}
                          </td>
                          <td className="num">
                            {m.count.toLocaleString()}{" "}
                            <span style={{ color: "var(--text-muted)" }}>
                              ({m.pct.toFixed(1)}%)
                            </span>
                          </td>
                          <td>
                            <div
                              className="wdl-bar"
                              title={`White ${wPct.toFixed(1)}% · Draw ${dPct.toFixed(1)}% · Black ${bPct.toFixed(1)}%`}
                            >
                              <div
                                className="wdl-w"
                                style={{ inlineSize: `${wPct}%` }}
                              />
                              <div
                                className="wdl-d"
                                style={{ inlineSize: `${dPct}%` }}
                              />
                              <div
                                className="wdl-b"
                                style={{ inlineSize: `${bPct}%` }}
                              />
                            </div>
                          </td>
                          <td className="num">{m.scoreWhite.toFixed(1)}%</td>
                          <td className="num col-hide-narrow">
                            {m.avgElo || "–"}
                          </td>
                          <td className="num col-hide-narrow">
                            {m.perfElo || "–"}
                          </td>
                          <td className="num col-hide-narrow">
                            {m.avgYear || "–"}
                          </td>
                          <td
                            className="num col-hide-narrow"
                            style={{ color: "var(--accent)" }}
                          >
                            {m.eco}
                          </td>
                        </tr>
                      );
                    })}
                  </tbody>
                </table>

                {topGames.length > 0 && effectiveTreeBaseId !== null && (
                  <div className="top-games-section">
                    <button
                      type="button"
                      className="top-games-toggle"
                      onClick={() => setShowTopGames((v) => !v)}
                      aria-expanded={showTopGames}
                    >
                      <span>
                        {showTopGames ? "▾" : "▸"} Top Games ({topGames.length})
                      </span>
                      <span style={{ color: "var(--text-muted)", fontWeight: 400 }}>
                        Click to open at this position
                      </span>
                    </button>
                    {showTopGames && (
                      <div className="top-games-list">
                        {topGames.map((g) => (
                          <button
                            key={g.gameNum}
                            type="button"
                            className="top-game-row"
                            onClick={() =>
                              onOpenTopGame(effectiveTreeBaseId, g.gameNum, g.ply)
                            }
                            title={`${g.white} vs ${g.black} — ${g.event} (${g.date})`}
                          >
                            <span className="top-game-players">
                              <strong>{g.white || "?"}</strong>
                              {g.whiteElo ? ` (${g.whiteElo})` : ""} –{" "}
                              <strong>{g.black || "?"}</strong>
                              {g.blackElo ? ` (${g.blackElo})` : ""}
                            </span>
                            <span className="top-game-meta num">
                              <span className="top-game-res">{g.result}</span>
                              <span>{g.date.slice(0, 4)}</span>
                              {g.eco && (
                                <span style={{ color: "var(--accent)" }}>
                                  {g.eco}
                                </span>
                              )}
                            </span>
                          </button>
                        ))}
                      </div>
                    )}
                  </div>
                )}
              </>
            )}
          </div>
        </>
      ) : (
        <>
          <div className="explorer-toolbar">
            <input
              type="search"
              className="quick-input"
              style={{ inlineSize: 130 }}
              placeholder="Filter books…"
              value={bookSearch}
              onChange={(e) => setBookSearch(e.target.value)}
            />
            <select
              aria-label="Select Polyglot book"
              style={{
                flex: "1 1 160px",
                padding: "3px 6px",
                borderRadius: "var(--radius-sm)",
                border: "1px solid var(--border)",
                background: "var(--bg-surface)",
                fontSize: 12.5,
              }}
              value={selectedBook}
              onChange={(e) => onSelectBook(e.target.value)}
            >
              {books.length === 0 && <option value="">No .bin books found</option>}
              {filteredBooks.map((b) => (
                <option key={b.id} value={b.id}>
                  {b.category === "top" ? b.name : `${b.category}/${b.name}`}
                </option>
              ))}
            </select>
          </div>

          <div className="explorer-scroll">
            {bookLoading ? (
              <div className="empty-state">Loading book moves…</div>
            ) : !bookMoves || bookMoves.moves.length === 0 ? (
              <div className="empty-state">
                Position not found in {selectedBook || "selected book"}.
              </div>
            ) : (
              <table className="data-table">
                <thead>
                  <tr>
                    <th>Move</th>
                    <th>Weight</th>
                    <th>Distribution</th>
                    <th>Score</th>
                    <th>Depth</th>
                  </tr>
                </thead>
                <tbody>
                  {bookMoves.moves.map((m) => (
                    <tr
                      key={`${m.san}_${m.uci}`}
                      onClick={() => {
                        if (m.uci) onPlayMove(m.uci);
                      }}
                    >
                      <td className="num" style={{ fontWeight: 700 }}>
                        {m.san}
                      </td>
                      <td className="num">{m.pct.toFixed(0)}%</td>
                      <td>
                        <div className="wdl-bar" style={{ inlineSize: 100 }}>
                          <div
                            style={{
                              inlineSize: `${Math.min(100, Math.max(2, m.pct))}%`,
                              background: "var(--accent)",
                            }}
                          />
                        </div>
                      </td>
                      <td className="num">
                        {m.score !== undefined
                          ? `${m.score >= 0 ? "+" : ""}${(m.score / 100).toFixed(2)}`
                          : "–"}
                      </td>
                      <td className="num">{m.depth ?? "–"}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            )}
          </div>
        </>
      )}
    </section>
  );
}
