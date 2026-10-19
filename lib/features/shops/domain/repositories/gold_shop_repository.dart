import 'package:fpdart/fpdart.dart';

import 'package:shwe_tin/core/error/failures.dart';
import 'package:shwe_tin/features/shops/domain/entities/gold_shop.dart';

abstract interface class GoldShopRepository {
  Future<Either<Failures, List<GoldShop>>> getShops();
}
