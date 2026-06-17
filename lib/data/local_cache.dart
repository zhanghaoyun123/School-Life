// 本地缓存工具：会话（当前登录用户 ID）+ 当前用户读取
// 业务层请走 AuthRepository，本类仅作为底层无依赖读取。
import 'package:hive/hive.dart';
import '../models/user.dart';
import 'hive_init.dart';

/// 本地缓存工具（无业务语义）
class LocalCache {
  LocalCache._();

  static Box<User> get _users => Hive.box<User>(HiveBoxes.users);
  static Box<String> get _session => Hive.box<String>(HiveBoxes.session);

  /// session box 中当前学生 ID 的 key
  static const String _kCurrentStudentId = 'current_student_id';

  /// 读取当前登录学号（null 表示未登录）
  static String? getCurrentStudentId() => _session.get(_kCurrentStudentId);

  /// 设置 / 清除当前登录学号
  static Future<void> setCurrentStudentId(String? id) async {
    if (id == null) {
      await _session.delete(_kCurrentStudentId);
    } else {
      await _session.put(_kCurrentStudentId, id);
    }
  }

  /// 读取当前登录 User 完整对象（依赖 session 中的 ID）
  static User? getCurrentUser() {
    final id = getCurrentStudentId();
    if (id == null) return null;
    return _users.get(id);
  }

  /// 根据学号取 User（不存在返回 null）
  static User? getUserByStudentId(String studentId) => _users.get(studentId);
}
