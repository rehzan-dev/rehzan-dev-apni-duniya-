import 'package:google_sign_in/google_sign_in.dart';

/// Google Sign-In configuration (free — Google Cloud OAuth, no paid plan).
///
/// Android: the OAuth client is looked up by Google Play Services from the
/// app's package name + the upload keystore's SHA-1, so no client ID is
/// needed in the app itself. Register it in Google Cloud Console with:
///   package: com.apniduniya.apni_duniya
///   SHA-1:   4A:94:4B:17:05:33:72:40:5D:D1:8F:22:FB:46:34:7C:99:72:79:3F
/// (the upload keystore at ~/workspace/apni-duniya/upload-key/ — the CI
/// debug key changes every run, so it can never be registered reliably).
///
/// Web: the Web OAuth client ID must be filled in below once it is created
/// in the same Google Cloud project. Until then web Google sign-in is
/// disabled and the button explains that.
const String googleWebClientId = '';

GoogleSignIn buildGoogleSignIn() {
  return GoogleSignIn(
    scopes: const ['email', 'profile'],
    // Web only: the OAuth Web client ID. Null on Android/iOS.
    clientId: googleWebClientId.isEmpty ? null : googleWebClientId,
  );
}
