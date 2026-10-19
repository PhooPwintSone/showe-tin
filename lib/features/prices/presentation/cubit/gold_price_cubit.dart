import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:shwe_tin/core/usecase/usecase.dart';
import 'package:shwe_tin/features/prices/domain/usecases/gold_price_usecases.dart';
import 'package:shwe_tin/features/prices/presentation/cubit/gold_price_state.dart';

class GoldPriceCubit extends Cubit<GoldPriceState> {
  GoldPriceCubit(
    this._getGoldPrices,
    this._refreshGoldPrices,
    this._getGoldPriceHistory,
  ) : super(GoldPriceState.initial());

  final GetGoldPrices _getGoldPrices;
  final RefreshGoldPrices _refreshGoldPrices;
  final GetGoldPriceHistory _getGoldPriceHistory;

  Future<void> loadPrices() async {
    if (state.status == GoldPriceStatus.loading) return;

    emit(state.copyWith(status: GoldPriceStatus.loading, clearError: true));
    final pricesResult = await _getGoldPrices(const NoParam());
    final historyResult = await _getGoldPriceHistory(const NoParam());
    if (isClosed) return;

    var next = state;
    pricesResult.fold(
      (failure) => next = next.copyWith(
        status: GoldPriceStatus.failure,
        errorMessage: failure.message,
      ),
      (prices) => next = next.copyWith(
        status: GoldPriceStatus.success,
        prices: prices,
        clearError: true,
      ),
    );
    historyResult.fold(
      (_) {},
      (history) => next = next.copyWith(history: history),
    );
    emit(next);
  }

  Future<void> refreshPrices() async {
    if (state.isRefreshing) return;

    emit(state.copyWith(isRefreshing: true, clearError: true));
    final result = await _refreshGoldPrices(const NoParam());
    final historyResult = await _getGoldPriceHistory(const NoParam());
    if (isClosed) return;

    var next = state;
    result.fold(
      (failure) => next = next.copyWith(
        isRefreshing: false,
        status: GoldPriceStatus.failure,
        errorMessage: failure.message,
      ),
      (prices) => next = next.copyWith(
        isRefreshing: false,
        status: GoldPriceStatus.success,
        prices: prices,
        clearError: true,
      ),
    );
    historyResult.fold(
      (_) {},
      (history) => next = next.copyWith(history: history),
    );
    emit(next);
  }
}
