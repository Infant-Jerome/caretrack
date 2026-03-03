import 'package:hive/hive.dart';

part 'user_stats.g.dart';

@HiveType(typeId: 3)
class UserStatsModel extends HiveObject {
  @HiveField(0)
  final int healthStability;

  @HiveField(1)
  final int totalMissed;

  @HiveField(2)
  final int totalTaken;

  @HiveField(3)
  final int updatedAtMillis;

  UserStatsModel({
    required this.healthStability,
    required this.totalMissed,
    required this.totalTaken,
    required this.updatedAtMillis,
  });

  UserStatsModel copyWith({
    int? healthStability,
    int? totalMissed,
    int? totalTaken,
    int? updatedAtMillis,
  }) {
    return UserStatsModel(
      healthStability: healthStability ?? this.healthStability,
      totalMissed: totalMissed ?? this.totalMissed,
      totalTaken: totalTaken ?? this.totalTaken,
      updatedAtMillis: updatedAtMillis ?? this.updatedAtMillis,
    );
  }

  // Convert to Firestore map
  Map<String, dynamic> toFirestore() {
    return {
      'healthStability': healthStability,
      'totalMissed': totalMissed,
      'totalTaken': totalTaken,
      'updatedAtMillis': updatedAtMillis,
    };
  }

  // Create from Firestore map
  factory UserStatsModel.fromFirestore(Map<String, dynamic> map) {
    return UserStatsModel(
      healthStability: map['healthStability'] as int? ?? 100,
      totalMissed: map['totalMissed'] as int? ?? 0,
      totalTaken: map['totalTaken'] as int? ?? 0,
      updatedAtMillis: map['updatedAtMillis'] as int? ?? DateTime.now().millisecondsSinceEpoch,
    );
  }

  // Default stats for new users
  factory UserStatsModel.initial() {
    return UserStatsModel(
      healthStability: 100,
      totalMissed: 0,
      totalTaken: 0,
      updatedAtMillis: DateTime.now().millisecondsSinceEpoch,
    );
  }
}
