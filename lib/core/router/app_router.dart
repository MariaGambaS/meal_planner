import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/auth_providers.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/favorites/presentation/favorites_screen.dart';
import '../../features/grocery/presentation/grocery_screen.dart';
import '../../features/household/presentation/household_screen.dart';
import '../../features/plan/presentation/plan_screen.dart';
import '../../features/recipes/presentation/explore_screen.dart';
import '../../features/recipes/presentation/recipe_detail_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../widgets/main_scaffold.dart';
import 'transitions.dart';

/// Root navigator: routes pushed on it cover the bottom navigation bar.
final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// The app's router, rebuilt whenever auth state changes so redirects apply.
final goRouterProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authNotifierProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    debugLogDiagnostics: true,
    refreshListenable: auth,
    redirect: (context, state) => _redirect(state, auth),
    routes: [
      GoRoute(
        path: '/splash',
        pageBuilder: (context, state) =>
            fadePage(state: state, child: const SplashScreen()),
      ),
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) =>
            sharedAxisHorizontalPage(state: state, child: const LoginScreen()),
      ),
      GoRoute(
        path: '/register',
        pageBuilder: (context, state) => sharedAxisHorizontalPage(
          state: state,
          child: const RegisterScreen(),
        ),
      ),
      GoRoute(
        path: '/household',
        pageBuilder: (context, state) =>
            fadePage(state: state, child: const HouseholdScreen()),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainScaffold(navigationShell: navigationShell),
        branches: [
          // Tab 1: Weekly plan.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/plan',
                pageBuilder: (context, state) =>
                    fadePage(state: state, child: const PlanScreen()),
              ),
            ],
          ),
          // Tab 2: Explore + nested recipe detail.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/explore',
                pageBuilder: (context, state) =>
                    fadePage(state: state, child: const ExploreScreen()),
                routes: [
                  GoRoute(
                    path: 'recipe/:id',
                    pageBuilder: (context, state) => sharedAxisVerticalPage(
                      state: state,
                      child: RecipeDetailScreen(
                        mealId: state.pathParameters['id']!,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          // Tab 3: Grocery list.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/grocery',
                pageBuilder: (context, state) =>
                    fadePage(state: state, child: const GroceryScreen()),
              ),
            ],
          ),
          // Tab 4: Favorites.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/favorites',
                pageBuilder: (context, state) =>
                    fadePage(state: state, child: const FavoritesScreen()),
              ),
            ],
          ),
        ],
      ),
      // Settings sits above the shell so it covers the bottom nav.
      GoRoute(
        path: '/settings',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => sharedAxisVerticalPage(
          state: state,
          child: const SettingsScreen(),
        ),
      ),
    ],
  );
});

/// Auth gate:
/// - still resolving → stay on `/splash`
/// - signed out → `/login` (or `/register`)
/// - signed in, no household → `/household`
/// - signed in with household → the app (`/plan`)
String? _redirect(GoRouterState state, AuthNotifier auth) {
  final loc = state.matchedLocation;
  final onSplash = loc == '/splash';
  final onAuth = loc == '/login' || loc == '/register';
  final onHousehold = loc == '/household';

  // 1. Wait for the first auth event and, when signed in, the profile doc.
  if (!auth.initialized || (auth.isSignedIn && !auth.userDocLoaded)) {
    return onSplash ? null : '/splash';
  }

  // 2. Signed out → auth screens only.
  if (!auth.isSignedIn) {
    return onAuth ? null : '/login';
  }

  // 3. Signed in but no household yet.
  if (!auth.hasHousehold) {
    return onHousehold ? null : '/household';
  }

  // 4. Fully ready: keep them out of the auth/splash/household screens.
  if (onSplash || onAuth || onHousehold) return '/plan';
  return null;
}
