import { useEffect, useId, useRef, useState } from "react";
import { api } from "../api/client";
import type { NameSuggestion } from "../api/types";

interface NameAutocompleteInputProps {
  baseId: number | null;
  nameType: "player" | "event" | "site";
  value: string;
  onChange: (value: string) => void;
  onSelectSuggestion?: (formattedValue: string) => void;
  placeholder?: string;
  className?: string;
  inputType?: "text" | "search";
  disabled?: boolean;
  quoteOnSelect?: boolean;
  "aria-label"?: string;
}

export function NameAutocompleteInput({
  baseId,
  nameType,
  value,
  onChange,
  onSelectSuggestion,
  placeholder,
  className,
  inputType = "text",
  disabled,
  quoteOnSelect = true,
  "aria-label": ariaLabel,
}: NameAutocompleteInputProps) {
  const listId = useId();
  const [focused, setFocused] = useState(false);
  const [matches, setMatches] = useState<NameSuggestion[]>([]);
  const [activeIdx, setActiveIdx] = useState(-1);
  const [dismissedFor, setDismissedFor] = useState<string | null>(null);
  const timerRef = useRef<number | null>(null);

  const query = value.trim().replace(/^"+|"+$/g, "").trim();
  const shouldFetch =
    focused && baseId !== null && query.length >= 2 && dismissedFor !== value;

  useEffect(() => {
    if (!shouldFetch || baseId === null) {
      setMatches([]);
      setActiveIdx(-1);
      return;
    }

    const ctrl = new AbortController();
    timerRef.current = window.setTimeout(() => {
      api
        .suggestNames(baseId, nameType, query, 12, ctrl.signal)
        .then((res) => {
          setMatches(res.matches);
          setActiveIdx(-1);
        })
        .catch(() => {});
    }, 150);

    return () => {
      if (timerRef.current !== null) window.clearTimeout(timerRef.current);
      ctrl.abort();
    };
  }, [shouldFetch, baseId, nameType, query]);

  const open = focused && matches.length > 0 && dismissedFor !== value;

  const commitSelection = (item: NameSuggestion) => {
    const formatted = quoteOnSelect ? `"${item.name}"` : item.name;
    onChange(formatted);
    setDismissedFor(formatted);
    setMatches([]);
    setActiveIdx(-1);
    onSelectSuggestion?.(formatted);
  };

  return (
    <div className="autocomplete-wrap">
      <input
        type={inputType}
        className={className}
        value={value}
        disabled={disabled}
        placeholder={placeholder}
        aria-label={ariaLabel}
        role="combobox"
        aria-autocomplete="list"
        aria-expanded={open}
        aria-controls={open ? listId : undefined}
        autoComplete="off"
        onFocus={() => setFocused(true)}
        onBlur={() => setFocused(false)}
        onChange={(e) => {
          setDismissedFor(null);
          onChange(e.target.value);
        }}
        onKeyDown={(e) => {
          if (!open) return;
          if (e.key === "ArrowDown") {
            e.preventDefault();
            setActiveIdx((i) => (i + 1) % matches.length);
          } else if (e.key === "ArrowUp") {
            e.preventDefault();
            setActiveIdx((i) => (i <= 0 ? matches.length - 1 : i - 1));
          } else if (e.key === "Enter" && activeIdx >= 0 && matches[activeIdx]) {
            e.preventDefault();
            commitSelection(matches[activeIdx]);
          } else if (e.key === "Escape") {
            e.stopPropagation();
            setDismissedFor(value);
            setMatches([]);
          }
        }}
      />
      {open && (
        <ul id={listId} role="listbox" className="autocomplete-list">
          {matches.map((item, idx) => (
            <li
              key={item.name}
              role="option"
              aria-selected={idx === activeIdx}
              className={`autocomplete-item ${idx === activeIdx ? "active" : ""}`}
              onMouseDown={(e) => {
                e.preventDefault();
                commitSelection(item);
              }}
            >
              <span className="autocomplete-name">{item.name}</span>
              <span className="autocomplete-count num">
                {item.count.toLocaleString()}
              </span>
            </li>
          ))}
        </ul>
      )}
    </div>
  );
}
