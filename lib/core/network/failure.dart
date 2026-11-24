/// A single, user-friendly error type used across the app.
///
/// Data sources catch low-level exceptions (FirebaseAuthException, Dio errors,
/// GoogleSignInException…) and rethrow them as a [Failure] with a message the
/// UI can show directly.
class Failure implements Exception {
  const Failure(this.message, {this.code});

  /// Message safe to show to the user.
  final String message;

  /// Optional machine-readable code (e.g. the FirebaseAuth error code).
  final String? code;

  @override
  String toString() => message;
}
