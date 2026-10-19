import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import 'package:shwe_tin/core/constants/gold_constants.dart';
import 'package:shwe_tin/core/utils/myanmar_gold_calculator.dart';
import 'package:shwe_tin/features/designs/data/models/gold_design_model.dart';
import 'package:shwe_tin/features/designs/data/models/gold_design_model_adapter.dart';
import 'package:shwe_tin/features/prices/data/models/gold_price_history_entry_model.dart';
import 'package:shwe_tin/features/prices/data/models/gold_price_history_entry_model_adapter.dart';
import 'package:shwe_tin/features/prices/data/models/gold_price_model.dart';
import 'package:shwe_tin/features/prices/data/models/gold_price_model_adapter.dart';
import 'package:shwe_tin/features/shops/data/models/gold_shop_model.dart';
import 'package:shwe_tin/features/shops/data/models/gold_shop_model_adapter.dart';

void main() {
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('shwe_tin_hive_test');
    Hive.init(tempDir.path);

    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(GoldPriceModelAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(GoldShopModelAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(GoldDesignModelAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(GoldPriceHistoryEntryModelAdapter());
    }
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  test('manual Hive adapters round-trip all four models', () async {
    final pricesBox = await Hive.openBox<GoldPriceModel>('test_prices');
    final shopsBox = await Hive.openBox<GoldShopModel>('test_shops');
    final designsBox = await Hive.openBox<GoldDesignModel>('test_designs');
    final historyBox = await Hive.openBox<GoldPriceHistoryEntryModel>(
      'test_history',
    );

    final price = GoldPriceModel(
      id: 'price_1',
      marketType: MarketType.myanmar,
      goldGrade: GoldQuality.sixteenPeYay.label,
      buyPrice: 9250000,
      sellPrice: 9300000,
      currency: 'MMK',
      unit: 'per tical',
      updatedAt: DateTime(2026, 10, 19, 9),
      previousBuyPrice: 9220000,
      previousSellPrice: 9270000,
    );
    final shop = const GoldShopModel(
      id: 'shop_1',
      name: 'Test Gold Shop',
      township: 'Pabedan',
      address: 'Shwe Bontha Street',
      phone: '09 000 000 000',
      openingHours: '9:00 AM – 6:00 PM',
      imageUrl: '',
    );
    final design = GoldDesignModel(
      id: 'design_1',
      shopId: 'shop_1',
      title: 'Test Ring',
      category: GoldCategories.rings,
      goldQuality: GoldQuality.fifteenPeYay.label,
      kyat: 0,
      pe: 4,
      yway: 2,
      alotKyayKyat: 0,
      alotKyayPe: 1,
      alotKyayYway: 4,
      lattKhaMmk: 40000,
      wasteFeeNote: 'Test note',
      imageUrl: '',
      isFavorite: true,
    );

    await pricesBox.put(price.id, price);
    await shopsBox.put(shop.id, shop);
    await designsBox.put(design.id, design);

    final history = GoldPriceHistoryEntryModel(
      id: 'history_20261019',
      date: DateTime(2026, 10, 19),
      globalUsdPerOunce: 4058,
      myanmar16PeYayMmk: 9300000,
      myanmar15PeYayMmk: 8650000,
    );
    await historyBox.put(history.id, history);

    final storedPrice = pricesBox.get(price.id)!;
    final storedShop = shopsBox.get(shop.id)!;
    final storedDesign = designsBox.get(design.id)!;
    final storedHistory = historyBox.get(history.id)!;

    expect(storedPrice.sellPrice, 9300000);
    expect(storedPrice.updatedAt, DateTime(2026, 10, 19, 9));
    expect(storedShop.address, 'Shwe Bontha Street');
    expect(storedDesign.pe, 4);
    expect(storedDesign.yway, 2);
    expect(storedDesign.alotKyayPe, 1);
    expect(storedDesign.alotKyayYway, 4);
    expect(storedDesign.lattKhaMmk, 40000);
    expect(storedDesign.isFavorite, isTrue);
    expect(storedHistory.date, DateTime(2026, 10, 19));
    expect(storedHistory.globalUsdPerOunce, 4058);
    expect(storedHistory.myanmar15PeYayMmk, 8650000);
  });
}
