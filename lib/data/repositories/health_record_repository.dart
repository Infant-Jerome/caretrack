import 'package:hive/hive.dart';
import '../models/health_record.dart';

class HealthRecordRepository {
  static const String _boxName = 'health_records';

  Box<HealthRecord>? _box;

  Future<Box<HealthRecord>> get box async {
    _box ??= await Hive.openBox<HealthRecord>(_boxName);
    return _box!;
  }

  Future<List<HealthRecord>> getAll() async {
    final b = await box;
    final records = b.values.toList();
    records.sort((a, b) => b.date.compareTo(a.date));
    return records;
  }

  Future<HealthRecord?> getById(String id) async {
    final b = await box;
    return b.get(id);
  }

  Future<HealthRecord?> getByDate(DateTime date) async {
    final b = await box;
    try {
      return b.values.firstWhere(
        (r) => r.date.year == date.year && r.date.month == date.month && r.date.day == date.day,
      );
    } catch (_) {
      return null;
    }
  }

  Future<List<HealthRecord>> getByDateRange(DateTime start, DateTime end) async {
    final b = await box;
    return b.values.where((r) => r.date.isAfter(start) && r.date.isBefore(end)).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  Future<void> add(HealthRecord record) async {
    final b = await box;
    await b.put(record.id, record);
  }

  Future<void> update(HealthRecord record) async {
    final b = await box;
    await b.put(record.id, record);
  }

  Future<void> delete(String id) async {
    final b = await box;
    await b.delete(id);
  }

  Future<void> deleteAll() async {
    final b = await box;
    await b.clear();
  }
}
