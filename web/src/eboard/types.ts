import type { Key } from "chessground/types";

export type EboardTransport = "usb" | "ble" | "ws";

export type EboardLedTone =
  | "guide"
  | "guide-from"
  | "mismatch"
  | "quiz-hit"
  | "quiz-miss"
  | "annotation-comment"
  | "annotation-good"
  | "annotation-mixed"
  | "annotation-bad";

export type EboardConnectionState =
  | "disconnected"
  | "connecting"
  | "connected"
  | "error";

export interface EboardStatus {
  state: EboardConnectionState;
  deviceName?: string;
  transport?: EboardTransport;
  batteryPct?: number;
  charging?: boolean;
  error?: string;
}

export interface EboardListeners {
  /** Fired whenever the physical board reports a 64-square FEN piece placement */
  onBoardPlacement: (placement: string) => void;
  /** Fired on connection/disconnection, battery, or error updates */
  onStatus: (status: EboardStatus) => void;
}

/**
 * Hardware-agnostic electronic chess board adapter.
 * Implementations (Chessnut WebHID/BLE, future DGT Web Serial, Millennium BLE, etc.)
 * stream raw piece placements and accept LED square highlights.
 */
export interface EboardAdapter {
  readonly id: string;
  readonly label: string;
  readonly transport: EboardTransport;
  isSupported(): boolean;
  connect(listeners: EboardListeners): Promise<void>;
  disconnect(): Promise<void>;
  setLeds(
    squares: readonly Key[],
    flipped: boolean,
    tone?: EboardLedTone
  ): Promise<void>;
  clearLeds(): Promise<void>;
  setFlipped(flipped: boolean): void;
}
