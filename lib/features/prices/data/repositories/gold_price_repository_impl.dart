import 'dart:math';

import 'package:fpdart/fpdart.dart';

import 'package:shwe_tin/core/constants/gold_constants.dart';
import 'package:shwe_tin/core/error/exception.dart';
import 'package:shwe_tin/core/error/failures.dart';
import 'package:shwe_tin/core/utils/myanmar_gold_calculator.dart';
import 'package:shwe_tin/features/prices/data/datasources/gold_price_history_local_datasource.dart';
import 'package:shwe_tin/features/prices/data/datasources/gold_price_local_datasource.dart';
import 'package:shwe_tin/features/prices/data/models/gold_price_history_entry_model.dart';
import 'package:shwe_tin/features/prices/data/models/gold_price_model.dart';
import 'package:shwe_tin/features/prices/domain/entities/gold_price.dart';
import 'package:shwe_tin/features/prices/domain/entities/gold_price_history_entry.dart';
import 'package:shwe_tin/features/prices/domain/repositories/gold_price_repository.dart';

class GoldPriceRepositoryImpl implements GoldPriceRepository {
  GoldPriceRepositoryImpl(this._localDatasource, this._historyDatasource);

  /// The chart shows a rolling window, so older rows are pruned on sync.
  static const int historyWindowDays = 7;

  final GoldPriceLocalDatasource _localDatasource;
  final GoldPriceHistoryLocalDatasource _historyDatasource;

  @override
  Future<Either<Failures, List<GoldPrice>>> getPrices() async {
    try {
      final models = await _localDatasource.getPrices();
      return Right(_toSortedEntities(models));
    } on ServerException catch (error) {
      return Left(Failures(error.message));
    } catch (error) {
      return Left(Failures(error.toString()));
    }
  }

  @override
  Future<Either<Failures, List<GoldPrice>>> refreshPrices() async {
    try {
      final models = await _localDatasource.getPrices();
      if (models.isEmpty) {
        return const Right([]);
      }

      final random = Random();
      final now = DateTime.now();
      final refreshed = models.map((model) {
        final isGlobal = model.marketType == MarketType.global;
        final volatility = isGlobal ? 0.003 : 0.006;
        final step = isGlobal ? 0.5 : 1000.0;
        final minimumSpread = isGlobal ? 2.0 : 5000.0;

        final buyDelta =
            model.buyPrice * (random.nextDouble() * 2 - 1) * volatility;
        final sellDelta =
            model.sellPrice * (random.nextDouble() * 2 - 1) * volatility;

        final newBuy = _roundTo(max(step, model.buyPrice + buyDelta), step);
        var newSell = _roundTo(max(step, model.sellPrice + sellDelta), step);
        if (newSell <= newBuy) {
          newSell = newBuy + minimumSpread;
        }

        return model.copyWith(
          buyPrice: newBuy,
          sellPrice: newSell,
          previousBuyPrice: model.buyPrice,
          previousSellPrice: model.sellPrice,
          updatedAt: now,
        );
      }).toList();

      await _localDatasource.savePrices(refreshed);
      await _syncTodayHistory(refreshed);
      return Right(_toSortedEntities(refreshed));
    } on ServerException catch (error) {
      return Left(Failures(error.message));
    } catch (error) {
      return Left(Failures(error.toString()));
    }
  }

  @override
  Future<Either<Failures, List<GoldPriceHistoryEntry>>>
  getPriceHistory() async {
    try {
      final models = await _historyDatasource.getEntries();
      return Right(_toSortedHistory(models));
    } on ServerException catch (error) {
      return Left(Failures(error.message));
    } catch (error) {
      return Left(Failures(error.toString()));
    }
  }

  /// Appends (or replaces) today's row so the latest refresh always appears as
  /// the newest point, then trims the window to the most recent days.
  Future<void> _syncTodayHistory(List<GoldPriceModel> prices) async {
    final global = _findModel(
      prices,
      MarketType.global,
      GoldGrades.twentyFourKarat,
    );
    final sixteen = _findModel(
      prices,
      MarketType.myanmar,
      GoldQuality.sixteenPeYay.label,
    );
    if (global == null || sixteen == null) return;

    final fifteen = _findModel(
      prices,
      MarketType.myanmar,
      GoldQuality.fifteenPeYay.label,
    );
    final fifteenRate = fifteen?.sellPrice ?? sixteen.sellPrice * 15 / 16;

    final now = DateTime.now();
    final today = GoldPriceHistoryEntryModel(
      id: GoldPriceHistoryEntry.idForDate(now),
      date: GoldPriceHistoryEntry.dateOnly(now),
      globalUsdPerOunce: global.sellPrice,
      myanmar16PeYayMmk: sixteen.sellPrice,
      myanmar15PeYayMmk: fifteenRate,
    );

    final existing = await _historyDatasource.getEntries();
    final byId = {for (final entry in existing) entry.id: entry}
      ..[today.id] = today;

    final sorted = byId.values.toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    final keep = sorted.length > historyWindowDays
        ? sorted.sublist(sorted.length - historyWindowDays)
        : sorted;
    final keepIds = keep.map((entry) => entry.id).toSet();
    final staleIds = byId.keys.where((id) => !keepIds.contains(id)).toList();

    await _historyDatasource.saveEntries(keep);
    if (staleIds.isNotEmpty) {
      await _historyDatasource.deleteEntries(staleIds);
    }
  }

  GoldPriceModel? _findModel(
    List<GoldPriceModel> prices,
    String marketType,
    String goldGrade,
  ) {
    for (final price in prices) {
      if (price.marketType == marketType && price.goldGrade == goldGrade) {
        return price;
      }
    }
    return null;
  }

  List<GoldPriceHistoryEntry> _toSortedHistory(
    List<GoldPriceHistoryEntryModel> models,
  ) {
    final sorted = [...models]..sort((a, b) => a.date.compareTo(b.date));
    return sorted.map((model) => model.toEntity()).toList();
  }

  List<GoldPrice> _toSortedEntities(List<GoldPriceModel> models) {
    final sorted = [...models]
      ..sort((a, b) {
        final rank = _rank(a).compareTo(_rank(b));
        return rank != 0 ? rank : a.goldGrade.compareTo(b.goldGrade);
      });
    return sorted.map((model) => model.toEntity()).toList();
  }

  int _rank(GoldPriceModel model) {
    if (model.marketType == MarketType.global) return 0;
    if (model.goldGrade == GoldQuality.sixteenPeYay.label) return 1;
    if (model.goldGrade == GoldQuality.fifteenPeYay.label) return 2;
    return 3;
  }

  double _roundTo(double value, double step) {
    return (value / step).round() * step;
  }
}
