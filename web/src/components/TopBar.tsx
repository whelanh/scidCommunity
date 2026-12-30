import { useEffect, useState } from "react";
import type { OpenBase } from "../api/types";
import {
  isMixedContentWsBlocked,
  normalizeEvoWsUrl,
} from "../eboard/chessnutEvo";
import {
  GUIDE_DELAY_OPTIONS,
  type AnnotationLedMode,
} from "../eboard/studyPacing";
import type {
  PhysicalOrientation,
  UseEboardResult,
} from "../eboard/useEboard";
import { LAYOUT_PRESETS, type LayoutPresetId } from "../layout/dockLayout";
import {
  UI_SCALE_OPTIONS,
  type ResolvedUiScale,
  type UiScalePref,
} from "../layout/uiScale";

interface TopBarProps {
  bases: OpenBase[];
  activeBaseId: number | null;
  onSelectBase: (baseId: number) => void;
  onCloseBase: (baseId: number) => void;
  onOpenCatalog: () => void;
  onOpenSearch: () => void;
  quizMode: boolean;
  onToggleQuiz: () => void;
  annotationCuesEnabled: boolean;
  onToggleAnnotationCues: () => void;
  eboard: UseEboardResult;
  theme: "auto" | "dark" | "light";
  onCycleTheme: () => void;
  onApplyPreset: (presetId: LayoutPresetId) => void;
  onResetLayout: () => void;
  isSinglePane: boolean;
  onToggleSinglePane: () => void;
  uiScalePref: UiScalePref;
  resolvedUiScale: ResolvedUiScale;
  onChangeUiScale: (scale: UiScalePref) => void;
  compactHeader: boolean;
  version?: string;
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
  annotationCuesEnabled,
  onToggleAnnotationCues,
  eboard,
  theme,
  onCycleTheme,
  onApplyPreset,
  onResetLayout,
  isSinglePane,
  onToggleSinglePane,
  uiScalePref,
  resolvedUiScale,
  onChangeUiScale,
  compactHeader,
  version,
  filterSummary,
  onResetFilter,
}: TopBarProps) {
  const activeBase = bases.find((b) => b.baseId === activeBaseId) ?? null;
  const ebConnected = eboard.status.state === "connected";
  const ebConnecting = eboard.status.state === "connecting";
  const ebUnexpectedDisconnect =
    eboard.status.state === "disconnected" && Boolean(eboard.status.error);
  const ebProblem =
    eboard.status.state === "error" || ebUnexpectedDisconnect;
  const ebMismatchCount =
    eboard.syncState.kind === "mismatch"
      ? eboard.syncState.diffSquares.length
      : 0;
  const ebHasMismatch = ebConnected && ebMismatchCount > 0;
  const ebDotClass = ebConnected
    ? eboard.syncState.kind === "synced"
      ? "synced"
      : ebHasMismatch
        ? "mismatch"
        : "pending"
    : ebProblem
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
      : ebUnexpectedDisconnect
        ? "Disconnected"
        : eboard.status.state === "error"
          ? "Board Error"
          : "Board";

  const [evoUrlDraft, setEvoUrlDraft] = useState(eboard.prefs.evoWsUrl);
  useEffect(() => {
    setEvoUrlDraft(eboard.prefs.evoWsUrl);
  }, [eboard.prefs.evoWsUrl]);

  let evoMixedContentBlocked = false;
  try {
    evoMixedContentBlocked = isMixedContentWsBlocked(
      normalizeEvoWsUrl(evoUrlDraft)
    );
  } catch {
    evoMixedContentBlocked = false;
  }

  const versionLabel = version ? `v${version}` : "";

  return (
    <header className={`topbar ${compactHeader ? "topbar-compact" : ""}`}>
      {!compactHeader && (
        <div
          className="brand"
          title={
            versionLabel
              ? `scidCommunity Web ${versionLabel}`
              : "scidCommunity Web"
          }
        >
          <span>scidCommunity</span>
          <span className="brand-badge">WEB</span>
        </div>
      )}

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

        {!compactHeader && activeBase && (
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

        {!compactHeader && (
          <button
            type="button"
            className="btn btn-active"
            onClick={onOpenCatalog}
            title="Open a database from catalog"
          >
            + Open DB
          </button>
        )}
      </div>

      <div className="topbar-actions">
        {!compactHeader && filterSummary && (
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
        {!compactHeader && (
          <button
            type="button"
            className="btn"
            onClick={onOpenSearch}
            disabled={activeBaseId === null}
            title="Header, Position & Material Search"
          >
            Search
          </button>
        )}
        <button
          type="button"
          className={`btn ${ebConnected ? "btn-active" : ebProblem ? "btn-danger" : ""}`}
          popoverTarget="eboard-popover"
          title={
            ebConnected
              ? `${eboard.status.deviceName ?? "E-board"} (${
                  eboard.status.transport === "ws"
                    ? "EVO WS"
                    : eboard.status.transport?.toUpperCase()
                }) — ${
                  ebHasMismatch
                    ? `${ebMismatchCount} square(s) out of sync`
                    : eboard.syncState.kind === "synced"
                      ? "Synced"
                      : "Waiting for board state…"
                }`
              : ebProblem && eboard.status.error
                ? `E-board disconnected: ${eboard.status.error}`
                : "Connect electronic chess board (Chessnut USB / Bluetooth / Evo WebSocket)"
          }
        >
          {ebDotClass && (
            <span className={`eboard-dot ${ebDotClass}`} aria-hidden="true" />
          )}
          {ebButtonLabel}
        </button>
        {compactHeader ? (
          <>
            <button
              type="button"
              className="btn topbar-compact-layout-btn"
              popoverTarget="layout-popover"
              title="Layout presets, UI size & reset"
            >
              Layout
            </button>
            <button
              type="button"
              className="btn btn-icon"
              popoverTarget="compact-menu-popover"
              aria-label="More actions"
              title="Open DB, Search, Layout, Theme & About"
            >
              ☰
            </button>
          </>
        ) : (
          <>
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
              className={`btn btn-icon ${annotationCuesEnabled ? "btn-active" : ""}`}
              onClick={onToggleAnnotationCues}
              aria-pressed={annotationCuesEnabled}
              aria-label="Annotation sound cues"
              title={`Annotation & comment sound cues (!!, !, !?, ?!, ?, ??, comments): ${annotationCuesEnabled ? "On" : "Off"}`}
            >
              <svg
                width="15"
                height="15"
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                strokeWidth="2"
                strokeLinecap="round"
                strokeLinejoin="round"
                aria-hidden="true"
                style={{ display: "block" }}
              >
                <polygon points="11 5 6 9 2 9 2 15 6 15 11 19 11 5" />
                {annotationCuesEnabled ? (
                  <>
                    <path d="M15.54 8.46a5 5 0 0 1 0 7.07" />
                    <path d="M19.07 4.93a10 10 0 0 1 0 14.14" />
                  </>
                ) : (
                  <>
                    <line x1="22" y1="9" x2="16" y2="15" />
                    <line x1="16" y1="9" x2="22" y2="15" />
                  </>
                )}
              </svg>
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
              title="Keyboard shortcuts & version"
            >
              ?
            </button>
          </>
        )}
      </div>

      <div
        id="compact-menu-popover"
        popover="auto"
        className="layout-popover compact-menu-popover"
      >
        <div className="layout-popover-head">
          <h3>
            scidCommunity Web{versionLabel ? ` ${versionLabel}` : ""}
          </h3>
          <button
            type="button"
            className="btn btn-icon"
            popoverTarget="compact-menu-popover"
            popoverTargetAction="hide"
            aria-label="Close menu"
          >
            ×
          </button>
        </div>
        <div className="compact-menu-actions">
          <button
            type="button"
            className="btn btn-active"
            popoverTarget="compact-menu-popover"
            popoverTargetAction="hide"
            onClick={onOpenCatalog}
          >
            + Open Database
          </button>
          {activeBase && (
            <button
              type="button"
              className="btn"
              popoverTarget="compact-menu-popover"
              popoverTargetAction="hide"
              onClick={() => onCloseBase(activeBase.baseId)}
            >
              Close {activeBase.name}
            </button>
          )}
          <button
            type="button"
            className="btn"
            popoverTarget="compact-menu-popover"
            popoverTargetAction="hide"
            disabled={activeBaseId === null}
            onClick={onOpenSearch}
          >
            Search Games…
          </button>
          {filterSummary && onResetFilter && (
            <button
              type="button"
              className="btn"
              popoverTarget="compact-menu-popover"
              popoverTargetAction="hide"
              onClick={onResetFilter}
            >
              Reset Filter ({filterSummary})
            </button>
          )}
          <button
            type="button"
            className="btn"
            popoverTarget="compact-menu-popover"
            popoverTargetAction="hide"
            onClick={onToggleSinglePane}
          >
            {isSinglePane
              ? "Switch to Multi-Pane Dock"
              : "Switch to Single-Pane (Evo / Mobile)"}
          </button>
          <button
            type="button"
            className="btn"
            popoverTarget="layout-popover"
          >
            Layout Presets &amp; Reset…
          </button>
          <button
            type="button"
            className={`btn ${annotationCuesEnabled ? "btn-active" : ""}`}
            aria-pressed={annotationCuesEnabled}
            onClick={onToggleAnnotationCues}
          >
            Annotation Cues: {annotationCuesEnabled ? "On" : "Off"}
          </button>
          <button
            type="button"
            className="btn"
            onClick={onCycleTheme}
          >
            Theme: {theme}
          </button>
          <div className="ui-scale-section">
            <div className="ui-scale-head">
              <span className="ui-scale-label">UI Size</span>
              <span className="ui-scale-status">
                {uiScalePref === "auto"
                  ? `Auto (${resolvedUiScale})`
                  : resolvedUiScale}
              </span>
            </div>
            <div
              className="ui-scale-segmented"
              role="radiogroup"
              aria-label="UI size"
            >
              {UI_SCALE_OPTIONS.map((opt) => {
                const active = uiScalePref === opt.value;
                return (
                  <button
                    key={opt.value}
                    type="button"
                    role="radio"
                    aria-checked={active}
                    className={`eboard-seg-btn ${active ? "active" : ""}`}
                    onClick={() => onChangeUiScale(opt.value)}
                  >
                    {opt.label}
                  </button>
                );
              })}
            </div>
          </div>
          <button
            type="button"
            className="btn"
            popoverTarget="shortcuts-popover"
          >
            Keyboard Shortcuts & About
          </button>
        </div>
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
                  {eboard.status.transport === "ws"
                    ? "EVO WS"
                    : eboard.status.transport?.toUpperCase()}
                </span>
                {eboard.status.batteryPct !== undefined && (
                  <span className="badge num">
                    {eboard.status.batteryPct}%
                    {eboard.status.charging ? " ⚡" : ""}
                  </span>
                )}
              </div>
              <div className="eboard-sync-line">
                {ebHasMismatch && eboard.syncState.kind === "mismatch" ? (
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
            <span>
              No electronic board connected (Chessnut Pro / Air / Go / Evo).
            </span>
          )}
          {ebProblem && eboard.status.error && (
            <div className="eboard-error-box">
              <div className="eboard-error">{eboard.status.error}</div>
              {eboard.wsSupported && eboard.reconnectEvoUrl && (
                <button
                  type="button"
                  className="btn btn-danger"
                  disabled={ebConnecting}
                  onClick={() =>
                    void eboard.connect("ws", eboard.reconnectEvoUrl!)
                  }
                >
                  Reconnect Evo
                </button>
              )}
            </div>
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

        <form
          className="eboard-evo-section"
          onSubmit={(e) => {
            e.preventDefault();
            if (!eboard.wsSupported || ebConnecting) return;
            void eboard.connect("ws", evoUrlDraft);
          }}
        >
          <label className="eboard-evo-label" htmlFor="eboard-evo-url">
            Chessnut Evo (Socket)
          </label>
          <div className="eboard-evo-row">
            <input
              id="eboard-evo-url"
              type="text"
              className="eboard-evo-input num"
              value={evoUrlDraft}
              onChange={(e) => setEvoUrlDraft(e.target.value)}
              placeholder="Evo IP (e.g. 192.168.1.50)"
              autoComplete="off"
              spellCheck={false}
              disabled={!eboard.wsSupported || ebConnecting}
            />
            <button
              type="submit"
              className="btn btn-primary"
              disabled={
                !eboard.wsSupported || ebConnecting || !evoUrlDraft.trim()
              }
              title="Connect to Chessnut Evo via Chessnut Socket WebSocket (port 8888)"
            >
              Connect Evo
            </button>
          </div>
          {evoMixedContentBlocked ? (
            <p className="eboard-evo-warn">
              HTTPS pages block remote <code>ws://</code>. Open scid-web locally
              over <code>http://</code> (e.g. <code>http://127.0.0.1:8780</code>)
              or proxy the Evo via <code>wss://</code>.
            </p>
          ) : (
            <p className="layout-popover-hint" style={{ margin: "6px 0 0 0" }}>
              Open <strong>Chessnut Socket</strong> on the Evo (keep it visible),
              then enter the IP shown on its screen.
            </p>
          )}
        </form>

        {eboard.usbSupported && !eboard.bleSupported && (
          <p className="layout-popover-hint" style={{ marginBlockStart: 8 }}>
            Bluetooth is disabled in this browser. On Linux Chromium, enable{" "}
            <code>chrome://flags/#enable-experimental-web-platform-features</code>{" "}
            and relaunch to use Web Bluetooth.
          </p>
        )}

        {!eboard.usbSupported && !eboard.bleSupported && (
          <p className="layout-popover-hint" style={{ marginBlockStart: 8 }}>
            USB / Bluetooth require Chromium over <code>localhost</code> or{" "}
            <code>https://</code>. Chessnut Evo WebSocket works in any browser.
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
              {quizMode
                ? " — opponent moves only; lift & hold king 1s for hint"
                : ""}
            </span>
          </label>
          {eboard.prefs.guideNextMove && (
            <div className="eboard-subprefs">
              <label
                className="eboard-select-row"
                style={
                  !eboard.prefs.ledsEnabled
                    ? { opacity: 0.55, cursor: "not-allowed" }
                    : undefined
                }
              >
                <span>Move pause</span>
                <select
                  className="eboard-select"
                  aria-label="Pause before guiding next move"
                  disabled={!eboard.prefs.ledsEnabled}
                  value={eboard.prefs.guideMoveDelayMs}
                  onChange={(e) =>
                    eboard.updatePrefs({
                      guideMoveDelayMs: Number(e.target.value),
                    })
                  }
                >
                  {GUIDE_DELAY_OPTIONS.map((ms) => (
                    <option key={ms} value={ms}>
                      {ms === 0 ? "Instant" : `${ms / 1000}s`}
                    </option>
                  ))}
                </select>
              </label>
              <label
                className="eboard-select-row"
                style={
                  !eboard.prefs.ledsEnabled
                    ? { opacity: 0.55, cursor: "not-allowed" }
                    : undefined
                }
              >
                <span>From → To delay</span>
                <select
                  className="eboard-select"
                  aria-label="Delay between lighting origin and destination squares"
                  disabled={!eboard.prefs.ledsEnabled}
                  value={eboard.prefs.guideDestDelayMs}
                  onChange={(e) =>
                    eboard.updatePrefs({
                      guideDestDelayMs: Number(e.target.value),
                    })
                  }
                >
                  {GUIDE_DELAY_OPTIONS.map((ms) => (
                    <option key={ms} value={ms}>
                      {ms === 0 ? "Off (both)" : `${ms / 1000}s`}
                    </option>
                  ))}
                </select>
              </label>
              {quizMode && (
                <p
                  className="layout-popover-hint"
                  style={{ margin: "2px 0 0 0" }}
                >
                  Pacing delays are skipped for opponent replies in Quiz mode.
                </p>
              )}
            </div>
          )}
          <label
            className="eboard-select-row"
            style={
              !eboard.prefs.ledsEnabled
                ? { opacity: 0.55, cursor: "not-allowed" }
                : undefined
            }
          >
            <span>Annotation LED alert</span>
            <select
              className="eboard-select"
              aria-label="Board LED alert for comments and annotations"
              disabled={!eboard.prefs.ledsEnabled}
              value={eboard.prefs.annotationLedMode}
              onChange={(e) =>
                eboard.updatePrefs({
                  annotationLedMode: e.target.value as AnnotationLedMode,
                })
              }
            >
              <option value="off">Off</option>
              <option value="corners">Corners (a1/h1/a8/h8)</option>
              <option value="destination">Destination square</option>
            </select>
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
          <label
            className="eboard-pref-item"
            style={
              !eboard.prefs.soundEnabled
                ? { opacity: 0.55, cursor: "not-allowed" }
                : undefined
            }
          >
            <input
              type="checkbox"
              checked={eboard.prefs.disconnectSoundEnabled}
              disabled={!eboard.prefs.soundEnabled}
              onChange={(e) =>
                eboard.updatePrefs({
                  disconnectSoundEnabled: e.target.checked,
                })
              }
            />
            <span>Disconnect alert sound</span>
          </label>
          <label className="eboard-pref-item">
            <input
              type="checkbox"
              checked={annotationCuesEnabled}
              onChange={onToggleAnnotationCues}
            />
            <span>
              Annotation &amp; comment sound cues (!!, !, !?, ?!, ?, ??,
              comments)
            </span>
          </label>
          <div className="eboard-orientation-group">
            <div className="eboard-orientation-head">
              <span className="eboard-orientation-label">
                Physical board bottom
              </span>
              {eboard.prefs.orientation === "auto" && (
                <span className="badge">
                  {eboard.effectiveFlipped ? "Black" : "White"}
                </span>
              )}
            </div>
            <div
              className="eboard-segmented"
              role="radiogroup"
              aria-label="Physical board bottom"
              onKeyDown={(e) => {
                const key = e.key;
                if (
                  key !== "ArrowRight" &&
                  key !== "ArrowLeft" &&
                  key !== "ArrowDown" &&
                  key !== "ArrowUp" &&
                  key !== "Home" &&
                  key !== "End"
                ) {
                  return;
                }
                const order: PhysicalOrientation[] = ["white", "black", "auto"];
                const currentIdx = order.indexOf(eboard.prefs.orientation);
                let nextIdx = currentIdx < 0 ? 0 : currentIdx;
                if (key === "ArrowRight" || key === "ArrowDown") {
                  nextIdx = (nextIdx + 1) % order.length;
                } else if (key === "ArrowLeft" || key === "ArrowUp") {
                  nextIdx = (nextIdx - 1 + order.length) % order.length;
                } else if (key === "Home") {
                  nextIdx = 0;
                } else if (key === "End") {
                  nextIdx = order.length - 1;
                }
                e.preventDefault();
                e.stopPropagation();
                eboard.updatePrefs({ orientation: order[nextIdx] });
                const radios = e.currentTarget.querySelectorAll<HTMLButtonElement>(
                  'button[role="radio"]'
                );
                radios[nextIdx]?.focus();
              }}
            >
              {(
                [
                  { label: "White", value: "white" },
                  { label: "Black", value: "black" },
                  { label: "Auto", value: "auto" },
                ] as { label: string; value: PhysicalOrientation }[]
              ).map((opt) => {
                const active = eboard.prefs.orientation === opt.value;
                return (
                  <button
                    key={opt.value}
                    type="button"
                    role="radio"
                    aria-checked={active}
                    tabIndex={active ? 0 : -1}
                    className={`eboard-seg-btn ${active ? "active" : ""}`}
                    onClick={() =>
                      eboard.updatePrefs({ orientation: opt.value })
                    }
                  >
                    {opt.label}
                  </button>
                );
              })}
            </div>
            <p className="layout-popover-hint" style={{ margin: "4px 0 0 0" }}>
              Auto matches the on-screen board orientation (handy for mixed
              White/Black quiz positions).
            </p>
          </div>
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
        <div className="ui-scale-section">
          <div className="ui-scale-head">
            <span className="ui-scale-label">UI Size &amp; Touch Targets</span>
            <span className="ui-scale-status">
              {uiScalePref === "auto"
                ? `Auto (${resolvedUiScale})`
                : resolvedUiScale}
            </span>
          </div>
          <div
            className="ui-scale-segmented"
            role="radiogroup"
            aria-label="UI size and touch targets"
          >
            {UI_SCALE_OPTIONS.map((opt) => {
              const active = uiScalePref === opt.value;
              return (
                <button
                  key={opt.value}
                  type="button"
                  role="radio"
                  aria-checked={active}
                  className={`eboard-seg-btn ${active ? "active" : ""}`}
                  onClick={() => onChangeUiScale(opt.value)}
                >
                  {opt.label}
                </button>
              );
            })}
          </div>
        </div>
        <p className="layout-popover-hint">
          Drag <strong>⋮⋮</strong> or a tab to move (edges split, center stacks as tabs). Drag borders to resize; double-click a border to equalize.
        </p>
        <div className="layout-preset-list">
          <button
            type="button"
            className={`layout-preset-btn ${isSinglePane ? "active" : ""}`}
            popoverTarget="layout-popover"
            popoverTargetAction="hide"
            onClick={onToggleSinglePane}
          >
            <strong>Single-Pane (Evo / Mobile)</strong>
            <span>Full-screen active pane with bottom tab bar for compact screens</span>
          </button>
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
          <kbd>PgUp / PgDn</kbd>
          <span>Previous / Next game in active DB</span>
          <kbd>Ctrl+Z / Ctrl+Y</kbd>
          <span>Undo / Redo move or edit</span>
          <kbd>r</kbd>
          <span>Random game in active DB</span>
          <kbd>f</kbd>
          <span>Flip board</span>
          <kbd>Space</kbd>
          <span>Start / Stop UCI engine</span>
        </div>
        {versionLabel && (
          <div className="shortcuts-version num">
            scidCommunity Web {versionLabel}
          </div>
        )}
      </div>
    </header>
  );
}
