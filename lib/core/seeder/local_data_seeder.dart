import 'dart:math';

import 'package:hive/hive.dart';

import 'package:shwe_tin/core/constants/gold_constants.dart';
import 'package:shwe_tin/core/utils/myanmar_gold_calculator.dart';
import 'package:shwe_tin/features/designs/data/models/gold_design_model.dart';
import 'package:shwe_tin/features/prices/data/models/gold_price_history_entry_model.dart';
import 'package:shwe_tin/features/prices/data/models/gold_price_model.dart';
import 'package:shwe_tin/features/prices/domain/entities/gold_price_history_entry.dart';
import 'package:shwe_tin/features/shops/data/models/gold_shop_model.dart';

/// Seeds realistic reference data only when a box is empty. Runs before
/// dependency injection so every repository starts with usable local data.
class LocalDataSeeder {
  const LocalDataSeeder(
    this._pricesBox,
    this._shopsBox,
    this._designsBox,
    this._historyBox,
  );

  /// Rolling window rendered by the 7-day trend chart.
  static const int historyWindowDays = 7;

  static const String aungThamardiId = 'shop_aung_thamardi';
  static const String shweNanTawId = 'shop_shwe_nan_taw';
  static const String zweHtetId = 'shop_zwe_htet';
  static const String tateSeinId = 'shop_tate_sein';
  static const String seinMyintId = 'shop_sein_myint';
  static const String kyawWinId = 'shop_kyaw_win';

  /// Alot kyay / latt kha defaults per seeded design id. Used to upgrade
  /// records written before these fields existed without touching favourites
  /// or any other user data.
  static const Map<
    String,
    ({double kyat, double pe, double yway, double lattKhaMmk})
  >
  _pricingUpgrades = {
    'design_royal_peacock_ring': (kyat: 0, pe: 1, yway: 2, lattKhaMmk: 45000),
    'design_hmwe_pendant': (kyat: 0, pe: 1, yway: 0, lattKhaMmk: 35000),
    'design_classic_mon_necklace': (
      kyat: 0,
      pe: 2,
      yway: 4,
      lattKhaMmk: 120000,
    ),
    'design_diamond_cut_bangle': (kyat: 0, pe: 2, yway: 0, lattKhaMmk: 80000),
    'design_ruby_eye_earrings': (kyat: 0, pe: 1, yway: 0, lattKhaMmk: 40000),
    'design_serpentine_bracelet': (kyat: 0, pe: 1, yway: 4, lattKhaMmk: 75000),
    'design_padauk_bloom_ring': (kyat: 0, pe: 2, yway: 0, lattKhaMmk: 30000),
    'design_maha_bandula_chain': (kyat: 0, pe: 3, yway: 0, lattKhaMmk: 150000),
    'design_golden_lotus_pendant': (kyat: 0, pe: 1, yway: 4, lattKhaMmk: 45000),
    'design_royal_nine_gem_bangle': (
      kyat: 0,
      pe: 4,
      yway: 0,
      lattKhaMmk: 140000,
    ),
    'design_twinkle_hoop_earrings': (
      kyat: 0,
      pe: 1,
      yway: 2,
      lattKhaMmk: 25000,
    ),
    'design_heritage_link_bracelet': (
      kyat: 0,
      pe: 2,
      yway: 0,
      lattKhaMmk: 60000,
    ),
  };

  final Box<GoldPriceModel> _pricesBox;
  final Box<GoldShopModel> _shopsBox;
  final Box<GoldDesignModel> _designsBox;
  final Box<GoldPriceHistoryEntryModel> _historyBox;

  Future<void> seedIfNeeded() async {
    if (_pricesBox.isEmpty) await _seedPrices();
    if (_shopsBox.isEmpty) await _seedShops();
    if (_designsBox.isEmpty) {
      await _seedDesigns();
    } else {
      await _upgradeDesignPricing();
    }
    if (_historyBox.isEmpty) await _seedHistory();
  }

  Future<void> _seedPrices() async {
    final now = DateTime.now();
    final prices = [
      GoldPriceModel(
        id: 'price_global',
        marketType: MarketType.global,
        goldGrade: GoldGrades.twentyFourKarat,
        buyPrice: 4052,
        sellPrice: 4058,
        currency: 'USD',
        unit: 'per ounce',
        updatedAt: now,
        previousBuyPrice: 4044,
        previousSellPrice: 4051,
      ),
      GoldPriceModel(
        id: 'price_myanmar_16',
        marketType: MarketType.myanmar,
        goldGrade: GoldQuality.sixteenPeYay.label,
        buyPrice: 9250000,
        sellPrice: 9300000,
        currency: 'MMK',
        unit: 'per tical',
        updatedAt: now,
        previousBuyPrice: 9220000,
        previousSellPrice: 9270000,
      ),
      GoldPriceModel(
        id: 'price_myanmar_15',
        marketType: MarketType.myanmar,
        goldGrade: GoldQuality.fifteenPeYay.label,
        buyPrice: 8600000,
        sellPrice: 8650000,
        currency: 'MMK',
        unit: 'per tical',
        updatedAt: now,
        previousBuyPrice: 8630000,
        previousSellPrice: 8680000,
      ),
    ];

    await _pricesBox.putAll({for (final price in prices) price.id: price});
  }

  Future<void> _seedShops() async {
    final shops = [
      const GoldShopModel(
        id: aungThamardiId,
        name: 'Aung Thamardi Gold Shop',
        township: 'Pabedan',
        address: 'No. 233, Shwe Bontha Street, Pabedan Township, Yangon',
        phone: '09 2500 12345',
        openingHours: '9:00 AM – 6:00 PM',
        imageUrl: '',
      ),
      const GoldShopModel(
        id: shweNanTawId,
        name: 'Shwe Nan Taw Gold',
        township: 'Latha',
        address: 'No. 128, Maha Bandula Road, Latha Township, Yangon',
        phone: '09 4500 23456',
        openingHours: '9:30 AM – 7:00 PM',
        imageUrl: '',
      ),
      const GoldShopModel(
        id: zweHtetId,
        name: 'Zwe Htet Gold & Jewellery',
        township: 'Bahan',
        address: 'No. 45, Kaba Aye Pagoda Road, Bahan Township, Yangon',
        phone: '09 7300 34567',
        openingHours: '10:00 AM – 8:00 PM',
        imageUrl: '',
      ),
      const GoldShopModel(
        id: tateSeinId,
        name: 'Tate Sein Gold Shop',
        township: 'Kamayut',
        address: 'No. 77, Pyay Road, Kamayut Township, Yangon',
        phone: '09 5100 45678',
        openingHours: '9:00 AM – 7:30 PM',
        imageUrl: '',
      ),
      const GoldShopModel(
        id: seinMyintId,
        name: 'Sein Myint Gold',
        township: 'Ahlone',
        address: 'No. 12, Strand Road, Ahlone Township, Yangon',
        phone: '09 8600 56789',
        openingHours: '9:00 AM – 6:30 PM',
        imageUrl: '',
      ),
      const GoldShopModel(
        id: kyawWinId,
        name: 'Kyaw Win Gold',
        township: 'Mingalar Taung Nyunt',
        address:
            'No. 88, Bogyoke Aung San Road, Mingalar Taung Nyunt Township, '
            'Yangon',
        phone: '09 9700 67890',
        openingHours: '9:30 AM – 7:00 PM',
        imageUrl: '',
      ),
    ];

    await _shopsBox.putAll({for (final shop in shops) shop.id: shop});
  }

  Future<void> _seedDesigns() async {
    final designs = [
      GoldDesignModel(
        id: 'design_royal_peacock_ring',
        shopId: aungThamardiId,
        title: 'Royal Peacock Ring',
        category: GoldCategories.rings,
        goldQuality: GoldQuality.sixteenPeYay.label,
        kyat: 0,
        pe: 4,
        yway: 0,
        alotKyayKyat: 0,
        alotKyayPe: 1,
        alotKyayYway: 2,
        lattKhaMmk: 45000,
        wasteFeeNote: 'လက်ခ ၁ ပဲ ၂ ရွေး · making charge included',
        imageUrl: '',
        isFavorite: false,
      ),
      GoldDesignModel(
        id: 'design_hmwe_pendant',
        shopId: shweNanTawId,
        title: 'Hmwe Pendant',
        category: GoldCategories.pendants,
        goldQuality: GoldQuality.fifteenPeYay.label,
        kyat: 0,
        pe: 2,
        yway: 4,
        alotKyayKyat: 0,
        alotKyayPe: 1,
        alotKyayYway: 0,
        lattKhaMmk: 35000,
        wasteFeeNote: 'အလျော့တွက် ၁ ပဲ · quoted separately',
        imageUrl: '',
        isFavorite: false,
      ),
      GoldDesignModel(
        id: 'design_classic_mon_necklace',
        shopId: shweNanTawId,
        title: 'Classic Mon Necklace',
        category: GoldCategories.necklaces,
        goldQuality: GoldQuality.sixteenPeYay.label,
        kyat: 1,
        pe: 2,
        yway: 0,
        alotKyayKyat: 0,
        alotKyayPe: 2,
        alotKyayYway: 4,
        lattKhaMmk: 120000,
        wasteFeeNote: 'လက်ခ ၂ ပဲ ၄ ရွေး · traditional link work',
        imageUrl: '',
        isFavorite: false,
      ),
      GoldDesignModel(
        id: 'design_diamond_cut_bangle',
        shopId: zweHtetId,
        title: 'Diamond-Cut Bangle',
        category: GoldCategories.bangles,
        goldQuality: GoldQuality.sixteenPeYay.label,
        kyat: 0,
        pe: 8,
        yway: 0,
        alotKyayKyat: 0,
        alotKyayPe: 2,
        alotKyayYway: 0,
        lattKhaMmk: 80000,
        wasteFeeNote: 'အလျော့တွက် ၂ ပဲ · stone setting extra',
        imageUrl: '',
        isFavorite: false,
      ),
      GoldDesignModel(
        id: 'design_ruby_eye_earrings',
        shopId: aungThamardiId,
        title: 'Ruby Eye Earrings',
        category: GoldCategories.earrings,
        goldQuality: GoldQuality.fifteenPeYay.label,
        kyat: 0,
        pe: 1,
        yway: 4,
        alotKyayKyat: 0,
        alotKyayPe: 1,
        alotKyayYway: 0,
        lattKhaMmk: 40000,
        wasteFeeNote: 'လက်ခ ၁ ပဲ · ruby stones not included',
        imageUrl: '',
        isFavorite: false,
      ),
      GoldDesignModel(
        id: 'design_serpentine_bracelet',
        shopId: zweHtetId,
        title: 'Serpentine Bracelet',
        category: GoldCategories.bracelets,
        goldQuality: GoldQuality.sixteenPeYay.label,
        kyat: 0,
        pe: 5,
        yway: 2,
        alotKyayKyat: 0,
        alotKyayPe: 1,
        alotKyayYway: 4,
        lattKhaMmk: 75000,
        wasteFeeNote: 'အလျော့တွက် ၁ ပဲ ၄ ရွေး · hand-finished',
        imageUrl: '',
        isFavorite: false,
      ),
      GoldDesignModel(
        id: 'design_padauk_bloom_ring',
        shopId: tateSeinId,
        title: 'Padauk Bloom Ring',
        category: GoldCategories.rings,
        goldQuality: GoldQuality.fifteenPeYay.label,
        kyat: 0,
        pe: 3,
        yway: 0,
        alotKyayKyat: 0,
        alotKyayPe: 2,
        alotKyayYway: 0,
        lattKhaMmk: 30000,
        wasteFeeNote: 'လက်ခ ၂ ပဲ · floral engraving included',
        imageUrl: '',
        isFavorite: false,
      ),
      GoldDesignModel(
        id: 'design_maha_bandula_chain',
        shopId: shweNanTawId,
        title: 'Maha Bandula Chain',
        category: GoldCategories.necklaces,
        goldQuality: GoldQuality.sixteenPeYay.label,
        kyat: 1,
        pe: 4,
        yway: 0,
        alotKyayKyat: 0,
        alotKyayPe: 3,
        alotKyayYway: 0,
        lattKhaMmk: 150000,
        wasteFeeNote: 'အလျော့တွက် ၃ ပဲ · premium chain work',
        imageUrl: '',
        isFavorite: false,
      ),
      GoldDesignModel(
        id: 'design_golden_lotus_pendant',
        shopId: seinMyintId,
        title: 'Golden Lotus Pendant',
        category: GoldCategories.pendants,
        goldQuality: GoldQuality.sixteenPeYay.label,
        kyat: 0,
        pe: 2,
        yway: 0,
        alotKyayKyat: 0,
        alotKyayPe: 1,
        alotKyayYway: 4,
        lattKhaMmk: 45000,
        wasteFeeNote: 'လက်ခ ၁ ပဲ ၄ ရွေး · laser-cut detail',
        imageUrl: '',
        isFavorite: false,
      ),
      GoldDesignModel(
        id: 'design_royal_nine_gem_bangle',
        shopId: aungThamardiId,
        title: 'Royal Nine-Gem Bangle',
        category: GoldCategories.bangles,
        goldQuality: GoldQuality.fifteenPeYay.label,
        kyat: 0,
        pe: 6,
        yway: 4,
        alotKyayKyat: 0,
        alotKyayPe: 4,
        alotKyayYway: 0,
        lattKhaMmk: 140000,
        wasteFeeNote: 'အလျော့တွက် ၄ ပဲ · nine-gem setting extra',
        imageUrl: '',
        isFavorite: false,
      ),
      GoldDesignModel(
        id: 'design_twinkle_hoop_earrings',
        shopId: tateSeinId,
        title: 'Twinkle Hoop Earrings',
        category: GoldCategories.earrings,
        goldQuality: GoldQuality.sixteenPeYay.label,
        kyat: 0,
        pe: 1,
        yway: 0,
        alotKyayKyat: 0,
        alotKyayPe: 1,
        alotKyayYway: 2,
        lattKhaMmk: 25000,
        wasteFeeNote: 'လက်ခ ၁ ပဲ ၂ ရွေး · pair price',
        imageUrl: '',
        isFavorite: false,
      ),
      GoldDesignModel(
        id: 'design_heritage_link_bracelet',
        shopId: kyawWinId,
        title: 'Heritage Link Bracelet',
        category: GoldCategories.bracelets,
        goldQuality: GoldQuality.fifteenPeYay.label,
        kyat: 0,
        pe: 4,
        yway: 4,
        alotKyayKyat: 0,
        alotKyayPe: 2,
        alotKyayYway: 0,
        lattKhaMmk: 60000,
        wasteFeeNote: 'အလျော့တွက် ၂ ပဲ · heritage clasp',
        imageUrl: '',
        isFavorite: false,
      ),
    ];

    await _designsBox.putAll({for (final design in designs) design.id: design});
  }

  /// Builds the initial 7-day window ending today.
  ///
  /// Values walk backwards from the live rates so the newest point always
  /// lines up with the ticker cards, avoiding a false spike on first launch.
  Future<void> _seedHistory() async {
    final global = _findLive(MarketType.global, GoldGrades.twentyFourKarat);
    final sixteen = _findLive(
      MarketType.myanmar,
      GoldQuality.sixteenPeYay.label,
    );
    if (global == null || sixteen == null) return;

    final fifteen = _findLive(
      MarketType.myanmar,
      GoldQuality.fifteenPeYay.label,
    );

    final today = GoldPriceHistoryEntry.dateOnly(DateTime.now());
    final random = Random(today.year * 10000 + today.month * 100 + today.day);

    final globalSeries = _buildSeries(
      latest: global.sellPrice,
      volatility: 0.004,
      step: 0.5,
      random: random,
    );
    final sixteenSeries = _buildSeries(
      latest: sixteen.sellPrice,
      volatility: 0.006,
      step: 1000,
      random: random,
    );
    final fifteenSeries = _buildSeries(
      latest: fifteen?.sellPrice ?? sixteen.sellPrice * 15 / 16,
      volatility: 0.006,
      step: 1000,
      random: random,
    );

    final entries = <GoldPriceHistoryEntryModel>[
      for (var i = 0; i < historyWindowDays; i++)
        GoldPriceHistoryEntryModel(
          id: GoldPriceHistoryEntry.idForDate(
            today.subtract(Duration(days: historyWindowDays - 1 - i)),
          ),
          date: today.subtract(Duration(days: historyWindowDays - 1 - i)),
          globalUsdPerOunce: globalSeries[i],
          myanmar16PeYayMmk: sixteenSeries[i],
          myanmar15PeYayMmk: fifteenSeries[i],
        ),
    ];

    await _historyBox.putAll({for (final entry in entries) entry.id: entry});
  }

  /// Walks a small random delta backwards from [latest]; index 0 is the oldest.
  List<double> _buildSeries({
    required double latest,
    required double volatility,
    required double step,
    required Random random,
  }) {
    final values = List<double>.filled(historyWindowDays, latest);
    var value = latest;
    for (var i = historyWindowDays - 2; i >= 0; i--) {
      final delta = latest * (random.nextDouble() * 2 - 1) * volatility;
      value = _roundTo(max(step, value - delta), step);
      values[i] = value;
    }
    return values;
  }

  GoldPriceModel? _findLive(String marketType, String goldGrade) {
    for (final price in _pricesBox.values) {
      if (price.marketType == marketType && price.goldGrade == goldGrade) {
        return price;
      }
    }
    return null;
  }

  double _roundTo(double value, double step) => (value / step).round() * step;

  Future<void> _upgradeDesignPricing() async {
    final updates = <String, GoldDesignModel>{};

    for (final design in _designsBox.values) {
      final defaults = _pricingUpgrades[design.id];
      if (defaults == null) continue;

      final hasPricing =
          design.lattKhaMmk > 0 ||
          design.alotKyayKyat > 0 ||
          design.alotKyayPe > 0 ||
          design.alotKyayYway > 0;
      if (hasPricing) continue;

      updates[design.id] = design.copyWith(
        alotKyayKyat: defaults.kyat,
        alotKyayPe: defaults.pe,
        alotKyayYway: defaults.yway,
        lattKhaMmk: defaults.lattKhaMmk,
      );
    }

    if (updates.isNotEmpty) {
      await _designsBox.putAll(updates);
    }
  }
}
