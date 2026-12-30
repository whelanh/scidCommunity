import assert from "node:assert/strict";
import test from "node:test";
import {
  evalToChartValue,
  extractMainlineSeries,
  formatClockLabel,
  formatEvalLabel,
  parseCommentClock,
  parseCommentEval,
  parseCommentShapes,
  stripDisplayCommandTags,
} from "../src/chess/commentTags.ts";

test("parseCommentShapes parses [%cal] arrows and [%csl] squares with deduplication", () => {
  const comment =
    "Key idea [%cal Ge2e4, Rd7d5,Ge2e4,Ye1g1,Ba2b3] [%csl Ye4,Rc7,Ye4,Gb1,Bf8]";
  const shapes = parseCommentShapes(comment);
  assert.deepEqual(shapes, [
    { orig: "e2", dest: "e4", brush: "green" },
    { orig: "d7", dest: "d5", brush: "red" },
    { orig: "e1", dest: "g1", brush: "yellow" },
    { orig: "a2", dest: "b3", brush: "blue" },
    { orig: "e4", brush: "yellow" },
    { orig: "c7", brush: "red" },
    { orig: "b1", brush: "green" },
    { orig: "f8", brush: "blue" },
  ]);
});

test("parseCommentShapes skips malformed tokens and unclosed tags linearly", () => {
  assert.deepEqual(parseCommentShapes("[%cal Xe2e4,Ge9e4,short] [%csl Zc3,Gh9]"), []);
  assert.deepEqual(parseCommentShapes("Plain comment without tags"), []);
  assert.deepEqual(parseCommentShapes(undefined), []);
  // Performance guard against unclosed [%
  const evil = "[%cal ".repeat(20000);
  const t0 = performance.now();
  assert.deepEqual(parseCommentShapes(evil), []);
  assert.ok(performance.now() - t0 < 250, "took too long");
});

test("parseCommentEval handles pawn decimals and mate scores", () => {
  assert.deepEqual(parseCommentEval("[%eval 0.45]"), { cp: 45 });
  assert.deepEqual(parseCommentEval("[%eval -2.10]"), { cp: -210 });
  assert.deepEqual(parseCommentEval("[%eval +1.2]"), { cp: 120 });
  assert.deepEqual(parseCommentEval("[%eval #3]"), { mate: 3 });
  assert.deepEqual(parseCommentEval("[%eval #-2]"), { mate: -2 });
  assert.deepEqual(parseCommentEval("[%eval M4]"), { mate: 4 });
  assert.deepEqual(parseCommentEval("[%eval -M1]"), { mate: -1 });
  assert.deepEqual(parseCommentEval("İ [%eval 0.50]"), { cp: 50 });
  assert.equal(parseCommentEval("[%clk 0:05:00]"), null);
  assert.equal(parseCommentEval("[%eval bad]"), null);
});

test("parseCommentClock handles H:MM:SS, M:SS, seconds-only, and rejects out-of-range values", () => {
  assert.equal(parseCommentClock("[%clk 1:02:03]"), 3723);
  assert.equal(parseCommentClock("[%clk 0:05:12.5]"), 312.5);
  assert.equal(parseCommentClock("[%clk 4:30]"), 270);
  assert.equal(parseCommentClock("[%clk 45.5]"), 45.5);
  assert.equal(parseCommentClock("[%clk 0]"), 0);
  assert.equal(parseCommentClock("[%clk 1:99:99]"), null);
  assert.equal(parseCommentClock("[%clk 5:60]"), null);
  assert.equal(parseCommentClock("[%clk 1.5:30]"), null);
  assert.equal(parseCommentClock("[%clk 1e3]"), null);
  assert.equal(parseCommentClock("[%clk 0x10]"), null);
  assert.equal(parseCommentClock("[%clk +5]"), null);
  assert.equal(parseCommentClock("[%clk invalid]"), null);
  assert.equal(parseCommentClock("[%eval 0.5]"), null);
});

test("format helpers and evalToChartValue produce expected outputs", () => {
  assert.equal(formatEvalLabel({ cp: 125 }), "+1.25");
  assert.equal(formatEvalLabel({ cp: -50 }), "-0.50");
  assert.equal(formatEvalLabel({ cp: 0 }), "0.00");
  assert.equal(formatEvalLabel({ mate: 3 }), "#3");
  assert.equal(formatEvalLabel({ mate: -2 }), "#-2");
  assert.equal(formatEvalLabel(null), "—");

  assert.equal(formatClockLabel(3723), "1:02:03");
  assert.equal(formatClockLabel(312.9), "5:12");
  assert.equal(formatClockLabel(null), "—");

  assert.equal(evalToChartValue({ mate: 1 }), 1);
  assert.equal(evalToChartValue({ mate: -1 }), -1);
  assert.equal(evalToChartValue({ mate: 0 }, false), 1);
  assert.equal(evalToChartValue({ mate: 0 }, true), -1);
  assert.equal(evalToChartValue({ mate: 0 }), 0);
  assert.ok(evalToChartValue({ cp: 0 }) === 0);
  assert.ok(evalToChartValue({ cp: 300 }) > 0.5);
  assert.ok(evalToChartValue({ cp: -300 }) < -0.5);
});

test("extractMainlineSeries follows mainline children only", () => {
  const tree = {
    rootId: "root",
    tags: {},
    pgn: "",
    nodes: {
      root: { id: "root", parentId: null, ply: 0, san: "", uci: "", fen: "", nags: [], comment: "", children: ["m1"] },
      m1: { id: "m1", parentId: "root", ply: 1, san: "e4", uci: "e2e4", fen: "", nags: [], comment: "[%eval 0.30] [%clk 0:10:00]", children: ["m2", "v2"] },
      m2: { id: "m2", parentId: "m1", ply: 2, san: "e5", uci: "e7e5", fen: "", nags: [], comment: "[%eval 0.25] [%clk 0:09:45]", children: [] },
      v2: { id: "v2", parentId: "m1", ply: 2, san: "c5", uci: "c7c5", fen: "", nags: [], comment: "[%eval 0.40]", children: [] },
    },
  };
  const series = extractMainlineSeries(tree);
  assert.equal(series.hasEvals, true);
  assert.equal(series.hasClocks, true);
  assert.equal(series.maxClockSec, 600);
  assert.equal(series.points.length, 2);
  assert.equal(series.points[0].nodeId, "m1");
  assert.equal(series.points[1].nodeId, "m2");
  assert.deepEqual(series.points[1].eval, { cp: 25 });
  assert.equal(series.points[1].clkSec, 585);
});

test("stripDisplayCommandTags removes rendered command tags while preserving prose", () => {
  assert.equal(
    stripDisplayCommandTags("[%eval 0.30] [%clk 0:10:00] [%cal Ge2e4] [%csl Ye4]"),
    ""
  );
  assert.equal(
    stripDisplayCommandTags("Strong idea. [%eval +1.25] [%cal Ge2e4] Watch f7."),
    "Strong idea. Watch f7."
  );
  assert.equal(
    stripDisplayCommandTags("Good idea.\n\n[%clk 0:01:00]\nNext plan"),
    "Good idea.\n\nNext plan"
  );
  assert.equal(stripDisplayCommandTags("Plain text"), "Plain text");
  assert.equal(stripDisplayCommandTags(undefined), "");
});
