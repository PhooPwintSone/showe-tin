import 'package:hive/hive.dart';

import 'package:shwe_tin/features/prices/data/models/gold_price_history_entry_model.dart';

/// Manual Hive adapter. `project-rules.md` forbids generated `.g.dart` files.
class GoldPriceHistoryEntryModelAdapter
    extends TypeAdapter<GoldPriceHistoryEntryModel> {
  @override
  final int typeId = 3;

  @override
  GoldPriceHistoryEntryModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (var i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };

    return GoldPriceHistoryEntryModel(
      id: fields[0] as String,
      date: DateTime.fromMillisecondsSinceEpoch(fields[1] as int),
      globalUsdPerOunce: (fields[2] as num).toDouble(),
      myanmar16PeYayMmk: (fields[3] as num).toDouble(),
      myanmar15PeYayMmk: (fields[4] as num).toDouble(),
    );
  }

  @override
  void write(BinaryWriter writer, GoldPriceHistoryEntryModel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.date.millisecondsSinceEpoch)
      ..writeByte(2)
      ..write(obj.globalUsdPerOunce)
      ..writeByte(3)
      ..write(obj.myanmar16PeYayMmk)
      ..writeByte(4)
      ..write(obj.myanmar15PeYayMmk);
  }
}
