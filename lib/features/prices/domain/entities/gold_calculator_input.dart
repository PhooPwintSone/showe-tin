import 'package:shwe_tin/core/utils/myanmar_gold_calculator.dart';

/// Which direction the interactive gold calculator starts in.
enum GoldCalculatorMode { weightToMmk, mmkToWeight }

/// Immutable snapshot handed to the dedicated calculator tab.
///
/// Used by the quick unit grid (weight-only prefill) and by the design detail
/// screen ("Open in Calculator"), which also carries alot kyay, latt kha and
/// the design's gold quality.
class GoldCalculatorInput {
  const GoldCalculatorInput({
    this.kyat = 0,
    this.pe = 0,
    this.yway = 0,
    this.alotKyayKyat = 0,
    this.alotKyayPe = 0,
    this.alotKyayYway = 0,
    this.lattKhaMmk = 0,
    this.budgetMmk = 500000,
    this.quality = GoldQuality.sixteenPeYay,
    this.mode = GoldCalculatorMode.weightToMmk,
  });

  /// Item weight (the gold itself, excluding wastage).
  final double kyat;
  final double pe;
  final double yway;

  /// Wastage / "alot kyay" weight added on top of the item weight.
  final double alotKyayKyat;
  final double alotKyayPe;
  final double alotKyayYway;

  /// Flat craftsmanship ("latt kha") fee in MMK.
  final double lattKhaMmk;

  /// Starting budget for the MMK -> weight mode.
  final double budgetMmk;

  final GoldQuality quality;
  final GoldCalculatorMode mode;

  MyanmarGoldWeight itemWeight(YwayStandard standard) {
    return MyanmarGoldWeight(
      kyat: kyat,
      pe: pe,
      yway: yway,
      standard: standard,
    );
  }

  MyanmarGoldWeight alotKyayWeight(YwayStandard standard) {
    return MyanmarGoldWeight(
      kyat: alotKyayKyat,
      pe: alotKyayPe,
      yway: alotKyayYway,
      standard: standard,
    );
  }

  bool get hasAlotKyay =>
      alotKyayKyat > 0 || alotKyayPe > 0 || alotKyayYway > 0;
}
