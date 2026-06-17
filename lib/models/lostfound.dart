// 失物招领/二手模型（typeId: 3）
import 'package:hive/hive.dart';

part 'lostfound.g.dart';

@HiveType(typeId: 3)
class LostFound extends HiveObject {
  /// UUID（主键）
  @HiveField(0)
  String id;

  /// 发布人学号
  @HiveField(1)
  String studentId;

  /// 类型: lost / found / secondhand
  @HiveField(2)
  String type;

  /// 标题
  @HiveField(3)
  String title;

  /// 详细描述
  @HiveField(4)
  String description;

  /// 地点
  @HiveField(5)
  String location;

  /// 联系方式
  @HiveField(6)
  String contact;

  /// 图片路径
  @HiveField(7)
  String imagePath;

  /// 状态: open / closed
  @HiveField(8)
  String status;

  /// 二手价格（仅 secondhand 类型使用）
  @HiveField(9)
  double? price;

  /// 创建时间
  @HiveField(10)
  DateTime createdAt;

  LostFound({
    required this.id,
    required this.studentId,
    required this.type,
    required this.title,
    required this.description,
    required this.location,
    required this.contact,
    this.imagePath = '',
    this.status = 'open',
    this.price,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}
