// Minimal typed subsets of WebHID and Web Bluetooth APIs so scid-web compiles
// cleanly with zero extra @types dependencies.

export interface HidReportInfo {
  reportId: number;
  items?: ReadonlyArray<{ reportSize?: number; reportCount?: number }>;
}

export interface HidCollectionInfo {
  usagePage?: number;
  usage?: number;
  inputReports?: ReadonlyArray<HidReportInfo>;
  outputReports?: ReadonlyArray<HidReportInfo>;
}

export interface HidInputReportEvent extends Event {
  readonly device: HidDeviceLike;
  readonly reportId: number;
  readonly data: DataView;
}

export interface HidConnectionEvent extends Event {
  readonly device: HidDeviceLike;
}

export interface HidDeviceLike extends EventTarget {
  readonly opened: boolean;
  readonly vendorId: number;
  readonly productId: number;
  readonly productName: string;
  readonly collections: ReadonlyArray<HidCollectionInfo>;
  open(): Promise<void>;
  close(): Promise<void>;
  sendReport(reportId: number, data: BufferSource): Promise<void>;
}

export interface HidLike extends EventTarget {
  requestDevice(options: {
    filters: ReadonlyArray<{ vendorId?: number; productId?: number }>;
  }): Promise<HidDeviceLike[]>;
  getDevices(): Promise<HidDeviceLike[]>;
}

export interface BleRemoteGattCharacteristicLike extends EventTarget {
  readonly uuid: string;
  readonly value?: DataView;
  startNotifications(): Promise<BleRemoteGattCharacteristicLike>;
  stopNotifications(): Promise<BleRemoteGattCharacteristicLike>;
  writeValueWithResponse?(value: BufferSource): Promise<void>;
  writeValueWithoutResponse?(value: BufferSource): Promise<void>;
  writeValue(value: BufferSource): Promise<void>;
  readValue(): Promise<DataView>;
}

export interface BleRemoteGattServiceLike {
  getCharacteristic(uuid: string): Promise<BleRemoteGattCharacteristicLike>;
}

export interface BleRemoteGattServerLike {
  readonly connected: boolean;
  connect(): Promise<BleRemoteGattServerLike>;
  disconnect(): void;
  getPrimaryService(uuid: string): Promise<BleRemoteGattServiceLike>;
}

export interface BleDeviceLike extends EventTarget {
  readonly id: string;
  readonly name?: string;
  readonly gatt?: BleRemoteGattServerLike;
}

export interface BluetoothLike {
  requestDevice(options: {
    filters?: ReadonlyArray<{
      namePrefix?: string;
      services?: string[];
    }>;
    optionalServices?: string[];
  }): Promise<BleDeviceLike>;
}

export function getNavigatorHid(): HidLike | undefined {
  if (typeof navigator === "undefined") return undefined;
  return (navigator as Navigator & { hid?: HidLike }).hid;
}

export function getNavigatorBluetooth(): BluetoothLike | undefined {
  if (typeof navigator === "undefined") return undefined;
  return (navigator as Navigator & { bluetooth?: BluetoothLike }).bluetooth;
}
