#!/usr/bin/env python3
"""Consistency checker for travel-sweep budget documents.

Verifies, per itinerary section in a markdown deliverable:
  1. The item lines (format: '- Name - **$X** - [V/E] ...') sum to the stated
     GROUND TOTAL.
  2. GROUND TOTAL + flights line = GRAND TOTAL.
  3. Optionally: no markdown tables present (user rejects tables in PDFs),
     no unfilled '$[' placeholders, and stale strings absent.

Usage:  python3 check_budget_doc.py FINAL.md --stale 'MAGNETIC|AUCKLAND' \
            --expected '6,676 5,789 5,464'
Exit 0 = all consistent; exit 1 = any mismatch (prints the failing section).

Adapt the two regexes at the top if a document uses different line formats —
then re-run; do NOT hand-tune totals to satisfy a broken parse.
"""
import argparse, re, sys

ITEM = re.compile(r'—\s\*\*\$(\d[\d,]*)\*\*\s—\s\[(?:V|E)')
FLIGHT = re.compile(r'strict cap\)\s[^\n]*?=\s\*\*\$(\d[\d,]*)\*\*|strict cap\):\*\*\s[^\n]*?=\s\*\*\$(\d[\d,]*)\*\*|\*\*Flights\s\(strict cap\):\*\*\s\$(\d[\d,]*)\s+total')
GROUND = re.compile(r'GROUND TOTAL:\s\$(\d[\d,]+)')
GRAND  = re.compile(r'GRAND TOTAL:\s\$(\d[\d,]+)')


def n(x): return int(x.replace(',', ''))


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument('path')
    ap.add_argument('--stale', help='regex of strings that must NOT appear')
    ap.add_argument('--expected', help='space-separated grand totals expected')
    a = ap.parse_args()
    doc = open(a.path, encoding='utf-8').read()
    ok = True

    sections = re.split(r'\n(?=# [^\n]*OPTION)', doc)
    for s in sections:
        if not (s.startswith('# ') and 'OPTION' in s[:60]):
            continue
        title = s.split('\n')[0][2:52]
        items = [n(x) for x in ITEM.findall(s)]
        fl = FLIGHT.search(s)
        gnd, grd = GROUND.search(s), GRAND.search(s)
        if not (items and fl and gnd and grd):
            print(f'PARSE MISS  {title!r}  items={len(items)} flights={bool(fl)} ground={bool(gnd)} grand={bool(grd)}')
            ok = False
            continue
        g, f = sum(items), n(next(x for x in fl.groups() if x))
        stated, grand = n(gnd.group(1)), n(grd.group(1))
        good = (g == stated) and (g + f == grand)
        ok &= good
        print(f"{title:<50} ground {g:>7,}/{stated:>7,}  grand {g+f:>7,}/{grand:>7,}  {'OK' if good else 'FAIL'}")

    tables = sum(1 for l in doc.split('\n') if l.strip().startswith('|'))
    ph = doc.count('$[')
    if tables or ph:
        print(f'FORMAT: table lines={tables} placeholders={ph} -> FAIL')
        ok = False
    if a.stale:
        stale = re.findall(a.stale, doc, re.I)
        if stale:
            print(f'STALE STRINGS PRESENT: {sorted(set(stale))}')
            ok = False
    if a.expected:
        found = set(re.findall(r'GRAND TOTAL:\s\$([\d,]+)', doc))
        missing = [e for e in a.expected.split() if e not in found]
        if missing:
            print(f'MISSING EXPECTED GRAND TOTALS: {missing}')
            ok = False
    print('ALL CONSISTENT: OK' if ok else 'ALL CONSISTENT: FAIL')
    return 0 if ok else 1


if __name__ == '__main__':
    sys.exit(main())
