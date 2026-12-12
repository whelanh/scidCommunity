import { useEffect, useRef, useState } from "react";
import type { CatalogDb, OpenBase } from "../api/types";

interface CatalogDialogProps {
  open: boolean;
  onClose: () => void;
  databases: CatalogDb[];
  openBases: OpenBase[];
  onOpenDb: (dbId: string) => Promise<void>;
}

function formatBytes(n: number): string {
  if (n >= 1_073_741_824) return `${(n / 1_073_741_824).toFixed(2)} GiB`;
  if (n >= 1_048_576) return `${(n / 1_048_576).toFixed(1)} MiB`;
  if (n >= 1024) return `${(n / 1024).toFixed(1)} KiB`;
  return `${n} B`;
}

export function CatalogDialog({
  open,
  onClose,
  databases,
  openBases,
  onOpenDb,
}: CatalogDialogProps) {
  const ref = useRef<HTMLDialogElement | null>(null);
  const [filter, setFilter] = useState("");
  const [busyId, setBusyId] = useState<string | null>(null);
  const [err, setErr] = useState("");

  useEffect(() => {
    const dlg = ref.current;
    if (!dlg) return;
    if (open && !dlg.open) {
      setErr("");
      dlg.showModal();
    } else if (!open && dlg.open) {
      dlg.close();
    }
  }, [open]);

  const openSet = new Set(openBases.map((b) => b.id));
  const q = filter.trim().toLowerCase();
  const visible = databases.filter(
    (d) =>
      !q ||
      d.id.toLowerCase().includes(q) ||
      d.name.toLowerCase().includes(q) ||
      d.codec.toLowerCase().includes(q)
  );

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
        <h2>Open SCID Database</h2>
        <button type="button" className="btn btn-icon" onClick={onClose}>
          ×
        </button>
      </div>

      <div className="modal-body">
        <div style={{ marginBlockEnd: 10 }}>
          <input
            type="search"
            className="quick-input"
            style={{ inlineSize: "100%" }}
            placeholder="Filter databases by name or folder…"
            value={filter}
            onChange={(e) => setFilter(e.target.value)}
          />
        </div>

        {err && (
          <div style={{ color: "var(--danger)", marginBlockEnd: 8, fontSize: 12.5 }}>
            {err}
          </div>
        )}

        <div className="catalog-list">
          {visible.length === 0 ? (
            <div className="empty-state">No databases found in configured directories.</div>
          ) : (
            visible.map((db) => {
              const isOpen = openSet.has(db.id);
              const isBusy = busyId === db.id;
              return (
                <button
                  key={db.id}
                  type="button"
                  className="catalog-item"
                  disabled={busyId !== null}
                  onClick={async () => {
                    setBusyId(db.id);
                    setErr("");
                    try {
                      await onOpenDb(db.id);
                      onClose();
                    } catch (e) {
                      setErr(e instanceof Error ? e.message : String(e));
                    } finally {
                      setBusyId(null);
                    }
                  }}
                >
                  <div>
                    <div style={{ fontWeight: 600 }}>{db.name}</div>
                    <div style={{ fontSize: 11.5, color: "var(--text-muted)" }}>
                      {db.id}
                    </div>
                  </div>
                  <div style={{ display: "flex", alignItems: "center", gap: 8 }}>
                    <span className="badge num">{db.codec}</span>
                    <span className="badge num">{formatBytes(db.sizeBytes)}</span>
                    {isBusy ? (
                      <span className="badge">Opening…</span>
                    ) : isOpen ? (
                      <span className="badge" style={{ color: "var(--good)" }}>
                        Open
                      </span>
                    ) : null}
                  </div>
                </button>
              );
            })
          )}
        </div>
      </div>

      <div className="modal-footer">
        <button type="button" className="btn" onClick={onClose}>
          Close
        </button>
      </div>
    </dialog>
  );
}
