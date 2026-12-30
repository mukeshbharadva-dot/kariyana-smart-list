import '../models/grocery_unit.dart';
import '../models/price_comparison.dart';

/// Pure math engine for normalizing and comparing 2 or 3 grocery pack options.
class UnitPriceCalculator {
  UnitPriceCalculator._();

  /// Price difference tolerance (half a paisa) below which packs are considered tied.
  static const double tieTolerance = 0.005;

  /// Computes normalized unit price (per 1 kg, per 1 L, or per 1 pc).
  static double normalizedUnitPrice({
    required double quantity,
    required GroceryUnit unit,
    required double price,
  }) {
    if (quantity <= 0) {
      throw ArgumentError.value(quantity, 'quantity', 'Must be greater than 0');
    }
    if (price <= 0) {
      throw ArgumentError.value(price, 'price', 'Must be greater than 0');
    }
    final normalizedQty = quantity * unit.toNormalizedFactor;
    return price / normalizedQty;
  }

  /// Compares 2 or 3 [PackInput] entries in real time.
  ///
  /// Blank optional packs (e.g., an empty Pack C) are automatically skipped.
  /// Returns structured status for waiting, invalid values, unit mismatches,
  /// ties, or a clear winner with exact savings per normalized unit.
  static ComparisonOutcome compare(List<PackInput> packs) {
    final activePacks = <PackInput>[];
    for (final pack in packs) {
      if (pack.hasAnyNumericInput) {
        activePacks.add(pack);
      }
    }

    if (activePacks.length < 2) {
      return const ComparisonOutcome(status: ComparisonStatus.waitingForInput);
    }

    // Validate all active packs have both valid positive quantity and price.
    final parsedEntries = <_ParsedPack>[];
    for (final pack in activePacks) {
      final qtyStr = pack.quantityText.trim();
      final priceStr = pack.priceText.trim();
      if (qtyStr.isEmpty || priceStr.isEmpty) {
        return const ComparisonOutcome(
          status: ComparisonStatus.waitingForInput,
        );
      }
      final qty = double.tryParse(qtyStr);
      final price = double.tryParse(priceStr);
      if (qty == null || price == null || qty <= 0 || price <= 0) {
        return const ComparisonOutcome(status: ComparisonStatus.invalidInput);
      }
      parsedEntries.add(_ParsedPack(pack: pack, qty: qty, price: price));
    }

    // Verify all active packs share the same unit family (weight / volume / count).
    final family = parsedEntries.first.pack.unit.family;
    for (final entry in parsedEntries.skip(1)) {
      if (entry.pack.unit.family != family) {
        return const ComparisonOutcome(
          status: ComparisonStatus.incompatibleUnits,
        );
      }
    }

    // Calculate normalized prices
    final computed = parsedEntries.map((entry) {
      final normalizedQty = entry.qty * entry.pack.unit.toNormalizedFactor;
      final unitPrice = entry.price / normalizedQty;
      return _ComputedPack(
        entry: entry,
        normalizedQty: normalizedQty,
        unitPrice: unitPrice,
      );
    }).toList();

    final sorted = List<_ComputedPack>.from(computed)
      ..sort((a, b) => a.unitPrice.compareTo(b.unitPrice));

    final minPrice = sorted.first.unitPrice;
    final maxPrice = sorted.last.unitPrice;

    final results = computed.map((item) {
      final diff = (item.unitPrice - minPrice).abs() < tieTolerance
          ? 0.0
          : item.unitPrice - minPrice;
      return PackResult(
        index: item.entry.pack.index,
        label: item.entry.pack.label.trim(),
        quantity: item.entry.qty,
        unit: item.entry.pack.unit,
        price: item.entry.price,
        normalizedQuantity: item.normalizedQty,
        normalizedUnitPrice: item.unitPrice,
        isBestValue: diff == 0.0,
        extraCostPerUnitVsBest: diff,
      );
    }).toList();

    // Check if all packs are effectively tied
    if ((maxPrice - minPrice).abs() < tieTolerance) {
      return ComparisonOutcome(
        status: ComparisonStatus.tie,
        unitFamily: family,
        results: results,
      );
    }

    final sortedResults = List<PackResult>.from(results)
      ..sort((a, b) => a.normalizedUnitPrice.compareTo(b.normalizedUnitPrice));

    final winner = sortedResults.first;
    // Runner-up is the first pack strictly more expensive than the winner
    final runnerUp = sortedResults.firstWhere(
      (r) => !r.isBestValue,
      orElse: () => sortedResults[1],
    );
    final highest = sortedResults.last;

    final savingsVsRunnerUp =
        runnerUp.normalizedUnitPrice - winner.normalizedUnitPrice;
    final savingsPercentVsRunnerUp = runnerUp.normalizedUnitPrice > 0
        ? (savingsVsRunnerUp / runnerUp.normalizedUnitPrice) * 100
        : 0.0;
    final savingsVsHighest =
        highest.normalizedUnitPrice - winner.normalizedUnitPrice;

    return ComparisonOutcome(
      status: ComparisonStatus.winnerFound,
      unitFamily: family,
      results: results,
      winner: winner,
      runnerUp: runnerUp,
      highest: highest,
      savingsPerUnitVsRunnerUp: savingsVsRunnerUp,
      savingsPercentVsRunnerUp: savingsPercentVsRunnerUp,
      savingsPerUnitVsHighest: savingsVsHighest,
    );
  }
}

class _ParsedPack {
  const _ParsedPack({
    required this.pack,
    required this.qty,
    required this.price,
  });

  final PackInput pack;
  final double qty;
  final double price;
}

class _ComputedPack {
  const _ComputedPack({
    required this.entry,
    required this.normalizedQty,
    required this.unitPrice,
  });

  final _ParsedPack entry;
  final double normalizedQty;
  final double unitPrice;
}
