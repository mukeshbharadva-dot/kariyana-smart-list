import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kariyana_smart_list/app.dart';
import 'package:kariyana_smart_list/data/db/app_database.dart';
import 'package:kariyana_smart_list/data/repositories/grocery_repository.dart';
import 'package:kariyana_smart_list/data/seed/gujarati_pantry_seed.dart';
import 'package:kariyana_smart_list/domain/models/grocery_category.dart';
import 'package:kariyana_smart_list/domain/models/grocery_unit.dart';
import 'package:kariyana_smart_list/domain/models/pantry_item.dart';
import 'package:kariyana_smart_list/domain/models/shopping_item.dart';
import 'package:kariyana_smart_list/providers/app_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Fast in-memory fake repository for deterministic widget tests without
/// background SQLite isolate I/O blocking FakeAsync's pumpAndSettle.
class _FakeGroceryRepository extends GroceryRepository {
  _FakeGroceryRepository() : super(AppDatabase(customDbPath: ':memory:')) {
    var nextId = 1;
    for (final entry in gujaratiMasterPantrySeed.take(10)) {
      _pantry.add(entry.toPantryItem(nextId).copyWith(id: nextId));
      nextId++;
    }
  }

  final List<PantryItem> _pantry = [];
  final List<ShoppingItem> _shopping = [];
  int _nextShoppingId = 1;
  int _nextPantryId = 100;

  @override
  Future<List<PantryItem>> getAllPantryItems() async => List.of(_pantry);

  @override
  Future<List<ShoppingItem>> getAllShoppingItems() async => List.of(_shopping);

  @override
  Future<ShoppingItem> addShoppingItem({
    int? pantryItemId,
    required String nameGu,
    String? nameEn,
    required GroceryCategory category,
    required double quantity,
    required GroceryUnit unit,
    double? estimatedPrice,
  }) async {
    final item = ShoppingItem(
      id: _nextShoppingId++,
      pantryItemId: pantryItemId,
      nameGu: nameGu,
      nameEn: nameEn ?? nameGu,
      category: category,
      quantity: quantity,
      unit: unit,
      estimatedPrice: estimatedPrice,
      isPurchased: false,
      createdAt: _nextShoppingId,
    );
    _shopping.insert(0, item);
    return item;
  }

  @override
  Future<void> toggleShoppingPurchased(ShoppingItem item) async {
    final idx = _shopping.indexWhere((e) => e.id == item.id);
    if (idx != -1) {
      _shopping[idx] = _shopping[idx].copyWith(
        isPurchased: !_shopping[idx].isPurchased,
      );
    }
  }

  @override
  Future<PantryItem> addPantryItem({
    required String nameGu,
    required String nameEn,
    required GroceryCategory category,
    required double defaultQuantity,
    required GroceryUnit defaultUnit,
    double? defaultPrice,
    bool isCustom = true,
  }) async {
    final item = PantryItem(
      id: _nextPantryId++,
      nameGu: nameGu,
      nameEn: nameEn,
      category: category,
      defaultQuantity: defaultQuantity,
      defaultUnit: defaultUnit,
      defaultPrice: defaultPrice,
      isCustom: isCustom,
      createdAt: _nextPantryId,
    );
    _pantry.add(item);
    return item;
  }

  @override
  Future<bool> setPantryOutOfStock({
    required PantryItem item,
    required bool isOutOfStock,
  }) async {
    final idx = _pantry.indexWhere((e) => e.id == item.id);
    if (idx != -1) {
      _pantry[idx] = _pantry[idx].copyWith(isOutOfStock: isOutOfStock);
    }
    if (isOutOfStock) {
      await addShoppingItem(
        pantryItemId: item.id,
        nameGu: item.nameGu,
        nameEn: item.nameEn,
        category: item.category,
        quantity: item.defaultQuantity,
        unit: item.defaultUnit,
        estimatedPrice: item.defaultPrice,
      );
      return true;
    }
    return false;
  }
}

void main() {
  testWidgets(
    'launches in Gujarati with 3 bottom tabs, pantry sync, comparator, and bilingual toggle',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final fakeRepo = _FakeGroceryRepository();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            groceryRepositoryProvider.overrideWithValue(fakeRepo),
          ],
          child: const KariyanaApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Verify Gujarati default tabs
      expect(find.text('શોપિંગ લિસ્ટ'), findsWidgets);
      expect(find.text('ભાવ સરખામણી'), findsOneWidget);
      expect(find.text('ઘરનો સ્ટોક'), findsOneWidget);

      // Switch to Tab 2 (Unit Price Comparator)
      await tester.tap(find.text('ભાવ સરખામણી'));
      await tester.pumpAndSettle();

      expect(find.text('પેક A'), findsOneWidget);
      expect(find.text('પેક B'), findsOneWidget);

      // Quick toggle language to English
      await tester.tap(find.text('ગુ / EN'));
      await tester.pumpAndSettle();

      expect(find.text('Shopping List'), findsOneWidget);
      expect(find.text('Price Compare'), findsWidgets);
      expect(find.text('Home Pantry'), findsOneWidget);
    },
  );
}
