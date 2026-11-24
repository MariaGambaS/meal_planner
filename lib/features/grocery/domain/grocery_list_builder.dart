import '../../../core/utils/ingredient_normalizer.dart';
import '../../plan/domain/plan_entry.dart';
import 'grocery_categorizer.dart';
import 'grocery_models.dart';

/// Pure logic that turns a week's plan entries + manual items into one merged,
/// categorized grocery list. No Firestore here, so it can be unit tested.
class GroceryListBuilder {
  const GroceryListBuilder._();

  static List<GroceryItem> build({
    required List<PlanEntry> entries,
    required List<ManualItem> manualItems,
    required Map<String, GroceryCheck> checksByName,
  }) {
    final groups = <String, _Aggregate>{};

    for (final entry in entries) {
      for (final ing in entry.ingredients) {
        _add(groups, ing.name, ing.measure, entry.mealName);
      }
    }
    for (final item in manualItems) {
      _add(groups, item.name, item.measure, 'Added manually');
    }

    final items = groups.values.map((g) {
      final check = checksByName[g.key];
      return GroceryItem(
        normalizedName: g.key,
        displayName: g.displayName,
        measure: _mergeMeasures(g.measures),
        category: GroceryCategorizer.categoryFor(g.key),
        fromMeals: g.meals.toList(),
        checked: check?.checked ?? false,
        checkedByName: check?.checkedByName,
      );
    }).toList();

    // Group by category (aisle order), then alphabetically.
    items.sort((a, b) {
      final byCategory = a.category.index.compareTo(b.category.index);
      if (byCategory != 0) return byCategory;
      return a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase());
    });
    return items;
  }

  static void _add(
    Map<String, _Aggregate> groups,
    String rawName,
    String measure,
    String meal,
  ) {
    final name = rawName.trim();
    if (name.isEmpty) return;
    final key = normalizeIngredientName(name);
    if (key.isEmpty) return;

    final agg = groups.putIfAbsent(key, () => _Aggregate(key, _titleCase(name)));
    if (measure.trim().isNotEmpty) agg.measures.add(measure.trim());
    agg.meals.add(meal);
  }

  // ---- Measure merging ----

  /// If every measure is a plain number with the same unit, sum them;
  /// otherwise join the measures as a comma-separated list.
  static String _mergeMeasures(List<String> measures) {
    final nonEmpty = measures.where((m) => m.trim().isNotEmpty).toList();
    if (nonEmpty.isEmpty) return '';

    final parsed = nonEmpty.map(_parseMeasure).toList();
    if (parsed.every((p) => p != null)) {
      final unit = parsed.first!.unit;
      if (parsed.every((p) => p!.unit == unit)) {
        final sum = parsed.fold<double>(0, (acc, p) => acc + p!.value);
        return unit.isEmpty ? _fmtNumber(sum) : '${_fmtNumber(sum)} $unit';
      }
    }
    return nonEmpty.join(', ');
  }

  static _Measure? _parseMeasure(String raw) {
    final s = raw.trim().toLowerCase();
    if (s.isEmpty) return null;
    final match =
        RegExp(r'^(\d+\s+\d+/\d+|\d+/\d+|\d*\.?\d+)\s*(.*)$').firstMatch(s);
    if (match == null) return null;
    final value = _parseNumber(match.group(1)!);
    if (value == null) return null;
    return _Measure(value, match.group(2)!.trim());
  }

  static double? _parseNumber(String raw) {
    final s = raw.trim();
    if (s.contains('/')) {
      // Handle "3/4" and mixed "1 1/2".
      var total = 0.0;
      for (final part in s.split(RegExp(r'\s+'))) {
        if (part.contains('/')) {
          final f = part.split('/');
          final n = double.tryParse(f[0]);
          final d = double.tryParse(f[1]);
          if (n == null || d == null || d == 0) return null;
          total += n / d;
        } else {
          final v = double.tryParse(part);
          if (v == null) return null;
          total += v;
        }
      }
      return total;
    }
    return double.tryParse(s);
  }

  static String _fmtNumber(double v) {
    if (v == v.roundToDouble()) return v.toInt().toString();
    return v
        .toStringAsFixed(2)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  static String _titleCase(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

class _Aggregate {
  _Aggregate(this.key, this.displayName);
  final String key;
  final String displayName;
  final List<String> measures = [];
  final Set<String> meals = <String>{};
}

class _Measure {
  const _Measure(this.value, this.unit);
  final double value;
  final String unit;
}
