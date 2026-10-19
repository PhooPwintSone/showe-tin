import 'package:hive/hive.dart';

import 'package:shwe_tin/core/error/exception.dart';
import 'package:shwe_tin/features/shops/data/datasources/gold_shop_local_datasource.dart';
import 'package:shwe_tin/features/shops/data/models/gold_shop_model.dart';

class GoldShopLocalDatasourceImpl implements GoldShopLocalDatasource {
  GoldShopLocalDatasourceImpl(this._box);

  final Box<GoldShopModel> _box;

  @override
  Future<List<GoldShopModel>> getShops() async {
    try {
      return _box.values.toList();
    } catch (error) {
      throw ServerException(message: error.toString());
    }
  }
}
