# Pricing Runbook — Partner 40th Trip (worked example, Sep 2026)

Worked example for the `travel-planning` SKILL.md patterns. All fares
verified 3 Sep 2026 via Google Flights for BNE depart 24 Mar 2027, return 30/31.
STALE BY DESIGN: fares and FX are session snapshots — re-verify before reuse;
the value is the method and the anchor-structure, not the numbers.

## Verified return fares (per adult)

- AKL (Air NZ/Jetstar) $662-705 — bag: Jetstar no / AirNZ 23kg — the global
  floor; proved NO international fits a $1K-for-2 bracket
- CHC (Qantas 5:55pm red-eye) $708pp, 23kg incl — red-eye works for trip windows
- VLI (Virgin direct) $667pp — bag in Choice tier only — 2h40m
- DPS (Batik direct) $863pp — 20kg incl — lands 11:30am same day
- NAN (Fiji Airways) $1,006-1,031pp — 23kg incl — 3h40m nonstop
- SIN (SQ nonstop 11:25pm) $1,495pp — incl — tightest bracket fit ($2,990 vs $3,000)
- KUL (MH nonstop) $1,245pp — incl
- TSV (Jetstar/Virgin) $255pp — no bag — domestic island gateway
- CNS (Virgin 8:40pm) $209pp — no bag — after-work departure

Rejected on caps: Nouméa $1,112pp · Norfolk $1,382pp (but the 24-30 return was
~$500 cheaper — date-flexibility lesson) · Hawaii $1,598-1,722pp · Tokyo
$1,479pp (+bags $3,128 busts $3K) · Tahiti (no BNE service those dates) ·
Dunedin $915pp / Invercargill $956pp (multi-stop, pricier than CHC for the
South Island plan).

## Verified anchor rates (operator pages, with validity)

- Reef Magic Cairns pontoon $325pp — rates "valid to 31 Mar 2027"
- Kuranda Scenic Railway + Skyrail $145.50pp — same validity
- Ocean Rafting Whitehaven $199pp (+$20 lunch, +$8 stinger)
- TranzAlpine same-day return NZ$219pp Scenic class (greatjourneysnz.com)
- Milford coach+cruise incl lunch NZ$274-292pp · Skyline gondola+luge NZ$99pp ·
  Onsen Hot Pools private 2-bather NZ$180 · TSS Earnslaw from NZ$58pp · Ko Tane
  hāngī NZ$165pp (willowbank.co.nz)
- Petronas Skybridge+deck RM127-140pp official
  (eticket2.petronastwintowers.com.my)
- Genting Awana SkyWay RM19 rtn std / RM29 glass online + Skytropolis ~US$23
- Fullers Waiheke NZ$62pp rtn walk-up (NZ$46 off-peak deal)
- America's Cup sailing NZ$210pp (exploregroup.co.nz) · Auckland Museum Māori
  experience NZ$35pp official — NOTE: a GetYourGuide reseller figure (NZ$62)
  was WRONG; prefer operator sites over resellers
- SeaLink Magnetic Island ferry $44pp rtn ($41.50 via app)
- Bali: villa US$90/nt (Dyana class) live · SOHAM couples 90min IDR 650k pp ·
  Prana Spa 2hr package IDR 2.895M · Penida day US$33pp group · Potato Head
  daybed min IDR 1.5M pp
- Vanuatu: Mele Cascades ~500 VUV entry · Ekasup ~15,000 VUV · round-Efate
  ~20,000 VUV · taxis 1,000-2,000 VUV · mains ~1,800 VUV (cite post-2024-quake
  context: tourism at 87% recovery, CBD reopened)

## Entry costs (verified)

NZeTA NZ$23 + IVL NZ$100 = NZ$123pp (~A$205/couple @ NZD 0.816-0.832) ·
Indonesia e-VOA IDR 500,000pp = A$79/couple (proposed rise to 750k — buffer) ·
Vanuatu + Fiji visa-free for AU passports · SG Arrival Card + KL MDAC free.

## FX (3 Sep 2026, open.er-api.com)

NZD→AUD 0.816 · SGD→AUD 1.098 · MYR→AUD 0.3455 · USD→AUD ~1.3914-1.3967 ·
IDR→AUD 0.0000589. Cross-check Xe/Wise; budget on the conservative end when a
plan sits near a cap.

## Session deliverable (v3 final)

`~/hermes-workspace/partner-40th-trip-FINAL.md` → PDF at
`/mnt/c/Users/Admin/Desktop/Partner-40th-Trip/Partner-40th-Trip-Options.pdf`.
Options: NZ South Island $6,676 · Cairns $5,789 · Port Vila $5,464 · Bali
Luxury $8,685 · Fiji $7,332 · KL $5,967 · Bonus Bangkok (ground $2,415
verified; flights not yet ticketed). All item lines [V]/[E] tagged; totals
machine-checked with `scripts/check_budget_doc.py`.

## Gotchas from the session

- Subagent ground-research lanes are flaky (2 of 3 timed out at 600s; one
  produced a full dataset). Budget for doing the verification yourself with
  batched web_extract — it is fast and reliable.
- Full delegated sweep batches can die wholesale on provider rate limits
  (HTTP 429); the one that completed delivered complete, well-sourced JSON.
- GetYourGuide-style reseller pages can be stale vs operator sites — always
  prefer the operator's own page.
- Google Flights pages cache-empty sometimes; retry + reformat the URL before
  declaring a route unpriced.
