import 'package:shwe_tin/core/constants/gold_constants.dart';
import 'package:shwe_tin/core/utils/myanmar_gold_calculator.dart';

class GoldPrice {
  const GoldPrice({
    required this.id,
    required this.marketType,
    required this.goldGrade,
    required this.buyPrice,
    required this.sellPrice,
    required this.currency,
    required this.unit,
    required this.updatedAt,
    this.previousBuyPrice,
    this.previousSellPrice,
  });

  final String id;
  final String marketType;
  final String goldGrade;
  final double buyPrice;
  final double sellPrice;
  final String currency;
  final String unit;
  final DateTime updatedAt;
  final double? previousBuyPrice;
  final double? previousSellPrice;

  bool get isGlobal => marketType == MarketType.global;

  bool get isSixteenPeYay => goldGrade == GoldQuality.sixteenPeYay.label;

  bool get isFifteenPeYay => goldGrade == GoldQuality.fifteenPeYay.label;

  double? get buyChange {
    final previous = previousBuyPrice;
    if (previous == null) return null;
    return buyPrice - previous;
  }

  double? get sellChange {
    final previous = previousSellPrice;
    if (previous == null) return null;
    return sellPrice - previous;
  }

  double? get buyChangePercent => _percentChange(buyPrice, previousBuyPrice);

  double? get sellChangePercent => _percentChange(sellPrice, previousSellPrice);

  GoldPrice copyWith({
    String? id,
    String? marketType,
    String? goldGrade,
    double? buyPrice,
    double? sellPrice,
    String? currency,
    String? unit,
    DateTime? updatedAt,
    double? previousBuyPrice,
    double? previousSellPrice,
  }) {
    return GoldPrice(
      id: id ?? this.id,
      marketType: marketType ?? this.marketType,
      goldGrade: goldGrade ?? this.goldGrade,
      buyPrice: buyPrice ?? this.buyPrice,
      sellPrice: sellPrice ?? this.sellPrice,
      currency: currency ?? this.currency,
      unit: unit ?? this.unit,
      updatedAt: updatedAt ?? this.updatedAt,
      previousBuyPrice: previousBuyPrice ?? this.previousBuyPrice,
      previousSellPrice: previousSellPrice ?? this.previousSellPrice,
    );
  }

  static double? _percentChange(double current, double? previous) {
    if (previous == null || previous == 0) return null;
    return (current - previous) / previous * 100;
  }
}
