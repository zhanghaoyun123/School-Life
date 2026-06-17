// Hive 实现：ActivityRepository
import 'package:hive/hive.dart';

import '../../data/hive_init.dart';
import '../../models/activity.dart';
import '../../models/activity_registration.dart';
import '../activity_repository.dart';

class HiveActivityRepository implements ActivityRepository {
  Box<Activity> get _activities => Hive.box<Activity>(HiveBoxes.activities);
  Box<ActivityRegistration> get _regs =>
      Hive.box<ActivityRegistration>(HiveBoxes.registrations);

  @override
  Future<List<Activity>> getAll() async {
    final list = _activities.values.toList();
    list.sort((a, b) => a.startTime.compareTo(b.startTime));
    return list;
  }

  @override
  Future<Activity?> getById(String id) async {
    return _activities.get(id);
  }

  @override
  Future<void> save(Activity activity) async {
    await _activities.put(activity.id, activity);
  }

  @override
  Future<void> delete(String id) async {
    await _activities.delete(id);
  }

  @override
  Future<ActivityRegistration?> getMyRegistration({
    required String activityId,
    required String studentId,
  }) async {
    for (final r in _regs.values) {
      if (r.activityId == activityId && r.studentId == studentId) {
        return r;
      }
    }
    return null;
  }

  @override
  Future<void> register(ActivityRegistration reg) async {
    await _regs.put(reg.id, reg);
    // 增加活动人数
    final act = _activities.get(reg.activityId);
    if (act != null) {
      act.currentParticipants += 1;
      await act.save();
    }
  }

  @override
  Future<void> cancelRegistration(String registrationId) async {
    final reg = _regs.get(registrationId);
    if (reg == null) return;
    await _regs.delete(registrationId);
    final act = _activities.get(reg.activityId);
    if (act != null && act.currentParticipants > 0) {
      act.currentParticipants -= 1;
      await act.save();
    }
  }

  @override
  Future<List<ActivityRegistration>> getRegistrations(String activityId) async {
    return _regs.values.where((r) => r.activityId == activityId).toList();
  }
}
