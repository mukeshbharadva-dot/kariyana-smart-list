import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../domain/models/grocery_category.dart';

class CategoryFilterBar extends StatelessWidget {
  const CategoryFilterBar({
    super.key,
    required this.selectedCategory,
    required this.language,
    required this.onSelected,
    this.itemCounts = const {},
  });

  final GroceryCategory? selectedCategory;
  final AppLanguage language;
  final ValueChanged<GroceryCategory?> onSelected;
  final Map<GroceryCategory, int> itemCounts;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(language);
    final totalCount = itemCounts.values.fold<int>(0, (a, b) => a + b);

    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              selected: selectedCategory == null,
              label: Text(
                totalCount > 0
                    ? '${strings.categoryAll} ($totalCount)'
                    : strings.categoryAll,
              ),
              onSelected: (_) => onSelected(null),
            ),
          ),
          ...GroceryCategory.values.map((category) {
            final count = itemCounts[category] ?? 0;
            final labelText = count > 0
                ? '${category.emoji} ${category.label(language)} ($count)'
                : '${category.emoji} ${category.label(language)}';
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                selected: selectedCategory == category,
                label: Text(labelText),
                onSelected: (_) => onSelected(category),
              ),
            );
          }),
        ],
      ),
    );
  }
}

/// Convenience wrapper for Riverpod providers.
class ConnectedCategoryFilterBar extends ConsumerWidget {
  const ConnectedCategoryFilterBar({
    super.key,
    required this.selectedCategory,
    required this.language,
    required this.onSelected,
    this.itemCounts = const {},
  });

  final GroceryCategory? selectedCategory;
  final AppLanguage language;
  final ValueChanged<GroceryCategory?> onSelected;
  final Map<GroceryCategory, int> itemCounts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CategoryFilterBar(
      selectedCategory: selectedCategory,
      language: language,
      onSelected: onSelected,
      itemCounts: itemCounts,
    );
  }
}
