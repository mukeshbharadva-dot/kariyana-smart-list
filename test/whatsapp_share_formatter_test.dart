import 'package:flutter_test/flutter_test.dart';
import 'package:kariyana_smart_list/core/l10n/app_strings.dart';
import 'package:kariyana_smart_list/domain/models/grocery_category.dart';
import 'package:kariyana_smart_list/domain/models/grocery_unit.dart';
import 'package:kariyana_smart_list/domain/models/shopping_item.dart';
import 'package:kariyana_smart_list/domain/services/whatsapp_share_formatter.dart';

void main() {
  group('WhatsAppShareFormatter', () {
    test('formats pending items grouped by Gujarati category with emojis and excludes purchased items', () {
      final items = [
        const ShoppingItem(
          id: 1,
          nameGu: 'તુવેર દાળ',
          nameEn: 'Toor Dal',
          category: GroceryCategory.grainsPulses,
          quantity: 2,
          unit: GroceryUnit.kg,
          estimatedPrice: 340,
          isPurchased: false,
          createdAt: 1,
        ),
        const ShoppingItem(
          id: 2,
          nameGu: 'હળદર',
          nameEn: 'Turmeric Powder',
          category: GroceryCategory.spices,
          quantity: 250,
          unit: GroceryUnit.g,
          estimatedPrice: 80,
          isPurchased: false,
          createdAt: 2,
        ),
        const ShoppingItem(
          id: 3,
          nameGu: 'સિંગતેલ',
          nameEn: 'Groundnut Oil',
          category: GroceryCategory.oilGhee,
          quantity: 5,
          unit: GroceryUnit.l,
          estimatedPrice: 920,
          isPurchased: true, // Should be excluded from share list
          createdAt: 3,
        ),
      ];

      final output = WhatsAppShareFormatter.format(
        items: items,
        language: AppLanguage.gu,
      );

      expect(output, contains('🛒 *કરિયાણાનું લિસ્ટ*'));
      expect(output, contains('🌾 *અનાજ અને કઠોળ:*'));
      expect(output, contains('- તુવેર દાળ (2 કિલો) - ₹340'));
      expect(output, contains('🌶️ *મસાલા:*'));
      expect(output, contains('- હળદર (250 ગ્રામ) - ₹80'));
      expect(output, isNot(contains('સિંગતેલ')));
      expect(output, contains('💰 *અંદાજિત બજેટ:* ₹420'));
    });

    test('returns empty string when all items are already purchased', () {
      final output = WhatsAppShareFormatter.format(
        items: const [
          ShoppingItem(
            id: 1,
            nameGu: 'દૂધ',
            nameEn: 'Milk',
            category: GroceryCategory.dairy,
            quantity: 1,
            unit: GroceryUnit.l,
            isPurchased: true,
            createdAt: 1,
          ),
        ],
        language: AppLanguage.gu,
      );
      expect(output, isEmpty);
    });
  });
}
