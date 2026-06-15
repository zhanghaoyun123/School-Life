import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'pages/splash_page.dart';
import 'pages/login_page.dart';
import 'pages/register_page.dart';
import 'pages/home_page.dart';
import 'pages/notice_list_page.dart';
import 'pages/notice_detail_page.dart';
import 'pages/repair_form_page.dart';
import 'pages/repair_list_page.dart';
import 'pages/repair_detail_page.dart';
import 'pages/lost_found_list_page.dart';
import 'pages/lost_found_form_page.dart';
import 'pages/lost_found_detail_page.dart';
import 'pages/activity_list_page.dart';
import 'pages/activity_detail_page.dart';
import 'pages/feedback_page.dart';
import 'pages/profile_page.dart';
import 'pages/edit_profile_page.dart';
import 'pages/change_password_page.dart';

void main() {
  runApp(const CampusLifeApp());
}

class CampusLifeApp extends StatelessWidget {
  const CampusLifeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '校园生活服务',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashPage(),
        '/login': (context) => const LoginPage(),
        '/register': (context) => const RegisterPage(),
        '/home': (context) => const HomePage(),
        '/notices': (context) => const NoticeListPage(),
        '/notice-detail': (context) => const NoticeDetailPage(),
        '/repair-form': (context) => const RepairFormPage(),
        '/repair-list': (context) => const RepairListPage(),
        '/repair-detail': (context) => const RepairDetailPage(),
        '/lost-found': (context) => const LostFoundListPage(),
        '/lost-found-form': (context) => const LostFoundFormPage(),
        '/lost-found-detail': (context) => const LostFoundDetailPage(),
        '/activities': (context) => const ActivityListPage(),
        '/activity-detail': (context) => const ActivityDetailPage(),
        '/feedback': (context) => const FeedbackPage(),
        '/profile': (context) => const ProfilePage(),
        '/edit-profile': (context) => const EditProfilePage(),
        '/change-password': (context) => const ChangePasswordPage(),
      },
    );
  }
}