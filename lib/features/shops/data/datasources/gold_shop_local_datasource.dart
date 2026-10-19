import 'package:shwe_tin/features/shops/data/models/gold_shop_model.dart';

abstract interface class GoldShopLocalDatasource {
  Future<List<GoldShopModel>> getShops();
}
