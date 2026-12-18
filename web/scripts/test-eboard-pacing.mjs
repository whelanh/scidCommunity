import assert from "node:assert/strict";
import test from "node:test";
import { classifyMoveAnnotations } from "../src/chess/annotationCues.ts";
import {
  buildEvoLedCommands,
  buildEvoLedTargetMap,
  encodeEvoLedIndex,
  EVO_LED_ANNOTATION_BAD,
  EVO_LED_ANNOTATION_COMMENT,
  EVO_LED_ANNOTATION_GOOD,
  EVO_LED_ANNOTATION_MIXED,
  EVO_LED_GUIDE_FROM,
  EVO_LED_GUIDE_TO,
  EVO_LED_QUIZ_HIT,
  EVO_LED_QUIZ_MISS,
} from "../src/eboard/chessnutEvo.ts";
import {
  ANNOTATION_CORNER_SQUARES,
  annotationLedSquares,
  annotationLedToneFor,
  parseAnnotationLedMode,
  resolveDestinationSquare,
  sanitizeGuideDelayMs,
} from "../src/eboard/studyPacing.ts";

const rgb = (c) => `${c[0]} ${c[1]} ${c[2]}`;

test("parseAnnotationLedMode accepts valid modes and defaults unknown values to off", () => {
  assert.equal(parseAnnotationLedMode("off"), "off");
  assert.equal(parseAnnotationLedMode("corners"), "corners");
  assert.equal(parseAnnotationLedMode("destination"), "destination");
  assert.equal(parseAnnotationLedMode("invalid"), "off");
  assert.equal(parseAnnotationLedMode(undefined), "off");
});

test("sanitizeGuideDelayMs clamps, rounds, and rejects invalid inputs", () => {
  assert.equal(sanitizeGuideDelayMs(0), 0);
  assert.equal(sanitizeGuideDelayMs(-500), 0);
  assert.equal(sanitizeGuideDelayMs(Number.NaN), 0);
  assert.equal(sanitizeGuideDelayMs("2000"), 0);
  assert.equal(sanitizeGuideDelayMs(1999.6), 2000);
  assert.equal(sanitizeGuideDelayMs(5000), 5000);
  assert.equal(sanitizeGuideDelayMs(60_000), 15_000);
});

test("annotationLedToneFor maps NAG families and comment-only notes", () => {
  assert.equal(
    annotationLedToneFor(classifyMoveAnnotations(["!!"], "")),
    "annotation-good"
  );
  assert.equal(
    annotationLedToneFor(classifyMoveAnnotations(["!"], "Strong move")),
    "annotation-good"
  );
  assert.equal(
    annotationLedToneFor(classifyMoveAnnotations(["!?"], "")),
    "annotation-mixed"
  );
  assert.equal(
    annotationLedToneFor(classifyMoveAnnotations(["?!"], "")),
    "annotation-mixed"
  );
  assert.equal(
    annotationLedToneFor(classifyMoveAnnotations(["?"], "")),
    "annotation-bad"
  );
  assert.equal(
    annotationLedToneFor(classifyMoveAnnotations(["??"], "Drops rook")),
    "annotation-bad"
  );
  assert.equal(
    annotationLedToneFor(classifyMoveAnnotations([], "Key thematic break.")),
    "annotation-comment"
  );
  assert.equal(
    annotationLedToneFor(classifyMoveAnnotations(["+-"], "[%clk 0:04:00]")),
    null
  );
});

test("annotationLedSquares resolves off, corners, destination, and null-move fallback", () => {
  assert.deepEqual(annotationLedSquares("off", "e2e4"), []);
  assert.deepEqual(annotationLedSquares("corners", "e2e4"), [
    ...ANNOTATION_CORNER_SQUARES,
  ]);
  assert.deepEqual(annotationLedSquares("destination", "e2e4"), ["e4"]);
  assert.deepEqual(annotationLedSquares("destination", "e1g1"), ["g1"]);
  // PGN-imported castling encoded as king-to-rook (e1h1 / e1a1 / e8h8 / e8a8)
  const whiteCastleFen =
    "r3k2r/pppppppp/8/8/8/8/PPPPPPPP/R3K2R w KQkq - 0 1";
  const blackCastleFen =
    "r3k2r/pppppppp/8/8/8/8/PPPPPPPP/R3K2R b KQkq - 0 1";
  assert.deepEqual(
    annotationLedSquares("destination", "e1h1", whiteCastleFen),
    ["g1"]
  );
  assert.deepEqual(
    annotationLedSquares("destination", "e1a1", whiteCastleFen),
    ["c1"]
  );
  assert.deepEqual(
    annotationLedSquares("destination", "e8h8", blackCastleFen),
    ["g8"]
  );
  assert.deepEqual(
    annotationLedSquares("destination", "e8a8", blackCastleFen),
    ["c8"]
  );
  assert.deepEqual(annotationLedSquares("destination", "e7e8q"), ["e8"]);
  assert.deepEqual(annotationLedSquares("destination", "0000"), [
    ...ANNOTATION_CORNER_SQUARES,
  ]);
  assert.deepEqual(annotationLedSquares("destination", ""), [
    ...ANNOTATION_CORNER_SQUARES,
  ]);
});

test("Evo staged guide-from lights origin in sky blue and stage 2 adds only destination", () => {
  const stage1 = buildEvoLedTargetMap(["e2"], false, "guide-from");
  const e2Idx = encodeEvoLedIndex("e2", false);
  const e4Idx = encodeEvoLedIndex("e4", false);
  assert.equal(stage1.size, 1);
  assert.equal(stage1.get(e2Idx), rgb(EVO_LED_GUIDE_FROM));

  const stage2 = buildEvoLedTargetMap(["e2", "e4"], false, "guide");
  assert.equal(stage2.get(e2Idx), rgb(EVO_LED_GUIDE_FROM));
  assert.equal(stage2.get(e4Idx), rgb(EVO_LED_GUIDE_TO));

  const deltaCmds = buildEvoLedCommands(stage1, stage2);
  assert.deepEqual(deltaCmds, [`led ${e4Idx} true ${rgb(EVO_LED_GUIDE_TO)}`]);
});

test("Evo annotation tones map to distinct RGB colors and honor flipped orientation", () => {
  const commentMap = buildEvoLedTargetMap(
    ANNOTATION_CORNER_SQUARES,
    false,
    "annotation-comment"
  );
  assert.equal(commentMap.size, 4);
  for (const sq of ANNOTATION_CORNER_SQUARES) {
    assert.equal(
      commentMap.get(encodeEvoLedIndex(sq, false)),
      rgb(EVO_LED_ANNOTATION_COMMENT)
    );
  }

  const goodMap = buildEvoLedTargetMap(["f5"], true, "annotation-good");
  assert.equal(
    goodMap.get(encodeEvoLedIndex("f5", true)),
    rgb(EVO_LED_ANNOTATION_GOOD)
  );

  const mixedMap = buildEvoLedTargetMap(["d4"], false, "annotation-mixed");
  assert.equal(
    mixedMap.get(encodeEvoLedIndex("d4", false)),
    rgb(EVO_LED_ANNOTATION_MIXED)
  );

  const badMap = buildEvoLedTargetMap(["h2"], false, "annotation-bad");
  assert.equal(
    badMap.get(encodeEvoLedIndex("h2", false)),
    rgb(EVO_LED_ANNOTATION_BAD)
  );
});

test("Evo quiz confirmation tones map to green on hit and amber on miss", () => {
  const hitMap = buildEvoLedTargetMap(["f3"], false, "quiz-hit");
  assert.equal(
    hitMap.get(encodeEvoLedIndex("f3", false)),
    rgb(EVO_LED_QUIZ_HIT)
  );

  const missMap = buildEvoLedTargetMap(["c4"], true, "quiz-miss");
  assert.equal(
    missMap.get(encodeEvoLedIndex("c4", true)),
    rgb(EVO_LED_QUIZ_MISS)
  );

  assert.equal(resolveDestinationSquare("0000"), null);
  assert.equal(
    resolveDestinationSquare(
      "e1h1",
      "r3k2r/pppppppp/8/8/8/8/PPPPPPPP/R3K2R w KQkq - 0 1"
    ),
    "g1"
  );
});
