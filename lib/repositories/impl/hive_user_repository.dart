// Hive 实现：UserRepository
import 'package:hive/hive.dart';

import '../../data/hive_init.dart';
import '../../models/user.dart';
import '../user_repository.dart';

class HiveUserRepository implements UserRepository {
  Box<User> get _box => Hive.box<User>(HiveBoxes.users);

  @override
  Future<User?> getById(String studentId) async {
    return _box.get(studentId);
  }

  @override
  Future<List<User>> getAll() async {
    return _box.values.toList();
  }

  @override
  Future<void> save(User user) async {
    await _box.put(user.studentId, user);
  }

  @override
  Future<void> delete(String studentId) async {
    await _box.delete(studentId);
  }
}
