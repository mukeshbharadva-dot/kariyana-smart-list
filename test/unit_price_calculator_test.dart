import 'package:flutter_test/flutter_test.dart';
import 'package:kariyana_smart_list/domain/models/grocery_unit.dart';
import 'package:kariyana_smart_list/domain/models/price_comparison.dart';
import 'package:kariyana_smart_list/domain/services/unit_price_calculator.dart';

void main() {
  group('UnitPriceCalculator - normalization math', () {
    test('normalizes grams (g) to price per 1 kg accurately', () {
      // 500 g for ₹95 => ₹190 per kg
      final perKg = UnitPriceCalculator.normalizedUnitPrice(
        quantity: 500,
        unit: GroceryUnit.g,
        price: 95,
      );
      expect(perKg, closeTo(190.0, 0.0001));
    });

    test('normalizes kilograms (kg) to price per 1 kg accurately', () {
      // 2.5 kg for ₹425 => ₹170 per kg
      final perKg = UnitPriceCalculator.normalizedUnitPrice(
        quantity: 2.5,
        unit: GroceryUnit.kg,
        price: 425,
      );
      expect(perKg, closeTo(170.0, 0.0001));
    });

    test('normalizes milliliters (ml) to price per 1 L accurately', () {
      // 250 ml for ₹45 => ₹180 per L
      final perLiter = UnitPriceCalculator.normalizedUnitPrice(
        quantity: 250,
        unit: GroceryUnit.ml,
        price: 45,
      );
      expect(perLiter, closeTo(180.0, 0.0001));
    });

    test('normalizes liters (L) to price per 1 L accurately', () {
      // 5 L groundnut oil for ₹850 => ₹170 per L
      final perLiter = UnitPriceCalculator.normalizedUnitPrice(
        quantity: 5,
        unit: GroceryUnit.l,
        price: 850,
      );
      expect(perLiter, closeTo(170.0, 0.0001));
    });

    test('normalizes pieces (pcs) to price per 1 piece accurately', () {
      // 4 soap bars for ₹132 => ₹33 per pc
      final perPc = UnitPriceCalculator.normalizedUnitPrice(
        quantity: 4,
        unit: GroceryUnit.pcs,
        price: 132,
      );
      expect(perPc, closeTo(33.0, 0.0001));
    });

    test('throws ArgumentError for zero or negative values', () {
      expect(
        () => UnitPriceCalculator.normalizedUnitPrice(
          quantity: 0,
          unit: GroceryUnit.g,
          price: 50,
        ),
        throwsArgumentError,
      );
      expect(
        () => UnitPriceCalculator.normalizedUnitPrice(
          quantity: 500,
          unit: GroceryUnit.g,
          price: -10,
        ),
        throwsArgumentError,
      );
    });
  });

  group('UnitPriceCalculator - 2-pack & 3-pack comparisons', () {
    test(
      'compares g vs kg and identifies cheaper winner with exact savings',
      () {
        // Pack A: 500 g @ ₹100 => ₹200/kg
        // Pack B: 1 kg @ ₹176 => ₹176/kg (saves ₹24/kg, 12%)
        final outcome = UnitPriceCalculator.compare(const [
          PackInput(
            index: 0,
            label: 'નાનું પેકેટ',
            quantityText: '500',
            priceText: '100',
            unit: GroceryUnit.g,
          ),
          PackInput(
            index: 1,
            label: 'ફેમિલી પેક',
            quantityText: '1',
            priceText: '176',
            unit: GroceryUnit.kg,
          ),
        ]);

        expect(outcome.status, ComparisonStatus.winnerFound);
        expect(outcome.unitFamily, UnitFamily.weight);
        expect(outcome.winner?.index, 1);
        expect(outcome.winner?.isBestValue, isTrue);
        expect(outcome.winner?.normalizedUnitPrice, closeTo(176.0, 0.001));
        expect(outcome.savingsPerUnitVsRunnerUp, closeTo(24.0, 0.001));
        expect(outcome.savingsPercentVsRunnerUp, closeTo(12.0, 0.01));
      },
    );

    test('compares ml vs L across 3 packs and computes runner-up and highest savings', () {
      // Pack A: 500 ml @ ₹110 => ₹220/L
      // Pack B: 1 L @ ₹195 => ₹195/L
      // Pack C: 5 L @ ₹900 => ₹180/L (winner: saves ₹15/L vs B, ₹40/L vs A)
      final outcome = UnitPriceCalculator.compare(const [
        PackInput(
          index: 0,
          quantityText: '500',
          priceText: '110',
          unit: GroceryUnit.ml,
        ),
        PackInput(
          index: 1,
          quantityText: '1',
          priceText: '195',
          unit: GroceryUnit.l,
        ),
        PackInput(
          index: 2,
          quantityText: '5',
          priceText: '900',
          unit: GroceryUnit.l,
        ),
      ]);

      expect(outcome.status, ComparisonStatus.winnerFound);
      expect(outcome.unitFamily, UnitFamily.volume);
      expect(outcome.winner?.index, 2);
      expect(outcome.runnerUp?.index, 1);
      expect(outcome.highest?.index, 0);
      expect(outcome.savingsPerUnitVsRunnerUp, closeTo(15.0, 0.001));
      expect(outcome.savingsPerUnitVsHighest, closeTo(40.0, 0.001));
    });

    test('ignores empty optional Pack C', () {
      final outcome = UnitPriceCalculator.compare(const [
        PackInput(
          index: 0,
          quantityText: '250',
          priceText: '60',
          unit: GroceryUnit.g,
        ),
        PackInput(
          index: 1,
          quantityText: '1',
          priceText: '200',
          unit: GroceryUnit.kg,
        ),
        PackInput(
          index: 2,
          quantityText: '',
          priceText: '',
          unit: GroceryUnit.kg,
        ),
      ]);

      expect(outcome.status, ComparisonStatus.winnerFound);
      expect(outcome.results.length, 2);
      expect(outcome.winner?.index, 1);
      expect(outcome.savingsPerUnitVsRunnerUp, closeTo(40.0, 0.001));
    });

    test('detects exact tie between equivalent g and kg packs', () {
      // 500 g @ ₹90 == 1 kg @ ₹180 (both ₹180/kg)
      final outcome = UnitPriceCalculator.compare(const [
        PackInput(
          index: 0,
          quantityText: '500',
          priceText: '90',
          unit: GroceryUnit.g,
        ),
        PackInput(
          index: 1,
          quantityText: '1',
          priceText: '180',
          unit: GroceryUnit.kg,
        ),
      ]);

      expect(outcome.status, ComparisonStatus.tie);
      expect(outcome.results.every((r) => r.isBestValue), isTrue);
    });

    test('detects incompatible unit families (kg vs L and g vs pcs)', () {
      final kgVsL = UnitPriceCalculator.compare(const [
        PackInput(
          index: 0,
          quantityText: '1',
          priceText: '150',
          unit: GroceryUnit.kg,
        ),
        PackInput(
          index: 1,
          quantityText: '1',
          priceText: '140',
          unit: GroceryUnit.l,
        ),
      ]);
      expect(kgVsL.status, ComparisonStatus.incompatibleUnits);

      final gVsPcs = UnitPriceCalculator.compare(const [
        PackInput(
          index: 0,
          quantityText: '500',
          priceText: '100',
          unit: GroceryUnit.g,
        ),
        PackInput(
          index: 1,
          quantityText: '4',
          priceText: '100',
          unit: GroceryUnit.pcs,
        ),
      ]);
      expect(gVsPcs.status, ComparisonStatus.incompatibleUnits);
    });

    test('returns waitingForInput when fewer than 2 packs are filled', () {
      final outcome = UnitPriceCalculator.compare(const [
        PackInput(
          index: 0,
          quantityText: '500',
          priceText: '90',
          unit: GroceryUnit.g,
        ),
        PackInput(
          index: 1,
          quantityText: '',
          priceText: '',
          unit: GroceryUnit.kg,
        ),
      ]);
      expect(outcome.status, ComparisonStatus.waitingForInput);
    });

    test('returns invalidInput for zero or non-numeric entries', () {
      final outcome = UnitPriceCalculator.compare(const [
        PackInput(
          index: 0,
          quantityText: '0',
          priceText: '90',
          unit: GroceryUnit.g,
        ),
        PackInput(
          index: 1,
          quantityText: '1',
          priceText: '180',
          unit: GroceryUnit.kg,
        ),
      ]);
      expect(outcome.status, ComparisonStatus.invalidInput);
    });
  });
}
