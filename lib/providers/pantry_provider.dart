import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/models/grocery_category.dart';
import '../domain/models/grocery_unit.dart';
import '../domain/models/pantry_item.dart';
import 'app_providers.dart';
import 'shopping_list_provider.dart';

final pantrySearchQueryProvider = StateProvider<String>((ref) => '');
final pantryCategoryFilterProvider = StateProvider<GroceryCategory?>(
  (ref) => null,
);
final pantryOutOfStockOnlyProvider = StateProvider<bool>((ref) => false);

class PantryListNotifier extends AsyncNotifier<List<PantryItem>> {
  @override
  Future<List<PantryItem>> build() async {
    return ref.watch(groceryRepositoryProvider).getAllPantryItems();
  }

  Future<void> refresh() async {
    final items = await ref.read(groceryRepositoryProvider).getAllPantryItems();
    state = AsyncData(items);
  }

  Future<bool> toggleOutOfStock(PantryItem item) async {
    final nextOutOfStock = !item.isOutOfStock;
    final addedToShopping = await ref
        .read(groceryRepositoryProvider)
        .setPantryOutOfStock(item: item, isOutOfStock: nextOutOfStock);
    await refresh();
    if (addedToShopping) {
      await ref.read(shoppingListProvider.notifier).refresh();
    }
    return addedToShopping;
  }

  Future<PantryItem> addCustomItem({
    required String nameGu,
    required String nameEn,
    required GroceryCategory category,
    required double defaultQuantity,
    required GroceryUnit defaultUnit,
    double? defaultPrice,
  }) async {
    final created = await ref
        .read(groceryRepositoryProvider)
        .addPantryItem(
          nameGu: nameGu,
          nameEn: nameEn,
          category: category,
          defaultQuantity: defaultQuantity,
          defaultUnit: defaultUnit,
          defaultPrice: defaultPrice,
          isCustom: true,
        );
    await refresh();
    return created;
  }

  Future<void> updateItem(PantryItem item) async {
    await ref.read(groceryRepositoryProvider).updatePantryItem(item);
    await refresh();
  }

  Future<void> deleteItem(int id) async {
    await ref.read(groceryRepositoryProvider).deletePantryItem(id);
    await refresh();
  }
}

final pantryListProvider =
    AsyncNotifierProvider<PantryListNotifier, List<PantryItem>>(
      PantryListNotifier.new,
    );

final filteredPantryProvider = Provider<List<PantryItem>>((ref) {
  final items = ref.watch(pantryListProvider).valueOrNull ?? const [];
  final query = ref.watch(pantrySearchQueryProvider);
  final selectedCategory = ref.watch(pantryCategoryFilterProvider);
  final outOfStockOnly = ref.watch(pantryOutOfStockOnlyProvider);

  return items.where((item) {
    if (selectedCategory != null && item.category != selectedCategory) {
      return false;
    }
    if (outOfStockOnly && !item.isOutOfStock) {
      return false;
    }
    return item.matchesQuery(query);
  }).toList();
});
