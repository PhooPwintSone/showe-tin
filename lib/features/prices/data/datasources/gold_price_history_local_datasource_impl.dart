import 'package:hive/hive.dart';

import 'package:shwe_tin/core/error/exception.dart';
import 'package:shwe_tin/features/prices/data/datasources/gold_price_history_local_datasource.dart';
import 'package:shwe_tin/features/prices/data/models/gold_price_history_entry_model.dart';

class GoldPriceHistoryLocalDatasourceImpl
    implements GoldPriceHistoryLocalDatasource {
  GoldPriceHistoryLocalDatasourceImpl(this._box);

  final Box<GoldPriceHistoryEntryModel> _box;

  @override
  Future<List<GoldPriceHistoryEntryModel>> getEntries() async {
    try {
      return _box.values.toList();
    } catch (error) {
      throw ServerException(message: error.toString());
    }
  }

  @override
  Future<void> saveEntries(List<GoldPriceHistoryEntryModel> entries) async {
    try {
      await _box.putAll({for (final entry in entries) entry.id: entry});
    } catch (error) {
      throw ServerException(message: error.toString());
    }
  }

  @override
  Future<void> deleteEntries(List<String> ids) async {
    try {
      await _box.deleteAll(ids);
    } catch (error) {
      throw ServerException(message: error.toString());
    }
  }
}
