import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:shwe_tin/core/usecase/usecase.dart';
import 'package:shwe_tin/features/prices/domain/usecases/gold_price_usecases.dart';
import 'package:shwe_tin/features/prices/presentation/cubit/gold_price_state.dart';

class GoldPriceCubit extends Cubit<GoldPriceState> {
  GoldPriceCubit(this._getGoldPrices, this._refreshGoldPrices)
    : super(GoldPriceState.initial());

  final GetGoldPrices _getGoldPrices;
  final RefreshGoldPrices _refreshGoldPrices;

  Future<void> loadPrices() async {
    if (state.status == GoldPriceStatus.loading) return;

    emit(state.copyWith(status: GoldPriceStatus.loading, clearError: true));
    final result = await _getGoldPrices(const NoParam());
    if (isClosed) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: GoldPriceStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (prices) => emit(
        state.copyWith(
          status: GoldPriceStatus.success,
          prices: prices,
          clearError: true,
        ),
      ),
    );
  }

  Future<void> refreshPrices() async {
    if (state.isRefreshing) return;

    emit(state.copyWith(isRefreshing: true, clearError: true));
    final result = await _refreshGoldPrices(const NoParam());
    if (isClosed) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          isRefreshing: false,
          status: GoldPriceStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (prices) => emit(
        state.copyWith(
          isRefreshing: false,
          status: GoldPriceStatus.success,
          prices: prices,
          clearError: true,
        ),
      ),
    );
  }
}
