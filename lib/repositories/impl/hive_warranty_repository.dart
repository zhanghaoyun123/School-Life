// Hive 实现：WarrantyRepository
import 'package:hive/hive.dart';

import '../../data/hive_init.dart';
import '../../models/warranty.dart';
import '../warranty_repository.dart';

class HiveWarrantyRepository implements WarrantyRepository {
  Box<Warranty> get _box => Hive.box<Warranty>(HiveBoxes.warranties);

  @override
  Future<List<Warranty>> getByStudent(String studentId) async {
    final list = _box.values.where((w) => w.studentId == studentId).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<List<Warranty>> getAll() async {
    final list = _box.values.toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<Warranty?> getById(String id) async {
    return _box.get(id);
  }

  @override
  Future<void> save(Warranty item) async {
    await _box.put(item.id, item);
  }

  @override
  Future<void> delete(String id) async {
    await _box.delete(id);
  }
}
