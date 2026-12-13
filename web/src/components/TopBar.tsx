import type { OpenBase } from "../api/types";
import type { UseEboardResult } from "../eboard/useEboard";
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
  eboard: UseEboardResult;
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
  eboard,
  theme,
  onCycleTheme,
  onApplyPreset,
  onResetLayout,
  filterSummary,
  onResetFilter,
}: TopBarProps) {
  const activeBase = bases.find((b) => b.baseId === activeBaseId) ?? null;
  const ebConnected = eboard.status.state === "connected";
  const ebConnecting = eboard.status.state === "connecting";
  const ebMismatchCount =
    eboard.syncState.kind === "mismatch"
      ? eboard.syncState.diffSquares.length
      : 0;
  const ebDotClass = ebConnected
    ? eboard.syncState.kind === "synced"
      ? "synced"
      : eboard.syncState.kind === "mismatch"
        ? "mismatch"
        : "pending"
    : eboard.status.state === "error"
      ? "error"
      : "";
  const ebButtonLabel = ebConnecting
    ? "Board…"
    : ebConnected
      ? ebMismatchCount > 0
        ? `Board (${ebMismatchCount})`
        : eboard.status.batteryPct !== undefined
          ? `Board ${eboard.status.batteryPct}%`
          : "Board"
      : "Board";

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
          className={`btn ${ebConnected ? "btn-active" : ""}`}
          popoverTarget="eboard-popover"
          title={
            ebConnected
              ? `${eboard.status.deviceName ?? "E-board"} (${eboard.status.transport?.toUpperCase()}) — ${
                  eboard.syncState.kind === "mismatch"
                    ? `${ebMismatchCount} square(s) out of sync`
                    : eboard.syncState.kind === "synced"
                      ? "Synced"
                      : "Waiting for board state…"
                }`
              : "Connect electronic chess board (Chessnut USB / Bluetooth)"
          }
        >
          {ebDotClass && (
            <span className={`eboard-dot ${ebDotClass}`} aria-hidden="true" />
          )}
          {ebButtonLabel}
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

      <div id="eboard-popover" popover="auto" className="eboard-popover">
        <div className="layout-popover-head">
          <h3>Electronic Board</h3>
          <div style={{ display: "flex", gap: 6, alignItems: "center" }}>
            {ebConnected && (
              <button
                type="button"
                className="btn"
                onClick={() => void eboard.disconnect()}
              >
                Disconnect
              </button>
            )}
            <button
              type="button"
              className="btn btn-icon"
              popoverTarget="eboard-popover"
              popoverTargetAction="hide"
              aria-label="Close electronic board panel"
              title="Close (Esc or click outside)"
            >
              ×
            </button>
          </div>
        </div>

        <div className="eboard-status-box">
          {ebConnected ? (
            <>
              <div className="eboard-status-row">
                <span className={`eboard-dot ${ebDotClass}`} aria-hidden="true" />
                <strong>{eboard.status.deviceName || "Chessnut"}</strong>
                <span className="badge num">
                  {eboard.status.transport?.toUpperCase()}
                </span>
                {eboard.status.batteryPct !== undefined && (
                  <span className="badge num">
                    {eboard.status.batteryPct}%
                    {eboard.status.charging ? " ⚡" : ""}
                  </span>
                )}
              </div>
              <div className="eboard-sync-line">
                {eboard.syncState.kind === "mismatch" ? (
                  <span style={{ color: "var(--warn)" }}>
                    Out of sync ({eboard.syncState.diffSquares.length}):{" "}
                    <span className="num">
                      {eboard.syncState.diffSquares.slice(0, 8).join(", ")}
                      {eboard.syncState.diffSquares.length > 8 ? "…" : ""}
                    </span>
                  </span>
                ) : eboard.syncState.kind === "synced" ? (
                  <span style={{ color: "var(--ok, #3fb950)" }}>
                    Board synced with screen
                  </span>
                ) : (
                  <span>Waiting for board state…</span>
                )}
              </div>
            </>
          ) : ebConnecting ? (
            <span>Connecting to board…</span>
          ) : (
            <span>No electronic board connected (Chessnut Pro / Air / Go).</span>
          )}
          {eboard.status.error && (
            <div className="eboard-error">{eboard.status.error}</div>
          )}
        </div>

        <div className="eboard-connect-row">
          <button
            type="button"
            className="btn btn-primary"
            disabled={!eboard.usbSupported || ebConnecting}
            onClick={() => void eboard.connect("usb")}
            title={
              eboard.usbSupported
                ? "Connect Chessnut board via USB (WebHID)"
                : "WebHID requires Chrome, Brave, or Edge over HTTPS/localhost"
            }
          >
            Connect USB
          </button>
          <button
            type="button"
            className="btn"
            disabled={!eboard.bleSupported || ebConnecting}
            onClick={() => void eboard.connect("ble")}
            title={
              eboard.bleSupported
                ? "Connect Chessnut board via Bluetooth LE (unpaired)"
                : "Web Bluetooth requires Chrome, Brave, or Edge over HTTPS/localhost"
            }
          >
            Connect Bluetooth
          </button>
        </div>

        {eboard.usbSupported && !eboard.bleSupported && (
          <p className="layout-popover-hint" style={{ marginBlockStart: 8 }}>
            Bluetooth is disabled in this browser. On Linux Chromium, enable{" "}
            <code>chrome://flags/#enable-experimental-web-platform-features</code>{" "}
            and relaunch to use Web Bluetooth.
          </p>
        )}

        {!eboard.usbSupported && !eboard.bleSupported && (
          <p className="layout-popover-hint" style={{ marginBlockStart: 8 }}>
            Browser hardware APIs require Chromium (Chrome, Brave, Edge) over{" "}
            <code>localhost</code> or <code>https://</code>.
          </p>
        )}

        <div className="eboard-prefs">
          <label className="eboard-pref-item">
            <input
              type="checkbox"
              checked={eboard.prefs.ledsEnabled}
              onChange={(e) =>
                eboard.updatePrefs({ ledsEnabled: e.target.checked })
              }
            />
            <span>Board LEDs (highlight moves & sync diffs)</span>
          </label>
          <label className="eboard-pref-item">
            <input
              type="checkbox"
              checked={eboard.prefs.guideNextMove}
              onChange={(e) =>
                eboard.updatePrefs({ guideNextMove: e.target.checked })
              }
            />
            <span>
              Guide next game move (OTB replay)
              {quizMode ? " — opponent moves only in Quiz mode" : ""}
            </span>
          </label>
          <label className="eboard-pref-item">
            <input
              type="checkbox"
              checked={eboard.prefs.flipped}
              onChange={(e) =>
                eboard.updatePrefs({ flipped: e.target.checked })
              }
            />
            <span>Physical board rotated (Black nearest you)</span>
          </label>
          <label className="eboard-pref-item">
            <input
              type="checkbox"
              checked={eboard.prefs.soundEnabled}
              onChange={(e) =>
                eboard.updatePrefs({ soundEnabled: e.target.checked })
              }
            />
            <span>Audio cues on board moves & alerts</span>
          </label>
        </div>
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
