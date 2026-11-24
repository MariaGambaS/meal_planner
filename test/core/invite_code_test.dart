import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/core/utils/invite_code.dart';

void main() {
  group('generateInviteCode', () {
    test('is 6 chars from the allowed alphabet (no 0/O/1/I)', () {
      final forbidden = RegExp('[01OI]');
      for (var i = 0; i < 200; i++) {
        final code = generateInviteCode(Random(i));
        expect(code.length, 6);
        expect(forbidden.hasMatch(code), isFalse, reason: code);
        expect(isValidInviteCode(code), isTrue, reason: code);
      }
    });

    test('is deterministic for a seeded Random', () {
      expect(generateInviteCode(Random(42)), generateInviteCode(Random(42)));
    });
  });

  group('isValidInviteCode', () {
    test('rejects wrong length or forbidden characters', () {
      expect(isValidInviteCode('ABC12'), isFalse); // too short
      expect(isValidInviteCode('ABC1234'), isFalse); // too long
      expect(isValidInviteCode('ABC0I1'), isFalse); // forbidden chars
      expect(isValidInviteCode('abcdef'), isFalse); // lowercase
    });
    test('accepts a well-formed code', () {
      expect(isValidInviteCode('K7Q3MP'), isTrue);
    });
  });
}
