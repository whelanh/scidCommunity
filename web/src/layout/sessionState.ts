// Per-tab session persistence so Ctrl+R / page reload restores the active
// database, game number, and ply position without clobbering other tabs.

export const SESSION_STATE_KEY = "scid-web-session-v1";

export interface SavedSessionState {
  baseName: string | null;
  gameNum: number | null;
  ply: number;
  fen: string;
}

export function loadSavedSessionState(): SavedSessionState | null {
  if (typeof window === "undefined") return null;
  try {
    const raw = window.sessionStorage.getItem(SESSION_STATE_KEY);
    if (!raw) return null;
    const parsed = JSON.parse(raw) as Partial<SavedSessionState>;
    if (!parsed || typeof parsed !== "object") return null;
    const baseName =
      typeof parsed.baseName === "string" && parsed.baseName.trim()
        ? parsed.baseName
        : null;
    const gameNum =
      typeof parsed.gameNum === "number" &&
      Number.isInteger(parsed.gameNum) &&
      parsed.gameNum > 0
        ? parsed.gameNum
        : null;
    const ply =
      typeof parsed.ply === "number" &&
      Number.isInteger(parsed.ply) &&
      parsed.ply >= 0
        ? parsed.ply
        : 0;
    const fen = typeof parsed.fen === "string" ? parsed.fen : "";
    if (!baseName && gameNum === null) return null;
    return { baseName, gameNum, ply, fen };
  } catch {
    return null;
  }
}

export function saveSessionState(state: SavedSessionState): void {
  if (typeof window === "undefined") return;
  try {
    window.sessionStorage.setItem(SESSION_STATE_KEY, JSON.stringify(state));
  } catch {
    // ignore storage quota/privacy errors
  }
}

export function clearSessionState(): void {
  if (typeof window === "undefined") return;
  try {
    window.sessionStorage.removeItem(SESSION_STATE_KEY);
  } catch {
    // ignore storage errors
  }
}
