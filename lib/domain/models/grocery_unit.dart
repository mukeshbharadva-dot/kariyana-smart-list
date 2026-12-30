import '../../core/l10n/app_strings.dart';

enum UnitFamily {
  weight,
  volume,
  count;

  String normalizedUnitLabel(AppLanguage lang) {
    switch (this) {
      case UnitFamily.weight:
        return lang == AppLanguage.gu ? 'કિલો' : 'kg';
      case UnitFamily.volume:
        return lang == AppLanguage.gu ? 'લિટર' : 'L';
      case UnitFamily.count:
        return lang == AppLanguage.gu ? 'નંગ' : 'pc';
    }
  }
}

enum GroceryUnit {
  g(
    code: 'g',
    family: UnitFamily.weight,
    toNormalizedFactor: 0.001, // 1000 g = 1 kg
    shortGu: 'ગ્રામ',
    shortEn: 'g',
    dropdownGu: 'ગ્રામ (g)',
    dropdownEn: 'Gram (g)',
  ),
  kg(
    code: 'kg',
    family: UnitFamily.weight,
    toNormalizedFactor: 1.0,
    shortGu: 'કિલો',
    shortEn: 'kg',
    dropdownGu: 'કિલોગ્રામ (kg)',
    dropdownEn: 'Kilogram (kg)',
  ),
  ml(
    code: 'ml',
    family: UnitFamily.volume,
    toNormalizedFactor: 0.001, // 1000 ml = 1 L
    shortGu: 'મિલી',
    shortEn: 'ml',
    dropdownGu: 'મિલી (ml)',
    dropdownEn: 'Milliliter (ml)',
  ),
  l(
    code: 'l',
    family: UnitFamily.volume,
    toNormalizedFactor: 1.0,
    shortGu: 'લિટર',
    shortEn: 'L',
    dropdownGu: 'લિટર (L)',
    dropdownEn: 'Liter (L)',
  ),
  pcs(
    code: 'pcs',
    family: UnitFamily.count,
    toNormalizedFactor: 1.0,
    shortGu: 'નંગ',
    shortEn: 'pcs',
    dropdownGu: 'નંગ (pcs)',
    dropdownEn: 'Pieces (pcs)',
  );

  const GroceryUnit({
    required this.code,
    required this.family,
    required this.toNormalizedFactor,
    required this.shortGu,
    required this.shortEn,
    required this.dropdownGu,
    required this.dropdownEn,
  });

  final String code;
  final UnitFamily family;

  /// Multiplier to convert a quantity in this unit into its family's normalized base unit
  /// (kg for weight, L for volume, pc for count).
  final double toNormalizedFactor;

  final String shortGu;
  final String shortEn;
  final String dropdownGu;
  final String dropdownEn;

  String shortLabel(AppLanguage lang) =>
      lang == AppLanguage.gu ? shortGu : shortEn;

  String dropdownLabel(AppLanguage lang) =>
      lang == AppLanguage.gu ? dropdownGu : dropdownEn;

  static GroceryUnit fromCode(String code) {
    final normalized = code.trim().toLowerCase();
    for (final unit in GroceryUnit.values) {
      if (unit.code == normalized) return unit;
    }
    return GroceryUnit.kg;
  }
}
