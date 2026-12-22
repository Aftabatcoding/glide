# Glide

**Make any mouse feel better than an Apple Trackpad.**

Glide is a macOS utility that sits between your mouse and the system and turns the steppy, line-based wheel scrolling that macOS gives third-party mice into continuous, pixel-accurate, momentum scrolling — and remaps side buttons into shortcuts, Mission Control and drag-scroll.

> Early alpha (M2). Unsigned builds are produced by GitHub Actions. See [Status](#status).

## The problem

On macOS, Apple's Magic Mouse and Trackpad get smooth scrolling, natural direction, gestures and zoom. Any other mouse — a $10 Logitech, a $100 MX Master, a Razer — gets 1990s behaviour:

- scrolling jumps in line increments with no momentum;
- side buttons do nothing;
- there is no per-app behaviour and no way to tune how it feels.

Glide fixes scrolling first, then button remapping and per-app profiles. An in-app settings panel (feel sliders, per-app profiles, guided calibration) is built in; real-hardware feel QA is still needed to tune the defaults.

## Testing (macOS 13+)

This is an unsigned alpha build. macOS will warn you the first time.

1. Open the latest green **CI** run in the **Actions** tab and download the `Glide-macOS-zip` artifact (a buyer-ready zip: `Glide.app` plus `READ-ME-FIRST.txt`, sample config and legal files; `Glide-unsigned` still holds just the app). Unzip it and the `Glide-*-macOS-universal.zip` inside it.
2. Move `Glide.app` to `/Applications`.
3. Remove the quarantine flag:

   ```bash
   xattr -dr com.apple.quarantine /Applications/Glide.app
   ```

4. Launch Glide. A small **Glide ○** item appears in the menu bar.
5. Open the menu and click **Grant Accessibility Access…**, then enable Glide in
   System Settings → Privacy & Security → Accessibility. The icon turns to **●** when the tap is running.
6. Scroll in Safari, Chrome, Figma, VS Code, Terminal, Finder.

### Settings panel (M2)

Open the menu-bar item **Glide ●** → **Settings…** (⌘,):

- **Feel** tab: sliders for speed, acceleration, inertia and response, direction (Traditional / Natural), points per wheel line, stop-on-reverse and momentum-phase toggles. Changes apply live to the running tap and are saved immediately to `~/Library/Application Support/Glide/config.json`. Use **Apply to** to edit either `Default (all apps)` or an app profile.
- **Profiles** tab: pick a running app, optionally name the profile, and click **Add Profile for App**. A profile overrides feel and bindings only while that app is frontmost. Use **Edit This Profile's Feel** to jump to the Feel tab with it selected, or **Remove Profile** to delete it.
- **Calibration** tab: answer four quick questions (scroll distance, glide length, settle feel, fast-flick boost), review the preview, then **Apply Calibration** to nudge the current target. The scrollable **Test Pad** follows the Default feel while Glide is frontmost; scroll in an app to feel that app's profile.
- Reopening Settings reflects the current `config.json`, and every edit is written atomically to that file.

### Trying button remapping (optional, config file)

On first launch Glide writes `~/Library/Application Support/Glide/config.json` with default (scroll-only) settings. Quit Glide, copy [Examples/config.sample.json](Examples/config.sample.json) over it, and relaunch. That sample binds:

| Input | Action |
|---|---|
| Middle click | Mission Control |
| Middle click + drag | Click-and-drag (synthesised left drag) |
| Back button click | `Cmd+[` (back) |
| Forward button click | `Cmd+]` (forward) |
| Hold back + move right / left | `Ctrl+→` / `Ctrl+←` (switch Space) |
| In Figma | Slower, finer scroll (per-app profile) |

Mouse buttons are written by name: `left`, `right`, `middle`, `back`, `forward`.
Triggers: `click`, `doubleClick`, `longPress`, `clickDrag`, `holdMoveUp`, `holdMoveDown`, `holdMoveLeft`, `holdMoveRight`.
Action kinds: `keystroke`, `systemAction` (`missionControl`, `appExpose`, `launchpad`), `openApp`, `openURL`, `none`.
Keystrokes are strings like `cmd+shift+t`, `cmd+[`, `ctrl+right`.

### What "good" looks like

- Slow wheel nudges move a few pixels, precisely.
- A quick flick glides and settles without overshooting or rubber-banding.
- Reversing direction stops immediately.
- Trackpads and the Magic Mouse are untouched.
- Middle/back/forward clicks still pass through untouched if you have not bound them.

### Reporting

Open an issue with:
- macOS version and Mac model;
- mouse make/model and connection (USB, Bluetooth, 2.4 GHz dongle);
- app you were scrolling in;
- what you expected vs what happened.

## Status

| Area | State |
|---|---|
| Scroll engine (`GlideCore`) | Done, tested, benchmarked |
| Event tap + synthetic event guard | Done |
| Display-link frame clock (CVDisplayLink, parks when idle) | Done |
| Button remapping: click, double-click, long-press, hold-and-move | Done (via `config.json`) |
| Click-and-drag synthesis | Done (via `config.json`) |
| Per-app profiles + per-app feel | Done (config file + Settings panel Profiles / Apply to) |
| Keystroke / system action / open app / open URL | Done |
| Calibration wizard, settings UI | Done (AppKit panel: feel sliders, per-app profiles, guided calibration + test pad; saves to `config.json`) |
| Media keys, window snapping, macros, shortcuts | Not yet |
| Licensing / Sparkle updates | Not yet |
| Notarized release | Pipeline ready, needs Apple Developer secrets |
| Gumroad listing package | Ready in [`gumroad/`](gumroad/README.md) — copy, legal, cover art, checklist, buyer zip artifact |

## Publishing on Gumroad

The complete listing kit lives in [`gumroad/`](gumroad/README.md): Early Access and paid
listing copy, pricing/fee math, EULA/privacy/refund policies, cover and thumbnail art,
launch posts, support replies and a field-by-field checklist. Every green CI run uploads a
Gumroad-ready zip as the `Glide-macOS-zip` artifact (built by
`bash Scripts/make-gumroad-zip.sh` after `Scripts/build-app.sh`).

## Building & benchmarking

Requires macOS 13+ and Swift 5.9+.

```bash
swift test
swift run -c release GlideBench     # deterministic engine benchmarks
bash Scripts/build-app.sh           # -> dist/Glide.app
```

Pushing a tag `v*` runs the release job which signs, notarizes and staples a DMG, provided the repository secrets described in [RELEASE.md](RELEASE.md) are configured.

## Architecture

```
Sources/GlideCore/     pure Swift, no AppKit/CoreGraphics — physics, triggers, config, profiles, keystroke parsing
Sources/Glide/         macOS shell — event tap, CVDisplayLink clock, permissions, action executor, status menu
Sources/GlideBench/    deterministic benchmark harness
Tests/GlideCoreTests/  unit tests incl. golden-trace scroll engine assertions
```

- `ScrollEngine` ingests normalised point deltas and emits at most one `ScrollFrame` per display frame with `began/changed/ended` phases.
- `TriggerFSM` turns button events into actions without side effects, so every gesture rule is testable.
- `ActionExecutor` posts synthetic mouse/keyboard events tagged with a marker so Glide's own tap ignores them.
- `Config` is JSON, schema-versioned, sanitised on load.

## License

Proprietary. All rights reserved. Not derived from Mac Mouse Fix or any other mouse utility; built from Apple's documented APIs.
