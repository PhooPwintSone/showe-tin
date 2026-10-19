import 'package:shwe_tin/features/prices/domain/entities/gold_price.dart';

class GoldPriceModel {
  const GoldPriceModel({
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

  GoldPrice toEntity() {
    return GoldPrice(
      id: id,
      marketType: marketType,
      goldGrade: goldGrade,
      buyPrice: buyPrice,
      sellPrice: sellPrice,
      currency: currency,
      unit: unit,
      updatedAt: updatedAt,
      previousBuyPrice: previousBuyPrice,
      previousSellPrice: previousSellPrice,
    );
  }

  factory GoldPriceModel.fromEntity(GoldPrice price) {
    return GoldPriceModel(
      id: price.id,
      marketType: price.marketType,
      goldGrade: price.goldGrade,
      buyPrice: price.buyPrice,
      sellPrice: price.sellPrice,
      currency: price.currency,
      unit: price.unit,
      updatedAt: price.updatedAt,
      previousBuyPrice: price.previousBuyPrice,
      previousSellPrice: price.previousSellPrice,
    );
  }

  GoldPriceModel copyWith({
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
    return GoldPriceModel(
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
}
