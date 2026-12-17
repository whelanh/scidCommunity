// Web Audio player for desktop scidCommunity's CC0 annotation cue WAVs
// (sounds/cue_*.wav). Assets are lazy-fetched on demand, cached as decoded
// AudioBuffers, played sequentially (quality mark then comment), and canceled
// cleanly when stepping rapidly or toggling cues off.

import cueBlunderUrl from "../../../sounds/cue_blunder.wav";
import cueBrilliantUrl from "../../../sounds/cue_brilliant.wav";
import cueCommentUrl from "../../../sounds/cue_comment.wav";
import cueDubiousUrl from "../../../sounds/cue_dubious.wav";
import cueGoodUrl from "../../../sounds/cue_good.wav";
import cueInterestingUrl from "../../../sounds/cue_interesting.wav";
import cueMistakeUrl from "../../../sounds/cue_mistake.wav";
import type { AnnotationCueName } from "./annotationCues";
import { getSharedAudioContext } from "./audioContext";

const CUE_URLS: Readonly<Record<AnnotationCueName, string>> = {
  cue_brilliant: cueBrilliantUrl,
  cue_good: cueGoodUrl,
  cue_interesting: cueInterestingUrl,
  cue_dubious: cueDubiousUrl,
  cue_mistake: cueMistakeUrl,
  cue_blunder: cueBlunderUrl,
  cue_comment: cueCommentUrl,
};

const ALL_CUES: readonly AnnotationCueName[] = [
  "cue_brilliant",
  "cue_good",
  "cue_interesting",
  "cue_dubious",
  "cue_mistake",
  "cue_blunder",
  "cue_comment",
];

// Desktop cue WAVs are mastered near -1 dBFS, while e-board move ticks sit
// around -24 dBFS. Attenuate cues through a GainNode so they sit gently
// alongside board ticks, with extra attenuation on cue_comment's sharp glass
// transient.
const CUE_GAIN: Readonly<Record<AnnotationCueName, number>> = {
  cue_brilliant: 0.3,
  cue_good: 0.3,
  cue_interesting: 0.3,
  cue_dubious: 0.3,
  cue_mistake: 0.3,
  cue_blunder: 0.3,
  cue_comment: 0.18,
};

interface ActiveCueNode {
  src: AudioBufferSourceNode;
  gain: GainNode;
  startAt: number;
}

const bufferCache = new Map<AnnotationCueName, Promise<AudioBuffer | null>>();
const activeNodes = new Set<ActiveCueNode>();
let playToken = 0;

function loadCueBuffer(
  ctx: AudioContext,
  cue: AnnotationCueName
): Promise<AudioBuffer | null> {
  const cached = bufferCache.get(cue);
  if (cached) return cached;

  const pending = fetch(CUE_URLS[cue])
    .then((res) => {
      if (!res.ok) throw new Error(`HTTP ${res.status}`);
      return res.arrayBuffer();
    })
    .then((data) => ctx.decodeAudioData(data))
    .catch(() => {
      bufferCache.delete(cue);
      return null;
    });

  bufferCache.set(cue, pending);
  return pending;
}

function stopActiveSources(): void {
  for (const node of activeNodes) {
    try {
      node.src.onended = null;
      node.src.stop();
      node.src.disconnect();
      node.gain.disconnect();
    } catch {
      // ignore nodes that have already ended
    }
  }
  activeNodes.clear();
}

/**
 * Stop any currently playing or queued annotation cues immediately.
 */
export function cancelAnnotationCues(): void {
  playToken++;
  stopActiveSources();
}

/**
 * Drop cues that are still waiting for the audio context or their buffers, so
 * they cannot start after the cursor has moved on. Cues already playing are
 * left alone, as desktop leaves them when stepping onto a plain move.
 */
export function cancelPendingAnnotationCues(): void {
  playToken++;
  const ctx = getSharedAudioContext();
  if (!ctx) return;
  // A follow-up cue (the comment after a quality mark, or any cue inside the
  // e-board delay) is already scheduled; stop the ones that have not begun.
  for (const node of [...activeNodes]) {
    if (node.startAt <= ctx.currentTime) continue;
    try {
      node.src.onended = null;
      node.src.stop();
      node.src.disconnect();
      node.gain.disconnect();
    } catch {
      // ignore nodes that have already ended
    }
    activeNodes.delete(node);
  }
}

/**
 * Warm the Web Audio context (call from a user gesture) and pre-decode all
 * seven cue buffers so the first annotated forward step has zero fetch delay.
 */
export function preloadAnnotationCues(): void {
  try {
    const ctx = getSharedAudioContext();
    if (!ctx) return;
    for (const cue of ALL_CUES) {
      void loadCueBuffer(ctx, cue);
    }
  } catch {
    // ignore Web Audio errors when unavailable
  }
}

export interface PlayAnnotationCuesOptions {
  /** Optional initial delay in ms (e.g. so an e-board move tick finishes first). */
  delayMs?: number;
}

async function resumeWithTimeout(
  ctx: AudioContext,
  timeoutMs: number
): Promise<void> {
  let timer: ReturnType<typeof setTimeout> | null = null;
  try {
    await Promise.race([
      ctx.resume().catch(() => {}),
      new Promise<void>((resolve) => {
        timer = setTimeout(resolve, timeoutMs);
      }),
    ]);
  } finally {
    if (timer !== null) clearTimeout(timer);
  }
}

/**
 * Play one or more annotation cues sequentially. Cancels any in-flight cues
 * from an earlier step when `cues` is non-empty; a plain move (`cues = []`)
 * plays nothing and leaves any prior cue undisturbed (matching desktop).
 */
export async function playAnnotationCues(
  cues: readonly AnnotationCueName[],
  options?: PlayAnnotationCuesOptions
): Promise<void> {
  if (cues.length === 0) return;
  try {
    const ctx = getSharedAudioContext();
    if (!ctx) return;

    const myToken = ++playToken;
    stopActiveSources();

    if (ctx.state === "suspended") {
      await resumeWithTimeout(ctx, 250);
    }
    if (playToken !== myToken || ctx.state !== "running") return;

    const buffers = await Promise.all(
      cues.map((cue) => loadCueBuffer(ctx, cue))
    );
    if (playToken !== myToken || ctx.state !== "running") return;

    const delaySec = Math.max(0, (options?.delayMs ?? 0) / 1000);
    let cursor = ctx.currentTime + delaySec;

    for (let i = 0; i < cues.length; i++) {
      const buf = buffers[i];
      if (!buf) continue;
      const src = ctx.createBufferSource();
      const gain = ctx.createGain();
      src.buffer = buf;
      gain.gain.setValueAtTime(CUE_GAIN[cues[i]], cursor);
      src.connect(gain);
      gain.connect(ctx.destination);
      const entry: ActiveCueNode = { src, gain, startAt: cursor };
      activeNodes.add(entry);
      src.onended = () => {
        activeNodes.delete(entry);
        try {
          src.disconnect();
          gain.disconnect();
        } catch {
          // ignore disconnect errors
        }
      };
      src.start(cursor);
      cursor += buf.duration;
    }
  } catch {
    // ignore Web Audio errors when autoplay is blocked or unavailable
  }
}
