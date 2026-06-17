// 应用路由：go_router + 鉴权守卫
// 鉴权策略：未登录只能访问 /splash, /login；登录后必须改密码则强制 /change-password
// Phase 4-7 已按规范重命名 lostfound_*, warranty_*
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../pages/about_page.dart';
import '../pages/activity_detail_page.dart';
import '../pages/activity_list_page.dart';
import '../pages/barcode_scan_page.dart';
import '../pages/change_password_page.dart';
import '../pages/edit_profile_page.dart';
import '../pages/feedback_page.dart';
import '../pages/home_page.dart';
import '../pages/login_page.dart';
import '../pages/lost_found_detail_page.dart';
import '../pages/lost_found_form_page.dart';
import '../pages/lost_found_list_page.dart';
import '../pages/notice_detail_page.dart';
import '../pages/notice_list_page.dart';
import '../pages/ocr_text_page.dart';
import '../pages/profile_page.dart';
import '../pages/splash_page.dart';
import '../pages/warranty_detail_page.dart';
import '../pages/warranty_form_page.dart';
import '../pages/warranty_list_page.dart';
import '../pages/weather_detail_page.dart';
import '../providers/auth_provider.dart';
import '../providers/auth_state.dart';

/// 全局 Router Provider
final routerProvider = Provider<GoRouter>((ref) {
  // 监听 auth 状态变化，触发守卫重定向
  final auth = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: AuthRefreshNotifier(ref),
    redirect: (context, state) {
      final loggedIn = auth.isAuthenticated;
      final mustChange = auth.mustChangePassword;
      final loc = state.matchedLocation;

      // 已登录
      if (loggedIn) {
        if (mustChange && loc != '/change-password') {
          return '/change-password';
        }
        if (loc == '/login' || loc == '/splash') {
          return '/home';
        }
        return null;
      }
      // 未登录：白名单内放行
      if (loc == '/splash' || loc == '/login') return null;
      return '/login';
    },
    routes: [
      // ─── 公共 ───
      GoRoute(path: '/splash', builder: (_, __) => const SplashPage()),
      GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
      GoRoute(
        path: '/change-password',
        builder: (_, __) => const ChangePasswordPage(),
      ),
      GoRoute(path: '/home', builder: (_, __) => const HomePage()),

      // ─── 公告 ───
      GoRoute(path: '/notices', builder: (_, __) => const NoticeListPage()),
      GoRoute(
        path: '/notices/:id',
        builder: (_, s) => NoticeDetailPage(
          noticeId: s.pathParameters['id'] ?? '',
        ),
      ),

      // ─── 活动 ───
      GoRoute(
        path: '/activities',
        builder: (_, __) => const ActivityListPage(),
      ),
      GoRoute(
        path: '/activities/:id',
        builder: (_, s) => ActivityDetailPage(
          activityId: s.pathParameters['id'] ?? '',
        ),
      ),

      // ─── 失物招领 / 二手 ───
      GoRoute(
        path: '/lostfound',
        builder: (_, __) => const LostFoundListPage(),
      ),
      GoRoute(
        path: '/lostfound/create',
        builder: (_, __) => const LostFoundFormPage(),
      ),
      GoRoute(
        path: '/lostfound/:id',
        builder: (_, s) => LostFoundDetailPage(
          itemId: s.pathParameters['id'] ?? '',
        ),
      ),

      // ─── 资产保修 ───
      GoRoute(
        path: '/warranty',
        builder: (_, __) => const WarrantyListPage(),
      ),
      GoRoute(
        path: '/warranty/create',
        builder: (_, __) => const WarrantyFormPage(),
      ),
      GoRoute(
        path: '/warranty/:id',
        builder: (_, s) => WarrantyDetailPage(warrantyId: s.pathParameters['id'] ?? ''),
      ),

      // ─── 扫码 & OCR（Phase 3 实现具体功能）───
      GoRoute(
        path: '/barcode-scan',
        builder: (_, __) => const BarcodeScanPage(),
      ),
      GoRoute(path: '/ocr-text', builder: (_, __) => const OcrTextPage()),

      // ─── 个人中心 ───
      GoRoute(path: '/profile', builder: (_, __) => const ProfilePage()),
      GoRoute(
        path: '/profile/edit',
        builder: (_, __) => const EditProfilePage(),
      ),
      GoRoute(path: '/feedback', builder: (_, __) => const FeedbackPage()),
      GoRoute(path: '/about', builder: (_, __) => const AboutPage()),
      GoRoute(path: '/weather', builder: (_, __) => const WeatherDetailPage()),
    ],
    errorBuilder: (context, state) => _ErrorPage(error: state.error),
  );
});

/// 监听 auth 状态变化，触发 GoRouter 重新评估 redirect
class AuthRefreshNotifier extends ChangeNotifier {
  AuthRefreshNotifier(Ref ref) {
    ref.listen<AuthState>(authProvider, (_, __) => notifyListeners());
  }
}

/// 兜底错误页（未知路由 / 路由异常）
class _ErrorPage extends StatelessWidget {
  final Exception? error;
  const _ErrorPage({this.error});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('页面不存在')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.grey),
              const SizedBox(height: 16),
              Text(
                error?.toString() ?? '未知路由错误',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
