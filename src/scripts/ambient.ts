// The page's ambient light (body::before in global.css): its colour is --ambient on <html>, which
// eases from one tone to the next. The section crossing the middle of the screen sets it from its
// data-tone; the reel and the scenes set it themselves while they play.
const root = document.documentElement;

export const ambient = (colour: string) => root.style.setProperty("--ambient", colour);

// Calls back while el is the thing crossing the middle of the screen.
export function whileCentred(el: Element, onChange: (centred: boolean) => void) {
  new IntersectionObserver(([e]) => onChange(!!e?.isIntersecting), { rootMargin: "-45% 0px -45% 0px" }).observe(el);
}

export function initAmbient() {
  for (const el of document.querySelectorAll<HTMLElement>("[data-tone]")) {
    whileCentred(el, (centred) => { if (centred) ambient(el.dataset.tone!); });
  }
}
