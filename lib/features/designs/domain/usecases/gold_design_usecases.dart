import 'package:fpdart/fpdart.dart';

import 'package:shwe_tin/core/error/failures.dart';
import 'package:shwe_tin/core/usecase/usecase.dart';
import 'package:shwe_tin/features/designs/domain/entities/gold_design.dart';
import 'package:shwe_tin/features/designs/domain/repositories/gold_design_repository.dart';

class GetGoldDesigns implements Usecase<List<GoldDesign>, NoParam> {
  const GetGoldDesigns(this._repository);

  final GoldDesignRepository _repository;

  @override
  Future<Either<Failures, List<GoldDesign>>> call(NoParam param) {
    return _repository.getDesigns();
  }
}

class ToggleFavorite {
  const ToggleFavorite(this._repository);

  final GoldDesignRepository _repository;

  Future<Either<Failures, GoldDesign>> call(String designId) {
    return _repository.toggleFavorite(designId);
  }
}
