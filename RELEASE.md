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
2. `.github/workflows/ci.yml` runs `swift test` and builds a universal `Glide.app` on a `macos-14` runner for every push.
3. Push a tag `v0.1.0` → the `release` job signs with your Developer ID, notarizes with Apple, staples the ticket, builds `Glide.dmg`, and attaches it to a GitHub Release.
4. You download the DMG on a Mac (or send it to a tester) for feel QA.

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

## Known M0 shortcuts (fix in M1)

- **Frame clock**: main-queue `DispatchSourceTimer` at 120 Hz. Should become `CVDisplayLink` / per-display `CADisplayLink` and park when idle.
- **Threading**: tap and engine both on the main run loop — correct but not yet benchmarked under load.
- **Tap mask**: scroll wheel + other mouse buttons only; left/right/middle buttons are not remapped yet.
- **Drag synthesis**: `TriggerFSM` detects the drag, but no `CGEvent` mouse synthesis is wired in `Glide`.
- **No settings UI, no calibration, no licensing, no Sparkle** — those are M2–M5.
- **`TriggerFSM.doubleClick`** fires both click and doubleClick; delayed single-click is not implemented.
