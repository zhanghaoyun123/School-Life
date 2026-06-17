// 公告模型（typeId: 5）
import 'dart:convert';

import 'package:hive/hive.dart';

part 'notice.g.dart';

@HiveType(typeId: 5)
class Notice extends HiveObject {
  /// ID（主键）
  @HiveField(0)
  String id;

  /// 标题
  @HiveField(1)
  String title;

  /// 正文
  @HiveField(2)
  String content;

  /// 分类: 重要/普通/紧急/活动
  @HiveField(3)
  String category;

  /// 发布部门
  @HiveField(4)
  String publisher;

  /// 发布时间
  @HiveField(5)
  DateTime publishDate;

  /// 阅读数
  @HiveField(6)
  int viewCount;

  /// 是否置顶
  @HiveField(7)
  bool pinned;

  Notice({
    required this.id,
    required this.title,
    required this.content,
    this.category = '普通',
    this.publisher = '校务办公室',
    required this.publishDate,
    this.viewCount = 0,
    this.pinned = false,
  });

  /// 获取用于列表展示的摘要文本（自动处理 JSON 占位符）
  String get displaySummary {
    if (content.startsWith('{')) {
      try {
        final map = jsonDecode(content) as Map<String, dynamic>;
        if (map.containsKey('url') && map.containsKey('loaded')) {
          return '来自学校后勤网站 - 点击查看详情';
        }
      } catch (_) {}
    }
    return content;
  }
}
