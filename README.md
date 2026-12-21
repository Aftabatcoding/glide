# Glide

**Make any mouse feel better than an Apple Trackpad.**

Glide is a macOS utility that sits between your mouse and the system and turns the steppy, line-based wheel scrolling that macOS gives third-party mice into continuous, pixel-accurate, momentum scrolling — the way a trackpad feels.

> Early alpha. Built on Windows via GitHub Actions. See [Status](#status) before installing.

## The problem

On macOS, Apple's Magic Mouse and Trackpad get smooth scrolling, natural direction, gestures and zoom. Any other mouse — a $10 Logitech, a $100 MX Master, a Razer — gets 1990s behaviour:

- scrolling jumps in line increments with no momentum;
- side buttons do nothing;
- there is no pinch-zoom, no per-app behaviour, and no way to tune how it feels.

Glide fixes the scrolling first, then adds button remapping, hold-and-move gestures, per-app profiles and a 60-second feel calibration.

## Testing (macOS 13+)

This is an unsigned alpha build. macOS will warn you the first time.

1. Open the latest green **CI** run in the **Actions** tab and download the `Glide-unsigned` artifact (it is a zip of `Glide.app`).
2. Unzip it and move `Glide.app` to `/Applications`.
3. Remove the quarantine flag:

   ```bash
   xattr -dr com.apple.quarantine /Applications/Glide.app
   ```

4. Launch Glide. A small **Glide ○** item appears in the menu bar.
5. Open the menu and click **Grant Accessibility Access…**, then enable Glide in
   System Settings → Privacy & Security → Accessibility. The menu icon turns to **●** when the tap is running.
6. Scroll in Safari, Chrome, Figma, VS Code, Terminal, Finder. Side buttons are not remapped yet — only wheel scrolling is transformed in this build.

To remove it: quit from the menu, delete the app, and remove it from the Accessibility list.

### What "good" looks like

- Slow wheel nudges move a few pixels, precisely.
- A quick flick glides and settles without overshooting or rubber-banding.
- Reversing direction stops immediately.
- Trackpads and the Magic Mouse are untouched.
- The app uses no measurable CPU when idle.

### Reporting

Open an issue with:
- macOS version and Mac model;
- mouse make/model and connection (USB, Bluetooth, 2.4 GHz dongle);
- app you were scrolling in;
- what you expected vs what happened.

## Status

| Area | State |
|---|---|
| Scroll engine (`GlideCore`) | Implemented, unit-tested in CI |
| Event tap + synthetic event loop guard | Implemented |
| Menu-bar app + Accessibility onboarding | Implemented (M0) |
| Button remapping UI | Not yet (engine exists in `GlideCore`) |
| Calibration wizard | Not yet |
| Per-app profiles | Data model exists, no UI |
| Licensing / Sparkle updates | Not yet |
| Notarized release | Pipeline ready, needs Apple Developer secrets |

## Building

Requires macOS 13+ and Swift 5.9+.

```bash
swift test
bash Scripts/build-app.sh      # -> dist/Glide.app
```

Pushing a tag `v*` runs the release job which signs, notarizes and staples a DMG, provided the repository secrets described in [RELEASE.md](RELEASE.md) are configured.

## Architecture

```
Sources/GlideCore/     pure Swift, no AppKit/CoreGraphics — physics, triggers, config, profiles
Sources/Glide/         macOS shell — event tap, frame clock, permissions, status menu
Tests/GlideCoreTests/  deterministic tests, incl. golden-trace style scroll engine assertions
```

- `ScrollEngine` ingests normalised point deltas and emits at most one `ScrollFrame` per display frame with `began/changed/ended` phases.
- `TriggerFSM` turns button events into actions without side effects, so every gesture rule is testable.
- `Config` is JSON, schema-versioned, sanitised on load.

## License

Proprietary. All rights reserved. Not derived from Mac Mouse Fix or any other mouse utility; built from Apple's documented APIs.
