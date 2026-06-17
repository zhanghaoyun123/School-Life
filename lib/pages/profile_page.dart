// 个人中心页
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../components/app_scaffold.dart';
import '../components/confirm_dialog.dart';
import '../components/list_item.dart';
import '../components/primary_button.dart';
import '../components/section_header.dart';
import '../providers/auth_provider.dart';
import '../providers/profile_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_shadows.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final user = auth.user;

    return AppScaffold(
      title: '个人中心',
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          // ─── 用户信息卡片（Claymorphism 风格）───
          GestureDetector(
            onTap: () => context.push('/profile/edit'),
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(24),
                boxShadow: AppShadows.card,
              ),
              child: Row(
                children: [
                  // 头像（首字母圆形 / 本地图片）
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(32),
                      boxShadow: AppShadows.card,
                    ),
                    child: user?.avatarPath != null &&
                            user!.avatarPath.isNotEmpty &&
                            File(user.avatarPath).existsSync()
                        ? ClipOval(
                            child: Image.file(
                              File(user.avatarPath),
                              width: 64,
                              height: 64,
                              fit: BoxFit.cover,
                            ),
                          )
                        : Center(
                            child: Text(
                              (user?.name ?? '?').isNotEmpty
                                  ? user!.name[0].toUpperCase()
                                  : '?',
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.name ?? '未登录',
                          style: AppTypography.h1,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '学号：${user?.studentId ?? '--'}',
                          style: AppTypography.bodySmall,
                        ),
                        if (user?.phone != null && user!.phone.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            '手机：${user.phone}',
                            style: AppTypography.bodySmall,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppColors.textHint),
                ],
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // ─── 功能入口 ───
          const SectionHeader(title: '我的服务'),
          const SizedBox(height: AppSpacing.sm),
          ListItem(
            icon: Icons.build_outlined,
            title: '我的报修',
            subtitle: '查看我的报修记录',
            onTap: () => context.push('/warranty'),
          ),
          ListItem(
            icon: Icons.search_outlined,
            title: '我的失物招领',
            subtitle: '查看发布与招领记录',
            onTap: () => context.push('/lostfound'),
          ),
          ListItem(
            icon: Icons.event_available_outlined,
            title: '我的活动报名',
            subtitle: '查看已报名的活动',
            onTap: () => context.push('/activities'),
          ),

          const SizedBox(height: AppSpacing.lg),

          // ─── 设置 ───
          const SectionHeader(title: '系统设置'),
          const SizedBox(height: AppSpacing.sm),
          ListItem(
            icon: Icons.lock_outline,
            title: '修改密码',
            onTap: () => context.push('/change-password'),
          ),
          ListItem(
            icon: Icons.feedback_outlined,
            title: '意见反馈',
            onTap: () => context.push('/feedback'),
          ),

          const SizedBox(height: AppSpacing.lg),

          // ─── 其他 ───
          const SectionHeader(title: '其他'),
          const SizedBox(height: AppSpacing.sm),
          ListItem(
            icon: Icons.info_outline,
            title: '关于我们',
            trailingText: 'v1.0.0',
            onTap: () => context.push('/about'),
          ),

          const SizedBox(height: AppSpacing.xl),

          // ─── 退出登录 ───
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: PrimaryButton(
              label: '退出登录',
              icon: Icons.logout,
              onPressed: () => _confirmLogout(context, ref),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: '退出登录',
      message: '确定要退出当前账号吗？',
      confirmLabel: '退出',
      destructive: true,
    );
    if (confirmed) {
      await ref.read(profileProvider.notifier).logout();
    }
  }
}