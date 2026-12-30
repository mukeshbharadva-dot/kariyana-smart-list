import 'package:flutter_test/flutter_test.dart';
import 'package:kariyana_smart_list/data/db/app_database.dart';
import 'package:kariyana_smart_list/data/repositories/grocery_repository.dart';
import 'package:kariyana_smart_list/domain/models/grocery_category.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('GroceryRepository offline SQLite behavior', () {
    late AppDatabase appDb;
    late GroceryRepository repo;

    setUp(() {
      appDb = AppDatabase(customDbPath: inMemoryDatabasePath);
      repo = GroceryRepository(appDb);
    });

    tearDown(() async {
      await appDb.close();
    });

    test(
      'pre-populates 80+ Gujarati household items across all 7 categories',
      () async {
        final items = await repo.getAllPantryItems();
        expect(items.length, greaterThanOrEqualTo(80));

        final categoriesPresent = items.map((e) => e.category).toSet();
        expect(categoriesPresent, equals(GroceryCategory.values.toSet()));
      },
    );

    test('marking pantry item Out of Stock adds to shopping list without duplicates and syncs on purchase', () async {
      final pantry = await repo.getAllPantryItems();
      final toorDal = pantry.firstWhere((i) => i.nameGu == 'તુવેર દાળ');

      final addedFirst = await repo.setPantryOutOfStock(
        item: toorDal,
        isOutOfStock: true,
      );
      expect(addedFirst, isTrue);

      // Marking out of stock a second time should not create duplicate pending entry
      final addedSecond = await repo.setPantryOutOfStock(
        item: toorDal,
        isOutOfStock: true,
      );
      expect(addedSecond, isFalse);

      var shopping = await repo.getAllShoppingItems();
      expect(shopping.length, 1);
      expect(shopping.first.nameGu, 'તુવેર દાળ');
      expect(shopping.first.isPurchased, isFalse);

      // Toggling purchased in Tab 1 automatically marks pantry item back In Stock
      await repo.toggleShoppingPurchased(shopping.first);
      shopping = await repo.getAllShoppingItems();
      expect(shopping.first.isPurchased, isTrue);

      final refreshedPantry = await repo.getAllPantryItems();
      final refreshedDal = refreshedPantry.firstWhere(
        (i) => i.id == toorDal.id,
      );
      expect(refreshedDal.isOutOfStock, isFalse);

      // Clear purchased removes completed items
      final cleared = await repo.clearPurchasedItems();
      expect(cleared, 1);
      expect(await repo.getAllShoppingItems(), isEmpty);
    });
  });
}
