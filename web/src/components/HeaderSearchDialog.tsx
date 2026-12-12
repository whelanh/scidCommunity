import { useEffect, useRef, useState } from "react";
import type {
  HeaderSearchParams,
  MaterialPattern,
  MaterialSearchParams,
  PositionSearchParams,
} from "../api/types";
import { NameAutocompleteInput } from "./NameAutocompleteInput";

type SearchTab = "header" | "position" | "material";

interface HeaderSearchDialogProps {
  open: boolean;
  baseId: number | null;
  currentFen: string;
  onClose: () => void;
  onSubmitHeader: (params: HeaderSearchParams) => Promise<void>;
  onSubmitPosition: (params: PositionSearchParams) => Promise<void>;
  onSubmitMaterial: (params: MaterialSearchParams) => Promise<void>;
  onReset: () => Promise<void>;
}

interface PieceBounds {
  wqMin: number; wqMax: number;
  bqMin: number; bqMax: number;
  wrMin: number; wrMax: number;
  brMin: number; brMax: number;
  wbMin: number; wbMax: number;
  bbMin: number; bbMax: number;
  wnMin: number; wnMax: number;
  bnMin: number; bnMax: number;
  wpMin: number; wpMax: number;
  bpMin: number; bpMax: number;
}

const DEFAULT_BOUNDS: PieceBounds = {
  wqMin: 0, wqMax: 9, bqMin: 0, bqMax: 9,
  wrMin: 0, wrMax: 10, brMin: 0, brMax: 10,
  wbMin: 0, wbMax: 10, bbMin: 0, bbMax: 10,
  wnMin: 0, wnMax: 10, bnMin: 0, bnMax: 10,
  wpMin: 0, wpMax: 8, bpMin: 0, bpMax: 8,
};

interface MaterialPreset {
  id: string;
  label: string;
  bounds: Partial<PieceBounds>;
  bishops?: "any" | "same" | "opposite";
  diffMin?: number;
  diffMax?: number;
  ignoreColors?: boolean;
  minMove?: number;
  patterns?: MaterialPattern[];
}

const MATERIAL_PRESETS: MaterialPreset[] = [
  { id: "any", label: "Any", bounds: {} },
  {
    id: "rook_endgame",
    label: "Rook Endgame",
    bounds: {
      wqMin: 0, wqMax: 0, bqMin: 0, bqMax: 0,
      wrMin: 1, wrMax: 2, brMin: 1, brMax: 2,
      wbMin: 0, wbMax: 0, bbMin: 0, bbMax: 0,
      wnMin: 0, wnMax: 0, bnMin: 0, bnMax: 0,
      wpMin: 1, wpMax: 8, bpMin: 1, bpMax: 8,
    },
    minMove: 20,
  },
  {
    id: "opp_bishops",
    label: "Opposite Bishops",
    bounds: {
      wqMin: 0, wqMax: 0, bqMin: 0, bqMax: 0,
      wrMin: 0, wrMax: 0, brMin: 0, brMax: 0,
      wbMin: 1, wbMax: 1, bbMin: 1, bbMax: 1,
      wnMin: 0, wnMax: 0, bnMin: 0, bnMax: 0,
    },
    bishops: "opposite",
  },
  {
    id: "kr_vs_kp",
    label: "K+R vs K+P",
    bounds: {
      wqMin: 0, wqMax: 0, bqMin: 0, bqMax: 0,
      wrMin: 1, wrMax: 1, brMin: 0, brMax: 0,
      wbMin: 0, wbMax: 0, bbMin: 0, bbMax: 0,
      wnMin: 0, wnMax: 0, bnMin: 0, bnMax: 0,
      wpMin: 0, wpMax: 0, bpMin: 1, bpMax: 1,
    },
    ignoreColors: true,
    minMove: 0,
  },
  {
    id: "exchange_sac",
    label: "Exchange Sac",
    bounds: {
      wrMin: 1, wrMax: 1, brMin: 2, brMax: 2,
      wbMin: 1, wbMax: 2, bbMin: 0, bbMax: 1,
    },
    diffMin: -3,
    diffMax: 1,
    ignoreColors: true,
    minMove: 12,
  },
  {
    id: "iqp_white",
    label: "White IQP (d-pawn)",
    bounds: {},
    patterns: [
      { piece: "wp", file: "d", rank: "4", exclude: false },
      { piece: "wp", file: "c", rank: "", exclude: true },
      { piece: "wp", file: "e", rank: "", exclude: true },
    ],
    minMove: 8,
  },
];

const PIECE_ROWS: {
  label: string;
  wMin: keyof PieceBounds;
  wMax: keyof PieceBounds;
  bMin: keyof PieceBounds;
  bMax: keyof PieceBounds;
  cap: number;
}[] = [
  { label: "Queens (Q)", wMin: "wqMin", wMax: "wqMax", bMin: "bqMin", bMax: "bqMax", cap: 9 },
  { label: "Rooks (R)", wMin: "wrMin", wMax: "wrMax", bMin: "brMin", bMax: "brMax", cap: 10 },
  { label: "Bishops (B)", wMin: "wbMin", wMax: "wbMax", bMin: "bbMin", bMax: "bbMax", cap: 10 },
  { label: "Knights (N)", wMin: "wnMin", wMax: "wnMax", bMin: "bnMin", bMax: "bnMax", cap: 10 },
  { label: "Pawns (P)", wMin: "wpMin", wMax: "wpMax", bMin: "bpMin", bMax: "bpMax", cap: 8 },
];

export function HeaderSearchDialog({
  open,
  baseId,
  currentFen,
  onClose,
  onSubmitHeader,
  onSubmitPosition,
  onSubmitMaterial,
  onReset,
}: HeaderSearchDialogProps) {
  const ref = useRef<HTMLDialogElement | null>(null);
  const [tab, setTab] = useState<SearchTab>("header");

  // Header search fields
  const [player, setPlayer] = useState("");
  const [white, setWhite] = useState("");
  const [black, setBlack] = useState("");
  const [event, setEvent] = useState("");
  const [site, setSite] = useState("");
  const [dateMin, setDateMin] = useState("");
  const [dateMax, setDateMax] = useState("");
  const [eloMin, setEloMin] = useState("");
  const [eloMax, setEloMax] = useState("");
  const [ecoMin, setEcoMin] = useState("");
  const [ecoMax, setEcoMax] = useState("");
  const [result, setResult] = useState("");
  const [flags, setFlags] = useState("");
  const [filterOp, setFilterOp] = useState<"RESET" | "AND" | "OR">("RESET");

  // Position search fields
  const [posFen, setPosFen] = useState(currentFen);
  const [posType, setPosType] = useState<"exact" | "pawns" | "files" | "material">("exact");
  const [posInVars, setPosInVars] = useState(false);
  const [posIgnoreColors, setPosIgnoreColors] = useState(false);

  // Material search fields
  const [bounds, setBounds] = useState<PieceBounds>(DEFAULT_BOUNDS);
  const [matBishops, setMatBishops] = useState<"any" | "same" | "opposite">("any");
  const [matMinMove, setMatMinMove] = useState(1);
  const [matMaxMove, setMatMaxMove] = useState(999);
  const [matMatchLength, setMatMatchLength] = useState(1);
  const [matDiffMin, setMatDiffMin] = useState(-40);
  const [matDiffMax, setMatDiffMax] = useState(40);
  const [matIgnoreColors, setMatIgnoreColors] = useState(false);
  const [matPatterns, setMatPatterns] = useState<MaterialPattern[]>([]);

  const [busy, setBusy] = useState(false);
  const [err, setErr] = useState("");

  useEffect(() => {
    const dlg = ref.current;
    if (!dlg) return;
    if (open && !dlg.open) {
      setErr("");
      setPosFen(currentFen);
      dlg.showModal();
    } else if (!open && dlg.open) {
      dlg.close();
    }
  }, [open, currentFen]);

  const applyPreset = (preset: MaterialPreset) => {
    setBounds({ ...DEFAULT_BOUNDS, ...preset.bounds });
    setMatBishops(preset.bishops ?? "any");
    setMatDiffMin(preset.diffMin ?? -40);
    setMatDiffMax(preset.diffMax ?? 40);
    setMatIgnoreColors(preset.ignoreColors ?? false);
    setMatMinMove(preset.minMove ?? 1);
    setMatMaxMove(999);
    setMatMatchLength(1);
    setMatPatterns(preset.patterns ? preset.patterns.map((p) => ({ ...p })) : []);
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setBusy(true);
    setErr("");
    try {
      if (tab === "header") {
        await onSubmitHeader({
          player: player.trim() || undefined,
          white: white.trim() || undefined,
          black: black.trim() || undefined,
          event: event.trim() || undefined,
          site: site.trim() || undefined,
          dateMin: dateMin.trim() || undefined,
          dateMax: dateMax.trim() || undefined,
          eloMin: eloMin ? Number(eloMin) : undefined,
          eloMax: eloMax ? Number(eloMax) : undefined,
          ecoMin: ecoMin.trim().toUpperCase() || undefined,
          ecoMax: ecoMax.trim().toUpperCase() || undefined,
          result: result || undefined,
          flags: flags.trim() || undefined,
          filterOp,
        });
      } else if (tab === "position") {
        await onSubmitPosition({
          fen: posFen.trim() || currentFen,
          searchType: posType,
          inVariations: posInVars,
          ignoreColors: posIgnoreColors,
          filterOp,
        });
      } else {
        await onSubmitMaterial({
          ...bounds,
          minMove: matMinMove,
          maxMove: matMaxMove,
          matchLength: matMatchLength,
          bishops: matBishops,
          diffMin: matDiffMin,
          diffMax: matDiffMax,
          ignoreColors: matIgnoreColors,
          patterns: matPatterns.filter((p) => p.piece),
          filterOp,
        });
      }
      onClose();
    } catch (ex) {
      setErr(ex instanceof Error ? ex.message : String(ex));
    } finally {
      setBusy(false);
    }
  };

  return (
    <dialog
      ref={ref}
      className="modal modal-wide"
      aria-labelledby="search-dialog-title"
      onCancel={(e) => {
        e.preventDefault();
        onClose();
      }}
    >
      <div className="modal-header">
        <div className="pane-title-group" style={{ gap: 10 }}>
          <h2 id="search-dialog-title">Search Database</h2>
          <div className="tab-strip" role="tablist" aria-label="Search type">
            <button
              type="button"
              role="tab"
              aria-selected={tab === "header"}
              className={`tab-btn ${tab === "header" ? "active" : ""}`}
              onClick={() => setTab("header")}
            >
              Header
            </button>
            <button
              type="button"
              role="tab"
              aria-selected={tab === "position"}
              className={`tab-btn ${tab === "position" ? "active" : ""}`}
              onClick={() => setTab("position")}
            >
              Position
            </button>
            <button
              type="button"
              role="tab"
              aria-selected={tab === "material"}
              className={`tab-btn ${tab === "material" ? "active" : ""}`}
              onClick={() => setTab("material")}
            >
              Material
            </button>
          </div>
        </div>
        <button
          type="button"
          className="btn btn-icon"
          aria-label="Close search dialog"
          onClick={onClose}
        >
          ×
        </button>
      </div>

      <form onSubmit={handleSubmit}>
        <div className="modal-body">
          {err && (
            <div style={{ color: "var(--danger)", marginBlockEnd: 10 }}>
              {err}
            </div>
          )}

          {tab === "header" && (
            <div className="form-grid">
              <label className="field" style={{ gridColumn: "span 2" }}>
                Player (either color)
                <NameAutocompleteInput
                  baseId={baseId}
                  nameType="player"
                  value={player}
                  onChange={setPlayer}
                  placeholder='e.g. Tal, M*  or  "Tal, Mikhail"  or  Carlsen'
                />
                <span className="field-hint">
                  Use <code>*</code> / <code>?</code> for anchored wildcards (e.g. <code>Tal, M*</code>), quotes for exact match, or plain text for substring.
                </span>
              </label>

              <label className="field">
                White
                <NameAutocompleteInput
                  baseId={baseId}
                  nameType="player"
                  value={white}
                  onChange={setWhite}
                  placeholder="White player"
                />
              </label>
              <label className="field">
                Black
                <NameAutocompleteInput
                  baseId={baseId}
                  nameType="player"
                  value={black}
                  onChange={setBlack}
                  placeholder="Black player"
                />
              </label>

              <label className="field">
                Event
                <NameAutocompleteInput
                  baseId={baseId}
                  nameType="event"
                  value={event}
                  onChange={setEvent}
                  placeholder="Tournament / Event"
                />
              </label>
              <label className="field">
                Site
                <NameAutocompleteInput
                  baseId={baseId}
                  nameType="site"
                  value={site}
                  onChange={setSite}
                  placeholder="City / Country"
                />
              </label>

              <label className="field">
                Elo Min
                <input
                  type="number"
                  value={eloMin}
                  onChange={(e) => setEloMin(e.target.value)}
                  placeholder="e.g. 2600"
                />
              </label>
              <label className="field">
                Elo Max
                <input
                  type="number"
                  value={eloMax}
                  onChange={(e) => setEloMax(e.target.value)}
                  placeholder="e.g. 2900"
                />
              </label>

              <label className="field">
                Date Min (YYYY.MM.DD)
                <input
                  value={dateMin}
                  onChange={(e) => setDateMin(e.target.value)}
                  placeholder="2020.01.01"
                />
              </label>
              <label className="field">
                Date Max (YYYY.MM.DD)
                <input
                  value={dateMax}
                  onChange={(e) => setDateMax(e.target.value)}
                  placeholder="2026.12.31"
                />
              </label>

              <label className="field">
                ECO Min
                <input
                  value={ecoMin}
                  onChange={(e) => setEcoMin(e.target.value)}
                  placeholder="B90"
                />
              </label>
              <label className="field">
                ECO Max
                <input
                  value={ecoMax}
                  onChange={(e) => setEcoMax(e.target.value)}
                  placeholder="B99"
                />
              </label>

              <label className="field">
                Result
                <select
                  value={result}
                  onChange={(e) => setResult(e.target.value)}
                >
                  <option value="">Any result</option>
                  <option value="1">1-0 (White wins)</option>
                  <option value="0">0-1 (Black wins)</option>
                  <option value="=">1/2-1/2 (Draw)</option>
                  <option value="10">Decisive (1-0 or 0-1)</option>
                </select>
              </label>

              <label className="field">
                SCID Flags
                <input
                  value={flags}
                  onChange={(e) => setFlags(e.target.value)}
                  placeholder="e.g. W, B, T"
                />
              </label>
            </div>
          )}

          {tab === "position" && (
            <div className="form-grid">
              <label className="field" style={{ gridColumn: "span 2" }}>
                <span style={{ display: "flex", justifyContent: "space-between", alignItems: "center" }}>
                  <span>Target Position (FEN)</span>
                  <button
                    type="button"
                    className="btn"
                    style={{ padding: "1px 7px", fontSize: 11 }}
                    onClick={() => setPosFen(currentFen)}
                  >
                    Use Current Board
                  </button>
                </span>
                <input
                  className="num"
                  value={posFen}
                  onChange={(e) => setPosFen(e.target.value)}
                  placeholder="Paste FEN or use current board"
                />
              </label>

              <label className="field" style={{ gridColumn: "span 2" }}>
                Match Scope
                <select
                  value={posType}
                  onChange={(e) =>
                    setPosType(e.target.value as "exact" | "pawns" | "files" | "material")
                  }
                >
                  <option value="exact">Exact Position (all pieces + side to move)</option>
                  <option value="pawns">Pawn Structure (exact pawn squares)</option>
                  <option value="files">Pawn Files (same pawn counts per file)</option>
                  <option value="material">Same Exact Material Balance</option>
                </select>
              </label>

              <label className="check-field">
                <input
                  type="checkbox"
                  checked={posInVars}
                  onChange={(e) => setPosInVars(e.target.checked)}
                />
                <span>Also search inside variations</span>
              </label>

              <label className="check-field">
                <input
                  type="checkbox"
                  checked={posIgnoreColors}
                  onChange={(e) => setPosIgnoreColors(e.target.checked)}
                />
                <span>Ignore colors (match flipped board too)</span>
              </label>
            </div>
          )}

          {tab === "material" && (
            <div className="material-search-wrap">
              <div className="preset-chips">
                {MATERIAL_PRESETS.map((p) => (
                  <button
                    key={p.id}
                    type="button"
                    className="btn"
                    style={{ fontSize: 11.5, padding: "2px 8px" }}
                    onClick={() => applyPreset(p)}
                  >
                    {p.label}
                  </button>
                ))}
              </div>

              <div className="material-grid">
                <div className="material-grid-head">Piece</div>
                <div className="material-grid-head">White (Min – Max)</div>
                <div className="material-grid-head">Black (Min – Max)</div>
                {PIECE_ROWS.map((row) => (
                  <div key={row.label} className="material-grid-row">
                    <span className="material-piece-label">{row.label}</span>
                    <div className="range-pair">
                      <input
                        type="number"
                        min={0}
                        max={row.cap}
                        aria-label={`${row.label} White min`}
                        value={bounds[row.wMin]}
                        onChange={(e) =>
                          setBounds((b) => ({
                            ...b,
                            [row.wMin]: Number(e.target.value) || 0,
                          }))
                        }
                      />
                      <span>–</span>
                      <input
                        type="number"
                        min={0}
                        max={row.cap}
                        aria-label={`${row.label} White max`}
                        value={bounds[row.wMax]}
                        onChange={(e) =>
                          setBounds((b) => ({
                            ...b,
                            [row.wMax]: Number(e.target.value) || 0,
                          }))
                        }
                      />
                    </div>
                    <div className="range-pair">
                      <input
                        type="number"
                        min={0}
                        max={row.cap}
                        aria-label={`${row.label} Black min`}
                        value={bounds[row.bMin]}
                        onChange={(e) =>
                          setBounds((b) => ({
                            ...b,
                            [row.bMin]: Number(e.target.value) || 0,
                          }))
                        }
                      />
                      <span>–</span>
                      <input
                        type="number"
                        min={0}
                        max={row.cap}
                        aria-label={`${row.label} Black max`}
                        value={bounds[row.bMax]}
                        onChange={(e) =>
                          setBounds((b) => ({
                            ...b,
                            [row.bMax]: Number(e.target.value) || 0,
                          }))
                        }
                      />
                    </div>
                  </div>
                ))}
              </div>

              <div className="form-grid" style={{ marginBlockStart: 10 }}>
                <label className="field">
                  Bishop Colors (1v1)
                  <select
                    value={matBishops}
                    onChange={(e) =>
                      setMatBishops(e.target.value as "any" | "same" | "opposite")
                    }
                  >
                    <option value="any">Any</option>
                    <option value="same">Same-colored bishops</option>
                    <option value="opposite">Opposite-colored bishops</option>
                  </select>
                </label>

                <label className="field">
                  Material Diff (White − Black)
                  <div className="range-pair">
                    <input
                      type="number"
                      min={-40}
                      max={40}
                      value={matDiffMin}
                      onChange={(e) => setMatDiffMin(Number(e.target.value))}
                    />
                    <span>to</span>
                    <input
                      type="number"
                      min={-40}
                      max={40}
                      value={matDiffMax}
                      onChange={(e) => setMatDiffMax(Number(e.target.value))}
                    />
                  </div>
                </label>

                <label className="field">
                  Move Range (Min – Max)
                  <div className="range-pair">
                    <input
                      type="number"
                      min={0}
                      max={999}
                      value={matMinMove}
                      onChange={(e) => setMatMinMove(Number(e.target.value))}
                    />
                    <span>–</span>
                    <input
                      type="number"
                      min={1}
                      max={999}
                      value={matMaxMove}
                      onChange={(e) => setMatMaxMove(Number(e.target.value))}
                    />
                  </div>
                </label>

                <label className="field">
                  Min Consecutive Plies
                  <div style={{ display: "flex", gap: 10, alignItems: "center" }}>
                    <input
                      type="number"
                      min={1}
                      max={50}
                      style={{ inlineSize: 70 }}
                      value={matMatchLength}
                      onChange={(e) =>
                        setMatMatchLength(Math.max(1, Number(e.target.value) || 1))
                      }
                    />
                    <label className="check-field" style={{ margin: 0 }}>
                      <input
                        type="checkbox"
                        checked={matIgnoreColors}
                        onChange={(e) => setMatIgnoreColors(e.target.checked)}
                      />
                      <span>Ignore colors</span>
                    </label>
                  </div>
                </label>
              </div>

              <div className="pattern-section">
                <div className="pattern-head">
                  <span>Piece Placement Patterns ({matPatterns.length})</span>
                  <button
                    type="button"
                    className="btn"
                    style={{ fontSize: 11, padding: "2px 8px" }}
                    onClick={() =>
                      setMatPatterns((prev) => [
                        ...prev,
                        { piece: "wp", file: "d", rank: "", exclude: false },
                      ])
                    }
                  >
                    + Add Pattern
                  </button>
                </div>
                {matPatterns.map((pat, idx) => (
                  <div key={idx} className="pattern-row">
                    <select
                      aria-label="Include or exclude"
                      value={pat.exclude ? "no" : "yes"}
                      onChange={(e) =>
                        setMatPatterns((prev) =>
                          prev.map((p, i) =>
                            i === idx ? { ...p, exclude: e.target.value === "no" } : p
                          )
                        )
                      }
                    >
                      <option value="yes">Must have</option>
                      <option value="no">Must NOT have</option>
                    </select>
                    <select
                      aria-label="Piece"
                      value={pat.piece}
                      onChange={(e) =>
                        setMatPatterns((prev) =>
                          prev.map((p, i) =>
                            i === idx ? { ...p, piece: e.target.value } : p
                          )
                        )
                      }
                    >
                      <option value="wp">White Pawn</option>
                      <option value="wn">White Knight</option>
                      <option value="wb">White Bishop</option>
                      <option value="wr">White Rook</option>
                      <option value="wq">White Queen</option>
                      <option value="wk">White King</option>
                      <option value="bp">Black Pawn</option>
                      <option value="bn">Black Knight</option>
                      <option value="bb">Black Bishop</option>
                      <option value="br">Black Rook</option>
                      <option value="bq">Black Queen</option>
                      <option value="bk">Black King</option>
                    </select>
                    <select
                      aria-label="File"
                      value={pat.file ?? ""}
                      onChange={(e) =>
                        setMatPatterns((prev) =>
                          prev.map((p, i) =>
                            i === idx ? { ...p, file: e.target.value } : p
                          )
                        )
                      }
                    >
                      <option value="">Any file</option>
                      {["a", "b", "c", "d", "e", "f", "g", "h"].map((f) => (
                        <option key={f} value={f}>
                          File {f}
                        </option>
                      ))}
                    </select>
                    <select
                      aria-label="Rank"
                      value={pat.rank ?? ""}
                      onChange={(e) =>
                        setMatPatterns((prev) =>
                          prev.map((p, i) =>
                            i === idx ? { ...p, rank: e.target.value } : p
                          )
                        )
                      }
                    >
                      <option value="">Any rank</option>
                      {["1", "2", "3", "4", "5", "6", "7", "8"].map((r) => (
                        <option key={r} value={r}>
                          Rank {r}
                        </option>
                      ))}
                    </select>
                    <button
                      type="button"
                      className="btn btn-icon"
                      aria-label="Remove pattern"
                      onClick={() =>
                        setMatPatterns((prev) => prev.filter((_, i) => i !== idx))
                      }
                    >
                      ×
                    </button>
                  </div>
                ))}
              </div>
            </div>
          )}
        </div>

        <div className="modal-footer" style={{ justifyContent: "space-between" }}>
          <div style={{ display: "flex", alignItems: "center", gap: 6 }}>
            <label style={{ fontSize: 12, color: "var(--text-secondary)" }}>
              Filter:
            </label>
            <select
              aria-label="Filter combination mode"
              style={{
                padding: "4px 7px",
                borderRadius: "var(--radius-sm)",
                border: "1px solid var(--border)",
                background: "var(--bg-app)",
                color: "var(--text-primary)",
                fontSize: 12,
              }}
              value={filterOp}
              onChange={(e) =>
                setFilterOp(e.target.value as "RESET" | "AND" | "OR")
              }
            >
              <option value="RESET">New filter</option>
              <option value="AND">Restrict (AND)</option>
              <option value="OR">Add to filter (OR)</option>
            </select>
          </div>
          <div style={{ display: "flex", gap: 8 }}>
            <button
              type="button"
              className="btn"
              disabled={busy}
              onClick={async () => {
                setErr("");
                setBusy(true);
                try {
                  await onReset();
                  onClose();
                } catch (error) {
                  setErr(error instanceof Error ? error.message : String(error));
                } finally {
                  setBusy(false);
                }
              }}
            >
              Reset Filter
            </button>
            <button type="button" className="btn" onClick={onClose}>
              Cancel
            </button>
            <button type="submit" className="btn btn-primary" disabled={busy}>
              {busy ? "Searching…" : "Search"}
            </button>
          </div>
        </div>
      </form>
    </dialog>
  );
}
