#!/usr/bin/env python3
# DON'T EDIT. Ask Jack.
# Checks the site before it is published. Changes nothing. Messages are meant
# to be read by a person: they say which file and what to fix.
import re, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
problems, notes = [], []

def front_matter(path):
    text = path.read_text(encoding="utf-8")
    m = re.match(r"^---\n(.*?)\n---\n", text, re.S)
    return (m.group(1) if m else ""), text

# 1. Both copies of the site address must match.
q = (ROOT / "_quarto.yml").read_text()
v = (ROOT / "_variables.yml").read_text()
a = re.search(r'site-url:\s*"([^"]+)"', q)
b = re.search(r'site_url:\s*"([^"]+)"', v)
if not a or not b or a.group(1) != b.group(1):
    problems.append("The site address in _quarto.yml and _variables.yml do not match. Ask Jack.")

# 2. Placeholder email still in place?
if "hello@example.com" in v:
    notes.append("_variables.yml still has the placeholder email (hello@example.com). Replace it before the site goes live.")

# 2b. Contact form key present?
if not re.search(r'web3forms_key:\s*"[0-9a-f-]{36}"', v):
    problems.append("_variables.yml: the contact form key (web3forms_key) is missing or looks wrong. Ask Jack.")

# 3. Every page: has a title, and photos named in event pages exist.
for p in sorted(ROOT.glob("**/*.qmd")):
    rel = p.relative_to(ROOT)
    if any(part.startswith((".", "_")) for part in rel.parts):
        continue
    fm, text = front_matter(p)
    if not fm:
        problems.append(f"{rel}: the top of the page (between the two --- lines) is missing.")
        continue
    if rel.name != "index.qmd" and not re.search(r"^title:", fm, re.M):
        problems.append(f"{rel}: this page has no title. Add a Title in the form at the top.")
    if rel.name == "reviews.qmd" and not re.search(r"^show_on_website:\s*[\"']?true", fm, re.M | re.I):
        notes.append("reviews.qmd: the Reviews tab is switched off, so it is not on the website.")
    if "SAMPLE" in fm.upper() or "SAMPLE" in p.name.upper():
        if rel.name == "index.qmd":
            notes.append(f"{rel}: the home page still shows sample photos. Swap in real ones.")
        else:
            notes.append(f"{rel}: this is a sample page. Delete it when real events are added.")
    if re.search(r"^packages:", fm, re.M):
        for blk in re.split(r"^  - name:", fm, flags=re.M)[1:]:
            if not re.search(r"^    price:", blk, re.M):
                notes.append(f"{rel}: the package {blk.splitlines()[0].strip()!r} has no price.")
    if re.search(r"^kind:\s*event", fm, re.M):
        for ph in re.findall(r"^\s*-\s*(\S*photos/[^\s]+)", fm, re.M):
            name = ph.strip("\"'").split("/")[-1]
            if not (ROOT / "photos" / name).exists():
                problems.append(f"{rel}: the photo '{name}' is listed but not found in the photos folder.")

# 4. Photo file types and sizes.
for f in sorted((ROOT / "photos").glob("*")):
    if f.suffix.lower() not in {".jpg", ".jpeg", ".png", ".webp"}:
        problems.append(f"photos/{f.name}: this file type won't show on the site. Use JPG, PNG or WEBP (iPhone HEIC photos need converting).")
    elif f.stat().st_size > 25 * 1024 * 1024:
        problems.append(f"photos/{f.name}: this photo is over 25 MB. Use a smaller export.")

# 5. Repository size: originals stay in git forever, GitHub wants it under about 1 GB.
total = sum(f.stat().st_size for f in (ROOT / "photos").glob("*") if f.is_file())
if total > 700 * 1024 * 1024:
    notes.append(f"The photos folder is {total // (1024*1024)} MB. GitHub works best under about 1 GB in total, so ask Jack before adding many more large photos.")

for n in notes:
    print("NOTE:   ", n)
for p in problems:
    print("PROBLEM:", p)
if problems:
    print(f"\n{len(problems)} problem(s) found. The site was not published.")
    sys.exit(1)
print("Checks passed." + (f" ({len(notes)} note(s) above.)" if notes else ""))
