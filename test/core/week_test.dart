import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/core/utils/week.dart';

void main() {
  group('isoWeekId', () {
    test('Jan 1 2026 (a Thursday) is week 1 of 2026', () {
      expect(isoWeekId(DateTime(2026, 1, 1)), '2026-W01');
    });

    test('Jan 1 2023 (a Sunday) belongs to 2022-W52', () {
      expect(isoWeekId(DateTime(2023, 1, 1)), '2022-W52');
    });

    test('pads the week number to two digits', () {
      expect(isoWeekId(DateTime(2026, 2, 10)).contains('-W'), isTrue);
      expect(isoWeekId(DateTime(2026, 1, 5)).length, '2026-W02'.length);
    });
  });

  group('Week', () {
    test('monday is always a Monday and contains the given day', () {
      final w = Week(DateTime(2026, 11, 25)); // a Wednesday
      expect(w.monday.weekday, DateTime.monday);
      expect(w.contains(DateTime(2026, 11, 25)), isTrue);
      expect(w.days.length, 7);
      expect(w.days.first.weekday, DateTime.monday);
      expect(w.days.last.weekday, DateTime.sunday);
    });

    test('next and previous shift by exactly 7 days', () {
      final w = Week(DateTime(2026, 11, 25));
      expect(w.next.monday, w.monday.add(const Duration(days: 7)));
      expect(w.previous.monday, w.monday.subtract(const Duration(days: 7)));
    });

    test('equality is based on the Monday', () {
      expect(Week(DateTime(2026, 11, 23)), Week(DateTime(2026, 11, 29)));
    });
  });
}
