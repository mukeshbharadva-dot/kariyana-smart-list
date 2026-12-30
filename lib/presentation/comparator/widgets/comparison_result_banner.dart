import 'package:flutter/material.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../domain/models/price_comparison.dart';

class ComparisonResultBanner extends StatelessWidget {
  const ComparisonResultBanner({
    super.key,
    required this.outcome,
    required this.language,
  });

  final ComparisonOutcome outcome;
  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final strings = AppStrings(language);

    switch (outcome.status) {
      case ComparisonStatus.waitingForInput:
        return _InfoCard(
          icon: Icons.compare_arrows_rounded,
          backgroundColor: colors.surfaceContainerHighest.withValues(
            alpha: 0.65,
          ),
          borderColor: colors.outlineVariant,
          iconColor: colors.primary,
          title: strings.comparatorWaitingPrompt,
        );

      case ComparisonStatus.invalidInput:
        return _InfoCard(
          icon: Icons.error_outline_rounded,
          backgroundColor: colors.errorContainer.withValues(alpha: 0.55),
          borderColor: colors.error.withValues(alpha: 0.5),
          iconColor: colors.error,
          title: strings.comparatorInvalidInputError,
        );

      case ComparisonStatus.incompatibleUnits:
        return _InfoCard(
          icon: Icons.warning_amber_rounded,
          backgroundColor: colors.secondaryContainer.withValues(alpha: 0.75),
          borderColor: colors.secondary,
          iconColor: colors.secondary,
          title: strings.comparatorIncompatibleError,
        );

      case ComparisonStatus.tie:
        return _InfoCard(
          icon: Icons.balance_rounded,
          backgroundColor: colors.primaryContainer.withValues(alpha: 0.65),
          borderColor: colors.primary,
          iconColor: colors.primary,
          title: strings.comparatorTieMessage,
        );

      case ComparisonStatus.winnerFound:
        final winner = outcome.winner!;
        final winnerDisplayName = winner.label.isNotEmpty
            ? winner.label
            : strings.defaultPackTitle(winner.index);
        final unitLabel = outcome.unitFamily!.normalizedUnitLabel(language);
        final formattedSavings = CurrencyFormatter.formatRupees(
          outcome.savingsPerUnitVsRunnerUp,
        );
        final percentStr = outcome.savingsPercentVsRunnerUp.toStringAsFixed(1);

        final showVsHighest =
            outcome.results.length >= 3 &&
            outcome.highest != null &&
            outcome.runnerUp != null &&
            outcome.highest!.index != outcome.runnerUp!.index;

        final highestName = showVsHighest
            ? (outcome.highest!.label.isNotEmpty
                  ? outcome.highest!.label
                  : strings.defaultPackTitle(outcome.highest!.index))
            : '';

        return Container(
          margin: const EdgeInsets.fromLTRB(14, 8, 14, 10),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF15803D),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF15803D).withValues(alpha: 0.25),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.savings_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.bestValueBadge,
                      style: const TextStyle(
                        color: Color(0xFFD9FBE5),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      strings.comparatorSavingsHeadline(
                        winnerName: winnerDisplayName,
                        normalizedUnit: unitLabel,
                        formattedSavings: formattedSavings,
                        percentSaved: percentStr,
                      ),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        height: 1.3,
                      ),
                    ),
                    if (showVsHighest) ...[
                      const SizedBox(height: 4),
                      Text(
                        strings.comparatorVsHighestNote(
                          highestName: highestName,
                          normalizedUnit: unitLabel,
                          formattedSavings: CurrencyFormatter.formatRupees(
                            outcome.savingsPerUnitVsHighest,
                          ),
                        ),
                        style: const TextStyle(
                          color: Color(0xFFE7FFF0),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
    }
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.backgroundColor,
    required this.borderColor,
    required this.iconColor,
    required this.title,
  });

  final IconData icon;
  final Color backgroundColor;
  final Color borderColor;
  final Color iconColor;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 8, 14, 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1.2),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w600, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}
