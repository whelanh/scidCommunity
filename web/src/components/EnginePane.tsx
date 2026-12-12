import type { EngineInfoEvent, EngineSpec } from "../api/types";
import { PaneDragHandle } from "./DockWorkspace";

interface EnginePaneProps {
  engines: EngineSpec[];
  selectedEngineId: string;
  onSelectEngine: (id: string) => void;
  running: boolean;
  onToggleRun: () => void;
  multipv: number;
  onChangeMultiPv: (n: number) => void;
  lines: Record<number, EngineInfoEvent>;
  onPlayMoves: (ucis: string[]) => void;
  error?: string;
}

function formatScore(ev: EngineInfoEvent): { text: string; cls: string } {
  if (ev.scoreMate !== undefined) {
    const sign = ev.scoreMate > 0 ? "+" : "-";
    return {
      text: `${sign}M${Math.abs(ev.scoreMate)}`,
      cls: ev.scoreMate > 0 ? "pos" : "neg",
    };
  }
  if (ev.scoreCp !== undefined) {
    const v = ev.scoreCp / 100;
    const sign = v > 0 ? "+" : "";
    return {
      text: `${sign}${v.toFixed(2)}`,
      cls: v >= 0.35 ? "pos" : v <= -0.35 ? "neg" : "",
    };
  }
  return { text: "0.00", cls: "" };
}

function formatKnps(nps: number): string {
  if (nps >= 1_000_000) return `${(nps / 1_000_000).toFixed(2)} Mn/s`;
  if (nps >= 1_000) return `${Math.round(nps / 1_000)} kn/s`;
  return `${nps} n/s`;
}

export function EnginePane({
  engines,
  selectedEngineId,
  onSelectEngine,
  running,
  onToggleRun,
  multipv,
  onChangeMultiPv,
  lines,
  onPlayMoves,
  error,
}: EnginePaneProps) {
  const sorted = Object.values(lines).sort((a, b) => a.multipv - b.multipv);
  const top = sorted[0];

  return (
    <section className="pane engine-pane" aria-label="UCI Engine Analysis">
      <div className="pane-header">
        <div className="pane-title-group">
          <PaneDragHandle paneId="engine" />
          <span className="pane-title">Engine</span>
        </div>
        <div className="engine-controls">
          <select
            aria-label="Select UCI engine"
            value={selectedEngineId}
            onChange={(e) => onSelectEngine(e.target.value)}
            disabled={engines.length === 0}
          >
            {engines.length === 0 && <option value="">No engines</option>}
            {engines.map((e) => (
              <option key={e.id} value={e.id}>
                {e.name}
              </option>
            ))}
          </select>

          <select
            aria-label="MultiPV lines"
            value={multipv}
            onChange={(e) => onChangeMultiPv(Number(e.target.value))}
            title="Number of principal variations"
          >
            {[1, 2, 3, 4, 5].map((n) => (
              <option key={n} value={n}>
                {n} PV
              </option>
            ))}
          </select>

          <button
            type="button"
            className={`btn ${running ? "btn-primary" : ""}`}
            onClick={onToggleRun}
            disabled={!selectedEngineId}
            title="Start or stop UCI analysis (Space)"
          >
            {running ? "Stop" : "Go"}
          </button>
        </div>
      </div>

      {error && (
        <div className="engine-meta" style={{ color: "var(--danger)" }}>
          {error}
        </div>
      )}

      {running && top && (
        <div className="engine-meta num">
          <span>
            Depth {top.depth}/{top.seldepth}
          </span>
          <span>{formatKnps(top.nps)}</span>
          <span>{(top.nodes / 1_000_000).toFixed(2)}M nodes</span>
        </div>
      )}

      <div className="engine-pvs">
        {sorted.length === 0 ? (
          <div
            style={{
              padding: "8px 6px",
              fontSize: 12,
              color: "var(--text-muted)",
            }}
          >
            {running
              ? "Analyzing position…"
              : "Press Go (or Space) to stream Stockfish MultiPV analysis."}
          </div>
        ) : (
          sorted.map((ev) => {
            const sc = formatScore(ev);
            const movesToShow =
              ev.pvSan.length > 0 ? ev.pvSan.slice(0, 14) : ev.pvUci.slice(0, 14);
            return (
              <div key={ev.multipv} className="pv-row">
                <span className={`pv-score num ${sc.cls}`}>{sc.text}</span>
                <div className="pv-line">
                  {movesToShow.map((mv, i) => (
                    <button
                      key={`${ev.multipv}-${i}`}
                      type="button"
                      className="pv-move"
                      title={
                        i === 0
                          ? `Play ${mv}`
                          : `Play line through ${mv} (${i + 1} plies)`
                      }
                      onClick={() => {
                        const slice = ev.pvUci.slice(0, i + 1);
                        if (slice.length > 0) {
                          onPlayMoves(slice);
                        }
                      }}
                    >
                      {mv}
                    </button>
                  ))}
                </div>
              </div>
            );
          })
        )}
      </div>
    </section>
  );
}
