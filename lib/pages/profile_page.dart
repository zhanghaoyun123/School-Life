import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../components/app_button.dart';
import '../components/list_item.dart';
import '../services.dart';
import '../models.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late Future<UserProfile> _future;

  @override
  void initState() {
    super.initState();
    _future = UserService.getProfile();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('个人中心'),
        actions: [
          IconButton(icon: const Icon(Icons.edit_outlined, size: 20), onPressed: () => Navigator.pushNamed(context, '/edit-profile')),
        ],
      ),
      body: ListView(padding: const EdgeInsets.all(AppSpacing.md), children: [
        FutureBuilder<UserProfile>(
          future: _future,
          builder: (context, snapshot) {
            final u = snapshot.data;
            return Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(color: Colors.white.withAlpha(64), borderRadius: BorderRadius.circular(AppRadius.xl), border: Border.all(color: Colors.white.withAlpha(102)), boxShadow: const [AppShadows.sm]),
              child: Row(children: [
                Container(width: 64, height: 64, decoration: BoxDecoration(color: AppColors.primary.withAlpha(25), borderRadius: BorderRadius.circular(AppRadius.full)), child: const Icon(Icons.person_rounded, size: 36, color: AppColors.primaryDark)),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(u?.nickname ?? '--', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.text)),
                  const SizedBox(height: 4),
                  Text('学号：${u?.studentId ?? '--'}', style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                  const SizedBox(height: 2),
                  Text('手机：${u?.phone ?? '--'}', style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                ])),
                const Icon(Icons.chevron_right, color: AppColors.textHint),
              ]),
            );
          },
        ),
        const SizedBox(height: AppSpacing.lg),
        _sect('我的服务'),
        const SizedBox(height: AppSpacing.sm),
        AppListItem(icon: Icons.build_outlined, title: '我的报修', subtitle: '查看报修记录', onTap: () => Navigator.pushNamed(context, '/repair-list')),
        const SizedBox(height: AppSpacing.sm),
        AppListItem(icon: Icons.search_outlined, title: '我的失物招领', subtitle: '查看发布记录', onTap: () => Navigator.pushNamed(context, '/lost-found')),
        const SizedBox(height: AppSpacing.sm),
        AppListItem(icon: Icons.event_outlined, title: '我的活动报名', subtitle: '查看已报名活动', onTap: () => Navigator.pushNamed(context, '/activities')),
        const SizedBox(height: AppSpacing.lg),
        _sect('设置'),
        const SizedBox(height: AppSpacing.sm),
        AppListItem(icon: Icons.lock_outline, title: '修改密码', onTap: () => Navigator.pushNamed(context, '/change-password')),
        const SizedBox(height: AppSpacing.sm),
        AppListItem(icon: Icons.info_outline, title: '关于我们', subtitle: '版本 1.0.0'),
        const SizedBox(height: AppSpacing.xl),
        AppButton(label: '退出登录', type: AppButtonType.danger, onPressed: () => Navigator.pushNamedAndRemoveUntil(context, '/login', (r) => false)),
        const SizedBox(height: AppSpacing.lg),
      ]),
    );
  }

  Widget _sect(String t) => Padding(padding: const EdgeInsets.only(left: AppSpacing.sm), child: Text(t, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textSecondary)));
}