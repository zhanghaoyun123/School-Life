// 状态 Chip（药丸形）
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';

class StatusChip extends StatelessWidget {
  final String label;
  final Color color;
  final Color background;

  const StatusChip({
    super.key,
    required this.label,
    required this.color,
    required this.background,
  });

  factory StatusChip.success(String label) => StatusChip(
        label: label,
        color: AppColors.success,
        background: AppColors.successSoft,
      );

  factory StatusChip.warning(String label) => StatusChip(
        label: label,
        color: AppColors.warning,
        background: AppColors.warningSoft,
      );

  factory StatusChip.error(String label) => StatusChip(
        label: label,
        color: AppColors.error,
        background: AppColors.errorSoft,
      );

  factory StatusChip.info(String label) => StatusChip(
        label: label,
        color: AppColors.info,
        background: AppColors.infoSoft,
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
