// The colours the page's ambient light takes, each sampled from the footage it sits near: the cinema's
// red seats, the sofa scene's lamp, the lemon splash, the sparks, the controller's blue light, the
// camera monitor's glow, the record player's wood. Violet is the default between them.
export const tones = {
  violet: "#6d59c8",
  film: "#c2402f",
  tv: "#d9a25a",
  ads: "#9bd15c",
  trailers: "#f08a3c",
  games: "#5a8bd9",
  streaming: "#4aa3d9",
  anything: "#c08a5a",
} as const;
export type Tone = keyof typeof tones;
