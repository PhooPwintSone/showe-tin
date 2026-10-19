import 'package:fpdart/fpdart.dart';

import 'package:shwe_tin/core/error/failures.dart';
import 'package:shwe_tin/core/usecase/usecase.dart';
import 'package:shwe_tin/features/shops/domain/entities/gold_shop.dart';
import 'package:shwe_tin/features/shops/domain/repositories/gold_shop_repository.dart';

class GetGoldShops implements Usecase<List<GoldShop>, NoParam> {
  const GetGoldShops(this._repository);

  final GoldShopRepository _repository;

  @override
  Future<Either<Failures, List<GoldShop>>> call(NoParam param) {
    return _repository.getShops();
  }
}
