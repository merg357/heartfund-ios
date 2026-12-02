# HeartFund — App Store Connect listing pack (PREPARED, not submitted)

Submission is gated on Apple Developer membership activation (account still
Pending at pack time, 2026-12-02). Price, categories and copy below mirror the
live Google Play listing for the same app (v1.0.2, paid-upfront $0.99).

## Identity
- **Name** (30 chars): `HeartFund: Couples Challenge` (29)
- **Subtitle** (30 chars): `A 30-day game for two` (22)
- **Bundle ID:** com.mergifystudios.heartfund
- **SKU:** heartfund-ios
- **Primary category:** Lifestyle
- **Secondary category:** Entertainment
- **Price:** USD 0.99 (paid app; price schedule set in App Store Connect at
  submission). **No in-app purchases exist or will be created.**
- **Age rating:** answer the questionnaire honestly at submission; expected
  4+ (no objectionable content; account-based user content is invite-only
  between two partners, not public).

## Promotional text (170 chars)
A 30-day challenge for two: log the little things you do for each other, value them, and see how in sync you really are. No real money — every dollar is a score.

## Description
Is your relationship broke? Invest in your love.

HeartFund turns the little things you do for each other into a 30-day challenge for two. One of you starts a challenge and invites the other — joining takes an email, a password, and the invite link.

How it plays
• Make deposits: log the gestures — the morning coffee, the back rub, the date night — and give each a score value and a love language.
• Value each other: your partner puts their own value on what your gestures were worth to them. You do the same for theirs.
• Follow the daily mission: one small idea a day, plus a streak to keep alive.
• Read the report: are you perfectly in sync, on the same wavelength, or is there a gentle gap to close? See this week's love report, both love languages side by side, and how your values compare.
• Earn trophies: First Deposit, High Roller, a 7-day streak, Perfect Sync, and finishing all 30 days.

No real money. Ever.
Every dollar inside a challenge is a score, not money — nothing is charged, sent, or owed for deposits. HeartFund itself is a one-time $0.99 on the App Store, and that is the only price: there are no in-app purchases, no subscriptions, and nothing to unlock.

Private by construction
A challenge is visible only to you and the partner who joined it — joining works only for the exact email that was invited. No public profiles, no feeds, no strangers, no ads, no trackers. You can delete your account and everything in it from inside the app, any time.

Everything included
Every feature is in for everyone: unlimited challenges, photo memories on your deposits, and your full report history. No tiers, no locks, no upsells.

HeartFund is a game about paying attention to each other. Talk to your partner about what the scores mean to you — the app just keeps count.

## Keywords (100 chars, comma-separated)
couples,relationship,challenge,love language,partner game,30 day,streak,romance,two player,together

## URLs
- **Privacy Policy URL:** https://mergifystudios.com/heartfund/privacy.html
- **Support URL:** https://mergifystudios.com/heartfund/join
  (the app's invite/join page; carries the contact path used across the fleet)

## App Privacy label (honest posture, from the Play data-safety record)
Data is collected and linked to the user's identity, used for App
Functionality only, and NOT used for tracking:
- **Contact Info:** Email Address; Name (display/partner names the user enters)
- **User Content:** Photos (optional deposit attachments); Other User Content
  (deposits, values, categories, evaluations, trophies)
- **Identifiers:** User ID (Supabase account id, app functionality)

Not collected: location, contacts, financial info (all in-app dollar figures
are symbolic game scores — no real money moves anywhere in the app),
browsing/search history, health data, diagnostics/analytics (no analytics or
crash SDK is bundled). Backend processing is by Supabase as service provider
(auth, database, private photo storage), over HTTPS; data is visible only to
the account holder and the one invited partner on the same challenge
(row-level security). In-app account deletion (More → Account → Delete my
account) removes the account and its content immediately.

## App Review Information
- **Sign-in required:** Yes — email + password account (Supabase Auth).
- **Demo account:** a reviewer test account is on file with the developer in
  `backend/server-notes.md` (Google Play review used the same account). Paste
  its credentials into the App Review Information username/password fields at
  submission time. Never commit the values to this repo.
- **Notes for review:** see `appstore/review-notes.md`.
