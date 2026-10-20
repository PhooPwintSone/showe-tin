/// Myanmar gold calculation helpers.
///
/// Kept deliberately free of Flutter and Hive imports so the same maths is
/// usable from domain code, tests, and widgets.
library;

import 'dart:math' as math;

const List<String> _myanmarDigitChars = [
  '၀',
  '၁',
  '၂',
  '၃',
  '၄',
  '၅',
  '၆',
  '၇',
  '၈',
  '၉',
];

String _myanmarDigits(String input) {
  return input.replaceAllMapped(
    RegExp('[0-9]'),
    (match) => _myanmarDigitChars[int.parse(match[0]!)],
  );
}

/// Gold purity grades used by the Yangon market.
enum GoldQuality {
  sixteenPeYay('16 Pe Yay', '၁၆ ပဲရည်'),
  fifteenPeYay('15 Pe Yay', '၁၅ ပဲရည်');

  const GoldQuality(this.label, this.burmeseLabel);

  /// Hive-compatible label. Existing boxes store these exact strings.
  final String label;
  final String burmeseLabel;

  static GoldQuality? fromLabel(String label) {
    for (final quality in values) {
      if (quality.label == label) return quality;
    }
    return null;
  }
}

/// Regional Yway (ရွေး) conventions.
///
/// Yangon counts 8 yway per pe (128 per kyat); Upper Myanmar counts 7.5 yway
/// per pe (120 per kyat). One kyat is always 16 pe.
enum YwayStandard {
  yangon128(ywayPerPe: 8, ywayPerKyat: 128, label: 'Yangon · 128 Yway / Kyat'),
  upperMyanmar120(
    ywayPerPe: 7.5,
    ywayPerKyat: 120,
    label: 'Upper Myanmar · 120 Yway / Kyat',
  );

  const YwayStandard({
    required this.ywayPerPe,
    required this.ywayPerKyat,
    required this.label,
  });

  final double ywayPerPe;
  final double ywayPerKyat;
  final String label;
}

/// Traditional Myanmar weight in kyat / pe / yway.
class MyanmarGoldWeight {
  const MyanmarGoldWeight({
    this.kyat = 0,
    this.pe = 0,
    this.yway = 0,
    this.standard = YwayStandard.yangon128,
  });

  static const double pePerKyat = 16;
  static const double gramsPerKyat = 16.606;

  final double kyat;
  final double pe;
  final double yway;
  final YwayStandard standard;

  double get ywayPerKyat => standard.ywayPerKyat;

  /// `kyat + pe / 16 + yway / ywayPerKyat`.
  double toDecimalKyat() {
    return kyat + (pe / pePerKyat) + (yway / ywayPerKyat);
  }

  double toGrams() => toDecimalKyat() * gramsPerKyat;

  /// Example: `1 ကျပ် 4 ပဲ 2.5 ရွေး`.
  ///
  /// Pass [myanmarDigits] to render `၁ ကျပ် ၄ ပဲ ၂.၅ ရွေး` instead.
  String toBurmeseString({bool myanmarDigits = false}) {
    String format(double value) {
      final formatted = _format(value);
      return myanmarDigits ? _myanmarDigits(formatted) : formatted;
    }

    return '${format(kyat)} ကျပ် ${format(pe)} ပဲ ${format(yway)} ရွေး';
  }

  String toEnglishString() {
    return '${_format(kyat)} Kyat ${_format(pe)} Pe ${_format(yway)} Yway';
  }

  MyanmarGoldWeight copyWith({
    double? kyat,
    double? pe,
    double? yway,
    YwayStandard? standard,
  }) {
    return MyanmarGoldWeight(
      kyat: kyat ?? this.kyat,
      pe: pe ?? this.pe,
      yway: yway ?? this.yway,
      standard: standard ?? this.standard,
    );
  }

  static String _format(double value) {
    if (value == value.roundToDouble()) return value.toInt().toString();
    return value
        .toStringAsFixed(2)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }
}

/// Immutable receipt produced by [MyanmarGoldCalculator.calculateTotalPrice].
class GoldPriceBreakdown {
  const GoldPriceBreakdown({
    required this.goldQuality,
    required this.itemWeight,
    required this.alotKyayWeight,
    required this.activeRate,
    required this.goldValueMmk,
    required this.alotKyayValueMmk,
    required this.lattKhaMmk,
    required this.totalMmk,
    required this.usedDerivedFifteenPeYayRate,
  });

  final GoldQuality goldQuality;
  final MyanmarGoldWeight itemWeight;
  final MyanmarGoldWeight alotKyayWeight;

  /// Sell rate (MMK per tical) applied to this item.
  final double activeRate;

  /// Weight-based gold value: `itemDecimalKyat * activeRate`.
  final double goldValueMmk;

  /// Wastage/alot-kyay value: `alotKyayDecimalKyat * activeRate`.
  final double alotKyayValueMmk;

  /// Flat craftsmanship ("latt kha") fee in MMK.
  final double lattKhaMmk;

  /// `goldValueMmk + alotKyayValueMmk + lattKhaMmk`, rounded to whole MMK.
  final double totalMmk;

  final bool usedDerivedFifteenPeYayRate;
}

/// Per-unit MMK prices derived from a single kyat (tical) rate.
class UnitRateSummary {
  const UnitRateSummary({
    required this.oneKyatMmk,
    required this.onePeMmk,
    required this.oneYwayMmk,
    required this.halfYwayMmk,
    required this.standard,
  });

  final double oneKyatMmk;
  final double onePeMmk;
  final double oneYwayMmk;

  /// Half a yway — `တစ်ခြမ်း / ၀.၅ ရွေး`.
  final double halfYwayMmk;

  final YwayStandard standard;
}

abstract final class MyanmarGoldCalculator {
  /// Fallback conversion when no explicit 15 Pe Yay row exists in Hive.
  static const double fifteenToSixteenRatio = 15 / 16;

  /// Breaks a single kyat (tical) rate down into pe / yway unit prices.
  static UnitRateSummary getUnitRates({
    required double oneKyatRate,
    YwayStandard standard = YwayStandard.yangon128,
  }) {
    if (oneKyatRate <= 0) {
      throw ArgumentError.value(
        oneKyatRate,
        'oneKyatRate',
        'must be greater than zero',
      );
    }

    final onePeMmk = oneKyatRate / MyanmarGoldWeight.pePerKyat;
    final oneYwayMmk = oneKyatRate / standard.ywayPerKyat;

    return UnitRateSummary(
      oneKyatMmk: oneKyatRate,
      onePeMmk: onePeMmk,
      oneYwayMmk: oneYwayMmk,
      halfYwayMmk: oneYwayMmk / 2,
      standard: standard,
    );
  }

  /// Reverse calculation: how much gold [budgetMmk] buys at [oneKyatRate].
  static MyanmarGoldWeight weightForBudget({
    required double budgetMmk,
    required double oneKyatRate,
    YwayStandard standard = YwayStandard.yangon128,
  }) {
    if (oneKyatRate <= 0) {
      throw ArgumentError.value(
        oneKyatRate,
        'oneKyatRate',
        'must be greater than zero',
      );
    }
    if (budgetMmk <= 0) {
      return MyanmarGoldWeight(standard: standard);
    }
    return decimalKyatToWeight(budgetMmk / oneKyatRate, standard: standard);
  }

  /// Splits a decimal-kyat amount into whole kyat / pe / yway.
  static MyanmarGoldWeight decimalKyatToWeight(
    double decimalKyat, {
    YwayStandard standard = YwayStandard.yangon128,
  }) {
    if (decimalKyat <= 0) {
      return MyanmarGoldWeight(standard: standard);
    }

    var kyat = decimalKyat.floorToDouble();
    var remainder = decimalKyat - kyat;
    var pe = (remainder * MyanmarGoldWeight.pePerKyat).floorToDouble();
    remainder -= pe / MyanmarGoldWeight.pePerKyat;
    var yway = _roundTo(remainder * standard.ywayPerKyat, 2);

    // Carry tiny floating-point overshoots back up the ladder.
    if (yway >= standard.ywayPerPe) {
      yway -= standard.ywayPerPe;
      pe += 1;
    }
    if (pe >= MyanmarGoldWeight.pePerKyat) {
      pe -= MyanmarGoldWeight.pePerKyat;
      kyat += 1;
    }

    return MyanmarGoldWeight(
      kyat: kyat,
      pe: pe,
      yway: yway,
      standard: standard,
    );
  }

  static double _roundTo(double value, int decimals) {
    final factor = math.pow(10, decimals);
    return (value * factor).round() / factor;
  }

  /// Resolves the MMK-per-tical sell rate for [quality].
  ///
  /// A missing [fifteenPeYayRate] is derived from the 16 Pe Yay rate at
  /// 15/16, matching how 15 Pe Yay gold is conventionally priced off the
  /// academy rate.
  static double resolveActiveRate({
    required GoldQuality quality,
    required double sixteenPeYayRate,
    double? fifteenPeYayRate,
  }) {
    if (sixteenPeYayRate <= 0) {
      throw ArgumentError.value(
        sixteenPeYayRate,
        'sixteenPeYayRate',
        'must be greater than zero',
      );
    }

    switch (quality) {
      case GoldQuality.sixteenPeYay:
        return sixteenPeYayRate;
      case GoldQuality.fifteenPeYay:
        final explicit = fifteenPeYayRate;
        if (explicit != null && explicit > 0) return explicit;
        return sixteenPeYayRate * fifteenToSixteenRatio;
    }
  }

  static GoldPriceBreakdown calculateTotalPrice({
    required MyanmarGoldWeight itemWeight,
    required MyanmarGoldWeight alotKyayWeight,
    required double lattKhaMmk,
    required double sixteenPeYayRate,
    double? fifteenPeYayRate,
    GoldQuality goldQuality = GoldQuality.sixteenPeYay,
  }) {
    final activeRate = resolveActiveRate(
      quality: goldQuality,
      sixteenPeYayRate: sixteenPeYayRate,
      fifteenPeYayRate: fifteenPeYayRate,
    );

    final goldValueMmk = itemWeight.toDecimalKyat() * activeRate;
    final alotKyayValueMmk = alotKyayWeight.toDecimalKyat() * activeRate;
    final totalMmk = (goldValueMmk + alotKyayValueMmk + lattKhaMmk)
        .roundToDouble();

    return GoldPriceBreakdown(
      goldQuality: goldQuality,
      itemWeight: itemWeight,
      alotKyayWeight: alotKyayWeight,
      activeRate: activeRate,
      goldValueMmk: goldValueMmk,
      alotKyayValueMmk: alotKyayValueMmk,
      lattKhaMmk: lattKhaMmk,
      totalMmk: totalMmk,
      usedDerivedFifteenPeYayRate:
          goldQuality == GoldQuality.fifteenPeYay &&
          (fifteenPeYayRate == null || fifteenPeYayRate <= 0),
    );
  }
}
