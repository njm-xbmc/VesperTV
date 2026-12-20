# VesperTV subscription on the App Store builds

Owner, 2026-12-15: "free trials and subscriptions". Only the TestFlight / App
Store archive on iPhone, iPad and Apple TV (`kAppStoreBinary` + `kPaywallBuild`
+ `isAppleTv` / `isIosTarget`: `AppPurchase.required`). `kPaywallBuild` =
`--dart-define=VESPER_PAYWALL=true`, set only on the testflight steps of
ios-build.yml / tvos-build.yml: the sideloaded .ipa (Game Room) never asks,
so it keeps playing before the products exist in App Store Connect. Android, Windows, Linux and Mac never ask for money and
never run any of this.

## Products (App Store Connect, the owner's job)

- `app.vespertv.player.yearly`: auto-renewable subscription, one subscription
  group, with a 7-day **free trial** as its introductory offer.
- `app.vespertv.player.lifetime`: non-consumable.
- Universal purchase: iPhone, iPad and Apple TV share the bundle id
  `app.vespertv.player`, so one purchase covers all of them.
- The In-App Purchase capability is on the App ID by default (no entitlement
  key needed in `Runner.entitlements`).

## What is gated

Setup stays open: the welcome, adding a playlist, browsing, Settings, the
walkthrough. A **video opening** needs the trial, the subscription or Lifetime:
the gate is in `openDesktopStream` (lib/services/desktop_stream_setup.dart),
which every Apple video goes through (mpv and AetherEngine, full screen,
preview, mini player, Multiview, catch-up, recovery). Trailers
(`playlistId == 'trailer'`) stay open. A refused video stops its player and
opens the paywall once (`AppPurchase.askToSubscribe`).

**TestFlight before the products exist** (owner, 2026-12-15, TestFlight 1320: "I just want it on
testflight I don't want to send it to review yet"; the Paid Apps agreement stays "Pending User Info"
until the tax numbers are in, so StoreKit sells nothing and nobody could start the trial): the gate
is open (`AppPurchase.sandboxOpen`) only when nothing is owned, StoreKit's environment is the
**sandbox** (Swift `environment`: the VERIFIED AppTransaction, iOS / tvOS 16+; 15, unverified or no
answer = unknown = gated) AND the products can't be loaded (none, or an error). Production and Xcode's
StoreKit testing never open this way. Checked at every refresh (start, return to the app, StoreKit
change): once the products load in the sandbox, the normal gate and the sandbox's no-charge purchases
apply. Send log `Purchase: products unavailable in sandbox: open (TestFlight)` /
`Purchase: StoreKit environment sandbox`. App Review runs in the sandbox too: the products must load
there (agreement active, purchases added to the version), or the reviewer sees no paywall.

Not gated, on purpose: V-Musik fed by a V-Musik server (its own audio player).
Owner, 2026-12-15: "it's okay for VMusik ... If it gets out there I'm fine with
people using this for free". TestFlight purchases are StoreKit sandbox (no
charge); nothing here tells sandbox from production.

## How

- General's review (2026-12-15) fixed: only our two product ids count (no
  upgraded-away ones), a subscription in its billing grace period stays on
  until `gracePeriodExpirationDate`, a restore the App Store didn't answer
  says so (not "nothing to restore"), the price line is the most prominent
  element (3.1.2), a close button on iPhone / iPad, one paywall at a time from
  every way in, Screen Time's "no purchases" is said (`canPay`). Left as is:
  `purchase(confirmIn:)` (17+, only needed with several windows).
- Swift `VesperPurchase` in both runners' AppDelegate.swift (channel
  `vespertv/purchase`), StoreKit 2, no server, no plugin (`in_app_purchase` has
  no tvOS support): `entitlement` (Transaction.currentEntitlements, verified,
  not revoked, not expired), `products` (displayPrice, period, and the free
  trial only while `isEligibleForIntroOffer`), `buy`, `restore`
  (AppStore.sync), `manage` (AppStore.showManageSubscriptions on iPhone / iPad;
  Apple TV has none, the page says where it is). Transaction.updates are
  finished and sent to Dart as `changed`.
- Dart `AppPurchase` (lib/services/app_purchase.dart): asks at start, on
  return to the app and on `changed`. The last answer is kept in
  `vesper_purchase_state` (device-only, in `_transferSkipPrefixes`: never
  transferred, synced or backed up), so a launch with no network keeps
  working when the channel itself fails. StoreKit answers from the device's
  own copy even offline, so a renewal made while offline isn't on it yet: a
  kept subscription that ran out BY ITS DATE less than 3 days ago stays on
  when StoreKit says nothing; one that StoreKit drops before its date (a
  refund) ends at once. With nothing known
  yet the gate waits up to 6 s for StoreKit's first answer.
- Paywall `PaywallScreen` (lib/screens/purchase/paywall_screen.dart): glass on
  the Settings backdrop, Up / Down through the buttons (Left / Right in the
  links row), Back closes it. Price, period and the trial line come from
  StoreKit, never the app. Restore Purchases, Manage subscription, Terms of Use
  (Apple's standard EULA) and the privacy policy (vespertv.app/privacy.html):
  iPhone opens them, Apple TV shows a code to scan. The renewal disclosure
  App Review 3.1.2 asks for is at the bottom.
- Entry points: the gate, Settings > Help > VesperTV subscription (subtitle =
  the status), the walkthrough's last page (a line + Subscription button while
  nothing is owned).

## Checked / not checked

- analyze, the full suite, `test/app_purchase_test.dart` (fake StoreKit:
  gate, cache, offline, grace, paywall focus / buy / restore),
  `tools/appstore/check_apple_path.sh`.
- Swift is compiled only by the iOS / tvOS CI. Never run against StoreKit yet:
  needs the products in App Store Connect (or a StoreKit configuration file
  in Xcode) and a TestFlight / sandbox account.
- The Terms of Use (Apple's EULA) link must also be in the App Store Connect
  metadata (owner).
- Wording: the app is never called free on Apple; only "free trial" (Apple's
  own term for the introductory offer).
