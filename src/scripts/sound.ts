// The page's one sound source. Only a visitor's click starts it (play), and it says when it starts or
// stops with a "sound:change" event on window. While it plays it measures the music and writes it to
// the page as CSS custom properties on <html>, so anything can move with it:
//   --lvl          overall loudness, 0 to 1
//   --b1 --b2 --b3 low, mid and high bands, 0 to 1
// and html.sound-playing is set (not for reduced motion, which gets the sound but no movement).
// Files must be same-origin, or the browser hides their levels.

export type SoundChange = { playing: boolean; src: string | null };

const root = document.documentElement;
const reduce = matchMedia("(prefers-reduced-motion: reduce)");
const FADE = 0.25;   // seconds, in and out

let audio: HTMLAudioElement | null = null;
let ctx: AudioContext | null = null;
let gain: GainNode | null = null;
let analyser: AnalyserNode | null = null;
let bins: Uint8Array<ArrayBuffer> | null = null;
let frame = 0;
let current: string | null = null;
const level = [0, 0, 0, 0];   // smoothed: overall, low, mid, high

function setup() {
  if (audio) return;
  audio = new Audio();
  audio.loop = true;
  audio.preload = "auto";
  ctx = new AudioContext();
  gain = ctx.createGain();
  analyser = ctx.createAnalyser();
  analyser.fftSize = 512;
  analyser.smoothingTimeConstant = 0.75;
  bins = new Uint8Array(analyser.frequencyBinCount);
  ctx.createMediaElementSource(audio).connect(gain).connect(analyser).connect(ctx.destination);
}

const announce = () => window.dispatchEvent(new CustomEvent<SoundChange>("sound:change", { detail: { playing: current !== null, src: current } }));

// The average of bins [from, to), as 0 to 1.
const band = (from: number, to: number) => {
  let sum = 0;
  for (let i = from; i < to; i++) sum += bins![i]!;
  return sum / ((to - from) * 255);
};

function measure() {
  analyser!.getByteFrequencyData(bins!);
  const now = [band(1, 96), band(1, 8), band(8, 40), band(40, 96)];
  now.forEach((v, i) => { level[i] = level[i]! * 0.6 + Math.min(1, v * 1.6) * 0.4; });
  root.style.setProperty("--lvl", level[0]!.toFixed(3));
  root.style.setProperty("--b1", level[1]!.toFixed(3));
  root.style.setProperty("--b2", level[2]!.toFixed(3));
  root.style.setProperty("--b3", level[3]!.toFixed(3));
  frame = requestAnimationFrame(measure);
}

function still() {
  cancelAnimationFrame(frame);
  root.classList.remove("sound-playing");
  for (const p of ["--lvl", "--b1", "--b2", "--b3"]) root.style.removeProperty(p);
  level.fill(0);
}

const ramp = (to: number) => {
  const t = ctx!.currentTime;
  gain!.gain.cancelScheduledValues(t);
  gain!.gain.setValueAtTime(gain!.gain.value, t);
  gain!.gain.linearRampToValueAtTime(to, t + FADE);
  return new Promise<void>((done) => setTimeout(done, FADE * 1000));
};

// Plays src from the start, fading out whatever was playing first.
export async function play(src: string): Promise<void> {
  setup();
  if (ctx!.state === "suspended") await ctx!.resume();
  if (current) await ramp(0);
  current = src;
  audio!.src = src;
  audio!.currentTime = 0;
  gain!.gain.value = 0;
  try {
    await audio!.play();
  } catch {
    current = null;
    announce();
    return;
  }
  ramp(1);
  if (!reduce.matches) { root.classList.add("sound-playing"); cancelAnimationFrame(frame); measure(); }
  announce();
}

export async function stop(): Promise<void> {
  if (!current || !audio) return;
  current = null;
  announce();
  await ramp(0);
  if (current === null) { audio.pause(); still(); }
}

export const playing = () => current;
