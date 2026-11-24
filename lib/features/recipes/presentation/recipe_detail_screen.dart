import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/network/failure.dart';
import '../../../core/widgets/error_view.dart';
import '../../favorites/presentation/widgets/favorite_button.dart';
import '../../plan/presentation/add_to_plan_sheet.dart';
import '../domain/ingredient.dart';
import '../domain/meal.dart';
import 'recipes_providers.dart';

/// Hero tag shared between a meal thumbnail and its detail image.
String mealHeroTag(String id) => 'meal-$id';

class RecipeDetailScreen extends ConsumerWidget {
  const RecipeDetailScreen({required this.mealId, super.key});

  final String mealId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mealAsync = ref.watch(mealDetailProvider(mealId));

    return Scaffold(
      body: mealAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Scaffold(
          appBar: AppBar(),
          body: ErrorView(
            message: e is Failure ? e.message : 'Could not load this recipe.',
            onRetry: () => ref.invalidate(mealDetailProvider(mealId)),
          ),
        ),
        data: (meal) => _RecipeContent(meal: meal),
      ),
      floatingActionButton: mealAsync.maybeWhen(
        data: (meal) => FloatingActionButton.extended(
          onPressed: () => showAddToPlanSheet(context, meal),
          icon: const Icon(Icons.add),
          label: const Text('Add to plan'),
        ),
        orElse: () => null,
      ),
    );
  }
}

class _RecipeContent extends StatelessWidget {
  const _RecipeContent({required this.meal});

  final Meal meal;

  Future<void> _openYoutube(BuildContext context) async {
    final uri = Uri.tryParse(meal.youtubeUrl ?? '');
    if (uri == null) return;
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the video.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final steps = meal.instructions
        .split(RegExp(r'\r?\n'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 280,
          pinned: true,
          actions: [FavoriteButton(meal: meal)],
          flexibleSpace: FlexibleSpaceBar(
            background: Hero(
              tag: mealHeroTag(meal.id),
              child: CachedNetworkImage(
                imageUrl: meal.thumb,
                fit: BoxFit.cover,
                errorWidget: (context, url, error) => Container(
                  color: theme.colorScheme.surfaceContainerHigh,
                  child: const Icon(Icons.restaurant, size: 48),
                ),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(meal.name, style: theme.textTheme.headlineSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    if (meal.category.isNotEmpty)
                      Chip(
                        avatar: const Icon(Icons.local_dining, size: 18),
                        label: Text(meal.category),
                      ),
                    if (meal.area.isNotEmpty)
                      Chip(
                        avatar: const Icon(Icons.public, size: 18),
                        label: Text(meal.area),
                      ),
                  ],
                ),
                if (meal.hasYoutube) ...[
                  const SizedBox(height: 12),
                  FilledButton.tonalIcon(
                    onPressed: () => _openYoutube(context),
                    icon: const Icon(Icons.play_circle_outline),
                    label: const Text('Watch on YouTube'),
                  ),
                ],
                const SizedBox(height: 24),
                Text('Ingredients', style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                ...meal.ingredients.map((i) => _IngredientRow(ingredient: i)),
                const SizedBox(height: 24),
                Text('Instructions', style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                ...List.generate(
                  steps.length,
                  (index) => _StepRow(number: index + 1, text: steps[index]),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _IngredientRow extends StatelessWidget {
  const _IngredientRow({required this.ingredient});

  final Ingredient ingredient;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.fiber_manual_record,
              size: 8, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(ingredient.name)),
          if (ingredient.measure.isNotEmpty)
            Text(
              ingredient.measure,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: theme.colorScheme.primaryContainer,
            child: Text(
              '$number',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: theme.textTheme.bodyLarge)),
        ],
      ),
    );
  }
}
