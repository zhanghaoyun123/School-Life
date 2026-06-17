// 用户模型（typeId: 1）
import 'package:hive/hive.dart';

part 'user.g.dart';

@HiveType(typeId: 1)
class User extends HiveObject {
  /// 学号（主键）
  @HiveField(0)
  final String studentId;

  /// 姓名
  @HiveField(1)
  String name;

  /// 身份证后 6 位（首次密码）
  @HiveField(2)
  String idCardLast6;

  /// SHA-256 密码哈希
  @HiveField(3)
  String passwordHash;

  /// 手机号
  @HiveField(4)
  String phone;

  /// 邮箱
  @HiveField(5)
  String email;

  /// 院系
  @HiveField(6)
  String department;

  /// 专业
  @HiveField(7)
  String major;

  /// 年级
  @HiveField(8)
  int grade;

  /// 本地头像路径
  @HiveField(9)
  String avatarPath;

  /// 是否改过密码
  @HiveField(10)
  bool passwordChanged;

  /// 创建时间
  @HiveField(11)
  DateTime createdAt;

  User({
    required this.studentId,
    required this.name,
    required this.idCardLast6,
    required this.passwordHash,
    this.phone = '',
    this.email = '',
    this.department = '',
    this.major = '',
    this.grade = 2024,
    this.avatarPath = '',
    this.passwordChanged = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}
