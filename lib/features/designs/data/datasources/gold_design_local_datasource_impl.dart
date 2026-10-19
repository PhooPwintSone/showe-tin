import 'package:hive/hive.dart';

import 'package:shwe_tin/core/error/exception.dart';
import 'package:shwe_tin/features/designs/data/datasources/gold_design_local_datasource.dart';
import 'package:shwe_tin/features/designs/data/models/gold_design_model.dart';

class GoldDesignLocalDatasourceImpl implements GoldDesignLocalDatasource {
  GoldDesignLocalDatasourceImpl(this._box);

  final Box<GoldDesignModel> _box;

  @override
  Future<List<GoldDesignModel>> getDesigns() async {
    try {
      return _box.values.toList();
    } catch (error) {
      throw ServerException(message: error.toString());
    }
  }

  @override
  Future<GoldDesignModel?> getDesignById(String designId) async {
    try {
      return _box.get(designId);
    } catch (error) {
      throw ServerException(message: error.toString());
    }
  }

  @override
  Future<void> saveDesign(GoldDesignModel design) async {
    try {
      await _box.put(design.id, design);
    } catch (error) {
      throw ServerException(message: error.toString());
    }
  }
}
