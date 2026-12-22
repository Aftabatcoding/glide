# Launch kit

Replace `<GUMROAD_LINK>` with your product URL before posting. Keep the Early Access
framing honest — the unsigned-alpha caveat is a feature of the pitch (testers get it first,
pay what they want), not something to hide. Adjust the voice to your own; these are drafts.

Best asset once you can record on a Mac: a **5–10 second screen recording** of a wheel
scrolling a long page — stepped on the left, Glide-smoothed on the right, or simply a
before/after in the same app. Scroll utilities sell on motion, not stills.

Until then, `assets/glide-teaser-16x9.mp4` is a ready 8-second illustrated teaser (identical
wheel ticks, stepped vs smooth scrolling, then the brand card). Post it with any of the
drafts below — it is an illustration, not app footage, so don't caption it as a screen
recording. Posts written specifically around that clip (LinkedIn, X, Reddit, Show HN,
Product Hunt, DM, alt text, posting notes) are in `launch/teaser-post.md`.

---

## X / Twitter

**Single post**

> I made Glide: a tiny macOS menu-bar app that turns a cheap scroll-wheel mouse into
> smooth, trackpad-like momentum scrolling.
>
> Per-app feel profiles, calibration, button remapping. No telemetry, no account, no network.
>
> Early Access alpha (unsigned, PWYW from $0): <GUMROAD_LINK>

**Thread (optional)**

1. Your Logitech/Razer/generic mouse on macOS still scrolls like it's 1998: line by line, no
   momentum, side buttons doing nothing. I got tired of it, so I built Glide.
   <GUMROAD_LINK>
2. Glide sits between your mouse and macOS and converts wheel ticks into pixel-level
   scrolling with inertia, acceleration and settling. Reverse mid-scroll and it stops
   immediately. Trackpads and Magic Mouse pass straight through untouched.
3. Built-in Settings: speed, acceleration, inertia, response, direction, points per line,
   per-app profiles (slow & fine in Figma, fast everywhere else), a 4-question calibration
   and a scrollable test pad.
4. Also: middle click → Mission Control, back/forward → Back/Forward, hold back + move →
   switch Spaces, middle-click drag → click-and-drag. Config-file bindings for now.
5. It's an **Early Access alpha**, so be honest with you: unsigned build, settings panel
   not yet checked on a physical Mac, feel defaults still being tuned. That's why it's pay
   what you want ($0 is fine). Testers and feedback wanted. <GUMROAD_LINK>

---

## LinkedIn

> I've been building Glide — a small macOS menu-bar utility that makes third-party mice
> scroll smoothly, with trackpad-like inertia and precision instead of line-by-line jumps.
>
> It includes a feel editor (speed, acceleration, inertia, response, direction), per-app
> profiles, a short calibration flow and an optional button-remapping layer in JSON.
> Privacy is deliberately boring: zero telemetry, no accounts, no network calls, settings
> stay on your Mac, and the event tap only reads scroll-wheel/mouse-button events.
>
> It's in Early Access: an unsigned alpha with pay-what-you-want pricing (including $0).
> I'm looking for Mac testers — especially people with Logitech/Razer/generic mice — to try
> it and tell me how it feels. Link in comments. <GUMROAD_LINK>

---

## Reddit (e.g. r/macapps; check each subreddit's rules first)

**Title:** Glide — an Early Access macOS menu-bar app for smooth mouse scrolling (pay what
you want, $0 minimum)

> Hi all — I'm the developer of Glide, a macOS 13+ menu-bar utility for people whose
> third-party mice still scroll in chunky line steps.
>
> What it does:
> - Smooth, pixel-level scrolling with inertia, acceleration and settling; reversing stops
>   immediately.
> - Settings panel with feel sliders, per-app profiles (e.g. finer/slower in Figma),
>   direction options, and a 4-question calibration + test pad.
> - Optional button bindings in config.json: middle-click → Mission Control, back/forward ←
>   Cmd+[ / Cmd+], hold back + move → switch Spaces, middle-click drag → drag.
> - No telemetry, no network, no keylogging; trackpads/Magic Mouse pass through untouched.
>
> **Be aware before downloading:** this is an Early Access alpha. The build is unsigned
> (you'll need one `xattr` Terminal line to get past Gatekeeper), the Settings panel hasn't
> been visually QA'd on a physical Mac yet, and feel defaults are a first pass. It's
> pay-what-you-want from $0 — $0 is completely fine; I mainly want testers and honest
> "this feels off" feedback. If you want a signed, polished build, wait for 1.0.
>
> Link: <GUMROAD_LINK>
>
> If you try it, please include your macOS version, mouse model/connection, and the app you
> scrolled in. Thanks!

*(Check the subreddit's rules on self-promotion; some only allow it on certain days or
require flair. Don't post the same block in 10 subs — pick the 2–3 where it genuinely fits
and answer every comment.)*

---

## Hacker News — Show HN

**Title:** Show HN: Glide – Smooth scrolling for third-party mice on macOS

**Text:**

> Hi HN, I built Glide, a menu-bar app for macOS 13+ that makes third-party mouse wheels
> scroll like a trackpad: wheel ticks become pixel-level scrolling with momentum, and you
> can tune speed/acceleration/inertia/response, set per-app profiles, or run a short
> calibration questionnaire.
>
> It's pure Swift with a core physics/trigger/config library that has an automated test
> suite and deterministic benchmarks (`swift test`, `GlideBench`), and CI builds a universal
> (arm64 + x86_64) app. It uses a CGEvent tap (Accessibility permission) that only requests
> scroll-wheel and mouse-button events; zero telemetry, no network calls, config stays local.
>
> The honest state: Early Access alpha. The build is unsigned, and because it was developed
> without a Mac, the Settings UI logic passes tests but hasn't been visually verified on
> physical hardware yet — real-mouse feel tuning is next. Pay what you want ($0 minimum):
> <GUMROAD_LINK>
>
> I'd love feedback on feel, latency, edge cases, or the approach to the scroll physics.

---

## Product Hunt (use at Early Access or save for 1.0 — better for 1.0)

- **Name:** Glide — smooth scrolling for any mouse on macOS
- **Tagline:** Make any mouse scroll like a trackpad.
- **Description:** Glide turns third-party mouse wheels into smooth, momentum scrolling on
  macOS, with a feel editor, per-app profiles, calibration and button remapping. Private by
  design: no telemetry, no network, local settings only.
- **First comment:** "Hi Product Hunt — maker here. Glide started because every mouse I
  tried on macOS still scrolled in steps…" then: current state (Early Access alpha /
  notarized 1.0 if you're launching then), what's free vs paid, what feedback you want.
- **Gallery:** cover, real Settings screenshots, and a short before/after scroll GIF/video.

---

## Email / DM to friends and testers

**Subject:** I built a macOS app that fixes mouse scrolling — want to try it?

> Hey — I've been building Glide, a small menu-bar app that makes third-party mice scroll
> smoothly on macOS (like a trackpad: momentum, precision, per-app feel, side-button
> remapping). It's Early Access and pay-what-you-want from $0 right now:
> <GUMROAD_LINK>
>
> If you have a Mac with a non-Apple mouse (Logitech, Razer, anything with a wheel) I'd love
> for you to try it for a few minutes and tell me: does the scrolling feel smooth, too fast/
> slow, floaty, or jittery? It's an unsigned alpha, so it needs one Terminal line to open
> (the README explains it) and it's best to avoid it if you don't want to run an unsigned
> build. Thanks!

---

## Indie Hackers / maker communities

> **Launching Glide (Early Access): a macOS scrolling fix for third-party mice**
>
> Built it on Windows with a pure-Swift core library, deterministic benchmarks and GitHub
> Actions doing all compiling/testing/bundling on macOS runners. Shipping Early Access as
> pay-what-you-want ($0 min) because the unsigned build still needs real-Mac QA before I'd
> charge a fixed price. Next milestones: notarization, Settings-panel QA, in-app bindings
> editor, then $12 v1.0. Link: <GUMROAD_LINK> — happy to share what I learned about
> building/selling a Mac app without a Mac.

---

## Posting tips

- Replace `<GUMROAD_LINK>` everywhere; test the link in a logged-out window.
- Disclose that you're the developer. Never ask for upvotes, fake reviews or multiple
  accounts.
- Reply to every comment for the first 24–48 hours; "doesn't feel smooth in X" reports are
  gold for defaults tuning.
- Communities to consider, each with its own rules: r/macapps, r/macOS, r/logitech,
  r/MechanicalKeyboards (mouse-adjacent, only if relevant), r/FigmaDesign (for the Figma
  profile story), Indie Hackers, design-tool Slack/Discord groups. Skip any subreddit that
  bans self-promo.
- Repost an update when you ship QA fixes or notarized 1.0 — "earlier alpha testers found X,
  here's what changed" performs better than a first cold drop.
