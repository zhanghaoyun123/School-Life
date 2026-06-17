// 失物招领/二手状态管理：LostFoundList + LostFoundForm
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/lostfound.dart';
import '../utils/status_helper.dart';
import 'repository_providers.dart';

// ─── 列表状态 ───
abstract class LostFoundListState {}

class LostFoundListInitial extends LostFoundListState {}

class LostFoundListLoading extends LostFoundListState {}

class LostFoundListLoaded extends LostFoundListState {
  final List<LostFound> items;
  LostFoundListLoaded(this.items);
}

class LostFoundListError extends LostFoundListState {
  final String message;
  LostFoundListError(this.message);
}

// ─── 表单状态 ───
abstract class LostFoundFormState {}

class LostFoundFormInitial extends LostFoundFormState {}

class LostFoundFormSubmitting extends LostFoundFormState {}

class LostFoundFormSuccess extends LostFoundFormState {}

class LostFoundFormError extends LostFoundFormState {
  final String message;
  LostFoundFormError(this.message);
}

// ─── 列表 Notifier ───
final lostFoundListProvider =
    StateNotifierProvider<LostFoundListNotifier, LostFoundListState>((ref) {
  return LostFoundListNotifier(ref);
});

class LostFoundListNotifier extends StateNotifier<LostFoundListState> {
  final Ref _ref;

  LostFoundListNotifier(this._ref) : super(LostFoundListInitial());

  /// 加载全部
  Future<void> loadAll() async {
    state = LostFoundListLoading();
    try {
      final repo = _ref.read(lostFoundRepositoryProvider);
      final list = await repo.getAll();
      state = LostFoundListLoaded(list);
    } catch (e) {
      state = LostFoundListError('加载失败: $e');
    }
  }

  /// 按类型加载
  Future<void> loadByType(String type) async {
    state = LostFoundListLoading();
    try {
      final repo = _ref.read(lostFoundRepositoryProvider);
      final list = await repo.getByType(type);
      state = LostFoundListLoaded(list);
    } catch (e) {
      state = LostFoundListError('加载失败: $e');
    }
  }

  /// 删除条目
  Future<bool> deleteItem(String id) async {
    try {
      final repo = _ref.read(lostFoundRepositoryProvider);
      await repo.delete(id);
      final current = state;
      if (current is LostFoundListLoaded) {
        final updated = current.items.where((e) => e.id != id).toList();
        state = LostFoundListLoaded(updated);
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  /// 更新列表中某条记录
  void updateItem(LostFound updated) {
    final current = state;
    if (current is LostFoundListLoaded) {
      final list = current.items.map((e) {
        return e.id == updated.id ? updated : e;
      }).toList();
      state = LostFoundListLoaded(list);
    }
  }
}

// ─── 表单 Notifier ───
final lostFoundFormProvider =
    StateNotifierProvider<LostFoundFormNotifier, LostFoundFormState>((ref) {
  return LostFoundFormNotifier(ref);
});

class LostFoundFormNotifier extends StateNotifier<LostFoundFormState> {
  final Ref _ref;

  LostFoundFormNotifier(this._ref) : super(LostFoundFormInitial());

  /// 提交条目
  Future<bool> submit(LostFound item) async {
    state = LostFoundFormSubmitting();
    try {
      final repo = _ref.read(lostFoundRepositoryProvider);
      await repo.save(item);
      state = LostFoundFormSuccess();
      return true;
    } catch (e) {
      state = LostFoundFormError('提交失败: $e');
      return false;
    }
  }

  /// 重置表单状态
  void reset() {
    state = LostFoundFormInitial();
  }
}

// ─── 工具函数 ───
String lostFoundTypeLabel(String type) {
  return StatusHelper.lostFoundTypeLabel(type);
}