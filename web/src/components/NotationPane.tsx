import { useEffect, useMemo, useRef, useState } from "react";
import type { OpenBase } from "../api/types";
import {
  QUICK_EVAL_NAGS,
  QUICK_MOVE_NAGS,
  canPromoteVariation,
  type GameTree,
  type TreeMoveNode,
} from "../chess/tree";
import { PaneDragHandle } from "./DockWorkspace";

interface NotationPaneProps {
  tree: GameTree;
  currentNodeId: string;
  isDirty: boolean;
  openBases: OpenBase[];
  activeBaseId: number | null;
  saveStatus: { kind: "ok" | "error"; text: string } | null;
  saving: boolean;
  onSelectNode: (id: string) => void;
  onCommentChange: (nodeId: string, comment: string) => void;
  onToggleNag: (nodeId: string, glyph: string) => void;
  onPromoteVariation: (nodeId: string) => void;
  onDeleteFromNode: (nodeId: string) => void;
  onTruncateAfterNode: (nodeId: string) => void;
  onOpenHeadersDialog: () => void;
  onSaveGame: (targetBaseId: number, replaceExisting: boolean) => Promise<void>;
  collapsed?: boolean;
  onToggleCollapse?: () => void;
  quizMode?: boolean;
}

function renderMoveNumber(ply: number, forceBlackDots: boolean): string | null {
  if (ply <= 0) return null;
  const fullMove = Math.floor((ply + 1) / 2);
  const isWhite = ply % 2 === 1;
  if (isWhite) return `${fullMove}.`;
  if (forceBlackDots) return `${fullMove}...`;
  return null;
}

export function NotationPane({
  tree,
  currentNodeId,
  isDirty,
  openBases,
  activeBaseId,
  saveStatus,
  saving,
  onSelectNode,
  onCommentChange,
  onToggleNag,
  onPromoteVariation,
  onDeleteFromNode,
  onTruncateAfterNode,
  onOpenHeadersDialog,
  onSaveGame,
  collapsed = false,
  onToggleCollapse,
  quizMode = false,
}: NotationPaneProps) {
  const activeRef = useRef<HTMLButtonElement | null>(null);
  const [editorOpen, setEditorOpen] = useState(false);

  const writableBases = useMemo(
    () => openBases.filter((b) => !b.readOnly),
    [openBases]
  );

  const [selectedSaveBaseId, setSelectedSaveBaseId] = useState<number | null>(null);

  const effectiveSaveBaseId = useMemo(() => {
    if (
      selectedSaveBaseId !== null &&
      writableBases.some((b) => b.baseId === selectedSaveBaseId)
    ) {
      return selectedSaveBaseId;
    }
    if (
      tree.baseId !== undefined &&
      writableBases.some((b) => b.baseId === tree.baseId)
    ) {
      return tree.baseId;
    }
    if (
      activeBaseId !== null &&
      writableBases.some((b) => b.baseId === activeBaseId)
    ) {
      return activeBaseId;
    }
    return writableBases[0]?.baseId ?? null;
  }, [selectedSaveBaseId, writableBases, tree.baseId, activeBaseId]);

  useEffect(() => {
    activeRef.current?.scrollIntoView({ block: "nearest", inline: "nearest" });
  }, [currentNodeId]);

  const root = tree.nodes[tree.rootId];
  const currentNode = tree.nodes[currentNodeId] ?? root;
  const isAtRoot = currentNodeId === tree.rootId;
  const tags = tree.tags;
  const hasGame = Boolean(tags.White || tags.Black || tree.gameNum);
  const canPromote = canPromoteVariation(tree, currentNodeId);
  const hasChildren = (currentNode?.children.length ?? 0) > 0;
  const canReplaceExisting =
    Boolean(tree.gameNum) &&
    effectiveSaveBaseId !== null &&
    tree.baseId === effectiveSaveBaseId;

  function renderLine(startId: string, isVariation: boolean): React.ReactNode[] {
    const items: React.ReactNode[] = [];
    let curId: string | undefined = startId;
    let forceDots = true;

    while (curId) {
      const node: TreeMoveNode | undefined = tree.nodes[curId];
      if (!node) break;
      const parent = node.parentId ? tree.nodes[node.parentId] : null;
      const numLabel = renderMoveNumber(node.ply, forceDots);
      const isActive = node.id === currentNodeId;

      items.push(
        <span key={node.id}>
          {node.preComment && (
            <span className="move-comment">{node.preComment}</span>
          )}
          {numLabel && <span className="move-num">{numLabel}</span>}
          <button
            ref={isActive ? activeRef : undefined}
            type="button"
            className={`move-btn ${isActive ? "active" : ""} ${node.isLocal ? "local" : ""}`}
            onClick={() => onSelectNode(node.id)}
          >
            {node.san}
          </button>
          {node.nags.length > 0 && (
            <span className="nag-badge">{node.nags.join("")}</span>
          )}
          {node.comment && <span className="move-comment">{node.comment}</span>}
        </span>
      );

      // Render sibling variations right after the mainline move they branch from
      if (parent && parent.children[0] === node.id && parent.children.length > 1) {
        for (let i = 1; i < parent.children.length; i++) {
          const varStartId = parent.children[i];
          items.push(
            <span key={`var_${varStartId}`} className="variation-block">
              ({renderLine(varStartId, true)})
            </span>
          );
        }
        forceDots = true;
      } else {
        forceDots = Boolean(node.comment);
      }

      curId = node.children[0];
      if (isVariation && !curId) break;
    }

    return items;
  }

  return (
    <section
      className="pane pane-contained notation-pane"
      aria-label="Game Notation"
    >
      <div className="pane-header">
        <div className="pane-title-group">
          <PaneDragHandle paneId="notation" />
          {onToggleCollapse && (
            <button
              type="button"
              className="btn btn-icon"
              onClick={onToggleCollapse}
              title={collapsed ? "Reveal Notation" : "Hide / Collapse Notation"}
              aria-label={collapsed ? "Reveal Notation" : "Hide Notation"}
            >
              {collapsed ? "▲" : "▼"}
            </button>
          )}
          <span className="pane-title">
            Notation {tree.gameNum ? `· Game #${tree.gameNum}` : ""}
          </span>
          {quizMode && collapsed && (
            <span className="badge" title="Solution hidden while Quiz mode is active">
              Hidden (Quiz)
            </span>
          )}
          {isDirty && (
            <span className="badge badge-dirty" title="Unsaved edits">
              • Unsaved
            </span>
          )}
        </div>
        <div className="engine-controls">
          {!collapsed && tags.Result && <span className="badge num">{tags.Result}</span>}
          {onToggleCollapse && (
            <button
              type="button"
              className="btn"
              style={{ padding: "2px 7px", fontSize: 11.5 }}
              onClick={onToggleCollapse}
              title={collapsed ? "Reveal solution and notation" : "Hide solution and notation"}
            >
              {collapsed ? "Reveal" : "Hide"}
            </button>
          )}
          {!collapsed && (
            <button
              type="button"
              className={`btn ${editorOpen ? "btn-active" : ""}`}
              style={{ padding: "2px 7px", fontSize: 11.5 }}
              onClick={() => setEditorOpen((v) => !v)}
              title="Toggle move annotations, variation editor, and database save controls"
            >
              {editorOpen ? "Hide Edit" : "Edit / Save"}
            </button>
          )}
        </div>
      </div>

      {!collapsed && (
        <>
          {hasGame && (
        <div className="game-banner">
          <strong>{tags.White || "?"}</strong>
          {tags.WhiteElo ? ` (${tags.WhiteElo})` : ""} vs{" "}
          <strong>{tags.Black || "?"}</strong>
          {tags.BlackElo ? ` (${tags.BlackElo})` : ""}
          {" · "}
          <span>
            {[tags.Event, tags.Site, tags.Date].filter(Boolean).join(", ")}
          </span>
        </div>
      )}

      <div className="notation-scroll">
        {root?.comment && <div className="move-comment">{root.comment}</div>}
        {root && root.children.length > 0 ? (
          <>
            {renderLine(root.children[0], false)}
            {root.children.slice(1).map((cid) => (
              <span key={`rootvar_${cid}`} className="variation-block">
                ({renderLine(cid, true)})
              </span>
            ))}
          </>
        ) : (
          <div className="empty-state">
            No moves yet. Select a game below, drag pieces on the board, or
            click a move in the Opening Tree / Book.
          </div>
        )}
      </div>

      {(editorOpen || isDirty) && (
        <div className="notation-editor">
          {editorOpen && (
            <>
              <div className="editor-row">
                <button
                  type="button"
                  className="btn"
                  style={{ fontSize: 11.5, padding: "2px 7px" }}
                  onClick={onOpenHeadersDialog}
                >
                  Tags
                </button>
                <button
                  type="button"
                  className="btn"
                  style={{ fontSize: 11.5, padding: "2px 7px" }}
                  disabled={!canPromote}
                  onClick={() => onPromoteVariation(currentNodeId)}
                  title="Promote current variation to mainline"
                >
                  ↑ Promote
                </button>
                <button
                  type="button"
                  className="btn"
                  style={{ fontSize: 11.5, padding: "2px 7px" }}
                  disabled={!hasChildren}
                  onClick={() => onTruncateAfterNode(currentNodeId)}
                  title="Delete all moves after the current position"
                >
                  Truncate After
                </button>
                <button
                  type="button"
                  className="btn"
                  style={{ fontSize: 11.5, padding: "2px 7px" }}
                  disabled={isAtRoot}
                  onClick={() => onDeleteFromNode(currentNodeId)}
                  title="Delete current move and its continuation"
                >
                  Delete Move
                </button>
              </div>

              {!isAtRoot && (
                <div className="nag-strip" aria-label="Move annotations">
                  {QUICK_MOVE_NAGS.map((g) => (
                    <button
                      key={g}
                      type="button"
                      className={`nag-chip ${currentNode?.nags.includes(g) ? "active" : ""}`}
                      onClick={() => onToggleNag(currentNodeId, g)}
                    >
                      {g}
                    </button>
                  ))}
                  <span className="nag-sep" aria-hidden="true" />
                  {QUICK_EVAL_NAGS.map((g) => (
                    <button
                      key={g}
                      type="button"
                      className={`nag-chip ${currentNode?.nags.includes(g) ? "active" : ""}`}
                      onClick={() => onToggleNag(currentNodeId, g)}
                    >
                      {g}
                    </button>
                  ))}
                </div>
              )}

              <div className="editor-comment-row">
                <input
                  type="text"
                  className="editor-comment-input"
                  aria-label={
                    isAtRoot
                      ? "Game intro comment"
                      : `Comment for ${currentNode?.san ?? "move"}`
                  }
                  placeholder={
                    isAtRoot
                      ? "Add game intro comment…"
                      : `Comment on ${currentNode?.san ?? "current move"}…`
                  }
                  value={currentNode?.comment ?? ""}
                  onChange={(e) =>
                    onCommentChange(currentNodeId, e.target.value)
                  }
                />
              </div>
            </>
          )}

          <div className="editor-save-row">
            {writableBases.length === 0 ? (
              <span style={{ fontSize: 11.5, color: "var(--text-muted)" }}>
                Open a writable .si5 database to save changes.
              </span>
            ) : (
              <>
                <select
                  aria-label="Target database for saving"
                  className="explorer-db-select"
                  value={effectiveSaveBaseId ?? ""}
                  onChange={(e) => setSelectedSaveBaseId(Number(e.target.value))}
                >
                  {writableBases.map((b) => (
                    <option key={b.baseId} value={b.baseId}>
                      DB: {b.name}
                    </option>
                  ))}
                </select>
                {canReplaceExisting && (
                  <button
                    type="button"
                    className="btn btn-primary"
                    style={{ fontSize: 11.5, padding: "2px 9px" }}
                    disabled={saving}
                    onClick={() => {
                      if (effectiveSaveBaseId !== null) {
                        onSaveGame(effectiveSaveBaseId, true);
                      }
                    }}
                  >
                    {saving ? "Saving…" : `Save #${tree.gameNum}`}
                  </button>
                )}
                <button
                  type="button"
                  className={`btn ${canReplaceExisting ? "" : "btn-primary"}`}
                  style={{ fontSize: 11.5, padding: "2px 9px" }}
                  disabled={saving || effectiveSaveBaseId === null}
                  onClick={() => {
                    if (effectiveSaveBaseId !== null) {
                      onSaveGame(effectiveSaveBaseId, false);
                    }
                  }}
                >
                  {saving ? "Saving…" : "Save as New"}
                </button>
              </>
            )}
            {saveStatus && (
              <span
                className="save-feedback"
                style={{
                  color:
                    saveStatus.kind === "error"
                      ? "var(--danger)"
                      : "var(--good)",
                }}
              >
                {saveStatus.text}
              </span>
            )}
          </div>
        </div>
      )}
        </>
      )}
    </section>
  );
}
