import 'package:shwe_tin/features/designs/domain/entities/gold_design.dart';

class GoldDesignModel {
  const GoldDesignModel({
    required this.id,
    required this.shopId,
    required this.title,
    this.titleMy = '',
    required this.category,
    required this.goldQuality,
    required this.kyat,
    required this.pe,
    required this.yway,
    required this.wasteFeeNote,
    required this.imageUrl,
    required this.isFavorite,
    this.alotKyayKyat = 0,
    this.alotKyayPe = 0,
    this.alotKyayYway = 0,
    this.lattKhaMmk = 0,
  });

  final String id;
  final String shopId;
  final String title;
  final String titleMy;
  final String category;
  final String goldQuality;
  final double kyat;
  final double pe;
  final double yway;
  final String wasteFeeNote;
  final String imageUrl;
  final bool isFavorite;
  final double alotKyayKyat;
  final double alotKyayPe;
  final double alotKyayYway;
  final double lattKhaMmk;

  GoldDesign toEntity() {
    return GoldDesign(
      id: id,
      shopId: shopId,
      title: title,
      titleMy: titleMy,
      category: category,
      goldQuality: goldQuality,
      kyat: kyat,
      pe: pe,
      yway: yway,
      alotKyayKyat: alotKyayKyat,
      alotKyayPe: alotKyayPe,
      alotKyayYway: alotKyayYway,
      lattKhaMmk: lattKhaMmk,
      wasteFeeNote: wasteFeeNote,
      imageUrl: imageUrl,
      isFavorite: isFavorite,
    );
  }

  factory GoldDesignModel.fromEntity(GoldDesign design) {
    return GoldDesignModel(
      id: design.id,
      shopId: design.shopId,
      title: design.title,
      titleMy: design.titleMy,
      category: design.category,
      goldQuality: design.goldQuality,
      kyat: design.kyat,
      pe: design.pe,
      yway: design.yway,
      alotKyayKyat: design.alotKyayKyat,
      alotKyayPe: design.alotKyayPe,
      alotKyayYway: design.alotKyayYway,
      lattKhaMmk: design.lattKhaMmk,
      wasteFeeNote: design.wasteFeeNote,
      imageUrl: design.imageUrl,
      isFavorite: design.isFavorite,
    );
  }

  GoldDesignModel copyWith({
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
    return GoldDesignModel(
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
