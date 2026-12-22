# Apni Duniya — Social Voice Chat App (Flutter)

Real production codebase for the Apni Duniya application, built from the
approved App Structure document (`../Apni-Duniya-App-Structure.md`).
Flutter (Android + iOS from one codebase), pink, plum, sapphire and gold brand theme. See [release notes](RELEASE-NOTES.md) for the current startup behaviour and build instructions.

## What's implemented (working rules, not mockups)

- **Auth**: Welcome poster → Sign-In → Home. Google sign-in sheet, Mobile sign-in with country
  picker (dial codes), 6-box OTP with resend timer, first-time profile
  setup, session persistence (SharedPreferences), logout.
- **Home**: profile header (level/points/verified), language, notifications
  badge, search, welcome banner, official Coin Seller card, Today's
  Message, Hot/New/Country/Game tabs, Top Users, featured LIVE room,
  PK / Weekly Star / Lucky Star / Games banners, room list.
- **Rooms**: Explore with search + category filters, My Room (personal
  room, settings), Recently Visited.
- **Voice Room (core)**: seat grid (room seat count), take/leave mic,
  host seat lock/unlock, host & self mute, kick from mic, **block = removed
  from room + cannot re-enter**, room chat, entry/system messages,
  announcement bar, share, minimise → room keeps running in background
  with a mini-bar in the main shell.
- **Gifts**: gift catalog with coin prices, select receiver (tap a seat),
  quantity/combo, full-screen animation for premium gifts, balance check.
- **Wallet**: coin + diamond balances, recharge packages, withdrawal
  request (JazzCash/EasyPaisa/Bank → admin approval), **full transaction
  ledger** — every movement is recorded, balances can never go negative.
- **Events**: Events / Moments / Broadcast tabs — featured & festival
  events, join event, festival calendar, event rewards, monthly recharge;
  Moments feed (Follow/Recommend, create post with media, like, comment,
  gift, share, report); Global Broadcast (official).
- **Messages**: Message Center with unread counts + mark-all-read,
  private 1-to-1 chat, block/report.
- **Me/Profile**: stats, VIP card, Recharge/Mall/Task/Honor shortcuts,
  Level (user/wealth/charm), Agency, Host Center, Family, CP, Invite,
  Settings, edit profile name/photo.
- **VIP**: 6 tiers, coin purchase with ledger entry (sample prices —
  final prices are set from Admin Dashboard).
- **Agency/Host**: Agency dashboard (totals, monthly target progress),
  host list with per-host live records (hours, gifts, target %, salary);
  Host Center shows the host **only his own** record (data-visibility
  rule from the client meeting).
- **Settings**: message-permission conditions, blocked users, profile
  visibility, push toggle, language, Terms/Privacy/About, **account
  deletion with the 7-day permanent rule**, logout.
- **PK Battle**: live PK screen, score bar, supporters, rules.

## Architecture

- `lib/state/app_state.dart` — all business rules in one place (wallet
  ledger, seat state machine, agency visibility, deletion rule). Screens
  never touch balances directly.
- `lib/services/voice_service.dart` — voice engine boundary. Production
  connects Agora RTC here; screens don't change.
- `lib/models`, `lib/data/seed.dart` — models mirror the backend
  collections; seed catalog is replaced by API data in production.

## What needs the client's accounts to go fully live (Structure §23)

1. **Agora App ID** (client's Agora account) → real voice minutes.
2. **Firebase project** (client's) → production auth/database/push.
3. **SMS/OTP provider** on the client's account → real OTP delivery.
4. **Payment decisions** — coin rates, recharge methods, commission
   split % (host/agency/platform), withdrawal limits → set in Admin.
5. **Google Play / Apple developer accounts** (client's) → publishing.
6. **Admin Dashboard** (web) — separate build against the same backend.

## Build

```bash
flutter pub get
flutter analyze        # clean
flutter build apk --release
```

Application ID: `com.apniduniya.apni_duniya` (placeholder until the
client's store accounts are created).
