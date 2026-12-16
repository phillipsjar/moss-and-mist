# Moss & Mist site (technical notes for Jack and future agents)

Quarto website, hosted on GitHub Pages, built by GitHub Actions on every push to `main`. Editors use Pages CMS (`.pages.yml`) in a browser. See `EDITING.md` for the plain-language guide Emily uses.

## How it is put together
- `_quarto.yml`: site config. `site-url` must equal `site_url` in `_variables.yml` (`scripts/check.py` enforces this).
- `theme-forest.scss` (dark, shown first) and `theme-sage.scss` (light): colour variables only. All layout is in `_rules.scss`. The navbar has a light/dark switch. To make light the default, list `light:` before `dark:` in `_quarto.yml`.
- `filters/site.lua`: builds package cards, review cards and event photo grids from the form fields in each page's front matter: `packages`, `reviews`, `photos` (events) or `photo` (About). It deliberately does not rely on a `kind:` field, because Pages CMS rewrites front matter.
- `scripts/prepare_photos.py`: runs before render. Only when `CI=true` (GitHub) it shrinks `photos/*` to 1800 px and strips GPS/camera data. Locally it does nothing, so originals are safe.
- `scripts/check.py`: preflight run in Actions. Plain-language failures.
- Contact form: Web3Forms (free plan, 250 submissions a month) posts to Emily's Gmail using the access key `web3forms_key` in `_variables.yml`. The key is public by design and was requested against the tadpology.com address, so request a new one when the domain changes. No copy goes to the sender (decided: email only for now). FormSubmit.co was tried first and its server hung, so it was dropped.
- Fonts are self-hosted (OFL) in `assets/fonts/`.

## Placeholders to replace before launch
- `contact_email` in `_variables.yml` is Emily's Gmail for now; swap for a domain address once the domain exists.
- Everything marked PLACEHOLDER or SAMPLE (pages, sample events, sample photos `photos/sample-*.jpg`).
- `site-url` / `site_url` when the real domain arrives; add a `CNAME` file and list it under `project.resources`.

## Hosting
Project repo, so it appears at `https://tadpology.com/<repo>/` while tadpology.com is the custom domain on the user site. Keep links relative; no root-absolute `/assets/...`.
