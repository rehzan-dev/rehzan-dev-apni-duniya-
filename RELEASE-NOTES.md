# Apni Duniya 2.3.0 (18)

## Launch and accounts

1. The Android system can briefly show its own launcher icon while Flutter starts. The first app screen displays the supplied 800 × 1600 WebP file in full. It has no overlay, editing, cropping or stretch. The background fills any unused space around it.
2. After the first image frame has painted, the poster stays visible for three seconds. If startup is interrupted, the timer restarts on return. A completed launch is not replayed when resuming a running app.
3. Sign-In opens after the poster. New users see Google and mobile options. A saved account is shown as a one-tap continuation to preserve the existing local user ID and balance. No new login challenge is performed for an existing session. To switch accounts, the original logout action is available from the app settings.
4. The existing Home, daily rewards and event prompts run after the user continues. Back from Sign-In cannot reopen the poster.

## Visual changes

- The poster supplies the pink, gold, plum and blue colour scheme. Body copy, secondary labels, controls on gold and text on saturated gradients have separate colours. Success, error, level and reward states retain distinct meanings.
- Buttons, clickable cards and tabs provide pointer hover, keyboard focus and touch feedback. The welcome transition and new effects respect the device setting to reduce animation.
- Narrow layouts have dedicated adjustments for messages, wallet packages, rewards, the shop, CP, search, moments, login forms and voice rooms. A short room viewport permits vertical seat scrolling. The compact chat view prioritises the conversation and input while the keyboard is open.
- The previews directory contains unedited Flutter widget captures. They use sample account data and omit Android system bars. Native shadow rendering, system fonts and live content can differ.

## Verification and rebuilding

Use Flutter 3.47.9 with Dart 3.13.7, JDK 17 or 21, Android SDK 36 and NDK 28.2.13676358. Run commands from the app directory. Local SDK paths, build caches and private signing keys are excluded from this source distribution.

```sh
flutter pub get
flutter analyze --no-pub
flutter test --no-pub --concurrency=1
flutter build apk --release --target-platform android-arm64
```

Omit the target platform flag for a multi-ABI APK. The Android package name remains com.apniduniya.apni_duniya. This source uses the existing debug signing configuration for local testing. Store distribution and updates to a differently signed installation require the original signing identity. Avoid removing an installed app to work around a signature mismatch since local data can be lost.

## Scope

The existing sign-in and service integrations remain as supplied. Mobile verification uses the local demo flow. Real SMS, voice, payment services and Google OAuth configuration require the corresponding service accounts. These changes do not add live providers or replace account verification. No backend deployment is included.
