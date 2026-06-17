// 集中管理所有 Repository 的 Riverpod Provider
// 未来切换后端实现（EMAS / REST）时，只改这一个文件即可。
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/activity_repository.dart';
import '../repositories/auth_repository.dart';
import '../repositories/feedback_repository.dart';
import '../repositories/impl/hive_activity_repository.dart';
import '../repositories/impl/hive_auth_repository.dart';
import '../repositories/impl/hive_feedback_repository.dart';
import '../repositories/impl/hive_lostfound_repository.dart';
import '../repositories/impl/hive_notice_repository.dart';
import '../repositories/impl/hive_user_repository.dart';
import '../repositories/impl/hive_warranty_repository.dart';
import '../repositories/impl/qweather_repository.dart';
import '../repositories/lostfound_repository.dart';
import '../repositories/notice_repository.dart';
import '../repositories/user_repository.dart';
import '../repositories/warranty_repository.dart';
import '../repositories/weather_repository.dart';
import '../services/notice_sync_service.dart';

// ─── User ───
final userRepositoryProvider = Provider<UserRepository>((ref) {
  return HiveUserRepository();
});

// ─── Auth（依赖 UserRepository，备用 EMAS 时可加网络拦截）───
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return HiveAuthRepository();
});

// ─── Notice ───
final noticeRepositoryProvider = Provider<NoticeRepository>((ref) {
  return HiveNoticeRepository();
});

// ─── Activity ───
final activityRepositoryProvider = Provider<ActivityRepository>((ref) {
  return HiveActivityRepository();
});

// ─── Lost & Found ───
final lostFoundRepositoryProvider = Provider<LostFoundRepository>((ref) {
  return HiveLostFoundRepository();
});

// ─── Warranty ───
final warrantyRepositoryProvider = Provider<WarrantyRepository>((ref) {
  return HiveWarrantyRepository();
});

// ─── Feedback ───
final feedbackRepositoryProvider = Provider<FeedbackRepository>((ref) {
  return HiveFeedbackRepository();
});

// ─── Weather（和风天气 JWT 认证）───
// 旧实现: HttpWeatherRepository（wttr.in 免费 API）
// 新实现: QWeatherRepository（和风天气 API v7 + Ed25519 JWT 签名）
final weatherRepositoryProvider = Provider<WeatherRepository>((ref) {
  return QWeatherRepository();
});

// ─── Notice Sync（从后勤网站抓取公告）───
final noticeSyncServiceProvider = Provider<NoticeSyncService>((ref) {
  return NoticeSyncService();
});
