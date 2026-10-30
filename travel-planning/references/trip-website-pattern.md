# Trip-presentation website pattern (sell-the-itinerary single-page HTML)

Session-proven pattern: after the PDF budget doc, the user wanted a VISUAL sales
page for the same data — 'visually serene, contrasting X with Y, present each
option with visuals and video, exact cost down-breaks, a couple of
c concepts/templates'.

## Deliver TWO concepts in one pass
Build 2 divergent layouts as self-contained HTML files (not three — user picks
fast between two):
- Concept A 'editorial': split hero, alternating warm/cool full-bleed bands,
  ledger under each vista, receipt rows with dotted leaders.
- Concept B 'immersive': one fixed page-wide gradient (desert→ocean), sticky
  horizon line, flip-cards (vista front / full ledger+day-by-day back),
  scroll-rail nav dots.
Let the user pick, then iterate the winner. Keep both files; the loser stays
as a part-harvest source. Give each destination its own accent (CSS `--accent`,
themed total bar) — same-template-every-section reads as lazy. When the user
calls the template stale, change TYPE plus EDGES plus LAYOUT GRAMMAR, not just
colours.

## Real media, no fabrication
- **Video**: web_search 'youtube watch <destination> 4K drone/cinematic' → real
  creator films. Embed via click-to-play modal: thumbnail =
  `https://i.ytimg.com/vi/<ID>/maxresdefault.jpg` (add onerror fallback), play
  injects `https://www.youtube-nocookie.com/embed/<ID>?autoplay=1`. Credit the
  creator on every panel; footer notes clicks earn the creator the view.
- **Per-event still photos**: Wikipedia REST summary API returns a rights-clean
  lead image:
  `https://en.wikipedia.org/api/rest_v1/page/summary/<Article>` →
  `.originalimage.source`. Rate limits hit fast (HTTP 429 after ~10 rapid
  calls) — sleep 2-4s between calls, retry up to 3x, cache results to a JSON
  manifest. Verify image TYPE: many articles return logos, maps, or space
  photos — delete those and re-source alternatives. For better hit rates use
  the Commons SEARCH API instead:
  `https://commons.wikimedia.org/w/api.php?action=query&format=json&generator=search&gsrnamespace=6&gsrsearch=<query>&gsrlimit=10&prop=imageinfo&iiprop=url|mime|size&iiurlwidth=1400`
  — filter `mime == image/jpeg`, title-blacklist
  `map|flag|coat of|logo|locator|chart|diagram|seal|stamp|svg`, size floor
  700×450, keep `thumburl`, and enforce a GLOBAL used-set across the whole
  page AND across pages of the same project ("using the same pictures more
  than once never"). onerror handler swaps the img for a caption chip so a
  dead URL never leaves a blank box.

## Iteration corrections that came from the user (expect the same shape)
- Kill the hero/intro — 'the destinations need to be the top of the page'.
- No budget-bracket labels ('$1K bracket') — order options CHEAPEST→DEAREST by
  grand total; the destination name is the title block.
- Vista/panel = TRUE half-half split (he corrected 'a bit more' → 'more' — go
  all the way to 1fr 1fr, not 1.15fr/.85fr).
- Per-day event images, hover-pop to enlarge (scale ~1.85 + shadow + zoom-in
  cursor).
- **ALL upgrades folded INTO the itinerary and the final costing** — his words:
  'we not doing the lower cost option ... include every upgrade as the final
  costing and into the schedule'. No 'level-up menus'; mark folded upgrades
  with ✦ in the ledger and write their activities into the day-by-day.

## Build discipline (the bugs that cost the session)
- Failed/blocked kernel cells leave STALE variables — every rebuild cell must
  be self-contained (re-load JSON manifests, redefine all data). Never trust
  prior cell state after an exception.
- Python f-strings cannot contain backslashes in expressions — build HTML by
  plain-string concatenation when the template needs quotes/escapes.
- Assemble pages by slicing real anchor positions from the file, not chained
  str.replace() (a replace-based assembly landed rows after </html>).
- After every build run the structural check: nav open/close counts, section
  open/close counts, div-balance = 0, rows-before-modal/footer order, ends
  with </html>, plus content assertions (stale strings absent, new totals
  present).
- Re-run the money sum-checker on the HTML too: regex the ledger amounts per
  section, sum, compare to the stated total. It caught 4 hand-set totals in
  one pass after upgrades were folded in.
- Verify interactions in the desktop preview where possible — but the pane
  only takes actions when the user is actually looking at it; if it refuses,
  fall back to disk-level structure checks and say what was and wasn't
  visually verified.
- Deliver to the Windows Desktop project folder AND keep the working copy in
  the workspace (single source of truth, copy out on every revision).

## Deploy verification (Cloudflare Pages, SPA-fallback trap)
- HTTP 200 does NOT prove a specific page exists — direct-upload Pages serves
  the root `index.html` as fallback for unknown paths. Grep the fetched page
  for a UNIQUE content marker (`<title>`, section id, total); a title match
  against the WRONG page is the failure signature.
- Deploy dir is additive — leftover files keep serving until removed. Cache-
  bust with `?cb=$(date +%s)` and grep the exact changed token.
