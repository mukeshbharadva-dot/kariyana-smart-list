import 'grocery_unit.dart';

class PackInput {
  const PackInput({
    required this.index,
    this.label = '',
    this.quantityText = '',
    this.priceText = '',
    this.unit = GroceryUnit.g,
  });

  final int index;
  final String label;
  final String quantityText;
  final String priceText;
  final GroceryUnit unit;

  bool get hasAnyNumericInput =>
      quantityText.trim().isNotEmpty || priceText.trim().isNotEmpty;

  double? get parsedQuantity => double.tryParse(quantityText.trim());
  double? get parsedPrice => double.tryParse(priceText.trim());

  PackInput copyWith({
    int? index,
    String? label,
    String? quantityText,
    String? priceText,
    GroceryUnit? unit,
  }) {
    return PackInput(
      index: index ?? this.index,
      label: label ?? this.label,
      quantityText: quantityText ?? this.quantityText,
      priceText: priceText ?? this.priceText,
      unit: unit ?? this.unit,
    );
  }
}

class PackResult {
  const PackResult({
    required this.index,
    required this.label,
    required this.quantity,
    required this.unit,
    required this.price,
    required this.normalizedQuantity,
    required this.normalizedUnitPrice,
    required this.isBestValue,
    required this.extraCostPerUnitVsBest,
  });

  final int index;
  final String label;
  final double quantity;
  final GroceryUnit unit;
  final double price;

  /// Quantity converted to family base unit (kg, L, or pc).
  final double normalizedQuantity;

  /// Price per 1 kg, per 1 L, or per 1 pc.
  final double normalizedUnitPrice;

  final bool isBestValue;

  /// Extra cost per normalized unit compared to the cheapest pack (0 for winner).
  final double extraCostPerUnitVsBest;
}

enum ComparisonStatus {
  waitingForInput,
  invalidInput,
  incompatibleUnits,
  tie,
  winnerFound,
}

class ComparisonOutcome {
  const ComparisonOutcome({
    required this.status,
    this.unitFamily,
    this.results = const [],
    this.winner,
    this.runnerUp,
    this.highest,
    this.savingsPerUnitVsRunnerUp = 0,
    this.savingsPercentVsRunnerUp = 0,
    this.savingsPerUnitVsHighest = 0,
  });

  final ComparisonStatus status;
  final UnitFamily? unitFamily;
  final List<PackResult> results;
  final PackResult? winner;
  final PackResult? runnerUp;
  final PackResult? highest;
  final double savingsPerUnitVsRunnerUp;
  final double savingsPercentVsRunnerUp;
  final double savingsPerUnitVsHighest;

  PackResult? resultForIndex(int index) {
    for (final r in results) {
      if (r.index == index) return r;
    }
    return null;
  }
}
