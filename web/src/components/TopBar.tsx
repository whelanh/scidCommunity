import type { OpenBase } from "../api/types";
import { LAYOUT_PRESETS, type LayoutPresetId } from "../layout/dockLayout";

interface TopBarProps {
  bases: OpenBase[];
  activeBaseId: number | null;
  onSelectBase: (baseId: number) => void;
  onCloseBase: (baseId: number) => void;
  onOpenCatalog: () => void;
  onOpenSearch: () => void;
  quizMode: boolean;
  onToggleQuiz: () => void;
  theme: "auto" | "dark" | "light";
  onCycleTheme: () => void;
  onApplyPreset: (presetId: LayoutPresetId) => void;
  onResetLayout: () => void;
  filterSummary?: string;
  onResetFilter?: () => void;
}

function formatNum(n: number): string {
  if (n >= 1_000_000) return `${(n / 1_000_000).toFixed(1)}M`;
  if (n >= 1_000) return `${(n / 1_000).toFixed(1)}k`;
  return String(n);
}

export function TopBar({
  bases,
  activeBaseId,
  onSelectBase,
  onCloseBase,
  onOpenCatalog,
  onOpenSearch,
  quizMode,
  onToggleQuiz,
  theme,
  onCycleTheme,
  onApplyPreset,
  onResetLayout,
  filterSummary,
  onResetFilter,
}: TopBarProps) {
  const activeBase = bases.find((b) => b.baseId === activeBaseId) ?? null;

  return (
    <header className="topbar">
      <div className="brand">
        <span>scidCommunity</span>
        <span className="brand-badge">WEB</span>
      </div>

      <div className="db-switcher" aria-label="Open databases">
        <select
          className="db-select"
          aria-label="Active open database"
          value={activeBaseId ?? ""}
          disabled={bases.length === 0}
          onChange={(e) => {
            const id = Number(e.target.value);
            if (!Number.isNaN(id)) onSelectBase(id);
          }}
          title={
            bases.length > 0
              ? `Switch active database (${bases.length} open)`
              : "No database open"
          }
        >
          {bases.length === 0 ? (
            <option value="">No database open</option>
          ) : (
            bases.map((b) => (
              <option key={b.baseId} value={b.baseId}>
                {b.name} ({formatNum(b.numGames)}){b.readOnly ? " [RO]" : ""}
              </option>
            ))
          )}
        </select>

        {activeBase && (
          <button
            type="button"
            className="btn btn-icon"
            title={`Close ${activeBase.name}`}
            aria-label={`Close ${activeBase.name}`}
            onClick={() => onCloseBase(activeBase.baseId)}
          >
            ×
          </button>
        )}

        <button
          type="button"
          className="btn btn-active"
          onClick={onOpenCatalog}
          title="Open a database from catalog"
        >
          + Open DB
        </button>
      </div>

      <div className="topbar-actions">
        {filterSummary && (
          <span className="badge num" title="Active filter">
            {filterSummary}
            {onResetFilter && (
              <button
                type="button"
                className="db-tab-close"
                style={{ marginInlineStart: 4 }}
                onClick={onResetFilter}
                title="Reset filter"
              >
                ×
              </button>
            )}
          </span>
        )}
        <button
          type="button"
          className={`btn ${quizMode ? "btn-active" : ""}`}
          onClick={onToggleQuiz}
          aria-pressed={quizMode}
          title="Quiz mode: hide arrows, switch Explorer to Polyglot Book, hide Notation, and auto-orient board to side to move"
        >
          Quiz
        </button>
        <button
          type="button"
          className="btn"
          onClick={onOpenSearch}
          disabled={activeBaseId === null}
          title="Header, Position & Material Search"
        >
          Search
        </button>
        <button
          type="button"
          className="btn"
          popoverTarget="layout-popover"
          title="Layout presets and reset"
        >
          Layout
        </button>
        <button
          type="button"
          className="btn"
          onClick={onCycleTheme}
          title="Switch color scheme"
        >
          Theme: {theme}
        </button>
        <button
          type="button"
          className="btn btn-icon"
          popoverTarget="shortcuts-popover"
          title="Keyboard shortcuts"
        >
          ?
        </button>
      </div>

      <div id="layout-popover" popover="auto" className="layout-popover">
        <div className="layout-popover-head">
          <h3>Workbench Layout</h3>
          <button
            type="button"
            className="btn"
            popoverTarget="layout-popover"
            popoverTargetAction="hide"
            onClick={onResetLayout}
          >
            Reset
          </button>
        </div>
        <p className="layout-popover-hint">
          Drag <strong>⋮⋮</strong> on any pane header to move (edges split, center swaps). Drag borders to resize; double-click a border to equalize.
        </p>
        <div className="layout-preset-list">
          {LAYOUT_PRESETS.map((preset) => (
            <button
              key={preset.id}
              type="button"
              className="layout-preset-btn"
              popoverTarget="layout-popover"
              popoverTargetAction="hide"
              onClick={() => onApplyPreset(preset.id)}
            >
              <strong>{preset.label}</strong>
              <span>{preset.description}</span>
            </button>
          ))}
        </div>
      </div>

      <div id="shortcuts-popover" popover="auto" className="shortcuts-popover">
        <h3>Keyboard Shortcuts</h3>
        <div className="shortcuts-list">
          <kbd>← / →</kbd>
          <span>Previous / Next move</span>
          <kbd>↑ / ↓</kbd>
          <span>Switch sibling variation</span>
          <kbd>Home / End</kbd>
          <span>Start / End of line</span>
          <kbd>f</kbd>
          <span>Flip board</span>
          <kbd>Space</kbd>
          <span>Start / Stop UCI engine</span>
        </div>
      </div>
    </header>
  );
}
