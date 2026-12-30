import { useCallback, useEffect, useRef, useState } from "react";
import type { Key } from "chessground/types";
import {
  classifyMoveAnnotations,
  isForwardStep,
} from "../chess/annotationCues";
import {
  quizFeedbackLedToneFor,
  type QuizFeedback,
} from "../chess/quiz";
import { ChessnutBleAdapter, ChessnutUsbAdapter } from "./chessnut";
import { ChessnutEvoAdapter } from "./chessnutEvo";
import {
  diffPlacements,
  extractPlacement,
  isOnlySideKingLifted,
  isPotentialCastleRookMove,
  moveHintSquares,
  reconcileBoardPlacement,
} from "./reconciler";
import {
  playAlertCue,
  playDisconnectCue,
  playHintCue,
  playMoveCue,
  playSyncCue,
} from "./sound";
import {
  annotationLedSquares,
  annotationLedToneFor,
  parseAnnotationLedMode,
  resolveDestinationSquare,
  sanitizeGuideDelayMs,
  type AnnotationLedMode,
} from "./studyPacing";
import type {
  EboardAdapter,
  EboardLedTone,
  EboardStatus,
  EboardTransport,
} from "./types";

export type PhysicalOrientation = "white" | "black" | "auto";

export interface EboardPrefs {
  ledsEnabled: boolean;
  guideNextMove: boolean;
  guideMoveDelayMs: number;
  guideDestDelayMs: number;
  annotationLedMode: AnnotationLedMode;
  orientation: PhysicalOrientation;
  soundEnabled: boolean;
  disconnectSoundEnabled: boolean;
  evoWsUrl: string;
}

const PREFS_STORAGE_KEY = "scid-web-eboard-prefs-v1";
const EVO_SESSION_URL_KEY = "scid-web-evo-session-url";

function setEvoSessionUrl(url: string | null): void {
  try {
    if (url) {
      sessionStorage.setItem(EVO_SESSION_URL_KEY, url);
    } else {
      sessionStorage.removeItem(EVO_SESSION_URL_KEY);
    }
  } catch {
    // ignore storage errors
  }
}

function getEvoSessionUrl(): string | null {
  try {
    const val = sessionStorage.getItem(EVO_SESSION_URL_KEY)?.trim();
    return val || null;
  } catch {
    return null;
  }
}

const DEFAULT_PREFS: EboardPrefs = {
  ledsEnabled: true,
  guideNextMove: false,
  guideMoveDelayMs: 0,
  guideDestDelayMs: 0,
  annotationLedMode: "off",
  orientation: "white",
  soundEnabled: true,
  disconnectSoundEnabled: true,
  evoWsUrl: "",
};

function parseOrientation(
  val: unknown,
  legacyFlipped: unknown
): PhysicalOrientation {
  if (val === "white" || val === "black" || val === "auto") return val;
  if (legacyFlipped === true) return "black";
  return DEFAULT_PREFS.orientation;
}

function loadPrefs(): EboardPrefs {
  try {
    const raw = localStorage.getItem(PREFS_STORAGE_KEY);
    if (!raw) return DEFAULT_PREFS;
    const parsed = JSON.parse(raw) as Partial<EboardPrefs> & {
      flipped?: boolean;
    };
    return {
      ledsEnabled: parsed.ledsEnabled ?? DEFAULT_PREFS.ledsEnabled,
      guideNextMove: parsed.guideNextMove ?? DEFAULT_PREFS.guideNextMove,
      guideMoveDelayMs: sanitizeGuideDelayMs(parsed.guideMoveDelayMs),
      guideDestDelayMs: sanitizeGuideDelayMs(parsed.guideDestDelayMs),
      annotationLedMode: parseAnnotationLedMode(parsed.annotationLedMode),
      orientation: parseOrientation(parsed.orientation, parsed.flipped),
      soundEnabled: parsed.soundEnabled ?? DEFAULT_PREFS.soundEnabled,
      disconnectSoundEnabled:
        parsed.disconnectSoundEnabled ?? DEFAULT_PREFS.disconnectSoundEnabled,
      evoWsUrl:
        typeof parsed.evoWsUrl === "string"
          ? parsed.evoWsUrl.trim()
          : DEFAULT_PREFS.evoWsUrl,
    };
  } catch {
    return DEFAULT_PREFS;
  }
}

export type EboardSyncState =
  | { kind: "idle" }
  | { kind: "synced" }
  | { kind: "mismatch"; diffSquares: Key[] };

export interface UseEboardOptions {
  /** Unique identifier for the current game + cursor node (changes on game load or navigation) */
  positionKey: string;
  currentFen: string;
  parentFen: string | null;
  /** Game epoch + node metadata for forward-step annotation LED alerts */
  gameEpoch?: number;
  nodeId?: string;
  parentNodeId?: string | null;
  lastMoveUci?: string;
  currentNags?: readonly string[];
  currentComment?: string;
  /** Current on-screen board orientation (used when physical orientation is "auto") */
  screenOrientation?: "white" | "black";
  nextMainlineUci?: string;
  /** The side the user is guessing for in Quiz mode (independent of board display flip) */
  quizColor: "white" | "black" | null;
  quizMode: boolean;
  /** Latest Quiz guess feedback, used for subtle Evo RGB confirmation LED flash */
  quizFeedback?: QuizFeedback | null;
  /** Invoked when a Quiz hint is revealed (Hint button or e-board king-lift gesture) */
  onQuizHintRevealed?: (nodeId: string) => void;
  onBoardMove: (uci: string) => void;
  onBoardTakeback: () => void;
}

export interface UseEboardResult {
  status: EboardStatus;
  syncState: EboardSyncState;
  prefs: EboardPrefs;
  effectiveFlipped: boolean;
  disconnectAlert: string | null;
  dismissDisconnectAlert: () => void;
  /** Non-null only when the last failed/dropped connection was Chessnut Evo WS */
  reconnectEvoUrl: string | null;
  usbSupported: boolean;
  bleSupported: boolean;
  wsSupported: boolean;
  quizHintRevealed: boolean;
  revealQuizHint: () => void;
  connect: (transport: EboardTransport, wsUrl?: string) => Promise<void>;
  disconnect: () => Promise<void>;
  updatePrefs: (patch: Partial<EboardPrefs>) => void;
}

const MOVE_DEBOUNCE_MS = 180;
const CASTLE_ROOK_DEFER_MS = 1200;
const MISMATCH_DEBOUNCE_MS = 450;
const KING_LIFT_HINT_MS = 1000;
// Two crisp annotation alert pulses (ON 240ms, OFF 180ms, ON 240ms, OFF 160ms)
const ANNOTATION_PULSE_ON_MS = 240;
const ANNOTATION_PULSE_GAP_MS = 180;
const ANNOTATION_PULSE_TAIL_MS = 160;
const ANNOTATION_FLASH_TOTAL_MS =
  ANNOTATION_PULSE_ON_MS +
  ANNOTATION_PULSE_GAP_MS +
  ANNOTATION_PULSE_ON_MS +
  ANNOTATION_PULSE_TAIL_MS;
// Brief single RGB confirmation pulse on Chessnut Evo after a Quiz guess
const QUIZ_FLASH_ON_MS = 450;
const QUIZ_FLASH_GAP_MS = 120;

function turnColorFromFen(fen: string): "white" | "black" {
  return fen.trim().split(/\s+/)[1] === "b" ? "black" : "white";
}

export function useEboard({
  positionKey,
  currentFen,
  parentFen,
  gameEpoch = 0,
  nodeId = "",
  parentNodeId = null,
  lastMoveUci = "",
  currentNags,
  currentComment = "",
  screenOrientation = "white",
  nextMainlineUci,
  quizColor,
  quizMode,
  quizFeedback = null,
  onQuizHintRevealed,
  onBoardMove,
  onBoardTakeback,
}: UseEboardOptions): UseEboardResult {
  const [status, setStatus] = useState<EboardStatus>({ state: "disconnected" });
  const [syncState, setSyncState] = useState<EboardSyncState>({ kind: "idle" });
  const [prefs, setPrefs] = useState<EboardPrefs>(() => loadPrefs());
  const [quizHintRevealed, setQuizHintRevealed] = useState(false);
  const [disconnectAlert, setDisconnectAlert] = useState<string | null>(null);
  const [reconnectEvoUrl, setReconnectEvoUrl] = useState<string | null>(null);

  const usbAdapterRef = useRef<ChessnutUsbAdapter | null>(null);
  const bleAdapterRef = useRef<ChessnutBleAdapter | null>(null);
  const evoAdapterRef = useRef<ChessnutEvoAdapter | null>(null);
  const activeAdapterRef = useRef<EboardAdapter | null>(null);

  if (!usbAdapterRef.current) usbAdapterRef.current = new ChessnutUsbAdapter();
  if (!bleAdapterRef.current) bleAdapterRef.current = new ChessnutBleAdapter();
  if (!evoAdapterRef.current) evoAdapterRef.current = new ChessnutEvoAdapter();

  const usbSupported = usbAdapterRef.current.isSupported();
  const bleSupported = bleAdapterRef.current.isSupported();
  const wsSupported = evoAdapterRef.current.isSupported();

  // Keep latest values in refs for async hardware callbacks
  const positionKeyRef = useRef(positionKey);
  positionKeyRef.current = positionKey;
  const nodeIdRef = useRef(nodeId);
  nodeIdRef.current = nodeId;
  const currentFenRef = useRef(currentFen);
  currentFenRef.current = currentFen;
  const parentFenRef = useRef(parentFen);
  parentFenRef.current = parentFen;
  const nextMainlineUciRef = useRef(nextMainlineUci);
  nextMainlineUciRef.current = nextMainlineUci;
  const lastMoveUciRef = useRef(lastMoveUci);
  lastMoveUciRef.current = lastMoveUci;
  const currentNagsRef = useRef(currentNags);
  currentNagsRef.current = currentNags;
  const currentCommentRef = useRef(currentComment);
  currentCommentRef.current = currentComment;
  const quizColorRef = useRef(quizColor);
  quizColorRef.current = quizColor;
  const quizModeRef = useRef(quizMode);
  quizModeRef.current = quizMode;
  const quizFeedbackRef = useRef(quizFeedback);
  quizFeedbackRef.current = quizFeedback;
  const onQuizHintRevealedRef = useRef(onQuizHintRevealed);
  onQuizHintRevealedRef.current = onQuizHintRevealed;
  const effectiveFlipped =
    prefs.orientation === "black" ||
    (prefs.orientation === "auto" && screenOrientation === "black");
  const effectiveFlippedRef = useRef(effectiveFlipped);
  effectiveFlippedRef.current = effectiveFlipped;
  const prefsRef = useRef(prefs);
  prefsRef.current = prefs;
  const onBoardMoveRef = useRef(onBoardMove);
  onBoardMoveRef.current = onBoardMove;
  const onBoardTakebackRef = useRef(onBoardTakeback);
  onBoardTakebackRef.current = onBoardTakeback;

  // Monotonic attempt token invalidated immediately on connect(), disconnect(), and unmount
  const attemptIdRef = useRef(0);
  const lastPlacementRef = useRef<string | null>(null);
  const moveTimerRef = useRef<number | null>(null);
  const mismatchTimerRef = useRef<number | null>(null);
  const kingLiftTimerRef = useRef<number | null>(null);
  const guideDelayTimerRef = useRef<number | null>(null);
  const guideDestTimerRef = useRef<number | null>(null);
  const annotationFlashTimersRef = useRef<number[]>([]);
  const annotationFlashActiveRef = useRef(false);
  const quizFlashTimersRef = useRef<number[]>([]);
  const quizFlashActiveRef = useRef(false);
  const lastConsumedQuizFeedbackIdRef = useRef(0);
  const prevNavRef = useRef<{ gameEpoch: number; nodeId: string | null }>({
    gameEpoch,
    nodeId: nodeId || null,
  });
  const pendingAnnotationFlashRef = useRef<{
    positionKey: string;
    tone: EboardLedTone;
    lastMoveUci: string;
    preMoveFen: string | null;
  } | null>(null);
  const pendingQuizFlashRef = useRef<{
    positionKey: string;
    tone: EboardLedTone;
    square: Key;
  } | null>(null);
  const quizHintRevealedRef = useRef(false);
  // Require the physical board to match the screen at least once per connection
  // before accepting moves or takebacks (prevents an old position on the board
  // from immediately entering a move or takeback on connect).
  const hasInitialSyncRef = useRef(false);
  const wasSyncedRef = useRef(false);
  const wasConnectedRef = useRef(false);
  const lastQueuedLedKeyRef = useRef<string>("");
  const ledWriteSeqRef = useRef(0);
  const teardownPromiseRef = useRef<Promise<void>>(Promise.resolve());

  const pushLeds = useCallback(
    (squares: readonly Key[], tone: EboardLedTone = "mismatch") => {
      const adapter = activeAdapterRef.current;
      if (!adapter) return;
      const myAttempt = attemptIdRef.current;
      const effective = prefsRef.current.ledsEnabled ? squares : [];
      const flipped = effectiveFlippedRef.current;
      const key = `${flipped ? "1" : "0"}:${tone}:${effective.join(",")}`;
      if (key === lastQueuedLedKeyRef.current) return;

      const seq = ++ledWriteSeqRef.current;
      lastQueuedLedKeyRef.current = key;
      adapter
        .setLeds(effective, flipped, tone)
        .catch(() => {
          if (
            attemptIdRef.current === myAttempt &&
            ledWriteSeqRef.current === seq
          ) {
            lastQueuedLedKeyRef.current = "";
          }
        });
    },
    []
  );

  const clearLedSequenceTimers = useCallback(() => {
    if (guideDelayTimerRef.current !== null) {
      window.clearTimeout(guideDelayTimerRef.current);
      guideDelayTimerRef.current = null;
    }
    if (guideDestTimerRef.current !== null) {
      window.clearTimeout(guideDestTimerRef.current);
      guideDestTimerRef.current = null;
    }
    if (annotationFlashTimersRef.current.length > 0) {
      for (const id of annotationFlashTimersRef.current) {
        window.clearTimeout(id);
      }
      annotationFlashTimersRef.current = [];
    }
    annotationFlashActiveRef.current = false;
    if (quizFlashTimersRef.current.length > 0) {
      for (const id of quizFlashTimersRef.current) {
        window.clearTimeout(id);
      }
      quizFlashTimersRef.current = [];
    }
    quizFlashActiveRef.current = false;
  }, []);

  const clearTimers = useCallback(() => {
    if (moveTimerRef.current !== null) {
      window.clearTimeout(moveTimerRef.current);
      moveTimerRef.current = null;
    }
    if (mismatchTimerRef.current !== null) {
      window.clearTimeout(mismatchTimerRef.current);
      mismatchTimerRef.current = null;
    }
    if (kingLiftTimerRef.current !== null) {
      window.clearTimeout(kingLiftTimerRef.current);
      kingLiftTimerRef.current = null;
    }
    const wasQuizFlashing = quizFlashActiveRef.current;
    clearLedSequenceTimers();
    if (wasQuizFlashing) {
      pushLeds([], "guide");
    }
  }, [clearLedSequenceTimers, pushLeds]);

  const isPlayersTurnInQuiz = useCallback((): boolean => {
    return (
      quizModeRef.current &&
      quizColorRef.current !== null &&
      turnColorFromFen(currentFenRef.current) === quizColorRef.current
    );
  }, []);

  const scheduleGuideSequence = useCallback(
    (moveDelayMs: number) => {
      const p = prefsRef.current;
      const nextUci = nextMainlineUciRef.current;
      const playersTurn = isPlayersTurnInQuiz();
      // In Quiz mode, keep LEDs off on the player's side (quizColor) until they
      // explicitly request a hint (king-lift gesture or Hint button), while still
      // guiding the opponent's replies automatically when Guide Next Move is on.
      const shouldShowGuide =
        Boolean(nextUci) &&
        (quizHintRevealedRef.current || (p.guideNextMove && !playersTurn));
      if (!shouldShowGuide || !nextUci) {
        pushLeds([], "guide");
        return;
      }

      const squares = moveHintSquares(nextUci, currentFenRef.current);
      // Explicit Quiz hints and opponent replies in Quiz mode always light
      // immediately without study pacing pauses.
      if (quizHintRevealedRef.current || quizModeRef.current) {
        pushLeds(squares, "guide");
        return;
      }

      const myAttempt = attemptIdRef.current;
      const myPosKey = positionKeyRef.current;

      const showStage1 = () => {
        if (
          attemptIdRef.current !== myAttempt ||
          positionKeyRef.current !== myPosKey ||
          !wasSyncedRef.current
        ) {
          return;
        }
        const destDelayMs = prefsRef.current.guideDestDelayMs;
        if (destDelayMs > 0 && squares.length === 2) {
          pushLeds([squares[0]], "guide-from");
          guideDestTimerRef.current = window.setTimeout(() => {
            guideDestTimerRef.current = null;
            if (
              attemptIdRef.current !== myAttempt ||
              positionKeyRef.current !== myPosKey ||
              !wasSyncedRef.current
            ) {
              return;
            }
            pushLeds(squares, "guide");
          }, destDelayMs);
        } else {
          pushLeds(squares, "guide");
        }
      };

      if (moveDelayMs > 0) {
        pushLeds([], "guide");
        guideDelayTimerRef.current = window.setTimeout(() => {
          guideDelayTimerRef.current = null;
          showStage1();
        }, moveDelayMs);
      } else {
        showStage1();
      }
    },
    [isPlayersTurnInQuiz, pushLeds]
  );

  const updateSyncedLeds = useCallback(() => {
    clearLedSequenceTimers();

    const p = prefsRef.current;

    const runAnnotationOrGuide = () => {
      const pending = pendingAnnotationFlashRef.current;
      if (
        pending &&
        pending.positionKey === positionKeyRef.current &&
        !quizHintRevealedRef.current
      ) {
        pendingAnnotationFlashRef.current = null;
        if (prefsRef.current.ledsEnabled && prefsRef.current.annotationLedMode !== "off") {
          const flashSquares = annotationLedSquares(
            prefsRef.current.annotationLedMode,
            pending.lastMoveUci,
            pending.preMoveFen
          );
          if (flashSquares.length > 0) {
            const myAttempt = attemptIdRef.current;
            const myPosKey = positionKeyRef.current;
            const isStillValid = () =>
              attemptIdRef.current === myAttempt &&
              positionKeyRef.current === myPosKey &&
              wasSyncedRef.current;

            annotationFlashActiveRef.current = true;
            pushLeds(flashSquares, pending.tone);

            const t1 = ANNOTATION_PULSE_ON_MS;
            const t2 = t1 + ANNOTATION_PULSE_GAP_MS;
            const t3 = t2 + ANNOTATION_PULSE_ON_MS;
            const tDone = ANNOTATION_FLASH_TOTAL_MS;

            const timers: number[] = [];
            timers.push(
              window.setTimeout(() => {
                if (!isStillValid()) return;
                pushLeds([], "guide");
              }, t1)
            );
            timers.push(
              window.setTimeout(() => {
                if (!isStillValid()) return;
                pushLeds(flashSquares, pending.tone);
              }, t2)
            );
            timers.push(
              window.setTimeout(() => {
                if (!isStillValid()) return;
                pushLeds([], "guide");
              }, t3)
            );
            timers.push(
              window.setTimeout(() => {
                annotationFlashTimersRef.current = [];
                annotationFlashActiveRef.current = false;
                if (!isStillValid()) return;
                const remainingDelay = Math.max(
                  0,
                  prefsRef.current.guideMoveDelayMs - ANNOTATION_FLASH_TOTAL_MS
                );
                scheduleGuideSequence(remainingDelay);
              }, tDone)
            );
            annotationFlashTimersRef.current = timers;
            return;
          }
        }
      }

      scheduleGuideSequence(prefsRef.current.guideMoveDelayMs);
    };

    const pendingQuiz = pendingQuizFlashRef.current;
    if (
      pendingQuiz &&
      pendingQuiz.positionKey === positionKeyRef.current &&
      !quizHintRevealedRef.current
    ) {
      pendingQuizFlashRef.current = null;
      if (p.ledsEnabled && activeAdapterRef.current?.transport === "ws") {
        const myAttempt = attemptIdRef.current;
        const myPosKey = positionKeyRef.current;
        const isStillValid = () =>
          attemptIdRef.current === myAttempt &&
          positionKeyRef.current === myPosKey &&
          wasSyncedRef.current;

        quizFlashActiveRef.current = true;
        pushLeds([pendingQuiz.square], pendingQuiz.tone);

        const timers: number[] = [];
        timers.push(
          window.setTimeout(() => {
            if (!isStillValid()) return;
            pushLeds([], "guide");
          }, QUIZ_FLASH_ON_MS)
        );
        timers.push(
          window.setTimeout(() => {
            quizFlashTimersRef.current = [];
            quizFlashActiveRef.current = false;
            if (!isStillValid()) return;
            runAnnotationOrGuide();
          }, QUIZ_FLASH_ON_MS + QUIZ_FLASH_GAP_MS)
        );
        quizFlashTimersRef.current = timers;
        return;
      }
    }

    runAnnotationOrGuide();
  }, [clearLedSequenceTimers, pushLeds, scheduleGuideSequence]);

  const revealQuizHint = useCallback(() => {
    if (!quizModeRef.current) return;
    const nextUci = nextMainlineUciRef.current;
    if (!nextUci) return;
    if (quizHintRevealedRef.current) return;
    if (kingLiftTimerRef.current !== null) {
      window.clearTimeout(kingLiftTimerRef.current);
      kingLiftTimerRef.current = null;
    }
    clearLedSequenceTimers();
    pendingAnnotationFlashRef.current = null;
    pendingQuizFlashRef.current = null;
    quizHintRevealedRef.current = true;
    setQuizHintRevealed(true);
    if (nodeIdRef.current) {
      onQuizHintRevealedRef.current?.(nodeIdRef.current);
    }
    if (prefsRef.current.soundEnabled) {
      playHintCue();
    }
    if (activeAdapterRef.current) {
      pushLeds(moveHintSquares(nextUci, currentFenRef.current), "guide");
    }
  }, [clearLedSequenceTimers, pushLeds]);

  const handlePhysicalPlacement = useCallback(
    (attemptId: number, placement: string) => {
      if (attemptIdRef.current !== attemptId) return;
      lastPlacementRef.current = placement;
      clearTimers();

      const scheduledPosKey = positionKeyRef.current;
      const screenPlacement = extractPlacement(currentFenRef.current);

      if (!screenPlacement) {
        wasSyncedRef.current = false;
        setSyncState({ kind: "idle" });
        pushLeds([]);
        return;
      }

      // Immediate check for exact sync so LEDs respond snappily when pieces land
      if (placement === screenPlacement) {
        if (!wasSyncedRef.current && prefsRef.current.soundEnabled) {
          playSyncCue();
        }
        hasInitialSyncRef.current = true;
        wasSyncedRef.current = true;
        setSyncState({ kind: "synced" });
        updateSyncedLeds();
        return;
      }

      // Until the newly connected board has matched the screen at least once,
      // only report out-of-sync squares — never interpret a stale physical
      // position as a fresh move or takeback.
      if (!hasInitialSyncRef.current) {
        const diffs = diffPlacements(placement, screenPlacement);
        wasSyncedRef.current = false;
        setSyncState({ kind: "mismatch", diffSquares: diffs });
        pushLeds(diffs);
        return;
      }

      // Quiz mode "I give up!" gesture: lifting only the player's own king and
      // holding it off the board for KING_LIFT_HINT_MS reveals the next move's
      // LEDs (and on-screen hint arrow) without triggering a mismatch alert.
      if (
        wasSyncedRef.current &&
        isPlayersTurnInQuiz() &&
        quizColorRef.current !== null &&
        nextMainlineUciRef.current &&
        isOnlySideKingLifted(
          placement,
          currentFenRef.current,
          quizColorRef.current
        )
      ) {
        if (quizHintRevealedRef.current) {
          pushLeds(
            moveHintSquares(nextMainlineUciRef.current, currentFenRef.current),
            "guide"
          );
          return;
        }
        kingLiftTimerRef.current = window.setTimeout(() => {
          kingLiftTimerRef.current = null;
          if (attemptIdRef.current !== attemptId) return;
          if (positionKeyRef.current !== scheduledPosKey) return;
          const settled = lastPlacementRef.current;
          if (
            !settled ||
            !isPlayersTurnInQuiz() ||
            quizColorRef.current === null ||
            !nextMainlineUciRef.current
          ) {
            return;
          }
          if (
            isOnlySideKingLifted(
              settled,
              currentFenRef.current,
              quizColorRef.current
            )
          ) {
            revealQuizHint();
          }
        }, KING_LIFT_HINT_MS);
        return;
      }

      const scheduleMismatch = () => {
        mismatchTimerRef.current = window.setTimeout(() => {
          mismatchTimerRef.current = null;
          if (attemptIdRef.current !== attemptId) return;
          const settled = lastPlacementRef.current;
          if (!settled) return;
          const diffs = diffPlacements(
            settled,
            extractPlacement(currentFenRef.current)
          );
          if (diffs.length === 0) {
            wasSyncedRef.current = true;
            setSyncState({ kind: "synced" });
            updateSyncedLeds();
          } else {
            if (wasSyncedRef.current && prefsRef.current.soundEnabled) {
              playAlertCue();
            }
            wasSyncedRef.current = false;
            setSyncState({ kind: "mismatch", diffSquares: diffs });
            pushLeds(diffs);
          }
        }, MISMATCH_DEBOUNCE_MS);
      };

      const evaluateCandidate = (allowCastleRookCommit: boolean) => {
        if (attemptIdRef.current !== attemptId) return;
        if (positionKeyRef.current !== scheduledPosKey) return;
        const latest = lastPlacementRef.current;
        if (!latest) return;

        const res = reconcileBoardPlacement(
          latest,
          currentFenRef.current,
          parentFenRef.current
        );

        if (res.kind === "synced") {
          wasSyncedRef.current = true;
          setSyncState({ kind: "synced" });
          updateSyncedLeds();
          return;
        }

        if (res.kind === "move") {
          // If the player moved a castling rook onto f1/d1/f8/d8 first while
          // castling is legal, give them extra time to finish moving the king
          // before committing it as a plain rook move.
          if (
            !allowCastleRookCommit &&
            isPotentialCastleRookMove(currentFenRef.current, res.uci)
          ) {
            moveTimerRef.current = window.setTimeout(() => {
              moveTimerRef.current = null;
              evaluateCandidate(true);
            }, CASTLE_ROOK_DEFER_MS);
            return;
          }
          wasSyncedRef.current = true;
          setSyncState({ kind: "synced" });
          if (prefsRef.current.soundEnabled) playMoveCue();
          onBoardMoveRef.current(res.uci);
          return;
        }

        if (res.kind === "takeback") {
          wasSyncedRef.current = true;
          setSyncState({ kind: "synced" });
          if (prefsRef.current.soundEnabled) playMoveCue();
          onBoardTakebackRef.current();
          return;
        }

        scheduleMismatch();
      };

      moveTimerRef.current = window.setTimeout(() => {
        moveTimerRef.current = null;
        evaluateCandidate(false);
      }, MOVE_DEBOUNCE_MS);
    },
    [clearTimers, isPlayersTurnInQuiz, pushLeds, revealQuizHint, updateSyncedLeds]
  );

  // Reset any revealed Quiz hint and cancel any pending king-lift timer whenever
  // the position, Quiz mode, or Quiz side changes.
  useEffect(() => {
    if (kingLiftTimerRef.current !== null) {
      window.clearTimeout(kingLiftTimerRef.current);
      kingLiftTimerRef.current = null;
    }
    quizHintRevealedRef.current = false;
    setQuizHintRevealed(false);
  }, [positionKey, quizMode, quizColor]);

  // Track forward steps for optional e-board annotation LED alerts, cancel any
  // pending move timers, and re-evaluate sync/LEDs when connection or position changes.
  useEffect(() => {
    const prev = prevNavRef.current;
    const nextNodeId = nodeId || null;
    const navChanged =
      prev.gameEpoch !== gameEpoch || prev.nodeId !== nextNodeId;
    const forward = isForwardStep(
      prev.gameEpoch,
      prev.nodeId,
      gameEpoch,
      nextNodeId ? { id: nextNodeId, parentId: parentNodeId } : null
    );
    prevNavRef.current = { gameEpoch, nodeId: nextNodeId };

    if (status.state !== "connected") {
      pendingAnnotationFlashRef.current = null;
      pendingQuizFlashRef.current = null;
    } else if (forward) {
      const p = prefsRef.current;
      if (p.ledsEnabled && p.annotationLedMode !== "off") {
        const tone = annotationLedToneFor(
          classifyMoveAnnotations(currentNagsRef.current, currentCommentRef.current)
        );
        pendingAnnotationFlashRef.current = tone
          ? {
              positionKey,
              tone,
              lastMoveUci: lastMoveUciRef.current,
              preMoveFen: parentFenRef.current,
            }
          : null;
      } else {
        pendingAnnotationFlashRef.current = null;
      }

      const fb = quizFeedbackRef.current;
      const matchingNewFeedback =
        fb &&
        fb.id !== lastConsumedQuizFeedbackIdRef.current &&
        fb.toNodeId === nextNodeId &&
        fb.fromNodeId === parentNodeId &&
        fb.engineCheck?.status !== "checking"
          ? fb
          : null;
      if (matchingNewFeedback) {
        lastConsumedQuizFeedbackIdRef.current = matchingNewFeedback.id;
      }
      if (
        matchingNewFeedback &&
        p.ledsEnabled &&
        activeAdapterRef.current?.transport === "ws"
      ) {
        const quizTone = quizFeedbackLedToneFor(matchingNewFeedback.outcome);
        const destSq = resolveDestinationSquare(
          matchingNewFeedback.playedUci,
          matchingNewFeedback.preMoveFen
        );
        pendingQuizFlashRef.current =
          quizTone && destSq ? { positionKey, tone: quizTone, square: destSq } : null;
      } else {
        pendingQuizFlashRef.current = null;
      }
    } else if (navChanged) {
      pendingAnnotationFlashRef.current = null;
      pendingQuizFlashRef.current = null;
    }

    clearTimers();
    quizHintRevealedRef.current = false;
    setQuizHintRevealed(false);
    if (status.state !== "connected") return;
    const boardPlacement = lastPlacementRef.current;
    if (!boardPlacement) return;

    const screenPlacement = extractPlacement(currentFen);
    if (!screenPlacement) {
      wasSyncedRef.current = false;
      setSyncState({ kind: "idle" });
      pushLeds([]);
      return;
    }
    if (boardPlacement === screenPlacement) {
      hasInitialSyncRef.current = true;
      wasSyncedRef.current = true;
      setSyncState({ kind: "synced" });
      updateSyncedLeds();
    } else {
      wasSyncedRef.current = false;
      const diffs = diffPlacements(boardPlacement, screenPlacement);
      setSyncState({ kind: "mismatch", diffSquares: diffs });
      pushLeds(diffs);
    }
  }, [
    status.state,
    positionKey,
    currentFen,
    gameEpoch,
    nodeId,
    parentNodeId,
    clearTimers,
    pushLeds,
    updateSyncedLeds,
  ]);

  // Consume deferred Quiz feedback once an in-flight engine alt check settles
  // while the board is still on the matching position.
  useEffect(() => {
    if (!quizFeedback || quizFeedback.engineCheck?.status === "checking") return;
    if (quizFeedback.id === lastConsumedQuizFeedbackIdRef.current) return;
    if (
      quizFeedback.toNodeId !== nodeId ||
      quizFeedback.fromNodeId !== parentNodeId
    ) {
      return;
    }
    lastConsumedQuizFeedbackIdRef.current = quizFeedback.id;
    const p = prefsRef.current;
    if (!p.ledsEnabled || activeAdapterRef.current?.transport !== "ws") return;
    const quizTone = quizFeedbackLedToneFor(quizFeedback.outcome);
    const destSq = resolveDestinationSquare(
      quizFeedback.playedUci,
      quizFeedback.preMoveFen
    );
    pendingQuizFlashRef.current =
      quizTone && destSq ? { positionKey, tone: quizTone, square: destSq } : null;
    if (status.state === "connected" && wasSyncedRef.current) {
      updateSyncedLeds();
    }
  }, [quizFeedback, nodeId, parentNodeId, positionKey, status.state, updateSyncedLeds]);

  // Refresh LEDs when UI/guide preferences or Quiz mode change without
  // canceling an in-flight physical move debounce timer or duplicating the
  // position-change effect above.
  const prevPrefsEffectPosKeyRef = useRef(positionKey);
  useEffect(() => {
    const posChanged = prevPrefsEffectPosKeyRef.current !== positionKey;
    prevPrefsEffectPosKeyRef.current = positionKey;
    if (posChanged) return;
    if (status.state !== "connected") return;
    if (moveTimerRef.current !== null || kingLiftTimerRef.current !== null) {
      return;
    }
    const boardPlacement = lastPlacementRef.current;
    if (!boardPlacement) return;

    const screenPlacement = extractPlacement(currentFenRef.current);
    if (!screenPlacement) {
      pushLeds([]);
      return;
    }
    if (boardPlacement === screenPlacement) {
      if (
        (quizFlashActiveRef.current && prefs.ledsEnabled) ||
        (annotationFlashActiveRef.current &&
          prefs.ledsEnabled &&
          prefs.annotationLedMode !== "off")
      ) {
        return;
      }
      updateSyncedLeds();
    } else if (
      quizHintRevealedRef.current &&
      isPlayersTurnInQuiz() &&
      quizColorRef.current !== null &&
      nextMainlineUciRef.current &&
      isOnlySideKingLifted(
        boardPlacement,
        currentFenRef.current,
        quizColorRef.current
      )
    ) {
      pushLeds(
        moveHintSquares(nextMainlineUciRef.current, currentFenRef.current),
        "guide"
      );
    } else {
      const diffs = diffPlacements(boardPlacement, screenPlacement);
      pushLeds(diffs);
    }
  }, [
    status.state,
    positionKey,
    nextMainlineUci,
    quizColor,
    quizMode,
    quizHintRevealed,
    prefs.ledsEnabled,
    prefs.guideNextMove,
    prefs.guideMoveDelayMs,
    prefs.guideDestDelayMs,
    prefs.annotationLedMode,
    effectiveFlipped,
    isPlayersTurnInQuiz,
    pushLeds,
    updateSyncedLeds,
  ]);

  // Persist preferences
  useEffect(() => {
    try {
      localStorage.setItem(PREFS_STORAGE_KEY, JSON.stringify(prefs));
    } catch {
      // ignore storage errors
    }
  }, [prefs]);

  // Notify active adapter only when effective physical orientation actually changes
  useEffect(() => {
    activeAdapterRef.current?.setFlipped(effectiveFlipped);
  }, [effectiveFlipped]);

  const teardownActiveAdapter = useCallback(async () => {
    clearTimers();
    pendingAnnotationFlashRef.current = null;
    pendingQuizFlashRef.current = null;
    wasConnectedRef.current = false;
    const adapter = activeAdapterRef.current;
    activeAdapterRef.current = null;
    lastPlacementRef.current = null;
    lastQueuedLedKeyRef.current = "";
    ledWriteSeqRef.current++;
    hasInitialSyncRef.current = false;
    wasSyncedRef.current = false;
    quizHintRevealedRef.current = false;
    setQuizHintRevealed(false);
    setSyncState({ kind: "idle" });
    const prevTeardown = teardownPromiseRef.current;
    const nextTeardown = prevTeardown
      .catch(() => {})
      .then(async () => {
        if (adapter) {
          await adapter.disconnect().catch(() => {});
        }
      });
    teardownPromiseRef.current = nextTeardown;
    await nextTeardown;
  }, [clearTimers]);

  const disconnect = useCallback(async () => {
    const myAttempt = ++attemptIdRef.current;
    wasConnectedRef.current = false;
    setEvoSessionUrl(null);
    setDisconnectAlert(null);
    setReconnectEvoUrl(null);
    setStatus({ state: "disconnected" });
    await teardownActiveAdapter();
    if (attemptIdRef.current !== myAttempt) return;
    setStatus({ state: "disconnected" });
  }, [teardownActiveAdapter]);

  const connect = useCallback(
    async (transport: EboardTransport, wsUrl?: string) => {
      const myAttempt = ++attemptIdRef.current;
      const targetWsUrl =
        transport === "ws"
          ? wsUrl !== undefined
            ? wsUrl.trim()
            : prefsRef.current.evoWsUrl
          : "";
      if (transport !== "ws") {
        setEvoSessionUrl(null);
      } else {
        const prevSessionUrl = getEvoSessionUrl();
        if (prevSessionUrl && prevSessionUrl !== targetWsUrl) {
          setEvoSessionUrl(null);
        }
      }
      setDisconnectAlert(null);
      setReconnectEvoUrl(null);
      setStatus({ state: "connecting", transport });
      await teardownActiveAdapter();
      if (attemptIdRef.current !== myAttempt) return;

      let adapter: EboardAdapter;
      let evoTargetUrl: string | null = null;
      if (transport === "usb") {
        adapter = usbAdapterRef.current!;
      } else if (transport === "ble") {
        adapter = bleAdapterRef.current!;
      } else {
        if (targetWsUrl && targetWsUrl !== prefsRef.current.evoWsUrl) {
          setPrefs((prev) => ({ ...prev, evoWsUrl: targetWsUrl }));
        }
        evoTargetUrl = targetWsUrl || null;
        evoAdapterRef.current!.setUrl(targetWsUrl);
        adapter = evoAdapterRef.current!;
      }
      adapter.setFlipped(effectiveFlippedRef.current);
      activeAdapterRef.current = adapter;
      lastQueuedLedKeyRef.current = "";
      ledWriteSeqRef.current++;

      try {
        await adapter.connect({
          onBoardPlacement: (placement) =>
            handlePhysicalPlacement(myAttempt, placement),
          onStatus: (nextStatus) => {
            if (attemptIdRef.current !== myAttempt) return;
            setStatus(nextStatus);
            if (nextStatus.state === "connected") {
              wasConnectedRef.current = true;
              setEvoSessionUrl(transport === "ws" ? evoTargetUrl : null);
              setDisconnectAlert(null);
              setReconnectEvoUrl(null);
              return;
            }
            if (
              nextStatus.state === "disconnected" ||
              nextStatus.state === "error"
            ) {
              const droppedUnexpectedly = wasConnectedRef.current;
              wasConnectedRef.current = false;
              clearTimers();
              pendingAnnotationFlashRef.current = null;
              pendingQuizFlashRef.current = null;
              lastPlacementRef.current = null;
              lastQueuedLedKeyRef.current = "";
              ledWriteSeqRef.current++;
              hasInitialSyncRef.current = false;
              wasSyncedRef.current = false;
              setSyncState({ kind: "idle" });
              if (activeAdapterRef.current === adapter) {
                activeAdapterRef.current = null;
              }
              setReconnectEvoUrl(
                transport === "ws" &&
                  evoTargetUrl &&
                  (droppedUnexpectedly || nextStatus.state === "error")
                  ? evoTargetUrl
                  : null
              );
              if (droppedUnexpectedly) {
                if (
                  prefsRef.current.soundEnabled &&
                  prefsRef.current.disconnectSoundEnabled
                ) {
                  playDisconnectCue();
                }
                setDisconnectAlert(
                  nextStatus.error ||
                    "Connection to the physical board was lost."
                );
              }
            }
          },
        });
      } catch (err) {
        if (attemptIdRef.current !== myAttempt) return;
        if (activeAdapterRef.current === adapter) {
          activeAdapterRef.current = null;
        }
        if (
          err instanceof Error &&
          (err.name === "NotFoundError" || err.name === "AbortError")
        ) {
          setReconnectEvoUrl(null);
          setStatus({ state: "disconnected" });
          return;
        }
        const msg = err instanceof Error ? err.message : String(err);
        setReconnectEvoUrl(
          transport === "ws" && evoTargetUrl ? evoTargetUrl : null
        );
        setStatus({ state: "error", transport, error: msg });
      }
    },
    [clearTimers, handlePhysicalPlacement, teardownActiveAdapter]
  );

  const updatePrefs = useCallback((patch: Partial<EboardPrefs>) => {
    setPrefs((prev) => ({
      ...prev,
      ...patch,
      ...(patch.guideMoveDelayMs !== undefined
        ? { guideMoveDelayMs: sanitizeGuideDelayMs(patch.guideMoveDelayMs) }
        : {}),
      ...(patch.guideDestDelayMs !== undefined
        ? { guideDestDelayMs: sanitizeGuideDelayMs(patch.guideDestDelayMs) }
        : {}),
      ...(patch.annotationLedMode !== undefined
        ? { annotationLedMode: parseAnnotationLedMode(patch.annotationLedMode) }
        : {}),
    }));
  }, []);

  const dismissDisconnectAlert = useCallback(() => {
    setDisconnectAlert(null);
  }, []);

  // Auto-reconnect Chessnut Evo across page reloads (e.g. Ctrl+R) when it was
  // actively connected before the reload and not manually disconnected.
  // Deferring via setTimeout(0) lets React StrictMode's dev mount -> cleanup ->
  // remount cycle cancel the first pass cleanly without burning the one-shot guard.
  const didAutoReconnectRef = useRef(false);
  useEffect(() => {
    if (didAutoReconnectRef.current) return;
    const sessionUrl = getEvoSessionUrl();
    if (!wsSupported || !sessionUrl) {
      didAutoReconnectRef.current = true;
      return;
    }
    const timer = window.setTimeout(() => {
      didAutoReconnectRef.current = true;
      const targetUrl = getEvoSessionUrl();
      if (!activeAdapterRef.current && targetUrl) {
        void connect("ws", targetUrl);
      }
    }, 0);
    return () => {
      window.clearTimeout(timer);
    };
  }, [connect, wsSupported]);

  // Invalidate attempt immediately and cleanly disconnect on unmount
  useEffect(() => {
    return () => {
      attemptIdRef.current++;
      wasConnectedRef.current = false;
      clearTimers();
      const adapter = activeAdapterRef.current;
      activeAdapterRef.current = null;
      adapter?.disconnect().catch(() => {});
    };
  }, [clearTimers]);

  return {
    status,
    syncState,
    prefs,
    effectiveFlipped,
    disconnectAlert,
    dismissDisconnectAlert,
    reconnectEvoUrl,
    usbSupported,
    bleSupported,
    wsSupported,
    quizHintRevealed,
    revealQuizHint,
    connect,
    disconnect,
    updatePrefs,
  };
}
