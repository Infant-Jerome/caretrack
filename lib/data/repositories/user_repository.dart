import 'package:hive/hive.dart';
import '../models/user.dart';

class UserRepository {
  static const String _boxName = 'users';

  Box<User>? _box;

  Future<Box<User>> get box async {
    _box ??= await Hive.openBox<User>(_boxName);
    return _box!;
  }

  Future<List<User>> getAll() async {
    final b = await box;
    return b.values.toList();
  }

  Future<User?> getById(String id) async {
    final b = await box;
    return b.get(id);
  }

  Future<void> add(User user) async {
    final b = await box;
    await b.put(user.id, user);
  }

  Future<void> update(User user) async {
    final b = await box;
    await b.put(user.id, user);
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
