import 'package:hive/hive.dart';

part 'medicine.g.dart';

enum MedicineFrequency {
  everyDay,
  weekly,
  asNeeded,
}

@HiveType(typeId: 2)
class MedicineModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String dosage;

  @HiveField(3)
  final String scheduleTime;

  @HiveField(4)
  final bool reminderEnabled;

  @HiveField(5)
  final MedicineFrequency frequency;

  @HiveField(6)
  final bool taken;

  @HiveField(7)
  final DateTime? createdAt;

  @HiveField(8)
  final int timeMillis; // Time in milliseconds since midnight

  @HiveField(9)
  final int createdAtMillis; // Created at timestamp in milliseconds

  @HiveField(10)
  final int updatedAtMillis; // Updated at timestamp in milliseconds

  @HiveField(11)
  final bool isActive; // For soft delete

  @HiveField(12)
  final bool isSynced; // Track sync status

  MedicineModel({
    required this.id,
    required this.name,
    required this.dosage,
    required this.scheduleTime,
    required this.reminderEnabled,
    required this.frequency,
    required this.taken,
    this.createdAt,
    required this.timeMillis,
    required this.createdAtMillis,
    required this.updatedAtMillis,
    required this.isActive,
    this.isSynced = false,
  });

  MedicineModel copyWith({
    String? id,
    String? name,
    String? dosage,
    String? scheduleTime,
    bool? reminderEnabled,
    MedicineFrequency? frequency,
    bool? taken,
    DateTime? createdAt,
    int? timeMillis,
    int? createdAtMillis,
    int? updatedAtMillis,
    bool? isActive,
    bool? isSynced,
  }) {
    return MedicineModel(
      id: id ?? this.id,
      name: name ?? this.name,
      dosage: dosage ?? this.dosage,
      scheduleTime: scheduleTime ?? this.scheduleTime,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      frequency: frequency ?? this.frequency,
      taken: taken ?? this.taken,
      createdAt: createdAt ?? this.createdAt,
      timeMillis: timeMillis ?? this.timeMillis,
      createdAtMillis: createdAtMillis ?? this.createdAtMillis,
      updatedAtMillis: updatedAtMillis ?? this.updatedAtMillis,
      isActive: isActive ?? this.isActive,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  // Convert to Firestore map
  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'name': name,
      'dosage': dosage,
      'scheduleTime': scheduleTime,
      'reminderEnabled': reminderEnabled,
      'frequency': frequency.index,
      'taken': taken,
      'timeMillis': timeMillis,
      'createdAtMillis': createdAtMillis,
      'updatedAtMillis': updatedAtMillis,
      'isActive': isActive,
    };
  }

  // Create from Firestore map
  factory MedicineModel.fromFirestore(Map<String, dynamic> map) {
    return MedicineModel(
      id: map['id'] as String,
      name: map['name'] as String,
      dosage: map['dosage'] as String,
      scheduleTime: map['scheduleTime'] as String,
      reminderEnabled: map['reminderEnabled'] as bool,
      frequency: MedicineFrequency.values[map['frequency'] as int],
      taken: map['taken'] as bool,
      timeMillis: map['timeMillis'] as int,
      createdAtMillis: map['createdAtMillis'] as int,
      updatedAtMillis: map['updatedAtMillis'] as int,
      isActive: map['isActive'] as bool,
      isSynced: true,
    );
  }

  @override
  String toString() {
    return 'MedicineModel(id: $id, name: $name, isActive: $isActive, isSynced: $isSynced)';
  }
}

class MedicineFrequencyAdapter extends TypeAdapter<MedicineFrequency> {
  @override
  final int typeId = 1;

  @override
  MedicineFrequency read(BinaryReader reader) {
    final index = reader.readByte();
    return MedicineFrequency.values[index];
  }

  @override
  void write(BinaryWriter writer, MedicineFrequency obj) {
    writer.writeByte(obj.index);
  }
}
