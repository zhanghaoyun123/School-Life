// 应用元数据 KV（typeId: 7）
// 用于保存配置项（首次启动标志、最后同步时间、用户偏好等）
import 'package:hive/hive.dart';

part 'app_meta.g.dart';

@HiveType(typeId: 7)
class AppMeta extends HiveObject {
  @override
  @HiveField(0)
  String key;

  @HiveField(1)
  String value;

  AppMeta({required this.key, required this.value});
}
