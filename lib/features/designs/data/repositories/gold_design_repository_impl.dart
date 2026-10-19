import 'package:fpdart/fpdart.dart';

import 'package:shwe_tin/core/error/exception.dart';
import 'package:shwe_tin/core/error/failures.dart';
import 'package:shwe_tin/features/designs/data/datasources/gold_design_local_datasource.dart';
import 'package:shwe_tin/features/designs/domain/entities/gold_design.dart';
import 'package:shwe_tin/features/designs/domain/repositories/gold_design_repository.dart';

class GoldDesignRepositoryImpl implements GoldDesignRepository {
  GoldDesignRepositoryImpl(this._localDatasource);

  final GoldDesignLocalDatasource _localDatasource;

  @override
  Future<Either<Failures, List<GoldDesign>>> getDesigns() async {
    try {
      final models = await _localDatasource.getDesigns();
      final designs = models.map((model) => model.toEntity()).toList()
        ..sort((a, b) => a.title.compareTo(b.title));
      return Right(designs);
    } on ServerException catch (error) {
      return Left(Failures(error.message));
    } catch (error) {
      return Left(Failures(error.toString()));
    }
  }

  @override
  Future<Either<Failures, GoldDesign>> toggleFavorite(String designId) async {
    try {
      final model = await _localDatasource.getDesignById(designId);
      if (model == null) {
        return const Left(Failures('That design could not be found.'));
      }

      final updated = model.copyWith(isFavorite: !model.isFavorite);
      await _localDatasource.saveDesign(updated);
      return Right(updated.toEntity());
    } on ServerException catch (error) {
      return Left(Failures(error.message));
    } catch (error) {
      return Left(Failures(error.toString()));
    }
  }
}
