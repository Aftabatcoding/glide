# Custom launch message for the teaser

One message, written for the 8-second teaser (`assets/glide-teaser-16x9.mp4`). Replace
`<GUMROAD_LINK>` with the product URL, attach the MP4 natively, and keep the honesty line —
it is what makes the Early Access pitch credible.

The clip is an **illustration, not a screen recording**. Never caption it as app footage.

## Primary post (LinkedIn / Indie Hackers / blog)

I've used a mouse with my Mac for years, and the wheel has always felt like a compromise:
one notch is too little, two is too much, and there's nothing in between.

So I built Glide, a small menu-bar app that turns wheel ticks into smooth, trackpad-like
scrolling. It has a feel panel (speed, acceleration, inertia, response), per-app profiles, a
short calibration flow, and optional button remapping in a config file. No telemetry, no
account, no network calls.

The 8-second clip below is the whole idea: both cards get the same wheel ticks. The left one
steps. The right one glides.

It's Early Access: the build is unsigned, and the Settings panel hasn't been visually
verified on a physical Mac yet. That's why it's pay what you want, including $0. I'm looking
for Mac testers with non-Apple mice — especially Logitech, Razer or generic wheels — to tell
me how it feels. Link in the first comment.

(The clip is an illustration, not a screen recording. Real footage once I can run it on a
Mac.)

## X / Threads / Bluesky / Mastodon

Your mouse wheel has two settings: too slow and too fast. Glide is the part in between —
smooth, trackpad-like scrolling for any mouse on macOS.

8s demo: same wheel, same ticks. Left is stock, right is Glide.

Early Access alpha. Pay what you want from $0: <GUMROAD_LINK>

## Reddit (r/macapps and similar — check each sub's self-promo rules)

**Title:** Glide — an Early Access macOS app for smooth mouse scrolling (8s illustrated demo,
pay what you want)

> Hi all — I'm the developer of Glide, a macOS 13+ menu-bar utility for third-party mice
> that still scroll in chunky line steps.
>
> The 8-second clip is the whole pitch: two cards get identical wheel ticks. The left one
> steps. The right one glides. That's the engine.
>
> What's in the build:
> - Smooth, pixel-level scrolling with inertia, acceleration and settling; reversing stops
>   immediately.
> - Feel panel (speed, acceleration, inertia, response, direction), per-app profiles, a
>   four-question calibration and a scrollable test pad.
> - Optional button bindings in config.json: middle-click → Mission Control, back/forward →
>   Cmd+[ / Cmd+], hold back + move → switch Spaces, middle-click drag → drag.
> - No telemetry, no network, no keylogging; trackpads and Magic Mouse pass through
>   untouched.
>
> **Before you download:** this is an Early Access alpha. The build is unsigned (one `xattr`
> Terminal line to get past Gatekeeper), the Settings panel hasn't been visually QA'd on a
> physical Mac yet, and the feel defaults are a first pass. It's pay what you want from $0 —
> $0 is completely fine; I mainly want testers and honest "this feels off" feedback.
>
> Link: <GUMROAD_LINK>
>
> The clip is an illustration, not a screen recording. If you try it, please include your
> macOS version, mouse model/connection, and the app you scrolled in. Thanks!

## Hacker News — Show HN

**Title:** Show HN: Glide – Smooth scrolling for third-party mice on macOS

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
> The 8-second clip is an illustration (stepped vs smooth with identical input), not a
> screen recording. I'd love feedback on feel, latency, edge cases, or the scroll-physics
> approach.

## Product Hunt (better saved for the notarized 1.0)

- **Name:** Glide — smooth scrolling for any mouse on macOS
- **Tagline:** Make any mouse scroll like a trackpad.
- **Description:** Glide turns third-party mouse wheels into smooth, momentum scrolling on
  macOS, with a feel editor, per-app profiles, calibration and button remapping. Private by
  design: no telemetry, no network, local settings only.
- **First comment:** "Hi Product Hunt — maker here. The clip below is the idea in 8 seconds:
  both cards get the same wheel ticks; the left steps, the right glides. Glide is Early
  Access today — unsigned, Settings panel still being checked on real hardware — so it's pay
  what you want, including $0. Feedback on feel is exactly what I need. (The clip is an
  illustration, not a screen recording.)"
- **Gallery:** teaser first, then cover, then real Settings screenshots when available.

## Email / DM to testers

**Subject:** I built a macOS app that fixes mouse scrolling — 8-second demo

> Hey — I made Glide, a tiny menu-bar app that turns third-party mouse wheels into smooth,
> trackpad-like scrolling on macOS. The 8-second clip attached is the whole idea: same wheel
> ticks, stepped on the left, gliding on the right.
>
> It's Early Access and pay what you want from $0. Heads-up: the build is unsigned, so it
> needs one Terminal line to open, and the Settings panel hasn't been checked on a real Mac
> yet — it's for testers who are okay with that.
>
> If you have a Mac with a non-Apple mouse, I'd love five minutes of "this feels too floaty /
> too slow / just right": <GUMROAD_LINK>. Thanks!

## Discord / Slack one-liner

> Made a macOS menu-bar app that makes third-party mice scroll like a trackpad. 8s demo: same
> wheel, stepped vs smooth. Early Access alpha, $0+: <GUMROAD_LINK>

## Video alt text (use wherever the platform allows it)

> Two dark cards labeled "Without Glide" and "With Glide" receive identical wheel-tick
> flashes. The left card's text jumps down in hard steps; the right card glides and settles.
> Caption: "same wheel. different feel." The clip fades to the Glide wordmark, a glowing
> mouse and a "Glide ●" menu-bar chip.

## Posting notes

- Attach the MP4 natively — don't link to YouTube if you want autoplay. The MOV is only for
  the Gumroad video cover.
- Keep the "unsigned / not visually verified on a Mac" line. It prevents refunds and
  chargebacks, and testers trust it more, not less.
- Never call the teaser a screen recording. If someone asks, say it's an illustration made
  before the app ran on a Mac.
- Reply to every comment for the first 24–48 hours; "feels floaty in X" is the feedback that
  tunes the defaults.
- X: links reduce reach, but for a launch the direct link is worth it. Pin the post; after
  24 h, quote-repost with the best tester quote.
- Reddit: read the sub's rules first. Don't paste the same block into ten subs.
