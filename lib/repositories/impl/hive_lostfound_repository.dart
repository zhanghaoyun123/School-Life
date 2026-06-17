// Hive 实现：LostFoundRepository
import 'package:hive/hive.dart';

import '../../data/hive_init.dart';
import '../../models/lostfound.dart';
import '../lostfound_repository.dart';

class HiveLostFoundRepository implements LostFoundRepository {
  Box<LostFound> get _box => Hive.box<LostFound>(HiveBoxes.lostFound);

  @override
  Future<List<LostFound>> getAll() async {
    final list = _box.values.toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<List<LostFound>> getByType(String type) async {
    final list = _box.values.where((e) => e.type == type).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<LostFound?> getById(String id) async {
    return _box.get(id);
  }

  @override
  Future<void> save(LostFound item) async {
    await _box.put(item.id, item);
  }

  @override
  Future<void> delete(String id) async {
    await _box.delete(id);
  }
}
