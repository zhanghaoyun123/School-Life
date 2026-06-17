import 'package:hive/hive.dart';

part 'warranty.g.dart';

@HiveType(typeId: 2)
class Warranty extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String studentId;

  @HiveField(2)
  String assetName;

  @HiveField(3)
  String assetCode;

  @HiveField(4)
  String location;

  @HiveField(5)
  String contact;

  @HiveField(6)
  String phone;

  @HiveField(7)
  String description;

  @HiveField(8)
  String imagePath;

  @HiveField(9)
  String status;

  @HiveField(10)
  String handler;

  @HiveField(11)
  String handlerNote;

  @HiveField(12)
  DateTime createdAt;

  @HiveField(13)
  DateTime? updatedAt;

  @HiveField(14)
  String deviceType;

  @HiveField(15)
  String reportTime;

  @HiveField(16)
  String name;

  @HiveField(17)
  String department;

  @HiveField(18)
  String campus;

  @HiveField(19)
  String assetCategory;

  @HiveField(20)
  String repairCategory;

  @HiveField(21)
  String storageLocation;

  @HiveField(22)
  String userName;

  @HiveField(23)
  String specification;

  @HiveField(24)
  String barcodeImagePath;

  @HiveField(25)
  String repairContent;

  @HiveField(26)
  String detailDescription;

  Warranty({
    required this.id,
    required this.studentId,
    required this.assetName,
    required this.assetCode,
    required this.location,
    required this.contact,
    required this.phone,
    required this.description,
    this.imagePath = '',
    this.status = 'pending',
    this.handler = '',
    this.handlerNote = '',
    this.deviceType = '其他',
    DateTime? createdAt,
    this.updatedAt,
    this.reportTime = '',
    this.name = '',
    this.department = '',
    this.campus = '郑州校区',
    this.assetCategory = '固定资产',
    this.repairCategory = '',
    this.storageLocation = '',
    this.userName = '',
    this.specification = '',
    this.barcodeImagePath = '',
    this.repairContent = '',
    this.detailDescription = '',
  }) : createdAt = createdAt ?? DateTime.now();
}