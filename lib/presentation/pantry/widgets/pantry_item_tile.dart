import 'package:flutter/material.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../domain/models/pantry_item.dart';

class PantryItemTile extends StatelessWidget {
  const PantryItemTile({
    super.key,
    required this.item,
    required this.language,
    required this.onToggleOutOfStock,
    required this.onEdit,
  });

  final PantryItem item;
  final AppLanguage language;
  final VoidCallback onToggleOutOfStock;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final strings = AppStrings(language);
    final secondary = item.secondaryName(language);
    final outOfStock = item.isOutOfStock;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      child: Material(
        color: outOfStock
            ? colors.secondaryContainer.withValues(alpha: 0.35)
            : (theme.cardTheme.color ?? colors.surface),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onEdit,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: outOfStock
                    ? colors.secondary.withValues(alpha: 0.7)
                    : colors.outlineVariant,
                width: outOfStock ? 1.5 : 1.1,
              ),
            ),
            child: Row(
              children: [
                Text(item.category.emoji, style: const TextStyle(fontSize: 24)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.displayName(language),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      if (secondary.isNotEmpty)
                        Text(
                          secondary,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurface.withValues(alpha: 0.65),
                          ),
                        ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          Text(
                            item.formattedDefaultQuantity(language),
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colors.primary,
                            ),
                          ),
                          if (item.defaultPrice != null &&
                              item.defaultPrice! > 0)
                            Text(
                              '• ${CurrencyFormatter.formatRupees(item.defaultPrice!)}',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: colors.onSurface.withValues(alpha: 0.7),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.tonalIcon(
                  onPressed: onToggleOutOfStock,
                  icon: Icon(
                    outOfStock
                        ? Icons.shopping_cart_checkout_rounded
                        : Icons.inventory_2_outlined,
                    size: 17,
                  ),
                  label: Text(
                    outOfStock
                        ? strings.outOfStockButton
                        : strings.inStockButton,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: outOfStock
                        ? colors.secondary
                        : colors.primaryContainer,
                    foregroundColor: outOfStock
                        ? colors.onSecondary
                        : colors.onPrimaryContainer,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    minimumSize: const Size(0, 40),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
