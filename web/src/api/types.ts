export interface HealthResponse {
  status: string;
  version: string;
  ecoLoaded: boolean;
  openBases: number;
}

export interface CatalogDb {
  id: string;
  name: string;
  codec: "SCID5" | "SCID4" | "PGN";
  sizeBytes: number;
}

export interface CatalogBook {
  id: string;
  name: string;
  category: string;
  sizeBytes: number;
}

export interface OpenBase {
  baseId: number;
  id: string;
  name: string;
  codec: string;
  sizeBytes: number;
  numGames: number;
  readOnly: boolean;
  description: string;
  type: string;
  openMs?: number;
}

export interface GameRow {
  gameNum: number;
  white: string;
  black: string;
  whiteElo: number;
  blackElo: number;
  avgElo?: number;
  result: string;
  date: string;
  eventDate?: string;
  year?: number;
  eco: string;
  plyCount: number;
  event: string;
  site: string;
  round: string;
  flags: string;
  comments: number;
  variations: number;
  nags: number;
  endMaterial?: string;
  customStart?: boolean;
  deleted?: boolean;
  rating?: number;
}

export interface GamesPageResponse {
  baseId: number;
  filterId: string;
  sort: string;
  start: number;
  total: number;
  matched: number;
  games: GameRow[];
}

export interface RawMoveNode {
  id: number;
  ply: number;
  san: string;
  uci: string;
  fen: string;
  nags: string[];
  comment: string;
  preComment?: string;
  variations?: RawMoveNode[][];
}

export interface GameDetailResponse {
  baseId: number;
  gameNum: number;
  tags: Record<string, string>;
  startFen: string;
  initialPly: number;
  rootComment: string;
  eco: string;
  ecoName: string;
  moves: RawMoveNode[];
  pgn: string;
}

export interface TreeMoveRow {
  san: string;
  uci: string;
  count: number;
  whiteWins: number;
  draws: number;
  blackWins: number;
  pct: number;
  scoreWhite: number;
  drawPct: number;
  avgElo: number;
  perfElo: number;
  avgYear: number;
  eco: string;
}

export interface TreeSummary {
  whiteWins: number;
  draws: number;
  blackWins: number;
  scoreWhite: number;
  avgElo: number;
}

export interface TreeTopGame {
  gameNum: number;
  white: string;
  black: string;
  whiteElo: number;
  blackElo: number;
  result: string;
  date: string;
  eco: string;
  event: string;
  ply: number;
}

export interface TreeResponse {
  baseId?: number;
  cancelled: boolean;
  reqId: number;
  cached?: boolean;
  elapsedMs?: number;
  totalGames?: number;
  summary?: TreeSummary;
  eco?: string;
  ecoName?: string;
  treeFilterId?: string;
  moves?: TreeMoveRow[];
  topGames?: TreeTopGame[];
}

export interface BookMoveRow {
  san: string;
  uci: string;
  pct: number;
  score?: number;
  depth?: number;
}

export interface BookMovesResponse {
  book: string;
  name: string;
  fen: string;
  moves: BookMoveRow[];
}

export interface EngineSpec {
  id: string;
  name: string;
  defaultMultiPV: number;
  defaultThreads: number;
  defaultHashMb: number;
}

export interface EngineInfoEvent {
  engineId: string;
  fen: string;
  depth: number;
  seldepth: number;
  multipv: number;
  scoreCp?: number;
  scoreMate?: number;
  bound?: string;
  nodes: number;
  nps: number;
  timeMs: number;
  pvUci: string[];
  pvSan: string[];
}

export interface EngineEvalResponse {
  ok: boolean;
  engineId: string;
  fen: string;
  depth: number;
  seldepth: number;
  scoreCp?: number;
  scoreMate?: number;
  bound?: string;
  nodes: number;
  nps: number;
  timeMs: number;
  bestMoveUci: string;
  pvUci: string[];
  pvSan: string[];
}

export interface HeaderSearchParams {
  player?: string;
  white?: string;
  black?: string;
  event?: string;
  site?: string;
  round?: string;
  dateMin?: string;
  dateMax?: string;
  eloMin?: number;
  eloMax?: number;
  weloMin?: number;
  weloMax?: number;
  beloMin?: number;
  beloMax?: number;
  ecoMin?: string;
  ecoMax?: string;
  result?: string;
  flags?: string;
  filterOp?: "RESET" | "AND" | "OR";
}

export interface HeaderSearchResponse {
  baseId: number;
  filterId: string;
  matched: number;
  total: number;
  elapsedMs: number;
}

export interface PositionSearchParams {
  fen: string;
  searchType: "exact" | "pawns" | "files" | "material";
  inVariations?: boolean;
  ignoreColors?: boolean;
  filterOp?: "RESET" | "AND" | "OR";
}

export interface MaterialPattern {
  piece: string;
  file?: string;
  rank?: string;
  exclude?: boolean;
}

export interface MaterialSearchParams {
  wqMin?: number;
  wqMax?: number;
  bqMin?: number;
  bqMax?: number;
  wrMin?: number;
  wrMax?: number;
  brMin?: number;
  brMax?: number;
  wbMin?: number;
  wbMax?: number;
  bbMin?: number;
  bbMax?: number;
  wnMin?: number;
  wnMax?: number;
  bnMin?: number;
  bnMax?: number;
  wpMin?: number;
  wpMax?: number;
  bpMin?: number;
  bpMax?: number;
  minMove?: number;
  maxMove?: number;
  matchLength?: number;
  bishops?: "any" | "same" | "opposite";
  diffMin?: number;
  diffMax?: number;
  ignoreColors?: boolean;
  patterns?: MaterialPattern[];
  filterOp?: "RESET" | "AND" | "OR";
}

export interface SaveGameResponse {
  baseId: number;
  gameNum: number;
  numGames: number;
  replaced: boolean;
  game: GameDetailResponse;
}

export interface NameSuggestion {
  name: string;
  count: number;
}

export interface NameSuggestionsResponse {
  baseId: number;
  type: string;
  query: string;
  matches: NameSuggestion[];
}
