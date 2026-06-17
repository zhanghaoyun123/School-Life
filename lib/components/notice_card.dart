// 公告卡片
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/app_spacing.dart';
import '../theme/app_shadows.dart';
import 'status_chip.dart';

class NoticeCard extends StatelessWidget {
  final String title;
  final String summary;
  final String date;
  final String category; // 重要/普通/紧急
  final VoidCallback? onTap;
  final bool pinned;

  const NoticeCard({
    super.key,
    required this.title,
    required this.summary,
    required this.date,
    required this.category,
    this.onTap,
    this.pinned = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          margin: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            boxShadow: AppShadows.card,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _buildCategoryChip(),
                  if (pinned) ...[
                    const SizedBox(width: 4),
                    const Icon(Icons.push_pin, size: 14, color: AppColors.error),
                  ],
                  const Spacer(),
                  Text(date, style: AppTypography.caption),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                title,
                style: AppTypography.bodyLarge.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                summary,
                style: AppTypography.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryChip() {
    switch (category) {
      case '重要':
        return StatusChip.info(category);
      case '紧急':
        return StatusChip.error(category);
      case '活动':
        return StatusChip.success(category);
      default:
        return StatusChip(
          label: category,
          color: AppColors.textSecondary,
          background: AppColors.divider,
        );
    }
  }
}
