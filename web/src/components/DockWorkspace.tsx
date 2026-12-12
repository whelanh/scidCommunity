import {
  Fragment,
  createContext,
  useCallback,
  useContext,
  useEffect,
  useRef,
  useState,
  type KeyboardEvent as ReactKeyboardEvent,
  type PointerEvent as ReactPointerEvent,
  type ReactNode,
} from "react";
import {
  PANE_LABELS,
  type DockNode,
  type DropZone,
  type PaneId,
  type SplitNode,
} from "../layout/dockLayout";

interface DragState {
  sourceId: PaneId;
  pointerId: number;
  startX: number;
  startY: number;
  x: number;
  y: number;
  active: boolean;
  target: { paneId: PaneId; zone: DropZone } | null;
}

interface DockDragContextValue {
  startPaneDrag: (
    paneId: PaneId,
    e: ReactPointerEvent<HTMLElement>
  ) => void;
  draggingPaneId: PaneId | null;
}

const DockDragContext = createContext<DockDragContextValue | null>(null);

export function PaneDragHandle({
  paneId,
  label,
}: {
  paneId: PaneId;
  label?: string;
}) {
  const ctx = useContext(DockDragContext);
  const paneName = label || PANE_LABELS[paneId];
  return (
    <button
      type="button"
      className="pane-drag-handle"
      aria-label={`Drag ${paneName} pane to relocate`}
      title={`Drag to relocate ${paneName} (drop on edge to split, center to swap)`}
      onPointerDown={(e) => ctx?.startPaneDrag(paneId, e)}
    >
      <span aria-hidden="true" className="pane-drag-dots">
        ⋮⋮
      </span>
    </button>
  );
}

function computeDropZone(
  rect: DOMRect,
  clientX: number,
  clientY: number
): DropZone {
  const rx = (clientX - rect.left) / Math.max(1, rect.width);
  const ry = (clientY - rect.top) / Math.max(1, rect.height);
  const edge = 0.27;

  const dLeft = rx;
  const dRight = 1 - rx;
  const dTop = ry;
  const dBottom = 1 - ry;
  const minDist = Math.min(dLeft, dRight, dTop, dBottom);

  if (minDist > edge) {
    return "center";
  }
  if (minDist === dLeft) return "left";
  if (minDist === dRight) return "right";
  if (minDist === dTop) return "top";
  return "bottom";
}

interface ResizeGutterProps {
  split: SplitNode;
  index: number;
  containerRef: React.RefObject<HTMLDivElement | null>;
  onResize: (
    splitId: string,
    index: number,
    nextPair: [number, number]
  ) => void;
  onEqualize: (splitId: string, index: number) => void;
}

function ResizeGutter({
  split,
  index,
  containerRef,
  onResize,
  onEqualize,
}: ResizeGutterProps) {
  const isRow = split.direction === "row";
  const dragRef = useRef<{
    pointerId: number;
    startPos: number;
    availablePx: number;
    initialA: number;
    initialB: number;
    minFrac: number;
  } | null>(null);

  const cleanupCursor = useCallback(() => {
    document.documentElement.classList.remove(
      "is-resizing-col",
      "is-resizing-row"
    );
  }, []);

  useEffect(() => cleanupCursor, [cleanupCursor]);

  const handlePointerDown = (e: ReactPointerEvent<HTMLDivElement>) => {
    if (e.pointerType === "mouse" && e.button !== 0) return;
    if (dragRef.current) return;
    const container = containerRef.current;
    if (!container) return;

    e.preventDefault();
    e.currentTarget.setPointerCapture(e.pointerId);

    const rect = container.getBoundingClientRect();
    const gutterCount = Math.max(0, split.children.length - 1);
    const totalPx = isRow ? rect.width : rect.height;
    const availablePx = Math.max(120, totalPx - gutterCount * 8);

    const minPx = isRow ? 140 : 88;
    const combined = split.sizes[index] + split.sizes[index + 1];
    const minFrac = Math.min(combined * 0.45, Math.max(0.08, minPx / availablePx));

    dragRef.current = {
      pointerId: e.pointerId,
      startPos: isRow ? e.clientX : e.clientY,
      availablePx,
      initialA: split.sizes[index],
      initialB: split.sizes[index + 1],
      minFrac,
    };

    document.documentElement.classList.add(
      isRow ? "is-resizing-col" : "is-resizing-row"
    );
  };

  const handlePointerMove = (e: ReactPointerEvent<HTMLDivElement>) => {
    const state = dragRef.current;
    if (!state || e.pointerId !== state.pointerId) return;
    const pos = isRow ? e.clientX : e.clientY;
    const deltaFrac = (pos - state.startPos) / state.availablePx;
    const combined = state.initialA + state.initialB;
    const nextA = Math.min(
      combined - state.minFrac,
      Math.max(state.minFrac, state.initialA + deltaFrac)
    );
    const nextB = combined - nextA;
    onResize(split.id, index, [nextA, nextB]);
  };

  const endResize = (e: ReactPointerEvent<HTMLDivElement>) => {
    if (!dragRef.current || e.pointerId !== dragRef.current.pointerId) return;
    dragRef.current = null;
    cleanupCursor();
  };

  const handleKeyDown = (e: ReactKeyboardEvent<HTMLDivElement>) => {
    const step = e.shiftKey ? 0.08 : 0.03;
    const combined = split.sizes[index] + split.sizes[index + 1];
    const minFrac = Math.min(combined * 0.45, 0.1);
    let delta = 0;

    if (isRow) {
      if (e.key === "ArrowLeft") delta = -step;
      else if (e.key === "ArrowRight") delta = step;
    } else {
      if (e.key === "ArrowUp") delta = -step;
      else if (e.key === "ArrowDown") delta = step;
    }

    if (delta !== 0) {
      e.preventDefault();
      e.stopPropagation();
      const nextA = Math.min(
        combined - minFrac,
        Math.max(minFrac, split.sizes[index] + delta)
      );
      onResize(split.id, index, [nextA, combined - nextA]);
    } else if (e.key === "Enter" || e.key === " ") {
      e.preventDefault();
      e.stopPropagation();
      onEqualize(split.id, index);
    }
  };

  const pct = Math.round(split.sizes[index] * 100);

  return (
    <div
      role="separator"
      tabIndex={0}
      aria-orientation={isRow ? "vertical" : "horizontal"}
      aria-label={
        isRow
          ? "Resize horizontal split (arrow keys, double-click or Enter to equalize)"
          : "Resize vertical split (arrow keys, double-click or Enter to equalize)"
      }
      aria-valuenow={pct}
      aria-valuemin={8}
      aria-valuemax={92}
      title="Drag to resize · Double-click to equalize"
      className={`dock-gutter ${isRow ? "dock-gutter-col" : "dock-gutter-row"}`}
      onPointerDown={handlePointerDown}
      onPointerMove={handlePointerMove}
      onPointerUp={endResize}
      onPointerCancel={endResize}
      onLostPointerCapture={endResize}
      onDoubleClick={() => onEqualize(split.id, index)}
      onKeyDown={handleKeyDown}
    />
  );
}

interface DockBranchProps {
  node: DockNode;
  renderPane: (id: PaneId) => ReactNode;
  collapsedPanes: ReadonlySet<PaneId>;
  dragState: DragState | null;
  onResize: (
    splitId: string,
    index: number,
    nextPair: [number, number]
  ) => void;
  onEqualize: (splitId: string, index: number) => void;
}

function DockBranch({
  node,
  renderPane,
  collapsedPanes,
  dragState,
  onResize,
  onEqualize,
}: DockBranchProps) {
  const splitRef = useRef<HTMLDivElement | null>(null);

  if (node.type === "leaf") {
    const isSource = Boolean(
      dragState?.active && dragState.sourceId === node.id
    );
    const dropZone =
      dragState?.active && dragState.target?.paneId === node.id
        ? dragState.target.zone
        : null;

    return (
      <div
        className={`dock-leaf ${isSource ? "is-drag-source" : ""}`}
        data-dock-pane={node.id}
      >
        {renderPane(node.id)}
        {dropZone && (
          <div
            className={`dock-drop-preview dock-drop-${dropZone}`}
            aria-hidden="true"
          >
            <span className="dock-drop-label">
              {dropZone === "center"
                ? `Swap with ${PANE_LABELS[node.id]}`
                : `Dock ${dropZone}`}
            </span>
          </div>
        )}
      </div>
    );
  }

  const isRow = node.direction === "row";

  return (
    <div
      ref={splitRef}
      className={`dock-split ${isRow ? "dock-split-row" : "dock-split-col"}`}
    >
      {node.children.map((child, idx) => {
        const isCollapsedLeaf =
          !isRow && child.type === "leaf" && collapsedPanes.has(child.id);
        const nextChild = node.children[idx + 1];
        const nextIsCollapsed =
          !isRow &&
          nextChild?.type === "leaf" &&
          collapsedPanes.has(nextChild.id);

        const flexStyle = isCollapsedLeaf
          ? { flex: "0 0 36px" }
          : { flex: `${node.sizes[idx]} 1 0%` };

        const childKey = child.type === "leaf" ? child.id : child.id;

        return (
          <Fragment key={childKey}>
            <div className="dock-slot" style={flexStyle}>
              <DockBranch
                node={child}
                renderPane={renderPane}
                collapsedPanes={collapsedPanes}
                dragState={dragState}
                onResize={onResize}
                onEqualize={onEqualize}
              />
            </div>
            {idx < node.children.length - 1 &&
              !(isCollapsedLeaf || nextIsCollapsed) && (
                <ResizeGutter
                  split={node}
                  index={idx}
                  containerRef={splitRef}
                  onResize={onResize}
                  onEqualize={onEqualize}
                />
              )}
          </Fragment>
        );
      })}
    </div>
  );
}

interface DockWorkspaceProps {
  layout: DockNode;
  renderPane: (id: PaneId) => ReactNode;
  collapsedPanes: ReadonlySet<PaneId>;
  onResize: (
    splitId: string,
    index: number,
    nextPair: [number, number]
  ) => void;
  onEqualize: (splitId: string, index: number) => void;
  onMovePane: (sourceId: PaneId, targetId: PaneId, zone: DropZone) => void;
}

export function DockWorkspace({
  layout,
  renderPane,
  collapsedPanes,
  onResize,
  onEqualize,
  onMovePane,
}: DockWorkspaceProps) {
  const rootRef = useRef<HTMLDivElement | null>(null);
  const [dragState, setDragState] = useState<DragState | null>(null);
  const dragRef = useRef<DragState | null>(null);
  dragRef.current = dragState;
  const [liveMessage, setLiveMessage] = useState("");

  const clearDrag = useCallback(() => {
    setDragState(null);
    document.documentElement.classList.remove("is-dock-dragging");
  }, []);

  useEffect(() => {
    return () => {
      document.documentElement.classList.remove("is-dock-dragging");
    };
  }, []);

  const hitTestTarget = useCallback(
    (
      sourceId: PaneId,
      clientX: number,
      clientY: number
    ): { paneId: PaneId; zone: DropZone } | null => {
      const container = rootRef.current;
      if (!container) return null;
      const leaves = container.querySelectorAll<HTMLElement>("[data-dock-pane]");
      for (const el of leaves) {
        const paneId = el.dataset.dockPane as PaneId | undefined;
        if (!paneId || paneId === sourceId) continue;
        const rect = el.getBoundingClientRect();
        if (
          clientX >= rect.left &&
          clientX <= rect.right &&
          clientY >= rect.top &&
          clientY <= rect.bottom
        ) {
          return {
            paneId,
            zone: computeDropZone(rect, clientX, clientY),
          };
        }
      }
      return null;
    },
    []
  );

  // Document-level pointer & Escape listeners while a pane drag is in progress
  useEffect(() => {
    if (!dragState) return;

    const onPointerMove = (e: PointerEvent) => {
      const cur = dragRef.current;
      if (!cur || e.pointerId !== cur.pointerId) return;

      const dx = e.clientX - cur.startX;
      const dy = e.clientY - cur.startY;
      const active = cur.active || Math.hypot(dx, dy) >= 5;

      if (active && !cur.active) {
        document.documentElement.classList.add("is-dock-dragging");
      }

      const target = active
        ? hitTestTarget(cur.sourceId, e.clientX, e.clientY)
        : null;

      setDragState({
        ...cur,
        x: e.clientX,
        y: e.clientY,
        active,
        target,
      });
    };

    const onPointerUp = (e: PointerEvent) => {
      const cur = dragRef.current;
      if (!cur || e.pointerId !== cur.pointerId) return;
      if (cur.active && cur.target) {
        onMovePane(cur.sourceId, cur.target.paneId, cur.target.zone);
        const verb =
          cur.target.zone === "center"
            ? `Swapped ${PANE_LABELS[cur.sourceId]} with ${PANE_LABELS[cur.target.paneId]}`
            : `Moved ${PANE_LABELS[cur.sourceId]} to ${cur.target.zone} of ${PANE_LABELS[cur.target.paneId]}`;
        setLiveMessage(verb);
      }
      clearDrag();
    };

    const onPointerCancel = (e: PointerEvent) => {
      const cur = dragRef.current;
      if (!cur || e.pointerId !== cur.pointerId) return;
      clearDrag();
    };

    const onKeyDown = (e: KeyboardEvent) => {
      if (e.key === "Escape") {
        e.preventDefault();
        setLiveMessage("Pane move cancelled");
        clearDrag();
      }
    };

    window.addEventListener("pointermove", onPointerMove);
    window.addEventListener("pointerup", onPointerUp);
    window.addEventListener("pointercancel", onPointerCancel);
    window.addEventListener("keydown", onKeyDown);
    return () => {
      window.removeEventListener("pointermove", onPointerMove);
      window.removeEventListener("pointerup", onPointerUp);
      window.removeEventListener("pointercancel", onPointerCancel);
      window.removeEventListener("keydown", onKeyDown);
    };
  }, [Boolean(dragState), hitTestTarget, onMovePane, clearDrag]);

  const startPaneDrag = useCallback(
    (paneId: PaneId, e: ReactPointerEvent<HTMLElement>) => {
      if (e.pointerType === "mouse" && e.button !== 0) return;
      if (dragRef.current) return;
      e.preventDefault();
      try {
        e.currentTarget.setPointerCapture(e.pointerId);
      } catch {
        // fallback cleanly to window listeners
      }
      setDragState({
        sourceId: paneId,
        pointerId: e.pointerId,
        startX: e.clientX,
        startY: e.clientY,
        x: e.clientX,
        y: e.clientY,
        active: false,
        target: null,
      });
    },
    []
  );

  return (
    <DockDragContext.Provider
      value={{
        startPaneDrag,
        draggingPaneId: dragState?.active ? dragState.sourceId : null,
      }}
    >
      <main
        ref={rootRef}
        className="dock-workspace"
        aria-label="Resizable Chess Workbench"
      >
        <DockBranch
          node={layout}
          renderPane={renderPane}
          collapsedPanes={collapsedPanes}
          dragState={dragState}
          onResize={onResize}
          onEqualize={onEqualize}
        />

        {dragState?.active && (
          <div
            className="dock-drag-ghost"
            style={{
              transform: `translate(${Math.round(dragState.x + 14)}px, ${Math.round(dragState.y + 14)}px)`,
            }}
            aria-hidden="true"
          >
            <strong>{PANE_LABELS[dragState.sourceId]}</strong>
            <span>
              {dragState.target
                ? dragState.target.zone === "center"
                  ? `Swap with ${PANE_LABELS[dragState.target.paneId]}`
                  : `Dock ${dragState.target.zone} of ${PANE_LABELS[dragState.target.paneId]}`
                : "Drop on pane edge or center · Esc to cancel"}
            </span>
          </div>
        )}

        <div className="sr-only" aria-live="polite" aria-atomic="true">
          {liveMessage}
        </div>
      </main>
    </DockDragContext.Provider>
  );
}
