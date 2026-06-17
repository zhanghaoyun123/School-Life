// 趣生活 - 启动入口
// 流程：WidgetsFlutterBinding → initHive → seedIfNeeded → runApp
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'data/hive_init.dart';
import 'data/seed_data.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // 1. 初始化 Hive（注册 Adapter + 打开 Box）
  await initHive();
  // 2. 首次启动导入种子数据
  await SeedData.seedIfNeeded();
  // 3. 启动应用
  runApp(const ProviderScope(child: SchoolLifeApp()));
}
