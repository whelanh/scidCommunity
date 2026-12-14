import { useEffect, useMemo, useRef, useState } from "react";
import { Chessground } from "chessground";
import type { Api } from "chessground/api";
import type { DrawShape } from "chessground/draw";
import type { Key } from "chessground/types";
import { legalDestsForFen, uciToKeys } from "../chess/tree";
import { moveHintSquares } from "../eboard/reconciler";
import { PaneDragHandle } from "./DockWorkspace";

interface BoardPaneProps {
  fen: string;
  lastMoveUci: string;
  orientation: "white" | "black";
  onFlip: () => void;
  showArrows: boolean;
  onToggleArrows: () => void;
  onUserMove: (uci: string) => void;
  onStart: () => void;
  onBack: () => void;
  onForward: () => void;
  onEnd: () => void;
  onResetBoard: () => void;
  onOpenLoadDialog: () => void;
  tags: Record<string, string>;
  pgn: string;
  eco: string;
  ecoName: string;
  evalCp?: number;
  evalMate?: number;
  bestMoveUci?: string;
  topTreeMoveUci?: string;
  quizHint?: {
    revealed: boolean;
    uci?: string;
    label?: string;
    onReveal: () => void;
  };
  showCompactMoveStrip?: boolean;
  lastMoveLabel?: string;
  nextMoveLabel?: string;
  nextVarCount?: number;
  currentComment?: string;
  compactEngine?: {
    available: boolean;
    running: boolean;
    onToggle: () => void;
    depth?: number;
    scoreCp?: number;
    scoreMate?: number;
    pvSan?: string[];
    pvUci?: string[];
    error?: string;
    onPlayMoves: (ucis: string[]) => void;
  };
}

function evalToWhitePct(cp?: number, mate?: number): number {
  if (mate !== undefined) {
    return mate > 0 ? 97 : 3;
  }
  if (cp === undefined) return 50;
  // Smooth logistic mapping (similar to Lichess eval bar)
  const clamped = Math.max(-1200, Math.min(1200, cp));
  const pct = 50 + 50 * (2 / (1 + Math.exp(-0.0038 * clamped)) - 1);
  return Math.max(4, Math.min(96, pct));
}

function formatEvalShort(cp?: number, mate?: number): string {
  if (mate !== undefined) return `M${Math.abs(mate)}`;
  if (cp === undefined) return "0.0";
  const v = Math.abs(cp) / 100;
  return v >= 10 ? v.toFixed(0) : v.toFixed(1);
}

export function BoardPane({
  fen,
  lastMoveUci,
  orientation,
  onFlip,
  showArrows,
  onToggleArrows,
  onUserMove,
  onStart,
  onBack,
  onForward,
  onEnd,
  onResetBoard,
  onOpenLoadDialog,
  tags,
  pgn,
  eco,
  ecoName,
  evalCp,
  evalMate,
  bestMoveUci,
  topTreeMoveUci,
  quizHint,
  showCompactMoveStrip,
  lastMoveLabel,
  nextMoveLabel,
  nextVarCount = 0,
  currentComment,
  compactEngine,
}: BoardPaneProps) {
  const boardRef = useRef<HTMLDivElement | null>(null);
  const cgRef = useRef<Api | null>(null);
  const onUserMoveRef = useRef(onUserMove);
  onUserMoveRef.current = onUserMove;

  const copyTimerRef = useRef<number | null>(null);
  const [copiedMsg, setCopiedMsg] = useState("");
  const [pendingPromo, setPendingPromo] = useState<{
    orig: Key;
    dest: Key;
    color: "white" | "black";
  } | null>(null);
  const fenRef = useRef(fen);
  fenRef.current = fen;

  const posInfo = useMemo(() => legalDestsForFen(fen), [fen]);

  const hintRevealed = Boolean(quizHint?.revealed);
  const hintUci = quizHint?.uci;

  const shapes = useMemo<DrawShape[]>(() => {
    const list: DrawShape[] = [];
    if (showArrows) {
      if (topTreeMoveUci) {
        const keys = uciToKeys(topTreeMoveUci);
        if (keys) list.push({ orig: keys[0], dest: keys[1], brush: "blue" });
      }
      if (bestMoveUci) {
        const keys = uciToKeys(bestMoveUci);
        if (keys) list.push({ orig: keys[0], dest: keys[1], brush: "green" });
      }
    }
    if (hintRevealed && hintUci) {
      const hintKeys = moveHintSquares(hintUci, fen);
      if (hintKeys.length === 2) {
        list.push({ orig: hintKeys[0], dest: hintKeys[1], brush: "yellow" });
      }
    }
    return list;
  }, [showArrows, bestMoveUci, topTreeMoveUci, hintRevealed, hintUci, fen]);

  useEffect(() => {
    if (!boardRef.current) return;
    const api = Chessground(boardRef.current, {
      fen,
      orientation,
      coordinates: true,
      animation: { enabled: true, duration: 140 },
      highlight: { lastMove: true, check: true },
      movable: {
        free: false,
        color: posInfo.turnColor,
        dests: posInfo.dests,
        showDests: true,
        events: {
          after: (orig: Key, dest: Key) => {
            const piece = api.state.pieces.get(dest);
            const isPromo =
              piece?.role === "pawn" && (dest[1] === "8" || dest[1] === "1");
            if (isPromo) {
              setPendingPromo({
                orig,
                dest,
                color: piece.color,
              });
              return;
            }
            onUserMoveRef.current(`${orig}${dest}`);
          },
        },
      },
      drawable: {
        enabled: true,
        visible: true,
        autoShapes: shapes,
      },
    });
    cgRef.current = api;

    const ro = new ResizeObserver(() => {
      api.redrawAll();
    });
    ro.observe(boardRef.current);

    return () => {
      ro.disconnect();
      api.destroy();
      cgRef.current = null;
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  useEffect(() => {
    setPendingPromo(null);
    const api = cgRef.current;
    if (!api) return;
    api.set({
      fen,
      orientation,
      turnColor: posInfo.turnColor,
      lastMove: uciToKeys(lastMoveUci),
      check: posInfo.inCheck ? posInfo.turnColor : false,
      movable: {
        color: posInfo.turnColor,
        dests: posInfo.dests,
      },
    });
  }, [fen, orientation, lastMoveUci, posInfo]);

  useEffect(() => {
    cgRef.current?.setAutoShapes(shapes);
  }, [shapes]);

  const cancelPromo = () => {
    setPendingPromo(null);
    const api = cgRef.current;
    if (api) {
      api.set({
        fen: fenRef.current,
        turnColor: posInfo.turnColor,
        movable: { color: posInfo.turnColor, dests: posInfo.dests },
      });
    }
  };

  useEffect(() => {
    if (!pendingPromo) return;
    const onKey = (e: KeyboardEvent) => {
      if (e.key === "Escape") {
        e.preventDefault();
        cancelPromo();
      }
    };
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  }, [pendingPromo]);

  const choosePromo = (role: "q" | "r" | "b" | "n") => {
    if (!pendingPromo) return;
    const { orig, dest } = pendingPromo;
    setPendingPromo(null);
    onUserMoveRef.current(`${orig}${dest}${role}`);
  };

  const whiteName = tags.White || "White";
  const blackName = tags.Black || "Black";
  const whiteElo = tags.WhiteElo || "";
  const blackElo = tags.BlackElo || "";

  const topPlayer =
    orientation === "white"
      ? { name: blackName, elo: blackElo, color: "●", side: "black" as const }
      : { name: whiteName, elo: whiteElo, color: "○", side: "white" as const };
  const bottomPlayer =
    orientation === "white"
      ? { name: whiteName, elo: whiteElo, color: "○", side: "white" as const }
      : { name: blackName, elo: blackElo, color: "●", side: "black" as const };
  const isWhiteTurn = posInfo.turnColor === "white";

  const whitePct = evalToWhitePct(evalCp, evalMate);
  const whiteAhead =
    evalMate !== undefined ? evalMate > 0 : (evalCp ?? 0) >= 0;
  const evalText = formatEvalShort(evalCp, evalMate);

  useEffect(() => {
    return () => {
      if (copyTimerRef.current !== null) {
        window.clearTimeout(copyTimerRef.current);
      }
    };
  }, []);

  const copyText = async (label: string, text: string) => {
    if (copyTimerRef.current !== null) {
      window.clearTimeout(copyTimerRef.current);
      copyTimerRef.current = null;
    }
    try {
      await navigator.clipboard.writeText(text);
      setCopiedMsg(`${label} copied`);
    } catch {
      setCopiedMsg("Copy failed");
    }
    copyTimerRef.current = window.setTimeout(() => {
      setCopiedMsg("");
      copyTimerRef.current = null;
    }, 1400);
  };

  return (
    <section className="pane board-pane" aria-label="Chessboard">
      <div className="pane-header">
        <div className="pane-title-group">
          <PaneDragHandle paneId="board" />
          <span className="pane-title">Board</span>
          {eco && (
            <span className="board-header-eco" title={ecoName}>
              <span className="eco-code">{eco}</span>
              {ecoName && <span className="eco-name">{ecoName}</span>}
            </span>
          )}
        </div>
        <div style={{ display: "flex", alignItems: "center", gap: 6, flexShrink: 0 }}>
          {copiedMsg && <span className="badge">{copiedMsg}</span>}
          <span
            className={`turn-pill ${posInfo.turnColor}`}
            title={isWhiteTurn ? "White to move" : "Black to move"}
          >
            <span className="turn-swatch" aria-hidden="true" />
            {isWhiteTurn ? "White to move" : "Black to move"}
          </span>
        </div>
      </div>

      <div className="board-pane-body">
        {compactEngine && compactEngine.available && (
          <div className="board-engine-strip" aria-label="Compact engine evaluation">
            <button
              type="button"
              className={`btn ${compactEngine.running ? "btn-primary" : ""}`}
              onClick={compactEngine.onToggle}
              title={compactEngine.running ? "Stop engine" : "Start engine"}
            >
              {compactEngine.running ? "Stop" : "SF"}
            </button>
            {compactEngine.running ? (
              compactEngine.depth !== undefined ? (
                <>
                  <span className="board-engine-score num">
                    {compactEngine.scoreMate !== undefined
                      ? `${compactEngine.scoreMate > 0 ? "+" : "-"}M${Math.abs(compactEngine.scoreMate)}`
                      : compactEngine.scoreCp !== undefined
                        ? `${compactEngine.scoreCp > 0 ? "+" : ""}${(compactEngine.scoreCp / 100).toFixed(2)}`
                        : "—"}
                  </span>
                  <span className="board-engine-depth num">
                    d{compactEngine.depth}
                  </span>
                  <button
                    type="button"
                    className="board-engine-pv num"
                    title="Play top engine move"
                    onClick={() => {
                      const first = compactEngine.pvUci?.[0];
                      if (first) compactEngine.onPlayMoves([first]);
                    }}
                  >
                    {(compactEngine.pvSan?.length
                      ? compactEngine.pvSan
                      : compactEngine.pvUci ?? []
                    )
                      .slice(0, 6)
                      .join(" ")}
                  </button>
                </>
              ) : (
                <span className="board-engine-idle">Analyzing…</span>
              )
            ) : compactEngine.error ? (
              <span
                className="board-engine-idle"
                style={{ color: "var(--danger)" }}
                title={compactEngine.error}
              >
                {compactEngine.error}
              </span>
            ) : (
              <span className="board-engine-idle">Tap SF for engine eval</span>
            )}
          </div>
        )}

        <div
          className={`player-strip ${posInfo.turnColor === topPlayer.side ? "active-turn" : ""}`}
        >
          <span className="player-name">
            {topPlayer.color} {topPlayer.name}
          </span>
          {topPlayer.elo && <span className="player-elo num">{topPlayer.elo}</span>}
        </div>

        <div className="board-stage">
          <div
            className={`eval-bar ${orientation === "black" ? "flipped" : ""}`}
            title={`Evaluation: ${evalMate !== undefined ? `Mate ${evalMate}` : `${((evalCp ?? 0) / 100).toFixed(2)}`}`}
          >
            <div
              className="eval-fill-white"
              style={{ blockSize: `${whitePct}%` }}
            />
            {!whiteAhead && (
              <span
                className={`eval-label ${orientation === "white" ? "top" : "bottom"}`}
              >
                {evalText}
              </span>
            )}
            {whiteAhead && (
              <span
                className={`eval-label ${orientation === "white" ? "bottom" : "top"}`}
              >
                {evalText}
              </span>
            )}
          </div>

          <div className="cg-frame">
            <div ref={boardRef} className="cg-wrap" />
            {pendingPromo && (
              <div
                className="promo-backdrop"
                role="dialog"
                aria-label="Choose promotion piece"
                onClick={cancelPromo}
              >
                <div
                  className="promo-picker"
                  onClick={(e) => e.stopPropagation()}
                >
                  {(
                    [
                      { role: "q", label: "Queen", w: "♕", b: "♛" },
                      { role: "r", label: "Rook", w: "♖", b: "♜" },
                      { role: "b", label: "Bishop", w: "♗", b: "♝" },
                      { role: "n", label: "Knight", w: "♘", b: "♞" },
                    ] as const
                  ).map((p) => (
                    <button
                      key={p.role}
                      type="button"
                      className="promo-btn"
                      title={`Promote to ${p.label}`}
                      aria-label={`Promote to ${p.label}`}
                      onClick={() => choosePromo(p.role)}
                    >
                      <span className="promo-glyph" aria-hidden="true">
                        {pendingPromo.color === "white" ? p.w : p.b}
                      </span>
                      <span className="promo-name">{p.label}</span>
                    </button>
                  ))}
                </div>
              </div>
            )}
          </div>
        </div>

        <div className="board-footer">
          <div
            className={`player-strip ${posInfo.turnColor === bottomPlayer.side ? "active-turn" : ""}`}
          >
            <span className="player-name">
              {bottomPlayer.color} {bottomPlayer.name}
            </span>
            {bottomPlayer.elo && (
              <span className="player-elo num">{bottomPlayer.elo}</span>
            )}
          </div>

          {showCompactMoveStrip && currentComment && (
            <div className="board-comment-strip" title={currentComment}>
              {currentComment}
            </div>
          )}

          {showCompactMoveStrip && (lastMoveLabel || nextMoveLabel) && (
            <div className="board-move-strip" aria-label="Current and next game move">
              <span className="board-move-prev num">
                {lastMoveLabel ? `Last: ${lastMoveLabel}` : "Start"}
              </span>
              {nextMoveLabel ? (
                <button
                  type="button"
                  className="board-move-next num"
                  onClick={onForward}
                  title="Step forward to next game move"
                >
                  Next: <strong>{nextMoveLabel}</strong>
                  {nextVarCount > 0 ? ` (+${nextVarCount})` : ""}
                </button>
              ) : (
                <span className="board-move-end">End of line</span>
              )}
            </div>
          )}

          <div className="transport-bar">
            <div className="transport-group">
              <button
                type="button"
                className="btn btn-icon"
                onClick={onStart}
                title="Start (Home)"
              >
                |&lt;
              </button>
              <button
                type="button"
                className="btn btn-icon"
                onClick={onBack}
                title="Back (←)"
              >
                &lt;
              </button>
              <button
                type="button"
                className="btn btn-icon"
                onClick={onForward}
                title="Forward (→)"
              >
                &gt;
              </button>
              <button
                type="button"
                className="btn btn-icon"
                onClick={onEnd}
                title="End (End)"
              >
                &gt;|
              </button>
            </div>

            <div className="transport-group">
              <button
                type="button"
                className="btn"
                onClick={onFlip}
                title="Flip board (f)"
              >
                Flip
              </button>
              <button
                type="button"
                className={`btn ${showArrows ? "btn-active" : ""}`}
                onClick={onToggleArrows}
                title="Toggle engine & tree arrows"
              >
                Arrows
              </button>
              {quizHint && (
                <button
                  type="button"
                  className={`btn ${quizHint.revealed ? "btn-active" : ""}`}
                  onClick={quizHint.onReveal}
                  disabled={quizHint.revealed}
                  title="Reveal the next game move (or lift & hold your king for 1s on an e-board)"
                >
                  {quizHint.revealed && quizHint.label
                    ? `Hint: ${quizHint.label}`
                    : "Hint"}
                </button>
              )}
              <button
                type="button"
                className="btn"
                onClick={onResetBoard}
                title="Clear to starting position"
              >
                New
              </button>
              <button
                type="button"
                className="btn"
                onClick={onOpenLoadDialog}
                title="Paste a FEN position or PGN game"
              >
                Load…
              </button>
              <button
                type="button"
                className="btn"
                onClick={() => copyText("FEN", fen)}
                title="Copy current FEN"
              >
                FEN
              </button>
              {pgn && (
                <button
                  type="button"
                  className="btn"
                  onClick={() => copyText("PGN", pgn)}
                  title="Copy full PGN"
                >
                  PGN
                </button>
              )}
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}
