# Image specs and screenshots

## Gumroad image requirements (checked December 2026)

| Asset | Minimum / recommended | Limits | Notes |
|---|---|---|---|
| Cover image | **1280 × 720 px** (16:9), at least 72 DPI | PNG, JPG or GIF, under **50 MB**, up to **8 covers** | The first cover is what buyers see on the product page. Gumroad recommends an image (not a video) first; images over 4096 px on the long side are auto-resized. |
| Thumbnail | **At least 600 × 600 px**, square | Square JPG/PNG/GIF, under **5 MB** (API rule) | Shown in buyers' libraries, Gumroad Discover and your profile. Optional but recommended. |

Sources: Gumroad Help "Adding cover and thumbnail images" (gumroad.com/help/article/60-adding-a-cover-image), Gumroad API thumbnail rules, and Gumroad's file-size help page.

## Files in this folder (ready to upload)

| File | Size | Use |
|---|---:|---|
| `cover-2560x1440.png` | 363 KB | **Upload this as the cover.** Same 16:9 composition at 2× for sharpness. |
| `cover-1280x720.png` | 219 KB | Same cover at Gumroad's base recommendation (for previews/other channels). |
| `thumbnail-1024x1024.png` | 158 KB | **Upload this as the thumbnail.** 2× source. |
| `thumbnail-600x600.png` | 106 KB | Minimum-size square version. |
| `make-images.py` | — | Regenerates all four images (Pillow). Edit colors/text/layout and run `python gumroad/assets/make-images.py`. |

The artwork is original generated graphics: a dark navy gradient, the Glide wordmark, a generic
mouse with a blue scroll wheel and side buttons, and a glowing cyan→blue→violet wave with
faint detent ticks. It deliberately avoids Apple logos and contains no fake UI screenshots.

## Video teaser (ready to upload)

| File | Specs | Use |
|---|---|---|
| `glide-teaser-16x9.mp4` | H.264, 1920×1080, 30 fps, 8.0 s, no audio, ~0.9 MB | X, Reddit, Product Hunt, YouTube and any MP4-friendly surface |
| `glide-teaser-16x9.mov` | Same H.264 stream in a MOV container | Gumroad video cover (Gumroad accepts MOV for covers) |
| `glide-teaser-poster.png` | 1920×1080 still from the end card | Video poster, or an extra cover image |
| `make-teaser.py` | — | Re-renders all three: `python gumroad/assets/make-teaser.py` |

What it shows: for the first 4.6 s, two cards receive identical wheel ticks — the left one
scrolls in hard steps (plain macOS wheel behaviour), the right one glides with momentum.
Caption: "same wheel. different feel." The last 3.4 s dip through the background to the
brand cover with a slow push-in, a light sweep and the status dot pulsing, then fade out so
the clip loops.

This is an **illustration, not app footage**: the cards are abstract text bars, not a fake
macOS window or a mockup of Glide's Settings panel. Keep it that way until a real screen
recording exists. A 5–10 s capture of a real page scrolling (stepped vs smoothed) will
outperform it — record one once Glide runs on a Mac.

Gumroad: keep an image as the **first** cover (Gumroad recommends an image first); add the
MOV as a later cover if you want motion on the product page. Post the MP4 on social.

## Screenshot shot list (capture on a real Mac when available)

Real UI screenshots will outperform graphics on the product page once the Settings panel has
been visually QA'd. Capture at Retina resolution (2560-wide or similar), crop to 16:9
(1280×720 minimum), use a clean desktop with no personal information in the menu bar, and
never mock up UI that doesn't exist.

1. **Menu-bar menu open** — status item "Glide ●" with its menu: "Glide is active",
   "Settings… (⌘,)", separator, "Quit Glide".
2. **Feel tab** — Default scope selected, sliders visible, direction control, Reset button.
3. **Profiles tab** — one profile added for a running app (e.g. Figma) showing the detail
   label, Add / Edit / Remove controls.
4. **Calibration tab** — one or two answers selected, preview text, Apply/Reset, and the
   scrollable Test Pad visible.
5. **Config example** — optional: a clean terminal/editor view of `config.json` with the
   sample bindings, or a simple before/after diagram (stepped line vs smooth curve).

Upload order suggestion: cover art first, then real screenshots 1–4 as covers 2–5. Replace
screenshots whenever the Settings UI changes.

## Optional AI-generated cover prompts (if you want a more illustrative style)

Generate the image **without text**, then overlay the "Glide" wordmark and tagline yourself
(Pillow, Figma, Keynote, Canva) so spelling is exact and the brand stays consistent.
Do **not** ask for Apple logos, Magic Mouse replicas, or anyone else's app UI.

- **Cover prompt (16:9):** "Minimal premium product banner for a macOS mouse-scrolling
  utility. Deep navy-to-indigo gradient background, soft blue glow. On the right, a sleek
  generic dark computer mouse with a glowing blue scroll wheel and two small teal side
  buttons, floating slightly, viewed from the front at a gentle angle. A luminous smooth
  wave of cyan-to-violet light flows behind the mouse from left to right. Generous dark
  negative space on the left for a title. Clean modern tech aesthetic, soft gradients,
  subtle glow, no text, no logos, no Apple logo, no watermark. 16:9."
- **Thumbnail prompt (1:1):** "Square app-style icon artwork on a deep navy gradient with a
  faint blue glow. Centered minimal dark mouse scroll wheel with glowing blue rim and one
  smooth cyan-to-violet light ribbon flowing horizontally behind it. Bold, simple silhouette
  that reads at small sizes, no text, no logos, no Apple logo, no watermark. 1:1."
- After generating, run the images past the checks below.

## QA checklist for any cover/thumbnail

- [ ] Cover is 16:9, at least 1280×720, under 50 MB, PNG/JPG/GIF.
- [ ] Thumbnail is square, at least 600×600, under 5 MB.
- [ ] Product name spelled exactly "Glide", tagline spelled correctly.
- [ ] Readable at small size (thumbnail at ~100–150 px; cover on a phone).
- [ ] No Apple logo, no "Mac Mouse Fix" assets or name, no fake macOS UI, no fake ratings.
- [ ] No personal info, email addresses or desktop clutter in screenshots.
- [ ] Claims match the current build (cover says "Early Access" only while the listing is EA).
- [ ] Video cover is MOV/MP4, under 50 MB, 16:9, and clearly an illustration — not passed
      off as a screen recording of the app.
