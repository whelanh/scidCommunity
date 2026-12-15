// Subtle synthesized Web Audio cues for e-board feedback (zero audio asset files).

let audioCtx: AudioContext | null = null;

function getAudioCtx(): AudioContext | null {
  if (typeof window === "undefined") return null;
  const Ctor =
    window.AudioContext ||
    (window as Window & { webkitAudioContext?: typeof AudioContext })
      .webkitAudioContext;
  if (!Ctor) return null;
  if (!audioCtx) {
    audioCtx = new Ctor();
  }
  if (audioCtx.state === "suspended") {
    audioCtx.resume().catch(() => {});
  }
  return audioCtx;
}

function playTone(freqHz: number, durationSec: number, gainPeak = 0.08): void {
  try {
    const ctx = getAudioCtx();
    if (!ctx) return;
    const now = ctx.currentTime;
    const osc = ctx.createOscillator();
    const gain = ctx.createGain();
    osc.type = "sine";
    osc.frequency.setValueAtTime(freqHz, now);
    gain.gain.setValueAtTime(0.0001, now);
    gain.gain.exponentialRampToValueAtTime(gainPeak, now + 0.01);
    gain.gain.exponentialRampToValueAtTime(0.0001, now + durationSec);
    osc.connect(gain);
    gain.connect(ctx.destination);
    osc.start(now);
    osc.stop(now + durationSec + 0.01);
  } catch {
    // ignore Web Audio errors when autoplay is blocked
  }
}

export function playMoveCue(): void {
  playTone(520, 0.065, 0.06);
}

export function playSyncCue(): void {
  playTone(660, 0.08, 0.05);
}

export function playAlertCue(): void {
  playTone(230, 0.14, 0.08);
}

/**
 * Four descending two-tone chimes across ~4.7s (final note ends at 4.70s,
 * oscillator stops at 4.72s) so an idle Bluetooth speaker has ~2s to wake up
 * and still plays at least 2.5 clear chimes.
 */
export function playDisconnectCue(): void {
  try {
    const ctx = getAudioCtx();
    if (!ctx) return;
    const now = ctx.currentTime;
    const notes = [
      { freq: 440, offset: 0.0, dur: 0.16 },
      { freq: 310, offset: 0.18, dur: 0.24 },
      { freq: 440, offset: 1.4, dur: 0.16 },
      { freq: 310, offset: 1.58, dur: 0.24 },
      { freq: 440, offset: 2.8, dur: 0.16 },
      { freq: 310, offset: 2.98, dur: 0.24 },
      { freq: 440, offset: 4.2, dur: 0.16 },
      { freq: 310, offset: 4.38, dur: 0.32 },
    ];
    for (const n of notes) {
      const osc = ctx.createOscillator();
      const gain = ctx.createGain();
      osc.type = "triangle";
      osc.frequency.setValueAtTime(n.freq, now + n.offset);
      gain.gain.setValueAtTime(0.0001, now + n.offset);
      gain.gain.exponentialRampToValueAtTime(0.11, now + n.offset + 0.012);
      gain.gain.exponentialRampToValueAtTime(0.0001, now + n.offset + n.dur);
      osc.connect(gain);
      gain.connect(ctx.destination);
      osc.start(now + n.offset);
      osc.stop(now + n.offset + n.dur + 0.02);
    }
  } catch {
    // ignore Web Audio errors when autoplay is blocked
  }
}

/** Gentle two-note rising chime when a Quiz hint is revealed. */
export function playHintCue(): void {
  try {
    const ctx = getAudioCtx();
    if (!ctx) return;
    const now = ctx.currentTime;
    const notes = [
      { freq: 587.33, offset: 0, dur: 0.08 },
      { freq: 783.99, offset: 0.075, dur: 0.12 },
    ];
    for (const n of notes) {
      const osc = ctx.createOscillator();
      const gain = ctx.createGain();
      osc.type = "sine";
      osc.frequency.setValueAtTime(n.freq, now + n.offset);
      gain.gain.setValueAtTime(0.0001, now + n.offset);
      gain.gain.exponentialRampToValueAtTime(0.055, now + n.offset + 0.012);
      gain.gain.exponentialRampToValueAtTime(0.0001, now + n.offset + n.dur);
      osc.connect(gain);
      gain.connect(ctx.destination);
      osc.start(now + n.offset);
      osc.stop(now + n.offset + n.dur + 0.01);
    }
  } catch {
    // ignore Web Audio errors when autoplay is blocked
  }
}
