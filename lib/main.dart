import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app.dart';
import 'core/theme/theme_provider.dart';
import 'features/recipes/data/recipes_local_cache.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Local cache for TheMealDB responses (categories + recipe details).
  await Hive.initFlutter();
  await Hive.openBox<String>(RecipesLocalCache.categoriesBoxName);
  await Hive.openBox<String>(RecipesLocalCache.mealsBoxName);
  await Hive.openBox<String>(ThemeModeNotifier.boxName);

  // Phase 6 will also initialize local notifications here.

  runApp(
    const ProviderScope(
      child: MealPlannerApp(),
    ),
  );
}
