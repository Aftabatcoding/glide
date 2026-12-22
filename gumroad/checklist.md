# Gumroad setup checklist

Work top to bottom. Gumroad's UI labels change occasionally; match by meaning. Tick boxes
as you go.

## 0. Choose the listing variant

- [ ] **Early Access (recommended now):** pay what you want, $0 minimum, suggested $9.
  Use `listing/description-early-access.html`, upload the unsigned zip, and keep the
  "unsigned / not visually verified on a physical Mac" disclosures in the copy.
- [ ] **Paid 1.0 (only after the gate):** signed + notarized build, real-Mac QA complete
  (`RELEASE.md`), price $12 fixed, use `listing/description-paid-v1.html`, upload the
  notarized `Glide.dmg`. Never paste the paid copy while the build is still unsigned.

## 1. Get the upload file ready

- [ ] Push the repo (this `gumroad/` folder + `Scripts/make-gumroad-zip.sh` + the CI step).
- [ ] Open GitHub → Actions → latest green run on `master` → wait for `test` to finish.
- [ ] Download the **`Glide-macOS-zip`** artifact and unzip the downloaded artifact once.
  The file to upload is `Glide-0.1.0-macOS-universal.zip` (or the version shown).
  - Alternative: `gh run download <run-id> -R Aftabatcoding/glide -n Glide-macOS-zip -D gumroad/dist`
    puts it straight into `gumroad/dist/` (gitignored).
  - Do **not** upload the raw `Glide-unsigned` artifact; it does not contain the README,
    sample config or legal files.
- [ ] Sanity-check the zip contains: `Glide-0.1.0/Glide.app`, `READ-ME-FIRST.txt`,
  `config.sample.json`, `LICENSE.txt`, `PRIVACY.txt`. The CI log prints `unzip -l`.
- [ ] (If you have a Mac) Unzip, open the README, launch and install once yourself before
  charging anything.

## 2. Gumroad account (one-time)

- [ ] Create/sign in at gumroad.com and verify your email.
- [ ] Complete your creator profile: name, short bio, avatar (the square thumbnail works),
  and a profile URL you like (`<username>.gumroad.com`).
- [ ] Add a payout method (bank account where supported, otherwise PayPal). Note Gumroad's
  $100 minimum payout balance and its 7-day hold on sales; first payouts on new accounts
  may be reviewed and take a few weeks.
- [ ] Complete any identity/tax verification Gumroad asks for.
- [ ] Know the fees before pricing: direct sale 10% + $0.50 plus card 2.9% + $0.30;
  Discover 30% all-in; Gumroad is merchant of record for sales tax/VAT since 1 Jan 2025.
  See `listing/pricing-and-fees.md`.

## 3. Create the product

- [ ] Gumroad dashboard → **Products → New product → Digital product**.
- [ ] **Name, URL, summary, category, tags:** copy from `listing/product-fields.md`.
- [ ] **Description:** open `listing/description-early-access.html` in a browser →
  Ctrl+A / ⌘A → copy → paste into Gumroad's description editor. Check heading levels,
  bold, lists and code styling survived; fix anything Gumroad stripped.
- [ ] **Price:** Early Access → set Amount `$0`; turn on **Allow customers to pay what you
  want**; Suggested Amount `$9`. (Paid 1.0 → `$12` fixed.)
- [ ] **Content tab:** upload `Glide-0.1.0-macOS-universal.zip`. Paste the content-page intro
  from `product-fields.md` above the file.
- [ ] **License keys:** leave **off** for Early Access. The app has no license-key
  verification yet, so a key would be cosmetic. Turn on later only when the app verifies
  keys via Gumroad's license API (and then add the "License key" content block).
- [ ] **Cover:** upload `assets/cover-2560x1440.png` first. Add real screenshots as extra
  covers once captured (see `assets/image-specs.md`).
- [ ] **Thumbnail:** upload `assets/thumbnail-1024x1024.png`.
- [ ] **Video cover (optional):** upload `assets/glide-teaser-16x9.mov` as a cover *after*
  the image. It is an 8-second illustration, not app footage — keep the image first and
  don't label the video as a screen recording.
- [ ] **Receipt / thank-you note:** paste the receipt note from `product-fields.md` if the
  editor offers one.
- [ ] **Refund policy:** ensure the 30-day promise appears in the listing (already in the
  description and FAQ) and in your Gumroad refund/support settings where available. Keep
  `legal/REFUND.md` handy for replies.
- [ ] **Share tab:** confirm the permalink, category, tags, and ratings ON. Leave Gumroad
  Discover OFF at launch (30% fee); you can enable it later once the product has a category,
  tags, ratings and at least one sale.

## 4. Preview and test

- [ ] Open the product preview link in a private window and on a phone width. Check the
  hero copy, "Early Access" callout, cover cropping, price display ("$0+" / pay what you
  want), and that the first lines say it is unsigned alpha.
- [ ] Do a test checkout for yourself:
  - create a **100% off discount code** (e.g. `SELFTEST`, limited to 1 use) and "buy" the
    product with your own email — or use Gumroad's test-purchase option if shown;
  - verify the receipt email arrives with the download link;
  - download the zip from the buyer side and confirm the files are all there;
  - if possible, open it on a Mac, follow `READ-ME-FIRST.txt` start to finish, and note
    anything confusing;
  - deactivate/delete the test code afterward.
- [ ] Check the download works while logged out (buyers don't need a Gumroad account;
  Gumroad emails them a download link / they can use the receipt link).
- [ ] Optional: have one friend on a Mac buy with a 100% code and report friction before
  you post publicly.

## 5. Publish

- [ ] Click **Publish**; copy the public product URL.
- [ ] Open the public page logged out; confirm it loads and the price shows correctly.
- [ ] Post using `launch/launch-kit.md` (replace `<GUMROAD_LINK>` first). Don't spam
  identical posts across subreddits; read each community's self-promotion rules.
- [ ] Pin the product link in your GitHub repo's README/About if you want (optional; README
  currently points testers at CI artifacts for alpha testing — update it once the Gumroad
  page is live if you want buyers routed there instead).

## 6. After launch

- [ ] Reply to buyers via the Gumroad receipt/Contact button. Use `support/canned-replies.md`.
- [ ] Log every bug/feel report in a simple file (date, macOS, mouse, app, issue). Fix the
  top three, then ship an updated zip to the same product and tell buyers via Gumroad's
  email/update feature or by reply.
- [ ] If you later ship paid 1.0: complete the release gate (signed + notarized + QA),
  swap to `description-paid-v1`, upload `Glide.dmg`, set Amount `$12`, remove the EA
  "unsigned" callout, and consider a thank-you code for Early Access payers.
- [ ] Consider enabling Gumroad Discover only after you have some sales/ratings and are
  comfortable with the 30% cut on Discover-sourced sales.
