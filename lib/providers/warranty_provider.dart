// 资产保修状态管理：WarrantyList + WarrantyForm
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/warranty.dart';
import '../utils/status_helper.dart';
import 'repository_providers.dart';

// ─── 列表状态 ───
abstract class WarrantyListState {}

class WarrantyListInitial extends WarrantyListState {}

class WarrantyListLoading extends WarrantyListState {}

class WarrantyListLoaded extends WarrantyListState {
  final List<Warranty> warranties;
  WarrantyListLoaded(this.warranties);
}

class WarrantyListError extends WarrantyListState {
  final String message;
  WarrantyListError(this.message);
}

// ─── 表单状态 ───
abstract class WarrantyFormState {}

class WarrantyFormInitial extends WarrantyFormState {}

class WarrantyFormSubmitting extends WarrantyFormState {}

class WarrantyFormSuccess extends WarrantyFormState {}

class WarrantyFormError extends WarrantyFormState {
  final String message;
  WarrantyFormError(this.message);
}

// ─── 列表 Notifier ───
final warrantyListProvider =
    StateNotifierProvider<WarrantyListNotifier, WarrantyListState>((ref) {
  return WarrantyListNotifier(ref);
});

class WarrantyListNotifier extends StateNotifier<WarrantyListState> {
  final Ref _ref;

  WarrantyListNotifier(this._ref) : super(WarrantyListInitial());

  /// 按学生 ID 加载
  Future<void> loadByStudent(String studentId) async {
    state = WarrantyListLoading();
    try {
      final repo = _ref.read(warrantyRepositoryProvider);
      final list = await repo.getByStudent(studentId);
      state = WarrantyListLoaded(list);
    } catch (e) {
      state = WarrantyListError('加载报修列表失败: $e');
    }
  }

  /// 加载全部（管理员视角）
  Future<void> loadAll() async {
    state = WarrantyListLoading();
    try {
      final repo = _ref.read(warrantyRepositoryProvider);
      final list = await repo.getAll();
      state = WarrantyListLoaded(list);
    } catch (e) {
      state = WarrantyListError('加载报修列表失败: $e');
    }
  }

  /// 删除报修单
  Future<bool> deleteWarranty(String id) async {
    try {
      final repo = _ref.read(warrantyRepositoryProvider);
      await repo.delete(id);
      final current = state;
      if (current is WarrantyListLoaded) {
        final updated =
            current.warranties.where((w) => w.id != id).toList();
        state = WarrantyListLoaded(updated);
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  /// 更新列表中某条（用于取消状态等）
  void updateItem(Warranty updated) {
    final current = state;
    if (current is WarrantyListLoaded) {
      final list = current.warranties.map((w) {
        return w.id == updated.id ? updated : w;
      }).toList();
      state = WarrantyListLoaded(list);
    }
  }
}

// ─── 表单 Notifier ───
final warrantyFormProvider =
    StateNotifierProvider<WarrantyFormNotifier, WarrantyFormState>((ref) {
  return WarrantyFormNotifier(ref);
});

class WarrantyFormNotifier extends StateNotifier<WarrantyFormState> {
  final Ref _ref;

  WarrantyFormNotifier(this._ref) : super(WarrantyFormInitial());

  /// 提交报修单
  Future<bool> submit(Warranty warranty) async {
    state = WarrantyFormSubmitting();
    try {
      final repo = _ref.read(warrantyRepositoryProvider);
      await repo.save(warranty);
      state = WarrantyFormSuccess();
      return true;
    } catch (e) {
      state = WarrantyFormError('提交失败: $e');
      return false;
    }
  }

  /// 重置表单状态
  void reset() {
    state = WarrantyFormInitial();
  }

  /// 更新报修单（取消/编辑状态等）
  Future<bool> update(Warranty warranty) async {
    state = WarrantyFormSubmitting();
    try {
      final repo = _ref.read(warrantyRepositoryProvider);
      await repo.save(warranty);
      state = WarrantyFormSuccess();
      return true;
    } catch (e) {
      state = WarrantyFormError('更新失败: $e');
      return false;
    }
  }
}

// ─── 工具函数：状态码 → 中文 ───
String warrantyStatusLabel(String status) {
  return StatusHelper.warrantyLabel(status);
}