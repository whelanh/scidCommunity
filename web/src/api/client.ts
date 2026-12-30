import type {
  BookMovesResponse,
  CatalogBook,
  CatalogDb,
  EngineEvalResponse,
  EngineSpec,
  GameDetailResponse,
  GamesPageResponse,
  HeaderSearchParams,
  HeaderSearchResponse,
  HealthResponse,
  MaterialSearchParams,
  NameSuggestionsResponse,
  OpenBase,
  PositionSearchParams,
  SaveGameResponse,
  TreeResponse,
} from "./types";

const BASE_URL = "/api/v1";

export function getSessionToken(): string {
  if (typeof document !== "undefined") {
    const meta = document.querySelector('meta[name="scid-web-token"]');
    const content = meta?.getAttribute("content");
    if (content) return content;
  }
  const envToken = (import.meta as unknown as { env?: Record<string, string> })
    .env?.VITE_SCID_WEB_TOKEN;
  return envToken || "";
}

async function reqJson<T>(url: string, init?: RequestInit): Promise<T> {
  const token = getSessionToken();
  const headers = new Headers(init?.headers);
  if (token && !headers.has("X-Scid-Token")) {
    headers.set("X-Scid-Token", token);
  }
  const res = await fetch(url, { ...init, headers });
  const data = await res.json().catch(() => ({}));
  if (!res.ok) {
    throw new Error(data.error || `HTTP ${res.status}`);
  }
  return data as T;
}

export const api = {
  health(): Promise<HealthResponse> {
    return reqJson(`${BASE_URL}/health`);
  },

  catalogDatabases(): Promise<{ databases: CatalogDb[] }> {
    return reqJson(`${BASE_URL}/catalog/databases`);
  },

  catalogBooks(): Promise<{ books: CatalogBook[] }> {
    return reqJson(`${BASE_URL}/catalog/books`);
  },

  listEngines(): Promise<{ engines: EngineSpec[] }> {
    return reqJson(`${BASE_URL}/engines`);
  },

  listBases(): Promise<{ bases: OpenBase[] }> {
    return reqJson(`${BASE_URL}/bases`);
  },

  openBase(path: string): Promise<OpenBase> {
    return reqJson(`${BASE_URL}/bases/open`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ path }),
    });
  },

  closeBase(baseId: number): Promise<{ closed: number }> {
    return reqJson(`${BASE_URL}/bases/${baseId}/close`, { method: "POST" });
  },

  listGames(
    baseId: number,
    params: { filterId?: string; sort?: string; start: number; count: number },
    signal?: AbortSignal
  ): Promise<GamesPageResponse> {
    const qs = new URLSearchParams();
    if (params.filterId) qs.set("filterId", params.filterId);
    if (params.sort) qs.set("sort", params.sort);
    qs.set("start", String(params.start));
    qs.set("count", String(params.count));
    return reqJson(`${BASE_URL}/bases/${baseId}/games?${qs.toString()}`, { signal });
  },

  getGame(
    baseId: number,
    gameNum: number,
    signal?: AbortSignal
  ): Promise<GameDetailResponse> {
    return reqJson(`${BASE_URL}/bases/${baseId}/games/${gameNum}`, { signal });
  },

  searchHeader(
    baseId: number,
    sessionId: string,
    params: HeaderSearchParams
  ): Promise<HeaderSearchResponse> {
    return reqJson(`${BASE_URL}/bases/${baseId}/search/header`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ sessionId, ...params }),
    });
  },

  searchPosition(
    baseId: number,
    sessionId: string,
    params: PositionSearchParams
  ): Promise<HeaderSearchResponse> {
    return reqJson(`${BASE_URL}/bases/${baseId}/search/position`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ sessionId, ...params }),
    });
  },

  searchMaterial(
    baseId: number,
    sessionId: string,
    params: MaterialSearchParams
  ): Promise<HeaderSearchResponse> {
    return reqJson(`${BASE_URL}/bases/${baseId}/search/material`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ sessionId, ...params }),
    });
  },

  saveGame(
    baseId: number,
    body: { gameNum?: number | null; pgn: string }
  ): Promise<SaveGameResponse> {
    return reqJson(`${BASE_URL}/bases/${baseId}/games/save`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(body),
    });
  },

  resetFilter(
    baseId: number,
    sessionId: string
  ): Promise<{ baseId: number; filterId: string; matched: number; total: number }> {
    return reqJson(`${BASE_URL}/bases/${baseId}/search/reset`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ sessionId }),
    });
  },

  suggestNames(
    baseId: number,
    type: "player" | "event" | "site" | "round",
    q: string,
    limit = 15,
    signal?: AbortSignal
  ): Promise<NameSuggestionsResponse> {
    const qs = new URLSearchParams({
      type,
      q,
      limit: String(limit),
    });
    return reqJson(`${BASE_URL}/bases/${baseId}/names?${qs.toString()}`, {
      signal,
    });
  },

  queryTree(
    baseId: number,
    body: {
      fen: string;
      sessionId: string;
      reqId: number;
      filterId?: string;
      sort?: "frequency" | "score" | "alpha";
      applyToFilter?: boolean;
    },
    signal?: AbortSignal
  ): Promise<TreeResponse> {
    return reqJson(`${BASE_URL}/bases/${baseId}/tree`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(body),
      signal,
    });
  },

  lookupEco(fen: string, signal?: AbortSignal): Promise<{ eco: string; name: string }> {
    return reqJson(`${BASE_URL}/eco?fen=${encodeURIComponent(fen)}`, { signal });
  },

  queryBookMoves(
    book: string,
    fen: string,
    signal?: AbortSignal
  ): Promise<BookMovesResponse> {
    const qs = new URLSearchParams({ book, fen });
    return reqJson(`${BASE_URL}/books/moves?${qs.toString()}`, { signal });
  },

  startEngine(body: {
    sessionId: string;
    engineId: string;
    fen: string;
    multipv: number;
    threads?: number;
    hashMb?: number;
  }): Promise<{ ok: boolean; engineId?: string; searchGen?: number }> {
    return reqJson(`${BASE_URL}/engine/analyze`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(body),
    });
  },

  stopEngine(sessionId: string): Promise<{ ok: boolean }> {
    return reqJson(`${BASE_URL}/engine/stop`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ sessionId }),
    });
  },

  evalPosition(
    body: {
      sessionId: string;
      engineId: string;
      fen: string;
      movetimeMs?: number;
      depth?: number;
      threads?: number;
      hashMb?: number;
    },
    signal?: AbortSignal
  ): Promise<EngineEvalResponse> {
    return reqJson(`${BASE_URL}/engine/eval`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(body),
      signal,
    });
  },

  stopEngineKeepalive(sessionId: string): void {
    const token = getSessionToken();
    const headers: Record<string, string> = {
      "Content-Type": "application/json",
    };
    if (token) {
      headers["X-Scid-Token"] = token;
    }
    fetch(`${BASE_URL}/engine/stop`, {
      method: "POST",
      headers,
      body: JSON.stringify({ sessionId }),
      keepalive: true,
    }).catch(() => {});
  },
};
