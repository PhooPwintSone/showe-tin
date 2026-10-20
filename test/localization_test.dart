import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import 'package:shwe_tin/core/localization/app_language.dart';
import 'package:shwe_tin/core/localization/app_strings.dart';
import 'package:shwe_tin/core/localization/language_cubit.dart';
import 'package:shwe_tin/core/utils/app_formatters.dart';
import 'package:shwe_tin/core/utils/gold_calculator.dart';
import 'package:shwe_tin/features/designs/domain/entities/gold_design.dart';
import 'package:shwe_tin/features/shops/domain/entities/gold_shop.dart';

void main() {
  group('AppStrings', () {
    const en = AppStrings(AppLanguage.en);
    const my = AppStrings(AppLanguage.my);

    test('translates every required tab', () {
      expect(my.tabPrices, 'ပင်မ (ရွှေဈေး)');
      expect(my.tabDesigns, 'ရွှေထည်ဒီဇိုင်းများ');
      expect(my.tabCalculator, 'ရွှေတွက်စက်');
      expect(my.tabShops, 'ရန်ကုန်ရွှေဆိုင်များ');
      expect(my.tabSaved, 'သိမ်းထားသည်များ');
    });

    test('translates the required gold terms', () {
      expect(my.globalGoldPrice, 'ကမ္ဘာ့ရွှေဈေး (USD/oz)');
      expect(my.myanmarGoldPrice, 'မြန်မာ့ရွှေဈေး (ကျပ်သား)');
      expect(my.sixteenPeYay, '၁၆ ပဲရည် (အခေါက်ရွှေ)');
      expect(my.fifteenPeYay, '၁၅ ပဲရည်');
      expect(my.buy, 'အဝယ်');
      expect(my.sell, 'အရောင်း');
      expect(my.lastUpdated, 'နောက်ဆုံးရချိန်');
      expect(my.sevenDayGoldTrend, '၇ ရက်အတွင်း ရွှေဈေးအတက်အကျ');
    });

    test('translates units, categories, and townships', () {
      expect(my.oneKyat, '၁ ကျပ်သား');
      expect(my.onePe, '၁ ပဲဖိုး');
      expect(my.oneYway, '၁ ရွေးဖိုး');
      expect(my.halfYway, 'တစ်ခြမ်း (၀.၅ ရွေး)');
      expect(my.alotKyay, 'အလျော့တွက်');
      expect(my.lattKha, 'လက်ခ');
      expect(my.baseGold, 'ရွှေဖိုးသီးသန့်');
      expect(my.totalEstimatedPrice, 'စုစုပေါင်း ခန့်မှန်းတန်ဖိုး');
      expect(my.weightToMmk, 'ရွှေချိန်မှ ငွေတွက်ရန်');
      expect(my.mmkToWeight, 'ငွေပမာဏမှ ရွှေချိန်တွက်ရန်');
      expect(my.category('Rings'), 'လက်စွပ်');
      expect(my.category('Necklaces'), 'ဆွဲကြိုး');
      expect(my.category('Bracelets'), 'ဟန်းချိန်း');
      expect(my.category('Bangles'), 'လက်ကောက်');
      expect(my.category('Earrings'), 'နားကပ်');
      expect(my.category('Pendants'), 'ဆွဲသီး');
      expect(my.township('Pabedan'), 'ပန်းဘဲတန်း');
      expect(my.township('Latha'), 'လသာ');
      expect(my.township('Bahan'), 'ဗဟန်း');
      expect(my.township('Kamayut'), 'ကမာရွတ်');
    });

    test('keeps English untouched', () {
      expect(en.tabPrices, 'Prices');
      expect(en.category('Rings'), 'Rings');
      expect(en.qualityLabel('16 Pe Yay'), '16 Pe Yay');
      expect(en.township('Pabedan'), 'Pabedan');
    });
  });

  group('Myanmar digits', () {
    test('converts ASCII digits but leaves separators alone', () {
      expect(AppFormatters.toMyanmarDigits('0123456789'), '၀၁၂၃၄၅၆၇၈၉');
      expect(AppFormatters.toMyanmarDigits('1.25'), '၁.၂၅');
      expect(AppFormatters.toMyanmarDigits('12,500 MMK'), '၁၂,၅၀၀ MMK');
    });

    test('localizes weight labels without changing MMK amounts', () {
      final design = _design(kyat: 1, pe: 2, yway: 4);
      expect(GoldCalculator.weightLabel(design), '1 Kyat · 2 Pe · 4 Yway');
      expect(
        GoldCalculator.weightLabel(design, myanmar: true),
        '၁ ကျပ် · ၂ ပဲ · ၄ ရွေး',
      );
      expect(AppFormatters.mmk(9300000), '9,300,000 MMK');
    });
  });

  group('Bilingual entities', () {
    test('shop falls back to English and prefers Myanmar', () {
      const shop = GoldShop(
        id: 'shop',
        name: 'Aung Thamardi Gold Shop',
        nameMy: 'အောင်သမာဓိ ရွှေဆိုင်',
        township: 'Pabedan',
        townshipMy: 'ပန်းဘဲတန်း',
        address: 'No. 233, Shwe Bontha Street',
        addressMy: 'အမှတ် ၂၃၃၊ ရွှေဘုံသာလမ်း',
        phone: '09 2500 12345',
        openingHours: 'Mon–Sat · 9:00 AM – 6:00 PM',
        imageUrl: '',
      );

      expect(shop.localizedName(AppLanguage.en), 'Aung Thamardi Gold Shop');
      expect(shop.localizedName(AppLanguage.my), 'အောင်သမာဓိ ရွှေဆိုင်');
      expect(shop.localizedTownship(AppLanguage.my), 'ပန်းဘဲတန်း');
      expect(shop.localizedAddress(AppLanguage.my), 'အမှတ် ၂၃၃၊ ရွှေဘုံသာလမ်း');
    });

    test('design falls back to English when Myanmar is missing', () {
      final design = _design(kyat: 1, title: 'Royal Peacock Ring');
      expect(design.localizedName(AppLanguage.my), 'Royal Peacock Ring');

      final bilingual = design.copyWith(titleMy: 'တော်ဝင်ဒေါင်းလက်စွပ်');
      expect(bilingual.localizedName(AppLanguage.my), 'တော်ဝင်ဒေါင်းလက်စွပ်');
      expect(bilingual.localizedName(AppLanguage.en), 'Royal Peacock Ring');
    });
  });

  group('LanguageCubit', () {
    late Directory tempDir;
    late Box<dynamic> box;

    setUpAll(() async {
      tempDir = await Directory.systemTemp.createTemp('shwe_tin_lang_test');
      Hive.init(tempDir.path);
      box = await Hive.openBox<dynamic>('language_test_box');
    });

    tearDownAll(() async {
      await Hive.close();
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    test('defaults to English when nothing is saved', () {
      final cubit = LanguageCubit();
      expect(cubit.state, AppLanguage.en);
      expect(cubit.locale, const Locale('en'));
      cubit.close();
    });

    test('persists the chosen language and restores it', () async {
      final cubit = LanguageCubit(box);
      expect(cubit.state, AppLanguage.en);

      cubit.setLanguage(AppLanguage.my);
      await box.flush();
      expect(box.get(LanguageCubit.storageKey), 'my');
      expect(cubit.locale, const Locale('my'));

      final restored = LanguageCubit(box);
      expect(restored.state, AppLanguage.my);

      restored.toggle();
      await box.flush();
      expect(restored.state, AppLanguage.en);
      expect(box.get(LanguageCubit.storageKey), 'en');

      cubit.close();
      restored.close();
    });
  });
}

GoldDesign _design({
  double kyat = 1,
  double pe = 0,
  double yway = 0,
  String title = 'Test Design',
}) {
  return GoldDesign(
    id: 'design_test',
    shopId: 'shop_test',
    title: title,
    category: 'Rings',
    goldQuality: '16 Pe Yay',
    kyat: kyat,
    pe: pe,
    yway: yway,
    alotKyayKyat: 0,
    alotKyayPe: 0,
    alotKyayYway: 0,
    lattKhaMmk: 0,
    wasteFeeNote: 'Making charge included',
    imageUrl: '',
    isFavorite: false,
  );
}
