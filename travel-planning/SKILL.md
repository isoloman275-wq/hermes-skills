---
name: travel-planning
description: Verified trip budgets, itinerary sweeps, trip websites
version: 2.0.0
metadata:
  hermes:
    tags: [travel, flights, budgets, itineraries, research, verification, websites]
---

# Trip planning, budget sweeps & trip-package websites (verified prices)

Umbrella for every travel ask: pricing a trip, comparing destinations across
budgets, building itinerary + budget deliverables (PDF), and building the
companion trip-package website. The user's standing mandate: **prices must be
accurate, no guessing** — every structural number cites a live source, every
estimate explicitly labelled. The whole pipeline is also a sellable client
product: dates/budget/interests in → deployed, priced, shareable site out.

## 1. Flight verification (the strict constraint — do this first)

- Google Flights renders server-side text for `web_extract` — no browser
  needed. URL pattern (URL-encode the query):
  `https://www.google.com/travel/flights?q=Flights%20from%20<ORG>%20to%20<DST>%20on%20YYYY-MM-DD%20through%20YYYY-MM-DD&curr=AUD&hl=en-AU&gl=AU&ceid=AU:en`
- Pages are cache-flaky: a route can return EMPTY. Retry once; then re-request
  with the `hl/en/gl/ceid` suffix or parse the saved markdown cache file
  before concluding "no data". Batch 3-5 routes per call (tool caps at 5 URLs).
- Extract the CHEAPEST round-trip per-adult fare for the EXACT dates; multiply
  by party size yourself. Budget math = fares × pax + bags + entry visas.
- **Date-shift probe is real money**: shifting a return by one day moved some
  routes $100-500pp while others barely moved. Check BOTH candidate return
  days before bracketing a route.
- **Bag fees are NEVER in the fare and decide brackets.** Verify per airline:
  Jetstar domestic Starter = no bag (~AUD 50-65/sector pre-paid; airport
  walk-up 2-3×), Virgin Pacific Lite = no bag / Choice = 23kg, Batik BNE-DPS =
  20kg incl, Fiji Airways/SQ/MH/AirNZ = bag incl. Prepay bags at booking.
- **Bracket physics for 2 pax**: per-person fare must be ≤ cap/2. On Tasman
  routes nothing international fits a $1,000-for-two cap (floor observed
  ~A$660pp) — say so plainly and restructure brackets (domestic carries the
  no-frills tier) rather than fudging. Verify the route floor before assigning
  destinations to brackets.

## 2. Ground costs & entry

- Anchor activities at operator/official sites, hotels at booking-aggregator
  ranges, transfers at shuttle-operator sites. Many operators publish rates
  with explicit validity ("valid to 31 Mar 2027") — cite it; it is gold for
  far-future trips. Prefer operator pages over resellers (a GetYourGuide
  figure was stale/wrong once).
- Inter-city transfers and island bookings (catamarans, scenic rail, small-
  market tours) are structural costs that make-or-break tight caps — verify
  them first, and they lead the booking order.
- Visas/entry, verified current each time: NZeTA+IVL NZ$123pp, Indonesia e-VOA
  IDR 500k (rise proposed — buffer), Vanuatu/Fiji/Cook Islands visa-free for AU
  passports, SG Arrival Card + KL MDAC free.
- FX live at build time: `https://open.er-api.com/v6/latest/<BASE>` (free, no
  key) + Xe/Wise cross-check. Sources differ 1-2%; when a plan sits near a cap
  budget on the conservative end, and cite the pull date.

## 3. Ledger discipline (the core skill)

- Tag EVERY line `V` (live-verified at source) / `E` (clearly-labelled
  estimate, with the verified range it sits in) / `~` (indicative). Never let
  an estimate masquerade as verified; every deliverable ends with an honesty
  ledger.
- **Machine sum-check is mandatory after EVERY ledger change**: regex out the
  amounts, re-sum, compare to stated totals. Hand-set totals WILL drift — the
  checker has caught real arithmetic errors on every build.
- **Two ledger patterns — never mix them**: (a) flights as lead `<b>` row,
  item rows exclude flights, grand = flights + items; (b) flights as one item
  row, grand = sum of all rows. Mixing checkers double-counts flights and
  produces false FAILs that look like page bugs — root-cause before re-trimming.
- Pad to budget via an explicit visible Buffer line, or fold real upgrade
  lines (✦) — never silently restate a total.
- **Never hand-patch a structured deliverable with chained str.replace()**
  once earlier patches changed headers/anchors — anchors go stale and whole
  blocks get silently eaten. Rebuild the whole document in ONE deterministic
  write from a data structure; keep the emitter re-runnable so "swap option N"
  is a data edit.
- Meet the budget honestly: under the floor, SPEND the slack on real upgrades
  (better room, extra tour, spa) — padded buffers look lazy, visible upgrades
  look generous. Same trip at two budgets = one build, two ledger tiers (hotel
  class + private-vs-shared transport; every experience stays scheduled).
- Long-haul honesty: if the return lands a day past the stated window, say so
  on the page and offer the trim option. Reject in-writing which destinations
  busted which caps and with what fare — it earns trust and prevents
  relitigating.

## 4. Deliverables

- **PDF**: list-ledger format, NO tables (the user rejects md→pdf tables
  outright — they never render right). Convert, then verify with pypdf: page
  count, probe strings (section names, every grand total), AND stale-text
  absence (old destination names, superseded totals). One stale number in a
  delivered PDF is a trust hit. Deliver to the Windows Desktop project folder.
- **Website companion** for sell-it deliverables (visuals, video, per-day
  images): see `references/trip-website-pattern.md` for the build pattern,
  design rules, and build-discipline bugs. Deploy via Cloudflare Pages direct
  upload — a DEDICATED personal/client project per site, never into business
  projects. SPA-fallback trap: HTTP 200 does NOT prove a page exists — grep
  the fetched page for a UNIQUE content marker; cache-bust with `?cb=$(date
  +%s)` and grep the exact changed token before saying it's live.
- **Chat summary**: one table + picks.

## 5. Presentation preferences (standing, user-corrected)

- Destinations ARE the top of the page/document — no hero, no intro.
- No budget-bracket labels ("$1K bracket") anywhere; destination name is the
  title block, a kicker line carries dates/region.
- Order options cheapest → dearest by grand total; nav carries prices.
- **ALL upgrades folded INTO the schedule and the final costing** (✦ rows) —
  not a separate "level-ups" menu. "What you see scheduled is what you pay."
- True 50/50 vista/panel split; day-photos pop on hover (scale ~1.85 + shadow,
  zoom-in cursor).
- Remove superseded content fully — he notices stale lines.
- Itinerary shape that lands: pamper anchor, one scenic showpiece, ONE
  adventure max, one cultural pick, cheap-eat gems + 2 nicer dinners, one
  proper booze night; never a fitness-heavy or early-start-heavy day stack.
  Map every option against the brief in a match-check section.
- Tab `<title>` short and personal; design codenames never user-facing; never
  state a minor's age on a client page ("daughter", not "15-year-old").

## 6. Build, don't propose

"Can you do X at $Y" is a build instruction, not a feasibility question. Build
the artifact, verify it, show the URL, note trade-offs in the artifact itself.
Adding a variant to a live site: insert after the user-named anchor, add the
nav link, run the sum-checker on the new section, redeploy, cache-bust + grep.

## 7. Research ops

- Dispatch ≤3 parallel research agents (larger batches hit provider rate
  limits — a 6-way batch lost 5 of 6 to HTTP 429). Briefs must demand live
  source URLs and NO GUESSING.
- Agents cap ~600s; split long briefs. Partial results are recoverable: mine
  `~/.hermes/cache/delegation/live/<deleg_id>/task-N.log` for computed output.
- Prefer a few verified anchor prices you pull yourself over waiting on agents
  for everything.

## Code gotchas

- Python f-strings cannot contain backslashes in expressions — build HTML rows
  by plain concatenation.
- A failed execute_code cell leaves stale kernel variables — every rebuild
  cell is self-contained (re-read inputs from disk, redefine helpers); a
  failed cell can also silently skip earlier `write_file` calls in the same cell.
- Keep structured data (options, costs, video IDs, image URLs) in JSON beside
  the HTML; regenerate derived HTML from the data.

## Support files

- `references/pricing-runbook.md` — worked-example fares, operator anchor
  rates, entry costs, FX snapshot (dates matter — re-verify before reuse).
- `references/trip-website-pattern.md` — the presentation-website build:
  two-concept workflow, real-media sourcing, iteration corrections, build checks.
- `scripts/check_budget_doc.py` — the re-sum checker for budget documents:
  `python3 scripts/check_budget_doc.py FINAL.md --stale '<regex>' --expected
  '<totals>'`. Exit 1 = fix the doc, never hand-tune to satisfy the parser.
- `references/google-flights-web-extract.md` — URL patterns + parsing notes.
- `references/2026-09-partner-40th-sweep.md` — full worked example of a
  6-destination sweep (brackets, rejections, final verified numbers).
