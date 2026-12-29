"""Applies the on/off switches Emily sets in the CMS. Runs only in the GitHub build,
on a throwaway copy of the files, so nothing here changes the saved pages.

Reviews: the Reviews tab and page are left out of the website unless the Reviews
page has "show_on_website: true". The page itself stays in the repository, so it
is always available to edit in the CMS.
"""
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
page = ROOT / "reviews.qmd"

text = page.read_text(encoding="utf-8") if page.exists() else ""
m = re.match(r"---\s*\n(.*?)\n---", text, re.S)
fm = m.group(1) if m else ""
shown = re.search(r"^show_on_website:\s*[\"']?true[\"']?\s*$", fm, re.M | re.I) is not None

if shown or not page.exists():
    print("Reviews: shown on the website.")
else:
    cfg = ROOT / "_quarto.yml"
    q = cfg.read_text(encoding="utf-8")
    q2 = re.sub(r"^[ \t]*- text: \"?Reviews\"?\n[ \t]*href: reviews\.qmd\n", "", q, flags=re.M)
    if q2 == q:
        raise SystemExit("Could not find the Reviews tab in _quarto.yml to hide it. Ask Jack.")
    cfg.write_text(q2, encoding="utf-8")
    page.unlink()
    print("Reviews: hidden from the website (switch is off).")
