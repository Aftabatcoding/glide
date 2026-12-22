# Glide — make any mouse scroll like a trackpad

Glide is a small menu-bar app for macOS that turns the steppy, line-by-line wheel scrolling of third-party mice into smooth, pixel-accurate, momentum scrolling — and lets you tune exactly how it feels. Your trackpad and Magic Mouse keep working exactly as before.

> **Early Access alpha — please read before buying.** Glide is real, working software, but this build is **unsigned (not notarized by Apple)** and still in active development. The Settings panel has not yet been visually verified on a physical Mac, and feel tuning across different mice is ongoing. It is best for testers and tinkerers who are comfortable running one Terminal command and editing a config file. **Pay what you want — $0 is fine.** If you want a signed, one-click, fully polished app, wait for 0.2 / 1.0 and follow this page for updates.

## What it does

- **Smooth scrolling for any wheel mouse.** Raw wheel ticks become pixel-level scrolling with inertia, acceleration and settling — a slow nudge moves a few pixels, a quick flick glides and stops cleanly.
- **Reversing stops on a dime.** Change direction mid-scroll and the motion stops instead of fighting you.
- **Tune the feel.** A built-in Settings panel gives you sliders for speed, acceleration, inertia and response, points per scroll line, Traditional / Natural direction, stop-on-reverse and momentum-phase.
- **Per-app profiles.** Give Figma finer, slower scrolling while everything else stays fast; profiles switch automatically as you move between apps.
- **Guided calibration + test pad.** Answer four quick questions about what you feel, preview the adjustment, and apply it to Default or any profile. The scrollable Test Pad lets you feel changes right in the panel.
- **Mouse buttons and gestures.** Middle-click for Mission Control, back/forward for Back and Forward, hold-and-move to switch Spaces, middle-click drag for click-and-drag — configured in `config.json` (sample included; no in-app bindings editor yet).
- **Plays nicely with Apple devices.** Trackpads, Magic Mouse and built-in inputs pass straight through. Unbound mouse buttons pass through untouched too.

## What you get

- `Glide.app` 0.1.0 — universal build for Apple silicon and Intel
- `READ-ME-FIRST.txt` — step-by-step install, permission, settings, button remapping, troubleshooting and uninstall
- `config.sample.json` — ready-made example bindings and a per-app profile
- `LICENSE.txt` and `PRIVACY.txt`
- Free 0.1.x updates from this product page (manual download for now)

## Requirements

- macOS 13 Ventura or later
- Apple silicon or Intel Mac
- Any third-party mouse with a scroll wheel; side buttons optional
- Accessibility permission in System Settings (macOS requires it to read and smooth scroll events — Glide does not see your keystrokes and sends nothing anywhere)

## Install (about 2 minutes)

1. Unzip the download and move `Glide.app` to **Applications**.
2. Because this alpha is not signed by Apple yet, clear the download quarantine once in **Terminal**:
   `xattr -dr com.apple.quarantine /Applications/Glide.app`
   (Prefer not to use Terminal? Right-click `Glide.app` → **Open**, then confirm **Open** in the warning.)
3. Launch Glide. A **Glide ○** item appears in the menu bar (no Dock icon).
4. Open the menu → **Grant Accessibility Access…** → enable **Glide** under **System Settings → Privacy & Security → Accessibility**. The item becomes **Glide ●** when active.
5. Open **Glide ● → Settings…** (⌘,) to tune the feel, add per-app profiles, or run calibration.

Full instructions, button bindings, troubleshooting and uninstall steps are in `READ-ME-FIRST.txt` inside the download.

## Honest status of this Early Access build

**Working and tested**

- The scroll engine, per-app profile resolution, trigger/gesture logic, keystroke parsing, config loading/saving and the settings/calibration logic pass the automated test suite on CI, plus engine benchmarks.
- The universal app bundle builds cleanly on CI.

**Built, not yet verified on a physical Mac**

- The Settings panel (Feel, Profiles, Calibration tabs) compiles and its logic is unit-tested, but this alpha was developed without a Mac, so the window has not yet been visually checked on real hardware.
- Feel defaults are a first pass; they may need tuning for your mouse and display. Use the sliders and calibration, and tell me what feels off.

**Not in this build yet**

- Signed / notarized installer and automatic updates
- In-app button-bindings editor (bindings are edited in `config.json`)
- License-key enforcement, media keys, window snapping, macros

## Price: pay what you want

The minimum is **$0**. The suggested amount is **$9** — if Glide makes your mouse feel better, paying is the best way to fund a signed, notarized 1.0 and real-mouse tuning. Paying also gets you every 0.1.x update free. Not sure yet? Download it for $0, test it, and buy it later if you keep using it.

(Gumroad's minimum for a paid pay-what-you-want order is $0.99; choosing $0 is completely fine.)

## Refunds

30-day, no-questions-asked refunds. Reply to your Gumroad receipt or use the Contact button on this page.

## Feedback and bugs

I want to hear what feels wrong and what works. Use the product Contact button or reply to your receipt and include:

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
