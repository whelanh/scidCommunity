export type UiScalePref = "auto" | "compact" | "normal" | "tablet" | "large";
export type ResolvedUiScale = "compact" | "normal" | "tablet" | "large";

export const UI_SCALE_STORAGE_KEY = "scid-web-ui-scale";

export const UI_SCALE_OPTIONS: readonly {
  value: UiScalePref;
  label: string;
}[] = [
  { value: "auto", label: "Auto" },
  { value: "compact", label: "Compact" },
  { value: "normal", label: "Normal" },
  { value: "tablet", label: "Tablet" },
  { value: "large", label: "Large" },
];

export function isCoarsePointer(): boolean {
  if (typeof window === "undefined" || !window.matchMedia) return false;
  return window.matchMedia("(pointer: coarse)").matches;
}

export function loadUiScalePref(): UiScalePref {
  try {
    const raw = localStorage.getItem(UI_SCALE_STORAGE_KEY);
    if (
      raw === "auto" ||
      raw === "compact" ||
      raw === "normal" ||
      raw === "tablet" ||
      raw === "large"
    ) {
      return raw;
    }
  } catch {
    // ignore storage errors
  }
  return "auto";
}

export function saveUiScalePref(pref: UiScalePref): void {
  try {
    localStorage.setItem(UI_SCALE_STORAGE_KEY, pref);
  } catch {
    // ignore storage errors
  }
}

export function resolveUiScale(
  pref: UiScalePref,
  coarsePointer: boolean
): ResolvedUiScale {
  if (pref === "auto") {
    return coarsePointer ? "tablet" : "normal";
  }
  return pref;
}

export function gameListRowHeight(scale: ResolvedUiScale): number {
  switch (scale) {
    case "compact":
      return 26;
    case "normal":
      return 28;
    case "tablet":
      return 46;
    case "large":
      return 52;
  }
}

export function gameListColumnScale(scale: ResolvedUiScale): number {
  switch (scale) {
    case "compact":
      return 0.95;
    case "normal":
      return 1;
    case "tablet":
      return 1.32;
    case "large":
      return 1.48;
  }
}
