// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_stats.dart';

class UserStatsModelAdapter extends TypeAdapter<UserStatsModel> {
  @override
  final int typeId = 3;

  @override
  UserStatsModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserStatsModel(
      healthStability: fields[0] as int,
      totalMissed: fields[1] as int,
      totalTaken: fields[2] as int,
      updatedAtMillis: fields[3] as int,
    );
  }

  @override
  void write(BinaryWriter writer, UserStatsModel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.healthStability)
      ..writeByte(1)
      ..write(obj.totalMissed)
      ..writeByte(2)
      ..write(obj.totalTaken)
      ..writeByte(3)
      ..write(obj.updatedAtMillis);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserStatsModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
