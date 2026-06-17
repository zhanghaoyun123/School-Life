// 趣生活 - 阴影 Token（Claymorphism 风格）
// 真相来源：UI设计文档.md §2.5
// 关键特征：外阴影 + 内顶部白色高光（inset），形成"凸起"的柔和 3D 效果。
// Flutter BoxShadow 不直接支持 inset，所以提供两组：
//   - shadowSm/Md/Lg：外阴影（模糊、半透明主色）
//   - pressed：按下态（弱外阴影）
//   - innerTop：内顶部白色高光，需要装饰容器时叠加使用
import 'package:flutter/material.dart';

class AppShadows {
  AppShadows._();

  /// 小卡片悬浮：0 2px 8px primary@8%
  static const List<BoxShadow> shadowSm = [
    BoxShadow(
      color: Color(0x140EA5E9), // primary @ 8%
      blurRadius: 8,
      offset: Offset(0, 2),
    ),
  ];

  /// 卡片、按钮：0 4px 16px primary@12%
  static const List<BoxShadow> shadowMd = [
    BoxShadow(
      color: Color(0x1F0EA5E9), // primary @ 12%
      blurRadius: 16,
      offset: Offset(0, 4),
    ),
  ];

  /// 弹窗、导航栏：0 8px 24px primary@16%
  static const List<BoxShadow> shadowLg = [
    BoxShadow(
      color: Color(0x290EA5E9), // primary @ 16%
      blurRadius: 24,
      offset: Offset(0, 8),
    ),
  ];

  /// 按下态：0 1px 4px primary@12%
  static const List<BoxShadow> pressed = [
    BoxShadow(
      color: Color(0x1F0EA5E9),
      blurRadius: 4,
      offset: Offset(0, 1),
    ),
  ];

  // ─── 兼容旧接口（保持 plan 中其他组件可工作）───
  /// 通用卡片阴影（同 shadowSm）
  static const List<BoxShadow> card = shadowSm;
  /// 抬升阴影（同 shadowMd）
  static const List<BoxShadow> raised = shadowMd;
}
