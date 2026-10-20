import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:shwe_tin/core/usecase/usecase.dart';
import 'package:shwe_tin/features/shops/domain/usecases/get_gold_shops.dart';
import 'package:shwe_tin/features/shops/presentation/cubit/gold_shop_state.dart';

class GoldShopCubit extends Cubit<GoldShopState> {
  GoldShopCubit(this._getGoldShops) : super(GoldShopState.initial());

  final GetGoldShops _getGoldShops;

  Future<void> loadShops() async {
    if (state.status == GoldShopStatus.loading) return;

    emit(
      state.copyWith(
        status: GoldShopStatus.loading,
        isRefreshing: true,
        clearError: true,
      ),
    );
    final result = await _getGoldShops(const NoParam());
    if (isClosed) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: GoldShopStatus.failure,
          isRefreshing: false,
          errorMessage: failure.message,
        ),
      ),
      (shops) => emit(
        state.copyWith(
          status: GoldShopStatus.success,
          shops: shops,
          isRefreshing: false,
          clearError: true,
        ),
      ),
    );
  }

  void search(String query) {
    emit(state.copyWith(query: query));
  }

  void filterByTownship(String? township) {
    if (township == null) {
      emit(state.copyWith(clearTownship: true));
    } else {
      emit(state.copyWith(selectedTownship: township));
    }
  }
}
