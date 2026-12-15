#!/usr/bin/env python3
# DON'T EDIT. Ask Jack.
# Runs automatically before the site is built.
# On GitHub (CI=true) it shrinks every photo in photos/ to a web size and strips
# location and camera data. On a personal computer it changes nothing, so
# original photos are never touched.
import os, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PHOTOS = ROOT / "photos"
MAX_EDGE = 1800
EXTS = {".jpg", ".jpeg", ".png", ".webp"}

def main():
    if os.environ.get("CI") != "true":
        print("prepare_photos: not on GitHub, leaving photos alone.")
        return
    try:
        from PIL import Image, ImageOps
    except ImportError:
        sys.exit("prepare_photos: Pillow is missing. The build setup needs 'pip install pillow'.")
    done = 0
    for p in sorted(PHOTOS.iterdir()) if PHOTOS.exists() else []:
        if p.suffix.lower() not in EXTS:
            continue
        im = Image.open(p)
        im = ImageOps.exif_transpose(im)       # fixes sideways phone photos
        if max(im.size) > MAX_EDGE:
            im.thumbnail((MAX_EDGE, MAX_EDGE), Image.LANCZOS)
        if im.mode == "P":
            im = im.convert("RGBA")
        clean = Image.new(im.mode, im.size)    # new image = no GPS or camera tags
        clean.paste(im)
        if p.suffix.lower() in (".jpg", ".jpeg"):
            clean.convert("RGB").save(p, "JPEG", quality=84, optimize=True)
        elif p.suffix.lower() == ".png":
            clean.save(p, "PNG")
        else:
            clean.save(p, "WEBP", quality=84)
        done += 1
    print(f"prepare_photos: resized {done} photo(s).")

main()
