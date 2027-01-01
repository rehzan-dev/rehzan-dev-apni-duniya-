# 2.8.3+27 · Voice room

- Seat-only reactions with 62 choices, refreshed art and repeat taps.
- Larger 20-seat layout, compact 30-seat layout, keyboard-aware composer and gift panel clearance.
- Occupied seat names and sending, room trophy, bottom menu mic tools and timed banner controls.
- Flutter 3.50.4 lockfile and matching manual verification workflow. See VOICE-REVIEW.md for open integrations.

# 2.8.2+28 • December 31 — confirmed technical follow-up

Base: verified user-approved v2.8.1+27 visual source
(SHA-256 13d460b0fe64290504c2e264ef48f0a97246ad0d0f307c5884eeab99a5c112a6).

- Fail closed in profile/release mode: no local test OTP, sample catalog,
  preference-based authentication or test lucky-win simulation. Preserve
  internal debug review flow. Sign-in is honestly pending without backend.
- Local room background persistence (viewer, room owner and room ID scoped).
- Contribution request validation, timeout, retry, stale-request safety and
  stable ties. No live provider configured and no invented rankings.
- Label simulated lucky-win chat content test-only; no coins awarded.
- Manual GitHub verification workflow with current Flutter lockfile and
  no scaffolding overwrite, no automatic push builds or release signing.
- Separate debug package and app label for internal review installations.
- No design/catalog/price/level changes or client reference edits.
- Client authorized confirmed technical work only. Voice notes, backend,
  and original signing remain pending by explicit decision.

# 2.8.1+27 • December 31 — visual update (phase 1)

Base: user-supplied Apni-Duniya-v2.8.0-Source.zip, SHA-256
943e2f111756f8f48dea0c088df2fb5afb311ccc13df0f1208b75a8999f069a6.

- Room reaction animation now uses the sender's mic avatar; the 34 existing
  named reactions and their order are retained. Picker stays open for repeat
  taps, with a cancelable animation timer and active page indicator.
- Keyboard-aware composer keeps the 20 mic seats visible, including on a
  320×568 viewport with simulated 240px keyboard inset.
- Contribution opens from the room coin pill as a sheet with Daily/Weekly/
  Monthly tabs. Only a future authenticated RoomContributionSource may supply
  settled real rankings; unavailable service is explicitly pending. No
  fabricated participants or scores in this panel.
- Compact participant avatars and actual local room participant count.
- Three optional original room artworks: Moonlit Lake, Rose Palace and
  Crescent Courtyard. Existing room backgrounds retained; selection is local.
- Local Do Not Disturb banner preference (5/10/30/60 min, turn off); not
  a device-wide or server-side notification policy.
- No changes to payment, sending level thresholds, slider catalog or signing.
  Original test login and sample catalog remain; this is not a production
  release. No Android APK built or Git push performed.
- Voice notes (13) not transcribed: playback audio unavailable in this session.
  User authorized only visually confirmed changes. Exact replacement mapping
  for the supplied emoji artwork sheet and other audio-only requirements
  remain to be confirmed.

# 2.8.0+26 • December 30

Client changes batch 2026-12-30 (voice notes + screenshots, see
client-changes-2026-12-30/ANALYSIS.md):

- Popular slider: 3 duplicate pictures deleted (second Weekly CP, second
  Room Activities, second Lucky Star) — 27 slides. Asia Official #4 and
  PK Manager #5 kept. Popular > Hot now lists the sample rooms again
  (seed catalog was never loaded; "No rooms available" fixed). Games icon
  on the front screen opens the games sheet (game names pending client).
- Room chat: keyboard no longer squashes/hides the 20 mics — top room
  stays fixed, only the chat area compacts; send closes the keyboard,
  newest message at the bottom. Gallery icon replaces the @ sign and
  sends a picture message (video sending pending, labelled).
- Room header: tap DP to change it from the gallery, tap room name to
  edit it (ID unchanged), both saved. Golden heart white background
  removed. Separate Settings button removed — 3-dot menu only.
- Share opens Invite/Share sheet like Hoby: friend search, "You can only
  invite people who followed you", DP/name/ID list with share buttons,
  in-app invite (local, labelled) and WhatsApp copy-link.
- Power button opens big gold Keep / Exit. Keep minimises to a floating
  room pill (avatar + power) over other screens; tap pill returns to the
  room, power on the pill leaves. Exit leaves the room.
- Emoji panel: small, 2 lines, only the first Hoby category — 34 named
  emojis in exact order with generated faces; tap sends emoji + animation.
- Bottom room icons: mic slash removed (open mic; mute badge only when
  actually muted), white patches cleaned, all icons the same size.
  Game/Box/Lucky floating cards bigger and spread like Hoby.
- Gift panel: bottom bar like the picture (coins + count + plus opening
  Exchange/Diamond/Recharge, quantity selector, gold Send that sends and
  minimises). Quantities 1/5/10/50/100/200/300/500 (200 vs 300 pending
  client confirmation — both included). Receiver select shows only mic
  number + DP, yellow circle when selected, All + multi-select, no name
  and no "sending" label.
- Safeguards unchanged: test login on, balance zero, no real deduction
  or credit, Lucky TEST preview and pending labels kept.

# 2.7.0+25 • December 29

- Lucky gift working per client videos 2026-12-29: exact 24-gift catalog (3 pages, video names/prices), combo cannon with flying gifts and stacking combo counter, multiplier splash, golden "won a NX times bonus" banner, purple Congrats win-back cards (back = price x multiplier), jackpot pool ticker ("TOP to get 1000 times", sample figure) and fair-randomized disclaimer.
- Test preview only until the live service connects: clearly labelled on screen, no coins deducted or won, balance and ledger untouched. Win odds are a documented placeholder pending client confirmation.

# 2.6.1+24 • December 29

- Popular slider order per client voice note 2026-12-29: This Week Top Rooms, Apni Duniya logo, MEHWISH Coin Seller, Asia Official, Mr. Ali PK Manager, then the 22 event banners, Join Our Team, Lucky Star and Treasure Chest Week (30 slides, no duplicates).

# 2.6.0+22 • December 28 review

- Revised room layout, participant strip and editable chat welcome. Mic shortcuts and composer open on demand. The two Copy Table actions are removed.
- Added a five-column mic editor, stable seat numbering, host checks and local visibility persistence.
- Added a two-row paged gallery, pending send flow, verified room notice handling and three native effect previews. See README for integration boundaries.
- This source review does not include release signing, live transactions, synchronized rooms or phone verification.

# 2.5.1+21 • December 27 review

- Put the weekly sending board before the logo, remove the final trophy and include all 22 event images. Keep the original logo, coin sheet and six remaining banners.
- Restore only active Family membership, preserve the ordering of tied families and keep all roles on a single scrollable profile row.
- Darken Wealth and Charm badges progressively and keep Charm lighter at each step.
- The weekly API contract and test instructions are in README.md. Live services, signing, phone verification and deployment remain pending.

# 2.5.0+20 • December 25

Updated Family ranking, country filters, the coin sheet, profile identity, both level tracks and the room layout. Room activity animations listen for verified gift and Lucky events. The client has no live event feed yet. The new regression tests include an independent 100-level boundary table, room filtering and state-specific screens. Screenshots use local fixtures. No app signing or deployment was performed.

# 2.4.0+19 • Source review

The complete poster precedes sign-in. The event browser is readable from sign-in without entering a session. The room gallery uses a shared catalog and vertical scrolling. Custom and CP use the supplied images. Festival frames and entries can be previewed in Events and Mall. The VIP tiles and items in My Pocket have motion previews. The app does not issue unverified rewards.

The previous sample standings, auto-grants, client-side spending, automatic bonus promotions, simulated PK scores, role switches and local OTP success are disabled or removed. Verified service responses are required to enable real transactions and awards. See README.md for release dependencies. APK signing, distribution and GitHub push are deferred.
