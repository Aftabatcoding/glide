# Product FAQ

Use this as a "Questions" section at the end of the listing (if you want it visible before
purchase) and as the basis for support replies. Trim anything that doesn't apply to the
variant you're listing.

**Is this the finished app?**
Not yet. The current download is an Early Access alpha (0.1.0). The scrolling engine, tests
and settings logic are working; the Settings panel has not yet been visually verified on a
physical Mac and the build is not signed/notarized by Apple. It's listed pay-what-you-want
(including $0) so testers can try it early and help steer it.

**Will macOS block it?**
Yes, the first time. Because the alpha isn't notarized, macOS shows a warning. Move
`Glide.app` to Applications, run
`xattr -dr com.apple.quarantine /Applications/Glide.app` in Terminal (or right-click →
Open), and launch again. The paid 1.0 release will be signed and notarized and won't need
this step.

**What is Accessibility permission used for? Does it log my keystrokes?**
macOS requires Accessibility for any app that reads scroll-wheel/mouse events and posts
smoothed output. Glide's event tap requests only scroll-wheel and mouse-button event
types — not keyboard events. It has no keylogging, no logging of your input, no telemetry
and makes no network connections. You can revoke the permission at any time in System
Settings → Privacy & Security → Accessibility and Glide stops immediately.

**Which mice does it work with?**
Any third-party mouse that emits a normal macOS scroll wheel event — Logitech, Razer,
Microsoft, generic USB/Bluetooth/2.4 GHz mice. Side buttons need to be sent as standard
mouse button events (most are). Trackpads, Magic Mouse and built-in Apple inputs pass
through untouched. The alpha has not yet been tested on every model; if yours misbehaves,
report it.

**Does it work with the Magic Mouse or trackpad?**
They are not modified. Glide's scroll engine targets line-based wheel input; Apple's
continuous input is left alone.

**Which macOS versions and Macs are supported?**
macOS 13 Ventura or later, on Apple silicon and Intel Macs (universal binary). The alpha
has been built and tested in CI, not yet on physical Macs across every OS version.

**Can I use a different feel for a specific app?**
Yes. Open Settings → Profiles, add a profile for a running app, give it its own feel. The
profile applies automatically while that app is frontmost.

**How do I change button bindings (Mission Control, Back/Forward, Spaces)?**
In this alpha, edit `~/Library/Application Support/Glide/config.json`. The download
includes `config.sample.json` with examples (middle-click → Mission Control, back/forward
→ Cmd+[ / Cmd+], hold back + move → switch Spaces, middle-click drag → drag, Figma slower
profile). Copy it over `config.json` and relaunch. An in-app bindings editor is planned.

**Why is the app not signed yet?**
Signing and notarization require a paid Apple Developer Program membership ($99/year) and
a physical Mac for real-hardware QA. Those are the next milestones; buying early helps
fund them.

**How do updates work?**
For now, updates are manual: download the latest zip from the same Gumroad product page.
Automatic updates are not built yet. Paid 0.1.x updates are free.

**Does Glide run in the background?**
Yes — it's a menu-bar-only app (no Dock icon). Quit it from the menu-bar item any time. It
parks its display-link clock when idle so it isn't doing work when you aren't scrolling.

**How do I uninstall it?**
Quit Glide, drag `Glide.app` from Applications to the Trash, optionally remove
`~/Library/Application Support/Glide`, and remove Glide from System Settings → Privacy &
Security → Accessibility.

**Can I use one license on my work Mac and home Mac?**
The personal license covers Macs you own or control. Don't share the download link or files
with others.

**What's the refund policy?**
30 days, no questions asked. Reply to your Gumroad receipt or use the product Contact
button.

**Where do I report a bug or send feedback?**
Use the Contact button on the product page or reply to your Gumroad receipt. Include macOS
version, Mac model, mouse make/model + connection, the app you were scrolling in, and
expected vs actual behaviour.
