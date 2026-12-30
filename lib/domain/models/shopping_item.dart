import '../../core/l10n/app_strings.dart';
import '../../core/utils/currency_formatter.dart';
import 'grocery_category.dart';
import 'grocery_unit.dart';

class ShoppingItem {
  const ShoppingItem({
    this.id,
    this.pantryItemId,
    required this.nameGu,
    required this.nameEn,
    required this.category,
    required this.quantity,
    required this.unit,
    this.estimatedPrice,
    this.isPurchased = false,
    this.purchasedAt,
    required this.createdAt,
  });

  final int? id;
  final int? pantryItemId;
  final String nameGu;
  final String nameEn;
  final GroceryCategory category;
  final double quantity;
  final GroceryUnit unit;
  final double? estimatedPrice;
  final bool isPurchased;
  final int? purchasedAt;
  final int createdAt;

  String displayName(AppLanguage lang) {
    if (lang == AppLanguage.gu) {
      return nameGu.isNotEmpty ? nameGu : nameEn;
    }
    return nameEn.isNotEmpty ? nameEn : nameGu;
  }

  String formattedQuantity(AppLanguage lang) {
    return '${CurrencyFormatter.formatQuantity(quantity)} ${unit.shortLabel(lang)}';
  }

  ShoppingItem copyWith({
    int? id,
    int? pantryItemId,
    String? nameGu,
    String? nameEn,
    GroceryCategory? category,
    double? quantity,
    GroceryUnit? unit,
    double? estimatedPrice,
    bool clearEstimatedPrice = false,
    bool? isPurchased,
    int? purchasedAt,
    bool clearPurchasedAt = false,
    int? createdAt,
  }) {
    return ShoppingItem(
      id: id ?? this.id,
      pantryItemId: pantryItemId ?? this.pantryItemId,
      nameGu: nameGu ?? this.nameGu,
      nameEn: nameEn ?? this.nameEn,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      estimatedPrice: clearEstimatedPrice
          ? null
          : (estimatedPrice ?? this.estimatedPrice),
      isPurchased: isPurchased ?? this.isPurchased,
      purchasedAt: clearPurchasedAt ? null : (purchasedAt ?? this.purchasedAt),
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'pantry_item_id': pantryItemId,
      'name_gu': nameGu,
      'name_en': nameEn,
      'category_id': category.id,
      'quantity': quantity,
      'unit': unit.code,
      'estimated_price': estimatedPrice,
      'is_purchased': isPurchased ? 1 : 0,
      'purchased_at': purchasedAt,
      'created_at': createdAt,
    };
  }

  factory ShoppingItem.fromMap(Map<String, Object?> map) {
    return ShoppingItem(
      id: map['id'] as int?,
      pantryItemId: map['pantry_item_id'] as int?,
      nameGu: (map['name_gu'] as String?) ?? '',
      nameEn: (map['name_en'] as String?) ?? '',
      category: GroceryCategory.fromId((map['category_id'] as String?) ?? ''),
      quantity: (map['quantity'] as num?)?.toDouble() ?? 1.0,
      unit: GroceryUnit.fromCode((map['unit'] as String?) ?? 'kg'),
      estimatedPrice: (map['estimated_price'] as num?)?.toDouble(),
      isPurchased: (map['is_purchased'] as int? ?? 0) == 1,
      purchasedAt: map['purchased_at'] as int?,
      createdAt: (map['created_at'] as int?) ?? 0,
    );
  }
}
