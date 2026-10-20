import 'package:hive/hive.dart';

import 'package:shwe_tin/features/designs/data/models/gold_design_model.dart';

/// Manual Hive adapter. `project-rules.md` forbids generated `.g.dart` files.
class GoldDesignModelAdapter extends TypeAdapter<GoldDesignModel> {
  @override
  final int typeId = 2;

  @override
  GoldDesignModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (var i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };

    return GoldDesignModel(
      id: fields[0] as String,
      shopId: fields[1] as String,
      title: fields[2] as String,
      category: fields[3] as String,
      goldQuality: fields[4] as String,
      kyat: (fields[5] as num).toDouble(),
      pe: (fields[6] as num).toDouble(),
      yway: (fields[7] as num).toDouble(),
      wasteFeeNote: fields[8] as String,
      imageUrl: fields[9] as String,
      isFavorite: fields[10] as bool,
      // Added after the first release: older records simply default to zero
      // and are upgraded by LocalDataSeeder.
      alotKyayKyat: (fields[11] as num?)?.toDouble() ?? 0,
      alotKyayPe: (fields[12] as num?)?.toDouble() ?? 0,
      alotKyayYway: (fields[13] as num?)?.toDouble() ?? 0,
      lattKhaMmk: (fields[14] as num?)?.toDouble() ?? 0,
      // Added with the en/my language switcher.
      titleMy: (fields[15] as String?) ?? '',
    );
  }

  @override
  void write(BinaryWriter writer, GoldDesignModel obj) {
    writer
      ..writeByte(16)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.shopId)
      ..writeByte(2)
      ..write(obj.title)
      ..writeByte(3)
      ..write(obj.category)
      ..writeByte(4)
      ..write(obj.goldQuality)
      ..writeByte(5)
      ..write(obj.kyat)
      ..writeByte(6)
      ..write(obj.pe)
      ..writeByte(7)
      ..write(obj.yway)
      ..writeByte(8)
      ..write(obj.wasteFeeNote)
      ..writeByte(9)
      ..write(obj.imageUrl)
      ..writeByte(10)
      ..write(obj.isFavorite)
      ..writeByte(11)
      ..write(obj.alotKyayKyat)
      ..writeByte(12)
      ..write(obj.alotKyayPe)
      ..writeByte(13)
      ..write(obj.alotKyayYway)
      ..writeByte(14)
      ..write(obj.lattKhaMmk)
      ..writeByte(15)
      ..write(obj.titleMy);
  }
}
