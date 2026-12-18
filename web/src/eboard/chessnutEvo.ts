import type { Key } from "chessground/types";
import type {
  EboardAdapter,
  EboardLedTone,
  EboardListeners,
  EboardStatus,
} from "./types";

export const DEFAULT_EVO_WS_PORT = 8888;

const CONNECT_TIMEOUT_MS = 5000;
const MIN_WRITE_INTERVAL_MS = 20;
const HEARTBEAT_INTERVAL_MS = 10_000;
const HEARTBEAT_TIMEOUT_MS = 4_000;

export type RgbColor = readonly [number, number, number];

// Color-coded RGB palette for Chessnut Evo's per-square LEDs:
// - Guided move (from -> to): Sky blue source square, emerald green target square
// - Sync mismatch: Warm amber/orange matching the TopBar warning indicator
// - Annotation / comment alerts: distinct accent colors per cue family
export const EVO_LED_GUIDE_FROM: RgbColor = [0, 140, 255];
export const EVO_LED_GUIDE_TO: RgbColor = [0, 210, 70];
export const EVO_LED_MISMATCH: RgbColor = [255, 75, 0];
export const EVO_LED_QUIZ_HIT: RgbColor = [0, 210, 70];
export const EVO_LED_QUIZ_MISS: RgbColor = [255, 145, 0];
export const EVO_LED_ANNOTATION_COMMENT: RgbColor = [175, 70, 255];
export const EVO_LED_ANNOTATION_GOOD: RgbColor = [0, 225, 195];
export const EVO_LED_ANNOTATION_MIXED: RgbColor = [235, 195, 0];
export const EVO_LED_ANNOTATION_BAD: RgbColor = [255, 35, 70];

const VALID_PIECES = new Set([
  "P",
  "N",
  "B",
  "R",
  "Q",
  "K",
  "p",
  "n",
  "b",
  "r",
  "q",
  "k",
]);

function isLoopbackHost(hostname: string): boolean {
  const h = hostname.toLowerCase().replace(/^\[|\]$/g, "");
  return (
    h === "localhost" ||
    h.endsWith(".localhost") ||
    h === "::1" ||
    h === "127.0.0.1" ||
    /^127\.\d{1,3}\.\d{1,3}\.\d{1,3}$/.test(h)
  );
}

/**
 * Normalize a user-supplied Chessnut Evo Socket endpoint into a valid ws:// or wss:// URL.
 * Accepts bare IP/host ("100.69.69.53", "192.168.1.50:8888") or full ws:// / wss:// URLs.
 */
export function normalizeEvoWsUrl(input: string): string {
  const trimmed = input.trim();
  if (trimmed.length === 0) {
    throw new Error(
      "Enter the Chessnut Evo IP address shown on the Chessnut Socket screen."
    );
  }
  const withScheme = /^[a-zA-Z][a-zA-Z0-9+.-]*:\/\//.test(trimmed)
    ? trimmed
    : `ws://${trimmed}`;

  let parsed: URL;
  try {
    parsed = new URL(withScheme);
  } catch {
    throw new Error(
      `Invalid Chessnut Evo WebSocket address "${trimmed}". Expected e.g. 192.168.1.50 or ws://192.168.1.50:8888.`
    );
  }

  if (parsed.protocol !== "ws:" && parsed.protocol !== "wss:") {
    throw new Error(
      `Unsupported protocol "${parsed.protocol}" for Chessnut Evo. Use ws:// or wss://.`
    );
  }
  if (!parsed.hostname) {
    throw new Error(
      "Enter the Chessnut Evo IP address shown on the Chessnut Socket screen."
    );
  }
  const authority = withScheme.replace(/^[a-zA-Z][a-zA-Z0-9+.-]*:\/\//, "").split(/[/?#]/, 1)[0];
  const hostPort = authority.includes("@")
    ? authority.slice(authority.lastIndexOf("@") + 1)
    : authority;
  const hasExplicitPort = /:\d+$/.test(hostPort);
  if (!parsed.port && !hasExplicitPort && parsed.protocol === "ws:") {
    parsed.port = String(DEFAULT_EVO_WS_PORT);
  }
  return parsed.toString();
}

/**
 * Returns true if the browser's Mixed Content policy will block opening `wsUrl`
 * from a page loaded with `pageProtocol`. Loopback ws:// (127.0.0.1 / localhost / ::1)
 * is treated as potentially trustworthy by modern browsers even from https:// pages.
 */
export function isMixedContentWsBlocked(
  wsUrl: string,
  pageProtocol?: string
): boolean {
  const proto =
    pageProtocol ??
    (typeof window !== "undefined" ? window.location?.protocol : "");
  if (proto !== "https:") return false;
  try {
    const parsed = new URL(wsUrl);
    return parsed.protocol === "ws:" && !isLoopbackHost(parsed.hostname);
  } catch {
    return false;
  }
}

/**
 * Parse and validate an incoming FEN text frame from the Chessnut Evo Socket server
 * into a canonical FEN piece-placement string (ranks 8..1, files a..h).
 *
 * When `flipped` is true (physical board rotated 180° so Black is nearest the user),
 * the 64 squares are reversed so physical a8 maps to logical h1.
 */
export function parseEvoPlacement(
  raw: string,
  flipped = false
): string | null {
  const trimmed = raw.trim();
  if (!trimmed) return null;
  const placement = trimmed.split(/\s+/)[0];
  const ranks = placement.split("/");
  if (ranks.length !== 8) return null;

  const squares: string[] = [];
  for (const rank of ranks) {
    let fileCount = 0;
    for (let i = 0; i < rank.length; i++) {
      const ch = rank[i];
      if (ch >= "1" && ch <= "8") {
        const n = ch.charCodeAt(0) - 48;
        fileCount += n;
        for (let k = 0; k < n; k++) squares.push("");
      } else if (VALID_PIECES.has(ch)) {
        fileCount += 1;
        squares.push(ch);
      } else {
        return null;
      }
    }
    if (fileCount !== 8) return null;
  }

  if (squares.length !== 64) return null;

  // Always re-encode into canonical FEN placement (collapsing adjacent empty digits
  // such as "22P3" -> "4P3"), optionally rotated 180° when flipped.
  const outRanks: string[] = [];
  for (let r = 0; r < 8; r++) {
    let rankStr = "";
    let empty = 0;
    for (let f = 0; f < 8; f++) {
      const idx = r * 8 + f;
      const piece = squares[flipped ? 63 - idx : idx];
      if (!piece) {
        empty++;
      } else {
        if (empty > 0) {
          rankStr += String(empty);
          empty = 0;
        }
        rankStr += piece;
      }
    }
    if (empty > 0) rankStr += String(empty);
    outRanks.push(rankStr);
  }
  return outRanks.join("/");
}

/**
 * Map an algebraic square (e.g. "e2") to the Chessnut Evo Socket LED index (0..63).
 *
 * Normal orientation (White at bottom): FEN order a8=0, h8=7, a1=56, h1=63.
 * Flipped 180° (Black at bottom): logical square index i maps to physical (63 - i).
 */
export function encodeEvoLedIndex(sq: Key, flipped = false): number | null {
  if (sq.length !== 2) return null;
  const file = sq.charCodeAt(0) - 97; // 0 (a) .. 7 (h)
  const rank = sq.charCodeAt(1) - 49; // 0 (rank 1) .. 7 (rank 8)
  if (file < 0 || file > 7 || rank < 0 || rank > 7) return null;
  const normalIdx = (7 - rank) * 8 + file;
  return flipped ? 63 - normalIdx : normalIdx;
}

function rgbKey(rgb: RgbColor): string {
  return `${rgb[0]} ${rgb[1]} ${rgb[2]}`;
}

/**
 * Build a map of physical LED index -> "R G B" string for a given list of squares
 * and semantic tone. For 2-square guided moves [from, to], the origin square lights
 * sky blue and the destination square lights emerald green; mismatch squares light amber.
 */
export function buildEvoLedTargetMap(
  squares: readonly Key[],
  flipped: boolean,
  tone: EboardLedTone = "mismatch"
): Map<number, string> {
  const target = new Map<number, string>();
  for (let i = 0; i < squares.length; i++) {
    const idx = encodeEvoLedIndex(squares[i], flipped);
    if (idx === null) continue;
    let color: RgbColor;
    if (tone === "guide") {
      color =
        squares.length === 2 && i === 0
          ? EVO_LED_GUIDE_FROM
          : EVO_LED_GUIDE_TO;
    } else if (tone === "guide-from") {
      color = EVO_LED_GUIDE_FROM;
    } else if (tone === "quiz-hit") {
      color = EVO_LED_QUIZ_HIT;
    } else if (tone === "quiz-miss") {
      color = EVO_LED_QUIZ_MISS;
    } else if (tone === "annotation-comment") {
      color = EVO_LED_ANNOTATION_COMMENT;
    } else if (tone === "annotation-good") {
      color = EVO_LED_ANNOTATION_GOOD;
    } else if (tone === "annotation-mixed") {
      color = EVO_LED_ANNOTATION_MIXED;
    } else if (tone === "annotation-bad") {
      color = EVO_LED_ANNOTATION_BAD;
    } else {
      color = EVO_LED_MISMATCH;
    }
    target.set(idx, rgbKey(color));
  }
  return target;
}

/**
 * Build the minimal list of Chessnut Evo Socket LED commands needed to transition
 * from `prevColors` (index -> "R G B") to `nextColors`.
 */
export function buildEvoLedCommands(
  prevColors: ReadonlyMap<number, string>,
  nextColors: ReadonlyMap<number, string>
): string[] {
  if (nextColors.size === 0) {
    return ["led off"];
  }
  const cmds: string[] = [];

  // When clearing many lit squares at once (e.g. initial board setup -> 2 squares),
  // a single "led off" followed by lighting the target squares is much faster.
  let toTurnOff = 0;
  for (const idx of prevColors.keys()) {
    if (!nextColors.has(idx)) toTurnOff++;
  }
  if (toTurnOff > nextColors.size + 4) {
    cmds.push("led off");
    for (const [idx, color] of nextColors) {
      cmds.push(`led ${idx} true ${color}`);
    }
    return cmds;
  }

  for (const idx of prevColors.keys()) {
    if (!nextColors.has(idx)) {
      cmds.push(`led ${idx} false 0 0 0`);
    }
  }
  for (const [idx, color] of nextColors) {
    if (prevColors.get(idx) !== color) {
      cmds.push(`led ${idx} true ${color}`);
    }
  }
  return cmds;
}

function sleep(ms: number): Promise<void> {
  return new Promise((resolve) => {
    setTimeout(resolve, ms);
  });
}

// ---------------------------------------------------------------------------
// Chessnut Evo WebSocket Adapter (Chessnut Socket app, port 8888)
// ---------------------------------------------------------------------------

export class ChessnutEvoAdapter implements EboardAdapter {
  readonly id = "chessnut-evo";
  readonly label = "Chessnut Evo (WebSocket)";
  readonly transport = "ws" as const;

  private wsUrl = "";
  private ws: WebSocket | null = null;
  private listeners: EboardListeners | null = null;
  private flipped = false;
  private lastRawPlacement: string | null = null;
  private activeLedColors = new Map<number, string>();
  private writeQueue: Promise<void> = Promise.resolve();
  private lastWriteAt = 0;
  private connectToken = 0;
  private ledBatchSeq = 0;
  private cancelPendingConnect: (() => void) | null = null;
  private heartbeatInterval: ReturnType<typeof setInterval> | null = null;
  private heartbeatTimeout: ReturnType<typeof setTimeout> | null = null;
  private heartbeatProbeInFlight = false;
  private lastMessageAt = 0;

  isSupported(): boolean {
    return typeof WebSocket !== "undefined";
  }

  setUrl(url: string): void {
    this.wsUrl = url;
  }

  setFlipped(flipped: boolean): void {
    this.flipped = flipped;
    if (this.lastRawPlacement) {
      const placement = parseEvoPlacement(this.lastRawPlacement, this.flipped);
      if (placement) this.listeners?.onBoardPlacement(placement);
    }
  }

  async connect(listeners: EboardListeners): Promise<void> {
    if (!this.isSupported()) {
      throw new Error("WebSocket is not supported in this browser.");
    }

    const resolvedUrl = normalizeEvoWsUrl(this.wsUrl);
    if (isMixedContentWsBlocked(resolvedUrl)) {
      throw new Error(
        "Browser blocks remote ws:// from an HTTPS page. Open scid-web over http:// (e.g. http://127.0.0.1:8780) or proxy the Evo via wss://."
      );
    }

    const token = ++this.connectToken;
    this.detachAndCloseSocket(false);
    this.listeners = listeners;
    this.lastRawPlacement = null;
    this.activeLedColors.clear();
    this.emitStatus({ state: "connecting", transport: "ws" });

    let ws: WebSocket;
    try {
      ws = new WebSocket(resolvedUrl);
    } catch (err) {
      if (this.connectToken !== token) return;
      const msg = err instanceof Error ? err.message : String(err);
      throw new Error(`Could not open WebSocket to ${resolvedUrl}: ${msg}`);
    }

    this.ws = ws;

    await new Promise<void>((resolve, reject) => {
      let settled = false;
      const finish = (fn: () => void) => {
        if (settled) return;
        settled = true;
        clearTimeout(timer);
        if (this.cancelPendingConnect === abortConnect) {
          this.cancelPendingConnect = null;
        }
        fn();
      };

      const abortConnect = () => {
        finish(() => resolve());
      };
      this.cancelPendingConnect = abortConnect;

      const timer = setTimeout(() => {
        finish(() => {
          if (this.ws === ws) {
            this.detachAndCloseSocket(false);
          }
          reject(
            new Error(
              `Timed out connecting to Chessnut Evo at ${resolvedUrl}. Make sure Chessnut Socket is open and visible on the Evo.`
            )
          );
        });
      }, CONNECT_TIMEOUT_MS);

      ws.onopen = () => {
        finish(() => {
          if (this.connectToken !== token || this.ws !== ws) {
            try {
              ws.close();
            } catch {
              // ignore
            }
            resolve();
            return;
          }
          resolve();
        });
      };

      ws.onerror = () => {
        finish(() => {
          if (this.ws === ws) {
            this.detachAndCloseSocket(false);
          }
          reject(
            new Error(
              `Failed to connect to Chessnut Evo at ${resolvedUrl}. Ensure Chessnut Socket is open and visible on the Evo.`
            )
          );
        });
      };

      ws.onclose = () => {
        finish(() => {
          if (this.ws === ws) {
            this.detachAndCloseSocket(false);
          }
          reject(
            new Error(
              `Connection to Chessnut Evo at ${resolvedUrl} closed before opening.`
            )
          );
        });
      };
    });

    if (this.connectToken !== token || this.ws !== ws) {
      return;
    }

    ws.onmessage = (ev: MessageEvent) => {
      if (this.connectToken !== token || this.ws !== ws) return;
      this.lastMessageAt = Date.now();
      this.clearHeartbeatTimeout();
      if (typeof ev.data !== "string") return;
      const raw = ev.data.trim();
      const canonical = parseEvoPlacement(raw, false);
      if (!canonical) return;
      if (canonical === this.lastRawPlacement) return;
      this.lastRawPlacement = canonical;
      const placement = this.flipped
        ? parseEvoPlacement(canonical, true)
        : canonical;
      if (placement) {
        this.listeners?.onBoardPlacement(placement);
      }
    };

    ws.onerror = () => {
      // onclose fires right after and updates status cleanly
    };

    ws.onclose = () => {
      if (this.connectToken !== token || this.ws !== ws) return;
      this.clearHeartbeat();
      this.ws = null;
      this.lastRawPlacement = null;
      this.activeLedColors.clear();
      this.emitStatus({
        state: "disconnected",
        error: "Chessnut Evo socket disconnected",
      });
    };

    let hostLabel = resolvedUrl;
    try {
      const parsed = new URL(resolvedUrl);
      hostLabel = isLoopbackHost(parsed.hostname)
        ? "Chessnut Evo (local)"
        : `Chessnut Evo (${parsed.hostname})`;
    } catch {
      hostLabel = "Chessnut Evo";
    }

    // Clear any stale hardware LEDs left from a prior session before notifying
    // listeners so initial LED writes cannot interleave ahead of "led off".
    await this.sendCommand(token, ws, "led off").catch(() => {});
    if (this.connectToken !== token || this.ws !== ws) return;

    this.emitStatus({
      state: "connected",
      deviceName: hostLabel,
      transport: "ws",
    });

    this.lastMessageAt = Date.now();
    this.startHeartbeat(token, ws);
    await this.sendCommand(token, ws, "fen").catch(() => {});
  }

  async disconnect(): Promise<void> {
    this.connectToken++;
    this.detachAndCloseSocket(true);
    this.emitStatus({ state: "disconnected" });
  }

  async setLeds(
    squares: readonly Key[],
    flipped: boolean,
    tone: EboardLedTone = "mismatch"
  ): Promise<void> {
    const ws = this.ws;
    const token = this.connectToken;
    if (!ws || ws.readyState !== WebSocket.OPEN) return;

    const target = buildEvoLedTargetMap(squares, flipped, tone);

    const batchSeq = ++this.ledBatchSeq;
    const run = async () => {
      if (
        this.connectToken !== token ||
        this.ws !== ws ||
        ws.readyState !== WebSocket.OPEN ||
        this.ledBatchSeq !== batchSeq
      ) {
        return;
      }

      const cmds = buildEvoLedCommands(this.activeLedColors, target);
      for (const cmd of cmds) {
        if (
          this.connectToken !== token ||
          this.ws !== ws ||
          ws.readyState !== WebSocket.OPEN ||
          this.ledBatchSeq !== batchSeq
        ) {
          return;
        }
        const sent = await this.paceAndSend(token, ws, cmd);
        if (!sent) return;
        if (cmd === "led off") {
          this.activeLedColors.clear();
        } else {
          const parts = cmd.split(" ");
          const idx = Number(parts[1]);
          if (parts[2] === "true") {
            this.activeLedColors.set(idx, parts.slice(3).join(" "));
          } else if (parts[2] === "false") {
            this.activeLedColors.delete(idx);
          }
        }
      }
    };

    const next = this.writeQueue.then(run, run);
    this.writeQueue = next.catch(() => {});
    return next;
  }

  async clearLeds(): Promise<void> {
    await this.setLeds([], this.flipped, "guide");
  }

  private async paceAndSend(
    token: number,
    ws: WebSocket,
    cmd: string
  ): Promise<boolean> {
    const now = Date.now();
    const waitMs = MIN_WRITE_INTERVAL_MS - (now - this.lastWriteAt);
    if (waitMs > 0) {
      await sleep(waitMs);
    }
    if (
      this.connectToken !== token ||
      this.ws !== ws ||
      ws.readyState !== WebSocket.OPEN
    ) {
      return false;
    }
    ws.send(cmd);
    if (cmd === "led off") {
      this.activeLedColors.clear();
    }
    this.lastWriteAt = Date.now();
    return true;
  }

  private sendCommand(
    token: number,
    ws: WebSocket,
    cmd: string
  ): Promise<boolean> {
    const run = async (): Promise<boolean> => {
      return await this.paceAndSend(token, ws, cmd);
    };
    const next = this.writeQueue.then(run, run);
    this.writeQueue = next.then(
      () => {},
      () => {}
    );
    return next;
  }

  private startHeartbeat(token: number, ws: WebSocket): void {
    this.clearHeartbeat();
    this.heartbeatInterval = setInterval(() => {
      if (
        this.connectToken !== token ||
        this.ws !== ws ||
        ws.readyState !== WebSocket.OPEN
      ) {
        this.clearHeartbeat();
        return;
      }
      // Only probe when idle so active play generates zero extra traffic.
      if (Date.now() - this.lastMessageAt < HEARTBEAT_INTERVAL_MS - 1500) {
        return;
      }
      if (this.heartbeatProbeInFlight || this.heartbeatTimeout !== null) {
        return;
      }
      this.heartbeatProbeInFlight = true;
      void this.sendCommand(token, ws, "fen")
        .then((sent) => {
          if (this.connectToken !== token || this.ws !== ws) return;
          if (!sent || !this.heartbeatProbeInFlight) {
            this.heartbeatProbeInFlight = false;
            return;
          }
          // Start the response deadline only after "fen" is actually written to
          // the socket so queued LED batches do not eat into the timeout.
          this.heartbeatTimeout = setTimeout(() => {
            this.heartbeatTimeout = null;
            this.heartbeatProbeInFlight = false;
            if (this.connectToken !== token || this.ws !== ws) return;
            this.detachAndCloseSocket(false);
            this.emitStatus({
              state: "disconnected",
              error: "Chessnut Evo stopped responding (asleep or network lost)",
            });
          }, HEARTBEAT_TIMEOUT_MS);
        })
        .catch(() => {
          if (this.connectToken !== token || this.ws !== ws) return;
          this.heartbeatProbeInFlight = false;
        });
    }, HEARTBEAT_INTERVAL_MS);
  }

  private clearHeartbeatTimeout(): void {
    this.heartbeatProbeInFlight = false;
    if (this.heartbeatTimeout !== null) {
      clearTimeout(this.heartbeatTimeout);
      this.heartbeatTimeout = null;
    }
  }

  private clearHeartbeat(): void {
    if (this.heartbeatInterval !== null) {
      clearInterval(this.heartbeatInterval);
      this.heartbeatInterval = null;
    }
    this.clearHeartbeatTimeout();
  }

  private detachAndCloseSocket(sendLedOff: boolean): void {
    this.clearHeartbeat();
    const abort = this.cancelPendingConnect;
    this.cancelPendingConnect = null;
    if (abort) abort();

    const ws = this.ws;
    this.ws = null;
    this.lastRawPlacement = null;
    this.activeLedColors.clear();
    this.ledBatchSeq++;
    if (!ws) return;
    ws.onopen = null;
    ws.onmessage = null;
    ws.onerror = null;
    ws.onclose = null;
    try {
      if (sendLedOff && ws.readyState === WebSocket.OPEN) {
        ws.send("led off");
      }
      if (
        ws.readyState === WebSocket.CONNECTING ||
        ws.readyState === WebSocket.OPEN
      ) {
        ws.close();
      }
    } catch {
      // ignore close errors
    }
  }

  private emitStatus(status: EboardStatus): void {
    this.listeners?.onStatus(status);
  }
}
