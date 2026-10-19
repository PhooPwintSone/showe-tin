import 'package:flutter_test/flutter_test.dart';

import 'package:shwe_tin/core/constants/gold_constants.dart';
import 'package:shwe_tin/core/utils/gold_calculator.dart';
import 'package:shwe_tin/core/utils/myanmar_gold_calculator.dart';
import 'package:shwe_tin/features/designs/domain/entities/gold_design.dart';
import 'package:shwe_tin/features/prices/domain/entities/gold_price.dart';

void main() {
  group('GoldCalculator', () {
    test('converts kyat, pe, and yway into tical weight', () {
      expect(GoldCalculator.weightInKyat(kyat: 0, pe: 4, yway: 0), 0.25);
      expect(GoldCalculator.weightInKyat(kyat: 1, pe: 2, yway: 4), 1.15625);
      expect(GoldCalculator.weightInKyat(kyat: 0, pe: 0, yway: 8), 1 / 16);
    });

    test('formats the traditional weight breakdown', () {
      final design = _design(kyat: 1, pe: 2, yway: 0);
      expect(GoldCalculator.weightLabel(design), '1 Kyat · 2 Pe');
      expect(GoldCalculator.weightInKyatLabel(design), '1.13 kyat equivalent');
    });

    test('estimates bullion value from the matching Myanmar sell rate', () {
      final design = _design(kyat: 1, pe: 0, yway: 0);
      final price = _price(sell: 9300000);

      expect(
        GoldCalculator.estimateValue(design: design, price: price),
        9300000,
      );
    });

    test('selects the price matching the design gold quality', () {
      final prices = [
        _price(quality: GoldQuality.sixteenPeYay, sell: 9300000),
        _price(quality: GoldQuality.fifteenPeYay, sell: 8650000),
      ];

      final price = GoldCalculator.priceForQuality(
        prices,
        GoldQuality.fifteenPeYay,
      );

      expect(price, isNotNull);
      expect(price!.sellPrice, 8650000);
    });
  });

  group('MyanmarGoldWeight', () {
    test('uses 128 yway per kyat in the Yangon standard', () {
      const weight = MyanmarGoldWeight(kyat: 1, pe: 4, yway: 2.5);

      expect(weight.toDecimalKyat(), 1 + 0.25 + (2.5 / 128));
      expect(
        weight.toGrams(),
        closeTo(weight.toDecimalKyat() * 16.606, 0.0001),
      );
    });

    test('uses 120 yway per kyat in the Upper Myanmar standard', () {
      const weight = MyanmarGoldWeight(
        kyat: 1,
        pe: 4,
        yway: 2.5,
        standard: YwayStandard.upperMyanmar120,
      );

      expect(weight.toDecimalKyat(), 1 + 0.25 + (2.5 / 120));
    });

    test('renders a Burmese weight string', () {
      const weight = MyanmarGoldWeight(kyat: 1, pe: 4, yway: 2.5);
      expect(weight.toBurmeseString(), '1 ကျပ် 4 ပဲ 2.5 ရွေး');
    });
  });

  group('MyanmarGoldCalculator', () {
    test('builds a complete receipt rounded to whole MMK', () {
      final breakdown = MyanmarGoldCalculator.calculateTotalPrice(
        itemWeight: const MyanmarGoldWeight(kyat: 1),
        alotKyayWeight: const MyanmarGoldWeight(pe: 2),
        lattKhaMmk: 120000,
        sixteenPeYayRate: 9300000,
        fifteenPeYayRate: 8650000,
        goldQuality: GoldQuality.sixteenPeYay,
      );

      expect(breakdown.goldValueMmk, 9300000);
      expect(breakdown.alotKyayValueMmk, 1162500);
      expect(breakdown.lattKhaMmk, 120000);
      expect(breakdown.totalMmk, 10582500);
      expect(breakdown.usedDerivedFifteenPeYayRate, isFalse);
    });

    test('derives the 15 Pe Yay rate from 16 Pe Yay at 15/16', () {
      final breakdown = MyanmarGoldCalculator.calculateTotalPrice(
        itemWeight: const MyanmarGoldWeight(pe: 4),
        alotKyayWeight: const MyanmarGoldWeight(),
        lattKhaMmk: 0,
        sixteenPeYayRate: 9300000,
        goldQuality: GoldQuality.fifteenPeYay,
      );

      expect(breakdown.activeRate, 9300000 * 15 / 16);
      expect(breakdown.usedDerivedFifteenPeYayRate, isTrue);
      expect(breakdown.totalMmk, (0.25 * 9300000 * 15 / 16).roundToDouble());
    });

    test('prefers an explicit 15 Pe Yay rate when present', () {
      final breakdown = MyanmarGoldCalculator.calculateTotalPrice(
        itemWeight: const MyanmarGoldWeight(kyat: 1),
        alotKyayWeight: const MyanmarGoldWeight(),
        lattKhaMmk: 0,
        sixteenPeYayRate: 9300000,
        fifteenPeYayRate: 8000000,
        goldQuality: GoldQuality.fifteenPeYay,
      );

      expect(breakdown.activeRate, 8000000);
      expect(breakdown.usedDerivedFifteenPeYayRate, isFalse);
    });

    test('rejects a non-positive 16 Pe Yay rate', () {
      expect(
        () => MyanmarGoldCalculator.resolveActiveRate(
          quality: GoldQuality.sixteenPeYay,
          sixteenPeYayRate: 0,
        ),
        throwsArgumentError,
      );
    });
  });

  group('MyanmarGoldCalculator unit rates', () {
    test('breaks a kyat rate into pe and yway for Yangon', () {
      final units = MyanmarGoldCalculator.getUnitRates(oneKyatRate: 1280000);

      expect(units.oneKyatMmk, 1280000);
      expect(units.onePeMmk, 80000);
      expect(units.oneYwayMmk, 10000);
      expect(units.halfYwayMmk, 5000);
      expect(units.standard, YwayStandard.yangon128);
    });

    test('uses the Upper Myanmar yway count when requested', () {
      final units = MyanmarGoldCalculator.getUnitRates(
        oneKyatRate: 1200000,
        standard: YwayStandard.upperMyanmar120,
      );

      expect(units.onePeMmk, 75000);
      expect(units.oneYwayMmk, 10000);
      expect(units.halfYwayMmk, 5000);
    });

    test('rejects a non-positive kyat rate', () {
      expect(
        () => MyanmarGoldCalculator.getUnitRates(oneKyatRate: 0),
        throwsArgumentError,
      );
    });
  });

  group('MyanmarGoldCalculator reverse conversion', () {
    test('converts a budget back into kyat, pe, and yway', () {
      final weight = MyanmarGoldCalculator.weightForBudget(
        budgetMmk: 9300000,
        oneKyatRate: 9300000,
      );

      expect(weight.kyat, 1);
      expect(weight.pe, 0);
      expect(weight.yway, 0);
    });

    test('splits a fractional budget into pe', () {
      final weight = MyanmarGoldCalculator.weightForBudget(
        budgetMmk: 9300000 / 16,
        oneKyatRate: 9300000,
      );

      expect(weight.kyat, 0);
      expect(weight.pe, 1);
      expect(weight.yway, 0);
    });

    test('returns an empty weight for a non-positive budget', () {
      final weight = MyanmarGoldCalculator.weightForBudget(
        budgetMmk: 0,
        oneKyatRate: 9300000,
      );

      expect(weight.toDecimalKyat(), 0);
    });

    test('splits a decimal kyat into the traditional breakdown', () {
      final weight = MyanmarGoldCalculator.decimalKyatToWeight(1.5);

      expect(weight.kyat, 1);
      expect(weight.pe, 8);
      expect(weight.yway, 0);
    });

    test('carries an overflowing pe into the next kyat', () {
      final weight = MyanmarGoldCalculator.decimalKyatToWeight(0.9999999);

      expect(weight.kyat, 1);
      expect(weight.pe, 0);
      expect(weight.yway, 0);
    });
  });

  group('GoldPrice changes', () {
    test('computes absolute and percentage movement', () {
      final price = _price(
        buy: 9260000,
        sell: 9310000,
        previousBuy: 9250000,
        previousSell: 9300000,
      );

      expect(price.buyChange, 10000);
      expect(price.sellChange, 10000);
      expect(price.buyChangePercent, closeTo(0.108, 0.001));
    });
  });
}

GoldDesign _design({
  required double kyat,
  required double pe,
  required double yway,
  GoldQuality quality = GoldQuality.sixteenPeYay,
  double alotKyayKyat = 0,
  double alotKyayPe = 0,
  double alotKyayYway = 0,
  double lattKhaMmk = 0,
}) {
  return GoldDesign(
    id: 'design_test',
    shopId: 'shop_test',
    title: 'Test Design',
    category: GoldCategories.rings,
    goldQuality: quality.label,
    kyat: kyat,
    pe: pe,
    yway: yway,
    alotKyayKyat: alotKyayKyat,
    alotKyayPe: alotKyayPe,
    alotKyayYway: alotKyayYway,
    lattKhaMmk: lattKhaMmk,
    wasteFeeNote: 'Test note',
    imageUrl: '',
    isFavorite: false,
  );
}

GoldPrice _price({
  String marketType = MarketType.myanmar,
  GoldQuality quality = GoldQuality.sixteenPeYay,
  double buy = 9250000,
  double sell = 9300000,
  double? previousBuy,
  double? previousSell,
}) {
  return GoldPrice(
    id: 'price_test',
    marketType: marketType,
    goldGrade: quality.label,
    buyPrice: buy,
    sellPrice: sell,
    currency: marketType == MarketType.global ? 'USD' : 'MMK',
    unit: marketType == MarketType.global ? 'per ounce' : 'per tical',
    updatedAt: DateTime(2026, 10, 19, 9),
    previousBuyPrice: previousBuy,
    previousSellPrice: previousSell,
  );
}
