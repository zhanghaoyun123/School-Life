// 首次启动种子数据导入
// 数据来源：assets/seed/*.json
// 业务层不要直接调用，应由 SeedDataInitializer 服务调度。
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:hive/hive.dart';

import '../models/activity.dart';
import '../models/lostfound.dart';
import '../models/notice.dart';
import '../models/user.dart';
import '../models/warranty.dart';
import 'hive_init.dart';

/// 种子数据工具
class SeedData {
  SeedData._();

  /// 种子数据版本号（用于未来 schema 变更时重置）
  static const String _kSeededFlag = 'seeded_v1';

  /// 计算密码 SHA-256 哈希
  static String hashPassword(String password) {
    return sha256.convert(utf8.encode(password)).toString();
  }

  /// 是否已经导入过（通过 users box 是否非空判断）
  static Future<bool> isSeeded() async {
    return Hive.box<User>(HiveBoxes.users).isNotEmpty;
  }

  /// 启动时调用：未导入则导入
  static Future<void> seedIfNeeded() async {
    if (await isSeeded()) return;
    await _seedUsers();
    // 公告不再使用种子数据，完全从学校后勤网站同步
    // await _seedNotices();
    await _seedActivities();
    await _seedLostFound();
    await _seedWarranties();
    await _markSeeded();
  }

  static Future<void> _markSeeded() async {
    final meta = Hive.box(HiveBoxes.meta);
    await meta.put(_kSeededFlag, DateTime.now().toIso8601String());
  }

  static Future<void> _seedUsers() async {
    final json = await rootBundle.loadString('assets/seed/users.json');
    final list = jsonDecode(json) as List<dynamic>;
    final box = Hive.box<User>(HiveBoxes.users);
    for (final raw in list) {
      final m = raw as Map<String, dynamic>;
      final idCardLast6 = m['idCardLast6'] as String;
      // 首次密码 = 身份证后 6 位（JSON 里的 passwordHash 仅作占位，重算）
      final passwordHash = hashPassword(idCardLast6);
      final user = User(
        studentId: m['studentId'] as String,
        name: m['name'] as String,
        idCardLast6: idCardLast6,
        passwordHash: passwordHash,
        phone: (m['phone'] as String?) ?? '',
        email: (m['email'] as String?) ?? '',
        department: (m['department'] as String?) ?? '',
        major: (m['major'] as String?) ?? '',
        grade: (m['grade'] as int?) ?? 2024,
        passwordChanged: (m['passwordChanged'] as bool?) ?? false,
      );
      await box.put(user.studentId, user);
    }
  }

  static Future<void> _seedNotices() async {
    final json = await rootBundle.loadString('assets/seed/notices.json');
    final list = jsonDecode(json) as List<dynamic>;
    final box = Hive.box<Notice>(HiveBoxes.notices);
    for (final raw in list) {
      final m = raw as Map<String, dynamic>;
      final notice = Notice(
        id: m['id'] as String,
        title: m['title'] as String,
        content: m['content'] as String,
        category: (m['category'] as String?) ?? '普通',
        publisher: (m['publisher'] as String?) ?? '校务办公室',
        publishDate: DateTime.parse(m['publishDate'] as String),
        pinned: (m['pinned'] as bool?) ?? false,
      );
      await box.put(notice.id, notice);
    }
  }

  static Future<void> _seedActivities() async {
    final json = await rootBundle.loadString('assets/seed/activities.json');
    final list = jsonDecode(json) as List<dynamic>;
    final box = Hive.box<Activity>(HiveBoxes.activities);
    for (final raw in list) {
      final m = raw as Map<String, dynamic>;
      final act = Activity(
        id: m['id'] as String,
        title: m['title'] as String,
        description: m['description'] as String,
        coverPath: (m['coverPath'] as String?) ?? '',
        location: m['location'] as String,
        startTime: DateTime.parse(m['startTime'] as String),
        endTime: DateTime.parse(m['endTime'] as String),
        maxParticipants: (m['maxParticipants'] as int?) ?? 0,
        currentParticipants: (m['currentParticipants'] as int?) ?? 0,
        organizer: (m['organizer'] as String?) ?? '',
        category: (m['category'] as String?) ?? '其他',
        status: (m['status'] as String?) ?? 'upcoming',
      );
      await box.put(act.id, act);
    }
  }

  static Future<void> _seedLostFound() async {
    final json = await rootBundle.loadString('assets/seed/lostfound.json');
    final list = jsonDecode(json) as List<dynamic>;
    final box = Hive.box<LostFound>(HiveBoxes.lostFound);
    for (final raw in list) {
      final m = raw as Map<String, dynamic>;
      final lf = LostFound(
        id: m['id'] as String,
        studentId: m['studentId'] as String,
        type: m['type'] as String,
        title: m['title'] as String,
        description: m['description'] as String,
        location: m['location'] as String,
        contact: m['contact'] as String,
        price: (m['price'] as num?)?.toDouble(),
        status: (m['status'] as String?) ?? 'open',
      );
      await box.put(lf.id, lf);
    }
  }

  static Future<void> _seedWarranties() async {
    final json = await rootBundle.loadString('assets/seed/warranties.json');
    final list = jsonDecode(json) as List<dynamic>;
    final box = Hive.box<Warranty>(HiveBoxes.warranties);
    for (final raw in list) {
      final m = raw as Map<String, dynamic>;
      final warranty = Warranty(
        id: m['id'] as String,
        studentId: m['studentId'] as String,
        assetName: m['assetName'] as String,
        assetCode: (m['assetCode'] as String?) ?? '',
        location: m['location'] as String,
        contact: (m['contact'] as String?) ?? '',
        phone: (m['phone'] as String?) ?? '',
        description: m['description'] as String,
        imagePath: (m['imagePath'] as String?) ?? '',
        status: (m['status'] as String?) ?? 'pending',
        handler: (m['handler'] as String?) ?? '',
        handlerNote: (m['handlerNote'] as String?) ?? '',
        deviceType: (m['deviceType'] as String?) ?? '其他',
        createdAt: DateTime.parse(m['createdAt'] as String),
      );
      await box.put(warranty.id, warranty);
    }
  }
}
