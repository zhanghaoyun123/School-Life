// 个人中心状态管理：ProfileState + ProfileNotifier
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user.dart';
import 'auth_provider.dart';
import 'repository_providers.dart';

// ─── 状态 ───
abstract class ProfileState {}

class ProfileInitial extends ProfileState {}

class ProfileLoading extends ProfileState {}

class ProfileLoaded extends ProfileState {
  final User user;
  ProfileLoaded(this.user);
}

class ProfileError extends ProfileState {
  final String message;
  ProfileError(this.message);
}

// ─── Notifier ───
final profileProvider =
    StateNotifierProvider<ProfileNotifier, ProfileState>((ref) {
  return ProfileNotifier(ref);
});

class ProfileNotifier extends StateNotifier<ProfileState> {
  final Ref _ref;

  ProfileNotifier(this._ref) : super(ProfileInitial());

  /// 加载当前用户资料
  Future<void> loadProfile() async {
    final user = _ref.read(authProvider).user;
    if (user != null) {
      state = ProfileLoaded(user);
    } else {
      state = ProfileError('未登录');
    }
  }

  /// 更新用户资料
  Future<void> updateProfile(User updated) async {
    state = ProfileLoading();
    try {
      await _ref.read(userRepositoryProvider).save(updated);
      await _ref.read(authProvider.notifier).refreshUser();
      state = ProfileLoaded(updated);
    } catch (e) {
      state = ProfileError('保存失败: $e');
    }
  }

  /// 退出登录
  Future<void> logout() async {
    await _ref.read(authProvider.notifier).logout();
    state = ProfileInitial();
  }
}