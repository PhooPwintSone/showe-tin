import 'package:shwe_tin/features/shops/domain/entities/gold_shop.dart';

enum GoldShopStatus { initial, loading, success, failure }

class GoldShopState {
  const GoldShopState({
    required this.status,
    required this.shops,
    this.query = '',
    this.selectedTownship,
    this.errorMessage,
    this.isRefreshing = false,
  });

  factory GoldShopState.initial() {
    return const GoldShopState(status: GoldShopStatus.initial, shops: []);
  }

  final GoldShopStatus status;
  final List<GoldShop> shops;
  final String query;
  final String? selectedTownship;
  final String? errorMessage;
  final bool isRefreshing;

  bool get isLoading => status == GoldShopStatus.loading;

  List<String> get townships {
    final values = shops.map((shop) => shop.township).toSet().toList()..sort();
    return values;
  }

  List<GoldShop> get filteredShops {
    final normalizedQuery = query.trim().toLowerCase();
    return shops.where((shop) {
      final matchesTownship =
          selectedTownship == null || shop.township == selectedTownship;
      final matchesQuery =
          normalizedQuery.isEmpty ||
          shop.name.toLowerCase().contains(normalizedQuery) ||
          shop.nameMy.toLowerCase().contains(normalizedQuery) ||
          shop.township.toLowerCase().contains(normalizedQuery) ||
          shop.townshipMy.toLowerCase().contains(normalizedQuery) ||
          shop.address.toLowerCase().contains(normalizedQuery) ||
          shop.addressMy.toLowerCase().contains(normalizedQuery);
      return matchesTownship && matchesQuery;
    }).toList();
  }

  GoldShop? shopById(String shopId) {
    for (final shop in shops) {
      if (shop.id == shopId) return shop;
    }
    return null;
  }

  GoldShopState copyWith({
    GoldShopStatus? status,
    List<GoldShop>? shops,
    String? query,
    String? selectedTownship,
    bool clearTownship = false,
    String? errorMessage,
    bool clearError = false,
    bool? isRefreshing,
  }) {
    return GoldShopState(
      status: status ?? this.status,
      shops: shops ?? this.shops,
      query: query ?? this.query,
      selectedTownship: clearTownship
          ? null
          : selectedTownship ?? this.selectedTownship,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }
}
