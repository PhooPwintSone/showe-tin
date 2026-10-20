import 'package:shwe_tin/core/localization/app_language.dart';

class GoldShop {
  const GoldShop({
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

  String localizedName(AppLanguage language) {
    if (language.isMyanmar && nameMy.trim().isNotEmpty) return nameMy;
    return name;
  }

  String localizedTownship(AppLanguage language) {
    if (language.isMyanmar && townshipMy.trim().isNotEmpty) return townshipMy;
    return township;
  }

  String localizedAddress(AppLanguage language) {
    if (language.isMyanmar && addressMy.trim().isNotEmpty) return addressMy;
    return address;
  }

  GoldShop copyWith({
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
    return GoldShop(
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
