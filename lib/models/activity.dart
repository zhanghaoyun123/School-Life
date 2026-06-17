// 活动模型（typeId: 4）
import 'package:hive/hive.dart';

part 'activity.g.dart';

@HiveType(typeId: 4)
class Activity extends HiveObject {
  /// UUID（主键）
  @HiveField(0)
  String id;

  /// 活动标题
  @HiveField(1)
  String title;

  /// 活动详情
  @HiveField(2)
  String description;

  /// 封面图路径
  @HiveField(3)
  String coverPath;

  /// 活动地点
  @HiveField(4)
  String location;

  /// 开始时间
  @HiveField(5)
  DateTime startTime;

  /// 结束时间
  @HiveField(6)
  DateTime endTime;

  /// 最大报名人数（0 = 不限）
  @HiveField(7)
  int maxParticipants;

  /// 当前报名人数
  @HiveField(8)
  int currentParticipants;

  /// 主办方
  @HiveField(9)
  String organizer;

  /// 分类: 讲座/比赛/社团/体育/文艺
  @HiveField(10)
  String category;

  /// 状态: upcoming / ongoing / finished / cancelled
  @HiveField(11)
  String status;

  Activity({
    required this.id,
    required this.title,
    required this.description,
    this.coverPath = '',
    required this.location,
    required this.startTime,
    required this.endTime,
    this.maxParticipants = 0,
    this.currentParticipants = 0,
    this.organizer = '',
    this.category = '其他',
    this.status = 'upcoming',
  });
}
