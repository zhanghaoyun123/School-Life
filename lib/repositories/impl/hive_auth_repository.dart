// Hive 实现：AuthRepository
// 默认实现：本地 Hive + SHA-256
import 'package:hive/hive.dart';

import '../../data/hive_init.dart';
import '../../data/local_cache.dart';
import '../../data/seed_data.dart';
import '../../models/user.dart';
import '../auth_repository.dart';

class HiveAuthRepository implements AuthRepository {
  Box<User> get _users => Hive.box<User>(HiveBoxes.users);

  @override
  Future<AuthResult> login({
    required String studentId,
    required String password,
  }) async {
    final user = _users.get(studentId);
    if (user == null) {
      return const AuthResult(success: false, message: '学号不存在');
    }
    final hashed = SeedData.hashPassword(password);
    if (user.passwordHash != hashed) {
      return const AuthResult(success: false, message: '密码错误');
    }
    await LocalCache.setCurrentStudentId(studentId);
    return AuthResult(success: true, user: user);
  }

  @override
  Future<AuthResult> changePassword({
    required String studentId,
    required String oldPassword,
    required String newPassword,
  }) async {
    final user = _users.get(studentId);
    if (user == null) {
      return const AuthResult(success: false, message: '用户不存在');
    }
    final oldHashed = SeedData.hashPassword(oldPassword);
    if (user.passwordHash != oldHashed) {
      return const AuthResult(success: false, message: '原密码错误');
    }
    if (newPassword.length < 6) {
      return const AuthResult(success: false, message: '新密码至少 6 位');
    }
    user.passwordHash = SeedData.hashPassword(newPassword);
    user.passwordChanged = true;
    await user.save();
    return AuthResult(success: true, user: user);
  }

  @override
  Future<void> logout() async {
    await LocalCache.setCurrentStudentId(null);
  }

  @override
  Future<User?> currentUser() async {
    return LocalCache.getCurrentUser();
  }

  @override
  Future<bool> mustChangePassword() async {
    final u = await currentUser();
    return u != null && !u.passwordChanged;
  }
}
