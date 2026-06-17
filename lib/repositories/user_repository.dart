// 用户仓库抽象接口
import '../models/user.dart';

abstract class UserRepository {
  /// 根据学号取用户
  Future<User?> getById(String studentId);

  /// 列出所有用户
  Future<List<User>> getAll();

  /// 保存 / 更新
  Future<void> save(User user);

  /// 删除
  Future<void> delete(String studentId);
}
