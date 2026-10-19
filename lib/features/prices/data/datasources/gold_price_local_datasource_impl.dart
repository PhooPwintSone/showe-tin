import 'package:hive/hive.dart';

import 'package:shwe_tin/core/error/exception.dart';
import 'package:shwe_tin/features/prices/data/datasources/gold_price_local_datasource.dart';
import 'package:shwe_tin/features/prices/data/models/gold_price_model.dart';

class GoldPriceLocalDatasourceImpl implements GoldPriceLocalDatasource {
  GoldPriceLocalDatasourceImpl(this._box);

  final Box<GoldPriceModel> _box;

  @override
  Future<List<GoldPriceModel>> getPrices() async {
    try {
      return _box.values.toList();
    } catch (error) {
      throw ServerException(message: error.toString());
    }
  }

  @override
  Future<void> savePrices(List<GoldPriceModel> prices) async {
    try {
      await _box.putAll({for (final price in prices) price.id: price});
    } catch (error) {
      throw ServerException(message: error.toString());
    }
  }
}
