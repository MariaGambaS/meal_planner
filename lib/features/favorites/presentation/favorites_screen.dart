import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/settings_action.dart';
import '../../recipes/presentation/widgets/recipe_grid_card.dart';
import 'favorites_providers.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoritesAsync = ref.watch(favoritesProvider);
    final noAnim = MediaQuery.of(context).disableAnimations;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorites'),
        actions: const [SettingsAction()],
      ),
      body: favoritesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(
          message: 'Could not load your favorites.',
          onRetry: () => ref.invalidate(favoritesProvider),
        ),
        data: (favorites) {
          if (favorites.isEmpty) {
            return const EmptyView(
              icon: Icons.favorite_border,
              message: 'No favorites yet',
              subtitle: 'Tap the heart on a recipe to save it here.',
            );
          }
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 0.82,
            ),
            itemCount: favorites.length,
            itemBuilder: (context, index) {
              final card = RecipeGridCard(meal: favorites[index]);
              if (noAnim || index >= 10) return card;
              return card
                  .animate()
                  .fadeIn(duration: 300.ms, delay: (index * 40).ms)
                  .slideY(begin: 0.1, curve: Curves.easeOutCubic);
            },
          );
        },
      ),
    );
  }
}
