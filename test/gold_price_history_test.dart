import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import 'package:shwe_tin/core/constants/gold_constants.dart';
import 'package:shwe_tin/core/seeder/local_data_seeder.dart';
import 'package:shwe_tin/core/storage/hive_boxes.dart';
import 'package:shwe_tin/core/utils/myanmar_gold_calculator.dart';
import 'package:shwe_tin/features/designs/data/models/gold_design_model.dart';
import 'package:shwe_tin/features/designs/data/models/gold_design_model_adapter.dart';
import 'package:shwe_tin/features/prices/data/datasources/gold_price_history_local_datasource_impl.dart';
import 'package:shwe_tin/features/prices/data/datasources/gold_price_local_datasource_impl.dart';
import 'package:shwe_tin/features/prices/data/models/gold_price_history_entry_model.dart';
import 'package:shwe_tin/features/prices/data/models/gold_price_history_entry_model_adapter.dart';
import 'package:shwe_tin/features/prices/data/models/gold_price_model.dart';
import 'package:shwe_tin/features/prices/data/models/gold_price_model_adapter.dart';
import 'package:shwe_tin/features/prices/data/repositories/gold_price_repository_impl.dart';
import 'package:shwe_tin/features/prices/domain/entities/gold_price_history_entry.dart';
import 'package:shwe_tin/features/shops/data/models/gold_shop_model.dart';
import 'package:shwe_tin/features/shops/data/models/gold_shop_model_adapter.dart';

void main() {
  late Directory tempDir;
  late Box<GoldPriceModel> pricesBox;
  late Box<GoldPriceHistoryEntryModel> historyBox;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('shwe_tin_history_test');
    Hive.init(tempDir.path);

    Hive.registerAdapter(GoldPriceModelAdapter());
    Hive.registerAdapter(GoldShopModelAdapter());
    Hive.registerAdapter(GoldDesignModelAdapter());
    Hive.registerAdapter(GoldPriceHistoryEntryModelAdapter());

    pricesBox = await Hive.openBox<GoldPriceModel>(HiveBoxes.goldPrices);
    final shopsBox = await Hive.openBox<GoldShopModel>(HiveBoxes.goldShops);
    final designsBox = await Hive.openBox<GoldDesignModel>(
      HiveBoxes.goldDesigns,
    );
    historyBox = await Hive.openBox<GoldPriceHistoryEntryModel>(
      HiveBoxes.goldPriceHistory,
    );

    await LocalDataSeeder(
      pricesBox,
      shopsBox,
      designsBox,
      historyBox,
    ).seedIfNeeded();
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  test('seeds seven coherent days ending today at the live rate', () async {
    final today = DateTime.now();
    final entries = historyBox.values.toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    expect(entries, hasLength(LocalDataSeeder.historyWindowDays));
    expect(entries.last.date, DateTime(today.year, today.month, today.day));

    final live16 = pricesBox.values.firstWhere(
      (price) => price.goldGrade == GoldQuality.sixteenPeYay.label,
    );
    final live15 = pricesBox.values.firstWhere(
      (price) => price.goldGrade == GoldQuality.fifteenPeYay.label,
    );
    final liveGlobal = pricesBox.values.firstWhere(
      (price) => price.marketType == MarketType.global,
    );

    expect(entries.last.myanmar16PeYayMmk, live16.sellPrice);
    expect(entries.last.myanmar15PeYayMmk, live15.sellPrice);
    expect(entries.last.globalUsdPerOunce, liveGlobal.sellPrice);

    // Older days stay within a small band so the chart reads as a real trend.
    for (final entry in entries) {
      expect(entry.myanmar16PeYayMmk, greaterThan(live16.sellPrice * 0.94));
      expect(entry.myanmar16PeYayMmk, lessThan(live16.sellPrice * 1.06));
    }
  });

  test('refresh upserts today and keeps the window bounded', () async {
    final repository = GoldPriceRepositoryImpl(
      GoldPriceLocalDatasourceImpl(pricesBox),
      GoldPriceHistoryLocalDatasourceImpl(historyBox),
    );

    final refreshed = (await repository.refreshPrices()).fold(
      (failure) => fail(failure.message),
      (prices) => prices,
    );

    final sixteen = refreshed.firstWhere(
      (price) => price.goldGrade == GoldQuality.sixteenPeYay.label,
    );
    final todayKey = GoldPriceHistoryEntry.idForDate(DateTime.now());

    expect(historyBox.get(todayKey)!.myanmar16PeYayMmk, sixteen.sellPrice);
    expect(historyBox.length, LocalDataSeeder.historyWindowDays);

    final history = (await repository.getPriceHistory()).fold(
      (failure) => fail(failure.message),
      (entries) => entries,
    );
    expect(history, hasLength(LocalDataSeeder.historyWindowDays));
    expect(history.last.id, todayKey);
  });
}
