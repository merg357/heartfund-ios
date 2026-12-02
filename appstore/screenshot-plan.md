# HeartFund — iOS screenshot plan (capture AFTER a signed/TestFlight build runs)

Android decks do not transfer 1:1; capture fresh frames from the iOS build in
the simulator (or a device) once the pipeline produces a runnable app, signed
in with the reviewer demo account so every screen is populated.

## Required sizes (App Store Connect, iPhone)
- **6.9" display:** 1320 × 2868 (iPhone 16 Pro Max class) — primary set
- **6.5" display:** 1242 × 2688 (accepted fallback set if 6.9" is supplied,
  App Store Connect scales; supply the 6.9" set first)
- iPad: the app is iPhone-only by design (TARGETED_DEVICE_FAMILY = 1); no
  iPad screenshots unless the family setting changes.

## Shot list (mirrors the proven Android vc3 deck, in order)
1. **Landing** — hero, plain-words what-it-does, "Everything's included"
2. **Challenge setup** — names + start (setup step)
3. **Join** — invite/join screen (partner side of the story)
4. **Dashboard** — today's mission, streak, both partners' totals
5. **Deposits** — gesture log with a photo memory
6. **Evaluate** — valuing a partner's deposit
7. **Results** — love report / sync verdict
8. **More** — everything-included screen, reminder toggle, account controls

## Capture method
- Simulator: `xcrun simctl io <device> screenshot` per screen, driven through
  the demo-account flow; or Xcode simulator manual pass.
- Keep the fleet screenshot standard: benefit headline overlays are added in
  the listing-art pass, frames themselves are the app's real UI at full size.
- Dark plum theme is the app's only theme — no light-mode set needed.
