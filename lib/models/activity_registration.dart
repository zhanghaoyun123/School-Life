// 活动报名记录（typeId: 6）
import 'package:hive/hive.dart';

part 'activity_registration.g.dart';

@HiveType(typeId: 6)
class ActivityRegistration extends HiveObject {
  /// UUID（主键）
  @HiveField(0)
  String id;

  /// 活动 ID
  @HiveField(1)
  String activityId;

  /// 报名人学号
  @HiveField(2)
  String studentId;

  /// 报名人姓名
  @HiveField(3)
  String studentName;

  /// 联系电话
  @HiveField(4)
  String phone;

  /// 备注
  @HiveField(5)
  String note;

  /// 报名时间
  @HiveField(6)
  DateTime registeredAt;

  ActivityRegistration({
    required this.id,
    required this.activityId,
    required this.studentId,
    required this.studentName,
    required this.phone,
    this.note = '',
    DateTime? registeredAt,
  }) : registeredAt = registeredAt ?? DateTime.now();
}
