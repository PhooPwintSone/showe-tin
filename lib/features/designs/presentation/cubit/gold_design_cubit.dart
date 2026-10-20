import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:shwe_tin/core/usecase/usecase.dart';
import 'package:shwe_tin/features/designs/domain/usecases/gold_design_usecases.dart';
import 'package:shwe_tin/features/designs/presentation/cubit/gold_design_state.dart';

class GoldDesignCubit extends Cubit<GoldDesignState> {
  GoldDesignCubit(this._getGoldDesigns, this._toggleFavorite)
    : super(GoldDesignState.initial());

  final GetGoldDesigns _getGoldDesigns;
  final ToggleFavorite _toggleFavorite;

  Future<void> loadDesigns() async {
    if (state.status == GoldDesignStatus.loading) return;

    emit(
      state.copyWith(
        status: GoldDesignStatus.loading,
        isRefreshing: true,
        clearError: true,
      ),
    );
    final result = await _getGoldDesigns(const NoParam());
    if (isClosed) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: GoldDesignStatus.failure,
          isRefreshing: false,
          errorMessage: failure.message,
        ),
      ),
      (designs) => emit(
        state.copyWith(
          status: GoldDesignStatus.success,
          designs: designs,
          isRefreshing: false,
          clearError: true,
        ),
      ),
    );
  }

  void selectCategory(String category) {
    emit(state.copyWith(selectedCategory: category));
  }

  Future<void> toggleFavorite(String designId) async {
    final result = await _toggleFavorite(designId);
    if (isClosed) return;

    result.fold(
      (failure) => emit(state.copyWith(errorMessage: failure.message)),
      (updated) => emit(
        state.copyWith(
          designs: [
            for (final design in state.designs)
              design.id == updated.id ? updated : design,
          ],
          clearError: true,
        ),
      ),
    );
  }
}
