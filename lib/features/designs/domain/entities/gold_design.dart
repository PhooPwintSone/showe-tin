import 'package:shwe_tin/core/localization/app_language.dart';
import 'package:shwe_tin/core/utils/myanmar_gold_calculator.dart';

class GoldDesign {
  const GoldDesign({
    required this.id,
    required this.shopId,
    required this.title,
    this.titleMy = '',
    required this.category,
    required this.goldQuality,
    required this.kyat,
    required this.pe,
    required this.yway,
    required this.alotKyayKyat,
    required this.alotKyayPe,
    required this.alotKyayYway,
    required this.lattKhaMmk,
    required this.wasteFeeNote,
    required this.imageUrl,
    required this.isFavorite,
  });

  final String id;
  final String shopId;
  final String title;

  /// Myanmar Unicode title, stored alongside the English fixture.
  final String titleMy;

  final String category;
  final String goldQuality;
  final double kyat;
  final double pe;
  final double yway;

  /// Wastage / "alot kyay" weight added to the base gold weight.
  final double alotKyayKyat;
  final double alotKyayPe;
  final double alotKyayYway;

  /// Flat craftsmanship ("latt kha") fee in MMK.
  final double lattKhaMmk;

  final String wasteFeeNote;
  final String imageUrl;
  final bool isFavorite;

  GoldQuality? get quality => GoldQuality.fromLabel(goldQuality);

  /// Falls back to the English title when no Myanmar translation was stored.
  String localizedName(AppLanguage language) {
    if (language.isMyanmar && titleMy.trim().isNotEmpty) return titleMy;
    return title;
  }

  MyanmarGoldWeight get weight =>
      MyanmarGoldWeight(kyat: kyat, pe: pe, yway: yway);

  MyanmarGoldWeight get alotKyayWeight =>
      MyanmarGoldWeight(kyat: alotKyayKyat, pe: alotKyayPe, yway: alotKyayYway);

  /// Traditional Myanmar weight: 1 kyat = 16 pe, 1 pe = 8 yway.
  double get weightInKyat => weight.toDecimalKyat();

  GoldDesign copyWith({
    String? id,
    String? shopId,
    String? title,
    String? titleMy,
    String? category,
    String? goldQuality,
    double? kyat,
    double? pe,
    double? yway,
    double? alotKyayKyat,
    double? alotKyayPe,
    double? alotKyayYway,
    double? lattKhaMmk,
    String? wasteFeeNote,
    String? imageUrl,
    bool? isFavorite,
  }) {
    return GoldDesign(
      id: id ?? this.id,
      shopId: shopId ?? this.shopId,
      title: title ?? this.title,
      titleMy: titleMy ?? this.titleMy,
      category: category ?? this.category,
      goldQuality: goldQuality ?? this.goldQuality,
      kyat: kyat ?? this.kyat,
      pe: pe ?? this.pe,
      yway: yway ?? this.yway,
      alotKyayKyat: alotKyayKyat ?? this.alotKyayKyat,
      alotKyayPe: alotKyayPe ?? this.alotKyayPe,
      alotKyayYway: alotKyayYway ?? this.alotKyayYway,
      lattKhaMmk: lattKhaMmk ?? this.lattKhaMmk,
      wasteFeeNote: wasteFeeNote ?? this.wasteFeeNote,
      imageUrl: imageUrl ?? this.imageUrl,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
