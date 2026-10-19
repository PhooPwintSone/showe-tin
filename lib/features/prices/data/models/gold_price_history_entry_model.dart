import 'package:shwe_tin/features/prices/domain/entities/gold_price_history_entry.dart';

class GoldPriceHistoryEntryModel {
  const GoldPriceHistoryEntryModel({
    required this.id,
    required this.date,
    required this.globalUsdPerOunce,
    required this.myanmar16PeYayMmk,
    required this.myanmar15PeYayMmk,
  });

  final String id;
  final DateTime date;
  final double globalUsdPerOunce;
  final double myanmar16PeYayMmk;
  final double myanmar15PeYayMmk;

  GoldPriceHistoryEntry toEntity() {
    return GoldPriceHistoryEntry(
      id: id,
      date: date,
      globalUsdPerOunce: globalUsdPerOunce,
      myanmar16PeYayMmk: myanmar16PeYayMmk,
      myanmar15PeYayMmk: myanmar15PeYayMmk,
    );
  }

  factory GoldPriceHistoryEntryModel.fromEntity(GoldPriceHistoryEntry entry) {
    return GoldPriceHistoryEntryModel(
      id: entry.id,
      date: entry.date,
      globalUsdPerOunce: entry.globalUsdPerOunce,
      myanmar16PeYayMmk: entry.myanmar16PeYayMmk,
      myanmar15PeYayMmk: entry.myanmar15PeYayMmk,
    );
  }

  GoldPriceHistoryEntryModel copyWith({
    String? id,
    DateTime? date,
    double? globalUsdPerOunce,
    double? myanmar16PeYayMmk,
    double? myanmar15PeYayMmk,
  }) {
    return GoldPriceHistoryEntryModel(
      id: id ?? this.id,
      date: date ?? this.date,
      globalUsdPerOunce: globalUsdPerOunce ?? this.globalUsdPerOunce,
      myanmar16PeYayMmk: myanmar16PeYayMmk ?? this.myanmar16PeYayMmk,
      myanmar15PeYayMmk: myanmar15PeYayMmk ?? this.myanmar15PeYayMmk,
    );
  }
}
