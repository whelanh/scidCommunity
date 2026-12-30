import { useMemo, useState, type MouseEvent } from "react";
import {
  evalToChartValue,
  extractMainlineSeries,
  formatClockLabel,
  formatEvalLabel,
  type MainlinePoint,
} from "../chess/commentTags";
import type { GameTree } from "../chess/tree";

interface EvalGraphProps {
  tree: GameTree;
  currentNodeId: string;
  onSelectNode: (nodeId: string) => void;
}

const SVG_W = 600;
const SVG_H = 88;
const PAD_Y = 6;
const MID_Y = SVG_H / 2;
const HALF_H = MID_Y - PAD_Y;

function moveLabel(pt: MainlinePoint): string {
  const num = Math.ceil(pt.ply / 2);
  return pt.isWhite ? `${num}. ${pt.san}` : `${num}... ${pt.san}`;
}

export function EvalGraph({ tree, currentNodeId, onSelectNode }: EvalGraphProps) {
  const series = useMemo(() => extractMainlineSeries(tree), [tree]);
  const [tab, setTab] = useState<"eval" | "clock">("eval");
  const [hoverIdx, setHoverIdx] = useState<number | null>(null);

  const mode: "eval" | "clock" =
    tab === "clock" && series.hasClocks
      ? "clock"
      : series.hasEvals
        ? "eval"
        : "clock";

  const activeIdx = useMemo(() => {
    const idx = series.points.findIndex((p) => p.nodeId === currentNodeId);
    return idx >= 0 ? idx : null;
  }, [series.points, currentNodeId]);

  if (!series.hasEvals && !series.hasClocks) return null;
  if (series.points.length === 0) return null;

  const n = series.points.length;
  const xFor = (i: number) => (n === 1 ? SVG_W / 2 : (i / (n - 1)) * SVG_W);

  // Build eval polygon/polyline across points that have [%eval]
  const evalCoords: { x: number; y: number }[] = [];
  if (mode === "eval") {
    for (let i = 0; i < n; i++) {
      const ev = series.points[i].eval;
      if (!ev) continue;
      // series.points[i].isWhite is true when White just moved (so Black is to move).
      const v = evalToChartValue(ev, !series.points[i].isWhite);
      evalCoords.push({ x: xFor(i), y: MID_Y - v * HALF_H });
    }
  }
  const evalLine = evalCoords.map((c) => `${c.x.toFixed(1)},${c.y.toFixed(1)}`).join(" ");
  const evalArea =
    evalCoords.length > 0
      ? `${evalCoords[0].x.toFixed(1)},${MID_Y} ${evalLine} ${evalCoords[evalCoords.length - 1].x.toFixed(1)},${MID_Y}`
      : "";

  // Build separate White and Black clock polylines
  const whiteClkCoords: string[] = [];
  const blackClkCoords: string[] = [];
  if (mode === "clock" && series.maxClockSec > 0) {
    const plotH = SVG_H - PAD_Y * 2;
    for (let i = 0; i < n; i++) {
      const pt = series.points[i];
      if (pt.clkSec === null) continue;
      const ratio = Math.max(0, Math.min(1, pt.clkSec / series.maxClockSec));
      const coord = `${xFor(i).toFixed(1)},${(SVG_H - PAD_Y - ratio * plotH).toFixed(1)}`;
      if (pt.isWhite) whiteClkCoords.push(coord);
      else blackClkCoords.push(coord);
    }
  }

  const indexFromPointer = (e: MouseEvent<SVGSVGElement>): number => {
    const rect = e.currentTarget.getBoundingClientRect();
    if (rect.width <= 0 || n <= 1) return 0;
    const frac = Math.max(0, Math.min(1, (e.clientX - rect.left) / rect.width));
    return Math.round(frac * (n - 1));
  };

  const inspectIdx = hoverIdx ?? activeIdx;
  const inspectPt = inspectIdx !== null ? series.points[inspectIdx] : null;
  const activeX = activeIdx !== null ? xFor(activeIdx) : null;
  const hoverX = hoverIdx !== null ? xFor(hoverIdx) : null;

  return (
    <div className="eval-graph" aria-label={mode === "eval" ? "Evaluation graph" : "Clock graph"}>
      <div className="eval-graph-head">
        <div className="eval-graph-tabs">
          {series.hasEvals && (
            <button
              type="button"
              className={`eval-graph-tab ${mode === "eval" ? "active" : ""}`}
              onClick={() => setTab("eval")}
            >
              Eval
            </button>
          )}
          {series.hasClocks && (
            <button
              type="button"
              className={`eval-graph-tab ${mode === "clock" ? "active" : ""}`}
              onClick={() => setTab("clock")}
            >
              Clock
            </button>
          )}
        </div>
        <div className="eval-graph-readout num">
          {inspectPt ? (
            <>
              <strong>{moveLabel(inspectPt)}</strong>
              {inspectPt.eval && <span> · {formatEvalLabel(inspectPt.eval)}</span>}
              {inspectPt.clkSec !== null && (
                <span> · {formatClockLabel(inspectPt.clkSec)}</span>
              )}
            </>
          ) : (
            <span className="text-muted-sm">Click to jump</span>
          )}
        </div>
      </div>

      <svg
        className="eval-graph-svg"
        viewBox={`0 0 ${SVG_W} ${SVG_H}`}
        preserveAspectRatio="none"
        role="img"
        aria-label={mode === "eval" ? "Game evaluation over plies" : "Remaining clock time over plies"}
        onMouseMove={(e) => setHoverIdx(indexFromPointer(e))}
        onMouseLeave={() => setHoverIdx(null)}
        onClick={(e) => {
          const idx = indexFromPointer(e);
          const pt = series.points[idx];
          if (pt) onSelectNode(pt.nodeId);
        }}
      >
        {mode === "eval" && (
          <>
            <line
              x1={0}
              y1={MID_Y}
              x2={SVG_W}
              y2={MID_Y}
              className="eval-graph-midline"
              vectorEffect="non-scaling-stroke"
            />
            {evalArea && (
              <>
                <clipPath id="eval-clip-above">
                  <rect x={0} y={0} width={SVG_W} height={MID_Y} />
                </clipPath>
                <clipPath id="eval-clip-below">
                  <rect x={0} y={MID_Y} width={SVG_W} height={MID_Y} />
                </clipPath>
                <polygon
                  points={evalArea}
                  className="eval-graph-area-white"
                  clipPath="url(#eval-clip-above)"
                />
                <polygon
                  points={evalArea}
                  className="eval-graph-area-black"
                  clipPath="url(#eval-clip-below)"
                />
                <polyline
                  points={evalLine}
                  className="eval-graph-line"
                  fill="none"
                  vectorEffect="non-scaling-stroke"
                />
              </>
            )}
          </>
        )}

        {mode === "clock" && (
          <>
            {whiteClkCoords.length > 0 && (
              <polyline
                points={whiteClkCoords.join(" ")}
                className="clock-graph-line-white"
                fill="none"
                vectorEffect="non-scaling-stroke"
              />
            )}
            {blackClkCoords.length > 0 && (
              <polyline
                points={blackClkCoords.join(" ")}
                className="clock-graph-line-black"
                fill="none"
                vectorEffect="non-scaling-stroke"
              />
            )}
          </>
        )}

        {hoverX !== null && (
          <line
            x1={hoverX}
            y1={0}
            x2={hoverX}
            y2={SVG_H}
            className="eval-graph-hover"
            vectorEffect="non-scaling-stroke"
          />
        )}
        {activeX !== null && (
          <line
            x1={activeX}
            y1={0}
            x2={activeX}
            y2={SVG_H}
            className="eval-graph-cursor"
            vectorEffect="non-scaling-stroke"
          />
        )}
      </svg>
    </div>
  );
}
