import 'package:shwe_tin/core/constants/gold_constants.dart';
import 'package:shwe_tin/core/utils/myanmar_gold_calculator.dart';
import 'package:shwe_tin/features/prices/domain/entities/gold_price.dart';
import 'package:shwe_tin/features/prices/domain/entities/gold_price_history_entry.dart';

enum GoldPriceStatus { initial, loading, success, failure }

class GoldPriceState {
  const GoldPriceState({
    required this.status,
    required this.prices,
    this.history = const [],
    this.errorMessage,
    this.isRefreshing = false,
  });

  factory GoldPriceState.initial() {
    return const GoldPriceState(status: GoldPriceStatus.initial, prices: []);
  }

  final GoldPriceStatus status;
  final List<GoldPrice> prices;
  final List<GoldPriceHistoryEntry> history;
  final String? errorMessage;
  final bool isRefreshing;

  bool get isLoading => status == GoldPriceStatus.loading;

  GoldPrice? get globalPrice =>
      _find(MarketType.global, GoldGrades.twentyFourKarat);

  GoldPrice? get sixteenPeYayPrice =>
      _find(MarketType.myanmar, GoldQuality.sixteenPeYay.label);

  GoldPrice? get fifteenPeYayPrice =>
      _find(MarketType.myanmar, GoldQuality.fifteenPeYay.label);

  /// History sorted oldest first, ready for a left-to-right trend chart.
  List<GoldPriceHistoryEntry> get sortedHistory {
    final sorted = [...history]..sort((a, b) => a.date.compareTo(b.date));
    return sorted;
  }

  bool get hasHistory => history.length >= 2;

  /// Current MMK-per-tical sell rate for [quality], if a base rate exists.
  double? rateFor(GoldQuality quality) {
    final base = sixteenPeYayPrice;
    if (base == null) return null;
    return MyanmarGoldCalculator.resolveActiveRate(
      quality: quality,
      sixteenPeYayRate: base.sellPrice,
      fifteenPeYayRate: fifteenPeYayPrice?.sellPrice,
    );
  }

  DateTime? get lastUpdated {
    if (prices.isEmpty) return null;
    return prices
        .map((price) => price.updatedAt)
        .reduce((a, b) => a.isAfter(b) ? a : b);
  }

  GoldPrice? _find(String marketType, String goldGrade) {
    for (final price in prices) {
      if (price.marketType == marketType && price.goldGrade == goldGrade) {
        return price;
      }
    }
    return null;
  }

  GoldPriceState copyWith({
    GoldPriceStatus? status,
    List<GoldPrice>? prices,
    List<GoldPriceHistoryEntry>? history,
    String? errorMessage,
    bool clearError = false,
    bool? isRefreshing,
  }) {
    return GoldPriceState(
      status: status ?? this.status,
      prices: prices ?? this.prices,
      history: history ?? this.history,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }
}
