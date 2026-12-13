import type { Key } from "chessground/types";
import type {
  EboardAdapter,
  EboardListeners,
  EboardStatus,
} from "./types";
import {
  getNavigatorBluetooth,
  getNavigatorHid,
  type BleDeviceLike,
  type BleRemoteGattCharacteristicLike,
  type HidConnectionEvent,
  type HidDeviceLike,
  type HidInputReportEvent,
} from "./webHardwareTypes";

// Chessnut USB Vendor ID (Air, Air+, Go, Pro)
export const CHESSNUT_USB_VENDOR_ID = 0x2d80;

// Chessnut BLE GATT Services & Characteristics (EasyLink protocol)
export const CHESSNUT_FEN_SERVICE_UUID =
  "1b7e8261-2877-41c3-b46e-cf057c562023";
export const CHESSNUT_FEN_CHAR_UUID =
  "1b7e8262-2877-41c3-b46e-cf057c562023";
export const CHESSNUT_OP_SERVICE_UUID =
  "1b7e8271-2877-41c3-b46e-cf057c562023";
export const CHESSNUT_OP_WRITE_CHAR_UUID =
  "1b7e8272-2877-41c3-b46e-cf057c562023";
export const CHESSNUT_OP_NOTIFY_CHAR_UUID =
  "1b7e8273-2877-41c3-b46e-cf057c562023";

// Commands
const CMD_REALTIME_MODE = new Uint8Array([0x21, 0x01, 0x00]);
const CMD_BATTERY_QUERY = new Uint8Array([0x29, 0x01, 0x00]);

// Piece nibble lookup table (Chessnut EasyLink specification)
const PIECE_BY_NIBBLE: readonly string[] = [
  "",  // 0x0 empty
  "q", // 0x1 black queen
  "k", // 0x2 black king
  "b", // 0x3 black bishop
  "p", // 0x4 black pawn
  "n", // 0x5 black knight
  "R", // 0x6 white rook
  "P", // 0x7 white pawn
  "r", // 0x8 black rook
  "B", // 0x9 white bishop
  "N", // 0xA white knight
  "Q", // 0xB white queen
  "K", // 0xC white king
];

/**
 * Decode Chessnut's 32-byte packed piece state into a standard FEN piece-placement
 * string (ranks 8 down to 1, files a to h).
 *
 * Wire order is 64 squares: h8, g8, ..., a8, h7, ..., a1.
 * Within each byte: low nibble (& 0x0f) is the first square (e.g. h8),
 * high nibble (>> 4) is the second square (e.g. g8).
 *
 * When `flipped` is true (physical board rotated 180° so Black is nearest the user),
 * the 64 squares are reversed so physical h8 maps to logical a1.
 */
export function decodeChessnutPlacement(
  boardBytes: Uint8Array,
  flipped = false
): string | null {
  if (boardBytes.length < 32) return null;

  // Unpack all 64 squares in wire order (h8, g8, ..., a1)
  const wireSquares: string[] = new Array(64);
  for (let i = 0; i < 32; i++) {
    const b = boardBytes[i];
    wireSquares[i * 2] = PIECE_BY_NIBBLE[b & 0x0f] ?? "";
    wireSquares[i * 2 + 1] = PIECE_BY_NIBBLE[(b >> 4) & 0x0f] ?? "";
  }

  // Convert to FEN order (rank 8..1, file a..h).
  // Normal: rank r (0=rank8..7=rank1), file f (0=a..7=h) -> wire index = r * 8 + (7 - f)
  // Flipped 180°: physical (r, f) is logical (7 - r, 7 - f) -> wire index = (7 - r) * 8 + f
  const ranks: string[] = [];
  for (let r = 0; r < 8; r++) {
    let rankStr = "";
    let empty = 0;
    for (let f = 0; f < 8; f++) {
      const wireIdx = flipped ? (7 - r) * 8 + f : r * 8 + (7 - f);
      const piece = wireSquares[wireIdx];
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
    ranks.push(rankStr);
  }
  return ranks.join("/");
}

/**
 * Encode a list of algebraic squares (e.g. ["e2", "e4"]) into Chessnut's 10-byte
 * LED command: [0x0A, 0x08, R8, R7, R6, R5, R4, R3, R2, R1].
 *
 * Within each rank byte (normal orientation):
 *   a=bit7 (0x80), b=bit6 (0x40), ..., e=bit3 (0x08), ..., h=bit0 (0x01).
 * When `flipped` is true, each square is rotated 180° before setting its LED bit.
 */
export function encodeChessnutLeds(
  squares: readonly Key[],
  flipped = false
): Uint8Array<ArrayBuffer> {
  const pkt = new Uint8Array(10);
  pkt[0] = 0x0a;
  pkt[1] = 0x08;
  for (const sq of squares) {
    if (sq.length !== 2) continue;
    const file = sq.charCodeAt(0) - 97; // 0 (a) .. 7 (h)
    const rank = sq.charCodeAt(1) - 49; // 0 (rank 1) .. 7 (rank 8)
    if (file < 0 || file > 7 || rank < 0 || rank > 7) continue;

    const physRow = flipped ? rank : 7 - rank; // 0 = physical rank 8 .. 7 = physical rank 1
    const physFile = flipped ? 7 - file : file; // 0 = physical a .. 7 = physical h
    pkt[2 + physRow] |= 1 << (7 - physFile);
  }
  return pkt;
}

/**
 * Extract the 32-byte board state slice from a raw Chessnut packet (either BLE
 * header 0x01 0x24 or USB HID header 0x01 0x3D, with or without separate reportId).
 */
export function extractChessnutBoardSlice(
  bytes: Uint8Array,
  reportId = 0
): Uint8Array | null {
  if (
    reportId === 0x01 &&
    bytes.length >= 33 &&
    (bytes[0] === 0x3d || bytes[0] === 0x24)
  ) {
    return bytes.subarray(1, 33);
  }
  if (
    bytes.length >= 34 &&
    bytes[0] === 0x01 &&
    (bytes[1] === 0x3d || bytes[1] === 0x24)
  ) {
    return bytes.subarray(2, 34);
  }
  return null;
}

/**
 * Extract battery status from a 0x2A response packet:
 * [0x2A, 0x02, levelByte, extraByte] (with or without separate HID reportId).
 *
 * Chessnut BLE encodes bit 7 of levelByte as the charging flag and bits 0..6
 * as percentage (e.g. 0xB2 = charging + 50%), while USB may use extraByte != 0
 * for charging with a 0..100 levelByte. Supporting both keeps BLE and USB exact.
 */
export function parseChessnutBattery(
  bytes: Uint8Array,
  reportId = 0
): { batteryPct: number; charging: boolean } | null {
  let rawLevel: number;
  let extra: number;
  if (reportId === 0x2a && bytes.length >= 3 && bytes[0] === 0x02) {
    rawLevel = bytes[1];
    extra = bytes[2];
  } else if (bytes.length >= 4 && bytes[0] === 0x2a && bytes[1] === 0x02) {
    rawLevel = bytes[2];
    extra = bytes[3];
  } else {
    return null;
  }
  const chargingBit = (rawLevel & 0x80) !== 0;
  const pct = Math.max(0, Math.min(100, rawLevel & 0x7f));
  return {
    batteryPct: pct,
    charging: chargingBit || extra !== 0,
  };
}

function getOutputReportByteLength(
  device: HidDeviceLike,
  targetReportId: number
): number | null {
  for (const col of device.collections) {
    if (!col.outputReports) continue;
    for (const rep of col.outputReports) {
      if (rep.reportId === targetReportId) {
        let bits = 0;
        for (const item of rep.items ?? []) {
          bits += (item.reportSize ?? 0) * (item.reportCount ?? 0);
        }
        return bits > 0 ? Math.ceil(bits / 8) : 0;
      }
    }
  }
  return null;
}

function isPickerCancelError(err: unknown): boolean {
  if (!(err instanceof Error)) return false;
  return err.name === "NotFoundError" || err.name === "AbortError";
}

function bytesEqual(a: Uint8Array | null, b: Uint8Array): boolean {
  if (!a || a.length !== b.length) return false;
  for (let i = 0; i < a.length; i++) {
    if (a[i] !== b[i]) return false;
  }
  return true;
}

// ---------------------------------------------------------------------------
// USB WebHID Adapter (Chessnut Pro, Air, Air+, Go)
// ---------------------------------------------------------------------------

export class ChessnutUsbAdapter implements EboardAdapter {
  readonly id = "chessnut-usb";
  readonly label = "Chessnut (USB)";
  readonly transport = "usb" as const;

  private device: HidDeviceLike | null = null;
  private listeners: EboardListeners | null = null;
  private flipped = false;
  private lastBoardBytes: Uint8Array | null = null;
  private lastStatus: EboardStatus = { state: "disconnected" };
  private batteryTimer: number | null = null;
  private writeQueue: Promise<void> = Promise.resolve();
  private connectToken = 0;

  private readonly onInputReport = (ev: Event) => {
    const e = ev as HidInputReportEvent;
    const bytes = new Uint8Array(
      e.data.buffer,
      e.data.byteOffset,
      e.data.byteLength
    );
    const bat = parseChessnutBattery(bytes, e.reportId);
    if (bat) {
      this.emitStatus({
        ...this.lastStatus,
        batteryPct: bat.batteryPct,
        charging: bat.charging,
      });
      return;
    }
    const slice = extractChessnutBoardSlice(bytes, e.reportId);
    if (slice) {
      if (bytesEqual(this.lastBoardBytes, slice)) return;
      this.lastBoardBytes = slice.slice();
      const placement = decodeChessnutPlacement(this.lastBoardBytes, this.flipped);
      if (placement) this.listeners?.onBoardPlacement(placement);
    }
  };

  private readonly onHidDisconnect = (ev: Event) => {
    const e = ev as HidConnectionEvent;
    if (this.device && e.device === this.device) {
      this.cleanupLocal();
      this.emitStatus({
        state: "disconnected",
        error: "USB board disconnected",
      });
    }
  };

  isSupported(): boolean {
    return Boolean(getNavigatorHid());
  }

  setFlipped(flipped: boolean): void {
    this.flipped = flipped;
    if (this.lastBoardBytes) {
      const placement = decodeChessnutPlacement(this.lastBoardBytes, this.flipped);
      if (placement) this.listeners?.onBoardPlacement(placement);
    }
  }

  async connect(listeners: EboardListeners): Promise<void> {
    const hid = getNavigatorHid();
    if (!hid) {
      throw new Error(
        "WebHID is not supported in this browser (use Chrome, Brave, or Edge)."
      );
    }

    const token = ++this.connectToken;
    this.listeners = listeners;
    this.emitStatus({ state: "connecting", transport: "usb" });

    let devices: HidDeviceLike[];
    try {
      devices = await hid.requestDevice({
        filters: [{ vendorId: CHESSNUT_USB_VENDOR_ID }],
      });
    } catch (err) {
      if (this.connectToken !== token) return;
      this.emitStatus({ state: "disconnected" });
      if (isPickerCancelError(err)) {
        return;
      }
      throw err;
    }

    if (this.connectToken !== token) return;

    if (devices.length === 0) {
      this.emitStatus({ state: "disconnected" });
      return;
    }

    // Prefer the collection that has output reports (vendor HID interface)
    const device =
      devices.find((d) =>
        d.collections.some((c) => (c.outputReports?.length ?? 0) > 0)
      ) ?? devices[0];

    try {
      if (!device.opened) {
        await device.open();
      }
      if (this.connectToken !== token) {
        if (device.opened) await device.close().catch(() => {});
        return;
      }
      this.device = device;
      this.lastBoardBytes = null;
      device.addEventListener("inputreport", this.onInputReport);
      hid.addEventListener("disconnect", this.onHidDisconnect);

      this.emitStatus({
        state: "connected",
        transport: "usb",
        deviceName: device.productName || "Chessnut USB",
      });

      await this.sendCommand(CMD_REALTIME_MODE);
      if (this.connectToken !== token) return;
      await this.sendCommand(CMD_BATTERY_QUERY).catch(() => {});
      if (this.connectToken !== token) return;
      this.batteryTimer = window.setInterval(() => {
        this.sendCommand(CMD_BATTERY_QUERY).catch(() => {});
      }, 60_000);
    } catch (err) {
      if (this.connectToken !== token) {
        if (device.opened) await device.close().catch(() => {});
        return;
      }
      this.cleanupLocal();
      if (device.opened) await device.close().catch(() => {});
      const msg = err instanceof Error ? err.message : String(err);
      this.emitStatus({ state: "error", transport: "usb", error: msg });
      throw err;
    }
  }

  async disconnect(): Promise<void> {
    this.connectToken++;
    const dev = this.device;
    if (dev) {
      await this.clearLeds().catch(() => {});
    }
    this.cleanupLocal();
    if (dev && dev.opened) {
      await dev.close().catch(() => {});
    }
    this.emitStatus({ state: "disconnected" });
  }

  async setLeds(squares: readonly Key[], flipped: boolean): Promise<void> {
    if (!this.device?.opened) return;
    await this.sendCommand(encodeChessnutLeds(squares, flipped));
  }

  async clearLeds(): Promise<void> {
    await this.setLeds([], false);
  }

  private sendCommand(cmd: Uint8Array): Promise<void> {
    const run = async () => {
      const dev = this.device;
      if (!dev?.opened) return;

      // Inspect HID descriptor to determine whether cmd[0] is an explicit reportId
      // or part of a reportId=0 payload.
      const explicitLen = getOutputReportByteLength(dev, cmd[0]);
      if (explicitLen !== null) {
        const body = cmd.subarray(1);
        const len = explicitLen > 0 ? Math.max(explicitLen, body.length) : body.length;
        const payload = new Uint8Array(len);
        payload.set(body);
        await dev.sendReport(cmd[0], payload);
        return;
      }

      const zeroLen = getOutputReportByteLength(dev, 0);
      const len = zeroLen && zeroLen > 0 ? Math.max(zeroLen, cmd.length) : cmd.length;
      const payload = new Uint8Array(len);
      payload.set(cmd);
      await dev.sendReport(0, payload);
    };

    this.writeQueue = this.writeQueue.then(run, run);
    return this.writeQueue;
  }

  private cleanupLocal(): void {
    this.connectToken++;
    if (this.batteryTimer !== null) {
      window.clearInterval(this.batteryTimer);
      this.batteryTimer = null;
    }
    const hid = getNavigatorHid();
    hid?.removeEventListener("disconnect", this.onHidDisconnect);
    if (this.device) {
      this.device.removeEventListener("inputreport", this.onInputReport);
      this.device = null;
    }
    this.lastBoardBytes = null;
  }

  private emitStatus(status: EboardStatus): void {
    this.lastStatus = status;
    this.listeners?.onStatus(status);
  }
}

// ---------------------------------------------------------------------------
// Bluetooth LE Adapter (Chessnut Pro, Air, Air+, Go)
// ---------------------------------------------------------------------------

export class ChessnutBleAdapter implements EboardAdapter {
  readonly id = "chessnut-ble";
  readonly label = "Chessnut (Bluetooth)";
  readonly transport = "ble" as const;

  private device: BleDeviceLike | null = null;
  private fenChar: BleRemoteGattCharacteristicLike | null = null;
  private writeChar: BleRemoteGattCharacteristicLike | null = null;
  private opNotifyChar: BleRemoteGattCharacteristicLike | null = null;
  private listeners: EboardListeners | null = null;
  private flipped = false;
  private lastBoardBytes: Uint8Array | null = null;
  private lastStatus: EboardStatus = { state: "disconnected" };
  private batteryTimer: number | null = null;
  private writeQueue: Promise<void> = Promise.resolve();
  private connectToken = 0;

  private readonly onFenNotify = (ev: Event) => {
    const ch = ev.target as BleRemoteGattCharacteristicLike | null;
    const dv = ch?.value;
    if (!dv) return;
    const bytes = new Uint8Array(dv.buffer, dv.byteOffset, dv.byteLength);
    const slice = extractChessnutBoardSlice(bytes, 0);
    if (!slice) return;
    if (bytesEqual(this.lastBoardBytes, slice)) return;
    this.lastBoardBytes = slice.slice();
    const placement = decodeChessnutPlacement(this.lastBoardBytes, this.flipped);
    if (placement) this.listeners?.onBoardPlacement(placement);
  };

  private readonly onOpNotify = (ev: Event) => {
    const ch = ev.target as BleRemoteGattCharacteristicLike | null;
    const dv = ch?.value;
    if (!dv) return;
    const bytes = new Uint8Array(dv.buffer, dv.byteOffset, dv.byteLength);
    const bat = parseChessnutBattery(bytes, 0);
    if (bat) {
      this.emitStatus({
        ...this.lastStatus,
        batteryPct: bat.batteryPct,
        charging: bat.charging,
      });
    }
  };

  private readonly onGattDisconnected = () => {
    this.cleanupLocal();
    this.emitStatus({
      state: "disconnected",
      error: "Bluetooth board disconnected",
    });
  };

  isSupported(): boolean {
    return Boolean(getNavigatorBluetooth());
  }

  setFlipped(flipped: boolean): void {
    this.flipped = flipped;
    if (this.lastBoardBytes) {
      const placement = decodeChessnutPlacement(this.lastBoardBytes, this.flipped);
      if (placement) this.listeners?.onBoardPlacement(placement);
    }
  }

  async connect(listeners: EboardListeners): Promise<void> {
    const bt = getNavigatorBluetooth();
    if (!bt) {
      throw new Error(
        "Web Bluetooth is not supported in this browser (use Chrome, Brave, or Edge over HTTPS/localhost)."
      );
    }

    const token = ++this.connectToken;
    this.listeners = listeners;
    this.emitStatus({ state: "connecting", transport: "ble" });

    let device: BleDeviceLike;
    try {
      device = await bt.requestDevice({
        filters: [
          { namePrefix: "Chessnut" },
          { namePrefix: "Smart Chess" },
          { services: [CHESSNUT_FEN_SERVICE_UUID] },
        ],
        optionalServices: [
          CHESSNUT_FEN_SERVICE_UUID,
          CHESSNUT_OP_SERVICE_UUID,
        ],
      });
    } catch (err) {
      if (this.connectToken !== token) return;
      this.emitStatus({ state: "disconnected" });
      if (isPickerCancelError(err)) {
        // User cancelled the Bluetooth picker
        return;
      }
      throw err;
    }

    if (this.connectToken !== token) return;

    const abortBle = () => {
      device.removeEventListener(
        "gattserverdisconnected",
        this.onGattDisconnected
      );
      if (device.gatt?.connected) {
        device.gatt.disconnect();
      }
    };

    try {
      if (!device.gatt) {
        throw new Error("Selected Bluetooth device does not expose GATT.");
      }
      this.device = device;
      this.lastBoardBytes = null;
      device.addEventListener("gattserverdisconnected", this.onGattDisconnected);

      const server = await device.gatt.connect();
      if (this.connectToken !== token || this.device !== device) {
        abortBle();
        return;
      }
      const fenService = await server.getPrimaryService(CHESSNUT_FEN_SERVICE_UUID);
      if (this.connectToken !== token || this.device !== device) {
        abortBle();
        return;
      }
      const opService = await server.getPrimaryService(CHESSNUT_OP_SERVICE_UUID);
      if (this.connectToken !== token || this.device !== device) {
        abortBle();
        return;
      }

      const fenChar = await fenService.getCharacteristic(CHESSNUT_FEN_CHAR_UUID);
      if (this.connectToken !== token || this.device !== device) {
        abortBle();
        return;
      }
      const writeChar = await opService.getCharacteristic(CHESSNUT_OP_WRITE_CHAR_UUID);
      if (this.connectToken !== token || this.device !== device) {
        abortBle();
        return;
      }
      const opNotifyChar = await opService
        .getCharacteristic(CHESSNUT_OP_NOTIFY_CHAR_UUID)
        .catch(() => null);
      if (this.connectToken !== token || this.device !== device) {
        abortBle();
        return;
      }

      this.fenChar = fenChar;
      this.writeChar = writeChar;
      this.opNotifyChar = opNotifyChar;

      fenChar.addEventListener("characteristicvaluechanged", this.onFenNotify);
      await fenChar.startNotifications();
      if (this.connectToken !== token || this.device !== device) {
        fenChar.removeEventListener("characteristicvaluechanged", this.onFenNotify);
        await fenChar.stopNotifications().catch(() => {});
        abortBle();
        return;
      }

      if (opNotifyChar) {
        opNotifyChar.addEventListener("characteristicvaluechanged", this.onOpNotify);
        await opNotifyChar.startNotifications().catch(() => {});
        if (this.connectToken !== token || this.device !== device) {
          opNotifyChar.removeEventListener(
            "characteristicvaluechanged",
            this.onOpNotify
          );
          await opNotifyChar.stopNotifications().catch(() => {});
          fenChar.removeEventListener("characteristicvaluechanged", this.onFenNotify);
          await fenChar.stopNotifications().catch(() => {});
          abortBle();
          return;
        }
      }

      this.emitStatus({
        state: "connected",
        transport: "ble",
        deviceName: device.name || "Chessnut BLE",
      });

      await this.writeCommand(CMD_REALTIME_MODE);
      if (this.connectToken !== token || this.device !== device) return;
      await this.writeCommand(CMD_BATTERY_QUERY).catch(() => {});
      if (this.connectToken !== token || this.device !== device) return;
      this.batteryTimer = window.setInterval(() => {
        this.writeCommand(CMD_BATTERY_QUERY).catch(() => {});
      }, 60_000);
    } catch (err) {
      if (this.connectToken !== token || this.device !== device) {
        abortBle();
        return;
      }
      this.cleanupLocal();
      if (device.gatt?.connected) device.gatt.disconnect();
      const msg = err instanceof Error ? err.message : String(err);
      this.emitStatus({ state: "error", transport: "ble", error: msg });
      throw err;
    }
  }

  async disconnect(): Promise<void> {
    this.connectToken++;
    const dev = this.device;
    if (dev?.gatt?.connected) {
      await this.clearLeds().catch(() => {});
    }
    this.cleanupLocal();
    if (dev?.gatt?.connected) {
      dev.gatt.disconnect();
    }
    this.emitStatus({ state: "disconnected" });
  }

  async setLeds(squares: readonly Key[], flipped: boolean): Promise<void> {
    if (!this.writeChar || !this.device?.gatt?.connected) return;
    await this.writeCommand(encodeChessnutLeds(squares, flipped));
  }

  async clearLeds(): Promise<void> {
    await this.setLeds([], false);
  }

  private writeCommand(cmd: Uint8Array): Promise<void> {
    const payload = new Uint8Array(cmd);
    const run = async () => {
      const ch = this.writeChar;
      if (!ch || !this.device?.gatt?.connected) return;
      if (ch.writeValueWithResponse) {
        await ch.writeValueWithResponse(payload);
      } else {
        await ch.writeValue(payload);
      }
    };
    this.writeQueue = this.writeQueue.then(run, run);
    return this.writeQueue;
  }

  private cleanupLocal(): void {
    this.connectToken++;
    if (this.batteryTimer !== null) {
      window.clearInterval(this.batteryTimer);
      this.batteryTimer = null;
    }
    if (this.fenChar) {
      this.fenChar.removeEventListener("characteristicvaluechanged", this.onFenNotify);
      this.fenChar.stopNotifications().catch(() => {});
      this.fenChar = null;
    }
    if (this.opNotifyChar) {
      this.opNotifyChar.removeEventListener("characteristicvaluechanged", this.onOpNotify);
      this.opNotifyChar.stopNotifications().catch(() => {});
      this.opNotifyChar = null;
    }
    this.writeChar = null;
    if (this.device) {
      this.device.removeEventListener(
        "gattserverdisconnected",
        this.onGattDisconnected
      );
      this.device = null;
    }
    this.lastBoardBytes = null;
  }

  private emitStatus(status: EboardStatus): void {
    this.lastStatus = status;
    this.listeners?.onStatus(status);
  }
}
