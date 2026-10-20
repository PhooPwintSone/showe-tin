import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:shwe_tin/core/localization/app_language.dart';
import 'package:shwe_tin/core/localization/language_cubit.dart';

/// Zero-dependency English / Myanmar dictionary.
///
/// Widgets read it through `context.tr`, which also subscribes them to
/// [LanguageCubit] so switching languages rebuilds the visible screen without
/// an app restart.
class AppStrings {
  const AppStrings(this.language);

  final AppLanguage language;

  bool get isMyanmar => language.isMyanmar;

  String _t(String en, String my) => isMyanmar ? my : en;

  // ---------------------------------------------------------------------------
  // Shell / navigation
  // ---------------------------------------------------------------------------

  String get tabPrices => _t('Prices', 'ပင်မ (ရွှေဈေး)');
  String get tabDesigns => _t('Designs', 'ရွှေထည်ဒီဇိုင်းများ');
  String get tabCalculator => _t('Calculator', 'ရွှေတွက်စက်');
  String get tabShops => _t('Shops', 'ရန်ကုန်ရွှေဆိုင်များ');
  String get tabSaved => _t('Saved', 'သိမ်းထားသည်များ');

  String get titlePrices => _t('Prices & Home', 'ပင်မ (ရွှေဈေး)');
  String get titleDesigns => _t('Design Showcase', 'ရွှေထည်ဒီဇိုင်းများ');
  String get titleCalculator => _t('Gold Calculator', 'ရွှေတွက်စက်');
  String get titleShops => _t('Yangon Shops', 'ရန်ကုန်ရွှေဆိုင်များ');
  String get titleSaved => _t('Saved Designs', 'သိမ်းထားသည်များ');

  String get switchToLightMode =>
      _t('Switch to light mode', 'အလင်းအရောင်သို့ ပြောင်းရန်');
  String get switchToDarkMode =>
      _t('Switch to dark mode', 'အမှောင်အရောင်သို့ ပြောင်းရန်');
  String get goldCalculatorTooltip => _t('Gold calculator', 'ရွှေတွက်စက်');

  // ---------------------------------------------------------------------------
  // Shared actions / states
  // ---------------------------------------------------------------------------

  String get tryAgain => _t('Try again', 'ထပ်ကြိုးစားပါ');
  String get refreshPrices => _t('Refresh prices', 'ရွှေဈေးများ ပြန်လည်ရယူရန်');

  // ---------------------------------------------------------------------------
  // Gold terminology
  // ---------------------------------------------------------------------------

  String get globalGoldPrice =>
      _t('Global Gold Price', 'ကမ္ဘာ့ရွှေဈေး (USD/oz)');
  String get myanmarGoldPrice =>
      _t('Myanmar Gold Price', 'မြန်မာ့ရွှေဈေး (ကျပ်သား)');
  String get sixteenPeYay => _t('16 Pe Yay', '၁၆ ပဲရည် (အခေါက်ရွှေ)');
  String get fifteenPeYay => _t('15 Pe Yay', '၁၅ ပဲရည်');
  String get buy => _t('Buy', 'အဝယ်');
  String get sell => _t('Sell', 'အရောင်း');
  String get lastUpdated => _t('Last Updated', 'နောက်ဆုံးရချိန်');
  String get sevenDayGoldTrend =>
      _t('7-Day Gold Trend', '၇ ရက်အတွင်း ရွှေဈေးအတက်အကျ');

  String qualityLabel(String label) {
    return switch (label) {
      '16 Pe Yay' => sixteenPeYay,
      '15 Pe Yay' => fifteenPeYay,
      _ => label,
    };
  }

  String goldGrade(String grade) {
    if (!isMyanmar) return grade;
    return switch (grade) {
      '24K' => '၂၄ ကရက်',
      _ => qualityLabel(grade),
    };
  }

  String unitLabel(String unit) {
    return switch (unit) {
      'per ounce' => _t('per ounce', 'USD/oz'),
      'per tical' => _t('per tical', 'ကျပ်သား'),
      'per gram' => _t('per gram', 'ဂရမ်'),
      _ => unit,
    };
  }

  // ---------------------------------------------------------------------------
  // Units / calculator
  // ---------------------------------------------------------------------------

  String get kyat => _t('Kyat', 'ကျပ်');
  String get pe => _t('Pe', 'ပဲ');
  String get yway => _t('Yway', 'ရွေး');

  String get oneKyat => _t('1 Kyat', '၁ ကျပ်သား');
  String get onePe => _t('1 Pe', '၁ ပဲဖိုး');
  String get oneYway => _t('1 Yway', '၁ ရွေးဖိုး');
  String get halfYway => _t('0.5 Yway', 'တစ်ခြမ်း (၀.၅ ရွေး)');

  String get alotKyay => _t('Alot Kyay', 'အလျော့တွက်');
  String get lattKha => _t('Latt Kha', 'လက်ခ');
  String get baseGold => _t('Base Gold', 'ရွှေဖိုးသီးသန့်');
  String get totalEstimatedPrice =>
      _t('Total Estimated Price', 'စုစုပေါင်း ခန့်မှန်းတန်ဖိုး');
  String get weightToMmk => _t('Weight to MMK', 'ရွှေချိန်မှ ငွေတွက်ရန်');
  String get mmkToWeight => _t('MMK to Weight', 'ငွေပမာဏမှ ရွှေချိန်တွက်ရန်');

  // ---------------------------------------------------------------------------
  // Categories
  // ---------------------------------------------------------------------------

  String get all => _t('All', 'အားလုံး');
  String get rings => _t('Rings', 'လက်စွပ်');
  String get necklaces => _t('Necklaces', 'ဆွဲကြိုး');
  String get bracelets => _t('Bracelets', 'ဟန်းချိန်း');
  String get bangles => _t('Bangles', 'လက်ကောက်');
  String get earrings => _t('Earrings', 'နားကပ်');
  String get pendants => _t('Pendants', 'ဆွဲသီး');

  String category(String key) {
    return switch (key) {
      'All' => all,
      'Rings' => rings,
      'Necklaces' => necklaces,
      'Bracelets' => bracelets,
      'Bangles' => bangles,
      'Earrings' => earrings,
      'Pendants' => pendants,
      _ => key,
    };
  }

  // ---------------------------------------------------------------------------
  // Townships
  // ---------------------------------------------------------------------------

  String township(String english) {
    if (!isMyanmar) return english;
    return switch (english) {
      'Pabedan' => 'ပန်းဘဲတန်း',
      'Latha' => 'လသာ',
      'Bahan' => 'ဗဟန်း',
      'Kamayut' => 'ကမာရွတ်',
      'Ahlone' => 'အလုံ',
      'Mingalar Taung Nyunt' => 'မင်္ဂလာတောင်ညွန့်',
      _ => english,
    };
  }

  String townshipLabel(String english) {
    final localized = township(english);
    return isMyanmar ? '$localized မြို့နယ်' : '$localized Township';
  }

  // ---------------------------------------------------------------------------
  // Prices dashboard
  // ---------------------------------------------------------------------------

  String get marketOverview => _t('MARKET OVERVIEW', 'ဈေးကွက်အခြေအနေ');
  String get offlineReady => _t('Offline-ready', 'အော့ဖ်လိုင်းအသင့်');
  String get notYetUpdated => _t('Not yet updated', 'မရရှိသေးပါ');
  String get refreshPricesTooltip =>
      _t('Refresh prices', 'ရွှေဈေးများ ပြန်လည်ရယူရန်');
  String get yangonMarketRates => _t(
    'Yangon market rates per tical (kyat thar)',
    'ရန်ကုန်ဈေးကွက် ကျပ်သားဈေးနှုန်း',
  );
  String get mmk => 'MMK';

  String get pricesUnavailable =>
      _t('Prices unavailable', 'ရွှေဈေးများ မရရှိပါ');
  String get pricesUnavailableMessage => _t(
    'The local price cache could not be read. Please try again.',
    'ဒေသတွင်း ရွှေဈေးမှတ်တမ်းကို ဖတ်၍မရပါ။ ထပ်မံကြိုးစားပါ။',
  );

  String get calculatorLivePrompt => _t(
    'Tap Calculator for live unit rates',
    'ယူနစ်အလိုက် လက်ရှိဈေးနှုန်းများအတွက် တွက်စက်ကို နှိပ်ပါ',
  );
  String get oneYwayEquals => isMyanmar ? '၁ ရွေး = ' : '1 Yway = ';
  String get calculatorBreakdownPrompt => _t(
    '  ·  Tap Calculator for full breakdown',
    '  ·  အသေးစိတ်တွက်ချက်ရန် တွက်စက်ကို နှိပ်ပါ',
  );

  String get featuredGoldDesigns =>
      _t('Featured Gold Designs', 'ရွှေထည် အထူးဒီဇိုင်းများ');
  String get handPickedYangon => _t(
    'Hand-picked Yangon craftsmanship',
    'ရန်ကုန်လက်ရာမြောက် ရွေးချယ်ထားသော',
  );
  String get viewAll => _t('View All', 'အားလုံးကြည့်ရန်');

  String get referenceDisclaimer => _t(
    'Reference rates only. Local shop quotes may vary with weight, '
        'craftsmanship, and stone setting.',
    'ကိုးကားဈေးနှုန်းများသာဖြစ်သည်။ ဆိုင်အလိုက် အလေးချိန်၊ လက်ရာနှင့် '
        'ကျောက်မျက်ထည့်သွင်းမှုအပေါ် မူတည်၍ ကွာခြားနိုင်သည်။',
  );

  String get updatedJustNow =>
      _t('Gold prices updated • Just now', 'ရွှေဈေးများ ပြင်ဆင်ပြီး • ယခုပင်');
  String get couldNotUpdatePrices =>
      _t('Could not update gold prices', 'ရွှေဈေးများ မပြင်ဆင်နိုင်ပါ');

  // ---------------------------------------------------------------------------
  // Trend chart
  // ---------------------------------------------------------------------------

  String get waitingForHistory =>
      _t('Waiting for local history', 'ဒေသတွင်း မှတ်တမ်းကို စောင့်နေသည်');
  String dailyCloseSessions(int sessions) =>
      _t('Daily close · $sessions sessions', 'နေ့စဉ်ပိတ်ဈေး · $sessions ကြိမ်');
  String get seriesSixteen => _t('16 Pe Yay (MMK)', '၁၆ ပဲရည် (ကျပ်)');
  String get seriesFifteen => _t('15 Pe Yay (MMK)', '၁၅ ပဲရည် (ကျပ်)');
  String get seriesGlobal => _t('Global (USD/oz)', 'ကမ္ဘာ့ဈေး (USD/oz)');
  String get notEnoughHistory =>
      _t('Not enough history yet', 'မှတ်တမ်း မလုံလောက်သေးပါ');
  String get refreshForTrend => _t(
    'Refresh the local rates to build the 7-day trend.',
    '၇ ရက်အတွင်း ဈေးနှုန်းလမ်းကြောင်းအတွက် ဒေသတွင်းဈေးနှုန်းများကို '
        'ပြန်လည်ရယူပါ။',
  );

  // ---------------------------------------------------------------------------
  // Calculator screen
  // ---------------------------------------------------------------------------

  String get liveRateUnavailable =>
      _t('Live rate unavailable', 'လက်ရှိဈေးနှုန်း မရရှိပါ');
  String get liveRateMissingMessage => _t(
    'The 16 Pe Yay rate is missing from the local cache. Refresh the market '
        'overview to unlock the calculator.',
    'ဒေသတွင်းမှတ်တမ်းတွင် ၁၆ ပဲရည်ဈေး မရှိပါ။ တွက်စက်အသုံးပြုရန် '
        'ဈေးကွက်အခြေအနေကို ပြန်လည်ရယူပါ။',
  );
  String get quickUnitReference =>
      _t('Quick Unit Reference', 'ယူနစ်အလိုက် ဈေးနှုန်းများ');
  String get liveMmkPerUnit => _t(
    'Live MMK per weight unit · tap to prefill',
    'ယူနစ်အလိုက် လက်ရှိ ကျပ်ဈေးနှုန်း · နှိပ်၍ ဖြည့်ပါ',
  );
  String liveRateHeading(String quality) => isMyanmar
      ? 'လက်ရှိ $quality ဈေးနှုန်း'
      : 'LIVE ${quality.toUpperCase()} RATE';
  String perTicalQuality(String quality) =>
      _t('per tical · $quality', 'ကျပ်သားတစ်လုံးဈေး · $quality');
  String get ywayYangon => _t('128 Yway (Yangon)', '၁၂၈ ရွေး (ရန်ကုန်)');
  String get ywayUpper =>
      _t('120 Yway (Upper Myanmar)', '၁၂၀ ရွေး (အထက်မြန်မာ)');
  String get calculatorFooter => _t(
    'Reference rates only. Alot kyay and latt kha vary by shop. All '
        'calculations run offline against the local Hive rate.',
    'ကိုးကားဈေးနှုန်းများသာဖြစ်သည်။ အလျော့တွက်နှင့် လက်ခသည် ဆိုင်အလိုက် '
        'ကွာခြားသည်။ တွက်ချက်မှုအားလုံး ဒေသတွင်း Hive ဈေးနှုန်းဖြင့် '
        'အော့ဖ်လိုင်းလုပ်ဆောင်သည်။',
  );

  // ---------------------------------------------------------------------------
  // Calculator card
  // ---------------------------------------------------------------------------

  String get liveCalculator => _t('Live Calculator', 'ရွှေတွက်စက်');
  String get calculatorSubtitle =>
      _t('Weight · MMK breakdown', 'ရွှေချိန် · ငွေတွက်ချက်');
  String get reset => _t('Reset', 'ပြန်လည်သတ်မှတ်');
  String get weightToMmkSegment => _t('Weight → MMK', 'ရွှေချိန်မှ ငွေတွက်ရန်');
  String get mmkToWeightSegment =>
      _t('MMK → Weight', 'ငွေပမာဏမှ ရွှေချိန်တွက်ရန်');
  String get weightToMmkHint => _t(
    'Enter weight, see the MMK receipt',
    'ရွှေချိန်ထည့်ပြီး ကျပ်ငွေပြေစာကို ကြည့်ပါ',
  );
  String get mmkToWeightHint => _t(
    'Enter a budget, see the weight',
    'ငွေပမာဏထည့်ပြီး ရွှေချိန်ကို ကြည့်ပါ',
  );
  String get quickPresets => _t('QUICK PRESETS', 'အမြန်ရွေးချယ်မှုများ');
  String get itemWeight => _t('ITEM WEIGHT', 'ရွှေချိန်');
  String get alotKyayTitle => _t('ALOT KYAY', 'အလျော့တွက်');
  String get lattKhaTitle => _t('LATT KHA (SMITHING FEE)', 'လက်ခ (ပန်းထိမ်ခ)');
  String get addAlotKyay => _t('Add alot kyay', 'အလျော့တွက် ထည့်ရန်');
  String get addAlotKyayHint => _t(
    'Wastage added to the gold value',
    'ရွှေတန်ဖိုးအပေါ် ထည့်သွင်းသည့် အလျော့တွက်',
  );
  String get budget => _t('Budget', 'ငွေပမာဏ');
  String get liveReceipt => _t('LIVE RECEIPT', 'လက်ရှိ ငွေတွက်ချက်');
  String get budgetReceipt => _t('BUDGET RECEIPT', 'ငွေပမာဏ ငွေတွက်ချက်');
  String get tipPrefill => _t(
    'Tip: tap a unit card above to prefill a weight.',
    'အကြံပြုချက် - အပေါ်ရှိ ယူနစ်ကတ်ကို နှိပ်၍ ရွှေချိန်ဖြည့်ပါ။',
  );
  String get baseGoldCost => _t('Base Gold Cost', 'ရွှေဖိုးတန်ဖိုး');
  String get alotKyayCost => _t('Alot Kyay Cost', 'အလျော့တွက်တန်ဖိုး');
  String get lattKhaFee => _t('Latt Kha Fee', 'လက်ခ');
  String get grandTotal => _t('GRAND TOTAL', 'စုစုပေါင်း');
  String get notIncluded => _t('Not included', 'မပါဝင်ပါ');
  String get wastage => _t('wastage', 'အလျော့တွက်');
  String get flatCraftsmanship => _t('Flat craftsmanship fee', 'ပန်းထိမ်လက်ခ');
  String get derivedFifteenFootnote => _t(
    '15 Pe Yay rate derived from 16 Pe Yay at 15/16.',
    '၁၅ ပဲရည်ဈေးကို ၁၆ ပဲရည်ဈေး၏ ၁၅/၁၆ ဖြင့် တွက်ချက်ထားသည်။',
  );
  String roundedAt(String rate) => _t(
    'Rounded to whole MMK at $rate per tical.',
    'ကျပ်သားတစ်လုံး $rate နှုန်းဖြင့် ကျပ်ငွေအပြည့်သို့ ပတ်ထားသည်။',
  );
  String get budgetBelowFees => _t(
    'The budget is below the alot kyay + latt kha total.',
    'ငွေပမာဏသည် အလျော့တွက်နှင့် လက်ခစုစုပေါင်းထက် နည်းနေသည်။',
  );
  String get budgetMinusFees => _t(
    'Budget minus alot kyay and latt kha, converted at the local rate.',
    'ငွေပမာဏမှ အလျော့တွက်နှင့် လက်ခကို နုတ်ပြီး ဒေသတွင်းဈေးဖြင့် '
        'ပြောင်းလဲတွက်ချက်ထားသည်။',
  );
  String get equivalentGold => _t('EQUIVALENT GOLD', 'ရရှိမည့်ရွှေချိန်');
  String atPerTical(String rate) =>
      _t('at $rate per tical', 'ကျပ်သားတစ်လုံး $rate နှုန်းဖြင့်');

  // ---------------------------------------------------------------------------
  // Designs
  // ---------------------------------------------------------------------------

  String get showcaseUnavailable =>
      _t('Showcase unavailable', 'ပြခန်း မရရှိပါ');
  String get showcaseUnavailableMessage => _t(
    'The local design catalogue could not be read.',
    'ဒေသတွင်း ဒီဇိုင်းကတ်တလောက်ကို ဖတ်၍မရပါ။',
  );
  String get goldDesignShowcase =>
      _t('Gold Design Showcase', 'ရွှေထည်ဒီဇိုင်း ပြခန်း');
  String craftedInYangon(int count) =>
      _t('Crafted in Yangon · $count pieces', 'ရန်ကုန်လက်ရာ · $count ခု');
  String get catalogue => _t('CATALOGUE', 'ကတ်တလောက်');
  String get noDesignsInCategory =>
      _t('No designs in this category', 'ဤအမျိုးအစားတွင် ဒီဇိုင်းများ မရှိပါ');
  String get noDesignsMessage => _t(
    'Try another category to explore the Yangon collection.',
    'ရန်ကုန်စုစည်းမှုကို ကြည့်ရန် အခြားအမျိုးအစားကို ရွေးပါ။',
  );
  String get showAllDesigns => _t('Show all designs', 'ဒီဇိုင်းအားလုံး ပြရန်');
  String get fallbackShopName => _t('Yangon Gold Shop', 'ရန်ကုန်ရွှေဆိုင်');
  String get saveDesign => _t('Save design', 'ဒီဇိုင်းသိမ်းရန်');
  String get removeFromSaved =>
      _t('Remove from saved', 'သိမ်းထားမှ ဖယ်ရှားရန်');

  String get savedDesigns => _t('Saved Designs', 'သိမ်းထားသည်များ');
  String get privateCollection => _t(
    'Your private collection lives here',
    'သင့်ကိုယ်ပိုင် စုစည်းမှု ဤနေရာတွင်',
  );
  String savedPieces(int count) => _t(
    '$count saved ${count == 1 ? 'piece' : 'pieces'}',
    'သိမ်းထားသည် $count ခု',
  );
  String get noSavedDesigns =>
      _t('No saved designs yet', 'သိမ်းထားသည့် ဒီဇိုင်း မရှိသေးပါ');
  String get noSavedMessage => _t(
    'Tap the bookmark on any design to keep it here. Saved pieces persist '
        'offline in Hive.',
    'မည်သည့်ဒီဇိုင်းတွင်မဆို bookmark ကို နှိပ်ပြီး ဤနေရာတွင် သိမ်းထားပါ။ '
        'သိမ်းထားသည့်အထည်များကို Hive တွင် အော့ဖ်လိုင်းသိမ်းထားသည်။',
  );
  String get browseShowcase => _t('Browse the showcase', 'ပြခန်းကို ကြည့်ရန်');

  // ---------------------------------------------------------------------------
  // Design detail
  // ---------------------------------------------------------------------------

  String get designDetail => _t('Design detail', 'ဒီဇိုင်းအသေးစိတ်');
  String get designNotFound => _t('Design not found', 'ဒီဇိုင်း မတွေ့ပါ');
  String get designNotFoundMessage => _t(
    'This piece is no longer in the local catalogue.',
    'ဤအထည်သည် ဒေသတွင်း ကတ်တလောက်တွင် မရှိတော့ပါ။',
  );
  String locallyCatalogued(String shop) => _t(
    'A locally catalogued piece from $shop.',
    '$shop မှ ဒေသတွင်း ကတ်တလောက်တွင် ထည့်သွင်းထားသော အထည်။',
  );
  String get traditionalWeight => _t('Traditional weight', 'ရိုးရာရွှေချိန်');
  String get traditionalWeightSubtitle =>
      _t('1 kyat = 16 pe · 1 pe = 8 yway', '၁ ကျပ် = ၁၆ ပဲ · ၁ ပဲ = ၈ ရွေး');
  String get estimatedTotalPrice =>
      _t('Estimated total price', 'ခန့်မှန်းစုစုပေါင်းတန်ဖိုး');
  String waitingForRate(String quality) => _t(
    'Waiting for a local $quality rate',
    'ဒေသတွင်း $quality ဈေးနှုန်းကို စောင့်နေသည်',
  );
  String rateAt(String quality, String rate) =>
      _t('$quality at $rate / tical', '$quality · ကျပ်သား $rate');
  String get openInCalculator =>
      _t('Open in Calculator', 'တွက်စက်တွင် ဖွင့်ရန်');
  String get craftsmanship => _t('Craftsmanship', 'လက်ရာ');
  String get craftsmanshipSubtitle => _t(
    'Making charge and waste factor note',
    'လက်ခနှင့် အလျော့တွက် မှတ်ချက်',
  );
  String get saveThisDesign => _t('Save this design', 'ဤဒီဇိုင်းကို သိမ်းရန်');
  String get savedToCollection =>
      _t('Saved to your collection', 'သင့်စုစည်းမှုတွင် သိမ်းပြီး');
  String get itemWeightLabel => _t('Item weight', 'အထည်အလေးချိန်');
  String get alotKyayWastage => _t('Alot kyay (wastage)', 'အလျော့တွက်');
  String kyatEquivalent(String value) =>
      _t('$value kyat equivalent', 'ကျပ် $value နှင့် ညီမျှသည်');
  String get mmkPriceReceipt => _t('MMK PRICE RECEIPT', 'ကျပ်ငွေ ပြေစာ');
  String priceMissingMessage(String quality) => _t(
    'The local $quality rate is missing. Open the Prices tab and refresh to '
        'recalculate this receipt.',
    'ဒေသတွင်း $quality ဈေးနှုန်း မရှိပါ။ ပြေစာပြန်တွက်ရန် ရွှေဈေးစာမျက်နှာသို့ '
        'သွား၍ ပြန်လည်ရယူပါ။',
  );
  String get baseGoldValue => _t('Base Gold Value', 'ရွှေဖိုးတန်ဖိုး');
  String get totalEstimatedUpper =>
      _t('TOTAL ESTIMATED PRICE', 'စုစုပေါင်း ခန့်မှန်းတန်ဖိုး');
  String receiptRounded(String quality, String rate) => _t(
    'Rounded to whole MMK at the $quality sell rate of $rate per tical.',
    'ကျပ်သားတစ်လုံး $rate ဖြစ်သော $quality အရောင်းဈေးဖြင့် '
        'ကျပ်ငွေအပြည့်သို့ ပတ်ထားသည်။',
  );
  String get shopDetailsUnavailable =>
      _t('Shop details unavailable', 'ဆိုင်အချက်အလက် မရရှိပါ');

  // ---------------------------------------------------------------------------
  // Shops
  // ---------------------------------------------------------------------------

  String get shopsUnavailable =>
      _t('Shops unavailable', 'ရွှေဆိုင်များ မရရှိပါ');
  String get shopsUnavailableMessage => _t(
    'The local Yangon shop directory could not be read.',
    'ဒေသတွင်း ရန်ကုန်ရွှေဆိုင်စာရင်းကို ဖတ်၍မရပါ။',
  );
  String get yangonGoldShops => _t('Yangon Gold Shops', 'ရန်ကုန်ရွှေဆိုင်များ');
  String get searchBy => _t(
    'Search by name, street, or township.',
    'အမည်၊ လမ်း သို့မဟုတ် မြို့နယ်ဖြင့် ရှာပါ။',
  );
  String get searchHint => _t(
    'Search shops or townships',
    'ဆိုင်များ သို့မဟုတ် မြို့နယ်များ ရှာရန်',
  );
  String get allTownships => _t('All townships', 'မြို့နယ်အားလုံး');
  String shopCount(int count) =>
      _t('$count ${count == 1 ? 'shop' : 'shops'}', 'ဆိုင် $count ခု');
  String get openToday => _t('Open today', 'ယနေ့ဖွင့်');
  String get noShopsMatch => _t(
    'No shops match your search',
    'ရှာဖွေမှုနှင့် ကိုက်ညီသော ဆိုင် မရှိပါ',
  );
  String get noShopsMatchMessage => _t(
    'Try a different name or clear the township filter.',
    'အခြားအမည်တစ်ခု စမ်းကြည့်ပါ သို့မဟုတ် မြို့နယ်စစ်ထုတ်မှုကို ရှင်းပါ။',
  );
  String get clearFilters => _t('Clear filters', 'စစ်ထုတ်မှု ရှင်းရန်');
  String get shopProfile => _t('Shop profile', 'ဆိုင်အချက်အလက်');
  String get shopNotFound => _t('Shop not found', 'ဆိုင် မတွေ့ပါ');
  String get shopNotFoundMessage => _t(
    'This shop is no longer in the local directory.',
    'ဤဆိုင်သည် ဒေသတွင်းစာရင်းတွင် မရှိတော့ပါ။',
  );
  String get address => _t('Address', 'လိပ်စာ');
  String get phone => _t('Phone', 'ဖုန်း');
  String get openingHours => _t('Opening hours', 'ဖွင့်ချိန်');
  String get designsAtShop =>
      _t('Designs at this shop', 'ဤဆိုင်ရှိ ဒီဇိုင်းများ');
  String get noCataloguePieces =>
      _t('No catalogue pieces yet', 'ကတ်တလောက်ထဲတွင် မရှိသေးပါ');
  String cataloguePieces(int count) => _t(
    '$count ${count == 1 ? 'piece' : 'pieces'} in the local catalogue',
    'ဒေသတွင်းကတ်တလောက်တွင် $count ခု',
  );
  String get noShowcaseDesigns => _t(
    'This shop has no showcased designs in the local catalogue.',
    'ဤဆိုင်တွင် ဒေသတွင်းကတ်တလောက်မှ ပြသထားသော ဒီဇိုင်း မရှိပါ။',
  );
}

/// `context.tr.someString` plus `context.appLanguage`.
extension AppStringsContextX on BuildContext {
  AppLanguage get appLanguage => watch<LanguageCubit>().state;

  AppStrings get tr => AppStrings(watch<LanguageCubit>().state);
}
