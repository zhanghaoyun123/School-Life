// 鉴权状态（不可变）
import '../models/user.dart';

class AuthState {
  final User? user;
  final bool loading;
  final String? error;

  const AuthState({this.user, this.loading = false, this.error});

  AuthState copyWith({
    User? user,
    bool? loading,
    String? error,
    bool clearUser = false,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      loading: loading ?? this.loading,
      error: error,
    );
  }

  bool get isAuthenticated => user != null;

  /// 已登录但未修改过默认密码
  bool get mustChangePassword => user != null && !user!.passwordChanged;
}
