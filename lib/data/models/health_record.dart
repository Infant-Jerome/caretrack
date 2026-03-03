import 'package:hive/hive.dart';

class HealthRecord extends HiveObject {
  final String id;
  final DateTime date;
  final double? bloodSugarPre;
  final double? bloodSugarPost;
  final int? bloodPressureSystolic;
  final int? bloodPressureDiastolic;
  final String? notes;

  HealthRecord({
    required this.id,
    required this.date,
    this.bloodSugarPre,
    this.bloodSugarPost,
    this.bloodPressureSystolic,
    this.bloodPressureDiastolic,
    this.notes,
  });

  HealthRecord copyWith({
    String? id,
    DateTime? date,
    double? bloodSugarPre,
    double? bloodSugarPost,
    int? bloodPressureSystolic,
    int? bloodPressureDiastolic,
    String? notes,
  }) {
    return HealthRecord(
      id: id ?? this.id,
      date: date ?? this.date,
      bloodSugarPre: bloodSugarPre ?? this.bloodSugarPre,
      bloodSugarPost: bloodSugarPost ?? this.bloodSugarPost,
      bloodPressureSystolic: bloodPressureSystolic ?? this.bloodPressureSystolic,
      bloodPressureDiastolic: bloodPressureDiastolic ?? this.bloodPressureDiastolic,
      notes: notes ?? this.notes,
    );
  }
}

class HealthRecordAdapter extends TypeAdapter<HealthRecord> {
  @override
  final int typeId = 3;

  @override
  HealthRecord read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return HealthRecord(
      id: fields[0] as String,
      date: fields[1] as DateTime,
      bloodSugarPre: fields[2] as double?,
      bloodSugarPost: fields[3] as double?,
      bloodPressureSystolic: fields[4] as int?,
      bloodPressureDiastolic: fields[5] as int?,
      notes: fields[6] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, HealthRecord obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.date)
      ..writeByte(2)
      ..write(obj.bloodSugarPre)
      ..writeByte(3)
      ..write(obj.bloodSugarPost)
      ..writeByte(4)
      ..write(obj.bloodPressureSystolic)
      ..writeByte(5)
      ..write(obj.bloodPressureDiastolic)
      ..writeByte(6)
      ..write(obj.notes);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HealthRecordAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
