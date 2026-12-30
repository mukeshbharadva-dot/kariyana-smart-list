import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/grocery_category.dart';
import '../../domain/models/pantry_item.dart';
import '../../providers/app_providers.dart';
import '../../providers/pantry_provider.dart';
import '../shopping_list/widgets/category_filter_bar.dart';
import 'widgets/pantry_item_editor_sheet.dart';
import 'widgets/pantry_item_tile.dart';

class PantryScreen extends ConsumerStatefulWidget {
  const PantryScreen({super.key});

  @override
  ConsumerState<PantryScreen> createState() => _PantryScreenState();
}

class _PantryScreenState extends ConsumerState<PantryScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _toggleOutOfStock(PantryItem item) async {
    final language = ref.read(settingsProvider).language;
    final strings = ref.read(appStringsProvider);
    final wasOutOfStock = item.isOutOfStock;

    final addedToShopping = await ref
        .read(pantryListProvider.notifier)
        .toggleOutOfStock(item);

    if (!mounted) return;
    final displayName = item.displayName(language);
    final message = !wasOutOfStock
        ? (addedToShopping
              ? strings.addedToShoppingFromPantry(displayName)
              : strings.outOfStockButton)
        : strings.markedInStockSnackbar(displayName);

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  void _openAddSheet() {
    final language = ref.read(settingsProvider).language;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => PantryItemEditorSheet(
        language: language,
        onSave: (form) {
          ref
              .read(pantryListProvider.notifier)
              .addCustomItem(
                nameGu: form.nameGu,
                nameEn: form.nameEn,
                category: form.category,
                defaultQuantity: form.defaultQuantity,
                defaultUnit: form.defaultUnit,
                defaultPrice: form.defaultPrice,
              );
        },
      ),
    );
  }

  void _openEditSheet(PantryItem item) {
    final language = ref.read(settingsProvider).language;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => PantryItemEditorSheet(
        language: language,
        existingItem: item,
        onSave: (form) {
          ref
              .read(pantryListProvider.notifier)
              .updateItem(
                item.copyWith(
                  nameGu: form.nameGu,
                  nameEn: form.nameEn,
                  category: form.category,
                  defaultQuantity: form.defaultQuantity,
                  defaultUnit: form.defaultUnit,
                  defaultPrice: form.defaultPrice,
                  clearDefaultPrice: form.defaultPrice == null,
                ),
              );
        },
        onDelete: () => _confirmDelete(item),
      ),
    );
  }

  Future<void> _confirmDelete(PantryItem item) async {
    if (item.id == null) return;
    final language = ref.read(settingsProvider).language;
    final strings = ref.read(appStringsProvider);
    final colors = Theme.of(context).colorScheme;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.deletePantryConfirmTitle),
        content: Text(
          strings.deletePantryConfirmBody(item.displayName(language)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: colors.error),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(strings.delete),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(pantryListProvider.notifier).deleteItem(item.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final language = ref.watch(settingsProvider).language;
    final pantryAsync = ref.watch(pantryListProvider);
    final filteredItems = ref.watch(filteredPantryProvider);
    final selectedCategory = ref.watch(pantryCategoryFilterProvider);
    final outOfStockOnly = ref.watch(pantryOutOfStockOnlyProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddSheet,
        icon: const Icon(Icons.add_rounded),
        label: Text(
          strings.addNewPantryItem,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: pantryAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(err.toString())),
        data: (allItems) {
          final outOfStockCount = allItems.where((i) => i.isOutOfStock).length;
          final countsByCategory = <GroceryCategory, int>{};
          for (final item in allItems) {
            countsByCategory[item.category] =
                (countsByCategory[item.category] ?? 0) + 1;
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    ref.read(pantrySearchQueryProvider.notifier).state = value;
                  },
                  decoration: InputDecoration(
                    hintText: strings.pantrySearchHint,
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              ref
                                      .read(pantrySearchQueryProvider.notifier)
                                      .state =
                                  '';
                            },
                            icon: const Icon(Icons.clear_rounded),
                          )
                        : null,
                    isDense: true,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 14, 2),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        strings.pantryCountSummary(
                          allItems.length,
                          outOfStockCount,
                        ),
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context).colorScheme.onSurface
                              .withValues(alpha: 0.72),
                        ),
                      ),
                    ),
                    ChoiceChip(
                      label: Text(strings.filterOutOfStock),
                      selected: outOfStockOnly,
                      onSelected: (selected) {
                        ref.read(pantryOutOfStockOnlyProvider.notifier).state =
                            selected;
                      },
                    ),
                  ],
                ),
              ),
              CategoryFilterBar(
                selectedCategory: selectedCategory,
                language: language,
                itemCounts: countsByCategory,
                onSelected: (cat) {
                  ref.read(pantryCategoryFilterProvider.notifier).state = cat;
                },
              ),
              Expanded(
                child: filteredItems.isEmpty
                    ? Center(
                        child: Text(
                          strings.emptyPantrySearch,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 92, top: 2),
                        itemCount: filteredItems.length,
                        itemBuilder: (context, index) {
                          final item = filteredItems[index];
                          return PantryItemTile(
                            item: item,
                            language: language,
                            onToggleOutOfStock: () => _toggleOutOfStock(item),
                            onEdit: () => _openEditSheet(item),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
