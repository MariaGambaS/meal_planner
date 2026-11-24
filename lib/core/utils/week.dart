/// A Monday-to-Sunday week, identified by its ISO-8601 week id ("2026-W44").
class Week {
  Week(DateTime anyDay) : monday = _startOfWeek(anyDay);

  /// Local midnight on the Monday of this week.
  final DateTime monday;

  Week get previous => Week(monday.subtract(const Duration(days: 7)));
  Week get next => Week(monday.add(const Duration(days: 7)));

  /// The seven days Monday..Sunday.
  List<DateTime> get days =>
      List.generate(7, (i) => monday.add(Duration(days: i)));

  /// ISO week id, e.g. "2026-W07".
  String get id => isoWeekId(monday);

  bool contains(DateTime day) {
    final d = DateTime(day.year, day.month, day.day);
    return !d.isBefore(monday) && d.isBefore(monday.add(const Duration(days: 7)));
  }

  @override
  bool operator ==(Object other) => other is Week && other.monday == monday;

  @override
  int get hashCode => monday.hashCode;
}

DateTime _startOfWeek(DateTime date) {
  final d = DateTime(date.year, date.month, date.day);
  return d.subtract(Duration(days: d.weekday - 1)); // weekday: 1=Mon..7=Sun
}

/// ISO-8601 week number (1..53). Week 1 is the week containing the year's
/// first Thursday.
int isoWeekNumber(DateTime date) {
  final d = DateTime.utc(date.year, date.month, date.day);
  // Thursday of this ISO week determines the week-year.
  final thursday = d.add(Duration(days: 4 - d.weekday));
  final firstDayOfYear = DateTime.utc(thursday.year, 1, 1);
  final daysSinceYearStart = thursday.difference(firstDayOfYear).inDays;
  return 1 + (daysSinceYearStart ~/ 7);
}

/// ISO week-year (may differ from the calendar year near Jan 1 / Dec 31).
int isoWeekYear(DateTime date) {
  final d = DateTime.utc(date.year, date.month, date.day);
  return d.add(Duration(days: 4 - d.weekday)).year;
}

/// Formats the ISO week id like "2026-W07".
String isoWeekId(DateTime date) {
  final week = isoWeekNumber(date).toString().padLeft(2, '0');
  return '${isoWeekYear(date)}-W$week';
}
