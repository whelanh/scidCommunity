import { useEffect, useRef, useState } from "react";
import {
  createTreeFromFen,
  createTreeFromPgn,
  type GameTree,
} from "../chess/tree";

interface LoadPositionDialogProps {
  open: boolean;
  currentFen: string;
  onClose: () => void;
  onLoadTree: (tree: GameTree) => void;
}

export function LoadPositionDialog({
  open,
  currentFen,
  onClose,
  onLoadTree,
}: LoadPositionDialogProps) {
  const ref = useRef<HTMLDialogElement | null>(null);
  const [mode, setMode] = useState<"fen" | "pgn">("fen");
  const [fenText, setFenText] = useState("");
  const [pgnText, setPgnText] = useState("");
  const [error, setError] = useState("");

  useEffect(() => {
    const dlg = ref.current;
    if (!dlg) return;
    if (open && !dlg.open) {
      setError("");
      setFenText(currentFen);
      dlg.showModal();
    } else if (!open && dlg.open) {
      dlg.close();
    }
  }, [open, currentFen]);

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    setError("");
    const result =
      mode === "fen" ? createTreeFromFen(fenText) : createTreeFromPgn(pgnText);
    if ("error" in result) {
      setError(result.error);
      return;
    }
    onLoadTree(result.tree);
    onClose();
  };

  return (
    <dialog
      ref={ref}
      className="modal"
      onCancel={(e) => {
        e.preventDefault();
        onClose();
      }}
    >
      <div className="modal-header">
        <div className="tab-strip" role="tablist" aria-label="Load format">
          <button
            type="button"
            role="tab"
            aria-selected={mode === "fen"}
            className={`tab-btn ${mode === "fen" ? "active" : ""}`}
            onClick={() => {
              setMode("fen");
              setError("");
            }}
          >
            Paste FEN
          </button>
          <button
            type="button"
            role="tab"
            aria-selected={mode === "pgn"}
            className={`tab-btn ${mode === "pgn" ? "active" : ""}`}
            onClick={() => {
              setMode("pgn");
              setError("");
            }}
          >
            Paste PGN
          </button>
        </div>
        <button type="button" className="btn btn-icon" onClick={onClose}>
          ×
        </button>
      </div>

      <form onSubmit={handleSubmit}>
        <div className="modal-body">
          {mode === "fen" ? (
            <label className="field">
              <span>FEN Position</span>
              <input
                type="text"
                className="num"
                placeholder="rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"
                value={fenText}
                onChange={(e) => setFenText(e.target.value)}
                autoFocus
              />
            </label>
          ) : (
            <label className="field">
              <span>PGN Game (headers, moves, comments &amp; variations supported)</span>
              <textarea
                className="load-textarea num"
                rows={10}
                placeholder={'[Event "Casual"]\n\n1. e4 e5 2. Nf3 Nc6 3. Bb5 a6 *'}
                value={pgnText}
                onChange={(e) => setPgnText(e.target.value)}
                autoFocus
              />
            </label>
          )}

          {error && (
            <div style={{ color: "var(--danger)", marginBlockStart: 8, fontSize: 12.5 }}>
              {error}
            </div>
          )}
        </div>

        <div className="modal-footer">
          <button type="button" className="btn" onClick={onClose}>
            Cancel
          </button>
          <button type="submit" className="btn btn-primary">
            {mode === "fen" ? "Load FEN" : "Load PGN"}
          </button>
        </div>
      </form>
    </dialog>
  );
}
