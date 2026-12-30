import '../../core/l10n/app_strings.dart';
import '../../core/utils/currency_formatter.dart';
import 'grocery_category.dart';
import 'grocery_unit.dart';

class PantryItem {
  const PantryItem({
    this.id,
    required this.nameGu,
    required this.nameEn,
    required this.category,
    required this.defaultQuantity,
    required this.defaultUnit,
    this.defaultPrice,
    this.isOutOfStock = false,
    this.isCustom = false,
    required this.createdAt,
  });

  final int? id;
  final String nameGu;
  final String nameEn;
  final GroceryCategory category;
  final double defaultQuantity;
  final GroceryUnit defaultUnit;
  final double? defaultPrice;
  final bool isOutOfStock;
  final bool isCustom;
  final int createdAt;

  String displayName(AppLanguage lang) {
    if (lang == AppLanguage.gu) {
      return nameGu.isNotEmpty ? nameGu : nameEn;
    }
    return nameEn.isNotEmpty ? nameEn : nameGu;
  }

  String secondaryName(AppLanguage lang) {
    if (lang == AppLanguage.gu) {
      return nameEn.isNotEmpty && nameEn != nameGu ? nameEn : '';
    }
    return nameGu.isNotEmpty && nameGu != nameEn ? nameGu : '';
  }

  String formattedDefaultQuantity(AppLanguage lang) {
    return '${CurrencyFormatter.formatQuantity(defaultQuantity)} ${defaultUnit.shortLabel(lang)}';
  }

  bool matchesQuery(String rawQuery) {
    final query = rawQuery.trim().toLowerCase();
    if (query.isEmpty) return true;
    return nameGu.toLowerCase().contains(query) ||
        nameEn.toLowerCase().contains(query) ||
        category.nameGu.toLowerCase().contains(query) ||
        category.nameEn.toLowerCase().contains(query);
  }

  PantryItem copyWith({
    int? id,
    String? nameGu,
    String? nameEn,
    GroceryCategory? category,
    double? defaultQuantity,
    GroceryUnit? defaultUnit,
    double? defaultPrice,
    bool clearDefaultPrice = false,
    bool? isOutOfStock,
    bool? isCustom,
    int? createdAt,
  }) {
    return PantryItem(
      id: id ?? this.id,
      nameGu: nameGu ?? this.nameGu,
      nameEn: nameEn ?? this.nameEn,
      category: category ?? this.category,
      defaultQuantity: defaultQuantity ?? this.defaultQuantity,
      defaultUnit: defaultUnit ?? this.defaultUnit,
      defaultPrice: clearDefaultPrice
          ? null
          : (defaultPrice ?? this.defaultPrice),
      isOutOfStock: isOutOfStock ?? this.isOutOfStock,
      isCustom: isCustom ?? this.isCustom,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'name_gu': nameGu,
      'name_en': nameEn,
      'category_id': category.id,
      'default_qty': defaultQuantity,
      'default_unit': defaultUnit.code,
      'default_price': defaultPrice,
      'is_out_of_stock': isOutOfStock ? 1 : 0,
      'is_custom': isCustom ? 1 : 0,
      'created_at': createdAt,
    };
  }

  factory PantryItem.fromMap(Map<String, Object?> map) {
    return PantryItem(
      id: map['id'] as int?,
      nameGu: (map['name_gu'] as String?) ?? '',
      nameEn: (map['name_en'] as String?) ?? '',
      category: GroceryCategory.fromId((map['category_id'] as String?) ?? ''),
      defaultQuantity: (map['default_qty'] as num?)?.toDouble() ?? 1.0,
      defaultUnit: GroceryUnit.fromCode(
        (map['default_unit'] as String?) ?? 'kg',
      ),
      defaultPrice: (map['default_price'] as num?)?.toDouble(),
      isOutOfStock: (map['is_out_of_stock'] as int? ?? 0) == 1,
      isCustom: (map['is_custom'] as int? ?? 0) == 1,
      createdAt: (map['created_at'] as int?) ?? 0,
    );
  }
}
