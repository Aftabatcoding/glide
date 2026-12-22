# Support reply templates

Copy, paste, personalise the greeting, send from the Gumroad receipt/Contact thread. Keep
replies short, honest and friendly. Never argue about a refund.

---

## 1. macOS blocks the app ("Glide is damaged", "cannot be opened", "unidentified developer")

> Hi [name],
>
> Thanks for trying Glide — sorry for the scare. That warning is expected for this Early
> Access build because it isn't signed/notarized by Apple yet. The app itself is fine.
>
> Please do this once:
> 1. Make sure `Glide.app` is in your Applications folder (not still inside the zip).
> 2. Open Terminal (Applications → Utilities → Terminal) and run:
>    `xattr -dr com.apple.quarantine /Applications/Glide.app`
> 3. Launch Glide again. If macOS still complains, right-click `Glide.app` → Open → Open.
>
> Please don't turn off Gatekeeper globally. The signed 1.0 release won't need this step.
> Let me know how you get on.
>
> — [Your name]

---

## 2. Menu bar shows the hollow circle / Accessibility doesn't stick

> Hi [name],
>
> Glide needs macOS Accessibility permission to read and smooth scroll events. If the
> menu-bar item still shows "Glide ○" (hollow circle):
>
> 1. Open System Settings → Privacy & Security → Accessibility.
> 2. Make sure Glide is switched ON. If it isn't listed, click + and add `Glide.app` from
>    Applications.
> 3. If it's already on, switch Glide off and on again, then relaunch Glide.
> 4. The menu-bar item should change to "Glide ●" within a second or two.
>
> You can revoke this permission at any time; Glide stops immediately when you do.
> Let me know your macOS version if it still won't start and I'll dig in.
>
> — [Your name]

---

## 3. Scrolling feels too fast / slow / floaty / not smooth

> Hi [name],
>
> Thanks — this is exactly the feedback I need for tuning the defaults. Quick things to try
> in Glide ● → Settings… (⌘,):
>
> - **Feel → Speed** for overall distance; **Inertia** for how long it glides; **Response**
>   for how quickly it reacts; **Acceleration** for how much fast flicks speed up.
> - Try the **Calibration** tab: four quick answers + Apply Calibration makes a proportional
>   correction in the direction you choose.
> - Make sure "Apply to" says **Default (all apps)** (or the profile for the app you're
>   testing).
>
> Could you tell me your mouse model, macOS version, and the app you were scrolling in?
> And what you'd want instead (e.g. "shorter glide", "less sensitive at slow speeds")? I'll
> fold it into the next defaults pass.
>
> — [Your name]

---

## 4. "How do I set up side buttons / Mission Control / Spaces?"

> Hi [name],
>
> Button bindings are edited in the config file in this alpha (an in-app bindings editor
> isn't built yet). The download includes `config.sample.json` with ready-made examples:
> middle click → Mission Control, middle-click drag → drag, back/forward → Cmd+[ / Cmd+],
> and hold back + move left/right → switch Spaces.
>
> To use it:
> 1. Quit Glide.
> 2. Back up your current config, then copy the sample over it:
>    `cp "$HOME/Library/Application Support/Glide/config.json" "$HOME/Library/Application Support/Glide/config.backup.json"`
>    `cp "$HOME/Downloads/Glide-0.1.0/config.sample.json" "$HOME/Library/Application Support/Glide/config.json"`
>    (Adjust the sample path if you unzipped somewhere else. This replaces your Settings
>    values with the sample's.)
> 3. Relaunch Glide.
>
> Buttons are named `left`, `right`, `middle`, `back`, `forward`; triggers include `click`,
> `doubleClick`, `longPress`, `clickDrag`, `holdMoveUp/Down/Left/Right`. Unbound buttons pass
> through normally. Tell me what button/action you're after and I can send a snippet.
>
> — [Your name]

---

## 5. Refund request

> Hi [name],
>
> Absolutely — I've issued a refund for your order through Gumroad. It goes back to your
> original payment method; Gumroad or your bank may take a few business days to show it.
> You don't need to delete anything urgently, but please stop using the app and remove your
> copy once the refund lands.
>
> If you have 30 seconds, I'd genuinely value knowing what didn't work (feel, install,
> missing feature) — it helps me make the next version better. Either way, thanks for
> trying Glide.
>
> — [Your name]

*(Process the refund from the Gumroad sale page: open the sale → Refund. If a license key
was issued, Gumroad disables it; the app doesn't check keys yet.)*

---

## 6. Bug report — acknowledgement + info request

> Hi [name],
>
> Thanks for reporting this — sorry it's misbehaving. Could you send a few details so I can
> reproduce it?
>
> - macOS version and Mac model (Apple silicon or Intel)
> - mouse make/model and connection (USB, Bluetooth, 2.4 GHz dongle)
> - which app(s) you were scrolling in
> - what happened vs what you expected
> - whether Settings → Feel / Profiles had any non-default values
> - if possible, a screenshot of the Settings tab involved
>
> Thanks — I'll get back to you once I've had a look.
>
> — [Your name]

---

## 7. Feature request

> Hi [name],
>
> Thanks for the suggestion — [feature] isn't in the current Early Access build, and I've
> added it to the list. Right now the focus is signing/notarization, real-mouse feel tuning,
> and an in-app bindings editor; after that I'll look at the most-requested items.
>
> I'll post an update on the product page when there's something new. Appreciate you
> taking the time to write.
>
> — [Your name]

---

## 8. "Do I get updates? / How do I update? / Where's my license key?"

> Hi [name],
>
> Updates in this alpha are manual: redownload the latest zip from the same Gumroad product
> page (or your receipt link) and replace `Glide.app` in Applications. Your
> `config.json` in `~/Library/Application Support/Glide/` stays in place, so settings carry
> over. 0.1.x updates are free for everyone who has the product.
>
> License keys: this Early Access build doesn't use license keys yet — there's nothing to
> activate. When licensing is added for a paid release, existing supporters will be looked
> after and I'll explain the steps.
>
> — [Your name]

---

## 9. "Does this work with Magic Mouse / trackpad? / Which mice?"

> Hi [name],
>
> Glide is built for third-party wheel mice (Logitech, Razer, Microsoft, generic USB/
> Bluetooth/dongle mice). Trackpads and Magic Mouse pass straight through untouched, so
> Glide won't interfere with them.
>
> If your mouse has special vendor software (e.g. Logitech Options+) remapping side buttons,
> there can be overlap — tell me the model and what you're seeing and I'll help sort it out.
> The alpha hasn't been tested on every model yet, so reports are welcome.
>
> — [Your name]

---

## General rules

- Reply within a day or two; a fast, honest reply prevents most chargebacks.
- Never promise a release date or a feature that isn't shipped.
- If someone reports a security/privacy concern, take it seriously and reply promptly.
- Refund without friction inside 30 days; note the reason internally for your QA log.
