> **EDITOR NOTE — delete this block before pasting into Gumroad.** Publish this version only after all four are true: (1) the `release` workflow signed and notarized the app and `spctl` verification passed, (2) the human QA checklist in `RELEASE.md` is done on real Macs with at least two different third-party mice, (3) you are uploading the notarized `Glide.dmg` or a signed/notarized zip, (4) the price is set to $12 (or your chosen fixed price). Until then use `description-early-access.md`.

# Glide — make any mouse scroll like a trackpad

Glide is a small menu-bar app for macOS that turns the steppy, line-by-line wheel scrolling of third-party mice into smooth, pixel-accurate, momentum scrolling — and lets you tune exactly how it feels. Your trackpad and Magic Mouse keep working exactly as before.

**Signed and notarized by Apple**, so it opens with a normal double-click. No Terminal commands, no Gatekeeper warnings.

## What it does

- **Smooth scrolling for any wheel mouse.** Raw wheel ticks become pixel-level scrolling with inertia, acceleration and settling — a slow nudge moves a few pixels, a quick flick glides and stops cleanly.
- **Reversing stops on a dime.** Change direction mid-scroll and the motion stops instead of fighting you.
- **Tune the feel.** A built-in Settings panel gives you sliders for speed, acceleration, inertia and response, points per scroll line, Traditional / Natural direction, stop-on-reverse and momentum-phase.
- **Per-app profiles.** Give Figma finer, slower scrolling while everything else stays fast; profiles switch automatically as you move between apps.
- **Guided calibration + test pad.** Answer four quick questions about what you feel, preview the adjustment, and apply it to Default or any profile. The scrollable Test Pad lets you feel changes right in the panel.
- **Mouse buttons and gestures.** Remap middle, back and forward buttons to keystrokes, system actions (Mission Control, App Exposé, Launchpad), apps, URLs, or click-and-drag — with click, double-click, long-press and hold-and-move triggers.
- **Plays nicely with Apple devices.** Trackpads, Magic Mouse and built-in inputs pass straight through. Unbound mouse buttons pass through untouched too.
- **Private by design.** No telemetry, no analytics, no accounts, no network calls. Your settings never leave your Mac.

## What you get

- `Glide.dmg` with `Glide.app` — universal build for Apple silicon and Intel
- A quick-start guide covering install, permissions, settings, profiles, calibration and button bindings
- A sample config with ready-made bindings and a per-app profile
- Free 1.x updates from this product page
- 30-day money-back guarantee

## Requirements

- macOS 13 Ventura or later
- Apple silicon or Intel Mac
- Any third-party mouse with a scroll wheel; side buttons optional
- Accessibility permission in System Settings (macOS requires it to read and smooth scroll events — Glide does not see your keystrokes and sends nothing anywhere)

## Install (about 2 minutes)

1. Open `Glide.dmg` and drag `Glide.app` to **Applications**.
2. Launch Glide. A **Glide ○** item appears in the menu bar (no Dock icon).
3. Open the menu → **Grant Accessibility Access…** → enable **Glide** under **System Settings → Privacy & Security → Accessibility**. The item becomes **Glide ●** when active.
4. Open **Glide ● → Settings…** (⌘,) to tune the feel, add per-app profiles, or run calibration.

## Refunds

30-day, no-questions-asked refunds. Reply to your Gumroad receipt or use the Contact button on this page.

## Feedback and bugs

Use the product Contact button or reply to your receipt and include:

- macOS version and Mac model (Apple silicon / Intel)
- mouse make and model, and connection (USB, Bluetooth, dongle)
- the app you were scrolling in
- what you expected vs what actually happened

## Privacy

- **Zero telemetry.** No analytics, no accounts, no network calls — Glide works offline.
- **No keylogging.** Glide's event tap requests scroll-wheel and mouse-button events only; it does not observe what you type.
- **Local config only.** Settings live in `~/Library/Application Support/Glide/config.json` on your Mac.
- **Accessibility permission** is used only to read scroll and mouse-button events and post the smoothed output and actions you configure. Revoke it any time in System Settings and Glide stops immediately.

The full privacy policy is included in the download (`PRIVACY.txt`).

## Compatibility note

Glide is an independent app built from Apple's public APIs. It is not affiliated with or endorsed by Apple Inc. Apple, Mac, Magic Mouse and Trackpad are trademarks of Apple Inc. Requires macOS 13 or later.
