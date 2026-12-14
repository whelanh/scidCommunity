import type { CSSProperties, ReactNode } from "react";

// Renders a game comment that may carry the formatting markup written by the
// desktop comment editor: <b>, <i>, <u>, <span style="...">, and HTML
// entities. Mirrors flattenComment()/stripComment() in src/game.cpp. Output is
// built as React elements (never innerHTML), and only a whitelist of CSS
// properties is honoured, so comment text cannot inject markup or scripts.

const SAFE_COLOR = /^(#[0-9a-fA-F]{3,8}|[a-zA-Z]{3,30}|rgba?\([0-9.,%\s]+\)|hsla?\([0-9.,%\sdeg]+\))$/;

function unescapeEntities(s: string): string {
  return s
    .replace(/&lt;/g, "<")
    .replace(/&gt;/g, ">")
    .replace(/&quot;/g, '"')
    .replace(/&amp;/g, "&");
}

function parseSpanStyle(tag: string): CSSProperties {
  const style: CSSProperties = {};
  const m = /style="([^"]*)"/.exec(tag);
  if (!m) return style;
  for (const pair of m[1].split(";")) {
    const c = pair.indexOf(":");
    if (c < 0) continue;
    const k = pair.slice(0, c).trim();
    const v = pair.slice(c + 1).trim();
    switch (k) {
      case "color":
        if (SAFE_COLOR.test(v)) style.color = v;
        break;
      case "font-weight":
        if (v === "bold") style.fontWeight = "bold";
        break;
      case "font-style":
        if (v === "italic") style.fontStyle = "italic";
        break;
      case "text-decoration":
        if (v === "underline") style.textDecoration = "underline";
        break;
      case "font-size": {
        const sm = /^([0-9.]+)(pt)?$/.exec(v);
        if (sm) {
          const pt = Math.min(Math.max(parseFloat(sm[1]), 6), 48);
          if (Number.isFinite(pt)) style.fontSize = `${pt}pt`;
        }
        break;
      }
    }
  }
  return style;
}

interface Frame {
  style: CSSProperties;
  children: ReactNode[];
}

export function FormattedComment({ text }: { text: string }) {
  if (!text.includes("<") && !text.includes("&") && !text.includes("\n") && !text.includes("\r")) {
    return <>{text}</>;
  }
  const root: Frame = { style: {}, children: [] };
  const stack: Frame[] = [root];
  let key = 0;
  const top = () => stack[stack.length - 1];
  const addText = (s: string) => {
    if (!s) return;
    const parts = unescapeEntities(s).split(/\r\n|\r|\n/);
    parts.forEach((p, i) => {
      if (i > 0) top().children.push(<br key={key++} />);
      if (p) top().children.push(p);
    });
  };
  const closeFrame = () => {
    if (stack.length < 2) return;
    const f = stack.pop()!;
    top().children.push(
      <span key={key++} style={f.style}>
        {f.children}
      </span>
    );
  };

  let i = 0;
  let buf = "";
  // Once no ">" remains, none will later either: stop rescanning the suffix.
  let noMoreGt = false;
  while (i < text.length) {
    if (text[i] === "<" && !noMoreGt) {
      const gt = text.indexOf(">", i);
      if (gt < 0) noMoreGt = true;
      else {
        const tag = text.slice(i + 1, gt);
        let style: CSSProperties | null = null;
        let close = false;
        if (tag === "b") style = { fontWeight: "bold" };
        else if (tag === "i") style = { fontStyle: "italic" };
        else if (tag === "u") style = { textDecoration: "underline" };
        else if (tag === "span" || tag.startsWith("span ")) style = parseSpanStyle(tag);
        else if (tag === "/b" || tag === "/i" || tag === "/u" || tag === "/span") close = true;
        if (style || close) {
          addText(buf);
          buf = "";
          if (close) closeFrame();
          else stack.push({ style: style!, children: [] });
          i = gt + 1;
          continue;
        }
      }
    }
    buf += text[i++];
  }
  addText(buf);
  while (stack.length > 1) closeFrame();
  return <>{root.children}</>;
}
