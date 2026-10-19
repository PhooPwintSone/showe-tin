import 'package:shwe_tin/features/prices/data/models/gold_price_history_entry_model.dart';

abstract interface class GoldPriceHistoryLocalDatasource {
  Future<List<GoldPriceHistoryEntryModel>> getEntries();

  Future<void> saveEntries(List<GoldPriceHistoryEntryModel> entries);

  Future<void> deleteEntries(List<String> ids);
}
