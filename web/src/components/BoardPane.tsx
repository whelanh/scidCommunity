import { useEffect, useMemo, useRef, useState } from "react";
import { Chessground } from "chessground";
import type { Api } from "chessground/api";
import type { DrawShape } from "chessground/draw";
import type { Key } from "chessground/types";
import {
  EVAL_BUDGET_OPTIONS,
  type QuizFeedback,
  type QuizScoreTotals,
} from "../chess/quiz";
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
  commentShapes?: DrawShape[];
  threat?: {
    available: boolean;
    loading: boolean;
    active: boolean;
    uci?: string;
    label?: string;
    scoreText?: string;
    error?: string;
    onToggle: () => void;
  };
  quizHint?: {
    revealed: boolean;
    uci?: string;
    label?: string;
    onReveal: () => void;
  };
  quizStatus?: {
    quizColor: "white" | "black";
    isPlayersTurn: boolean;
    hasNextMove: boolean;
    atCompletedEnd: boolean;
    totals: QuizScoreTotals;
    feedback: QuizFeedback | null;
    autoStepFirstPly: boolean;
    engineAvailable?: boolean;
    engineCheckEnabled?: boolean;
    evalBudgetMs?: number;
    onToggleSide: () => void;
    onResetScore: () => void;
    onToggleAutoStep: () => void;
    onToggleEngineCheck?: () => void;
    onChangeEvalBudgetMs?: (ms: number) => void;
  };
  gameNav?: {
    currentIndex: number | null;
    total: number;
    canPrev: boolean;
    canNext: boolean;
    canRandom: boolean;
    loading: boolean;
    onPrev: () => void;
    onNext: () => void;
    onRandom: () => void;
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
  commentShapes,
  threat,
  quizHint,
  quizStatus,
  gameNav,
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
      if (commentShapes && commentShapes.length > 0) {
        list.push(...commentShapes);
      }
      if (topTreeMoveUci) {
        const keys = uciToKeys(topTreeMoveUci);
        if (keys) list.push({ orig: keys[0], dest: keys[1], brush: "blue" });
      }
      if (bestMoveUci) {
        const keys = uciToKeys(bestMoveUci);
        if (keys) list.push({ orig: keys[0], dest: keys[1], brush: "green" });
      }
    }
    if (threat?.active && threat.uci) {
      const threatKeys = uciToKeys(threat.uci);
      if (threatKeys) {
        list.push({ orig: threatKeys[0], dest: threatKeys[1], brush: "red" });
      }
    }
    if (hintRevealed && hintUci) {
      const hintKeys = moveHintSquares(hintUci, fen);
      if (hintKeys.length === 2) {
        list.push({ orig: hintKeys[0], dest: hintKeys[1], brush: "yellow" });
      }
    }
    return list;
  }, [showArrows, commentShapes, bestMoveUci, topTreeMoveUci, threat?.active, threat?.uci, hintRevealed, hintUci, fen]);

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

          {quizStatus && (
            <div className="board-quiz-strip" aria-label="Quiz status">
              <div className="quiz-strip-meta">
                <button
                  type="button"
                  className="quiz-side-btn"
                  onClick={quizStatus.onToggleSide}
                  title={`Guessing as ${quizStatus.quizColor === "white" ? "White" : "Black"} (click to switch side)`}
                >
                  <span
                    className={`quiz-side-dot ${quizStatus.quizColor}`}
                    aria-hidden="true"
                  />
                  {quizStatus.quizColor === "white" ? "White" : "Black"}
                </button>
                <span
                  className="quiz-score num"
                  title={
                    quizStatus.totals.attempts > 0
                      ? `${quizStatus.totals.correct} mainline, ${quizStatus.totals.strongAlt} strong alt, ${quizStatus.totals.playableAlt} playable, ${quizStatus.totals.hinted} hinted, ${quizStatus.totals.sideline} sideline, ${quizStatus.totals.offMainline} off-mainline (${quizStatus.totals.attempts} position${quizStatus.totals.attempts === 1 ? "" : "s"} — first attempt per position)`
                      : "Quiz score (first attempt per position)"
                  }
                >
                  {quizStatus.totals.attempts > 0
                    ? `${quizStatus.totals.correct + quizStatus.totals.strongAlt}/${quizStatus.totals.attempts} (${quizStatus.totals.accuracyPct}%)`
                    : "0/0"}
                  {quizStatus.totals.strongAlt > 0 && (
                    <span className="quiz-score-sub">
                      {` · ${quizStatus.totals.strongAlt} alt`}
                    </span>
                  )}
                  {quizStatus.totals.playableAlt > 0 && (
                    <span className="quiz-score-sub">
                      {` · ${quizStatus.totals.playableAlt} ok`}
                    </span>
                  )}
                  {quizStatus.totals.hinted > 0 && (
                    <span className="quiz-score-sub">
                      {` · ${quizStatus.totals.hinted} hint`}
                    </span>
                  )}
                  {quizStatus.totals.sideline > 0 && (
                    <span className="quiz-score-sub">
                      {` · ${quizStatus.totals.sideline} var`}
                    </span>
                  )}
                </span>
                {quizStatus.totals.attempts > 0 && (
                  <button
                    type="button"
                    className="quiz-mini-btn"
                    onClick={quizStatus.onResetScore}
                    aria-label="Reset quiz score"
                    title="Reset quiz session score"
                  >
                    ↺
                  </button>
                )}
              </div>

              <div
                className="quiz-strip-feedback"
                role="status"
                aria-live="polite"
              >
                {quizStatus.feedback ? (
                  <>
                    <span
                      key={quizStatus.feedback.id}
                      className={`quiz-pill ${
                        quizStatus.feedback.outcome === "correct" ||
                        quizStatus.feedback.outcome === "strong-alt"
                          ? "quiz-pill-good"
                          : quizStatus.feedback.outcome === "off-mainline"
                            ? "quiz-pill-miss"
                            : "quiz-pill-warn"
                      }`}
                    >
                      {quizStatus.feedback.outcome === "correct"
                        ? `✓ Mainline: ${quizStatus.feedback.playedSan}`
                        : quizStatus.feedback.outcome === "strong-alt"
                          ? `✓ Strong alt: ${quizStatus.feedback.playedSan}`
                          : quizStatus.feedback.outcome === "playable-alt"
                            ? `~ Playable: ${quizStatus.feedback.playedSan}`
                            : quizStatus.feedback.outcome === "hinted"
                              ? `★ Hinted: ${quizStatus.feedback.playedSan}`
                              : quizStatus.feedback.outcome === "sideline"
                                ? `~ Sideline: ${quizStatus.feedback.playedSan}`
                                : `✗ Off-mainline: ${quizStatus.feedback.playedSan}`}
                      {quizStatus.feedback.engineCheck?.status === "checking" &&
                        " · Checking…"}
                      {quizStatus.feedback.engineCheck?.status === "done" &&
                        quizStatus.feedback.engineCheck.deltaWinPct !== undefined &&
                        ` (${quizStatus.feedback.engineCheck.deltaWinPct <= 0 ? `+${Math.abs(quizStatus.feedback.engineCheck.deltaWinPct).toFixed(1)}%` : `-${quizStatus.feedback.engineCheck.deltaWinPct.toFixed(1)}%`})`}
                      {quizStatus.feedback.engineCheck?.status === "error" &&
                        " · eval failed"}
                    </span>
                    {(quizStatus.feedback.outcome === "off-mainline" ||
                      quizStatus.feedback.outcome === "playable-alt" ||
                      quizStatus.feedback.outcome === "sideline") && (
                      <button
                        type="button"
                        className="quiz-retry-btn"
                        onClick={onBack}
                        title="Step back to retry this position"
                      >
                        Back
                      </button>
                    )}
                    {(quizStatus.feedback.outcome === "correct" ||
                      quizStatus.feedback.outcome === "strong-alt" ||
                      quizStatus.feedback.outcome === "hinted") &&
                      !quizStatus.hasNextMove &&
                      gameNav?.canNext && (
                        <button
                          type="button"
                          className="quiz-next-btn"
                          onClick={gameNav.onNext}
                          disabled={gameNav.loading}
                          title="Load next game / position (PageDown)"
                        >
                          Next »
                        </button>
                      )}
                  </>
                ) : !quizStatus.isPlayersTurn && quizStatus.hasNextMove ? (
                  <span className="quiz-turn-hint">Opponent&rsquo;s move</span>
                ) : quizStatus.atCompletedEnd &&
                  !quizStatus.hasNextMove &&
                  gameNav?.canNext ? (
                  <>
                    <span className="quiz-turn-hint">End of line</span>
                    <button
                      type="button"
                      className="quiz-next-btn"
                      onClick={gameNav.onNext}
                      disabled={gameNav.loading}
                      title="Load next game / position (PageDown)"
                    >
                      Next »
                    </button>
                  </>
                ) : null}
              </div>

              <div className="quiz-strip-opts">
                {quizStatus.engineAvailable && quizStatus.onToggleEngineCheck && (
                  <>
                    <button
                      type="button"
                      className={`quiz-opt-btn ${quizStatus.engineCheckEnabled ? "is-on" : ""}`}
                      aria-pressed={Boolean(quizStatus.engineCheckEnabled)}
                      onClick={quizStatus.onToggleEngineCheck}
                      title="Check off-mainline Quiz guesses with a bounded engine eval (Win% full/partial credit without spoiling the mainline move)"
                    >
                      Alts
                    </button>
                    {quizStatus.engineCheckEnabled && quizStatus.onChangeEvalBudgetMs && (
                      <select
                        className="quiz-budget-select num"
                        aria-label="One-shot eval time budget"
                        value={quizStatus.evalBudgetMs ?? 600}
                        onChange={(e) =>
                          quizStatus.onChangeEvalBudgetMs?.(Number(e.target.value))
                        }
                        title="Engine time per position for alternative-move checks and Threat probes"
                      >
                        {EVAL_BUDGET_OPTIONS.map((ms) => (
                          <option key={ms} value={ms}>
                            {ms < 1000 ? `${ms}ms` : `${ms / 1000}s`}
                          </option>
                        ))}
                      </select>
                    )}
                  </>
                )}
                <button
                  type="button"
                  className={`quiz-opt-btn ${quizStatus.autoStepFirstPly ? "is-on" : ""}`}
                  aria-pressed={quizStatus.autoStepFirstPly}
                  onClick={quizStatus.onToggleAutoStep}
                  title="Auto-play move 1 on game load to highlight the opponent's previous move (skipped for 1-move drills)"
                >
                  Move 1
                </button>
              </div>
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

            {gameNav && gameNav.total > 0 && (
              <div
                className="transport-group game-nav-group"
                aria-label="Database game navigation"
              >
                <button
                  type="button"
                  className="btn btn-icon"
                  onClick={gameNav.onPrev}
                  disabled={!gameNav.canPrev || gameNav.loading}
                  aria-label="Previous game"
                  title="Previous game in active database (PageUp)"
                >
                  «
                </button>
                <span
                  className="game-nav-pos num"
                  title={
                    gameNav.currentIndex !== null
                      ? `Game ${gameNav.currentIndex + 1} of ${gameNav.total.toLocaleString()} in current database view`
                      : `${gameNav.total.toLocaleString()} games in current database view — press » or PageDown to load first`
                  }
                >
                  {gameNav.currentIndex !== null
                    ? `${gameNav.currentIndex + 1}/${gameNav.total}`
                    : `—/${gameNav.total}`}
                </span>
                <button
                  type="button"
                  className="btn btn-icon"
                  onClick={gameNav.onNext}
                  disabled={!gameNav.canNext || gameNav.loading}
                  aria-label="Next game"
                  title="Next game in active database (PageDown)"
                >
                  »
                </button>
                <button
                  type="button"
                  className="btn btn-icon"
                  onClick={gameNav.onRandom}
                  disabled={!gameNav.canRandom || gameNav.loading}
                  aria-label="Random game"
                  title="Random game in active database (r)"
                >
                  <svg
                    width="14"
                    height="14"
                    viewBox="0 0 24 24"
                    fill="none"
                    stroke="currentColor"
                    strokeWidth="2"
                    strokeLinecap="round"
                    strokeLinejoin="round"
                    aria-hidden="true"
                    style={{ display: "block" }}
                  >
                    <rect x="3" y="3" width="18" height="18" rx="3" />
                    <circle cx="8.5" cy="8.5" r="1.3" fill="currentColor" stroke="none" />
                    <circle cx="15.5" cy="8.5" r="1.3" fill="currentColor" stroke="none" />
                    <circle cx="12" cy="12" r="1.3" fill="currentColor" stroke="none" />
                    <circle cx="8.5" cy="15.5" r="1.3" fill="currentColor" stroke="none" />
                    <circle cx="15.5" cy="15.5" r="1.3" fill="currentColor" stroke="none" />
                  </svg>
                </button>
              </div>
            )}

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
              {threat?.available && (
                <button
                  type="button"
                  className={`btn ${threat.active ? "btn-danger" : ""}`}
                  disabled={threat.loading}
                  onClick={threat.onToggle}
                  title={
                    threat.error
                      ? `Threat probe failed: ${threat.error}`
                      : threat.active && threat.label
                        ? `Threat: ${threat.label}${threat.scoreText ? ` (${threat.scoreText})` : ""} — click to clear`
                        : "What's the Threat? Run a quick null-move engine probe to see the opponent's threat"
                  }
                >
                  {threat.loading
                    ? "Threat…"
                    : threat.active && threat.label
                      ? `⚠ ${threat.label}`
                      : "Threat"}
                </button>
              )}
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
