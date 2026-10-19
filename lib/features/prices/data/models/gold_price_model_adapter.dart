import 'package:hive/hive.dart';

import 'package:shwe_tin/features/prices/data/models/gold_price_model.dart';

/// Manual Hive adapter. `project-rules.md` forbids generated `.g.dart` files.
class GoldPriceModelAdapter extends TypeAdapter<GoldPriceModel> {
  @override
  final int typeId = 0;

  @override
  GoldPriceModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (var i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };

    return GoldPriceModel(
      id: fields[0] as String,
      marketType: fields[1] as String,
      goldGrade: fields[2] as String,
      buyPrice: (fields[3] as num).toDouble(),
      sellPrice: (fields[4] as num).toDouble(),
      currency: fields[5] as String,
      unit: fields[6] as String,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(fields[7] as int),
      previousBuyPrice: (fields[8] as num?)?.toDouble(),
      previousSellPrice: (fields[9] as num?)?.toDouble(),
    );
  }

  @override
  void write(BinaryWriter writer, GoldPriceModel obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.marketType)
      ..writeByte(2)
      ..write(obj.goldGrade)
      ..writeByte(3)
      ..write(obj.buyPrice)
      ..writeByte(4)
      ..write(obj.sellPrice)
      ..writeByte(5)
      ..write(obj.currency)
      ..writeByte(6)
      ..write(obj.unit)
      ..writeByte(7)
      ..write(obj.updatedAt.millisecondsSinceEpoch)
      ..writeByte(8)
      ..write(obj.previousBuyPrice)
      ..writeByte(9)
      ..write(obj.previousSellPrice);
  }
}
