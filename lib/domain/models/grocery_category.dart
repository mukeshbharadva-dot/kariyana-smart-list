import '../../core/l10n/app_strings.dart';

enum GroceryCategory {
  grainsPulses(
    id: 'grains_pulses',
    nameGu: 'અનાજ અને કઠોળ',
    nameEn: 'Grains & Pulses',
    emoji: '🌾',
  ),
  spices(id: 'spices', nameGu: 'મસાલા', nameEn: 'Spices', emoji: '🌶️'),
  oilGhee(
    id: 'oil_ghee',
    nameGu: 'તેલ અને ઘી',
    nameEn: 'Oil & Ghee',
    emoji: '🫒',
  ),
  vegFruits(
    id: 'veg_fruits',
    nameGu: 'શાકભાજી અને ફળ',
    nameEn: 'Veg & Fruits',
    emoji: '🥬',
  ),
  dairy(id: 'dairy', nameGu: 'દૂધ અને ડેરી', nameEn: 'Dairy', emoji: '🥛'),
  snacks(
    id: 'snacks',
    nameGu: 'નાસ્તો અને બિસ્કિટ',
    nameEn: 'Snacks',
    emoji: '🍪',
  ),
  soapCleaning(
    id: 'soap_cleaning',
    nameGu: 'સાબુ અને સફાઈ',
    nameEn: 'Soap & Cleaning',
    emoji: '🧼',
  );

  const GroceryCategory({
    required this.id,
    required this.nameGu,
    required this.nameEn,
    required this.emoji,
  });

  final String id;
  final String nameGu;
  final String nameEn;
  final String emoji;

  String label(AppLanguage lang) => lang == AppLanguage.gu ? nameGu : nameEn;

  static GroceryCategory fromId(String id) {
    for (final category in GroceryCategory.values) {
      if (category.id == id) return category;
    }
    return GroceryCategory.grainsPulses;
  }
}
