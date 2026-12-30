import assert from "node:assert/strict";
import test from "node:test";
import {
  createTreeHistory,
  pushHistory,
  redoHistory,
  undoHistory,
} from "../src/chess/history.ts";

function snap(id) {
  return {
    nodeId: id,
    tree: { rootId: "root", tags: {}, pgn: id, nodes: {} },
  };
}

test("push, undo, and redo round-trip snapshots cleanly", () => {
  let h = createTreeHistory();
  h = pushHistory(h, snap("s0"));
  h = pushHistory(h, snap("s1"));

  const u1 = undoHistory(h, snap("s2"));
  assert.ok(u1);
  assert.equal(u1.snapshot.nodeId, "s1");
  h = u1.history;

  const u2 = undoHistory(h, snap("s1"));
  assert.ok(u2);
  assert.equal(u2.snapshot.nodeId, "s0");
  h = u2.history;

  assert.equal(undoHistory(h, snap("s0")), null);

  const r1 = redoHistory(h, snap("s0"));
  assert.ok(r1);
  assert.equal(r1.snapshot.nodeId, "s1");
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

  const u = undoHistory(h, snap("final"));
  assert.ok(u);
  assert.equal(u.snapshot.nodeId, "before");

  // Different coalesce key pushes a new snapshot.
  h = pushHistory(u.history, snap("before"), "comment:n2");
  assert.equal(h.past.length, 1);
  h = pushHistory(h, snap("after_n2"), null);
  assert.equal(h.past.length, 2);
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
