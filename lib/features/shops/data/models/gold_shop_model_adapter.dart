import 'package:hive/hive.dart';

import 'package:shwe_tin/features/shops/data/models/gold_shop_model.dart';

/// Manual Hive adapter. `project-rules.md` forbids generated `.g.dart` files.
class GoldShopModelAdapter extends TypeAdapter<GoldShopModel> {
  @override
  final int typeId = 1;

  @override
  GoldShopModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (var i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };

    return GoldShopModel(
      id: fields[0] as String,
      name: fields[1] as String,
      nameMy: (fields[7] as String?) ?? '',
      township: fields[2] as String,
      townshipMy: (fields[8] as String?) ?? '',
      address: fields[3] as String,
      addressMy: (fields[9] as String?) ?? '',
      phone: fields[4] as String,
      openingHours: fields[5] as String,
      imageUrl: fields[6] as String,
    );
  }

  @override
  void write(BinaryWriter writer, GoldShopModel obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.township)
      ..writeByte(3)
      ..write(obj.address)
      ..writeByte(4)
      ..write(obj.phone)
      ..writeByte(5)
      ..write(obj.openingHours)
      ..writeByte(6)
      ..write(obj.imageUrl)
      ..writeByte(7)
      ..write(obj.nameMy)
      ..writeByte(8)
      ..write(obj.townshipMy)
      ..writeByte(9)
      ..write(obj.addressMy);
  }
}
