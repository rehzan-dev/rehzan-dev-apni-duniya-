# Apni Duniya 2.8.3+27

## Voice room changes · 1 January 2027

See [VOICE-REVIEW.md](VOICE-REVIEW.md) for the 13 recording notes, the updated controls and the limits of local testing. Use Flutter 3.50.4 with this lockfile. The production backend and original signing are deferred.

- Debug builds retain the explicit local review login and fixture catalog.
  Profile/release mode rejects the local login, ignores persisted local
  identity/balance and does not seed mock users or rooms. The sign-in UI
  displays a truthful pending message rather than logging in a real user.
  A real authenticated backend must be connected before opening the main
  application in production. Existing preferences are not deleted.
- Internal Android debug builds use package
  `com.apniduniya.apni_duniya.review`, label Apni Duniya Review and
  version suffix `-review`. They install beside the original app; they are
  not updates to the original. The release application ID stays
  `com.apniduniya.apni_duniya` with the original signing requirement.
  Google OAuth for a review build would require separate registration.
- Room backgrounds persist locally per viewer, room owner and room ID.
  No preference is represented as a server-wide room setting.
- Contribution data remains pending unless a verified service is added.
  The view validates complete rows, rejects duplicate IDs or negative
  totals, retains service ordering on ties, scopes each request to room
  and time period, and discards stale results. The 15-second request
  deadline exposes an explicit retry action instead of indefinite loading.
- A simulated lucky-win chat message is clearly labelled test-only and never
  claims credited coins. Production mode cannot run the local simulation.
- GitHub workflow is manual verification only, pinned to Flutter 3.50.4,
  and no longer regenerates Android or auto-runs on push. No GitHub push
  or release signing is authorized by the workflow.

### Repeat technical checks

```sh
flutter pub get --enforce-lockfile
dart analyze --fatal-infos
flutter test
flutter test test/release_readiness_test.dart
# Optional internal QA only (debug key, separate review installation):
flutter build apk --debug
```

Do not distribute an unsigned or temporary-key APK as a release. The final
release must have the real authenticated services, backend acceptance tests,
a matching original signing certificate, and physical-device verification.


## Room update • 28 December 2026

The room menu (three dots) opens Animation previews for VIP 1, Box opening and Happy Birthday. Long-press Happy Birthday in the gallery to preview the two-part celebration. The preview route is explicitly labelled and cannot submit a transaction. All visuals use bundled images and Flutter animation. No reference video, audio, user profile, win or reward is embedded. The preview MP4 is a separate review export.

Room Settings → Mic Seat Settings controls the 5-column grid. Visibility is local to this installation and keyed by room and owner. White circles show seats, dimmed circles hide them. Occupied seats remain protected. Reset shows all seats for the selected capacity and Apply Changes saves. The announcement editor updates the welcome line in chat. Tap Chat to compose and use the sliders next to Notify to access moderation shortcuts.

### Connecting the room service

- Provide RoomAnnouncements above the navigator. Its watch method must provide authenticated, deduplicable events for the active room and explicitly global announcements. Only mark server-approved broadcasts global. Supply stable origin room and event IDs. The current widget bounds its in-memory replay cache. The server must also handle replay protection and ordering.
- Use NoticeKind.entry and exit for local presence. Provide an accurate AppUser including VIP level. Seat occupancy and server presence reconciliation still require the actual room service.
- Use NoticeKind.gift for a settled gallery gift with a recipient, positive quantity and canonical gift ID. A positive multiplier indicates a lucky bonus. Use NoticeKind.win only for a verified game award and pass its confirmed value as count. Only the server can choose which wins are broadcast. Use NoticeKind.box for the start of an opening, with the source room ID. The local countdown is visual and grants nothing. Cross-device synchronization will require authoritative timestamps.
- RoomGiftRequests is an optional authenticated request adapter. Bind it only when fully configured. Target is a member ID, All or Mic All. A backend must confirm recipient scope, policy, total price, balance, idempotency and settlement. Until then leave the adapter absent. Sending closes the panel and reports pending verification. No local success is inferred from submission. No wallet adjustment is made by an animation.
- Run flutter test --dart-define=CAPTURE=true test/room_update_test.dart to capture review images. With --dart-define=MOVIE=true the test writes 470 RGBA frames of 780 by 1688 pixels at 20 fps to build/frames. Reserve about 2.5 GB. Encode in sequence from index zero.

Flutter Android source for review. Release signing and live integrations are outstanding. The release configuration has no debug signing fallback. The GitHub workflow now runs checks only when explicitly started. No signing credentials are included.

## Local verification

Use Flutter 3.50.4 with the committed lockfile and vendored PAG plugin.

```sh
flutter pub get
dart analyze
flutter test
flutter test --dart-define=CAPTURE=true test/visual_review_test.dart test/dec25_test.dart
```

The final command writes Flutter render captures to `build/review` and `build/dec25`. QA names and synthetic results used by tests live in test fixtures. They do not represent live participants. Local development builds are not distributable updates.

## Before release

- Connect Google configuration and SMS verification. Do not accept a local ID or persisted preferences as proof of identity. Audit legacy account switching, data isolation, local messaging, agency and moderation flows.
- Supply authenticated EventResults above the navigator. The standings interface accepts a service-ranked Top 20, self, national and global scopes, pair details and a monthly recharge value. The app currently has no provider for live results. Verify identity and country on the service.
- Implement server-side, idempotent payment receipts, gift delivery, score calculation, PK results, item entitlements, expirations and revocation. New accounts receive no welcome credit. Legacy local balances are retained and cannot fund a transaction. Reconcile them against authoritative records before enabling spending.
- Complete live RTC, SMS, notifications and network persistence. Room sessions currently use LocalVoiceService. No remote voice or real gift delivery is claimed.
- Confirm event rules and prices. New illustration labels are editorial choices. Recheck the old catalog and any remaining legacy static content with the client.
- Keep sensitive files out of version control. Configure the authorized signing identity separately. Check the actual installed app certificate and application ID before attempting an update. A new key does not automatically allow installation over an older APK. Test native media, Google sign-in, wallet and real-device startup before distribution.

## Key files

- `lib/data/event_art.dart` contains shared event, gift and reward assets. Flag graphics come from flag-icons. The license is in `FLAG_ICONS_LICENSE.txt`.
- `lib/screens/event_detail_screen.dart` renders standings, tasks, rewards, the event collection and the ID keypad.
- `lib/widgets/regal_motion.dart` provides entrance, shine and waveform effects with reduced-motion support.
- `lib/state/app_state.dart` holds the local state and pending responses.
- `test/event_update_test.dart` covers catalog, narrow layouts, flag search, standings and wallet invariants.

## December client changes

- Both cumulative level tracks use the supplied table in `lib/data/levels.dart`. A level is earned at the threshold. Use a verified, per-account gift history before enabling live progression.
- The Family podium uses the same monthly contribution ordering as the list. The ID is the owner ID. Families currently come from local state, not a cross-account directory.
- Room filtering uses the owner country code. The More picker uses the full flag catalog. The new coin sheet is the supplied JPEG. Avatar, tag and membership data remain account dependent.
- To display room ribbons, register a service implementing `RoomAnnouncements` above the navigator with Provider. Emit authenticated settled transactions scoped to the active room. Never trigger a ribbon on a local send attempt. Incoming event IDs are deduplicated within a subscription. The test fixture exists only in the test folder. A ribbon cannot credit funds.

## Popular slider and weekly standings

On entering Popular, the first slide displays This Week Top Rooms, followed by the logo, MEHWISH, the 22 JPEGs in archive order and the six other existing banners. The former last trophy is no longer in the rotation. Only the variable areas of the provided podium are covered by Flutter widgets. Standings never read local balances, room online counts or unverified gift attempts.

Configure WEEKLY_ROOMS_URL using a Flutter dart-define with a public, read-only HTTPS ranking endpoint. Never put secrets in the URL. Alternatively register a WeeklyRoomSource with Provider above RoomsTabScreen for authenticated requests. The GET response must be JSON with these fields.

| Field | Expected value |
|---|---|
| weekStart | Inclusive current weekly period start with timezone |
| weekEnd | Exclusive next period boundary with timezone |
| rooms | List of distinct ranked rooms, including the leaders |
| rooms[].roomId | Stable string ID |
| rooms[].name | Public display name |
| rooms[].sendingCoins | Nonnegative integer total for this room for this week |
| rooms[].dp | Optional public HTTPS image URL |

The service must sum only settled sending transactions from its authoritative ledger. Deduplicate by transaction ID, reconcile reversals, and exclude private data. The order of equal amounts follows the service response. The server defines week boundaries. The UI rechecks the feed every two seconds while the podium is active and clears expired standings. A missing or invalid response displays Pending. A valid empty list displays Unranked. The client cannot enable real rankings without this service.

Run flutter test --dart-define=CAPTURE=true test/client_banners_test.dart for slider and ranking captures in build/banners. The two QA ranking captures use isolated inputs that are never added to a release build.
