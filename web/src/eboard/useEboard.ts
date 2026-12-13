import { useCallback, useEffect, useRef, useState } from "react";
import type { Key } from "chessground/types";
import { ChessnutBleAdapter, ChessnutUsbAdapter } from "./chessnut";
import {
  diffPlacements,
  extractPlacement,
  moveHintSquares,
  reconcileBoardPlacement,
} from "./reconciler";
import { playAlertCue, playMoveCue, playSyncCue } from "./sound";
import type { EboardAdapter, EboardStatus, EboardTransport } from "./types";

export interface EboardPrefs {
  ledsEnabled: boolean;
  guideNextMove: boolean;
  flipped: boolean;
  soundEnabled: boolean;
}

const PREFS_STORAGE_KEY = "scid-web-eboard-prefs-v1";

const DEFAULT_PREFS: EboardPrefs = {
  ledsEnabled: true,
  guideNextMove: false,
  flipped: false,
  soundEnabled: true,
};

function loadPrefs(): EboardPrefs {
  try {
    const raw = localStorage.getItem(PREFS_STORAGE_KEY);
    if (!raw) return DEFAULT_PREFS;
    const parsed = JSON.parse(raw) as Partial<EboardPrefs>;
    return {
      ledsEnabled: parsed.ledsEnabled ?? DEFAULT_PREFS.ledsEnabled,
      guideNextMove: parsed.guideNextMove ?? DEFAULT_PREFS.guideNextMove,
      flipped: parsed.flipped ?? DEFAULT_PREFS.flipped,
      soundEnabled: parsed.soundEnabled ?? DEFAULT_PREFS.soundEnabled,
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
  currentFen: string;
  parentFen: string | null;
  nextMainlineUci?: string;
  orientation: "white" | "black";
  quizMode: boolean;
  onBoardMove: (uci: string) => void;
  onBoardTakeback: () => void;
}

export interface UseEboardResult {
  status: EboardStatus;
  syncState: EboardSyncState;
  prefs: EboardPrefs;
  usbSupported: boolean;
  bleSupported: boolean;
  connect: (transport: EboardTransport) => Promise<void>;
  disconnect: () => Promise<void>;
  updatePrefs: (patch: Partial<EboardPrefs>) => void;
}

const MOVE_DEBOUNCE_MS = 180;
const MISMATCH_DEBOUNCE_MS = 450;

function turnColorFromFen(fen: string): "white" | "black" {
  return fen.trim().split(/\s+/)[1] === "b" ? "black" : "white";
}

export function useEboard({
  currentFen,
  parentFen,
  nextMainlineUci,
  orientation,
  quizMode,
  onBoardMove,
  onBoardTakeback,
}: UseEboardOptions): UseEboardResult {
  const [status, setStatus] = useState<EboardStatus>({ state: "disconnected" });
  const [syncState, setSyncState] = useState<EboardSyncState>({ kind: "idle" });
  const [prefs, setPrefs] = useState<EboardPrefs>(() => loadPrefs());

  const usbAdapterRef = useRef<ChessnutUsbAdapter | null>(null);
  const bleAdapterRef = useRef<ChessnutBleAdapter | null>(null);
  const activeAdapterRef = useRef<EboardAdapter | null>(null);

  if (!usbAdapterRef.current) usbAdapterRef.current = new ChessnutUsbAdapter();
  if (!bleAdapterRef.current) bleAdapterRef.current = new ChessnutBleAdapter();

  const usbSupported = usbAdapterRef.current.isSupported();
  const bleSupported = bleAdapterRef.current.isSupported();

  // Keep latest values in refs for async hardware callbacks
  const currentFenRef = useRef(currentFen);
  currentFenRef.current = currentFen;
  const parentFenRef = useRef(parentFen);
  parentFenRef.current = parentFen;
  const nextMainlineUciRef = useRef(nextMainlineUci);
  nextMainlineUciRef.current = nextMainlineUci;
  const orientationRef = useRef(orientation);
  orientationRef.current = orientation;
  const quizModeRef = useRef(quizMode);
  quizModeRef.current = quizMode;
  const prefsRef = useRef(prefs);
  prefsRef.current = prefs;
  const onBoardMoveRef = useRef(onBoardMove);
  onBoardMoveRef.current = onBoardMove;
  const onBoardTakebackRef = useRef(onBoardTakeback);
  onBoardTakebackRef.current = onBoardTakeback;

  const lastPlacementRef = useRef<string | null>(null);
  const moveTimerRef = useRef<number | null>(null);
  const mismatchTimerRef = useRef<number | null>(null);
  const wasSyncedRef = useRef(false);
  const lastLedKeyRef = useRef<string>("");

  const pushLeds = useCallback((squares: readonly Key[]) => {
    const adapter = activeAdapterRef.current;
    if (!adapter) return;
    const effective = prefsRef.current.ledsEnabled ? squares : [];
    const key = `${prefsRef.current.flipped ? "1" : "0"}:${effective.join(",")}`;
    if (key === lastLedKeyRef.current) return;
    lastLedKeyRef.current = key;
    adapter.setLeds(effective, prefsRef.current.flipped).catch(() => {});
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
  }, []);

  const updateSyncedLeds = useCallback(() => {
    const p = prefsRef.current;
    const nextUci = nextMainlineUciRef.current;
    if (p.guideNextMove && nextUci) {
      // In Quiz mode, keep LEDs off on the player's side (orientation) so the
      // answer isn't spoiled, but guide the opponent's replies automatically.
      const isPlayersTurnInQuiz =
        quizModeRef.current &&
        turnColorFromFen(currentFenRef.current) === orientationRef.current;
      if (!isPlayersTurnInQuiz) {
        pushLeds(moveHintSquares(nextUci));
        return;
      }
    }
    pushLeds([]);
  }, [pushLeds]);

  const handlePhysicalPlacement = useCallback(
    (placement: string) => {
      lastPlacementRef.current = placement;
      clearTimers();

      // Immediate check for exact sync so LEDs respond snappily when pieces land
      const screenPlacement = extractPlacement(currentFenRef.current);
      if (placement === screenPlacement) {
        if (!wasSyncedRef.current && prefsRef.current.soundEnabled) {
          playSyncCue();
        }
        wasSyncedRef.current = true;
        setSyncState({ kind: "synced" });
        updateSyncedLeds();
        return;
      }

      moveTimerRef.current = window.setTimeout(() => {
        moveTimerRef.current = null;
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

        // Wait a little longer before flashing mismatch LEDs (avoids flicker
        // while the user is mid-capture or castling king then rook).
        mismatchTimerRef.current = window.setTimeout(() => {
          mismatchTimerRef.current = null;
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
      }, MOVE_DEBOUNCE_MS);
    },
    [clearTimers, pushLeds, updateSyncedLeds]
  );

  // Re-evaluate sync and LEDs whenever the on-screen position, next move, or prefs change
  useEffect(() => {
    if (status.state !== "connected") return;
    const boardPlacement = lastPlacementRef.current;
    if (!boardPlacement) return;

    const screenPlacement = extractPlacement(currentFen);
    if (boardPlacement === screenPlacement) {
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
    currentFen,
    nextMainlineUci,
    orientation,
    quizMode,
    prefs.ledsEnabled,
    prefs.guideNextMove,
    prefs.flipped,
    pushLeds,
    updateSyncedLeds,
  ]);

  // Persist preferences and notify active adapter on flip toggle
  useEffect(() => {
    try {
      localStorage.setItem(PREFS_STORAGE_KEY, JSON.stringify(prefs));
    } catch {
      // ignore storage errors
    }
    activeAdapterRef.current?.setFlipped(prefs.flipped);
  }, [prefs]);

  const disconnect = useCallback(async () => {
    clearTimers();
    const adapter = activeAdapterRef.current;
    activeAdapterRef.current = null;
    lastPlacementRef.current = null;
    lastLedKeyRef.current = "";
    wasSyncedRef.current = false;
    setSyncState({ kind: "idle" });
    if (adapter) {
      await adapter.disconnect().catch(() => {});
    }
    setStatus({ state: "disconnected" });
  }, [clearTimers]);

  const connect = useCallback(
    async (transport: EboardTransport) => {
      await disconnect();
      const adapter =
        transport === "usb" ? usbAdapterRef.current! : bleAdapterRef.current!;
      adapter.setFlipped(prefsRef.current.flipped);
      activeAdapterRef.current = adapter;
      lastLedKeyRef.current = "";

      try {
        await adapter.connect({
          onBoardPlacement: handlePhysicalPlacement,
          onStatus: (nextStatus) => {
            setStatus(nextStatus);
            if (nextStatus.state === "disconnected" || nextStatus.state === "error") {
              clearTimers();
              lastPlacementRef.current = null;
              lastLedKeyRef.current = "";
              wasSyncedRef.current = false;
              setSyncState({ kind: "idle" });
              if (activeAdapterRef.current === adapter) {
                activeAdapterRef.current = null;
              }
            }
          },
        });
      } catch (err) {
        if (activeAdapterRef.current === adapter) {
          activeAdapterRef.current = null;
        }
        if (
          err instanceof Error &&
          (err.name === "NotFoundError" || err.name === "AbortError")
        ) {
          setStatus({ state: "disconnected" });
          return;
        }
        const msg = err instanceof Error ? err.message : String(err);
        setStatus({ state: "error", transport, error: msg });
      }
    },
    [clearTimers, disconnect, handlePhysicalPlacement]
  );

  const updatePrefs = useCallback((patch: Partial<EboardPrefs>) => {
    setPrefs((prev) => ({ ...prev, ...patch }));
  }, []);

  // Cleanly disconnect on unmount
  useEffect(() => {
    return () => {
      clearTimers();
      activeAdapterRef.current?.disconnect().catch(() => {});
      activeAdapterRef.current = null;
    };
  }, [clearTimers]);

  return {
    status,
    syncState,
    prefs,
    usbSupported,
    bleSupported,
    connect,
    disconnect,
    updatePrefs,
  };
}
