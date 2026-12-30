import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/price_comparison.dart';
import '../../providers/app_providers.dart';
import '../../providers/comparator_provider.dart';
import 'widgets/comparison_result_banner.dart';
import 'widgets/pack_input_card.dart';

class ComparatorScreen extends ConsumerWidget {
  const ComparatorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final language = ref.watch(settingsProvider).language;
    final state = ref.watch(comparatorProvider);
    final notifier = ref.read(comparatorProvider.notifier);
    final outcome = state.outcome;

    return ListView(
      padding: const EdgeInsets.only(top: 10, bottom: 28),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 14, 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  strings.comparatorSubtitle,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface
                        .withValues(alpha: 0.78),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: notifier.reset,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(strings.resetComparator),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
              ),
            ],
          ),
        ),
        ComparisonResultBanner(outcome: outcome, language: language),
        ...state.visiblePacks.map((pack) {
          final result = outcome.resultForIndex(pack.index);
          final isWinnerHighlight =
              outcome.status == ComparisonStatus.winnerFound &&
              (result?.isBestValue ?? false);

          return PackInputCard(
            pack: pack,
            resetVersion: state.resetVersion,
            language: language,
            result: result,
            isWinnerHighlight: isWinnerHighlight,
            onLabelChanged: (v) => notifier.updateLabel(pack.index, v),
            onQuantityChanged: (v) => notifier.updateQuantity(pack.index, v),
            onPriceChanged: (v) => notifier.updatePrice(pack.index, v),
            onUnitChanged: (u) => notifier.updateUnit(pack.index, u),
            onRemove: pack.index == 2
                ? () => notifier.togglePackC(false)
                : null,
          );
        }),
        if (!state.showPackC)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
            child: OutlinedButton.icon(
              onPressed: () => notifier.togglePackC(true),
              icon: const Icon(Icons.add_circle_outline_rounded),
              label: Text(strings.addPackC),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
