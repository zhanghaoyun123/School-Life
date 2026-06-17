// 关于趣生活
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/app_spacing.dart';
import '../theme/app_radius.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('关于趣生活')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 32),
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Icon(
                  Icons.school,
                  color: Colors.white,
                  size: 56,
                ),
              ),
              const SizedBox(height: 16),
              const Text('趣生活', style: AppTypography.h1),
              const SizedBox(height: 4),
              const Text('SchoolLife v1.0.0', style: AppTypography.caption),
              const SizedBox(height: 32),

              // ─── 应用信息 ───
              const _SectionTitle(title: '应用信息'),
              const _AboutItem(
                icon: Icons.info_outline,
                label: '应用介绍',
                value: '校园生活服务一体化平台',
              ),
              const _AboutItem(
                icon: Icons.fingerprint,
                label: '包名',
                value: 'com.schoollife.app',
              ),
              const _AboutItem(
                icon: Icons.layers,
                label: '技术栈',
                value: 'Flutter + Riverpod + Hive',
              ),
              const _AboutItem(
                icon: Icons.code,
                label: '支持最低系统',
                value: 'Android 5.0 (API 21)',
              ),
              const _AboutItem(
                icon: Icons.school_outlined,
                label: '课程',
                value: '移动应用开发课程作业',
              ),
              const SizedBox(height: AppSpacing.lg),

              // ─── 资料下载 ───
              const _SectionTitle(title: '资料下载'),
              _buildLinkItem(
                icon: Icons.description_outlined,
                label: '资产条码粘贴规范',
                url: 'http://houqin.ztbu.edu.cn/2023_09/06_15/content-48492.html',
              ),
              _buildLinkItem(
                icon: Icons.assessment_outlined,
                label: '教职工资产长效考核表',
                url: 'http://houqin.ztbu.edu.cn/2023_09/06_15/content-48491.html',
              ),
              _buildLinkItem(
                icon: Icons.build_outlined,
                label: '固定资产委外维修单',
                url: 'http://houqin.ztbu.edu.cn/2023_09/06_15/content-48490.html',
              ),
              _buildLinkItem(
                icon: Icons.home_outlined,
                label: '房间资产维护表',
                url: 'http://houqin.ztbu.edu.cn/2023_09/06_15/content-48489.html',
              ),
              _buildLinkItem(
                icon: Icons.shopping_cart_outlined,
                label: '采买物资申购单',
                url: 'http://houqin.ztbu.edu.cn/2023_09/06_15/content-48488.html',
              ),
              const SizedBox(height: AppSpacing.lg),

              // ─── 一站式服务 ───
              const _SectionTitle(title: '一站式服务'),
              _buildLinkItem(
                icon: Icons.badge_outlined,
                label: '暂住证办理证明申请',
                url: 'http://ehall.ztbu.edu.cn/infoplus/form/ZZZBLZM/start',
              ),
              _buildLinkItem(
                icon: Icons.directions_car_outlined,
                label: '教职工机动车通行证申请',
                url: 'http://ehall.ztbu.edu.cn/infoplus/form/XYJDCTXSQSQ/start',
              ),
              _buildLinkItem(
                icon: Icons.engineering_outlined,
                label: '后勤报修',
                url: 'http://ehall.ztbu.edu.cn/infoplus/form/XMBX/start',
              ),
              _buildLinkItem(
                icon: Icons.local_shipping_outlined,
                label: '车辆派遣申请',
                url: 'http://ehall.ztbu.edu.cn/infoplus/form/PCSQ/start',
              ),
              const SizedBox(height: 32),

              const Text(
                '© 2024 趣生活 Team',
                style: AppTypography.caption,
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLinkItem({
    required IconData icon,
    required String label,
    required String url,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: () => _launchUrl(url),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: AppTypography.body.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w500,
                  decoration: TextDecoration.underline,
                  decorationColor: AppColors.primary.withValues(alpha: 0.4),
                ),
              ),
            ),
            const Icon(
              Icons.open_in_new,
              size: 16,
              color: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── 分区标题 ───
class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 18,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            title,
            style: AppTypography.bodyLarge.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── 信息条目（不可点击） ───
class _AboutItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _AboutItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTypography.caption),
                const SizedBox(height: 2),
                Text(value, style: AppTypography.body),
              ],
            ),
          ),
        ],
      ),
    );
  }
}