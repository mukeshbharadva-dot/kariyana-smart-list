import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/models/grocery_category.dart';
import '../domain/models/grocery_unit.dart';
import '../domain/models/pantry_item.dart';
import '../domain/models/shopping_item.dart';
import 'app_providers.dart';
import 'pantry_provider.dart';

/// Currently selected category filter in Tab 1 (`null` means બધું / All).
final shoppingCategoryFilterProvider = StateProvider<GroceryCategory?>(
  (ref) => null,
);

class ShoppingListNotifier extends AsyncNotifier<List<ShoppingItem>> {
  @override
  Future<List<ShoppingItem>> build() async {
    return ref.watch(groceryRepositoryProvider).getAllShoppingItems();
  }

  Future<void> refresh() async {
    final items = await ref
        .read(groceryRepositoryProvider)
        .getAllShoppingItems();
    state = AsyncData(items);
  }

  Future<ShoppingItem> addItem({
    int? pantryItemId,
    required String nameGu,
    String? nameEn,
    required GroceryCategory category,
    required double quantity,
    required GroceryUnit unit,
    double? estimatedPrice,
  }) async {
    final repo = ref.read(groceryRepositoryProvider);
    final inserted = await repo.addShoppingItem(
      pantryItemId: pantryItemId,
      nameGu: nameGu,
      nameEn: nameEn,
      category: category,
      quantity: quantity,
      unit: unit,
      estimatedPrice: estimatedPrice,
    );
    await refresh();
    return inserted;
  }

  Future<ShoppingItem> addFromPantryItem(
    PantryItem pantryItem, {
    double? customQuantity,
    GroceryUnit? customUnit,
    double? customPrice,
  }) async {
    return addItem(
      pantryItemId: pantryItem.id,
      nameGu: pantryItem.nameGu,
      nameEn: pantryItem.nameEn,
      category: pantryItem.category,
      quantity: customQuantity ?? pantryItem.defaultQuantity,
      unit: customUnit ?? pantryItem.defaultUnit,
      estimatedPrice: customPrice ?? pantryItem.defaultPrice,
    );
  }

  Future<void> updateItem(ShoppingItem item) async {
    await ref.read(groceryRepositoryProvider).updateShoppingItem(item);
    await refresh();
  }

  Future<void> togglePurchased(ShoppingItem item) async {
    await ref.read(groceryRepositoryProvider).toggleShoppingPurchased(item);
    await refresh();
    // Keep pantry stock status synced when linked item is checked/unchecked
    if (item.pantryItemId != null) {
      await ref.read(pantryListProvider.notifier).refresh();
    }
  }

  Future<void> deleteItem(ShoppingItem item) async {
    if (item.id == null) return;
    await ref.read(groceryRepositoryProvider).deleteShoppingItem(item.id!);
    await refresh();
  }

  Future<void> restoreItem(ShoppingItem item) async {
    await addItem(
      pantryItemId: item.pantryItemId,
      nameGu: item.nameGu,
      nameEn: item.nameEn,
      category: item.category,
      quantity: item.quantity,
      unit: item.unit,
      estimatedPrice: item.estimatedPrice,
    );
  }

  Future<void> clearPurchased() async {
    await ref.read(groceryRepositoryProvider).clearPurchasedItems();
    await refresh();
  }

  Future<void> resetList() async {
    await ref.read(groceryRepositoryProvider).resetShoppingList();
    await refresh();
    await ref.read(pantryListProvider.notifier).refresh();
  }
}

final shoppingListProvider =
    AsyncNotifierProvider<ShoppingListNotifier, List<ShoppingItem>>(
      ShoppingListNotifier.new,
    );

class ShoppingSummary {
  const ShoppingSummary({
    required this.pendingCount,
    required this.purchasedCount,
    required this.estimatedPendingBudget,
  });

  final int pendingCount;
  final int purchasedCount;
  final double estimatedPendingBudget;
}

final shoppingSummaryProvider = Provider<ShoppingSummary>((ref) {
  final items = ref.watch(shoppingListProvider).valueOrNull ?? const [];
  var pendingCount = 0;
  var purchasedCount = 0;
  var budget = 0.0;

  for (final item in items) {
    if (item.isPurchased) {
      purchasedCount++;
    } else {
      pendingCount++;
      if (item.estimatedPrice != null && item.estimatedPrice! > 0) {
        budget += item.estimatedPrice!;
      }
    }
  }

  return ShoppingSummary(
    pendingCount: pendingCount,
    purchasedCount: purchasedCount,
    estimatedPendingBudget: budget,
  );
});
