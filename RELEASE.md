# Glide — build & release without a Mac

## What you need to sell this

| Item | Cost | Why |
|---|---|---|
| Apple Developer Program | **$99 / year** | Mandatory. Without a Developer ID certificate + notarization, macOS Gatekeeper blocks the app and nobody can install it. |
| GitHub repo (public or private) | $0 | GitHub Actions macOS runners do the build/sign/notarize. |
| A way to feel-test on macOS | ~$300 used Mac mini M1, or ~$25–40/month MacinCloud | **Not optional.** This product is judged by how it feels. CI cannot feel. Budget ~4 hours per release. |
| Gumroad / Paddle / Lemon Squeezy | 0 upfront, ~5–10% per sale | License keys + checkout without needing a Mac. |

Total to first sale: ~$99 + the QA Mac.

## How the pipeline works

1. You write code on Windows and push to GitHub.
2. `.github/workflows/ci.yml` runs `swift test`, `GlideBench`, and builds a universal `Glide.app` on a `macos-latest` runner for every push. It also packages `Glide-<version>-macOS-universal.zip` (buyer docs, sample config, license and privacy inside) and uploads it as the `Glide-macOS-zip` artifact — that zip is what you upload to Gumroad.
3. Push a tag `v0.1.0` → the `release` job signs with your Developer ID, notarizes with Apple, staples the ticket, builds `Glide.dmg`, and attaches it to a GitHub Release.
4. You download the DMG on a Mac (or send it to a tester) for feel QA.

## Selling on Gumroad

The full launch kit — listing copy (Early Access and paid 1.0), pricing/fee math, legal
pages, cover/thumbnail art, launch posts, support replies and a setup checklist — is in
[`gumroad/README.md`](gumroad/README.md). Short version:

- **Now (unsigned alpha):** list as Early Access, pay what you want ($0 minimum, suggested
  $9), upload the `Glide-macOS-zip` artifact from the latest green CI run.
- **Paid 1.0:** only after the signed/notarized release + human QA below are done; then
  upload the notarized `Glide.dmg` at $12 fixed and use the paid-v1 description.

## One-time setup

1. Enroll in the Apple Developer Program. Create a **Developer ID Application** certificate in the developer portal and export it as a `.p12`.
2. Create an app-specific password at appleid.apple.com.
3. Add six repository secrets: `MACOS_CERT_P12` (base64 of the .p12), `MACOS_CERT_PASSWORD`, `KEYCHAIN_PASSWORD` (any random string), `NOTARY_APPLE_ID`, `NOTARY_TEAM_ID`, `NOTARY_APP_PASSWORD`.
4. First push, check the `test` job. Fix compile errors there — this is your compiler until you have a Mac.
5. Create a DMG icon/background later; not needed for v0.1.

## What still has to be verified by a human on a Mac

- Does scrolling in Chrome, Safari, Figma, VS Code, Terminal, Finder actually feel better than the stock mouse?
- Does drag-and-drop work from Finder and browsers?
- Does the mouse still work immediately after revoking Accessibility?
- Does it survive sleep/wake?
- Real mouse models: Logitech MX Master 3S, MX Anywhere, G502, a cheap generic 2-button mouse, Magic Mouse.
- Settings panel: do the Feel sliders, per-app profile add/remove, calibration choices and test pad look right and feel smooth on macOS 13+?
- Settings persistence: close and relaunch Glide after editing — do feel and profiles match `~/Library/Application Support/Glide/config.json`?

## Known M2 shortcuts

- **Frame clock**: `CVDisplayLink` with idle parking; `DispatchSourceTimer` fallback for headless CI.
- **Threading**: tap and engine both on the main run loop — correct but not yet benchmarked under load.
- **Tap mask**: scroll wheel plus left/right/other mouse buttons are in the tap mask; bound buttons are remapped, unbound ones pass through.
- **Drag synthesis**: `TriggerFSM` detects the drag and `ActionExecutor` posts a synthetic left-mouse drag via `cghidEventTap`; pointer-polling in `frameTick` drives hold-and-move gestures (minor latency on fast drags).
- **Settings panel**: pure AppKit panel in `Sources/Glide/SettingsView.swift` (Feel sliders, per-app Profiles, guided Calibration + test pad). Every edit saves to `config.json` and is applied live via `EventTap.apply(_:)`; the settings UI has not been visually QA'd on a Mac yet.
- **Calibration test pad**: while Glide is frontmost the pad exercises the Default feel; an app profile has to be felt inside that app. The calibration questions apply proportional/monotonic nudges — not an auto-measured wizard.
- **Button bindings**: still configured by editing `config.json`; there is no bindings editor in the settings panel yet.
- **`TriggerFSM.doubleClick`** fires both click and doubleClick; delayed single-click is not implemented.
