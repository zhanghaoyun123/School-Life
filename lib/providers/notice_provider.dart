// 公告状态管理：NoticeList + NoticeDetail
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/notice.dart';
import '../services/notice_sync_service.dart';
import 'repository_providers.dart';

// ─── 列表状态 ───
abstract class NoticeListState {}

class NoticeListInitial extends NoticeListState {}

class NoticeListLoading extends NoticeListState {}

class NoticeListLoaded extends NoticeListState {
  final List<Notice> notices;
  final String? filterType;
  NoticeListLoaded(this.notices, {this.filterType});
}

class NoticeListError extends NoticeListState {
  final String message;
  NoticeListError(this.message);
}

// ─── 详情状态 ───
abstract class NoticeDetailState {}

class NoticeDetailInitial extends NoticeDetailState {}

class NoticeDetailLoading extends NoticeDetailState {}

class NoticeDetailLoaded extends NoticeDetailState {
  final Notice notice;
  NoticeDetailLoaded(this.notice);
}

class NoticeDetailError extends NoticeDetailState {
  final String message;
  NoticeDetailError(this.message);
}

// ─── 列表 Notifier ───
final noticeListProvider =
    StateNotifierProvider<NoticeListNotifier, NoticeListState>((ref) {
  return NoticeListNotifier(ref);
});

class NoticeListNotifier extends StateNotifier<NoticeListState> {
  final Ref _ref;

  NoticeListNotifier(this._ref) : super(NoticeListInitial());

  /// 加载全部公告（按置顶 + 时间倒序，由 repo 保证排序）
  Future<void> loadAll() async {
    state = NoticeListLoading();
    try {
      final repo = _ref.read(noticeRepositoryProvider);
      final list = await repo.getAll();
      state = NoticeListLoaded(list);
    } catch (e) {
      state = NoticeListError('加载公告列表失败: $e');
    }
  }

  /// 按类型过滤加载
  Future<void> loadByType(String type) async {
    state = NoticeListLoading();
    try {
      final repo = _ref.read(noticeRepositoryProvider);
      final list = await repo.getAll();
      // 按 category 字段过滤：type 参数值为 "紧急"/"普通"/"活动"
      final filtered = list.where((n) => n.category == type).toList();
      state = NoticeListLoaded(filtered, filterType: type);
    } catch (e) {
      state = NoticeListError('加载公告列表失败: $e');
    }
  }

  /// 下拉刷新（不清空已有数据）
  Future<void> refresh() async {
    final currentFilter = state is NoticeListLoaded
        ? (state as NoticeListLoaded).filterType
        : null;

    try {
      final repo = _ref.read(noticeRepositoryProvider);
      final list = await repo.getAll();
      if (currentFilter != null) {
        final filtered = list.where((n) => n.category == currentFilter).toList();
        state = NoticeListLoaded(filtered, filterType: currentFilter);
      } else {
        state = NoticeListLoaded(list);
      }
    } catch (e) {
      if (state is! NoticeListLoaded) {
        state = NoticeListError('刷新公告列表失败: $e');
      }
    }
  }

  /// 从学校后勤网站同步公告
  Future<void> syncFromWeb() async {
    try {
      final syncService = _ref.read(noticeSyncServiceProvider);
      final repo = _ref.read(noticeRepositoryProvider);
      final newCount = await syncService.sync(repo);
      // 同步完成后刷新列表
      await refresh();
      // log: newCount 条新公告已同步
    } catch (e) {
      // 同步失败不打断用户，静默处理
    }
  }
}

// ─── 详情 Notifier ───
final noticeDetailProvider = StateNotifierProvider.family<
    NoticeDetailNotifier, NoticeDetailState, String>((ref, id) {
  return NoticeDetailNotifier(ref, id);
});

class NoticeDetailNotifier extends StateNotifier<NoticeDetailState> {
  final Ref _ref;
  final String _id;

  NoticeDetailNotifier(this._ref, this._id) : super(NoticeDetailInitial()) {
    load();
  }

  Future<void> load() async {
    state = NoticeDetailLoading();
    try {
      final repo = _ref.read(noticeRepositoryProvider);
      final notice = await repo.getById(_id);
      if (notice != null) {
        state = NoticeDetailLoaded(notice);
      } else {
        state = NoticeDetailError('公告不存在');
      }
    } catch (e) {
      state = NoticeDetailError('加载公告详情失败: $e');
    }
  }
}