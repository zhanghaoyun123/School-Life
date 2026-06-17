// Hive 实现：FeedbackRepository
// 课程作业版：把 FeedbackEntry 编码为 JSON 字符串，存入 AppMeta box
// 真实项目：调用 EMAS / 自建 API
import 'dart:convert';

import 'package:hive/hive.dart';

import '../../data/hive_init.dart';
import '../../models/app_meta.dart';
import '../feedback_repository.dart';

class HiveFeedbackRepository implements FeedbackRepository {
  static const String _kPrefix = 'feedback::';

  Box<AppMeta> get _box => Hive.box<AppMeta>(HiveBoxes.meta);

  @override
  Future<void> submit(FeedbackEntry entry) async {
    final meta = AppMeta(key: '$_kPrefix${entry.id}', value: jsonEncode({
          'id': entry.id,
          'studentId': entry.studentId,
          'type': entry.type,
          'content': entry.content,
          'contact': entry.contact,
          'createdAt': entry.createdAt.toIso8601String(),
        }));
    await _box.put(meta.key, meta);
  }

  @override
  Future<List<FeedbackEntry>> getByStudent(String studentId) async {
    final list = <FeedbackEntry>[];
    for (final m in _box.values) {
      if (!m.key.startsWith(_kPrefix)) continue;
      try {
        final j = jsonDecode(m.value) as Map<String, dynamic>;
        if (j['studentId'] != studentId) continue;
        list.add(FeedbackEntry(
          id: j['id'] as String,
          studentId: j['studentId'] as String,
          type: j['type'] as String,
          content: j['content'] as String,
          contact: j['contact'] as String,
          createdAt: DateTime.parse(j['createdAt'] as String),
        ));
      } catch (_) {
        // 忽略单条解析失败
      }
    }
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }
}
