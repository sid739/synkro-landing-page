import { scenesReady } from "./scenes";

// The homepage's sections in order, numbered as tracks on a record ("Track 01 · The problem"). The
// numbers follow from this list, so a section that is not showing (the scenes, until their tracks are
// in) leaves no gap.
const order = ["problem", ...(scenesReady ? ["scenes"] : []), "how", "product", "catalog", "roles", "pricing", "principles", "early-access", "faq"];

export const trackNo = (id: string): number => {
  const n = order.indexOf(id);
  if (n < 0) throw new Error(`"${id}" is not in the homepage's tracklist`);
  return n + 1;
};
