import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/failure.dart';
import '../../../recipes/domain/meal.dart';
import '../favorites_providers.dart';

/// Heart button that toggles a meal as a favorite, with a scale bounce on
/// change.
class FavoriteButton extends ConsumerWidget {
  const FavoriteButton({required this.meal, super.key});

  final Meal meal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFavorite = ref.watch(isFavoriteProvider(meal.id)).value ?? false;

    return IconButton(
      tooltip: isFavorite ? 'Remove from favorites' : 'Save to favorites',
      onPressed: () async {
        try {
          await ref.read(favoritesRepositoryProvider).toggle(meal);
        } on Failure catch (e) {
          if (context.mounted) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(e.message)));
          }
        }
      },
      icon: Icon(
        isFavorite ? Icons.favorite : Icons.favorite_border,
        color: isFavorite ? Colors.red : null,
      )
          .animate(key: ValueKey(isFavorite))
          .scale(
            begin: const Offset(0.6, 0.6),
            end: const Offset(1, 1),
            duration: 250.ms,
            curve: Curves.elasticOut,
          ),
    );
  }
}
