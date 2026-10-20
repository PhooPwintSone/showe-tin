import 'package:shwe_tin/features/shops/domain/entities/gold_shop.dart';

class GoldShopModel {
  const GoldShopModel({
    required this.id,
    required this.name,
    this.nameMy = '',
    required this.township,
    this.townshipMy = '',
    required this.address,
    this.addressMy = '',
    required this.phone,
    required this.openingHours,
    required this.imageUrl,
  });

  final String id;
  final String name;
  final String nameMy;
  final String township;
  final String townshipMy;
  final String address;
  final String addressMy;
  final String phone;
  final String openingHours;
  final String imageUrl;

  GoldShop toEntity() {
    return GoldShop(
      id: id,
      name: name,
      nameMy: nameMy,
      township: township,
      townshipMy: townshipMy,
      address: address,
      addressMy: addressMy,
      phone: phone,
      openingHours: openingHours,
      imageUrl: imageUrl,
    );
  }

  factory GoldShopModel.fromEntity(GoldShop shop) {
    return GoldShopModel(
      id: shop.id,
      name: shop.name,
      nameMy: shop.nameMy,
      township: shop.township,
      townshipMy: shop.townshipMy,
      address: shop.address,
      addressMy: shop.addressMy,
      phone: shop.phone,
      openingHours: shop.openingHours,
      imageUrl: shop.imageUrl,
    );
  }

  GoldShopModel copyWith({
    String? id,
    String? name,
    String? nameMy,
    String? township,
    String? townshipMy,
    String? address,
    String? addressMy,
    String? phone,
    String? openingHours,
    String? imageUrl,
  }) {
    return GoldShopModel(
      id: id ?? this.id,
      name: name ?? this.name,
      nameMy: nameMy ?? this.nameMy,
      township: township ?? this.township,
      townshipMy: townshipMy ?? this.townshipMy,
      address: address ?? this.address,
      addressMy: addressMy ?? this.addressMy,
      phone: phone ?? this.phone,
      openingHours: openingHours ?? this.openingHours,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}
