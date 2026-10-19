import 'package:fpdart/fpdart.dart';

import 'package:shwe_tin/core/error/failures.dart';
import 'package:shwe_tin/features/designs/domain/entities/gold_design.dart';

abstract interface class GoldDesignRepository {
  Future<Either<Failures, List<GoldDesign>>> getDesigns();

  Future<Either<Failures, GoldDesign>> toggleFavorite(String designId);
}
