import 'dart:math';

/// Characters allowed in an invite code: uppercase letters and digits with the
/// ambiguous ones removed (no 0/O, no 1/I).
const String _inviteAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

/// Generates a random 6-character invite code (e.g. "K7Q3MP").
/// Pass a seeded [Random] in tests for deterministic output.
String generateInviteCode([Random? random]) {
  final rng = random ?? Random.secure();
  return List.generate(
    6,
    (_) => _inviteAlphabet[rng.nextInt(_inviteAlphabet.length)],
  ).join();
}

/// True if [code] is a syntactically valid invite code.
bool isValidInviteCode(String code) {
  if (code.length != 6) return false;
  return code.split('').every(_inviteAlphabet.contains);
}
