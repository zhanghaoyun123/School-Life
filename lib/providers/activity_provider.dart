// 活动状态管理：ActivityList + ActivityDetail
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/activity.dart';
import '../models/activity_registration.dart';
import '../utils/id_generator.dart';
import '../utils/status_helper.dart';
import 'auth_provider.dart';
import 'repository_providers.dart';

// ─── 报名操作状态 ───
abstract class ActivityRegistrationState {}

class RegistrationInitial extends ActivityRegistrationState {}

class RegistrationInProgress extends ActivityRegistrationState {}

class RegistrationSuccess extends ActivityRegistrationState {}

class RegistrationError extends ActivityRegistrationState {
  final String message;
  RegistrationError(this.message);
}

// ─── 列表状态 ───
abstract class ActivityListState {}

class ActivityListInitial extends ActivityListState {}

class ActivityListLoading extends ActivityListState {}

class ActivityListLoaded extends ActivityListState {
  final List<Activity> activities;
  ActivityListLoaded(this.activities);
}

class ActivityListError extends ActivityListState {
  final String message;
  ActivityListError(this.message);
}

// ─── 详情状态 ───
abstract class ActivityDetailState {}

class ActivityDetailInitial extends ActivityDetailState {}

class ActivityDetailLoading extends ActivityDetailState {}

class ActivityDetailLoaded extends ActivityDetailState {
  final Activity activity;
  final bool isRegistered;
  final String? registrationId;
  ActivityDetailLoaded(
    this.activity, {
    this.isRegistered = false,
    this.registrationId,
  });
}

class ActivityDetailError extends ActivityDetailState {
  final String message;
  ActivityDetailError(this.message);
}

// ─── 列表 Notifier ───
final activityListProvider =
    StateNotifierProvider<ActivityListNotifier, ActivityListState>((ref) {
  return ActivityListNotifier(ref);
});

class ActivityListNotifier extends StateNotifier<ActivityListState> {
  final Ref _ref;

  ActivityListNotifier(this._ref) : super(ActivityListInitial());

  /// 加载全部活动
  Future<void> loadAll() async {
    state = ActivityListLoading();
    try {
      final repo = _ref.read(activityRepositoryProvider);
      final list = await repo.getAll();
      state = ActivityListLoaded(list);
    } catch (e) {
      state = ActivityListError('加载活动列表失败: $e');
    }
  }

  /// 按状态筛选
  Future<void> loadByStatus(String? status) async {
    state = ActivityListLoading();
    try {
      final repo = _ref.read(activityRepositoryProvider);
      final list = await repo.getAll();
      if (status == null || status.isEmpty) {
        state = ActivityListLoaded(list);
      } else {
        final filtered = list.where((a) => a.status == status).toList();
        state = ActivityListLoaded(filtered);
      }
    } catch (e) {
      state = ActivityListError('加载活动列表失败: $e');
    }
  }

  /// 下拉刷新
  Future<void> refresh() async {
    final current = state;
    if (current is ActivityListLoaded) {
      // 保持当前筛选条件，简单重新加载全部再筛
      try {
        final repo = _ref.read(activityRepositoryProvider);
        final list = await repo.getAll();
        state = ActivityListLoaded(list);
      } catch (e) {
        // 不清除已有数据
      }
    } else {
      await loadAll();
    }
  }
}

// ─── 详情 Notifier (family: 按 id) ───
final activityDetailProvider = StateNotifierProvider.family<
    ActivityDetailNotifier, ActivityDetailState, String>((ref, id) {
  return ActivityDetailNotifier(ref, id);
});

class ActivityDetailNotifier extends StateNotifier<ActivityDetailState> {
  final Ref _ref;
  final String _activityId;

  ActivityDetailNotifier(this._ref, this._activityId)
      : super(ActivityDetailInitial());

  /// 加载活动详情
  Future<void> loadById() async {
    state = ActivityDetailLoading();
    try {
      final repo = _ref.read(activityRepositoryProvider);
      final activity = await repo.getById(_activityId);
      if (activity == null) {
        state = ActivityDetailError('活动不存在');
        return;
      }

      // 检查当前用户是否已报名
      final auth = _ref.read(authProvider);
      final studentId = auth.user?.studentId ?? '';

      ActivityRegistration? reg;
      if (studentId.isNotEmpty) {
        reg = await repo.getMyRegistration(
          activityId: _activityId,
          studentId: studentId,
        );
      }

      state = ActivityDetailLoaded(
        activity,
        isRegistered: reg != null,
        registrationId: reg?.id,
      );
    } catch (e) {
      state = ActivityDetailError('加载活动详情失败: $e');
    }
  }

  /// 报名
  Future<bool> register() async {
    final auth = _ref.read(authProvider);
    final user = auth.user;
    if (user == null) return false;

    try {
      final repo = _ref.read(activityRepositoryProvider);

      final reg = ActivityRegistration(
        id: IdGenerator.generate(),
        activityId: _activityId,
        studentId: user.studentId,
        studentName: user.name,
        phone: user.phone,
      );

      await repo.register(reg);

      // 刷新详情
      final activity = await repo.getById(_activityId);
      if (activity != null) {
        state = ActivityDetailLoaded(
          activity,
          isRegistered: true,
          registrationId: reg.id,
        );
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  /// 取消报名
  Future<bool> unregister() async {
    final current = state;
    if (current is! ActivityDetailLoaded || !current.isRegistered) {
      return false;
    }

    final regId = current.registrationId;
    if (regId == null) return false;

    try {
      final repo = _ref.read(activityRepositoryProvider);
      await repo.cancelRegistration(regId);

      // 刷新详情
      final activity = await repo.getById(_activityId);
      if (activity != null) {
        state = ActivityDetailLoaded(
          activity,
          isRegistered: false,
          registrationId: null,
        );
      }
      return true;
    } catch (e) {
      return false;
    }
  }
}

// ─── 工具函数：状态码 → 中文 ───
String activityStatusLabel(String status) {
  return StatusHelper.activityLabel(status);
}