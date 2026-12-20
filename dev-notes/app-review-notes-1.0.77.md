# App Review notes: VesperTV 1.0.77 (DRAFT, not submitted)

Draft for the App Store submission of the iPhone / iPad + Apple TV build after TestFlight 1.0.77. **Nothing is
submitted** until the owner says go. The text in "Notes for the reviewer" is what goes in App Store Connect >
App Review Information > Notes; the rest is for the owner.

The Apple version is a **paid app** (in-app purchases). Never call it "free" in the notes, the description,
screenshots or the What's New text. "No ads, no tracking" is fine.

## Before submitting (owner, App Store Connect)

- [ ] **Paid Apps Agreement** signed (Business > Agreements), with **banking and tax** forms done. Until it is
      active, in-app purchases can't be sold or reviewed.
- [ ] **In-app purchases created**, matching El Capitain's `claude/apple-purchase` product ids (check them there):
  - a subscription group with the **yearly** auto-renewable subscription, **$9.99 a year**, and its
    **introductory offer: 7 days** (App Store Connect calls the type "Free"; that word stays inside App Store
    Connect, not in our texts);
  - the **Lifetime** non-consumable purchase, price set.
- [ ] Each purchase has its display name, description and **review screenshot** (the purchase screen), and is
      **added to this app version** ("In-App Purchases and Subscriptions" on the version page). The first
      purchases of an app must be submitted with a new version, or review never sees them.
- [ ] App price: the download itself (free download + purchases, or a price): the owner's call. The notes below
      assume a free download with the purchases inside. If the download is priced, take out the "Free
      download" line in the owner's metadata, never in ours.
- [ ] **Guideline 3.1.2 (subscriptions)**: the purchase screen shows the price per year, the 7-day trial, that it
      renews until cancelled, **Restore Purchases**, and links to the **Terms of Use (EULA)** and the **Privacy
      Policy** (vespertv.app/privacy.html). The same two links in the App Store description / metadata (Apple's
      standard EULA is fine: link it).
- [ ] Sandbox tester (Users and Access > Sandbox) to try the purchase on TestFlight first. The reviewer uses
      Apple's own sandbox account: nothing to give them.
- [ ] Demo playlist still has a guide: `python tools/demo/build_demo.py --guide` before **2027-02-07** (it runs
      out 90 days after each build; branding-and-site.md).
- [ ] App Privacy answers unchanged (no tracking, no ads; crash / Send log only when the viewer sends one).
- [ ] Description / screenshots: no Android, APK, Fire TV sideloading, Downloader code, torrent, debrid,
      add-on names, YouTube or Spotify.

## Notes for the reviewer (paste into App Review Information > Notes)

> VesperTV is a media player for the viewer's own sources: their own IPTV subscription (an M3U link or an
> Xtream Codes login) and their own Jellyfin, Emby or Plex media server. The app ships no channels, films or
> shows and recommends none.
>
> **To try it without a subscription:** open the app, choose to add a playlist, pick M3U and enter
> `https://vespertv.app/demo/vesper-demo.m3u` (name: anything), and `https://vespertv.app/demo/guide.xml` in
> the EPG (XMLTV) URL field for the TV guide. This demo holds public-domain and Creative Commons films and test
> streams (credits at https://vespertv.app/demo/). Live TV, the guide, Movies, TV Shows, Search and
> Multiview all work with it.
>
> **Purchases:** setting up and browsing are open to everyone; playing a video needs the 7-day trial, the
> yearly subscription (app.vespertv.player.yearly) or the one-time Lifetime purchase
> (app.vespertv.player.lifetime). The purchase screen is **Settings > Help > VesperTV subscription**; it also
> opens the first time a video needs it, and from the last page of the setup walkthrough. Restore Purchases,
> Manage subscription, the Terms of Use and the Privacy Policy are on the same screen. Both purchases can be
> tested with your sandbox account; one purchase covers iPhone, iPad and Apple TV.
>
> **About the earlier rejection (Guideline 2.5.19, builds 921 and 929):** those builds carried code for
> torrent and debrid streaming that was hidden at run time. Since then, every Apple build is compiled with
> that code left out of the binary (a compile-time switch), and each build is checked before upload: no
> torrent, debrid, usenet or add-on-store code or text is in it.
>
> **What's New** (Media Hub) lists recent film and series releases (titles and posters from public metadata)
> and plays them only from the viewer's own connected media server. With no server connected it doesn't
> appear.
>
> **Local network:** VesperTV asks for local network access to reach the viewer's own media server or shared
> folder, to copy a setup from another device on the same Wi-Fi, for **Set up through my phone** (the Apple
> TV's first setup shows a code; the viewer's phone on the same Wi-Fi fills in the steps), for Play on TV (a phone sends what to play to
> VesperTV on a TV) and for **Vesper Remote**: an iPhone, or any phone's browser after scanning a code the
> Apple TV shows (Settings > Backup & devices > Vesper Remote), works as a remote for VesperTV on the Apple TV,
> on the same Wi-Fi only, encrypted, VesperTV's own screens only.
>
> **Remote assistance** (Settings > Help > Help someone): with the other person's consent on their own
> device (they read out a code and confirm a check number), a helper sees and presses VesperTV's own screens
> to set it up for them. End-to-end encrypted; nothing outside VesperTV is reachable.

## Kept out of the notes on purpose

- Android-only features (recording, Remote buttons, launcher rows, the remote's TV side on Android boxes).
- The test-build channel, the updater (App Store builds have none), anything about sideloading.

## Open before sending (for The Prez / owner)

- Purchase screen filled in from `claude/apple-purchase` (TestFlight 1318): Settings > Help > VesperTV
  subscription, product ids app.vespertv.player.yearly / app.vespertv.player.lifetime (owner created them
  2026-12-15). The paywall is only in TestFlight / App Store archives (`VESPER_PAYWALL`), never Game Room.
- TestFlight 1320 plays without a purchase while StoreKit has no products in the sandbox
  (apple-purchase.md, "TestFlight before the products exist"). App Review is the sandbox too: before
  sending, check on TestFlight that the paywall shows the prices (agreement active, both purchases
  added to the version), or the reviewer never sees the purchases.
- Sports Trak needs no mention (scores from public sports data). Its Betting odds switch isn't on App Store
  builds (`appStoreBuild` in settings_catalog.dart, "no gambling content").
- Vesper Remote on Apple TV is new since 1314 and runs on the owner's Apple TV first: if it's dropped before review
  (fallback: the phone says it doesn't work with Apple TV yet), drop its sentence from "Local network".
