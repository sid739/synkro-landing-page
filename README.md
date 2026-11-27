# Synkro marketing site

The public website for Synkro (formerly Zen Music Group). It is a static [Astro](https://astro.build) site: every page is sent to the browser as complete HTML, so search engines and AI answer engines can read all of it without running JavaScript. The licensing app lives in a separate repository (`Zen-Music-Tech/frontend`).

## Commands

```bash
npm install
npm run dev       # local dev server at http://localhost:4321
npm run build     # type-check, then build to dist/
npm run preview   # serve the built site
```

## Where things are

| Path | What it holds |
|------|---------------|
| `src/data/site.ts` | All copy: hero, workflow steps, catalog stats, labels, artists, FAQ and glossary terms. Edit content here first. |
| `src/data/roles.ts` | Who it's for: the eight user types (homepage switcher and `/for/*` pages) and the AI principles. |
| `src/data/schema.ts` | Helpers that build schema.org structured data (FAQPage, BreadcrumbList, SoftwareApplication). |
| `src/styles/global.css` | Design tokens, type scale, buttons and motion. The site follows the Synkro app's design system (`frontend/src/styles/shell.css` and `frontend/docs/agent/design-system.md` in the app repo): the same near-black floor and charcoal panels, Inter type, 10–14px corners, and one restrained violet used as an accent, never as a large surface. When the app's tokens change, change them here too. |
| `src/components/` | Homepage sections, header, footer, SEO head, FAQ, call to action. |
| `src/pages/` | Routes. `for/[slug]` and `glossary/[slug]` generate one page per entry in the data files. |
| `src/pages/llms.txt.ts` | Generates `/llms.txt`, a plain-text summary of the site for AI assistants. |
| `src/scripts/motion.ts` | Scroll-triggered animations (reveal, staggered card sequences, typing, count-up). |
| `src/scripts/cards.ts` | The light that follows the pointer across feature cards. |
| `src/components/Cta.astro`, `api/lead.ts`, `src/lib/lead.ts` | The founding partner programme and early-access form (a licensee / rights holder switch picks the perks and roles shown), the Vercel Function that emails each sign-up through Resend, and the checks both apply. See "Sign-ups and analytics" below. |
| `src/components/Problem.astro` | Clearing one song the usual way against the same steps on Synkro, then the two ways in, "I license music" and "I own music"; each opens the form on its side (`/#join-licensee`, `/#join-rights-holder`). |
| `src/components/Reel.astro` | The page's one full-width moment: the intro film's shots looping (`public/reel/`, built by `tools/intro-film/make-loops.sh`) behind one oversized line. |
| `src/components/Scenes.astro`, `src/data/scenes.ts` | "Same scene, three songs": pick a scene (`public/scenes/<id>.mp4`, also built by `make-loops.sh`) and play three one-stop tracks in different moods under it. To add a track, put its excerpt (an MP3 of about 30 seconds) in `public/scenes/audio/` and fill in its `track` in `scenes.ts`. **The section, and the header's sound switch, stay hidden until all nine moods have a track** (`scenesReady`); the section numbers close up around it. |
| `src/data/tracklist.ts` | The order of the homepage's numbered sections. Every section label gets its number from `trackNo("<id>")`, so adding, hiding or moving a section is a change here only. |
| `src/scripts/sound.ts`, `src/components/SoundToggle.astro` | The page's one sound source and the header's sound switch. While music plays, the section labels' equalisers, the waveforms, the reel's dot and the weight of the big display lines (the hero, the reel line and "Find it. Clear it. Get paid") move with it, through CSS custom properties `--lvl`, `--b1`–`--b3` and the class `sound-playing` on `<html>`. |
| `src/scripts/ambient.ts`, `src/data/tones.ts` | The page's ambient light: a soft glow behind everything that takes the colour of whatever is mid-screen. Each section names its colour with `data-tone`; the colours are sampled from the footage (the cinema's red seats, the sofa lamp, the lemon splash…). The reel changes it shot by shot, and a scene's music turns it to that scene's tone. Film grain lies over the whole page (`body::after` in `global.css`). |
| `.giant` in `global.css` | A giant typographic moment, one line per `<span>`, each gaining weight as it scrolls up the screen (used for "Find it. Clear it. Get paid"). |
| `src/components/Product.astro` | The product's feature cards in two tabs: find the music, and clear it and get paid. |
| `src/components/Pricing.astro` | Pricing during the beta and at launch. |
| `src/components/MobileCta.astro` | The sign-up bar on phones, shown once the first screen has scrolled away. |
| `src/pages/sync-fee-estimator.astro`, `src/data/fees.ts` | The fee estimator. `fees.ts` holds the indicative ranges and multipliers, which the cost guide also shows; change the numbers there. |
| `src/layouts/Guide.astro`, `src/data/guides.ts` | The layout every long-form guide uses, and the list of guides (linked from each guide, the footer and `llms.txt`). To add a guide, add a page using the layout and an entry in `guides.ts`. |
| `src/scripts/track.ts` | Custom events for Vercel Web Analytics ("Demo click", "Lead submitted"). |
| `src/scripts/hero.ts` | The homepage hero: sizes the search demo beside the headline and swaps the headline's word with each brief's category. |
| `src/components/SearchDemo.astro` | The hero's search demo: one example brief per category types itself, then its results drop in with their rights holders (`src/data/search.ts`). |
| `src/components/TrackLabel.astro`, `Waveform.astro` | Music details: section labels as numbered tracks with an equaliser, and a waveform under each section title that sweeps into colour. |
| `src/components/LogoStrip.astro` | The label and publisher logos under the hero (`labels` in `src/data/site.ts`). |
| `tools/intro-film/` | Source of the homepage intro film (`public/intro/`). See "Intro film" below. |
| `public/` | Static files: `og.png` share image, favicon, `robots.txt`, artist photos, label logos. |

Adding a glossary term or a user type is a data change only: add an entry to `glossary` in `src/data/site.ts` or `roles` in `src/data/roles.ts`. The page, sitemap entry, structured data and `llms.txt` line are generated from it.

## Intro film

The homepage opens on a 9-second muted film (`public/intro/`) that plays once per browser session, full screen over the site, in 4K on large or high-resolution screens. The footage plays inset, in a rounded 16:9 screen on a dark ground (a band across the middle on phones), with the headline full size across it. It is drawn frame by frame on a canvas by `tools/intro-film/render.html` in Playwright's Chromium and encoded with ffmpeg; both need to be installed. To change it, edit that file, then from `tools/intro-film/`:

```bash
cp ../../node_modules/@fontsource-variable/inter/files/inter-latin-wght-normal.woff2 inter.woff2
cp ../../node_modules/@fontsource-variable/manrope/files/manrope-latin-wght-normal.woff2 manrope.woff2
./prepare-footage.sh   # grades the clips in footage/ into frames
npx http-server -p 8765 -s . &
# Near-lossless masters, one per shape (large; keep them out of the repo).
CRF=12 LEVEL=5.1 node render.cjs 3840 2160 /tmp/master-4k.mp4
CRF=12 node render.cjs 1080 1920 /tmp/master-portrait.mp4
# What the page serves. The sparks, splash and film grain are costly to encode, so these quality
# settings keep each file near 5 MB with no visible loss.
X="-an -c:v libx264 -preset slow -profile:v high -pix_fmt yuv420p -movflags +faststart"
V="-an -c:v libvpx-vp9 -b:v 0 -row-mt 1 -deadline good -cpu-used 2 -pix_fmt yuv420p"
I=../../public/intro
ffmpeg -y -i /tmp/master-4k.mp4 $X -level:v 5.1 -crf 24 $I/synkro-intro-4k.mp4
ffmpeg -y -i /tmp/master-4k.mp4 -vf scale=1920:1080:flags=lanczos $X -level:v 4.0 -crf 24 $I/synkro-intro.mp4
ffmpeg -y -i /tmp/master-4k.mp4 -vf scale=1920:1080:flags=lanczos $V -crf 35 $I/synkro-intro.webm
ffmpeg -y -i /tmp/master-portrait.mp4 $X -level:v 4.0 -crf 21 $I/synkro-intro-portrait.mp4
ffmpeg -y -i /tmp/master-portrait.mp4 $V -crf 31 $I/synkro-intro-portrait.webm
```

The colour grades live in `grades.sh`, shared with `make-loops.sh`, which builds the homepage reel (`public/reel/`) and the scene loops (`public/scenes/`) from the same clips: run it after changing a clip. Each category (Film, TV, Ads, Trailers, Games, Streaming) has its own clip. To change one, put the new clip in `footage/`, point its `clip` line in `prepare-footage.sh` at it (start time, length, grade), and re-run the steps above. A needle dropping onto a spinning record plays behind the closing Sync Anything (the `music` clip). The clips are from Pexels, which allows commercial use without credit.

## SEO and AEO built in

- Static HTML for every page, with one `h1`, a unique title and meta description, and a canonical URL.
- Open Graph and Twitter card tags with a 1200×630 share image.
- schema.org JSON-LD on every page: Organization and WebSite everywhere, plus SoftwareApplication, FAQPage, HowTo, Article, BreadcrumbList and DefinedTerm/DefinedTermSet where they apply.
- Answer-first copy: question headings answered directly in the first sentences, so answer engines can quote them.
- `sitemap-index.xml` (generated), `robots.txt` and `llms.txt`.
- Self-hosted fonts, compressed images and a few kilobytes of JavaScript, for fast Core Web Vitals.

## Content

All product copy comes from the current zenmusicgroup.com landing page, with the product name changed to Synkro. Artist photos and label logos are copies of the live site's files (`public/artists`, `public/labels`).

Animations are driven by `src/scripts/motion.ts` with data attributes (`data-reveal`, `data-play`, `data-type`, `data-count`). Every animated element is complete in the HTML, so crawlers, visitors without JavaScript and visitors with reduced motion see the finished content.

The production domain is set in `astro.config.mjs` (`site`), `src/data/site.ts` (`site.url`) and `public/robots.txt`. Change all three if the domain changes.

## Sign-ups and analytics

Every "Join the waitlist" and "Book a demo" link leads to the form in the homepage's early-access section (`/#early-access`; `/#book-demo` opens it with a demo chosen). The form posts to `api/lead.ts`, a Vercel Function, which emails each sign-up to the team through [Resend](https://resend.com), with Reply-To set to the person who signed up. It needs these environment variables in Vercel (Settings, Environment Variables), then a redeploy:

| Variable | |
|---|---|
| `RESEND_API_KEY` | Required. Resend, API Keys. Until it is set the form says sign-ups aren't set up yet. |
| `LEAD_FROM` | A sender on a domain verified in Resend, e.g. `Synkro <signups@synkro.com>`. Without it Resend's test sender is used, which only delivers to the Resend account's own email. |
| `LEAD_TO` | Where sign-ups go (comma-separated for several). Defaults to `site.email`. |

To send demo requests to a booking page instead, set `bookingUrl` in `src/data/site.ts` to the Calendly or Cal.com link.

Analytics are Vercel Web Analytics: turn them on in the project's Analytics tab. Page views work on every plan; the custom events in `src/scripts/track.ts` are recorded on Pro plans only.

## Before launch

- [ ] Confirm the production domain and update the three places above.
- [ ] Decide the Synkro contact addresses (currently hello@ and contact@zenmusicgroup.com) and social profiles.
- [ ] Add Terms of Service and Privacy Policy pages (the footer links to the zenmusicgroup.com versions for now).
- [ ] Deploy to Vercel (framework preset: Astro, no extra configuration needed) and submit the sitemap in Google Search Console and Bing Webmaster Tools.
