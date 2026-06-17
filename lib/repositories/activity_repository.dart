// 活动仓库抽象接口
import '../models/activity.dart';
import '../models/activity_registration.dart';

abstract class ActivityRepository {
  /// 列出所有活动
  Future<List<Activity>> getAll();

  /// 单条
  Future<Activity?> getById(String id);

  /// 保存 / 更新
  Future<void> save(Activity activity);

  /// 删除
  Future<void> delete(String id);

  // ─── 报名子集 ───

  /// 当前用户对某活动的报名记录
  Future<ActivityRegistration?> getMyRegistration({
    required String activityId,
    required String studentId,
  });

  /// 报名
  Future<void> register(ActivityRegistration reg);

  /// 取消报名
  Future<void> cancelRegistration(String registrationId);

  /// 列出某活动的所有报名
  Future<List<ActivityRegistration>> getRegistrations(String activityId);
}
