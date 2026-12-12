import { useEffect, useRef, useState } from "react";

interface GameHeadersDialogProps {
  open: boolean;
  tags: Record<string, string>;
  onClose: () => void;
  onSaveTags: (nextTags: Record<string, string>) => void;
}

export function GameHeadersDialog({
  open,
  tags,
  onClose,
  onSaveTags,
}: GameHeadersDialogProps) {
  const ref = useRef<HTMLDialogElement | null>(null);
  const [white, setWhite] = useState("");
  const [black, setBlack] = useState("");
  const [whiteElo, setWhiteElo] = useState("");
  const [blackElo, setBlackElo] = useState("");
  const [event, setEvent] = useState("");
  const [site, setSite] = useState("");
  const [date, setDate] = useState("");
  const [round, setRound] = useState("");
  const [eco, setEco] = useState("");
  const [result, setResult] = useState("*");

  useEffect(() => {
    const dlg = ref.current;
    if (!dlg) return;
    if (open && !dlg.open) {
      setWhite(tags.White || "");
      setBlack(tags.Black || "");
      setWhiteElo(tags.WhiteElo || "");
      setBlackElo(tags.BlackElo || "");
      setEvent(tags.Event || "");
      setSite(tags.Site || "");
      setDate(tags.Date || "");
      setRound(tags.Round || "");
      setEco(tags.ECO || "");
      setResult(tags.Result || "*");
      dlg.showModal();
    } else if (!open && dlg.open) {
      dlg.close();
    }
  }, [open, tags]);

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    onSaveTags({
      ...tags,
      White: white.trim() || "?",
      Black: black.trim() || "?",
      WhiteElo: whiteElo.trim(),
      BlackElo: blackElo.trim(),
      Event: event.trim() || "?",
      Site: site.trim() || "?",
      Date: date.trim() || "????.??.??",
      Round: round.trim() || "?",
      ECO: eco.trim().toUpperCase(),
      Result: result || "*",
    });
    onClose();
  };

  return (
    <dialog
      ref={ref}
      className="modal"
      aria-labelledby="headers-dialog-title"
      onCancel={(e) => {
        e.preventDefault();
        onClose();
      }}
    >
      <div className="modal-header">
        <h2 id="headers-dialog-title">Edit Game Headers</h2>
        <button
          type="button"
          className="btn btn-icon"
          aria-label="Close headers dialog"
          onClick={onClose}
        >
          ×
        </button>
      </div>

      <form onSubmit={handleSubmit}>
        <div className="modal-body">
          <div className="form-grid">
            <label className="field">
              White
              <input
                value={white}
                onChange={(e) => setWhite(e.target.value)}
                placeholder="White player"
                autoFocus
              />
            </label>
            <label className="field">
              Black
              <input
                value={black}
                onChange={(e) => setBlack(e.target.value)}
                placeholder="Black player"
              />
            </label>

            <label className="field">
              White Elo
              <input
                type="number"
                value={whiteElo}
                onChange={(e) => setWhiteElo(e.target.value)}
                placeholder="e.g. 2200"
              />
            </label>
            <label className="field">
              Black Elo
              <input
                type="number"
                value={blackElo}
                onChange={(e) => setBlackElo(e.target.value)}
                placeholder="e.g. 2200"
              />
            </label>

            <label className="field">
              Event
              <input
                value={event}
                onChange={(e) => setEvent(e.target.value)}
                placeholder="Tournament / Study"
              />
            </label>
            <label className="field">
              Site
              <input
                value={site}
                onChange={(e) => setSite(e.target.value)}
                placeholder="City / Online"
              />
            </label>

            <label className="field">
              Date (YYYY.MM.DD)
              <input
                value={date}
                onChange={(e) => setDate(e.target.value)}
                placeholder="2026.12.08"
              />
            </label>
            <label className="field">
              Round
              <input
                value={round}
                onChange={(e) => setRound(e.target.value)}
                placeholder="1"
              />
            </label>

            <label className="field">
              ECO
              <input
                value={eco}
                onChange={(e) => setEco(e.target.value)}
                placeholder="C50"
              />
            </label>
            <label className="field">
              Result
              <select
                value={result}
                onChange={(e) => setResult(e.target.value)}
              >
                <option value="*">* (Ongoing / Study)</option>
                <option value="1-0">1-0 (White wins)</option>
                <option value="0-1">0-1 (Black wins)</option>
                <option value="1/2-1/2">1/2-1/2 (Draw)</option>
              </select>
            </label>
          </div>
        </div>

        <div className="modal-footer">
          <button type="button" className="btn" onClick={onClose}>
            Cancel
          </button>
          <button type="submit" className="btn btn-primary">
            Apply Headers
          </button>
        </div>
      </form>
    </dialog>
  );
}
