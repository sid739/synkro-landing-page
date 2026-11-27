// "Same scene, three songs": each scene is a looping shot (public/scenes/<id>.mp4, built by
// tools/intro-film/make-loops.sh) with three tracks in different moods to play under it. The tracks
// are one-stop tracks from Believe's catalog: Believe controls both the master and the publishing,
// so one owner clears each. Excerpts live in public/scenes/audio/. While a scene's music plays, the
// page's ambient light takes the scene's tone (src/data/tones.ts).
import { tones } from "./tones";

export type SceneTrack = {
  title: string;
  artist: string;
  bpm?: number;
  key?: string;
  file: string;        // in public/scenes/audio/
  owner: string;       // who clears it, master and publishing
};

export type Mood = { label: string; track: SceneTrack | null };
export type Scene = { id: string; title: string; tone: string; moods: [Mood, Mood, Mood] };

export const scenes: Scene[] = [
  {
    id: "sofa", title: "Late night on the sofa", tone: tones.tv,
    moods: [{ label: "Tender", track: null }, { label: "Uneasy", track: null }, { label: "Playful", track: null }],
  },
  {
    id: "splash", title: "The splash", tone: tones.ads,
    moods: [{ label: "Bright", track: null }, { label: "Cinematic", track: null }, { label: "Funky", track: null }],
  },
  {
    id: "sparks", title: "Sparks fly", tone: tones.trailers,
    moods: [{ label: "Epic", track: null }, { label: "Haunting", track: null }, { label: "Hypnotic", track: null }],
  },
];

// The section and the header's sound switch appear only once every mood has its track.
export const scenesReady = scenes.every((s) => s.moods.every((m) => m.track));
