// 趣生活 - 色彩 Token
// 真相来源：UI设计文档.md §2.1
// 设计风格：Claymorphism 柔和 3D，天空蓝主色 + 薄荷绿 CTA
import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ─── 主色 - 天空蓝 ───
  static const Color primary = Color(0xFF0EA5E9);
  static const Color primaryDark = Color(0xFF0284C7);
  static const Color primaryLight = Color(0xFF7DD3FC);

  // ─── CTA - 薄荷绿 ───
  static const Color cta = Color(0xFF10B981);
  static const Color ctaDark = Color(0xFF059669);

  // ─── 中性色 ───
  /// 页面背景：UI 文档定义为 #F0F9FF（淡蓝）
  static const Color background = Color(0xFFF0F9FF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color cardSurface = Color(0xFFFFFFFF);
  /// UI 文档定义为 #0C4A6E（深青）
  static const Color textPrimary = Color(0xFF0C4A6E);
  /// UI 文档定义为 #475569
  static const Color textSecondary = Color(0xFF475569);
  /// UI 文档定义为 #94A3B8
  static const Color textHint = Color(0xFF94A3B8);
  /// UI 文档定义为 #E0F2FE
  static const Color divider = Color(0xFFE0F2FE);

  // ─── 状态色 ───
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // ─── 状态 Chip 软背景 ───
  static const Color successSoft = Color(0xFFD1FAE5);
  static const Color warningSoft = Color(0xFFFEF3C7);
  static const Color errorSoft = Color(0xFFFEE2E2);
  static const Color infoSoft = Color(0xFFDBEAFE);
}
