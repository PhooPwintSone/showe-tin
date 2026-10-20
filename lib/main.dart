import 'package:flutter/widgets.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:shwe_tin/app/app.dart';
import 'package:shwe_tin/core/seeder/local_data_seeder.dart';
import 'package:shwe_tin/core/storage/hive_boxes.dart';
import 'package:shwe_tin/features/designs/data/models/gold_design_model.dart';
import 'package:shwe_tin/features/designs/data/models/gold_design_model_adapter.dart';
import 'package:shwe_tin/features/prices/data/models/gold_price_history_entry_model.dart';
import 'package:shwe_tin/features/prices/data/models/gold_price_history_entry_model_adapter.dart';
import 'package:shwe_tin/features/prices/data/models/gold_price_model.dart';
import 'package:shwe_tin/features/prices/data/models/gold_price_model_adapter.dart';
import 'package:shwe_tin/features/shops/data/models/gold_shop_model.dart';
import 'package:shwe_tin/features/shops/data/models/gold_shop_model_adapter.dart';
import 'package:shwe_tin/init_dependencies.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  _registerHiveAdapters();

  final pricesBox = await Hive.openBox<GoldPriceModel>(HiveBoxes.goldPrices);
  final shopsBox = await Hive.openBox<GoldShopModel>(HiveBoxes.goldShops);
  final designsBox = await Hive.openBox<GoldDesignModel>(HiveBoxes.goldDesigns);
  final historyBox = await Hive.openBox<GoldPriceHistoryEntryModel>(
    HiveBoxes.goldPriceHistory,
  );
  final settingsBox = await Hive.openBox<dynamic>(HiveBoxes.appSettings);

  await LocalDataSeeder(
    pricesBox,
    shopsBox,
    designsBox,
    historyBox,
  ).seedIfNeeded();

  await initDependencies(
    pricesBox: pricesBox,
    shopsBox: shopsBox,
    designsBox: designsBox,
    historyBox: historyBox,
    settingsBox: settingsBox,
  );

  runApp(const ShweTinApp());
}

void _registerHiveAdapters() {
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
}
