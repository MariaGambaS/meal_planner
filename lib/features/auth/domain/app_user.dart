/// Plain domain model for an authenticated user, mirrored in `users/{uid}`.
class AppUser {
  const AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
    this.householdId,
  });

  final String uid;
  final String email;
  final String displayName;

  /// Null until the user creates or joins a household (Phase 2).
  final String? householdId;

  bool get hasHousehold => householdId != null;
}
