import 'package:fpdart/fpdart.dart';

import 'package:shwe_tin/core/error/exception.dart';
import 'package:shwe_tin/core/error/failures.dart';
import 'package:shwe_tin/features/shops/data/datasources/gold_shop_local_datasource.dart';
import 'package:shwe_tin/features/shops/domain/entities/gold_shop.dart';
import 'package:shwe_tin/features/shops/domain/repositories/gold_shop_repository.dart';

class GoldShopRepositoryImpl implements GoldShopRepository {
  GoldShopRepositoryImpl(this._localDatasource);

  final GoldShopLocalDatasource _localDatasource;

  @override
  Future<Either<Failures, List<GoldShop>>> getShops() async {
    try {
      final models = await _localDatasource.getShops();
      final shops = models.map((model) => model.toEntity()).toList()
        ..sort((a, b) => a.name.compareTo(b.name));
      return Right(shops);
    } on ServerException catch (error) {
      return Left(Failures(error.message));
    } catch (error) {
      return Left(Failures(error.toString()));
    }
  }
}
