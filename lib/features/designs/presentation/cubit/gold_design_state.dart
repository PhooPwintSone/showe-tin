import 'package:shwe_tin/core/constants/gold_constants.dart';
import 'package:shwe_tin/features/designs/domain/entities/gold_design.dart';

enum GoldDesignStatus { initial, loading, success, failure }

class GoldDesignState {
  const GoldDesignState({
    required this.status,
    required this.designs,
    this.selectedCategory = 'All',
    this.errorMessage,
    this.isRefreshing = false,
  });

  factory GoldDesignState.initial() {
    return const GoldDesignState(status: GoldDesignStatus.initial, designs: []);
  }

  final GoldDesignStatus status;
  final List<GoldDesign> designs;
  final String selectedCategory;
  final String? errorMessage;
  final bool isRefreshing;

  bool get isLoading => status == GoldDesignStatus.loading;

  List<String> get categories => ['All', ...GoldCategories.all];

  List<GoldDesign> get filteredDesigns {
    if (selectedCategory == 'All') return designs;
    return designs
        .where((design) => design.category == selectedCategory)
        .toList();
  }

  List<GoldDesign> get favoriteDesigns {
    return designs.where((design) => design.isFavorite).toList();
  }

  GoldDesign? designById(String designId) {
    for (final design in designs) {
      if (design.id == designId) return design;
    }
    return null;
  }

  List<GoldDesign> designsForShop(String shopId) {
    return designs.where((design) => design.shopId == shopId).toList();
  }

  GoldDesignState copyWith({
    GoldDesignStatus? status,
    List<GoldDesign>? designs,
    String? selectedCategory,
    String? errorMessage,
    bool clearError = false,
    bool? isRefreshing,
  }) {
    return GoldDesignState(
      status: status ?? this.status,
      designs: designs ?? this.designs,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }
}
