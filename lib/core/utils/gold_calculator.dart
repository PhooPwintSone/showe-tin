import 'package:shwe_tin/core/constants/gold_constants.dart';
import 'package:shwe_tin/core/utils/app_formatters.dart';
import 'package:shwe_tin/core/utils/myanmar_gold_calculator.dart';
import 'package:shwe_tin/features/designs/domain/entities/gold_design.dart';
import 'package:shwe_tin/features/prices/domain/entities/gold_price.dart';

abstract final class GoldCalculator {
  static const double pePerKyat = 16;
  static const double ywayPerPe = 8;

  /// Traditional Myanmar weight: 1 kyat = 16 pe, 1 pe = 8 yway.
  static double weightInKyat({
    required double kyat,
    required double pe,
    required double yway,
  }) {
    return MyanmarGoldWeight(kyat: kyat, pe: pe, yway: yway).toDecimalKyat();
  }

  static String weightLabel(GoldDesign design) {
    final parts = <String>[];
    if (design.kyat > 0) {
      parts.add('${AppFormatters.weightNumber(design.kyat)} Kyat');
    }
    if (design.pe > 0) {
      parts.add('${AppFormatters.weightNumber(design.pe)} Pe');
    }
    if (design.yway > 0) {
      parts.add('${AppFormatters.weightNumber(design.yway)} Yway');
    }
    return parts.isEmpty ? '0 Kyat' : parts.join(' · ');
  }

  static String weightInKyatLabel(GoldDesign design) {
    return '${design.weightInKyat.toStringAsFixed(2)} kyat equivalent';
  }

  /// Myanmar gold prices are quoted per tical (kyat thar), so the item's
  /// weight in kyat multiplied by the matching sell rate is its bullion value.
  static double estimateValue({
    required GoldDesign design,
    required GoldPrice price,
  }) {
    return design.weightInKyat * price.sellPrice;
  }

  static GoldPrice? priceForQuality(
    List<GoldPrice> prices,
    GoldQuality quality,
  ) {
    for (final price in prices) {
      if (price.marketType == MarketType.myanmar &&
          price.goldGrade == quality.label) {
        return price;
      }
    }
    return null;
  }

  static double? estimateValueFromPrices({
    required GoldDesign design,
    required List<GoldPrice> prices,
  }) {
    final quality = GoldQuality.fromLabel(design.goldQuality);
    if (quality == null) return null;
    final price = priceForQuality(prices, quality);
    if (price == null) return null;
    return estimateValue(design: design, price: price);
  }
}
