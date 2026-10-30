# Google Flights via web_extract (no browser needed)

The shared browser harness is often down (`chrome-not-running`), but Google Flights results pages extract cleanly with `web_extract`. Verified working 2026-09-03.

## URL pattern

```
https://www.google.com/travel/flights?q=Flights%20from%20BNE%20to%20<CODE>%20on%20YYYY-MM-DD%20through%20YYYY-MM-DD&curr=AUD&hl=en-AU&gl=AU&ceid=AU:en
```

- Dates: `on D through D` = round trip search, both dates explicit.
- `curr=AUD` forces the display currency.
- Adding ` round trip` to the query and the AU locale params improved hit rate on some routes.

## Parsing the response

Useful markers, in rough order of trust:

- `Cheapest\nfrom\nA$X` — the route's floor (may include 2-stop junk fares).
- `From X Australian dollars round trip total.` + the sentence that follows names airline, stops, layover — the cleanest per-itinerary record.
- `A$X\nround trip\nDeparture Wed, Mar 24` blocks — individual itineraries with date confirmation.
- `Prices are currently typical/high` — price-insight context worth echoing in deliverables.

Watch: results pages sometimes come back EMPTY (title present, no fares) — cache-flaky. Retry once; if still empty, try the other return date or locale variant. Truncated pages save full text to the web-cache dir (`Full text saved to: ...`) — read that file for the cut middle.

## Bag fees (verified 2026-09-03)

- Jetstar: checked bag NOT included on Starter; pre-paid online cheapest (~A$45-60/sector domestic); airport price first 20kg AUD $120 domestic / $170 international. From 15 Jan 2026 airport allowance is 20kg.
- Virgin Australia international (Bali/Fiji/Vanuatu/Samoa/Queenstown): Choice/Flex/Business include 23kg; Lite = no bag. Buy the tier with bags.
- Fiji Airways: standard international economy includes 23kg (Lite excludes). US/Hawaii routes differ.
- Batik Air (AU-Bali): economy includes 20kg.
- Malaysia Airlines / Singapore Airlines: bags included.
- Air NZ Tasman: 23kg included on most economy fares.

## Entry/visa anchors (verified 2026-09-03)

- NZ: NZeTA NZ$23 (web) / NZ$17 (app) + IVL NZ$100 = NZ$123pp. Official: immigration.govt.nz.
- Indonesia e-VOA: IDR 500,000pp, extendable once. Official: evisa.imigrasi.go.id. A 2026-27 rise to IDR 750k was proposed — buffer for it.
- Vanuatu: visa-FREE 30 days for AU passports, no cost.
- Fiji: visa-free, no departure tax (in fare).
- Malaysia MDAC + Singapore Arrival Card: free, online.

## FX (free, no key)

`https://open.er-api.com/v6/latest/NZD` → `rates.AUD`. Pull on build day; cite the date. Cross-check big numbers against Xe/Wise — open.er-api vs Wise differed ~2% on NZD (0.816 vs 0.832) on 3 Sep 2026; use the conservative end in client-facing budgets.
