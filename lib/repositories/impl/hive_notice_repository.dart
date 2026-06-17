// Hive 实现：NoticeRepository
import 'package:hive/hive.dart';

import '../../data/hive_init.dart';
import '../../models/notice.dart';
import '../notice_repository.dart';

class HiveNoticeRepository implements NoticeRepository {
  Box<Notice> get _box => Hive.box<Notice>(HiveBoxes.notices);

  @override
  Future<List<Notice>> getAll() async {
    final list = _box.values.toList();
    list.sort((a, b) {
      if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
      return b.publishDate.compareTo(a.publishDate);
    });
    return list;
  }

  @override
  Future<Notice?> getById(String id) async {
    return _box.get(id);
  }

  @override
  Future<void> save(Notice notice) async {
    await _box.put(notice.id, notice);
  }

  @override
  Future<void> delete(String id) async {
    await _box.delete(id);
  }
}
