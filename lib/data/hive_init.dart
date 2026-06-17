// Hive 初始化：注册 Adapter + 打开 Box
// 调用方：main() 启动时 await initHive()
import 'package:hive_flutter/hive_flutter.dart';
import '../models/user.dart';
import '../models/warranty.dart';
import '../models/lostfound.dart';
import '../models/activity.dart';
import '../models/notice.dart';
import '../models/activity_registration.dart';
import '../models/app_meta.dart';

/// 所有 Hive Box 名称常量（避免散落字符串）
class HiveBoxes {
  HiveBoxes._();
  static const String users = 'users';
  static const String warranties = 'warranties';
  static const String lostFound = 'lostfound';
  static const String activities = 'activities';
  static const String notices = 'notices';
  static const String registrations = 'registrations';
  static const String meta = 'meta';
  static const String session = 'session';
}

/// 初始化 Hive：注册 Adapter + 打开所有 Box
/// 仅可在 main() 中调用一次。
Future<void> initHive() async {
  // 1. Hive 自身初始化
  await Hive.initFlutter();

  // 2. 注册所有 Adapter（typeId 不可重复，1-7 已分配）
  if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(UserAdapter());
  if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(WarrantyAdapter());
  if (!Hive.isAdapterRegistered(3)) Hive.registerAdapter(LostFoundAdapter());
  if (!Hive.isAdapterRegistered(4)) Hive.registerAdapter(ActivityAdapter());
  if (!Hive.isAdapterRegistered(5)) Hive.registerAdapter(NoticeAdapter());
  if (!Hive.isAdapterRegistered(6)) {
    Hive.registerAdapter(ActivityRegistrationAdapter());
  }
  if (!Hive.isAdapterRegistered(7)) Hive.registerAdapter(AppMetaAdapter());

  // 3. 打开所有 Box
  await Future.wait([
    Hive.openBox<User>(HiveBoxes.users),
    Hive.openBox<Warranty>(HiveBoxes.warranties),
    Hive.openBox<LostFound>(HiveBoxes.lostFound),
    Hive.openBox<Activity>(HiveBoxes.activities),
    Hive.openBox<Notice>(HiveBoxes.notices),
    Hive.openBox<ActivityRegistration>(HiveBoxes.registrations),
    Hive.openBox<AppMeta>(HiveBoxes.meta),
    Hive.openBox<String>(HiveBoxes.session),
  ]);
}
