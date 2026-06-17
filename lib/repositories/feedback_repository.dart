// 反馈仓库抽象接口
// 当前课程作业版直接存 Hive，未来接入 EMAS 时切换为云端。

class FeedbackEntry {
  final String id;
  final String studentId;
  final String type; // bug / suggestion / other
  final String content;
  final String contact;
  final DateTime createdAt;

  const FeedbackEntry({
    required this.id,
    required this.studentId,
    required this.type,
    required this.content,
    required this.contact,
    required this.createdAt,
  });
}

abstract class FeedbackRepository {
  /// 提交反馈
  Future<void> submit(FeedbackEntry entry);

  /// 列出某用户提交过的反馈
  Future<List<FeedbackEntry>> getByStudent(String studentId);
}
