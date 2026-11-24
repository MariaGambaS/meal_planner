import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/failure.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/settings_action.dart';
import '../../../core/widgets/shimmer_grid.dart';
import 'recipes_providers.dart';
import 'widgets/recipe_grid_card.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final _searchCtrl = TextEditingController();
  Timer? _debounce;
  bool _randomLoading = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    if (value.trim().isEmpty) {
      ref.read(exploreNotifierProvider.notifier).clearQuery();
      return;
    }
    // Debounce 400 ms so we don't hit the API on every keystroke.
    _debounce = Timer(const Duration(milliseconds: 400), () {
      ref.read(exploreNotifierProvider.notifier).setQuery(value);
    });
  }

  void _selectCategory(String category) {
    _searchCtrl.clear();
    ref.read(exploreNotifierProvider.notifier).selectCategory(category);
  }

  Future<void> _surpriseMe() async {
    setState(() => _randomLoading = true);
    try {
      final meal = await ref.read(recipesRepositoryProvider).getRandomMeal();
      if (mounted) context.push('/explore/recipe/${meal.id}');
    } on Failure catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _randomLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore'),
        actions: [
          IconButton(
            tooltip: 'Surprise me',
            onPressed: _randomLoading ? null : _surpriseMe,
            icon: _randomLoading
                ? const Icon(Icons.casino)
                    .animate(onPlay: (c) => c.repeat())
                    .rotate(duration: 700.ms)
                : const Icon(Icons.casino),
          ),
          const SettingsAction(),
        ],
      ),
      body: Column(
        children: [
          _SearchBar(controller: _searchCtrl, onChanged: _onSearchChanged),
          _CategoryChips(onSelect: _selectCategory),
          const Divider(height: 1),
          const Expanded(child: _ResultsGrid()),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Search recipes…',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: controller.text.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    controller.clear();
                    onChanged('');
                  },
                ),
          filled: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(28),
            borderSide: BorderSide.none,
          ),
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );
  }
}

class _CategoryChips extends ConsumerWidget {
  const _CategoryChips({required this.onSelect});

  final void Function(String) onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final explore = ref.watch(exploreNotifierProvider);

    return SizedBox(
      height: 48,
      child: categoriesAsync.when(
        loading: () => const Center(
          child: SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
        error: (e, _) => const SizedBox.shrink(),
        data: (categories) => ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: categories.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final category = categories[index];
            final selected =
                !explore.isSearching && explore.category == category.name;
            return Center(
              child: ChoiceChip(
                label: Text(category.name),
                selected: selected,
                onSelected: (_) => onSelect(category.name),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ResultsGrid extends ConsumerWidget {
  const _ResultsGrid();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resultsAsync = ref.watch(exploreResultsProvider);
    final noAnim = MediaQuery.of(context).disableAnimations;

    return resultsAsync.when(
      loading: () => const ShimmerGrid(),
      error: (e, _) => ErrorView(
        message: e is Failure ? e.message : 'Could not load recipes.',
        onRetry: () => ref.invalidate(exploreResultsProvider),
      ),
      data: (meals) {
        if (meals.isEmpty) {
          return const EmptyView(
            icon: Icons.search_off,
            message: 'No recipes found',
            subtitle: 'Try another search or category.',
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
          itemCount: meals.length,
          itemBuilder: (context, index) {
            final card = RecipeGridCard(meal: meals[index]);
            if (noAnim || index >= 10) return card;
            // Staggered fade + slide for the first 10 items.
            return card
                .animate()
                .fadeIn(duration: 300.ms, delay: (index * 40).ms)
                .slideY(begin: 0.1, curve: Curves.easeOutCubic);
          },
        );
      },
    );
  }
}
