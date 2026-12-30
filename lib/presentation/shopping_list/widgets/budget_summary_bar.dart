import 'package:flutter/material.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../providers/shopping_list_provider.dart';

class BudgetSummaryBar extends StatelessWidget {
  const BudgetSummaryBar({
    super.key,
    required this.summary,
    required this.strings,
    required this.onShareWhatsApp,
    required this.onClearPurchased,
    required this.onResetList,
  });

  final ShoppingSummary summary;
  final AppStrings strings;
  final VoidCallback onShareWhatsApp;
  final VoidCallback onClearPurchased;
  final VoidCallback onResetList;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final budgetText = CurrencyFormatter.formatRupees(
      summary.estimatedPendingBudget,
    );

    return Container(
      margin: const EdgeInsets.fromLTRB(14, 12, 14, 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.primaryContainer.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colors.primary.withValues(alpha: 0.28),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.shopping_basket_rounded,
                color: colors.primary,
                size: 22,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  strings.remainingBudgetText(summary.pendingCount, budgetText),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: colors.onPrimaryContainer,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: onShareWhatsApp,
                  icon: const Icon(Icons.share_rounded, size: 19),
                  label: Text(strings.whatsappShareLabel),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF15803D),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    minimumSize: const Size(0, 44),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              PopupMenuButton<String>(
                tooltip: strings.resetListLabel,
                onSelected: (value) {
                  if (value == 'clear_purchased') {
                    onClearPurchased();
                  } else if (value == 'reset_all') {
                    onResetList();
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem<String>(
                    value: 'clear_purchased',
                    enabled: summary.purchasedCount > 0,
                    child: Row(
                      children: [
                        const Icon(Icons.cleaning_services_outlined, size: 20),
                        const SizedBox(width: 10),
                        Text(strings.clearPurchasedLabel),
                      ],
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: 'reset_all',
                    enabled:
                        summary.pendingCount > 0 || summary.purchasedCount > 0,
                    child: Row(
                      children: [
                        Icon(
                          Icons.restart_alt_rounded,
                          size: 20,
                          color: colors.error,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          strings.resetListLabel,
                          style: TextStyle(color: colors.error),
                        ),
                      ],
                    ),
                  ),
                ],
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: theme.cardTheme.color ?? colors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: colors.outlineVariant),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.cleaning_services_rounded,
                        size: 18,
                        color: colors.onSurface,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        strings.resetComparator,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Icon(Icons.arrow_drop_down_rounded, size: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
