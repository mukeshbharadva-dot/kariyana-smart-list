import '../../core/l10n/app_strings.dart';
import '../../core/utils/currency_formatter.dart';
import '../models/grocery_category.dart';
import '../models/shopping_item.dart';

/// Formats pending shopping list items cleanly for WhatsApp sharing with
/// Gujarati (or English) category headings, emojis, and optional budget summary.
class WhatsAppShareFormatter {
  WhatsAppShareFormatter._();

  static String format({
    required List<ShoppingItem> items,
    required AppLanguage language,
  }) {
    final pending = items.where((item) => !item.isPurchased).toList();
    if (pending.isEmpty) return '';

    final strings = AppStrings(language);
    final grouped = <GroceryCategory, List<ShoppingItem>>{};
    double totalBudget = 0;
    var hasAnyPrice = false;

    for (final item in pending) {
      grouped.putIfAbsent(item.category, () => []).add(item);
      if (item.estimatedPrice != null && item.estimatedPrice! > 0) {
        totalBudget += item.estimatedPrice!;
        hasAnyPrice = true;
      }
    }

    final buffer = StringBuffer();
    buffer.writeln(strings.shareHeader);

    // Output in canonical category order
    for (final category in GroceryCategory.values) {
      final categoryItems = grouped[category];
      if (categoryItems == null || categoryItems.isEmpty) continue;

      buffer.writeln();
      buffer.writeln('${category.emoji} *${category.label(language)}:*');
      for (final item in categoryItems) {
        final qtyStr = item.formattedQuantity(language);
        final priceSuffix =
            (item.estimatedPrice != null && item.estimatedPrice! > 0)
            ? ' - ${CurrencyFormatter.formatRupees(item.estimatedPrice!)}'
            : '';
        buffer.writeln('- ${item.displayName(language)} ($qtyStr)$priceSuffix');
      }
    }

    if (hasAnyPrice) {
      buffer.writeln();
      buffer.write(
        strings.shareFooterBudget(CurrencyFormatter.formatRupees(totalBudget)),
      );
    }

    return buffer.toString().trimRight();
  }
}
