import { useCallback, useEffect, useMemo, useRef, useState } from "react";
import { api, getSessionToken } from "./api/client";
import type {
  BookMovesResponse,
  CatalogBook,
  CatalogDb,
  EngineInfoEvent,
  EngineSpec,
  HeaderSearchParams,
  MaterialSearchParams,
  OpenBase,
  PositionSearchParams,
  TreeResponse,
} from "./api/types";
import {
  classifyMoveAnnotations,
  isForwardStep,
} from "./chess/annotationCues";
import { parseCommentShapes } from "./chess/commentTags";
import {
  createTreeHistory,
  pushHistory,
  reconcileSavedTree,
  redoHistory,
  undoHistory,
  type TreeHistory,
} from "./chess/history";
import {
  clearSessionState,
  loadSavedSessionState,
  saveSessionState,
} from "./layout/sessionState";
import {
  cancelAnnotationCues,
  cancelPendingAnnotationCues,
  playAnnotationCues,
  preloadAnnotationCues,
} from "./chess/annotationSoundPlayer";
import {
  DEFAULT_EVAL_BUDGET_MS,
  RANDOM_HISTORY_LIMIT,
  classifyQuizMove,
  createQuizScore,
  firstReferenceChildId,
  gradeAlternativeMove,
  isReferenceMoveNodeId,
  makeNullMoveFen,
  moverWinLossPct,
  pickRandomGameIndex,
  quizPositionKey,
  recordQuizOutcome,
  resolveQuizInitialNodeId,
  resolveStepGameIndex,
  sanitizeEvalBudgetMs,
  summarizeQuizScore,
  upgradeQuizOutcome,
  type QuizFeedback,
  type QuizScoreState,
} from "./chess/quiz";
import {
  buildGameTree,
  createEmptyTree,
  deleteFromNode,
  findNodeAtMainlinePly,
  getEndOfLine,
  legalDestsForFen,
  playUciMove,
  playUciMoves,
  promoteVariation,
  serializeTreeToPgn,
  setNodeComment,
  switchSiblingVariation,
  toggleNodeNag,
  truncateAfterNode,
  updateGameTags,
  type GameTree,
} from "./chess/tree";
import { TopBar } from "./components/TopBar";
import { useEboard } from "./eboard/useEboard";
import { BoardPane } from "./components/BoardPane";
import { EnginePane } from "./components/EnginePane";
import { NotationPane } from "./components/NotationPane";
import { ExplorerPane } from "./components/ExplorerPane";
import { GameListPane } from "./components/GameListPane";
import { CatalogDialog } from "./components/CatalogDialog";
import { HeaderSearchDialog } from "./components/HeaderSearchDialog";
import { LoadPositionDialog } from "./components/LoadPositionDialog";
import { GameHeadersDialog } from "./components/GameHeadersDialog";
import { DockWorkspace } from "./components/DockWorkspace";
import {
  LAYOUT_PRESETS,
  collectTabbedPaneIds,
  createDefaultLayout,
  equalizeSplitBoundary,
  loadSavedLayout,
  movePane,
  resizeSplit,
  saveLayout,
  setActiveTab,
  type DockNode,
  type DropZone,
  type LayoutPresetId,
  type PaneId,
} from "./layout/dockLayout";
import {
  isCoarsePointer,
  loadUiScalePref,
  resolveUiScale,
  saveUiScalePref,
  type UiScalePref,
} from "./layout/uiScale";

// The session id scopes this tab's engine stream and search filters on the
// server, so it must not be guessable. crypto.randomUUID() exists only in
// secure contexts (https or localhost); getRandomValues() exists everywhere,
// including plain http on a LAN address, so build the id from it.
function makeSessionId(): string {
  const bytes = new Uint8Array(16);
  crypto.getRandomValues(bytes);
  return `s_${Array.from(bytes, (b) => b.toString(16).padStart(2, "0")).join("")}`;
}

export function App() {
  const sessionIdRef = useRef<string>(makeSessionId());
  const treeReqIdRef = useRef<number>(0);
  const bookReqIdRef = useRef<number>(0);
  const gameLoadReqIdRef = useRef<number>(0);

  // Theme state
  const [theme, setTheme] = useState<"auto" | "dark" | "light">(() => {
    const saved = localStorage.getItem("scid-web-theme");
    return saved === "dark" || saved === "light" ? saved : "auto";
  });

  useEffect(() => {
    const root = document.documentElement;
    if (theme === "auto") {
      root.removeAttribute("data-theme");
    } else {
      root.setAttribute("data-theme", theme);
    }
    localStorage.setItem("scid-web-theme", theme);
  }, [theme]);

  // Annotation & comment sound cues (desktop v5.1.4.88 parity, default off)
  const [annotationCuesEnabled, setAnnotationCuesEnabled] = useState<boolean>(
    () => {
      try {
        return localStorage.getItem("scid-web-annotation-cues-v1") === "1";
      } catch {
        return false;
      }
    }
  );
  const annotationCuesEnabledRef = useRef(annotationCuesEnabled);
  annotationCuesEnabledRef.current = annotationCuesEnabled;

  const handleToggleAnnotationCues = useCallback(() => {
    const next = !annotationCuesEnabledRef.current;
    annotationCuesEnabledRef.current = next;
    setAnnotationCuesEnabled(next);
    try {
      localStorage.setItem("scid-web-annotation-cues-v1", next ? "1" : "0");
    } catch {
      // ignore storage errors
    }
    if (next) {
      preloadAnnotationCues();
    } else {
      cancelAnnotationCues();
    }
  }, []);

  useEffect(() => {
    return () => {
      cancelAnnotationCues();
    };
  }, []);

  // UI density / touch scale state
  const [uiScalePref, setUiScalePref] = useState<UiScalePref>(() =>
    loadUiScalePref()
  );
  const [coarsePointer, setCoarsePointer] = useState<boolean>(() =>
    isCoarsePointer()
  );

  useEffect(() => {
    if (typeof window === "undefined" || !window.matchMedia) return;
    const mq = window.matchMedia("(pointer: coarse)");
    const update = () => setCoarsePointer(mq.matches);
    update();
    mq.addEventListener("change", update);
    return () => mq.removeEventListener("change", update);
  }, []);

  const resolvedUiScale = resolveUiScale(uiScalePref, coarsePointer);

  useEffect(() => {
    document.documentElement.setAttribute("data-ui-scale", resolvedUiScale);
    saveUiScalePref(uiScalePref);
  }, [uiScalePref, resolvedUiScale]);

  // Databases & catalog
  const [catalogDbs, setCatalogDbs] = useState<CatalogDb[]>([]);
  const [catalogBooks, setCatalogBooks] = useState<CatalogBook[]>([]);
  const [openBases, setOpenBases] = useState<OpenBase[]>([]);
  const [activeBaseId, setActiveBaseId] = useState<number | null>(null);
  const activeBaseIdRef = useRef<number | null>(null);
  activeBaseIdRef.current = activeBaseId;

  // Per-base search filter state (header / position / material)
  const [headerFilters, setHeaderFilters] = useState<
    Record<number, { filterId: string; matched: number; total: number; label: string }>
  >({});
  const [treeFilterId, setTreeFilterId] = useState<string>("");
  const [filterByPosition, setFilterByPosition] = useState(false);
  const [filterVersion, setFilterVersion] = useState(0);

  // Modals & layout
  const [catalogOpen, setCatalogOpen] = useState(false);
  const [searchOpen, setSearchOpen] = useState(false);
  const [loadOpen, setLoadOpen] = useState(false);
  const [headersOpen, setHeadersOpen] = useState(false);
  const [gameListCollapsed, setGameListCollapsed] = useState(false);
  const [layout, setLayout] = useState<DockNode>(() => loadSavedLayout());
  const [layoutMode, setLayoutMode] = useState<"auto" | "single" | "docked">(
    () => {
      try {
        const saved = localStorage.getItem("scid-web-layout-mode-v1");
        return saved === "single" || saved === "docked" ? saved : "auto";
      } catch {
        return "auto";
      }
    }
  );
  const [isCompactViewport, setIsCompactViewport] = useState<boolean>(() => {
    if (typeof window === "undefined" || !window.matchMedia) return false;
    return window.matchMedia("(max-width: 860px), (max-height: 540px)").matches;
  });
  const [isNarrowHeaderViewport, setIsNarrowHeaderViewport] = useState<boolean>(() => {
    if (typeof window === "undefined" || !window.matchMedia) return false;
    return window.matchMedia("(max-width: 1120px)").matches;
  });
  const [activeMobilePane, setActiveMobilePane] = useState<PaneId>("board");
  const [serverVersion, setServerVersion] = useState<string>("");

  useEffect(() => {
    if (typeof window === "undefined" || !window.matchMedia) return;
    const mq = window.matchMedia("(max-width: 860px), (max-height: 540px)");
    const update = () => setIsCompactViewport(mq.matches);
    update();
    mq.addEventListener("change", update);
    return () => mq.removeEventListener("change", update);
  }, []);

  useEffect(() => {
    if (typeof window === "undefined" || !window.matchMedia) return;
    const mq = window.matchMedia("(max-width: 1120px)");
    const update = () => setIsNarrowHeaderViewport(mq.matches);
    update();
    mq.addEventListener("change", update);
    return () => mq.removeEventListener("change", update);
  }, []);

  useEffect(() => {
    try {
      localStorage.setItem("scid-web-layout-mode-v1", layoutMode);
    } catch {
      // ignore storage errors
    }
  }, [layoutMode]);

  const isSinglePane =
    layoutMode === "single" || (layoutMode === "auto" && isCompactViewport);
  const isSinglePaneRef = useRef(isSinglePane);
  isSinglePaneRef.current = isSinglePane;

  useEffect(() => {
    saveLayout(layout);
  }, [layout]);

  const handleResizeSplit = useCallback(
    (splitId: string, index: number, nextPair: [number, number]) => {
      setLayout((prev) => resizeSplit(prev, splitId, index, nextPair));
    },
    []
  );

  const handleEqualizeSplit = useCallback((splitId: string, index: number) => {
    setLayout((prev) => equalizeSplitBoundary(prev, splitId, index));
  }, []);

  const handleMovePane = useCallback(
    (sourceId: PaneId, targetId: PaneId, zone: DropZone) => {
      setLayout((prev) => movePane(prev, sourceId, targetId, zone));
    },
    []
  );

  const handleSelectTab = useCallback((groupId: string, paneId: PaneId) => {
    setLayout((prev) => setActiveTab(prev, groupId, paneId));
  }, []);

  const tabbedPanes = useMemo(() => collectTabbedPaneIds(layout), [layout]);

  const handleApplyPreset = useCallback((presetId: LayoutPresetId) => {
    const preset = LAYOUT_PRESETS.find((p) => p.id === presetId);
    if (preset) {
      setLayout(preset.create());
      setLayoutMode("docked");
      setGameListCollapsed(false);
    }
  }, []);

  const handleToggleSinglePane = useCallback(() => {
    setLayoutMode((prev) => {
      const currentlySingle =
        prev === "single" || (prev === "auto" && isCompactViewport);
      return currentlySingle ? "docked" : "single";
    });
  }, [isCompactViewport]);

  const handleResetLayout = useCallback(() => {
    setLayout(createDefaultLayout());
    setLayoutMode("auto");
    setGameListCollapsed(false);
    setNotationCollapsed(false);
  }, []);

  // Quiz mode state
  const QUIZ_AUTO_STEP_KEY = "scid-web.quizAutoStepFirstPly";
  const QUIZ_ENGINE_CHECK_KEY = "scid-web.quizEngineCheck";
  const EVAL_BUDGET_KEY = "scid-web.evalBudgetMs";
  const [quizMode, setQuizMode] = useState(false);
  const [quizColor, setQuizColor] = useState<"white" | "black" | null>(null);
  const [quizScore, setQuizScore] = useState<QuizScoreState>(() =>
    createQuizScore()
  );
  const [quizFeedback, setQuizFeedback] = useState<{
    gameEpoch: number;
    feedback: QuizFeedback;
  } | null>(null);
  const [quizAutoStepFirstPly, setQuizAutoStepFirstPly] = useState<boolean>(
    () => {
      try {
        return localStorage.getItem(QUIZ_AUTO_STEP_KEY) === "1";
      } catch {
        return false;
      }
    }
  );
  const [quizEngineCheckEnabled, setQuizEngineCheckEnabled] = useState<boolean>(
    () => {
      try {
        return localStorage.getItem(QUIZ_ENGINE_CHECK_KEY) === "1";
      } catch {
        return false;
      }
    }
  );
  const [evalBudgetMs, setEvalBudgetMs] = useState<number>(() => {
    try {
      return sanitizeEvalBudgetMs(localStorage.getItem(EVAL_BUDGET_KEY));
    } catch {
      return DEFAULT_EVAL_BUDGET_MS;
    }
  });
  const quizEngineCheckEnabledRef = useRef(quizEngineCheckEnabled);
  quizEngineCheckEnabledRef.current = quizEngineCheckEnabled;
  const evalBudgetMsRef = useRef(evalBudgetMs);
  evalBudgetMsRef.current = evalBudgetMs;
  const selectedEngineIdRef = useRef("");
  const threatReqSeqRef = useRef(0);
  const [threatState, setThreatState] = useState<{
    positionKey: string;
    loading: boolean;
    active: boolean;
    uci?: string;
    label?: string;
    scoreText?: string;
    error?: string;
  } | null>(null);
  const quizAutoStepFirstPlyRef = useRef(quizAutoStepFirstPly);
  quizAutoStepFirstPlyRef.current = quizAutoStepFirstPly;
  const quizColorRef = useRef(quizColor);
  quizColorRef.current = quizColor;
  const quizFeedbackSeqRef = useRef(0);
  const quizScoreResetSeqRef = useRef(0);
  const quizHintRevealedAtNodeRef = useRef<string | null>(null);
  const [showArrows, setShowArrows] = useState(true);
  const [notationCollapsed, setNotationCollapsed] = useState(false);
  const quizSnapshotRef = useRef<{
    explorerTab: "tree" | "book";
    showArrows: boolean;
    notationCollapsed: boolean;
    orientation: "white" | "black";
  } | null>(null);

  const collapsedPanes = useMemo(() => {
    const next = new Set<PaneId>();
    if (gameListCollapsed) next.add("gamelist");
    if (notationCollapsed) next.add("notation");
    return next;
  }, [gameListCollapsed, notationCollapsed]);

  // Current game tree & cursor
  const [gameTree, setGameTree] = useState<GameTree>(() => createEmptyTree());
  const gameTreeRef = useRef<GameTree>(gameTree);
  gameTreeRef.current = gameTree;
  const [currentNodeId, setCurrentNodeId] = useState<string>("root");
  const currentNodeIdRef = useRef<string>(currentNodeId);
  currentNodeIdRef.current = currentNodeId;
  const [treeHistory, setTreeHistory] = useState<TreeHistory>(() =>
    createTreeHistory()
  );
  const treeHistoryRef = useRef<TreeHistory>(treeHistory);
  treeHistoryRef.current = treeHistory;
  const savedSessionRef = useRef(loadSavedSessionState());
  const [sessionRestored, setSessionRestored] = useState(false);
  const [orientation, setOrientation] = useState<"white" | "black">("white");
  const [selectedGameNum, setSelectedGameNum] = useState<number | null>(null);
  const [selectedGameIndex, setSelectedGameIndex] = useState<number | null>(null);
  const [gameListSort, setGameListSort] = useState("N+");
  const [gameListMatched, setGameListMatched] = useState(0);
  const [steppingGame, setSteppingGame] = useState(false);
  const [isDirty, setIsDirty] = useState(false);
  const isDirtyRef = useRef(isDirty);
  isDirtyRef.current = isDirty;
  const [savingGame, setSavingGame] = useState(false);
  const savingGameRef = useRef(savingGame);
  savingGameRef.current = savingGame;
  const [saveStatus, setSaveStatus] = useState<{
    kind: "ok" | "error";
    text: string;
  } | null>(null);

  // Explorer state
  const [explorerTab, setExplorerTab] = useState<"tree" | "book">("tree");
  const [treeBaseId, setTreeBaseId] = useState<number | null>(null);
  const [treeSort, setTreeSort] = useState<"frequency" | "score" | "alpha">(
    "frequency"
  );
  const [treeData, setTreeData] = useState<TreeResponse | null>(null);
  const [treeLoading, setTreeLoading] = useState(false);
  const [ecoInfo, setEcoInfo] = useState<{ eco: string; name: string }>({
    eco: "",
    name: "",
  });

  // Polyglot book state
  const [selectedBook, setSelectedBook] = useState<string>("");
  const [bookMoves, setBookMoves] = useState<BookMovesResponse | null>(null);
  const [bookLoading, setBookLoading] = useState(false);

  // Engine state
  const [engines, setEngines] = useState<EngineSpec[]>([]);
  const [selectedEngineId, setSelectedEngineId] = useState<string>("");
  selectedEngineIdRef.current = selectedEngineId;
  const [engineRunning, setEngineRunning] = useState(false);
  const engineRunningRef = useRef(false);
  const keepEngineLinesOnStopRef = useRef(false);
  const lastSearchGenRef = useRef(0);
  const minAcceptedTimeoutGenRef = useRef(0);
  const startReqSeqRef = useRef(0);
  const startInFlightRef = useRef(0);
  const [multipv, setMultipv] = useState(3);
  const [engineLines, setEngineLines] = useState<
    Record<number, EngineInfoEvent>
  >({});
  const [engineError, setEngineError] = useState<string>("");

  useEffect(() => {
    engineRunningRef.current = engineRunning;
  }, [engineRunning]);

  // Stop the UCI engine immediately when the tab closes, reloads, or navigates away,
  // and reconcile UI state if restored from the browser back/forward cache.
  useEffect(() => {
    const onPageHide = () => {
      if (!engineRunningRef.current) return;
      api.stopEngineKeepalive(sessionIdRef.current);
    };
    const onPageShow = (event: PageTransitionEvent) => {
      if (event.persisted && engineRunningRef.current) {
        keepEngineLinesOnStopRef.current = true;
        setEngineError("Analysis paused while page was inactive (press Go to resume)");
        setEngineRunning(false);
      }
    };
    window.addEventListener("pagehide", onPageHide);
    window.addEventListener("pageshow", onPageShow);
    return () => {
      window.removeEventListener("pagehide", onPageHide);
      window.removeEventListener("pageshow", onPageShow);
    };
  }, []);

  const currentNode = gameTree.nodes[currentNodeId] ?? gameTree.nodes[gameTree.rootId];
  const currentFen = currentNode.fen;

  // Persist active DB, game number, and ply per tab so Ctrl+R restores context.
  useEffect(() => {
    if (!sessionRestored) return;
    const activeBase = openBases.find((b) => b.baseId === activeBaseId) ?? null;
    const isGameFromActive =
      gameTree.baseId !== undefined &&
      gameTree.gameNum !== undefined &&
      activeBaseId !== null &&
      gameTree.baseId === activeBaseId;
    saveSessionState({
      baseKey: activeBase?.id ?? null,
      gameNum: isGameFromActive ? (gameTree.gameNum ?? null) : null,
      ply: isGameFromActive ? currentNode.ply : 0,
      fen: isGameFromActive ? currentNode.fen : "",
    });
  }, [sessionRestored, openBases, activeBaseId, gameTree.baseId, gameTree.gameNum, currentNode.ply, currentNode.fen]);

  // Bootstrap initial state
  useEffect(() => {
    const bootstrapLoadGen = gameLoadReqIdRef.current;
    const bootstrapTree = gameTreeRef.current;

    api
      .health()
      .then((healthRes) => {
        if (healthRes?.version) {
          setServerVersion(healthRes.version);
        }
      })
      .catch(() => {});

    Promise.all([
      api.listBases(),
      api.catalogDatabases(),
      api.catalogBooks(),
      api.listEngines(),
    ])
      .then(([basesRes, dbsRes, booksRes, engRes]) => {
        setOpenBases(basesRes.bases);
        const saved = savedSessionRef.current;
        if (basesRes.bases.length > 0) {
          // Restore last-used DB by stable root-relative id if still open
          const savedBase = saved?.baseKey
            ? basesRes.bases.find((b) => b.id === saved.baseKey)
            : undefined;
          const sorted = [...basesRes.bases].sort(
            (a, b) => b.numGames - a.numGames
          );
          const initialBase = savedBase ?? sorted[0];
          setActiveBaseId(initialBase.baseId);

          const canAutoRestore =
            gameLoadReqIdRef.current === bootstrapLoadGen &&
            gameTreeRef.current === bootstrapTree;
          if (savedBase && saved?.gameNum && canAutoRestore) {
            const reqId = ++gameLoadReqIdRef.current;
            api
              .getGame(savedBase.baseId, saved.gameNum)
              .then((detail) => {
                if (
                  gameLoadReqIdRef.current !== reqId ||
                  gameTreeRef.current !== bootstrapTree
                ) {
                  return;
                }
                const tree = buildGameTree(detail);
                let restoredNodeId = tree.rootId;
                if (saved.fen) {
                  const exact = Object.values(tree.nodes).find(
                    (n) => n.ply === saved.ply && n.fen === saved.fen
                  );
                  restoredNodeId = exact
                    ? exact.id
                    : saved.ply > 0
                      ? findNodeAtMainlinePly(tree, saved.ply)
                      : tree.rootId;
                } else if (saved.ply > 0) {
                  restoredNodeId = findNodeAtMainlinePly(tree, saved.ply);
                }
                setGameEpoch((n) => n + 1);
                setGameTree(tree);
                setCurrentNodeId(restoredNodeId);
                setTreeHistory(createTreeHistory());
                setSelectedGameNum(saved.gameNum);
                setIsDirty(false);
                if (detail.eco || detail.ecoName) {
                  setEcoInfo({ eco: detail.eco, name: detail.ecoName });
                }
              })
              .catch(() => {
                clearSessionState();
              })
              .finally(() => {
                setSessionRestored(true);
              });
          } else {
            setSessionRestored(true);
          }
        } else {
          setSessionRestored(true);
        }
        setCatalogDbs(dbsRes.databases);
        setCatalogBooks(booksRes.books);
        if (booksRes.books.length > 0) {
          const preferred =
            booksRes.books.find((b) => b.name === "gm2600.bin") ??
            booksRes.books[0];
          setSelectedBook(preferred.id);
        }
        setEngines(engRes.engines);
        if (engRes.engines.length > 0) {
          setSelectedEngineId(engRes.engines[0].id);
        }
      })
      .catch((err) => console.error("Bootstrap error:", err));
  }, []);

  // SSE stream for UCI engine (only open while engine analysis is active)
  useEffect(() => {
    if (!engineRunning) return;
    const sid = sessionIdRef.current;
    const token = getSessionToken();
    const tokenParam = token ? `&token=${encodeURIComponent(token)}` : "";
    const es = new EventSource(
      `/api/v1/engine/stream?sessionId=${encodeURIComponent(sid)}${tokenParam}`
    );
    let sawStreamError = false;

    es.addEventListener("info", (evt) => {
      try {
        const data = JSON.parse((evt as MessageEvent).data) as EngineInfoEvent;
        setEngineLines((prev) => ({
          ...prev,
          [data.multipv]: data,
        }));
      } catch {
        // ignore malformed chunk
      }
    });

    es.addEventListener("engine_state", (evt) => {
      if (!sawStreamError) return;
      sawStreamError = false;
      try {
        const data = JSON.parse((evt as MessageEvent).data) as {
          searching?: boolean;
        };
        if (data.searching === false && startInFlightRef.current === 0) {
          keepEngineLinesOnStopRef.current = true;
          setEngineError("Analysis paused after disconnect (press Go to resume)");
          setEngineRunning(false);
        }
      } catch {
        // ignore malformed state chunk
      }
    });

    es.addEventListener("engine_timeout", (evt) => {
      try {
        const data = JSON.parse((evt as MessageEvent).data) as {
          searchGen?: number;
        };
        if (
          typeof data.searchGen === "number" &&
          data.searchGen < minAcceptedTimeoutGenRef.current
        ) {
          return;
        }
      } catch {
        // fall through and pause
      }
      keepEngineLinesOnStopRef.current = true;
      setEngineError("Analysis paused after time limit (press Go to resume)");
      setEngineRunning(false);
    });

    es.addEventListener("error", () => {
      // Browser auto-reconnects EventSource while running; track disconnect so
      // engine_state can reconcile if the server stopped an orphaned search.
      sawStreamError = true;
    });

    return () => {
      engineRunningRef.current = false;
      startReqSeqRef.current += 1;
      es.close();
      api.stopEngine(sid).catch(() => {});
    };
  }, [engineRunning]);

  // Clear stale engine lines & restart analysis when FEN/engine/multipv changes while running
  useEffect(() => {
    if (!engineRunning) {
      lastSearchGenRef.current = 0;
      minAcceptedTimeoutGenRef.current = 0;
      if (keepEngineLinesOnStopRef.current) {
        keepEngineLinesOnStopRef.current = false;
        return;
      }
    }
    setEngineLines({});
    if (!engineRunning || !selectedEngineId) return;
    setEngineError("");
    const reqSeq = ++startReqSeqRef.current;
    minAcceptedTimeoutGenRef.current =
      Math.max(minAcceptedTimeoutGenRef.current, lastSearchGenRef.current) + 1;
    startInFlightRef.current += 1;
    api
      .startEngine({
        sessionId: sessionIdRef.current,
        engineId: selectedEngineId,
        fen: currentFen,
        multipv,
      })
      .then((res) => {
        if (!engineRunningRef.current) {
          // Stop raced ahead of this start request; stop the newly started search.
          api.stopEngine(sessionIdRef.current).catch(() => {});
          return;
        }
        if (
          reqSeq === startReqSeqRef.current &&
          typeof res.searchGen === "number"
        ) {
          lastSearchGenRef.current = res.searchGen;
          minAcceptedTimeoutGenRef.current = res.searchGen;
        }
      })
      .catch((err) => {
        if (reqSeq !== startReqSeqRef.current) return;
        setEngineError(err instanceof Error ? err.message : String(err));
        setEngineRunning(false);
      })
      .finally(() => {
        startInFlightRef.current = Math.max(0, startInFlightRef.current - 1);
      });
  }, [engineRunning, selectedEngineId, currentFen, multipv]);

  // Query Opening Tree whenever tree base, FEN, sort, header filter, or filterByPosition changes
  const activeHeaderFilter =
    activeBaseId !== null ? headerFilters[activeBaseId] : undefined;
  const effectiveTreeBaseId = treeBaseId ?? activeBaseId;
  const isCustomRefTree =
    treeBaseId !== null && activeBaseId !== null && treeBaseId !== activeBaseId;
  const treeHeaderFilterId =
    effectiveTreeBaseId !== null && !isCustomRefTree
      ? headerFilters[effectiveTreeBaseId]?.filterId || ""
      : "";

  useEffect(() => {
    if (effectiveTreeBaseId === null) {
      setTreeData(null);
      return;
    }
    const ctrl = new AbortController();
    const reqId = ++treeReqIdRef.current;
    setTreeLoading(true);
    const applyFilter = filterByPosition && !isCustomRefTree;

    api
      .queryTree(
        effectiveTreeBaseId,
        {
          fen: currentFen,
          sessionId: sessionIdRef.current,
          reqId,
          filterId: treeHeaderFilterId,
          sort: treeSort,
          applyToFilter: applyFilter,
        },
        ctrl.signal
      )
      .then((res) => {
        if (res.cancelled) return;
        setTreeData(res);
        if (res.eco || res.ecoName) {
          setEcoInfo({ eco: res.eco || "", name: res.ecoName || "" });
        }
        if (applyFilter && res.treeFilterId) {
          setTreeFilterId(res.treeFilterId);
          setFilterVersion((v) => v + 1);
        }
      })
      .catch((err) => {
        if (err?.name !== "AbortError") {
          console.error("Tree query error:", err);
        }
      })
      .finally(() => {
        if (treeReqIdRef.current === reqId) {
          setTreeLoading(false);
        }
      });

    return () => ctrl.abort();
  }, [
    effectiveTreeBaseId,
    isCustomRefTree,
    currentFen,
    treeSort,
    treeHeaderFilterId,
    filterByPosition,
  ]);

  // Fallback ECO lookup when no base is open
  useEffect(() => {
    if (effectiveTreeBaseId !== null) return;
    const ctrl = new AbortController();
    api
      .lookupEco(currentFen, ctrl.signal)
      .then((res) => setEcoInfo(res))
      .catch(() => {});
    return () => ctrl.abort();
  }, [effectiveTreeBaseId, currentFen]);

  // Query Polyglot book moves
  useEffect(() => {
    const reqId = ++bookReqIdRef.current;
    if (!selectedBook) {
      setBookMoves(null);
      setBookLoading(false);
      return;
    }
    const ctrl = new AbortController();
    setBookLoading(true);
    api
      .queryBookMoves(selectedBook, currentFen, ctrl.signal)
      .then((res) => {
        if (bookReqIdRef.current === reqId) {
          setBookMoves(res);
        }
      })
      .catch((err) => {
        if (err?.name !== "AbortError" && bookReqIdRef.current === reqId) {
          setBookMoves(null);
        }
      })
      .finally(() => {
        if (bookReqIdRef.current === reqId) {
          setBookLoading(false);
        }
      });
    return () => ctrl.abort();
  }, [selectedBook, currentFen]);

  // Navigation callbacks
  const handlePlayMove = useCallback(
    (uci: string) => {
      const fromNode = gameTree.nodes[currentNodeId];
      const preMoveFen = fromNode?.fen ?? "";
      const existingChildren = fromNode?.children ?? [];
      const isPlayerQuizGuess =
        quizModeRef.current &&
        quizColorRef.current !== null &&
        Boolean(preMoveFen) &&
        legalDestsForFen(preMoveFen).turnColor === quizColorRef.current;
      const hintWasRevealed =
        quizHintRevealedAtNodeRef.current === currentNodeId;

      const next = playUciMove(gameTree, currentNodeId, uci);
      if (!next) return;
      const outcome = isPlayerQuizGuess
        ? classifyQuizMove(existingChildren, next.nextNodeId, hintWasRevealed)
        : null;
      quizHintRevealedAtNodeRef.current = null;
      if (next.tree !== gameTree) {
        const snapshot = {
          tree: gameTree,
          nodeId: currentNodeId,
          isDirty: isDirtyRef.current,
        };
        setTreeHistory((h) => pushHistory(h, snapshot));
        setGameTree({ ...next.tree, pgn: serializeTreeToPgn(next.tree) });
        setIsDirty(true);
        setSaveStatus(null);
      }
      setCurrentNodeId(next.nextNodeId);

      if (outcome) {
        const playedNode = next.tree.nodes[next.nextNodeId];
        const posKey = quizPositionKey(
          gameTree,
          gameEpochRef.current,
          currentNodeId
        );
        const mainlineChildId = firstReferenceChildId(existingChildren);
        const mainlineNode = mainlineChildId
          ? next.tree.nodes[mainlineChildId]
          : undefined;
        const shouldCheckAlt =
          outcome === "off-mainline" &&
          quizEngineCheckEnabledRef.current &&
          Boolean(selectedEngineIdRef.current) &&
          Boolean(playedNode?.fen) &&
          Boolean(mainlineNode?.fen);
        const feedbackId = ++quizFeedbackSeqRef.current;
        const capturedEpoch = gameEpochRef.current;
        const capturedResetSeq = quizScoreResetSeqRef.current;
        setQuizScore((prev) =>
          recordQuizOutcome(prev, posKey, outcome, feedbackId)
        );
        setQuizFeedback({
          gameEpoch: capturedEpoch,
          feedback: {
            id: feedbackId,
            outcome,
            playedSan: playedNode?.san || uci,
            playedUci: playedNode?.uci || uci,
            fromNodeId: currentNodeId,
            toNodeId: next.nextNodeId,
            preMoveFen,
            engineCheck: shouldCheckAlt ? { status: "checking" } : undefined,
          },
        });

        if (shouldCheckAlt && playedNode?.fen && mainlineNode?.fen) {
          const engId = selectedEngineIdRef.current;
          const budget = evalBudgetMsRef.current;
          const sid = sessionIdRef.current;
          const whiteMoved = legalDestsForFen(preMoveFen).turnColor === "white";
          void (async () => {
            try {
              const playedEval = await api.evalPosition({
                sessionId: sid,
                engineId: engId,
                fen: playedNode.fen,
                movetimeMs: budget,
              });
              const mainEval = await api.evalPosition({
                sessionId: sid,
                engineId: engId,
                fen: mainlineNode.fen,
                movetimeMs: budget,
              });
              if (playedEval.bound || mainEval.bound) {
                throw new Error("Bounded score — try a higher eval budget");
              }
              if (
                (playedEval.scoreCp === undefined &&
                  playedEval.scoreMate === undefined) ||
                (mainEval.scoreCp === undefined &&
                  mainEval.scoreMate === undefined)
              ) {
                throw new Error("Engine did not return a score");
              }
              const deltaWinPct = moverWinLossPct(
                mainEval,
                playedEval,
                whiteMoved
              );
              const graded = gradeAlternativeMove(deltaWinPct);
              // Upgrade first-attempt score even if the user retried before
              // eval returned, guarded by reset sequence + owning attempt id.
              setQuizScore((prev) =>
                quizScoreResetSeqRef.current === capturedResetSeq
                  ? upgradeQuizOutcome(prev, posKey, graded, feedbackId)
                  : prev
              );
              if (quizFeedbackSeqRef.current !== feedbackId) return;
              setQuizFeedback((prev) => {
                if (
                  !prev ||
                  prev.gameEpoch !== capturedEpoch ||
                  prev.feedback.id !== feedbackId
                ) {
                  return prev;
                }
                return {
                  ...prev,
                  feedback: {
                    ...prev.feedback,
                    outcome: graded,
                    engineCheck: { status: "done", deltaWinPct },
                  },
                };
              });
            } catch (err) {
              if (quizFeedbackSeqRef.current !== feedbackId) return;
              setQuizFeedback((prev) => {
                if (
                  !prev ||
                  prev.gameEpoch !== capturedEpoch ||
                  prev.feedback.id !== feedbackId
                ) {
                  return prev;
                }
                return {
                  ...prev,
                  feedback: {
                    ...prev.feedback,
                    engineCheck: {
                      status: "error",
                      message: err instanceof Error ? err.message : String(err),
                    },
                  },
                };
              });
            }
          })();
        }
      }
    },
    [gameTree, currentNodeId]
  );

  const handlePlayMoves = useCallback(
    (ucis: string[]) => {
      const next = playUciMoves(gameTree, currentNodeId, ucis);
      if (!next) return;
      if (next.tree !== gameTree) {
        const snapshot = {
          tree: gameTree,
          nodeId: currentNodeId,
          isDirty: isDirtyRef.current,
        };
        setTreeHistory((h) => pushHistory(h, snapshot));
        setGameTree({ ...next.tree, pgn: serializeTreeToPgn(next.tree) });
        setIsDirty(true);
        setSaveStatus(null);
      }
      setCurrentNodeId(next.nextNodeId);
    },
    [gameTree, currentNodeId]
  );

  // Game editing callbacks
  const handleCommentChange = useCallback((nodeId: string, comment: string) => {
    const snapshot = {
      tree: gameTreeRef.current,
      nodeId: currentNodeIdRef.current,
      isDirty: isDirtyRef.current,
    };
    setTreeHistory((h) => pushHistory(h, snapshot, `comment:${nodeId}`));
    setGameTree((prev) => setNodeComment(prev, nodeId, comment));
    setIsDirty(true);
    setSaveStatus(null);
  }, []);

  const handleToggleNag = useCallback((nodeId: string, glyph: string) => {
    const snapshot = {
      tree: gameTreeRef.current,
      nodeId: currentNodeIdRef.current,
      isDirty: isDirtyRef.current,
    };
    setTreeHistory((h) => pushHistory(h, snapshot));
    setGameTree((prev) => toggleNodeNag(prev, nodeId, glyph));
    setIsDirty(true);
    setSaveStatus(null);
  }, []);

  const handlePromoteVariation = useCallback((nodeId: string) => {
    const snapshot = {
      tree: gameTreeRef.current,
      nodeId: currentNodeIdRef.current,
      isDirty: isDirtyRef.current,
    };
    setTreeHistory((h) => pushHistory(h, snapshot));
    setGameTree((prev) => promoteVariation(prev, nodeId));
    setIsDirty(true);
    setSaveStatus(null);
  }, []);

  const handleDeleteFromNode = useCallback(
    (nodeId: string) => {
      const snapshot = {
        tree: gameTree,
        nodeId: currentNodeId,
        isDirty: isDirtyRef.current,
      };
      setTreeHistory((h) => pushHistory(h, snapshot));
      const res = deleteFromNode(gameTree, nodeId);
      setGameTree(res.tree);
      setCurrentNodeId(res.nextNodeId);
      setIsDirty(true);
      setSaveStatus(null);
    },
    [gameTree, currentNodeId]
  );

  const handleTruncateAfterNode = useCallback((nodeId: string) => {
    const snapshot = {
      tree: gameTreeRef.current,
      nodeId: currentNodeIdRef.current,
      isDirty: isDirtyRef.current,
    };
    setTreeHistory((h) => pushHistory(h, snapshot));
    setGameTree((prev) => truncateAfterNode(prev, nodeId));
    setIsDirty(true);
    setSaveStatus(null);
  }, []);

  const handleSaveTags = useCallback((nextTags: Record<string, string>) => {
    const snapshot = {
      tree: gameTreeRef.current,
      nodeId: currentNodeIdRef.current,
      isDirty: isDirtyRef.current,
    };
    setTreeHistory((h) => pushHistory(h, snapshot));
    setGameTree((prev) => updateGameTags(prev, nextTags));
    setIsDirty(true);
    setSaveStatus(null);
  }, []);

  const handleUndo = useCallback(() => {
    const res = undoHistory(treeHistoryRef.current, {
      tree: gameTreeRef.current,
      nodeId: currentNodeIdRef.current,
      isDirty: isDirtyRef.current,
    });
    if (!res) return;
    setTreeHistory(res.history);
    setGameTree(res.snapshot.tree);
    setCurrentNodeId(res.snapshot.nodeId);
    setIsDirty(res.snapshot.isDirty);
    setSaveStatus(null);
  }, []);

  const handleRedo = useCallback(() => {
    const res = redoHistory(treeHistoryRef.current, {
      tree: gameTreeRef.current,
      nodeId: currentNodeIdRef.current,
      isDirty: isDirtyRef.current,
    });
    if (!res) return;
    setTreeHistory(res.history);
    setGameTree(res.snapshot.tree);
    setCurrentNodeId(res.snapshot.nodeId);
    setIsDirty(res.snapshot.isDirty);
    setSaveStatus(null);
  }, []);

  const handleBack = useCallback(() => {
    const parentId = gameTree.nodes[currentNodeId]?.parentId;
    if (parentId) setCurrentNodeId(parentId);
  }, [gameTree, currentNodeId]);

  const handleForward = useCallback(() => {
    const nextId = gameTree.nodes[currentNodeId]?.children[0];
    if (nextId) setCurrentNodeId(nextId);
  }, [gameTree, currentNodeId]);

  const handleStart = useCallback(() => {
    setCurrentNodeId(gameTree.rootId);
  }, [gameTree.rootId]);

  const handleEnd = useCallback(() => {
    setCurrentNodeId(getEndOfLine(gameTree, currentNodeId));
  }, [gameTree, currentNodeId]);

  const [gameEpoch, setGameEpoch] = useState(0);
  const gameEpochRef = useRef(gameEpoch);
  gameEpochRef.current = gameEpoch;
  const quizModeRef = useRef(quizMode);
  quizModeRef.current = quizMode;
  const positionKey = `${gameEpoch}:${currentNodeId}:${currentFen}`;
  const positionKeyRef = useRef(positionKey);
  positionKeyRef.current = positionKey;

  useEffect(() => {
    threatReqSeqRef.current += 1;
    setThreatState(null);
  }, [positionKey, quizMode, selectedEngineId]);

  const handleToggleThreat = useCallback(() => {
    const engId = selectedEngineIdRef.current;
    if (!engId) return;
    const posKey = positionKeyRef.current;
    if (threatState && threatState.positionKey === posKey && threatState.active) {
      threatReqSeqRef.current += 1;
      setThreatState(null);
      return;
    }
    const posInfo = legalDestsForFen(currentFen);
    const nullFen = makeNullMoveFen(currentFen, posInfo.inCheck);
    if (!nullFen) {
      setThreatState({
        positionKey: posKey,
        loading: false,
        active: false,
        error: "In check — defend first",
      });
      return;
    }
    const reqSeq = ++threatReqSeqRef.current;
    setThreatState({ positionKey: posKey, loading: true, active: false });
    api
      .evalPosition({
        sessionId: sessionIdRef.current,
        engineId: engId,
        fen: nullFen,
        movetimeMs: evalBudgetMsRef.current,
      })
      .then((res) => {
        if (
          threatReqSeqRef.current !== reqSeq ||
          positionKeyRef.current !== posKey ||
          selectedEngineIdRef.current !== engId
        ) {
          return;
        }
        const bestUci = res.bestMoveUci || res.pvUci?.[0] || "";
        const label = res.pvSan?.[0] || bestUci || "none";
        const scoreText =
          res.scoreMate !== undefined
            ? res.scoreMate === 0
              ? "M0"
              : `${res.scoreMate > 0 ? "+" : "-"}M${Math.abs(res.scoreMate)}`
            : res.scoreCp !== undefined
              ? `${res.scoreCp > 0 ? "+" : ""}${(res.scoreCp / 100).toFixed(2)}`
              : undefined;
        setThreatState({
          positionKey: posKey,
          loading: false,
          active: Boolean(bestUci),
          uci: bestUci || undefined,
          label,
          scoreText,
        });
      })
      .catch((err) => {
        if (
          threatReqSeqRef.current !== reqSeq ||
          positionKeyRef.current !== posKey ||
          selectedEngineIdRef.current !== engId
        ) {
          return;
        }
        setThreatState({
          positionKey: posKey,
          loading: false,
          active: false,
          error: err instanceof Error ? err.message : String(err),
        });
      });
  }, [currentFen, threatState]);

  const activeQuizFeedback =
    quizMode &&
    quizFeedback &&
    quizFeedback.gameEpoch === gameEpoch &&
    quizFeedback.feedback.toNodeId === currentNodeId
      ? quizFeedback.feedback
      : null;

  // Permanently clear Quiz feedback as soon as navigation leaves the guessed node
  // so later jumps back to that node never resurrect a stale verdict pill.
  useEffect(() => {
    setQuizFeedback((prev) => {
      if (!prev) return null;
      if (
        prev.gameEpoch === gameEpoch &&
        prev.feedback.toNodeId === currentNodeId
      ) {
        return prev;
      }
      return null;
    });
  }, [gameEpoch, currentNodeId]);

  const handleQuizHintRevealed = useCallback((hintedNodeId: string) => {
    quizHintRevealedAtNodeRef.current = hintedNodeId;
    if (
      quizModeRef.current &&
      quizColorRef.current !== null &&
      legalDestsForFen(
        gameTreeRef.current.nodes[hintedNodeId]?.fen ?? ""
      ).turnColor === quizColorRef.current
    ) {
      const posKey = quizPositionKey(
        gameTreeRef.current,
        gameEpochRef.current,
        hintedNodeId
      );
      setQuizScore((prev) => recordQuizOutcome(prev, posKey, "hinted"));
    }
  }, []);

  const quizTotals = useMemo(() => summarizeQuizScore(quizScore), [quizScore]);

  const parentFen = currentNode.parentId
    ? (gameTree.nodes[currentNode.parentId]?.fen ?? null)
    : null;
  const nextMainlineId = quizMode
    ? firstReferenceChildId(currentNode.children)
    : currentNode.children[0];
  const nextMainlineUci = nextMainlineId
    ? gameTree.nodes[nextMainlineId]?.uci
    : undefined;

  const lastEboardMoveAtRef = useRef(0);
  const handleEboardMove = useCallback(
    (uci: string) => {
      lastEboardMoveAtRef.current = Date.now();
      handlePlayMove(uci);
    },
    [handlePlayMove]
  );

  const eboard = useEboard({
    positionKey,
    currentFen,
    parentFen,
    gameEpoch,
    nodeId: currentNodeId,
    parentNodeId: currentNode.parentId,
    lastMoveUci: currentNode.uci,
    currentNags: currentNode.nags,
    currentComment: currentNode.comment,
    screenOrientation: orientation,
    nextMainlineUci,
    quizColor,
    quizMode,
    quizFeedback: activeQuizFeedback,
    onQuizHintRevealed: handleQuizHintRevealed,
    onBoardMove: handleEboardMove,
    onBoardTakeback: handleBack,
  });

  useEffect(() => {
    if (!eboard.quizHintRevealed) {
      quizHintRevealedAtNodeRef.current = null;
    }
  }, [eboard.quizHintRevealed, positionKey]);

  const eboardSoundOnRef = useRef(false);
  eboardSoundOnRef.current =
    eboard.status.state === "connected" && eboard.prefs.soundEnabled;

  // Play annotation & comment sound cues when stepping forward onto a move
  // (keyboard, mouse, notation click, or e-board), matching desktop v5.1.4.88.
  const prevNavRef = useRef<{ gameEpoch: number; nodeId: string | null }>({
    gameEpoch,
    nodeId: currentNodeId,
  });
  const currentNodeRef = useRef(currentNode);
  currentNodeRef.current = currentNode;

  useEffect(() => {
    const prev = prevNavRef.current;
    prevNavRef.current = { gameEpoch, nodeId: currentNodeId };

    if (prev.gameEpoch !== gameEpoch) {
      cancelAnnotationCues();
      return;
    }
    // A cue still loading for the move just left must not start late.
    cancelPendingAnnotationCues();
    if (!annotationCuesEnabledRef.current) return;

    const node = currentNodeRef.current;
    if (!isForwardStep(prev.gameEpoch, prev.nodeId, gameEpoch, node)) return;

    const { cues } = classifyMoveAnnotations(node.nags, node.comment);
    if (cues.length === 0) return;

    // If an e-board move tick just fired, wait ~85ms so the move sound finishes
    // right before the annotation cue starts.
    const fromEboard =
      eboardSoundOnRef.current && Date.now() - lastEboardMoveAtRef.current < 150;
    void playAnnotationCues(cues, { delayMs: fromEboard ? 85 : 0 });
  }, [gameEpoch, currentNodeId]);

  const handleToggleEngine = useCallback(() => {
    if (!selectedEngineId) return;
    if (engineRunning) {
      setEngineRunning(false);
      api.stopEngine(sessionIdRef.current).catch(() => {});
    } else {
      setEngineRunning(true);
    }
  }, [engineRunning, selectedEngineId]);

  // Global keyboard shortcuts
  useEffect(() => {
    const onKeyDown = (e: KeyboardEvent) => {
      const targetEl = e.target as HTMLElement | null;
      const tag = targetEl?.tagName;
      if (
        tag === "INPUT" ||
        tag === "TEXTAREA" ||
        tag === "SELECT" ||
        targetEl?.isContentEditable
      ) {
        return;
      }
      if (catalogOpen || searchOpen || loadOpen || headersOpen) return;
      if (document.querySelector(".promo-picker")) return;

      if ((e.ctrlKey || e.metaKey) && !e.altKey) {
        const keyLower = e.key.toLowerCase();
        if (keyLower === "z" && !e.shiftKey) {
          e.preventDefault();
          handleUndo();
          return;
        }
        if (keyLower === "y" || (keyLower === "z" && e.shiftKey)) {
          e.preventDefault();
          handleRedo();
          return;
        }
        return;
      }
      if (e.altKey) return;
      if (tag === "BUTTON" && e.key === " ") return;
      if (
        targetEl?.getAttribute?.("role") === "separator" ||
        targetEl?.getAttribute?.("role") === "tab" ||
        targetEl?.getAttribute?.("role") === "radio"
      ) {
        return;
      }

      if (e.key === "ArrowRight") {
        e.preventDefault();
        handleForward();
      } else if (e.key === "ArrowLeft") {
        e.preventDefault();
        handleBack();
      } else if (e.key === "Home") {
        e.preventDefault();
        handleStart();
      } else if (e.key === "End") {
        e.preventDefault();
        handleEnd();
      } else if (e.key === "ArrowUp") {
        e.preventDefault();
        const sib = switchSiblingVariation(gameTree, currentNodeId, -1);
        if (sib) setCurrentNodeId(sib);
      } else if (e.key === "ArrowDown") {
        e.preventDefault();
        const sib = switchSiblingVariation(gameTree, currentNodeId, 1);
        if (sib) setCurrentNodeId(sib);
      } else if (e.key === "PageUp") {
        e.preventDefault();
        void handleStepGameRef.current(-1);
      } else if (e.key === "PageDown") {
        e.preventDefault();
        void handleStepGameRef.current(1);
      } else if (e.key === "r" || e.key === "R") {
        e.preventDefault();
        void handleRandomGameRef.current();
      } else if (e.key === "f" || e.key === "F") {
        e.preventDefault();
        setOrientation((o) => (o === "white" ? "black" : "white"));
      } else if (e.key === " ") {
        e.preventDefault();
        handleToggleEngine();
      }
    };
    window.addEventListener("keydown", onKeyDown);
    return () => window.removeEventListener("keydown", onKeyDown);
  }, [
    catalogOpen,
    searchOpen,
    loadOpen,
    headersOpen,
    gameTree,
    currentNodeId,
    handleBack,
    handleForward,
    handleStart,
    handleEnd,
    handleToggleEngine,
    handleUndo,
    handleRedo,
  ]);

  // Database actions
  const handleOpenDb = async (dbId: string) => {
    const opened = await api.openBase(dbId);
    ++gameLoadReqIdRef.current;
    setOpenBases((prev) =>
      prev.some((b) => b.baseId === opened.baseId) ? prev : [...prev, opened]
    );
    setActiveBaseId(opened.baseId);
    setFilterByPosition(false);
    setTreeFilterId("");
    setSelectedGameNum(null);
  };

  const handleCloseDb = async (baseId: number) => {
    await api.closeBase(baseId).catch(() => {});
    if (treeBaseId === baseId) {
      setTreeBaseId(null);
    }
    if (activeBaseIdRef.current === baseId) {
      ++gameLoadReqIdRef.current;
      setFilterByPosition(false);
      setTreeFilterId("");
      setSelectedGameNum(null);
    }
    setOpenBases((prev) => {
      const remaining = prev.filter((b) => b.baseId !== baseId);
      if (activeBaseId === baseId) {
        setActiveBaseId(remaining[0]?.baseId ?? null);
      }
      return remaining;
    });
  };

  const handleSelectGame = async (gameNum: number, listIndex?: number) => {
    const expectedBaseId = activeBaseIdRef.current;
    if (expectedBaseId === null) return;
    const capturedListContext = listContextKeyRef.current;
    cancelPendingGameStep();
    const reqId = ++gameLoadReqIdRef.current;
    try {
      const detail = await api.getGame(expectedBaseId, gameNum);
      if (
        gameLoadReqIdRef.current !== reqId ||
        activeBaseIdRef.current !== expectedBaseId
      ) {
        return;
      }
      const tree = buildGameTree(detail);
      const targetNodeId = quizModeRef.current
        ? resolveQuizInitialNodeId(
            tree,
            tree.rootId,
            quizAutoStepFirstPlyRef.current
          )
        : tree.rootId;
      setGameEpoch((n) => n + 1);
      setGameTree(tree);
      setCurrentNodeId(targetNodeId);
      setTreeHistory(createTreeHistory());
      setSelectedGameNum(gameNum);
      setSelectedGameIndex(
        listContextKeyRef.current === capturedListContext
          ? (listIndex ?? null)
          : null
      );
      setIsDirty(false);
      setSaveStatus(null);
      setQuizFeedback(null);
      quizHintRevealedAtNodeRef.current = null;
      if (quizModeRef.current) {
        const targetFen = tree.nodes[targetNodeId]?.fen;
        if (targetFen) {
          const turn = legalDestsForFen(targetFen).turnColor;
          setOrientation(turn);
          setQuizColor(turn);
        }
        setNotationCollapsed(true);
      }
      if (detail.eco || detail.ecoName) {
        setEcoInfo({ eco: detail.eco, name: detail.ecoName });
      }
      if (isSinglePaneRef.current) {
        setActiveMobilePane("board");
      }
    } catch (err) {
      console.error("Failed to load game:", err);
    }
  };

  const handleOpenTopGame = async (
    baseId: number,
    gameNum: number,
    ply: number
  ) => {
    cancelPendingGameStep();
    const reqId = ++gameLoadReqIdRef.current;
    try {
      const detail = await api.getGame(baseId, gameNum);
      if (gameLoadReqIdRef.current !== reqId) {
        return;
      }
      const tree = buildGameTree(detail);
      const requestedNodeId =
        ply > 0 ? findNodeAtMainlinePly(tree, ply) : tree.rootId;
      const targetNodeId = quizModeRef.current
        ? resolveQuizInitialNodeId(
            tree,
            requestedNodeId,
            quizAutoStepFirstPlyRef.current
          )
        : requestedNodeId;
      setGameEpoch((n) => n + 1);
      setGameTree(tree);
      setCurrentNodeId(targetNodeId);
      setTreeHistory(createTreeHistory());
      setSelectedGameNum(baseId === activeBaseIdRef.current ? gameNum : null);
      setSelectedGameIndex(null);
      setIsDirty(false);
      setSaveStatus(null);
      setQuizFeedback(null);
      quizHintRevealedAtNodeRef.current = null;
      if (quizModeRef.current) {
        const targetFen = tree.nodes[targetNodeId]?.fen;
        if (targetFen) {
          const turn = legalDestsForFen(targetFen).turnColor;
          setOrientation(turn);
          setQuizColor(turn);
        }
        setNotationCollapsed(true);
      }
      if (detail.eco || detail.ecoName) {
        setEcoInfo({ eco: detail.eco, name: detail.ecoName });
      }
      if (isSinglePaneRef.current) {
        setActiveMobilePane("board");
      }
    } catch (err) {
      console.error("Failed to open top game:", err);
    }
  };

  const handleSaveGame = async (
    targetBaseId: number,
    replaceExisting: boolean
  ) => {
    savingGameRef.current = true;
    setSavingGame(true);
    setSaveStatus(null);
    const submittedTree = gameTree;
    try {
      const pgn = serializeTreeToPgn(submittedTree);
      const prevFen = currentNode.fen;
      const prevPly = currentNode.ply;
      const res = await api.saveGame(targetBaseId, {
        gameNum:
          replaceExisting && submittedTree.gameNum ? submittedTree.gameNum : 0,
        pgn,
      });
      setOpenBases((prev) =>
        prev.map((b) =>
          b.baseId === targetBaseId ? { ...b, numGames: res.numGames } : b
        )
      );
      setFilterVersion((v) => v + 1);

      if (gameTreeRef.current !== submittedTree) {
        if (res.replaced) {
          setTreeHistory((h) => reconcileSavedTree(h, submittedTree));
        }
        setSaveStatus({
          kind: "ok",
          text: res.replaced
            ? `Saved Game #${res.gameNum} (newer edits remain unsaved)`
            : `Added as Game #${res.gameNum} (newer edits remain unsaved)`,
        });
        return;
      }

      const nextTree = buildGameTree(res.game);
      // Restore cursor to matching FEN+ply if still present in saved game
      let nextNodeId = nextTree.rootId;
      for (const node of Object.values(nextTree.nodes)) {
        if (node.ply === prevPly && node.fen === prevFen) {
          nextNodeId = node.id;
          break;
        }
      }
      setGameTree(nextTree);
      setCurrentNodeId(nextNodeId);
      setTreeHistory(createTreeHistory());
      if (targetBaseId === activeBaseIdRef.current) {
        setSelectedGameNum(res.gameNum);
      }
      setIsDirty(false);
      setSaveStatus({
        kind: "ok",
        text: res.replaced
          ? `Saved Game #${res.gameNum}`
          : `Added as Game #${res.gameNum}`,
      });
    } catch (err) {
      setSaveStatus({
        kind: "error",
        text: err instanceof Error ? err.message : String(err),
      });
    } finally {
      savingGameRef.current = false;
      setSavingGame(false);
    }
  };

  const handleHeaderSearch = async (params: HeaderSearchParams) => {
    if (activeBaseId === null) return;
    const res = await api.searchHeader(
      activeBaseId,
      sessionIdRef.current,
      params
    );
    setHeaderFilters((prev) => ({
      ...prev,
      [activeBaseId]: {
        filterId: res.filterId,
        matched: res.matched,
        total: res.total,
        label: "Header",
      },
    }));
    setFilterVersion((v) => v + 1);
  };

  const handlePositionSearch = async (params: PositionSearchParams) => {
    if (activeBaseId === null) return;
    const res = await api.searchPosition(
      activeBaseId,
      sessionIdRef.current,
      params
    );
    setHeaderFilters((prev) => ({
      ...prev,
      [activeBaseId]: {
        filterId: res.filterId,
        matched: res.matched,
        total: res.total,
        label: "Position",
      },
    }));
    setFilterVersion((v) => v + 1);
  };

  const handleMaterialSearch = async (params: MaterialSearchParams) => {
    if (activeBaseId === null) return;
    const res = await api.searchMaterial(
      activeBaseId,
      sessionIdRef.current,
      params
    );
    setHeaderFilters((prev) => ({
      ...prev,
      [activeBaseId]: {
        filterId: res.filterId,
        matched: res.matched,
        total: res.total,
        label: "Material",
      },
    }));
    setFilterVersion((v) => v + 1);
  };

  const handleResetFilter = async () => {
    if (activeBaseId === null) return;
    await api.resetFilter(activeBaseId, sessionIdRef.current);
    setHeaderFilters((prev) => {
      const copy = { ...prev };
      delete copy[activeBaseId];
      return copy;
    });
    setFilterByPosition(false);
    setTreeFilterId("");
    setFilterVersion((v) => v + 1);
  };

  const handleQuickPlayer = (player: string) => {
    if (!player.trim()) {
      void handleResetFilter().catch((err) => {
        console.error("Failed to reset filter:", err);
      });
      return;
    }
    void handleHeaderSearch({ player: player.trim(), filterOp: "RESET" }).catch(
      (err) => {
        console.error("Quick player search failed:", err);
      }
    );
  };

  const effectiveGameListFilterId = useMemo(() => {
    if (filterByPosition && treeFilterId) return treeFilterId;
    return activeHeaderFilter?.filterId || "dbfilter";
  }, [filterByPosition, treeFilterId, activeHeaderFilter?.filterId]);

  const hasActiveListFilter = Boolean(activeHeaderFilter || filterByPosition);
  const listContextKey = `${activeBaseId ?? "none"}:${effectiveGameListFilterId}:${filterVersion}:${gameListSort}`;
  const listContextKeyRef = useRef(listContextKey);
  listContextKeyRef.current = listContextKey;
  const effectiveGameListFilterIdRef = useRef(effectiveGameListFilterId);
  effectiveGameListFilterIdRef.current = effectiveGameListFilterId;
  const gameListSortRef = useRef(gameListSort);
  gameListSortRef.current = gameListSort;
  const gameListMatchedRef = useRef(gameListMatched);
  gameListMatchedRef.current = gameListMatched;
  const pendingStepIndexRef = useRef<{
    listContextKey: string;
    index: number;
  } | null>(null);
  const visitedRandomIndicesRef = useRef<{
    listContextKey: string;
    matched: number;
    set: Set<number>;
  }>({ listContextKey: "", matched: 0, set: new Set() });

  const stepGameReqIdRef = useRef(0);
  const cancelPendingGameStep = useCallback(() => {
    ++stepGameReqIdRef.current;
    pendingStepIndexRef.current = null;
    setSteppingGame(false);
  }, []);

  useEffect(() => {
    cancelPendingGameStep();
    visitedRandomIndicesRef.current = {
      listContextKey,
      matched: 0,
      set: new Set(),
    };
    setSelectedGameIndex(null);
    setGameListMatched(0);
  }, [
    activeBaseId,
    effectiveGameListFilterId,
    filterVersion,
    gameListSort,
    listContextKey,
    cancelPendingGameStep,
  ]);

  const effectiveGameIndex =
    selectedGameIndex !== null
      ? selectedGameIndex
      : selectedGameNum !== null &&
          !hasActiveListFilter &&
          gameListSort === "N+" &&
          selectedGameNum >= 1 &&
          selectedGameNum <= gameListMatched
        ? selectedGameNum - 1
        : null;
  const effectiveGameIndexRef = useRef(effectiveGameIndex);
  effectiveGameIndexRef.current = effectiveGameIndex;

  const loadGameAtListIndex = useCallback(
    async (
      initialTargetIdx: number,
      capturedListContext: string,
      options?: {
        avoidGameNum?: number | null;
        pickAlternateIndex?: (
          matched: number,
          matchedCurrentIndex: number
        ) => number | null;
        onCommit?: (loadedIndex: number, matched: number) => void;
      }
    ) => {
      const expectedBaseId = activeBaseIdRef.current;
      if (expectedBaseId === null) return;
      let targetIdx = initialTargetIdx;
      pendingStepIndexRef.current = {
        listContextKey: capturedListContext,
        index: targetIdx,
      };
      const reqId = ++gameLoadReqIdRef.current;
      const stepId = ++stepGameReqIdRef.current;
      setSteppingGame(true);
      try {
        let page = await api.listGames(expectedBaseId, {
          filterId: effectiveGameListFilterIdRef.current,
          sort: gameListSortRef.current,
          start: targetIdx,
          count: 1,
        });
        if (
          stepGameReqIdRef.current !== stepId ||
          gameLoadReqIdRef.current !== reqId ||
          activeBaseIdRef.current !== expectedBaseId ||
          listContextKeyRef.current !== capturedListContext
        ) {
          return;
        }
        setGameListMatched(page.matched);
        let row = page.games[0];
        if (!row) {
          return;
        }
        if (
          options?.avoidGameNum !== null &&
          options?.avoidGameNum !== undefined &&
          row.gameNum === options.avoidGameNum
        ) {
          setSelectedGameNum(row.gameNum);
          setSelectedGameIndex(targetIdx);
          const altIdx =
            options.pickAlternateIndex?.(page.matched, targetIdx) ?? null;
          if (altIdx === null || altIdx === targetIdx) {
            return;
          }
          targetIdx = altIdx;
          pendingStepIndexRef.current = {
            listContextKey: capturedListContext,
            index: targetIdx,
          };
          page = await api.listGames(expectedBaseId, {
            filterId: effectiveGameListFilterIdRef.current,
            sort: gameListSortRef.current,
            start: targetIdx,
            count: 1,
          });
          if (
            stepGameReqIdRef.current !== stepId ||
            gameLoadReqIdRef.current !== reqId ||
            activeBaseIdRef.current !== expectedBaseId ||
            listContextKeyRef.current !== capturedListContext
          ) {
            return;
          }
          setGameListMatched(page.matched);
          row = page.games[0];
          if (!row || row.gameNum === options.avoidGameNum) {
            return;
          }
        }
        const detail = await api.getGame(expectedBaseId, row.gameNum);
        if (
          stepGameReqIdRef.current !== stepId ||
          gameLoadReqIdRef.current !== reqId ||
          activeBaseIdRef.current !== expectedBaseId ||
          listContextKeyRef.current !== capturedListContext
        ) {
          return;
        }
        const tree = buildGameTree(detail);
        const targetNodeId = quizModeRef.current
          ? resolveQuizInitialNodeId(
              tree,
              tree.rootId,
              quizAutoStepFirstPlyRef.current
            )
          : tree.rootId;
        setGameEpoch((n) => n + 1);
        setGameTree(tree);
        setCurrentNodeId(targetNodeId);
        setTreeHistory(createTreeHistory());
        setSelectedGameNum(row.gameNum);
        setSelectedGameIndex(targetIdx);
        options?.onCommit?.(targetIdx, page.matched);
        setIsDirty(false);
        setSaveStatus(null);
        setQuizFeedback(null);
        quizHintRevealedAtNodeRef.current = null;
        if (quizModeRef.current) {
          const targetFen = tree.nodes[targetNodeId]?.fen;
          if (targetFen) {
            const turn = legalDestsForFen(targetFen).turnColor;
            setOrientation(turn);
            setQuizColor(turn);
          }
          setNotationCollapsed(true);
        }
        if (detail.eco || detail.ecoName) {
          setEcoInfo({ eco: detail.eco, name: detail.ecoName });
        }
      } catch (err) {
        console.error("Failed to step game:", err);
      } finally {
        if (stepGameReqIdRef.current === stepId) {
          pendingStepIndexRef.current = null;
          setSteppingGame(false);
        }
      }
    },
    []
  );

  const handleStepGame = useCallback(
    async (delta: -1 | 1) => {
      if (activeBaseIdRef.current === null) return;
      const capturedListContext = listContextKeyRef.current;
      const currentIdx =
        pendingStepIndexRef.current &&
        pendingStepIndexRef.current.listContextKey === capturedListContext
          ? pendingStepIndexRef.current.index
          : effectiveGameIndexRef.current;
      const targetIdx = resolveStepGameIndex(
        currentIdx,
        gameListMatchedRef.current,
        delta
      );
      if (targetIdx === null) return;
      await loadGameAtListIndex(targetIdx, capturedListContext);
    },
    [loadGameAtListIndex]
  );
  const handleStepGameRef = useRef(handleStepGame);
  handleStepGameRef.current = handleStepGame;

  const handleRandomGame = useCallback(async () => {
    if (activeBaseIdRef.current === null) return;
    if (pendingStepIndexRef.current !== null) return;
    const total = gameListMatchedRef.current;
    const capturedListContext = listContextKeyRef.current;
    const displayedIdx = effectiveGameIndexRef.current;

    const trackHistory = total <= RANDOM_HISTORY_LIMIT;
    if (
      visitedRandomIndicesRef.current.listContextKey !== capturedListContext ||
      visitedRandomIndicesRef.current.matched !== total
    ) {
      visitedRandomIndicesRef.current = {
        listContextKey: capturedListContext,
        matched: total,
        set: new Set(),
      };
    }
    const visited = visitedRandomIndicesRef.current.set;
    const targetIdx = pickRandomGameIndex(
      total,
      displayedIdx,
      trackHistory ? visited : undefined
    );
    if (targetIdx === null) return;

    const openTree = gameTreeRef.current;
    const avoidGameNum =
      openTree.baseId === activeBaseIdRef.current &&
      openTree.gameNum !== undefined
        ? openTree.gameNum
        : null;
    let discoveredCurrentIdx: number | null = null;

    await loadGameAtListIndex(targetIdx, capturedListContext, {
      avoidGameNum,
      pickAlternateIndex: (matched, matchedCurrentIndex) => {
        discoveredCurrentIdx = matchedCurrentIndex;
        if (
          visitedRandomIndicesRef.current.listContextKey !==
            capturedListContext ||
          visitedRandomIndicesRef.current.matched !== matched
        ) {
          visitedRandomIndicesRef.current = {
            listContextKey: capturedListContext,
            matched,
            set: new Set(),
          };
        }
        const useHistory = matched <= RANDOM_HISTORY_LIMIT;
        return pickRandomGameIndex(
          matched,
          matchedCurrentIndex,
          useHistory ? visitedRandomIndicesRef.current.set : undefined
        );
      },
      onCommit: (loadedIdx, matched) => {
        if (
          matched > RANDOM_HISTORY_LIMIT ||
          visitedRandomIndicesRef.current.listContextKey !== capturedListContext
        ) {
          return;
        }
        const countChanged =
          visitedRandomIndicesRef.current.matched !== matched;
        if (countChanged) {
          visitedRandomIndicesRef.current = {
            listContextKey: capturedListContext,
            matched,
            set: new Set(),
          };
        }
        const currentVisited = visitedRandomIndicesRef.current.set;
        const prevIdx = countChanged
          ? discoveredCurrentIdx
          : (discoveredCurrentIdx ?? displayedIdx);
        if (currentVisited.has(loadedIdx)) {
          currentVisited.clear();
        } else if (prevIdx !== null) {
          currentVisited.add(prevIdx);
        }
        currentVisited.add(loadedIdx);
      },
    });
  }, [loadGameAtListIndex]);
  const handleRandomGameRef = useRef(handleRandomGame);
  handleRandomGameRef.current = handleRandomGame;

  const rawTopPv = engineLines[1];
  const topPv =
    rawTopPv &&
    rawTopPv.fen === currentFen &&
    rawTopPv.engineId === selectedEngineId
      ? rawTopPv
      : undefined;
  const handleReloadGame = useCallback(async () => {
    if (savingGameRef.current) return;
    const submittedTree = gameTreeRef.current;
    const baseId = submittedTree.baseId;
    const gameNum = submittedTree.gameNum;
    if (baseId === undefined || gameNum === undefined) return;
    const prevNode =
      submittedTree.nodes[currentNodeIdRef.current] ??
      submittedTree.nodes[submittedTree.rootId];
    const reqId = ++gameLoadReqIdRef.current;
    try {
      const detail = await api.getGame(baseId, gameNum);
      if (
        gameLoadReqIdRef.current !== reqId ||
        gameTreeRef.current !== submittedTree ||
        savingGameRef.current
      ) {
        return;
      }
      const tree = buildGameTree(detail);
      const exact = prevNode?.fen
        ? Object.values(tree.nodes).find(
            (n) => n.ply === prevNode.ply && n.fen === prevNode.fen
          )
        : undefined;
      setGameEpoch((n) => n + 1);
      setGameTree(tree);
      setCurrentNodeId(exact ? exact.id : tree.rootId);
      setTreeHistory(createTreeHistory());
      setIsDirty(false);
      setSaveStatus(null);
      setQuizFeedback(null);
      quizHintRevealedAtNodeRef.current = null;
      setEcoInfo({ eco: detail.eco || "", name: detail.ecoName || "" });
    } catch (err) {
      console.error("Failed to reload game:", err);
    }
  }, []);

  const topTreeMoveUci = treeData?.moves?.[0]?.uci || "";
  const commentShapes = useMemo(
    () => (quizMode ? [] : parseCommentShapes(currentNode.comment)),
    [quizMode, currentNode.comment]
  );

  const filterSummary =
    activeHeaderFilter || filterByPosition
      ? [
          activeHeaderFilter
            ? `${activeHeaderFilter.label}: ${activeHeaderFilter.matched.toLocaleString()}`
            : null,
          filterByPosition ? "Position" : null,
        ]
          .filter(Boolean)
          .join(" + ")
      : undefined;

  const handleToggleQuiz = useCallback(() => {
    if (!quizMode) {
      quizSnapshotRef.current = {
        explorerTab,
        showArrows,
        notationCollapsed,
        orientation,
      };
      const turn = legalDestsForFen(currentFen).turnColor;
      setQuizMode(true);
      setQuizColor(turn);
      setQuizScore(createQuizScore());
      setQuizFeedback(null);
      quizHintRevealedAtNodeRef.current = null;
      setShowArrows(false);
      setExplorerTab("book");
      setNotationCollapsed(true);
      setOrientation(turn);
    } else {
      const snap = quizSnapshotRef.current;
      setQuizMode(false);
      setQuizColor(null);
      setQuizScore(createQuizScore());
      setQuizFeedback(null);
      quizHintRevealedAtNodeRef.current = null;
      if (snap) {
        setExplorerTab(snap.explorerTab);
        setShowArrows(snap.showArrows);
        setNotationCollapsed(snap.notationCollapsed);
        setOrientation(snap.orientation);
        quizSnapshotRef.current = null;
      } else {
        setShowArrows(true);
        setExplorerTab("tree");
        setNotationCollapsed(false);
      }
    }
  }, [quizMode, explorerTab, showArrows, notationCollapsed, orientation, currentFen]);

  const handleToggleQuizSide = useCallback(() => {
    setQuizColor((prev) => {
      const next: "white" | "black" = prev === "white" ? "black" : "white";
      setOrientation(next);
      return next;
    });
    setQuizFeedback(null);
    quizHintRevealedAtNodeRef.current = null;
  }, []);

  const handleResetQuizScore = useCallback(() => {
    quizScoreResetSeqRef.current += 1;
    setQuizScore(createQuizScore());
    setQuizFeedback(null);
  }, []);

  const handleToggleQuizAutoStep = useCallback(() => {
    setQuizAutoStepFirstPly((prev) => {
      const next = !prev;
      try {
        localStorage.setItem(QUIZ_AUTO_STEP_KEY, next ? "1" : "0");
      } catch {
        // ignore storage errors
      }
      return next;
    });
  }, []);

  const handleToggleQuizEngineCheck = useCallback(() => {
    setQuizEngineCheckEnabled((prev) => {
      const next = !prev;
      try {
        localStorage.setItem(QUIZ_ENGINE_CHECK_KEY, next ? "1" : "0");
      } catch {
        // ignore storage errors
      }
      return next;
    });
  }, []);

  const handleChangeEvalBudgetMs = useCallback((rawMs: number) => {
    const next = sanitizeEvalBudgetMs(rawMs);
    setEvalBudgetMs(next);
    try {
      localStorage.setItem(EVAL_BUDGET_KEY, String(next));
    } catch {
      // ignore storage errors
    }
  }, []);

  const formatPlyMove = (node: { ply: number; san: string } | undefined) => {
    if (!node || !node.san) return undefined;
    const num = Math.ceil(node.ply / 2);
    return node.ply % 2 === 1 ? `${num}. ${node.san}` : `${num}... ${node.san}`;
  };

  const renderPane = (paneId: PaneId) => {
    switch (paneId) {
      case "board": {
        const nextNode = currentNode.children[0]
          ? gameTree.nodes[currentNode.children[0]]
          : undefined;
        return (
          <BoardPane
            fen={currentFen}
            lastMoveUci={currentNode.uci}
            orientation={orientation}
            onFlip={() =>
              setOrientation((o) => (o === "white" ? "black" : "white"))
            }
            showArrows={showArrows}
            onToggleArrows={() => setShowArrows((v) => !v)}
            onUserMove={handlePlayMove}
            onStart={handleStart}
            onBack={handleBack}
            onForward={handleForward}
            onEnd={handleEnd}
            onResetBoard={() => {
              ++gameLoadReqIdRef.current;
              cancelPendingGameStep();
              setGameEpoch((n) => n + 1);
              setGameTree(createEmptyTree());
              setCurrentNodeId("root");
              setTreeHistory(createTreeHistory());
              setSelectedGameNum(null);
              setSelectedGameIndex(null);
              setIsDirty(false);
              setSaveStatus(null);
              setQuizFeedback(null);
              quizHintRevealedAtNodeRef.current = null;
              if (quizModeRef.current) {
                setQuizColor("white");
                setOrientation("white");
              }
            }}
            onOpenLoadDialog={() => setLoadOpen(true)}
            tags={gameTree.tags}
            pgn={gameTree.pgn}
            eco={ecoInfo.eco}
            ecoName={ecoInfo.name}
            evalCp={topPv?.scoreCp}
            evalMate={topPv?.scoreMate}
            bestMoveUci={engineRunning ? topPv?.pvUci?.[0] : undefined}
            topTreeMoveUci={topTreeMoveUci}
            commentShapes={commentShapes}
            threat={
              !quizMode && Boolean(selectedEngineId)
                ? {
                    available: true,
                    loading: Boolean(
                      threatState?.positionKey === positionKey &&
                        threatState.loading
                    ),
                    active: Boolean(
                      threatState?.positionKey === positionKey &&
                        threatState.active
                    ),
                    uci:
                      threatState?.positionKey === positionKey
                        ? threatState.uci
                        : undefined,
                    label:
                      threatState?.positionKey === positionKey
                        ? threatState.label
                        : undefined,
                    scoreText:
                      threatState?.positionKey === positionKey
                        ? threatState.scoreText
                        : undefined,
                    error:
                      threatState?.positionKey === positionKey
                        ? threatState.error
                        : undefined,
                    onToggle: handleToggleThreat,
                  }
                : undefined
            }
            quizHint={
              quizMode && nextMainlineUci && nextMainlineId
                ? {
                    revealed: eboard.quizHintRevealed,
                    uci: nextMainlineUci,
                    label: gameTree.nodes[nextMainlineId]?.san,
                    onReveal: eboard.revealQuizHint,
                  }
                : undefined
            }
            quizStatus={
              quizMode && quizColor
                ? {
                    quizColor,
                    isPlayersTurn:
                      legalDestsForFen(currentFen).turnColor === quizColor,
                    hasNextMove: Boolean(nextMainlineUci),
                    atCompletedEnd:
                      currentNodeId !== gameTree.rootId &&
                      isReferenceMoveNodeId(currentNodeId),
                    totals: quizTotals,
                    feedback: activeQuizFeedback,
                    autoStepFirstPly: quizAutoStepFirstPly,
                    engineAvailable: Boolean(selectedEngineId),
                    engineCheckEnabled: quizEngineCheckEnabled,
                    evalBudgetMs,
                    onToggleSide: handleToggleQuizSide,
                    onResetScore: handleResetQuizScore,
                    onToggleAutoStep: handleToggleQuizAutoStep,
                    onToggleEngineCheck: handleToggleQuizEngineCheck,
                    onChangeEvalBudgetMs: handleChangeEvalBudgetMs,
                  }
                : undefined
            }
            gameNav={
              activeBaseId !== null && gameListMatched > 0
                ? {
                    currentIndex: effectiveGameIndex,
                    total: gameListMatched,
                    canPrev:
                      resolveStepGameIndex(
                        effectiveGameIndex,
                        gameListMatched,
                        -1
                      ) !== null,
                    canNext:
                      resolveStepGameIndex(
                        effectiveGameIndex,
                        gameListMatched,
                        1
                      ) !== null,
                    canRandom:
                      gameListMatched > 1 ||
                      (gameListMatched === 1 && effectiveGameIndex === null),
                    loading: steppingGame,
                    onPrev: () => void handleStepGame(-1),
                    onNext: () => void handleStepGame(1),
                    onRandom: () => void handleRandomGame(),
                  }
                : undefined
            }
            showCompactMoveStrip={isSinglePane && !quizMode}
            lastMoveLabel={formatPlyMove(currentNode)}
            nextMoveLabel={formatPlyMove(nextNode)}
            nextVarCount={Math.max(0, currentNode.children.length - 1)}
            currentComment={currentNode.comment || undefined}
            compactEngine={
              isSinglePane && !quizMode
                ? {
                    available: Boolean(selectedEngineId),
                    running: engineRunning,
                    onToggle: handleToggleEngine,
                    depth: topPv?.depth,
                    scoreCp: topPv?.scoreCp,
                    scoreMate: topPv?.scoreMate,
                    pvSan: topPv?.pvSan,
                    pvUci: topPv?.pvUci,
                    error: engineError || undefined,
                    onPlayMoves: handlePlayMoves,
                  }
                : undefined
            }
          />
        );
      }
      case "engine":
        return (
          <EnginePane
            engines={engines}
            selectedEngineId={selectedEngineId}
            onSelectEngine={setSelectedEngineId}
            running={engineRunning}
            onToggleRun={handleToggleEngine}
            multipv={multipv}
            onChangeMultiPv={setMultipv}
            lines={engineLines}
            onPlayMoves={handlePlayMoves}
            error={engineError}
          />
        );
      case "notation":
        return (
          <NotationPane
            tree={gameTree}
            currentNodeId={currentNodeId}
            isDirty={isDirty}
            openBases={openBases}
            activeBaseId={activeBaseId}
            saveStatus={saveStatus}
            saving={savingGame}
            onSelectNode={setCurrentNodeId}
            onCommentChange={handleCommentChange}
            onToggleNag={handleToggleNag}
            onPromoteVariation={handlePromoteVariation}
            onDeleteFromNode={handleDeleteFromNode}
            onTruncateAfterNode={handleTruncateAfterNode}
            onOpenHeadersDialog={() => setHeadersOpen(true)}
            onSaveGame={handleSaveGame}
            collapsed={isSinglePane && !quizMode ? false : notationCollapsed}
            onToggleCollapse={() => setNotationCollapsed((v) => !v)}
            quizMode={quizMode}
            canUndo={treeHistory.past.length > 0}
            canRedo={treeHistory.future.length > 0}
            onUndo={handleUndo}
            onRedo={handleRedo}
            canReload={
              isDirty &&
              !savingGame &&
              gameTree.baseId !== undefined &&
              gameTree.gameNum !== undefined
            }
            onReload={() => void handleReloadGame()}
          />
        );
      case "explorer":
        return (
          <ExplorerPane
            activeTab={explorerTab}
            onChangeTab={setExplorerTab}
            openBases={openBases}
            activeBaseId={activeBaseId}
            treeBaseId={treeBaseId}
            onSelectTreeBase={setTreeBaseId}
            tree={treeData}
            treeLoading={treeLoading}
            treeSort={treeSort}
            onChangeTreeSort={setTreeSort}
            filterByPosition={filterByPosition}
            onToggleFilterByPosition={() => {
              setFilterByPosition((v) => {
                if (v) {
                  setTreeFilterId("");
                  setFilterVersion((n) => n + 1);
                }
                return !v;
              });
            }}
            hasActiveBase={activeBaseId !== null}
            books={catalogBooks}
            selectedBook={selectedBook}
            onSelectBook={setSelectedBook}
            bookMoves={bookMoves}
            bookLoading={bookLoading}
            onPlayMove={handlePlayMove}
            onOpenTopGame={handleOpenTopGame}
          />
        );
      case "gamelist":
        return (
          <GameListPane
            baseId={activeBaseId}
            filterId={effectiveGameListFilterId}
            filterVersion={filterVersion}
            sort={gameListSort}
            onSortChange={setGameListSort}
            onMatchedChange={setGameListMatched}
            selectedGameNum={selectedGameNum}
            onSelectGame={handleSelectGame}
            onQuickPlayerSearch={handleQuickPlayer}
            onOpenHeaderSearch={() => setSearchOpen(true)}
            uiScale={resolvedUiScale}
            collapsed={
              isSinglePane || tabbedPanes.has("gamelist")
                ? false
                : gameListCollapsed
            }
            onToggleCollapse={
              isSinglePane || tabbedPanes.has("gamelist")
                ? undefined
                : () => setGameListCollapsed((v) => !v)
            }
          />
        );
    }
  };

  const mobileTabs: readonly { id: PaneId; label: string; dot?: boolean }[] = [
    { id: "board", label: "Board" },
    { id: "notation", label: "Moves" },
    { id: "explorer", label: "Tree" },
    { id: "engine", label: "Engine", dot: engineRunning },
    { id: "gamelist", label: "Games", dot: Boolean(filterSummary) },
  ];

  return (
    <div className={`app-shell ${isSinglePane ? "compact-mode" : ""}`}>
      <TopBar
        bases={openBases}
        activeBaseId={activeBaseId}
        onSelectBase={(id) => {
          ++gameLoadReqIdRef.current;
          setActiveBaseId(id);
          setFilterByPosition(false);
          setTreeFilterId("");
          setSelectedGameNum(null);
        }}
        onCloseBase={handleCloseDb}
        onOpenCatalog={() => {
          setCatalogOpen(true);
          Promise.all([api.catalogDatabases(), api.listBases()])
            .then(([dbsRes, basesRes]) => {
              setCatalogDbs(dbsRes.databases);
              setOpenBases(basesRes.bases);
            })
            .catch(() => {});
        }}
        onOpenSearch={() => setSearchOpen(true)}
        quizMode={quizMode}
        onToggleQuiz={handleToggleQuiz}
        annotationCuesEnabled={annotationCuesEnabled}
        onToggleAnnotationCues={handleToggleAnnotationCues}
        eboard={eboard}
        theme={theme}
        onCycleTheme={() =>
          setTheme((t) =>
            t === "auto" ? "dark" : t === "dark" ? "light" : "auto"
          )
        }
        onApplyPreset={handleApplyPreset}
        onResetLayout={handleResetLayout}
        isSinglePane={isSinglePane}
        onToggleSinglePane={handleToggleSinglePane}
        uiScalePref={uiScalePref}
        resolvedUiScale={resolvedUiScale}
        onChangeUiScale={setUiScalePref}
        compactHeader={
          isSinglePane ||
          isCompactViewport ||
          ((resolvedUiScale === "tablet" || resolvedUiScale === "large") &&
            isNarrowHeaderViewport)
        }
        version={serverVersion}
        filterSummary={filterSummary}
        onResetFilter={
          filterSummary
            ? () => {
                void handleResetFilter().catch((err) => {
                  console.error("Failed to reset filter:", err);
                });
              }
            : undefined
        }
      />

      {isSinglePane ? (
        <>
          <main className="compact-workspace" aria-label="Active pane">
            {mobileTabs.map((tab) => {
              const active = activeMobilePane === tab.id;
              return (
                <div
                  key={tab.id}
                  id={`mobile-panel-${tab.id}`}
                  role="tabpanel"
                  aria-labelledby={`mobile-tab-${tab.id}`}
                  className="compact-tabpanel"
                  hidden={!active}
                >
                  {renderPane(tab.id)}
                </div>
              );
            })}
          </main>
          <nav
            className="mobile-tabbar"
            role="tablist"
            aria-label="Workspace panes"
            onKeyDown={(e) => {
              const key = e.key;
              if (
                key !== "ArrowRight" &&
                key !== "ArrowLeft" &&
                key !== "Home" &&
                key !== "End"
              ) {
                return;
              }
              const buttons = Array.from(
                e.currentTarget.querySelectorAll<HTMLButtonElement>(
                  'button[role="tab"]'
                )
              );
              if (buttons.length === 0) return;
              const currentIdx = buttons.indexOf(
                document.activeElement as HTMLButtonElement
              );
              let nextIdx = currentIdx < 0 ? 0 : currentIdx;
              if (key === "ArrowRight") {
                nextIdx = (nextIdx + 1) % buttons.length;
              } else if (key === "ArrowLeft") {
                nextIdx = (nextIdx - 1 + buttons.length) % buttons.length;
              } else if (key === "Home") {
                nextIdx = 0;
              } else if (key === "End") {
                nextIdx = buttons.length - 1;
              }
              e.preventDefault();
              e.stopPropagation();
              buttons[nextIdx]?.focus();
            }}
          >
            {mobileTabs.map((tab) => {
              const active = activeMobilePane === tab.id;
              return (
                <button
                  key={tab.id}
                  id={`mobile-tab-${tab.id}`}
                  type="button"
                  role="tab"
                  aria-selected={active}
                  aria-controls={`mobile-panel-${tab.id}`}
                  tabIndex={active ? 0 : -1}
                  className={`mobile-tab-btn ${active ? "active" : ""}`}
                  onClick={() => setActiveMobilePane(tab.id)}
                >
                  <span>{tab.label}</span>
                  {tab.dot && (
                    <span className="mobile-tab-dot" aria-hidden="true" />
                  )}
                </button>
              );
            })}
          </nav>
        </>
      ) : (
        <DockWorkspace
          layout={layout}
          renderPane={renderPane}
          collapsedPanes={collapsedPanes}
          tabIndicators={{
            engine: engineRunning,
            gamelist: Boolean(filterSummary),
          }}
          onResize={handleResizeSplit}
          onEqualize={handleEqualizeSplit}
          onMovePane={handleMovePane}
          onSelectTab={handleSelectTab}
        />
      )}

      <CatalogDialog
        open={catalogOpen}
        onClose={() => setCatalogOpen(false)}
        databases={catalogDbs}
        openBases={openBases}
        onOpenDb={handleOpenDb}
      />

      <HeaderSearchDialog
        open={searchOpen}
        baseId={activeBaseId}
        currentFen={currentFen}
        onClose={() => setSearchOpen(false)}
        onSubmitHeader={handleHeaderSearch}
        onSubmitPosition={handlePositionSearch}
        onSubmitMaterial={handleMaterialSearch}
        onReset={handleResetFilter}
      />

      <GameHeadersDialog
        open={headersOpen}
        tags={gameTree.tags}
        onClose={() => setHeadersOpen(false)}
        onSaveTags={handleSaveTags}
      />

      <LoadPositionDialog
        open={loadOpen}
        currentFen={currentFen}
        onClose={() => setLoadOpen(false)}
        onLoadTree={(tree) => {
          ++gameLoadReqIdRef.current;
          cancelPendingGameStep();
          const targetNodeId = quizModeRef.current
            ? resolveQuizInitialNodeId(
                tree,
                tree.rootId,
                quizAutoStepFirstPlyRef.current
              )
            : tree.rootId;
          setGameEpoch((n) => n + 1);
          setGameTree(tree);
          setCurrentNodeId(targetNodeId);
          setTreeHistory(createTreeHistory());
          setSelectedGameNum(null);
          setSelectedGameIndex(null);
          setIsDirty(true);
          setSaveStatus(null);
          setQuizFeedback(null);
          quizHintRevealedAtNodeRef.current = null;
          if (quizModeRef.current) {
            const targetFen = tree.nodes[targetNodeId]?.fen;
            if (targetFen) {
              const turn = legalDestsForFen(targetFen).turnColor;
              setOrientation(turn);
              setQuizColor(turn);
            }
            setNotationCollapsed(true);
          }
          setEcoInfo({
            eco: tree.tags.ECO || "",
            name: tree.tags.Opening || "",
          });
        }}
      />
      {eboard.disconnectAlert && (
        <div
          className="eboard-toast"
          role="alert"
          aria-live="assertive"
        >
          <span className="eboard-dot error" aria-hidden="true" />
          <div className="eboard-toast-body">
            <strong>E-Board disconnected</strong>
            <span>{eboard.disconnectAlert}</span>
          </div>
          {eboard.wsSupported && eboard.reconnectEvoUrl && (
            <button
              type="button"
              className="btn btn-danger"
              onClick={() => void eboard.connect("ws", eboard.reconnectEvoUrl!)}
            >
              Reconnect Evo
            </button>
          )}
          <button
            type="button"
            className="btn btn-icon"
            aria-label="Dismiss disconnect alert"
            title="Dismiss"
            onClick={eboard.dismissDisconnectAlert}
          >
            ×
          </button>
        </div>
      )}
    </div>
  );
}
