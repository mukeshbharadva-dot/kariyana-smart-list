import 'package:sqflite/sqflite.dart';

import '../../domain/models/grocery_category.dart';
import '../../domain/models/grocery_unit.dart';
import '../../domain/models/pantry_item.dart';
import '../../domain/models/shopping_item.dart';
import '../db/app_database.dart';

class GroceryRepository {
  GroceryRepository(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<Database> get _db => _appDatabase.database;

  // =========================================================================
  // Pantry Master Catalog
  // =========================================================================

  Future<List<PantryItem>> getAllPantryItems() async {
    final db = await _db;
    final rows = await db.query(
      AppDatabase.tablePantry,
      orderBy: 'is_out_of_stock DESC, category_id ASC, id ASC',
    );
    return rows.map(PantryItem.fromMap).toList();
  }

  Future<PantryItem> addPantryItem({
    required String nameGu,
    required String nameEn,
    required GroceryCategory category,
    required double defaultQuantity,
    required GroceryUnit defaultUnit,
    double? defaultPrice,
    bool isCustom = true,
  }) async {
    final db = await _db;
    final now = DateTime.now().millisecondsSinceEpoch;
    final item = PantryItem(
      nameGu: nameGu.trim(),
      nameEn: nameEn.trim().isEmpty ? nameGu.trim() : nameEn.trim(),
      category: category,
      defaultQuantity: defaultQuantity,
      defaultUnit: defaultUnit,
      defaultPrice: defaultPrice,
      isOutOfStock: false,
      isCustom: isCustom,
      createdAt: now,
    );
    final id = await db.insert(AppDatabase.tablePantry, item.toMap());
    return item.copyWith(id: id);
  }

  Future<void> updatePantryItem(PantryItem item) async {
    if (item.id == null) return;
    final db = await _db;
    await db.update(
      AppDatabase.tablePantry,
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<void> deletePantryItem(int id) async {
    final db = await _db;
    await db.delete(AppDatabase.tablePantry, where: 'id = ?', whereArgs: [id]);
  }

  /// Toggles a pantry item's "ઘરમાં ખતમ (Out of Stock)" state.
  ///
  /// When [isOutOfStock] becomes `true`, automatically adds the item to the
  /// Tab 1 Shopping List if it isn't already pending there.
  /// Returns `true` if a new shopping item was inserted.
  Future<bool> setPantryOutOfStock({
    required PantryItem item,
    required bool isOutOfStock,
  }) async {
    if (item.id == null) return false;
    final db = await _db;
    var addedToShopping = false;

    await db.transaction((txn) async {
      await txn.update(
        AppDatabase.tablePantry,
        {'is_out_of_stock': isOutOfStock ? 1 : 0},
        where: 'id = ?',
        whereArgs: [item.id],
      );

      if (isOutOfStock) {
        final existing = await txn.query(
          AppDatabase.tableShopping,
          where: 'pantry_item_id = ? AND is_purchased = 0',
          whereArgs: [item.id],
          limit: 1,
        );
        if (existing.isEmpty) {
          final shoppingItem = ShoppingItem(
            pantryItemId: item.id,
            nameGu: item.nameGu,
            nameEn: item.nameEn,
            category: item.category,
            quantity: item.defaultQuantity,
            unit: item.defaultUnit,
            estimatedPrice: item.defaultPrice,
            isPurchased: false,
            createdAt: DateTime.now().millisecondsSinceEpoch,
          );
          await txn.insert(AppDatabase.tableShopping, shoppingItem.toMap());
          addedToShopping = true;
        }
      }
    });

    return addedToShopping;
  }

  // =========================================================================
  // Shopping List
  // =========================================================================

  Future<List<ShoppingItem>> getAllShoppingItems() async {
    final db = await _db;
    final rows = await db.query(
      AppDatabase.tableShopping,
      orderBy: 'is_purchased ASC, purchased_at DESC, created_at DESC',
    );
    return rows.map(ShoppingItem.fromMap).toList();
  }

  Future<ShoppingItem> addShoppingItem({
    int? pantryItemId,
    required String nameGu,
    String? nameEn,
    required GroceryCategory category,
    required double quantity,
    required GroceryUnit unit,
    double? estimatedPrice,
  }) async {
    final db = await _db;
    final cleanGu = nameGu.trim();
    final cleanEn = (nameEn != null && nameEn.trim().isNotEmpty)
        ? nameEn.trim()
        : cleanGu;

    final item = ShoppingItem(
      pantryItemId: pantryItemId,
      nameGu: cleanGu,
      nameEn: cleanEn,
      category: category,
      quantity: quantity,
      unit: unit,
      estimatedPrice: estimatedPrice,
      isPurchased: false,
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );

    final id = await db.insert(AppDatabase.tableShopping, item.toMap());
    return item.copyWith(id: id);
  }

  Future<void> updateShoppingItem(ShoppingItem item) async {
    if (item.id == null) return;
    final db = await _db;
    await db.update(
      AppDatabase.tableShopping,
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  /// Toggles purchased state. When marked purchased, automatically syncs
  /// linked pantry item back to In Stock (`is_out_of_stock = 0`).
  Future<void> toggleShoppingPurchased(ShoppingItem item) async {
    if (item.id == null) return;
    final db = await _db;
    final nextPurchased = !item.isPurchased;
    final now = DateTime.now().millisecondsSinceEpoch;

    await db.transaction((txn) async {
      await txn.update(
        AppDatabase.tableShopping,
        {
          'is_purchased': nextPurchased ? 1 : 0,
          'purchased_at': nextPurchased ? now : null,
        },
        where: 'id = ?',
        whereArgs: [item.id],
      );

      if (item.pantryItemId != null) {
        await txn.update(
          AppDatabase.tablePantry,
          {'is_out_of_stock': nextPurchased ? 0 : 1},
          where: 'id = ?',
          whereArgs: [item.pantryItemId],
        );
      }
    });
  }

  Future<void> deleteShoppingItem(int id) async {
    final db = await _db;
    await db.delete(
      AppDatabase.tableShopping,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> clearPurchasedItems() async {
    final db = await _db;
    return db.delete(AppDatabase.tableShopping, where: 'is_purchased = 1');
  }

  Future<int> resetShoppingList() async {
    final db = await _db;
    return db.transaction((txn) async {
      final deleted = await txn.delete(AppDatabase.tableShopping);
      await txn.update(AppDatabase.tablePantry, {'is_out_of_stock': 0});
      return deleted;
    });
  }
}
