# HeartFund — notes for App Review (paste into App Store Connect at submission)

Thank you for reviewing HeartFund.

WHAT THE APP IS
HeartFund is a 30-day challenge game for exactly two people (a couple). One
partner creates a challenge and invites the other by email; the invitee can
join only with the exact email address that was invited. Together they log
small gestures for each other ("deposits"), value each other's gestures, get
one daily mission, and read a weekly "love report" comparing their values.

NO REAL MONEY
Every dollar figure inside the app is a symbolic game score. No real money is
charged, sent, held, or owed for deposits, and the app contains no payment
processing of any kind. The app itself is a paid download ($0.99) and contains
NO in-app purchases, subscriptions, or unlockable content.

HOW TO REVIEW
1. Sign in with the demo account provided in the App Review Information
   fields (please do not create a new account — the backend email provider
   rate-limits fresh signups, and the demo account is already paired into a
   live challenge so every screen is populated).
2. The demo challenge shows the full loop: dashboard with today's mission and
   streak, deposits with photos, the evaluate flow, results/report, trophies,
   and the More screen.
3. Account deletion is available in-app at More → Account → Delete my
   account (please do not delete the demo account).

PRIVACY
Accounts and challenge content are stored with our backend provider
(Supabase) over HTTPS and are visible only to the two partners on a challenge
(server-side row-level security restricts every row to those two accounts).
No advertising, no analytics, no tracking SDKs. Privacy policy:
https://mergifystudios.com/heartfund/privacy.html

The daily-mission reminder is an optional local notification the user can
turn on in the More screen; it is scheduled on-device only.
