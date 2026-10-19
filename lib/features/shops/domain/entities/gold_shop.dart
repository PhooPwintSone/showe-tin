class GoldShop {
  const GoldShop({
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

  GoldShop copyWith({
    String? id,
    String? name,
    String? township,
    String? address,
    String? phone,
    String? openingHours,
    String? imageUrl,
  }) {
    return GoldShop(
      id: id ?? this.id,
      name: name ?? this.name,
      township: township ?? this.township,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      openingHours: openingHours ?? this.openingHours,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}
