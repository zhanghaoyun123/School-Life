import 'package:flutter/material.dart';

import '../components/status_chip.dart';
import '../theme/app_colors.dart';

/// 统一状态标签映射工具
/// 所有页面中的状态码 → 中文标签 → StatusChip 映射统一走这里。
class StatusHelper {
  StatusHelper._();

  // ─── 活动状态 ───

  static String activityLabel(String status) {
    switch (status) {
      case 'upcoming':
        return '即将开始';
      case 'ongoing':
        return '进行中';
      case 'finished':
        return '已结束';
      case 'cancelled':
        return '已取消';
      default:
        return status;
    }
  }

  static StatusChip activityChip(String status) {
    switch (status) {
      case 'upcoming':
        return StatusChip.info(activityLabel(status));
      case 'ongoing':
        return StatusChip.success(activityLabel(status));
      case 'finished':
        return const StatusChip(
          label: '已结束',
          color: AppColors.textSecondary,
          background: Color(0xFFF1F5F9),
        );
      case 'cancelled':
        return StatusChip.error(activityLabel(status));
      default:
        return StatusChip.info(status);
    }
  }

  // ─── 报修状态 ───

  static String warrantyLabel(String status) {
    switch (status) {
      case 'pending':
        return '待处理';
      case 'assigned':
        return '已接收';
      case 'in_progress':
        return '维修中';
      case 'done':
        return '已完成';
      case 'cancelled':
        return '已取消';
      default:
        return status;
    }
  }

  static StatusChip warrantyChip(String status) {
    final label = warrantyLabel(status);
    switch (status) {
      case 'done':
        return StatusChip.success(label);
      case 'pending':
        return StatusChip.warning(label);
      case 'cancelled':
        return StatusChip.error(label);
      case 'assigned':
      case 'in_progress':
      default:
        return StatusChip.info(label);
    }
  }

  // ─── 失物招领类型 ───

  static String lostFoundTypeLabel(String type) {
    switch (type) {
      case 'lost':
        return '寻物';
      case 'found':
        return '招领';
      case 'secondhand':
        return '二手';
      default:
        return type;
    }
  }

  static StatusChip lostFoundTypeChip(String type) {
    final label = lostFoundTypeLabel(type);
    switch (type) {
      case 'lost':
        return StatusChip.warning(label);
      case 'found':
        return StatusChip.success(label);
      case 'secondhand':
        return StatusChip.info(label);
      default:
        return StatusChip(
          label: label,
          color: AppColors.textHint,
          background: AppColors.divider,
        );
    }
  }
}