// 业务层 Service：AuthService
// 内部只依赖 AuthRepository（不直接接触 Hive / dio）
import '../repositories/auth_repository.dart';
import '../repositories/user_repository.dart';

/// AuthService 是 AuthRepository 之上的薄封装，保留扩展空间
/// （如登录失败计数、密码强度校验等）
class AuthService {
  final AuthRepository _authRepo;
  final UserRepository _userRepo;

  AuthService({
    required AuthRepository authRepository,
    required UserRepository userRepository,
  })  : _authRepo = authRepository,
        _userRepo = userRepository;

  /// 暴露给上层用
  Future<AuthResult> login({
    required String studentId,
    required String password,
  }) {
    return _authRepo.login(studentId: studentId, password: password);
  }

  Future<AuthResult> changePassword({
    required String studentId,
    required String oldPassword,
    required String newPassword,
  }) {
    return _authRepo.changePassword(
      studentId: studentId,
      oldPassword: oldPassword,
      newPassword: newPassword,
    );
  }

  Future<void> logout() => _authRepo.logout();

  Future<bool> mustChangePassword() => _authRepo.mustChangePassword();

  /// 直接读取当前用户（用于刷新后强制更新 UI）
  Future<dynamic> currentUser() => _authRepo.currentUser();

  /// 用户信息更新（头像/手机/邮箱等）
  Future<void> updateProfile(dynamic user) async {
    await _userRepo.save(user);
  }
}
