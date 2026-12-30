import assert from "node:assert/strict";
import test from "node:test";
import {
  createTreeHistory,
  pushHistory,
  reconcileSavedTree,
  redoHistory,
  undoHistory,
} from "../src/chess/history.ts";

function snap(id, isDirty = false) {
  return {
    nodeId: id,
    isDirty,
    tree: { rootId: "root", tags: {}, pgn: id, nodes: {} },
  };
}

test("push, undo, and redo round-trip snapshots cleanly", () => {
  let h = createTreeHistory();
  h = pushHistory(h, snap("s0", false));
  h = pushHistory(h, snap("s1", true));

  const u1 = undoHistory(h, snap("s2", true));
  assert.ok(u1);
  assert.equal(u1.snapshot.nodeId, "s1");
  assert.equal(u1.snapshot.isDirty, true);
  h = u1.history;

  const u2 = undoHistory(h, snap("s1", true));
  assert.ok(u2);
  assert.equal(u2.snapshot.nodeId, "s0");
  assert.equal(u2.snapshot.isDirty, false);
  h = u2.history;

  assert.equal(undoHistory(h, snap("s0", false)), null);

  const r1 = redoHistory(h, snap("s0", false));
  assert.ok(r1);
  assert.equal(r1.snapshot.nodeId, "s1");
  assert.equal(r1.snapshot.isDirty, true);
  h = r1.history;

  // Pushing a new edit clears the redo branch.
  h = pushHistory(h, snap("s1_branch"));
  assert.equal(redoHistory(h, snap("s1_branch_next")), null);
});

test("pushHistory coalesces consecutive edits with the same coalesceKey", () => {
  let h = createTreeHistory();
  h = pushHistory(h, snap("before"), "comment:n1");
  h = pushHistory(h, snap("mid1"), "comment:n1");
  h = pushHistory(h, snap("mid2"), "comment:n1");
  assert.equal(h.past.length, 1);

  // Different coalesce key pushes a new snapshot without undoing first.
  h = pushHistory(h, snap("before_n2"), "comment:n2");
  assert.equal(h.past.length, 2);

  const u2 = undoHistory(h, snap("after_n2"));
  assert.ok(u2);
  assert.equal(u2.snapshot.nodeId, "before_n2");

  const u1 = undoHistory(u2.history, snap("before_n2"));
  assert.ok(u1);
  assert.equal(u1.snapshot.nodeId, "before");
});

test("reconcileSavedTree marks only the saved tree clean across past and future", () => {
  const s0 = snap("t0", false);
  const s1 = snap("t1", true);
  const s2 = snap("t2", true);
  const h = { past: [s0, s1], future: [s2], lastCoalesceKey: null };
  const updated = reconcileSavedTree(h, s1.tree);
  assert.deepEqual(
    updated.past.map((s) => s.isDirty),
    [true, false]
  );
  assert.deepEqual(
    updated.future.map((s) => s.isDirty),
    [true]
  );
});

test("pushHistory enforces history limit", () => {
  let h = createTreeHistory();
  for (let i = 0; i < 5; i++) {
    h = pushHistory(h, snap(`s${i}`), null, 3);
  }
  assert.deepEqual(
    h.past.map((p) => p.nodeId),
    ["s2", "s3", "s4"]
  );
});
