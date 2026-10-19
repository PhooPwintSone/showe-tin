import 'package:shwe_tin/features/designs/data/models/gold_design_model.dart';

abstract interface class GoldDesignLocalDatasource {
  Future<List<GoldDesignModel>> getDesigns();

  Future<GoldDesignModel?> getDesignById(String designId);

  Future<void> saveDesign(GoldDesignModel design);
}
