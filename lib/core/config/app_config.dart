/// App-wide configuration constants.
class AppConfig {
  const AppConfig._();

  /// OAuth **Web client ID** from Firebase (Project settings → your apps, or
  /// APIs & Services → Credentials → "Web client (auto created...)").
  ///
  /// Required on Android so Google Sign-In returns an `idToken` that Firebase
  /// can verify. On iOS it is optional (the reversed client id in the plist is
  /// used). This is the `client_type: 3` entry from `google-services.json`.
  static const String googleServerClientId =
      '855336383430-vlmvpcu025ttc56mhqu2p6jd92fafei0.apps.googleusercontent.com';
}
