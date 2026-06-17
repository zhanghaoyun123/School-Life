// 鉴权仓库抽象接口
// 业务层（auth_provider / page）只依赖本接口
// 当前默认实现：HiveAuthRepository（本地）
// 未来可切换：EmasAuthRepository（阿里云）
import '../models/user.dart';

/// 鉴权结果封装
class AuthResult {
  final bool success;
  final String? message;
  final User? user;

  const AuthResult({required this.success, this.message, this.user});
}

/// 鉴权仓库接口
abstract class AuthRepository {
  /// 用学号 + 密码登录
  Future<AuthResult> login({
    required String studentId,
    required String password,
  });

  /// 修改密码（要求传入原密码）
  Future<AuthResult> changePassword({
    required String studentId,
    required String oldPassword,
    required String newPassword,
  });

  /// 登出（清除本地会话）
  Future<void> logout();

  /// 读取当前登录用户（可能为 null）
  Future<User?> currentUser();

  /// 当前用户是否必须修改默认密码
  Future<bool> mustChangePassword();
}
