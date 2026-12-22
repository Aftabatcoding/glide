# Pricing and Gumroad fees

All Gumroad numbers checked against Gumroad's help center / pricing page in December 2026.
Estimates only — tax is handled by Gumroad as merchant of record since 1 January 2025, and
card/PayPal processing can vary by region and payment method.

## Recommendation

1. **Launch now as Early Access, pay what you want.** Amount `$0`, *Allow customers to pay
   what they want* ON, Suggested Amount `$9`.
   - $0 downloads are free and Gumroad takes no fee on free sales.
   - If a buyer chooses to pay, Gumroad's minimum paid amount is **$0.99** (USD).
   - Suggested amount `$9` anchors the price without blocking testers who cannot pay yet.
   - Free downloads still capture a Gumroad email receipt, which is how you'll tell testers
     about the signed 1.0.
2. **Paid 1.0 after notarization + real-Mac QA: $12 one-time** (launch at $9 with a
   "launch" discount code is also reasonable). Avoid pricing below $5: the fixed
   $0.50 + $0.30 per-sale fees eat a huge share (see table).
3. **Do not use Gumroad Discover at launch** (30% fee). Direct/profile links keep the
   10% + $0.50 + card processing rate. You can opt into Discover later once the listing
   has category, tags, ratings on and at least one sale (Discover eligibility requires
   those).

## What Gumroad takes (direct sale, USD, typical US card)

- Gumroad fee: **10% + $0.50** per transaction (direct/profile link sales).
- Card processing: **2.9% + $0.30** — this is **on top of** the 10% + $0.50, not included.
- PayPal purchases: instead of card processing, PayPal's fees apply.
- High volume: once paid sales in a calendar month reach **$20,000**, new direct sales
  that month cost **5% + $0.50** (plus processing).
- Discover sales: flat **30%** including processing.
- Since **1 January 2025**, Gumroad is merchant of record and collects/remits sales tax
  and VAT worldwide.

| Buyer pays | Gumroad 10% + $0.50 | Card 2.9% + $0.30 | Total fees | You keep | % kept |
|---:|---:|---:|---:|---:|---:|
| $1.00 | $0.60 | $0.33 | $0.93 | **$0.07** | 7% |
| $3.00 | $0.80 | $0.39 | $1.19 | **$1.81** | 60% |
| $5.00 | $1.00 | $0.45 | $1.45 | **$3.56** | 71% |
| $9.00 | $1.40 | $0.56 | $1.96 | **$7.04** | 78% |
| $12.00 | $1.70 | $0.65 | $2.35 | **$9.65** | 80% |
| $15.00 | $2.00 | $0.74 | $2.74 | **$12.27** | 82% |
| $19.00 | $2.40 | $0.85 | $3.25 | **$15.75** | 83% |
| $0.99 (PWYW minimum paid) | $0.60 | $0.33 | $0.93 | **$0.06** | 6% |

Example: a $12 sale through Discover keeps $12 × 0.70 = **$8.40** (processing included).

## Payout rules to expect

- No monthly fee and no listing fee.
- Payout minimum balance: **$100 USD** (higher in some local currencies).
- Standard payout schedules (weekly/monthly/quarterly) hold each sale at least **7 days**
  and include sales made through the previous Friday; first payout on a new account can
  be reviewed and typically takes a few weeks.
- Payout methods: bank deposit in supported countries, otherwise PayPal (PayPal payouts
  carry a 2% fee per Gumroad's help pages; US instant payouts cost 3%). Gumroad does not
  pay out via Payoneer/Wise/cheque.
- Because of the $0.50 + $0.30 fixed fees and the $100 payout minimum, you need roughly
  14 sales at $9 (~$98.56 net) or 11 sales at $12 (~$106.15 net) before a first bank
  payout can clear. Early Access PWYW tips will take longer — that's expected; its job is
  feedback and an audience, not revenue.

## Suggested discounts / promos

- Early Access payers: if you later charge $12 for 1.0, consider sending them a 50% code
  as a thank-you (optional; they already receive all 0.1.x updates free).
- Launch code example: `LAUNCH50` for $9 → $4.50 on 1.0 for the first week.
- Never make a paid product permanently free via a public 100% code; use a limited
  discount instead. Use a 100% code only for your own test checkout.
