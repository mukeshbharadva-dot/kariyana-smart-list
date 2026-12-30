import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/models/grocery_unit.dart';
import '../domain/models/price_comparison.dart';
import '../domain/services/unit_price_calculator.dart';

class ComparatorState {
  const ComparatorState({
    required this.packs,
    required this.showPackC,
    required this.resetVersion,
  });

  factory ComparatorState.initial({int resetVersion = 0}) {
    return ComparatorState(
      packs: const [
        PackInput(index: 0, unit: GroceryUnit.g),
        PackInput(index: 1, unit: GroceryUnit.kg),
        PackInput(index: 2, unit: GroceryUnit.kg),
      ],
      showPackC: false,
      resetVersion: resetVersion,
    );
  }

  final List<PackInput> packs;
  final bool showPackC;

  /// Incremented on Reset so text controllers in UI cleanly clear in sync.
  final int resetVersion;

  List<PackInput> get visiblePacks => showPackC ? packs : packs.sublist(0, 2);

  ComparisonOutcome get outcome => UnitPriceCalculator.compare(visiblePacks);

  ComparatorState copyWith({
    List<PackInput>? packs,
    bool? showPackC,
    int? resetVersion,
  }) {
    return ComparatorState(
      packs: packs ?? this.packs,
      showPackC: showPackC ?? this.showPackC,
      resetVersion: resetVersion ?? this.resetVersion,
    );
  }
}

class ComparatorNotifier extends Notifier<ComparatorState> {
  @override
  ComparatorState build() => ComparatorState.initial();

  void updateLabel(int index, String label) {
    _updatePack(index, (p) => p.copyWith(label: label));
  }

  void updateQuantity(int index, String quantityText) {
    _updatePack(index, (p) => p.copyWith(quantityText: quantityText));
  }

  void updatePrice(int index, String priceText) {
    _updatePack(index, (p) => p.copyWith(priceText: priceText));
  }

  void updateUnit(int index, GroceryUnit unit) {
    _updatePack(index, (p) => p.copyWith(unit: unit));
  }

  void togglePackC(bool visible) {
    if (!visible) {
      // Clear Pack C numeric fields when hiding it so it doesn't linger
      final updated = List<PackInput>.from(state.packs);
      updated[2] = PackInput(index: 2, unit: state.packs[1].unit);
      state = state.copyWith(packs: updated, showPackC: false);
    } else {
      final updated = List<PackInput>.from(state.packs);
      updated[2] = updated[2].copyWith(unit: state.packs[1].unit);
      state = state.copyWith(packs: updated, showPackC: true);
    }
  }

  void reset() {
    state = ComparatorState.initial(resetVersion: state.resetVersion + 1);
  }

  void _updatePack(int index, PackInput Function(PackInput) transform) {
    if (index < 0 || index >= state.packs.length) return;
    final updated = List<PackInput>.from(state.packs);
    updated[index] = transform(updated[index]);
    state = state.copyWith(packs: updated);
  }
}

final comparatorProvider =
    NotifierProvider<ComparatorNotifier, ComparatorState>(
      ComparatorNotifier.new,
    );
