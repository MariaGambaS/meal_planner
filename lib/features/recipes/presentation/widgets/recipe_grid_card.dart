import 'package:animations/animations.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../domain/meal.dart';
import '../recipe_detail_screen.dart';

/// A recipe tile that expands into the detail screen with a container
/// transform (Material motion).
class RecipeGridCard extends StatelessWidget {
  const RecipeGridCard({required this.meal, super.key});

  final MealSummary meal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return OpenContainer(
      transitionType: ContainerTransitionType.fadeThrough,
      transitionDuration: const Duration(milliseconds: 350),
      closedElevation: 0,
      closedColor: theme.colorScheme.surfaceContainerHighest,
      closedShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      openBuilder: (context, _) => RecipeDetailScreen(mealId: meal.id),
      closedBuilder: (context, openContainer) => InkWell(
        onTap: openContainer,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: CachedNetworkImage(
                imageUrl: meal.thumb,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: theme.colorScheme.surfaceContainerHigh,
                ),
                errorWidget: (context, url, error) => Container(
                  color: theme.colorScheme.surfaceContainerHigh,
                  child: const Icon(Icons.restaurant),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Text(
                meal.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
