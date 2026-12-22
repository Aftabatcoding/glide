# Glide — Gumroad launch kit

Everything you need to list Glide on Gumroad: product copy, legal pages, the buyer-facing
README that ships inside the zip, image assets, pricing math, launch posts, support
replies, and a field-by-field checklist.

## Read this first

Glide is currently an **unsigned Early Access alpha (M2, 0.1.0)**. CI proves it compiles,
passes its tests and assembles a universal app; nobody has yet run the Settings panel on a
physical Mac, and the build is not notarized. That is why this kit ships **two listing
variants**:

| Variant | Use when | Price |
|---|---|---|
| **Early Access (recommended now)** | Today — unsigned alpha, QA pending | Pay what you want, **$0 minimum**, suggested **$9** |
| **Paid 1.0** | Only after notarized release + human QA on a real Mac (`RELEASE.md`) | **$12** one-time |

Do not paste the paid 1.0 copy while the build still requires `xattr` to open. It promises
a signed, verified app.

## What's in this folder

| File | What it's for |
|---|---|
| `checklist.md` | Step-by-step Gumroad setup and publish checklist |
| `listing/product-fields.md` | Every Gumroad field filled in: name, URL, summary, price, tags, content-page intro, receipt note |
| `listing/description-early-access.md` / `.html` | Listing description to use **now** (open the `.html` in a browser, copy, paste into Gumroad's editor) |
| `listing/description-paid-v1.md` / `.html` | Listing description for the notarized paid release (gated — read the editor note) |
| `listing/pricing-and-fees.md` | Fee math (direct vs Discover vs PWYW), payout thresholds, price recommendations |
| `listing/faq.md` | Product FAQ (paste as a section or keep for support) |
| `legal/EULA.md` | End User License Agreement (also shipped as `LICENSE.txt`) |
| `legal/PRIVACY.md` | Privacy Policy (also shipped as `PRIVACY.txt`) |
| `legal/REFUND.md` | 30-day refund policy |
| `delivery/READ-ME-FIRST.txt` | Buyer-facing install, settings, button binding, troubleshooting and uninstall guide — included in the zip |
| `delivery/LICENSE.txt`, `delivery/PRIVACY.txt` | Plain-text legal files included in the zip |
| `assets/cover-2560x1440.png`, `cover-1280x720.png` | Gumroad cover image (1280×720 recommended, PNG, < 50 MB) |
| `assets/thumbnail-1024x1024.png`, `thumbnail-600x600.png` | Gumroad thumbnail (square, ≥ 600×600, < 5 MB) |
| `assets/image-specs.md` | Image/video specs, screenshot shot list, AI prompts, replacement guidance |
| `assets/make-images.py` | Script that generated the cover/thumbnail (edit + re-run to tweak) |
| `assets/glide-teaser-16x9.mp4` / `.mov` | 8-second, 1080p product teaser (H.264, silent). MP4 for social, MOV for a Gumroad video cover |
| `assets/glide-teaser-poster.png` | 1920×1080 poster still from the teaser's end card |
| `assets/make-teaser.py` | Script that rendered the teaser (Pillow + bundled ffmpeg) |
| `launch/launch-kit.md` | Launch posts for X, LinkedIn, Reddit, HN, Product Hunt, email |
| `launch/teaser-post.md` | Ready-to-post copy written for the 8-second teaser, plus alt text and posting notes |
| `support/canned-replies.md` | Ready replies for Gatekeeper, Accessibility, refunds, bug reports |
| `dist/` (gitignored) | Where the ready-to-upload zip is downloaded (`Glide-0.1.0-macOS-universal.zip`) |

## Publish in about 20 minutes (Early Access path)

1. **Get the upload file.**
   - Push this repo; wait for the green `test` job in GitHub Actions.
   - Download the **`Glide-macOS-zip`** artifact from the latest green run, unzip it once,
     and keep `Glide-0.1.0-macOS-universal.zip`. (Or, if you already downloaded it into
     `gumroad/dist/`, use that file directly.)
   - Do **not** upload the raw `Glide-unsigned` artifact — it lacks the README, sample
     config and legal files.
   - If a notarized tag release exists (`v*`), upload `Glide.dmg` from the GitHub Release
     instead — and switch to the paid-v1 copy only after QA is done.
2. **Create the Gumroad product** following `checklist.md` and `listing/product-fields.md`.
3. **Paste the description** from `listing/description-early-access.html` (open in browser →
   Select All → Copy → paste into Gumroad's description editor).
4. **Upload the cover + thumbnail** from `assets/`. Optionally add
   `assets/glide-teaser-16x9.mov` as a later cover (keep the image first), and use the MP4
   when you post on social.
5. **Set price** to Amount **$0**, enable *Allow customers to pay what they want*, set
   Suggested Amount **$9** (see `listing/pricing-and-fees.md`).
6. **Preview, test-checkout, publish**, then post using `launch/launch-kit.md`.

Before charging real money for a paid release, complete the human QA list in `RELEASE.md`
and the signing/notarization setup (Apple Developer Program, 6 repo secrets).

## Notes

- The legal documents here are practical templates written for this product, not legal
  advice. Have a lawyer review them if you want certainty; add your legal name/entity and
  jurisdiction if you have one.
- No real Mac screenshots exist yet because the app was developed on Windows. The cover,
  thumbnail and teaser in `assets/` are generated graphics/illustrations, not fabricated UI
  screenshots or app footage. Replace or extend them with real screenshots and a screen
  recording once you can run Glide on a Mac.
- Glide is an independent app built on Apple's public APIs. It is not affiliated with or
  endorsed by Apple. Do not use Apple logos or Mac Mouse Fix assets/name in marketing.
