import 'package:shwe_tin/features/shops/domain/entities/gold_shop.dart';

class GoldShopModel {
  const GoldShopModel({
    required this.id,
    required this.name,
    required this.township,
    required this.address,
    required this.phone,
    required this.openingHours,
    required this.imageUrl,
  });

  final String id;
  final String name;
  final String township;
  final String address;
  final String phone;
  final String openingHours;
  final String imageUrl;

  GoldShop toEntity() {
    return GoldShop(
      id: id,
      name: name,
      township: township,
      address: address,
      phone: phone,
      openingHours: openingHours,
      imageUrl: imageUrl,
    );
  }

  factory GoldShopModel.fromEntity(GoldShop shop) {
    return GoldShopModel(
      id: shop.id,
      name: shop.name,
      township: shop.township,
      address: shop.address,
      phone: shop.phone,
      openingHours: shop.openingHours,
      imageUrl: shop.imageUrl,
    );
  }
}
