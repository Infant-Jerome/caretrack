// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'medicine.dart';

class MedicineModelAdapter extends TypeAdapter<MedicineModel> {
  @override
  final int typeId = 2;

  @override
  MedicineModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MedicineModel(
      id: fields[0] as String,
      name: fields[1] as String,
      dosage: fields[2] as String,
      scheduleTime: fields[3] as String,
      reminderEnabled: fields[4] as bool,
      frequency: fields[5] as MedicineFrequency,
      taken: fields[6] as bool,
      createdAt: fields[7] as DateTime?,
      timeMillis: fields[8] as int,
      createdAtMillis: fields[9] as int,
      updatedAtMillis: fields[10] as int,
      isActive: fields[11] as bool,
      isSynced: fields[12] as bool? ?? false,
    );
  }

  @override
  void write(BinaryWriter writer, MedicineModel obj) {
    writer
      ..writeByte(13)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.dosage)
      ..writeByte(3)
      ..write(obj.scheduleTime)
      ..writeByte(4)
      ..write(obj.reminderEnabled)
      ..writeByte(5)
      ..write(obj.frequency)
      ..writeByte(6)
      ..write(obj.taken)
      ..writeByte(7)
      ..write(obj.createdAt)
      ..writeByte(8)
      ..write(obj.timeMillis)
      ..writeByte(9)
      ..write(obj.createdAtMillis)
      ..writeByte(10)
      ..write(obj.updatedAtMillis)
      ..writeByte(11)
      ..write(obj.isActive)
      ..writeByte(12)
      ..write(obj.isSynced);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MedicineModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
