# Moss & Mist site (technical notes for Jack and future agents)

Quarto website, hosted on GitHub Pages, built by GitHub Actions on every push to `main`. Editors use Pages CMS (`.pages.yml`) in a browser. See `EDITING.md` for the plain-language guide Emily uses.

## How it is put together
- `_quarto.yml`: site config. `site-url` must equal `site_url` in `_variables.yml` (`scripts/check.py` enforces this).
- `theme-forest.scss` (dark, shown first) and `theme-sage.scss` (light): colour variables only. All layout is in `_rules.scss`. The navbar has a light/dark switch. To make light the default, list `light:` before `dark:` in `_quarto.yml`.
- `filters/site.lua`: builds package cards, review cards and event photo grids from the form fields in each page's front matter: `packages`, `reviews`, `photos` (events) or `photo` (About). It deliberately does not rely on a `kind:` field, because Pages CMS rewrites front matter.
- `scripts/prepare_photos.py`: runs before render. Only when `CI=true` (GitHub) it shrinks `photos/*` to 1800 px and strips GPS/camera data. Locally it does nothing, so originals are safe.
- `scripts/check.py`: preflight run in Actions. Plain-language failures.
- Contact form: Web3Forms (free plan, 250 submissions a month) posts to Emily's Gmail using the access key `web3forms_key` in `_variables.yml`. The key is public by design and was requested against the tadpology.com address. If submissions stop arriving after the move to mossandmistevents.com, request a new key for the new address. No copy goes to the sender (decided: email only for now). FormSubmit.co was tried first and its server hung, so it was dropped.
- Fonts are self-hosted (OFL) in `assets/fonts/`.

## Placeholders to replace before launch
- `contact_email` in `_variables.yml` is `emily@mossandmistevents.com` (shown on the Contact page; Cloudflare Email Routing forwards it to Emily's Gmail). The form itself delivers to the Gmail the Web3Forms key was requested with.
- Everything marked PLACEHOLDER or SAMPLE (pages, sample events, sample photos `photos/sample-*.jpg`).

## Hosting
Project repo with its own custom domain, `mossandmistevents.com` (set in the repo's Settings > Pages, since the site is deployed by Actions and a CNAME file is ignored). `site-url` and `site_url` are `https://mossandmistevents.com/`. Keep links relative; no root-absolute `/assets/...`. The old address `tadpology.com/moss-and-mist/` redirects to the new domain once the custom domain is set.

## Page layout notes
- The Home, Contact and Thank-you pages are built by `filters/site.lua` from their form fields (the contact form markup lives in the filter and reads the email, key and address from `_variables.yml`). Pages CMS drops anything it does not know about, so every visible word is a declared field in `.pages.yml`.
- The gallery listing settings live in `gallery/_metadata.yml`, not in the page, so saving the Gallery page in the CMS cannot erase them.
- The Reviews tab is controlled by `show_on_website` in `reviews.qmd` (a CMS checkbox). `scripts/apply_switches.py` runs in the GitHub build only, on the throwaway checkout: if the switch is not `true` it removes the Reviews entry from `_quarto.yml` and deletes `reviews.qmd` before rendering. Local previews always show everything.
