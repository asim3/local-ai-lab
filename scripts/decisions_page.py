#!/usr/bin/env python3
"""Build the decisions review page from DECISIONS.md.

Rows whose first cell is H<n> (from the handover), D<n> (Claude's own) or
O<n> (the owner's to decide) become the page's items. The page itself is
scripts/decisions-page.html; the answers live in the artifact's database.

Usage: python3 scripts/decisions_page.py [out.html]   (default build/decisions.html)
"""
import datetime, json, re, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
KINDS = {"H": "handover", "D": "claude", "O": "owner"}
ROW = re.compile(r"^\|\s*([HDO])(\d+)\s*\|\s*(\d{4}-\d{2}-\d{2})\s*\|(.*)\|(.*)\|\s*$")

items = []
for line in (ROOT / "DECISIONS.md").read_text(encoding="utf-8").splitlines():
    m = ROW.match(line)
    if m:
        items.append({"id": m[1] + m[2], "kind": KINDS[m[1]], "date": m[3],
                      "text": m[4].strip(), "why": m[5].strip()})
if not items:
    sys.exit("no decisions found in DECISIONS.md")

out = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "build" / "decisions.html"
page = (ROOT / "scripts" / "decisions-page.html").read_text(encoding="utf-8")
page = page.replace("__DATA__", json.dumps(items, ensure_ascii=False).replace("<", "\\u003c"))
page = page.replace("__BUILT__", datetime.date.today().isoformat())
out.parent.mkdir(parents=True, exist_ok=True)
out.write_text(page, encoding="utf-8")
print(f"{out}: {len(items)} decisions")
