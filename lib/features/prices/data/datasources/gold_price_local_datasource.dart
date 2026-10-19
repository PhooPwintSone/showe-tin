import 'package:shwe_tin/features/prices/data/models/gold_price_model.dart';

abstract interface class GoldPriceLocalDatasource {
  Future<List<GoldPriceModel>> getPrices();

  Future<void> savePrices(List<GoldPriceModel> prices);
}
