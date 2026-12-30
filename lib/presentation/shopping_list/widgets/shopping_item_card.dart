import 'package:flutter/material.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../domain/models/shopping_item.dart';
import '../../common/category_ui.dart';

class ShoppingItemCard extends StatelessWidget {
  const ShoppingItemCard({
    super.key,
    required this.item,
    required this.language,
    required this.onTogglePurchased,
    required this.onEdit,
    required this.onDelete,
  });

  final ShoppingItem item;
  final AppLanguage language;
  final VoidCallback onTogglePurchased;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final accent = item.category.accentColor;
    final isPurchased = item.isPurchased;

    return Dismissible(
      key: ValueKey('shopping_item_${item.id ?? item.createdAt}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        padding: const EdgeInsets.only(right: 22),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: colors.error,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        child: Material(
          color: isPurchased
              ? colors.surfaceContainerHighest.withValues(alpha: 0.45)
              : (theme.cardTheme.color ?? colors.surface),
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: onTogglePurchased,
            borderRadius: BorderRadius.circular(16),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isPurchased
                      ? colors.outlineVariant.withValues(alpha: 0.6)
                      : colors.outlineVariant,
                  width: 1.15,
                ),
              ),
              child: Row(
                children: [
                  // Thumb-friendly check circle
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isPurchased ? colors.primary : Colors.transparent,
                      border: Border.all(
                        color: isPurchased ? colors.primary : accent,
                        width: 2.2,
                      ),
                    ),
                    child: AnimatedScale(
                      scale: isPurchased ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 180),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 19,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Item title + category subtitle
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 220),
                          style:
                              (theme.textTheme.titleMedium ?? const TextStyle())
                                  .copyWith(
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.w700,
                                    color: isPurchased
                                        ? colors.onSurface.withValues(
                                            alpha: 0.5,
                                          )
                                        : colors.onSurface,
                                    decoration: isPurchased
                                        ? TextDecoration.lineThrough
                                        : TextDecoration.none,
                                    decorationThickness: 2.0,
                                  ),
                          child: Text(item.displayName(language)),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              '${item.category.emoji} ${item.category.label(language)}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurface.withValues(alpha: 0.65),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Quantity badge + optional price
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      InkWell(
                        onTap: onEdit,
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: isPurchased
                                ? colors.surfaceContainerHighest
                                : colors.secondaryContainer,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            item.formattedQuantity(language),
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: isPurchased
                                  ? colors.onSurface.withValues(alpha: 0.6)
                                  : colors.onSecondaryContainer,
                            ),
                          ),
                        ),
                      ),
                      if (item.estimatedPrice != null &&
                          item.estimatedPrice! > 0) ...[
                        const SizedBox(height: 4),
                        Text(
                          CurrencyFormatter.formatRupees(item.estimatedPrice!),
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: isPurchased
                                ? colors.onSurface.withValues(alpha: 0.45)
                                : colors.primary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
