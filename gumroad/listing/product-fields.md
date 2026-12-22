# Gumroad product fields

Use these values in the Gumroad product editor. Field labels in Gumroad's UI shift from
time to time; match by meaning.

## Core fields

| Field | Early Access listing (use now) | Paid 1.0 listing (after gate) |
|---|---|---|
| Product type | Digital product | Digital product |
| Name | `Glide — Smooth Scrolling for Any Mouse on macOS (Early Access)` | `Glide — Smooth Scrolling for Any Mouse on macOS` |
| Permalink / URL | Try `glide-macos` (if taken: `glide-scroll` or `glide-for-mac`) | Keep the same permalink if possible |
| Short description / summary | `Smooth, trackpad-like scrolling for any mouse on macOS 13+. Tune the feel, add per-app profiles, remap mouse buttons. Early-access alpha, unsigned.` | `Make any mouse scroll like a trackpad on macOS. Smooth, pixel-accurate scrolling with a built-in feel panel, per-app profiles, calibration and button remapping. Signed and notarized.` |
| Price | **$0+** pay what you want — Amount `$0`, *Allow customers to pay what they want* ON, Suggested Amount `$9` | **$12** fixed (or $9–$15; see `pricing-and-fees.md`) |
| Currency | USD | USD |
| Category | Software (or closest: Digital Products → Software / Mac utilities) | Same |
| Tags | `macOS`, `Mac app`, `mouse`, `smooth scrolling`, `scroll`, `productivity`, `menu bar`, `utility`, `Logitech`, `mouse buttons`, `desktop app`, `macOS utility` | Same |
| Cover image | `assets/cover-2560x1440.png` first (Gumroad downsizes) | Same, plus real screenshots when available |
| Video cover (optional) | `assets/glide-teaser-16x9.mov` as a later cover — keep the image first | Same |
| Thumbnail | `assets/thumbnail-1024x1024.png` | Same |
| Content file | `Glide-0.1.0-macOS-universal.zip` (from the `Glide-macOS-zip` CI artifact) | Notarized `Glide.dmg` from the GitHub Release (or notarized buyer zip) |
| License keys | **OFF** — the app does not verify keys yet | Optional; turn on only when the app verifies keys via the Gumroad license API |
| Refund policy | 30-day money-back guarantee (`legal/REFUND.md`) | Same |
| Ratings | ON (required for Discover) | ON |
| Discover | Optional — 30% fee on Discover sales; needs category + tags + ratings + at least one sale to appear | Optional |

## Description

- **Early Access now:** open `listing/description-early-access.html` in a browser → Select
  All → Copy → paste into Gumroad's description editor. Or copy from
  `listing/description-early-access.md` and format headings/bold/lists manually.
- **Paid 1.0 later:** `listing/description-paid-v1.html` / `.md` — only after the release
  is signed, notarized and QA'd on a real Mac (the `.md` has an editor note listing the
  gate; delete that note before pasting).

Gumroad suggests a cover image first rather than a video cover because carousel controls
hide while a video plays. Keep the first cover as an image. The teaser is an illustration,
not a screen recording of the app — don't describe it as one.

## Content page intro (paste above the attached file)

```
Thanks for getting Glide!

1. Download the Glide zip above and unzip it.
2. Open READ-ME-FIRST.txt and follow the steps — the whole setup takes about 2 minutes.
3. Launch Glide, grant Accessibility access, then open "Glide ●" in the menu bar → Settings… (⌘,) to tune the feel, add per-app profiles, or run calibration.

This Early Access build is unsigned, so macOS will block the first launch until you clear the download quarantine. READ-ME-FIRST.txt has the exact Terminal command (one line) and an alternative if you prefer not to use Terminal.

Something not working or feeling off? Reply to your Gumroad receipt or use the Contact button on the product page. Include your macOS version, Mac model, mouse make/model + connection, and the app you were scrolling in.

Full privacy policy and license are included in the download (PRIVACY.txt, LICENSE.txt).
```

## Receipt / thank-you note (if the editor offers one)

```
Thanks for trying Glide! Unzip the download and follow READ-ME-FIRST.txt first — it covers the macOS Gatekeeper step, Accessibility permission, settings and button remapping. Stuck or have feedback? Just reply to this receipt. — Glide
```

## First cover image alt text / caption

`Glide — smooth scrolling for any mouse on macOS. Early Access.`

## Short blurb for social/OG previews

- Early Access: `Smooth, momentum scrolling for any mouse on macOS. Tune the feel, add per-app profiles, remap side buttons. Early-access alpha — pay what you want, $0 minimum.`
- Paid 1.0: `Your mouse wheel, but smooth. Trackpad-like momentum scrolling, per-app profiles, calibration and button remapping for macOS 13+. Signed and notarized.`

## What not to put in the listing

- Don't use "Apple", "Magic Mouse" or "Mac Mouse Fix" logos/art, and don't imply endorsement.
  "Like a trackpad" and "Apple silicon / Intel" are fine as plain descriptive text.
- Don't promise a feature that is not actually in the download (e.g. auto-update, in-app
  bindings editor, license enforcement, media keys).
- Don't claim "tested on macOS 14/15" or "tested with Logitech MX Master" until a human has
  actually done that on a Mac.
