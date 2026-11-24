import 'household.dart';

/// Contract for creating, joining and leaving a household.
abstract class HouseholdRepository {
  /// Creates a household, generating a unique invite code, and sets the
  /// current user's `householdId`. Returns the new household id.
  Future<String> createHousehold(String name);

  /// Joins the household referenced by [inviteCode]. Throws a Failure if the
  /// code is unknown.
  Future<void> joinHousehold(String inviteCode);

  /// Removes the current user from their household.
  Future<void> leaveHousehold();

  /// Renames the current household (owner only, enforced by rules).
  Future<void> renameHousehold(String name);

  /// Streams the current user's household (null when they have none).
  Stream<Household?> watchCurrentHousehold();
}
