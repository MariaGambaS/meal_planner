import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/core/utils/validators.dart';

void main() {
  group('Validators.email', () {
    test('rejects empty and malformed', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('not-an-email'), isNotNull);
      expect(Validators.email('a@b'), isNotNull);
    });
    test('accepts a valid address', () {
      expect(Validators.email('maria@example.com'), isNull);
    });
  });

  group('Validators.password', () {
    test('requires at least 6 characters', () {
      expect(Validators.password('123'), isNotNull);
      expect(Validators.password('123456'), isNull);
    });
  });

  group('Validators.confirm', () {
    test('matches against the other field', () {
      final confirm = Validators.confirm(() => 'secret');
      expect(confirm('secret'), isNull);
      expect(confirm('other'), isNotNull);
    });
  });
}
