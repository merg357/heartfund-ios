# HeartFund iOS — Build Record

**App:** HeartFund (Android: `com.mergifystudios.heartfund`, live v1.0.2 vc3, paid-upfront $0.99)
**iOS project:** `~/workspace/appstore-apps/heartfund-ios/` · **Repo:** `heartfund-ios` (GitHub, private)
**Plan source:** `~/workspace/goals/apple-developer-enrollment-biowell-solutions-llc/hidden_files/ios-port-audit-vialera-heartfund.md` (§2)
**Web core:** `www/index.html` = byte copy of the Android build's assembled output
(`lovefund/build/assemble.py`, backend configured: true). **Unmodified.**

## Identity
- Bundle ID: `com.mergifystudios.heartfund` (matches Android package)
- Display name: HeartFund (matches Android label)
- Version: 1.0.2 / build 3 (parity with live Android vc3)
- Price model: paid app $0.99. **No IAP, no purchase code anywhere** (verified
  zero billing in the Android binary; the port adds none).

## Decisions
1. **Capacitor 7 shell, SPM** (no CocoaPods) around the unmodified web core.
2. **One custom Swift plugin** (`HeartFundBridge`, app target) reproduces the
   full `AndroidBridge` surface behind a document-start user script that
   defines `window.AndroidBridge` with the same names/signatures, so the
   shipped JS runs unchanged. The Android shell's BLOB_SHIM is injected
   verbatim (it is our own code) for `<a download>` blob exports.
3. **External links:** no `allowNavigation` in config → non-app http(s) links
   (privacy page, join page) open in the system browser, matching Android's
   `shouldOverrideUrlLoading` handoff.
4. **Icon:** repo stores `design/icon.svg` (text; identity mirrors the
   Android `make-graphics.py`: plum ground, pink→violet→blue gradient, white
   Material heart). CI renders the PNG sizes into the asset catalog
   (the GitHub snapshot route carries UTF-8 text only — no binaries).
5. **CI reports back through the repo:** the workflow's final step commits
   `ci-results/BUILD-RESULT-<run_id>.md` (status + xcodebuild log tail) to
   the `ci-results` branch, because the GitHub connector exposes no Actions
   read tools. That file is the build evidence of record.

## Bridge parity table
| AndroidBridge method (Android impl) | iOS implementation | Notes |
|---|---|---|
| `saveTextFile(name, content)` → write to app Downloads + toast | Plugin writes the file into the app's Documents dir, then presents `UIActivityViewController` (share/save-to-Files sheet) | User-visible save path on iOS; content identical |
| `saveBlob(b64, name)` → decode + same write (called by injected BLOB_SHIM) | Same as saveTextFile after base64 decode; the verbatim BLOB_SHIM is injected | Shipped JS contains no `<a download>` today; parity kept for the contract |
| `scheduleAlarm(id, delayMs, title, body)` → AlarmManager one-shot `setAndAllowWhileIdle`, re-armed by app on resume | `UNUserNotificationCenter` one-shot `UNTimeIntervalNotificationTrigger` (delayMs/1000), request id `hf-alarm-<id>` | Local notifications are exact by nature; no exact-alarm permission concept on iOS |
| `cancelAlarm(id)` → cancel PendingIntent | `removePendingNotificationRequests(withIdentifiers:)` | — |
| `notifStatus()` → **synchronous** return `"granted"`/`"prompt"` | Shim returns a cached status the plugin refreshes at load and after every prompt (`"granted"`/`"prompt"`/`"denied"`); JS only tests `!== "granted"` | Only async-capable divergence from Android; cache is warm before any user-driven call (status is first read from a settings toggle handler) |
| `requestNotifs()` → runtime permission prompt (API 33+) | `UNUserNotificationCenter.requestAuthorization([.alert, .sound, .badge])`, then cache refresh | — |
| `setCanBack(bool)` → gates hardware Back → `__hfBack()` | Stored only. iOS has no hardware/gesture back routed to the page; the page's own in-app back control (BACK-NAV-STANDARD) is the parity path | Honest no-op, logged per audit fallback rule |
| *(shell)* `window.__setInsets(topCss, bottomCss)` pushed on inset change | Plugin pushes real `safeAreaInsets` (points == CSS px) after load, on rotation/foreground; JS probe via `env(safe-area-inset-*)` as backup | Page ships `viewport-fit=cover`, so env() values are real |
| *(shell)* `window.__onNativeResume()` on `onResume` | Plugin observes `UIApplication.didBecomeActiveNotification` and evaluates the call | Deterministic native push, no JS listener dependency |
| *(shell)* WebChromeClient file chooser (photo upload) | WKWebView/Capacitor native `<input type="file">` handling (system picker) | No plugin code needed |
| *(shell)* http(s) → external browser | Capacitor default (no allowNavigation) → system browser | See Decision 3 |

## Workflow runs
**BLOCKED before first run — repo creation (2026-12-02).** The project is
complete locally (29 text files, manifest-verified) and the workflow runs
mode (a) automatically on push to `main`. But the repo does not exist yet:
creating it through the connected GitHub integration failed with
`403 Resource not accessible by integration` on `POST /user/repos` — the
Muse GitHub App's installation cannot create repositories under the
`merg357` account. No existing repo is a suitable home (all are unrelated
projects). **Unblock (one minute, account holder):** create an empty
*private* repo named `heartfund-ios` under github.com/merg357 and include it
in the Muse GitHub App's repository selection. Then the snapshot push +
push-triggered compile-proof run proceed with no further setup. Per task
limits, no alternate/paid build service was substituted.

## Remaining gates (in order)
1. **Apple Developer membership activation** — account still shows Pending on
   Apple's side (paid 2026-12-02). Nothing signed can happen until the team
   exists. Owner: Apple processing; watcher already on the goal.
2. **App Store Connect API key** — once the team is active: create an ASC API
   key (App Store Connect → Users and Access → Integrations) and set repo
   secrets `ASC_API_KEY_ID`, `ASC_API_ISSUER_ID`, `ASC_API_KEY_P8`
   (base64 of the .p8), `ASC_TEAM_ID`.
3. **Signed archive** — run the workflow with `mode=signed`; it archives with
   automatic signing (`-allowProvisioningUpdates`, API-key auth), exports the
   IPA and uploads to TestFlight in the same job.
4. **TestFlight → review** — install the TestFlight build, run the per-item
   bridge QC pass + capture the screenshot set (`appstore/screenshot-plan.md`),
   then submit with `appstore/listing.md` + `appstore/review-notes.md` and
   the demo-account credentials from `lovefund/backend/server-notes.md`
   pasted into App Review Information (never committed).
