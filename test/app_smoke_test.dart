import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import 'package:shwe_tin/app/app.dart';
import 'package:shwe_tin/core/localization/language_cubit.dart';
import 'package:shwe_tin/core/seeder/local_data_seeder.dart';
import 'package:shwe_tin/core/storage/hive_boxes.dart';
import 'package:shwe_tin/features/designs/data/models/gold_design_model.dart';
import 'package:shwe_tin/features/designs/data/models/gold_design_model_adapter.dart';
import 'package:shwe_tin/features/designs/presentation/widgets/design_card.dart';
import 'package:shwe_tin/features/prices/data/models/gold_price_history_entry_model.dart';
import 'package:shwe_tin/features/prices/data/models/gold_price_history_entry_model_adapter.dart';
import 'package:shwe_tin/features/prices/data/models/gold_price_model.dart';
import 'package:shwe_tin/features/prices/data/models/gold_price_model_adapter.dart';
import 'package:shwe_tin/features/prices/presentation/widgets/home_price_skeleton.dart';
import 'package:shwe_tin/features/shops/data/models/gold_shop_model.dart';
import 'package:shwe_tin/features/shops/data/models/gold_shop_model_adapter.dart';
import 'package:shwe_tin/features/shops/presentation/widgets/shop_card.dart';
import 'package:shwe_tin/init_dependencies.dart';

void main() {
  late Directory tempDir;
  late Box<dynamic> settingsBox;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('shwe_tin_app_test');
    Hive.init(tempDir.path);

    Hive.registerAdapter(GoldPriceModelAdapter());
    Hive.registerAdapter(GoldShopModelAdapter());
    Hive.registerAdapter(GoldDesignModelAdapter());
    Hive.registerAdapter(GoldPriceHistoryEntryModelAdapter());

    final pricesBox = await Hive.openBox<GoldPriceModel>(HiveBoxes.goldPrices);
    final shopsBox = await Hive.openBox<GoldShopModel>(HiveBoxes.goldShops);
    final designsBox = await Hive.openBox<GoldDesignModel>(
      HiveBoxes.goldDesigns,
    );
    final historyBox = await Hive.openBox<GoldPriceHistoryEntryModel>(
      HiveBoxes.goldPriceHistory,
    );
    settingsBox = await Hive.openBox<dynamic>(HiveBoxes.appSettings);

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
  });

  // No Hive.close() here: this test runs inside the widget-test fake async
  // zone, where pending box I/O (e.g. the favourite write) may never complete.
  // The isolate and its temp directory are discarded when the test exits.
  tearDownAll(() {
    if (tempDir.existsSync()) {
      try {
        tempDir.deleteSync(recursive: true);
      } on FileSystemException {
        // Windows may still hold the box files; the temp folder is disposable.
      }
    }
  });

  testWidgets('seeded app renders the market overview and calculator hub', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ShweTinApp());

    // First frame paints the shimmer skeleton while Hive loads.
    expect(find.byType(HomePriceSkeleton), findsOneWidget);

    await tester.pumpAndSettle();

    expect(find.text('MARKET OVERVIEW'), findsOneWidget);
    expect(find.textContaining(r'$4,058'), findsWidgets);
    expect(find.text('Prices'), findsOneWidget);
    expect(find.byTooltip('Gold calculator'), findsOneWidget);

    // The home tab keeps a compact bridge into the calculator.
    await tester.scrollUntilVisible(
      find.textContaining('Tap Calculator for full breakdown'),
      260,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.textContaining('Tap Calculator for full breakdown'),
    );
    await tester.tap(find.textContaining('Tap Calculator for full breakdown'));
    await tester.pumpAndSettle();

    expect(find.text('Quick Unit Reference'), findsOneWidget);
    expect(find.text('1 Kyat'), findsWidgets);
    expect(find.text('1 Pe'), findsWidgets);
    expect(find.text('1 Yway'), findsWidgets);
    expect(find.text('0.5 Yway'), findsWidgets);
    // 9,300,000 / 16 pe = 581,250 MMK per pe.
    expect(find.textContaining('581,250 MMK'), findsWidgets);

    await tester.scrollUntilVisible(
      find.text('MMK → Weight'),
      280,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Live Calculator'), findsOneWidget);
    await tester.tap(find.text('MMK → Weight'));
    await tester.pumpAndSettle();

    // 500,000 MMK at 9,300,000 per kyat = 6.88 yway.
    await tester.scrollUntilVisible(
      find.text('0 ကျပ် 0 ပဲ 6.88 ရွေး').first,
      260,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('0 ကျပ် 0 ပဲ 6.88 ရွေး'), findsWidgets);

    await tester.tap(find.text('Prices'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('7-Day Gold Trend'),
      260,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('7-Day Gold Trend'), findsOneWidget);
    expect(find.text('16 Pe Yay (MMK)'), findsOneWidget);
    expect(find.text('15 Pe Yay (MMK)'), findsOneWidget);
    expect(find.text('Global (USD/oz)'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Featured Gold Designs'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Featured Gold Designs'), findsOneWidget);
    expect(find.text('View All'), findsOneWidget);

    await tester.tap(find.text('View All'));
    await tester.pumpAndSettle();

    expect(find.text('Gold Design Showcase'), findsOneWidget);

    await tester.tap(find.text('Classic Mon Necklace').first);
    await tester.pumpAndSettle();

    expect(find.text('Traditional weight'), findsOneWidget);
    expect(find.text('Estimated total price'), findsOneWidget);

    await tester.drag(find.byType(ListView).last, const Offset(0, -280));
    await tester.pumpAndSettle();
    expect(find.textContaining('1.13 kyat equivalent'), findsWidgets);

    await tester.scrollUntilVisible(
      find.text('TOTAL ESTIMATED PRICE'),
      250,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();

    expect(find.text('Base Gold Value'), findsOneWidget);
    expect(find.text('Alot Kyay Cost'), findsOneWidget);
    expect(find.text('Latt Kha Fee'), findsOneWidget);
    expect(find.textContaining('10,462,500 MMK'), findsOneWidget);
    expect(find.textContaining('12,035,625 MMK'), findsOneWidget);

    final appBarFavorite = find.descendant(
      of: find.byType(AppBar),
      matching: find.byIcon(Icons.bookmark_border_rounded),
    );
    expect(appBarFavorite, findsOneWidget);
    await tester.runAsync(() async {
      await tester.tap(appBarFavorite);
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byIcon(Icons.bookmark_rounded),
      ),
      findsOneWidget,
    );

    // Design detail -> dedicated calculator, pre-filled with this piece.
    await tester.scrollUntilVisible(
      find.text('Open in Calculator'),
      260,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open in Calculator'));
    await tester.pumpAndSettle();

    expect(find.text('Live Calculator'), findsOneWidget);
    expect(find.textContaining('12,035,625 MMK'), findsOneWidget);

    // The center-docked FAB always returns to the calculator tab.
    await tester.tap(find.text('Prices'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Gold calculator'));
    await tester.pumpAndSettle();
    expect(find.text('Gold Calculator'), findsOneWidget);

    // The AppBar language pill switches the whole shell instantly and the
    // choice is written to app_settings_box.
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('language_toggle_my')));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pumpAndSettle();

    expect(find.text('ရွှေတွက်စက်'), findsWidgets);
    expect(settingsBox.get(LanguageCubit.storageKey), 'my');

    Future<void> tapNav(String label) async {
      await tester.tap(
        find.descendant(
          of: find.byType(BottomAppBar),
          matching: find.text(label),
        ),
      );
      await tester.pumpAndSettle();
    }

    // Every main tab and both detail sheets must lay out in Myanmar script.
    await tapNav('ပင်မ (ရွှေဈေး)');
    expect(find.text('ဈေးကွက်အခြေအနေ'), findsOneWidget);

    await tapNav('ရွှေထည်ဒီဇိုင်းများ');
    expect(find.text('ရွှေထည်ဒီဇိုင်း ပြခန်း'), findsOneWidget);
    await tester.tap(find.byType(DesignCard).first);
    await tester.pumpAndSettle();
    expect(find.text('ဒီဇိုင်းအသေးစိတ်'), findsOneWidget);
    expect(find.text('ရိုးရာရွှေချိန်'), findsOneWidget);
    expect(find.text('ခန့်မှန်းစုစုပေါင်းတန်ဖိုး'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tapNav('ရန်ကုန်ရွှေဆိုင်များ');
    expect(
      find.text('အမည်၊ လမ်း သို့မဟုတ် မြို့နယ်ဖြင့် ရှာပါ။'),
      findsOneWidget,
    );
    await tester.tap(find.byType(ShopCard).first);
    await tester.pumpAndSettle();
    expect(find.text('ဆိုင်အချက်အလက်'), findsOneWidget);
    expect(find.text('လိပ်စာ'), findsOneWidget);
    expect(find.text('ဖုန်း'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tapNav('သိမ်းထားသည်များ');
    expect(find.text('သိမ်းထားသည်များ'), findsWidgets);

    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('language_toggle_en')));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pumpAndSettle();

    expect(find.text('Saved Designs'), findsWidgets);
    await tester.tap(find.byTooltip('Gold calculator'));
    await tester.pumpAndSettle();
    expect(find.text('Gold Calculator'), findsOneWidget);
    expect(settingsBox.get(LanguageCubit.storageKey), 'en');

    // The same calculator must not overflow on a 320px-wide phone in Myanmar.
    tester.view.physicalSize = const Size(320, 720);
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('language_toggle_my')));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pumpAndSettle();

    expect(find.text('ရွှေတွက်စက်'), findsWidgets);

    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('language_toggle_en')));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pumpAndSettle();
    expect(settingsBox.get(LanguageCubit.storageKey), 'en');
  });
}
