// 鉴权状态管理：AuthNotifier + authProvider
// 业务层调用：ref.read(authProvider.notifier).login(...)
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/auth_repository.dart';
import 'auth_state.dart';
import 'repository_providers.dart';

/// authProvider 监听时触发路由守卫
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.read(authRepositoryProvider));
});

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repo;

  AuthNotifier(this._repo) : super(const AuthState()) {
    _bootstrap();
  }

  /// 启动时同步当前用户（用于持久登录）
  Future<void> _bootstrap() async {
    final user = await _repo.currentUser();
    if (user != null) {
      state = state.copyWith(user: user);
    }
  }

  /// 登录：成功返回 true
  Future<bool> login(String studentId, String password) async {
    state = state.copyWith(loading: true, error: null);
    final result = await _repo.login(
      studentId: studentId,
      password: password,
    );
    if (result.success) {
      state = state.copyWith(user: result.user, loading: false);
      return true;
    } else {
      state = state.copyWith(loading: false, error: result.message);
      return false;
    }
  }

  /// 修改密码：成功返回 true
  Future<bool> changePassword(String oldPwd, String newPwd) async {
    final user = state.user;
    if (user == null) return false;
    state = state.copyWith(loading: true, error: null);
    final result = await _repo.changePassword(
      studentId: user.studentId,
      oldPassword: oldPwd,
      newPassword: newPwd,
    );
    if (result.success) {
      state = state.copyWith(user: result.user, loading: false);
      return true;
    } else {
      state = state.copyWith(loading: false, error: result.message);
      return false;
    }
  }

  /// 登出
  Future<void> logout() async {
    await _repo.logout();
    state = const AuthState();
  }

  /// 用户信息变更后重新读取（修改个人资料等场景）
  Future<void> refreshUser() async {
    final user = await _repo.currentUser();
    state = state.copyWith(user: user);
  }
}
