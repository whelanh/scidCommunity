import assert from "node:assert/strict";
import fs from "node:fs";
import path from "node:path";
import test from "node:test";
import { fileURLToPath } from "node:url";
import {
  classifyMoveAnnotations,
  hasHumanComment,
  isForwardStep,
  qualityCueForNags,
} from "../src/chess/annotationCues.ts";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const repoRoot = path.resolve(__dirname, "..", "..");

test("qualityCueForNags maps all six move-quality glyphs", () => {
  const cases = [
    ["!!", "cue_brilliant"],
    ["!", "cue_good"],
    ["!?", "cue_interesting"],
    ["?!", "cue_dubious"],
    ["?", "cue_mistake"],
    ["??", "cue_blunder"],
  ];
  for (const [nag, want] of cases) {
    assert.equal(qualityCueForNags([nag]), want, `glyph ${nag}`);
  }
});

test("qualityCueForNags accepts $N and bare numeric NAG codes", () => {
  assert.equal(qualityCueForNags(["$4"]), "cue_blunder");
  assert.equal(qualityCueForNags(["3"]), "cue_brilliant");
  assert.equal(qualityCueForNags(["$1"]), "cue_good");
  assert.equal(qualityCueForNags(["5"]), "cue_interesting");
  assert.equal(qualityCueForNags(["$6"]), "cue_dubious");
  assert.equal(qualityCueForNags(["2"]), "cue_mistake");
});

test("qualityCueForNags ignores non-move NAGs and picks first move-quality mark", () => {
  assert.equal(qualityCueForNags(["+-", "$18"]), null);
  assert.equal(qualityCueForNags(["0"]), null);
  assert.equal(qualityCueForNags([]), null);
  assert.equal(qualityCueForNags(undefined), null);
  assert.equal(qualityCueForNags(["$18", "?!", "!"]), "cue_dubious");
});

test("hasHumanComment ignores data-only [%...] tags and whitespace", () => {
  assert.equal(hasHumanComment("Better was Nf3."), true);
  assert.equal(hasHumanComment("[%clk 0:05:12]"), false);
  assert.equal(hasHumanComment("[%eval 0.31] [%cal Ge2e4]"), false);
  assert.equal(hasHumanComment("[%eval -2.10] The losing move."), true);
  assert.equal(hasHumanComment("  \n\t "), false);
  assert.equal(hasHumanComment(""), false);
  assert.equal(hasHumanComment(undefined), false);
});

test("classifyMoveAnnotations orders quality cue before comment cue", () => {
  assert.deepEqual(classifyMoveAnnotations(["??"], "Loses the queen."), {
    qualityCue: "cue_blunder",
    hasComment: true,
    cues: ["cue_blunder", "cue_comment"],
  });
  assert.deepEqual(classifyMoveAnnotations([], "[%clk 0:01:00] Drops a pawn."), {
    qualityCue: null,
    hasComment: true,
    cues: ["cue_comment"],
  });
  assert.deepEqual(classifyMoveAnnotations(["+-"], "[%eval 1.25]"), {
    qualityCue: null,
    hasComment: false,
    cues: [],
  });
});

test("isForwardStep only triggers on single-ply forward navigation within the same game", () => {
  assert.equal(
    isForwardStep(1, "root", 1, { id: "n_1", parentId: "root" }),
    true
  );
  assert.equal(
    isForwardStep(1, "n_1", 1, { id: "n_2", parentId: "n_1" }),
    true
  );
  // Stepping backward
  assert.equal(
    isForwardStep(1, "n_2", 1, { id: "n_1", parentId: "root" }),
    false
  );
  // Switching sibling variation (same parent, not child of previous node)
  assert.equal(
    isForwardStep(1, "n_2", 1, { id: "n_2b", parentId: "n_1" }),
    false
  );
  // Arbitrary jump forward by more than 1 ply
  assert.equal(
    isForwardStep(1, "root", 1, { id: "n_5", parentId: "n_4" }),
    false
  );
  // Game load / reset changes epoch
  assert.equal(
    isForwardStep(1, "root", 2, { id: "n_1", parentId: "root" }),
    false
  );
  // Same node (e.g. editing a comment on the current move)
  assert.equal(
    isForwardStep(1, "n_1", 1, { id: "n_1", parentId: "root" }),
    false
  );
});

test("all seven desktop CC0 cue WAV files exist and have valid RIFF/WAVE headers", () => {
  const names = [
    "cue_brilliant",
    "cue_good",
    "cue_interesting",
    "cue_dubious",
    "cue_mistake",
    "cue_blunder",
    "cue_comment",
  ];
  for (const name of names) {
    const wavPath = path.join(repoRoot, "sounds", `${name}.wav`);
    const buf = fs.readFileSync(wavPath);
    assert.equal(buf.subarray(0, 4).toString("ascii"), "RIFF", `${name}.wav RIFF`);
    assert.equal(buf.subarray(8, 12).toString("ascii"), "WAVE", `${name}.wav WAVE`);
  }
});

test("hasHumanComment stays linear on runs of unclosed [% (no rescans)", () => {
  // Quadratic before the fix: about 2 s for 80,000 characters.
  const comment = "[%".repeat(40000);
  const start = performance.now();
  assert.equal(hasHumanComment(comment), true);
  assert.ok(performance.now() - start < 250, "took too long");
  assert.equal(hasHumanComment("[%clk 0:01:00] [%cal Ge2e4]"), false);
  assert.equal(hasHumanComment("[%eval 0.3] [% unclosed"), true);
});

test("hasHumanComment consumes a command through its first ] even if it holds [", () => {
  // Desktop's regsub {\[%[^\]]*\]} removes all of "[%foo [bar]".
  assert.equal(hasHumanComment("[%foo [bar]"), false);
  assert.equal(hasHumanComment("[%foo [bar] text"), true);
  assert.equal(hasHumanComment("a [%clk 1] b [%eval 2]"), true);
  assert.equal(hasHumanComment("[%a][%b] [%c]"), false);
});
