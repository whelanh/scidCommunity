import assert from "node:assert/strict";
import test from "node:test";
import {
  DEFAULT_EVAL_BUDGET_MS,
  RANDOM_HISTORY_LIMIT,
  classifyQuizMove,
  cpToWinPct,
  createQuizScore,
  firstReferenceChildId,
  gradeAlternativeMove,
  isReferenceMoveNodeId,
  makeNullMoveFen,
  moverWinLossPct,
  pickRandomGameIndex,
  quizFeedbackLedToneFor,
  quizPositionKey,
  recordQuizOutcome,
  resolveQuizInitialNodeId,
  resolveStepGameIndex,
  sanitizeEvalBudgetMs,
  summarizeQuizScore,
  upgradeQuizOutcome,
} from "../src/chess/quiz.ts";
import { playUciMove } from "../src/chess/tree.ts";

function makeSampleTree() {
  return {
    rootId: "root",
    nodes: {
      root: {
        id: "root",
        parentId: null,
        ply: 0,
        san: "",
        uci: "",
        fen: "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1",
        nags: [],
        comment: "",
        children: ["n1", "v1"],
      },
      n1: {
        id: "n1",
        parentId: "root",
        ply: 1,
        san: "e4",
        uci: "e2e4",
        fen: "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1",
        nags: [],
        comment: "",
        children: ["n2"],
      },
      v1: {
        id: "v1",
        parentId: "root",
        ply: 1,
        san: "d4",
        uci: "d2d4",
        fen: "rnbqkbnr/pppppppp/8/8/3P4/8/PPP1PPPP/RNBQKBNR b KQkq - 0 1",
        nags: [],
        comment: "",
        children: [],
      },
      n2: {
        id: "n2",
        parentId: "n1",
        ply: 2,
        san: "e5",
        uci: "e7e5",
        fen: "rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 0 2",
        nags: [],
        comment: "",
        children: [],
      },
    },
    tags: {},
    pgn: "1. e4 (1. d4) 1... e5 *",
  };
}

test("classifyQuizMove distinguishes mainline, hinted, sideline, off-mainline, and leaf nodes", () => {
  const tree = makeSampleTree();
  const rootChildren = tree.nodes.root.children;
  assert.equal(classifyQuizMove(rootChildren, "n1", false), "correct");
  assert.equal(classifyQuizMove(rootChildren, "n1", true), "hinted");
  assert.equal(classifyQuizMove(rootChildren, "v1", false), "sideline");
  assert.equal(classifyQuizMove(rootChildren, "v1", true), "sideline");
  assert.equal(classifyQuizMove(rootChildren, "local_new", false), "off-mainline");
  // End of line (no pre-move children) returns null
  assert.equal(classifyQuizMove([], "local_new", false), null);
});

test("classifyQuizMove ignores user-created local_* branches so end-of-line retries cannot fabricate hits", () => {
  // Playing Nf3 at the end of 1. e4 e5 creates local_* child; retrying it must still return null
  assert.equal(isReferenceMoveNodeId("n_1"), true);
  assert.equal(isReferenceMoveNodeId("pgn_3"), true);
  assert.equal(isReferenceMoveNodeId("local_1700000_abc12"), false);
  assert.equal(firstReferenceChildId(["local_1", "n_2"]), "n_2");
  assert.equal(firstReferenceChildId(["local_1"]), undefined);

  assert.equal(classifyQuizMove(["local_1"], "local_1", false), null);
  assert.equal(classifyQuizMove(["local_1"], "local_2", false), null);
  // Existing local branch alongside imported mainline still classifies local retry as off-mainline
  assert.equal(
    classifyQuizMove(["n_1", "local_1"], "local_1", false),
    "off-mainline"
  );
  assert.equal(classifyQuizMove(["n_1", "local_1"], "n_1", false), "correct");
});

test("classifyQuizMove paired with playUciMove recognizes castling across e1g1 and PGN e1h1", () => {
  const castleTree = {
    rootId: "root",
    nodes: {
      root: {
        id: "root",
        parentId: null,
        ply: 0,
        san: "",
        uci: "",
        fen: "r3k2r/pppppppp/8/8/8/8/PPPPPPPP/R3K2R w KQkq - 0 1",
        nags: [],
        comment: "",
        children: ["c1"],
      },
      c1: {
        id: "c1",
        parentId: "root",
        ply: 1,
        san: "O-O",
        uci: "e1h1",
        fen: "r3k2r/pppppppp/8/8/8/8/PPPPPPPP/R4RK1 b kq - 1 1",
        nags: [],
        comment: "",
        children: [],
      },
    },
    tags: {},
    pgn: "1. O-O *",
  };
  const preChildren = castleTree.nodes.root.children;
  const res = playUciMove(castleTree, "root", "e1g1");
  assert.ok(res);
  assert.equal(res.nextNodeId, "c1");
  assert.equal(classifyQuizMove(preChildren, res.nextNodeId, false), "correct");
});

test("recordQuizOutcome locks first attempt per position and summarizeQuizScore aggregates accurately", () => {
  let score = createQuizScore();
  assert.deepEqual(summarizeQuizScore(score), {
    correct: 0,
    strongAlt: 0,
    playableAlt: 0,
    hinted: 0,
    sideline: 0,
    offMainline: 0,
    attempts: 0,
    accuracyPct: null,
  });

  // First attempt miss at root, then taking back and finding mainline must NOT overwrite
  score = recordQuizOutcome(score, "root", "off-mainline");
  const afterRetry = recordQuizOutcome(score, "root", "correct");
  assert.equal(afterRetry, score);
  assert.equal(score.outcomesByNodeId["root"], "off-mainline");

  // Hint revealed at n2, then playing mainline stays hinted
  score = recordQuizOutcome(score, "n2", "hinted");
  score = recordQuizOutcome(score, "n2", "correct");
  assert.equal(score.outcomesByNodeId["n2"], "hinted");

  // Correct guess at n4, sideline at n6, correct at n8
  score = recordQuizOutcome(score, "n4", "correct");
  score = recordQuizOutcome(score, "n6", "sideline");
  score = recordQuizOutcome(score, "n8", "correct");

  assert.deepEqual(summarizeQuizScore(score), {
    correct: 2,
    strongAlt: 0,
    playableAlt: 0,
    hinted: 1,
    sideline: 1,
    offMainline: 1,
    attempts: 5,
    accuracyPct: 40,
  });
});

test("resolveQuizInitialNodeId steps 1 ply only for multi-ply root loads when enabled", () => {
  const multiPlyTree = makeSampleTree();
  assert.equal(
    resolveQuizInitialNodeId(multiPlyTree, "root", false),
    "root"
  );
  assert.equal(
    resolveQuizInitialNodeId(multiPlyTree, "root", true),
    "n1"
  );
  // Explicit non-root ply (e.g. from position search) is preserved
  assert.equal(
    resolveQuizInitialNodeId(multiPlyTree, "n2", true),
    "n2"
  );

  // Single-move drill (only 1 ply from root) must NOT step past the answer
  const singleMoveDrill = {
    rootId: "root",
    nodes: {
      root: {
        id: "root",
        parentId: null,
        ply: 0,
        san: "",
        uci: "",
        fen: "6k1/5ppp/8/8/8/8/5PPP/4R1K1 w - - 0 1",
        nags: [],
        comment: "",
        children: ["m1"],
      },
      m1: {
        id: "m1",
        parentId: "root",
        ply: 1,
        san: "Re8#",
        uci: "e1e8",
        fen: "4R1k1/5ppp/8/8/8/8/5PPP/6K1 b - - 1 1",
        nags: [],
        comment: "",
        children: [],
      },
    },
    tags: {},
    pgn: "1. Re8# *",
  };
  assert.equal(
    resolveQuizInitialNodeId(singleMoveDrill, "root", true),
    "root"
  );

  // Empty tree stays at root
  const emptyTree = {
    rootId: "root",
    nodes: {
      root: {
        id: "root",
        parentId: null,
        ply: 0,
        san: "",
        uci: "",
        fen: "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1",
        nags: [],
        comment: "",
        children: [],
      },
    },
    tags: {},
    pgn: "",
  };
  assert.equal(resolveQuizInitialNodeId(emptyTree, "root", true), "root");
});

test("quizFeedbackLedToneFor maps outcomes to Evo RGB confirmation tones", () => {
  assert.equal(quizFeedbackLedToneFor("correct"), "quiz-hit");
  assert.equal(quizFeedbackLedToneFor("strong-alt"), "quiz-hit");
  assert.equal(quizFeedbackLedToneFor("playable-alt"), "quiz-miss");
  assert.equal(quizFeedbackLedToneFor("sideline"), "quiz-miss");
  assert.equal(quizFeedbackLedToneFor("off-mainline"), "quiz-miss");
  assert.equal(quizFeedbackLedToneFor("hinted"), null);
});

test("sanitizeEvalBudgetMs clamps bounds and falls back to default", () => {
  assert.equal(sanitizeEvalBudgetMs(undefined), DEFAULT_EVAL_BUDGET_MS);
  assert.equal(sanitizeEvalBudgetMs(null), DEFAULT_EVAL_BUDGET_MS);
  assert.equal(sanitizeEvalBudgetMs(""), DEFAULT_EVAL_BUDGET_MS);
  assert.equal(sanitizeEvalBudgetMs("abc"), DEFAULT_EVAL_BUDGET_MS);
  assert.equal(sanitizeEvalBudgetMs(Number.NaN), DEFAULT_EVAL_BUDGET_MS);
  assert.equal(sanitizeEvalBudgetMs(10), 100);
  assert.equal(sanitizeEvalBudgetMs(99999), 5000);
  assert.equal(sanitizeEvalBudgetMs(750.4), 750);
  assert.equal(sanitizeEvalBudgetMs("1000"), 1000);
});

test("cpToWinPct, moverWinLossPct, and gradeAlternativeMove grade multi-solution moves", () => {
  assert.equal(cpToWinPct(0), 50);
  assert.ok(cpToWinPct(300) > 70 && cpToWinPct(300) < 80);
  assert.ok(cpToWinPct(-300) > 20 && cpToWinPct(-300) < 30);
  assert.equal(cpToWinPct(undefined, 3), 100);
  assert.equal(cpToWinPct(undefined, -3), 0);

  // Equal move for White loses ~0%
  assert.equal(moverWinLossPct({ scoreCp: 100 }, { scoreCp: 100 }, true), 0);
  // Stronger move than mainline yields negative loss
  assert.ok(moverWinLossPct({ scoreCp: 0 }, { scoreCp: 200 }, true) < 0);
  // Black moving: White going from -100 to +100 is a big loss for Black
  assert.ok(moverWinLossPct({ scoreCp: -100 }, { scoreCp: 100 }, false) > 15);
  // Black finding a stronger move: White going from 0 to -200 is negative loss for Black
  assert.ok(moverWinLossPct({ scoreCp: 0 }, { scoreCp: -200 }, false) < 0);
  // scoreMate === 0 in a post-move FEN means the mover just delivered checkmate (100% win)
  assert.equal(moverWinLossPct({ scoreMate: 0 }, { scoreMate: 0 }, false), 0);
  assert.equal(moverWinLossPct({ scoreMate: 0 }, { scoreMate: 0 }, true), 0);
  assert.equal(moverWinLossPct({ scoreMate: 0 }, { scoreCp: 0 }, false), 50);
  assert.equal(moverWinLossPct({ scoreMate: 0 }, { scoreCp: 0 }, true), 50);

  assert.equal(gradeAlternativeMove(-2), "strong-alt");
  assert.equal(gradeAlternativeMove(3), "strong-alt");
  assert.equal(gradeAlternativeMove(3.1), "playable-alt");
  assert.equal(gradeAlternativeMove(8), "playable-alt");
  assert.equal(gradeAlternativeMove(8.1), "off-mainline");
});

test("upgradeQuizOutcome upgrades only off-mainline and credits strong-alt in summary", () => {
  let score = createQuizScore();
  score = recordQuizOutcome(score, "n1", "off-mainline", 10);
  score = recordQuizOutcome(score, "n2", "off-mainline", 20);
  score = recordQuizOutcome(score, "n3", "sideline", 30);
  score = recordQuizOutcome(score, "n4", "correct", 40);

  // A retry with a different attemptId must NOT upgrade the first attempt
  assert.equal(upgradeQuizOutcome(score, "n1", "strong-alt", 99), score);
  // Upgrading off-mainline -> strong-alt and playable-alt works for owning attemptId
  score = upgradeQuizOutcome(score, "n1", "strong-alt", 10);
  score = upgradeQuizOutcome(score, "n2", "playable-alt", 20);
  // Non-off-mainline outcomes are untouched
  assert.equal(upgradeQuizOutcome(score, "n3", "strong-alt", 30), score);
  assert.equal(upgradeQuizOutcome(score, "n1", "playable-alt", 10), score);

  assert.deepEqual(summarizeQuizScore(score), {
    correct: 1,
    strongAlt: 1,
    playableAlt: 1,
    hinted: 0,
    sideline: 1,
    offMainline: 0,
    attempts: 4,
    accuracyPct: 50,
  });
});

test("makeNullMoveFen flips side to move, clears en passant, and rejects check or malformed FEN", () => {
  assert.equal(
    makeNullMoveFen("rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1"),
    "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 1 2"
  );
  assert.equal(
    makeNullMoveFen("rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"),
    "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR b KQkq - 1 1"
  );
  assert.equal(
    makeNullMoveFen("rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1", true),
    null
  );
  assert.equal(makeNullMoveFen("not a fen"), null);
  assert.equal(makeNullMoveFen("8/8/8/8/8/8/8/8 x - - 0 1"), null);
});

test("quizPositionKey scopes scores across DB games and custom epochs without collisions", () => {
  const g1 = quizPositionKey({ baseId: 5, gameNum: 1 }, 1, "root");
  const g2 = quizPositionKey({ baseId: 5, gameNum: 2 }, 2, "root");
  const g1Revisited = quizPositionKey({ baseId: 5, gameNum: 1 }, 3, "root");
  const custom1 = quizPositionKey({}, 4, "root");
  const custom2 = quizPositionKey({}, 5, "root");

  assert.notEqual(g1, g2);
  assert.equal(g1, g1Revisited);
  assert.notEqual(custom1, custom2);
  assert.notEqual(g1, custom1);
});

test("resolveStepGameIndex handles empty lists, initial selection, and list bounds", () => {
  assert.equal(resolveStepGameIndex(null, 0, 1), null);
  assert.equal(resolveStepGameIndex(null, 0, -1), null);
  assert.equal(resolveStepGameIndex(null, 221, 1), 0);
  assert.equal(resolveStepGameIndex(null, 221, -1), null);
  assert.equal(resolveStepGameIndex(0, 221, -1), null);
  assert.equal(resolveStepGameIndex(0, 221, 1), 1);
  assert.equal(resolveStepGameIndex(220, 221, 1), null);
  assert.equal(resolveStepGameIndex(220, 221, -1), 219);
});

test("pickRandomGameIndex avoids current game, shuffles without repeats, and scales to large DBs", () => {
  assert.equal(pickRandomGameIndex(0, null, undefined, () => 0.5), null);
  assert.equal(pickRandomGameIndex(1, null, undefined, () => 0.5), 0);
  assert.equal(pickRandomGameIndex(1, 0, undefined, () => 0.5), null);

  // Excludes currentIndex cleanly even at RNG boundaries (0, 1, NaN)
  assert.equal(pickRandomGameIndex(5, 0, undefined, () => 0), 1);
  assert.equal(pickRandomGameIndex(5, 4, undefined, () => 1), 3);
  assert.equal(pickRandomGameIndex(5, 2, undefined, () => Number.NaN), 0);

  // Small/medium list prefers unvisited indices until exhausted, then wraps cleanly
  const visited = new Set([0, 2]);
  assert.equal(pickRandomGameIndex(4, 1, visited, () => 0), 3);
  visited.add(1);
  visited.add(3);
  // All visited -> falls back to any index other than currentIndex (1)
  const wrapped = pickRandomGameIndex(4, 1, visited, () => 0.5);
  assert.notEqual(wrapped, 1);
  assert.ok(wrapped !== null && wrapped >= 0 && wrapped < 4);

  // Large DB (> RANDOM_HISTORY_LIMIT) uses O(1) math and never repeats currentIndex
  const bigTotal = RANDOM_HISTORY_LIMIT + 500_000;
  const bigPick = pickRandomGameIndex(bigTotal, 12345, visited, () => 0.999999);
  assert.ok(bigPick !== null && bigPick >= 0 && bigPick < bigTotal);
  assert.notEqual(bigPick, 12345);
});
