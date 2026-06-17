# 趣生活 (SchoolLife) 实施计划

> **项目**：校园生活服务 App - 课程作业版
> **设计文档**：[`../specs/2026-06-15-qushenghuo-launch-design.md`](../specs/2026-06-15-qushenghuo-launch-design.md)
> **创建日期**：2026-06-15
> **预计工期**：17 天（约 3 周）
> **目标交付物**：Debug 签名 APK，可直接安装到 Android 5.0+ 设备
> **范围**：排除所有应用市场上架相关工作（软著、隐私政策、Release 签名、ProGuard 混淆等）

---

## 目录

- [Phase 1: Foundation (Day 1-4)](#phase-1-foundation)
- [Phase 2: Routing, Auth & Home (Day 5-8)](#phase-2-routing-auth-home)
- [Phase 3: Native OCR Plugins (Day 9-12)](#phase-3-ocr-plugins)
- [Phase 4: Asset Warranty Module (Day 13-14)](#phase-4-warranty)
- [Phase 5: Lost & Found Module (Day 14-15)](#phase-5-lostfound)
- [Phase 6: Activity Module (Day 15-16)](#phase-6-activity)
- [Phase 7: Notice & Profile Modules (Day 16-17)](#phase-7-notice-profile)
- [Phase 8: Build & Package (Day 17)](#phase-8-build)

---

## 工作流约定

1. **每个 Task 开始前**：先创建对应分支 / 写 TodoWrite
2. **每个 Task 中**：先写代码 → 写测试 → 运行测试 → 提交
3. **每个 Task 完成后**：在文档勾选 ✓
4. **TDD 顺序**：能写测试的先写测试（如 Hive 适配器、Service 层），UI 层不强制
5. **代码质量门**：每个 Phase 结束前必须 `flutter analyze` 通过且测试全部通过

---

## 关键架构原则：Repository 抽象层（保留 EMAS / 其他接口）

> **目的**：当前用本地 Hive 实现，但所有业务层（Service / Provider / Page）只依赖 **抽象 Repository 接口**，不直接接触 Hive。新功能接入时（如阿里云 EMAS、Supabase、自建 REST API）只需新增一个 `XxxRepository` 实现类，DI 切换即可，不动业务代码。

### 抽象原则

1. **业务层（Service / Page）只 import 抽象接口**，不 import Hive 或 dio
2. **Repository 接口放在 `lib/repositories/`**，每个领域一个接口文件
3. **具体实现放在 `lib/repositories/impl/`**：
   - `hive_*.dart` — 当前默认实现
   - `emas_*.dart` — 阿里云 EMAS 实现（占位类 / 注释掉，待 SDK 接入）
4. **Riverpod Provider 集中管理 Repository 实例**，所有 Provider 通过 ref.read 拿 Repository

### 当前已存在但需重构

工作目录已有以下文件，需在 Phase 1/2 整合：
- `lib/main.dart`、`lib/models.dart`、`lib/services.dart`（旧的单文件结构）
- `lib/pages/*.dart`（部分页面已存在，但分散且无 Hive/Riverpod 集成）

策略：**保留现有 .dart 文件中已写好的 UI 逻辑**，按本计划重写数据/状态层；UI 控件可复用。

### Repository 接口清单

| 接口 | 默认实现 | 备用实现 | 用途 |
|------|----------|----------|------|
| `AuthRepository` | `HiveAuthRepository` | `EmasAuthRepository` | 登录/改密/会话 |
| `UserRepository` | `HiveUserRepository` | `EmasUserRepository` | 用户信息 CRUD |
| `NoticeRepository` | `HiveNoticeRepository` | `EmasNoticeRepository` | 公告列表/详情 |
| `ActivityRepository` | `HiveActivityRepository` | `EmasActivityRepository` | 活动+报名 |
| `LostFoundRepository` | `HiveLostFoundRepository` | `EmasLostFoundRepository` | 失物招领+二手 |
| `WarrantyRepository` | `HiveWarrantyRepository` | `EmasWarrantyRepository` | 报修单 |
| `FeedbackRepository` | `HiveFeedbackRepository` | `EmasFeedbackRepository` | 反馈（写入 AppMeta） |
| `WeatherRepository` | `HttpWeatherRepository` | `MockWeatherRepository` | 天气（已经是 dio，可降级 Mock） |

### 接口定义示例（以 UserRepository 为例）

```dart
// lib/repositories/user_repository.dart
abstract class UserRepository {
  Future<User?> getById(String studentId);
  Future<List<User>> getAll();
  Future<void> save(User user);
  Future<void> delete(String studentId);
}

// lib/repositories/impl/hive_user_repository.dart
class HiveUserRepository implements UserRepository {
  Box<User> get _box => Hive.box<User>(HiveBoxes.users);
  @override
  Future<User?> getById(String id) async => _box.get(id);
  @override
  Future<List<User>> getAll() async => _box.values.toList();
  @override
  Future<void> save(User user) async => await _box.put(user.studentId, user);
  @override
  Future<void> delete(String id) async => await _box.delete(id);
}

// lib/repositories/impl/emas_user_repository.dart
// TODO: 阿里云 EMAS 接入时启用
// class EmasUserRepository implements UserRepository {
//   final EmasService _emas;
//   EmasUserRepository(this._emas);
//   @override Future<User?> getById(String id) async => await _emas.fetchUser(id);
//   ...
// }
```

### Riverpod Provider 集中管理

```dart
// lib/providers/repository_providers.dart
final userRepositoryProvider = Provider<UserRepository>((ref) {
  return HiveUserRepository(); // 切换 EMAS 时改这里一行
});
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return HiveAuthRepository(ref.read(userRepositoryProvider));
});
// ... 其他 7 个类似
```

> **未来切换**：把 `HiveUserRepository()` 改成 `EmasUserRepository(emasService)` 即可全局切换到云端。

---

<a id="phase-1-foundation"></a>
## Phase 1: Foundation (Day 1-4)

### Task 1.1: 验证 Flutter 工具链 ✅

**目标**：确认 Flutter SDK、Dart SDK、ADB、Android SDK 可用

**步骤**：

```bash
# 在 e:\Android xiangmu\school life 目录下
flutter --version          # 应输出 3.44.2 / Dart 3.12.2
flutter doctor             # 全部 ✓
flutter devices            # 应能看到已连接的 Android 设备或模拟器
```

**验收标准**：
- [ ] Flutter 版本 ≥ 3.44.2
- [ ] Android toolchain ✓
- [ ] 至少 1 个 Android 设备/模拟器可用

---

### Task 1.2: 配置 `pubspec.yaml`

**目标**：锁定所有依赖版本

**文件**：`pubspec.yaml`

**变更**：

```yaml
name: schoollife
description: 校园生活服务 App - 课程作业版
publish_to: 'none'
version: 1.0.0+1

environment:
  sdk: '>=3.12.0 <4.0.0'
  flutter: '>=3.44.0'

dependencies:
  flutter:
    sdk: flutter

  # 状态管理
  flutter_riverpod: ^2.5.1

  # 路由
  go_router: ^14.2.0

  # 本地数据库
  hive: ^2.2.3
  hive_flutter: ^1.1.0
  path_provider: ^2.1.4

  # 相机 / 图片
  camera: ^0.11.0
  image_picker: ^1.1.2
  image: ^4.2.0

  # 权限
  permission_handler: ^11.3.1

  # 网络
  dio: ^5.7.0

  # 工具
  intl: ^0.19.0
  crypto: ^3.0.5
  shared_preferences: ^2.3.2

  cupertino_icons: ^1.0.8

dev_dependencies:
  flutter_test:
    sdk: flutter

  flutter_lints: ^4.0.0
  hive_generator: ^2.0.1
  build_runner: ^2.4.13

flutter:
  uses-material-design: true
  assets:
    - assets/seed/
    - assets/images/
```

**执行命令**：

```bash
flutter pub get
```

**验收标准**：
- [ ] `flutter pub get` 无错误
- [ ] `pubspec.lock` 生成
- [ ] 无版本冲突警告

---

### Task 1.3: 修改包名为 `com.schoollife.app`

**目标**：锁定 Android 包名（用户已选定）

**步骤**：

1. 删除原 `android/app/src/main/kotlin/` 目录（如存在）
2. 创建新目录 `android/app/src/main/java/com/schoollife/app/`
3. 在该目录下创建 `MainActivity.java`：

```java
package com.schoollife.app;

import io.flutter.embedding.android.FlutterActivity;

public class MainActivity extends FlutterActivity {
}
```

4. 修改 `android/app/build.gradle`（或 `build.gradle.kts`）：

```gradle
android {
    namespace = "com.schoollife.app"
    // ...
    defaultConfig {
        applicationId = "com.schoollife.app"
        // ...
    }
}
```

5. 修改 `android/app/src/main/AndroidManifest.xml` 的 manifest 标签：

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    package="com.schoollife.app">
```

**验收标准**：
- [ ] `flutter clean && flutter pub get` 后无错误
- [ ] `flutter build apk --debug` 可成功（即使后续任务会失败）
- [ ] 包名确认为 `com.schoollife.app`

---

### Task 1.4: 配置 Android SDK 版本与权限

**文件**：`android/app/build.gradle`

**修改**：

```gradle
android {
    compileSdk = 34

    defaultConfig {
        applicationId = "com.schoollife.app"
        minSdk = 21              // Android 5.0
        targetSdk = 34           // Android 14
        versionCode = 1
        versionName = "1.0.0"
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
}
```

**文件**：`android/app/src/main/AndroidManifest.xml`

**添加权限**（在 `<manifest>` 标签内 `<application>` 标签外）：

```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.READ_MEDIA_IMAGES" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"
    android:maxSdkVersion="32" />

<uses-feature android:name="android.hardware.camera" android:required="false" />
```

**验收标准**：
- [ ] `flutter build apk --debug` 仍能成功

---

### Task 1.5: 创建设计 Token 5 个文件

**目录**：`lib/theme/`

#### 1.5.1 `app_colors.dart`

```dart
import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // 主色 - 天空蓝
  static const Color primary = Color(0xFF0EA5E9);
  static const Color primaryDark = Color(0xFF0284C7);
  static const Color primaryLight = Color(0xFF7DD3FC);

  // CTA - 薄荷绿
  static const Color cta = Color(0xFF10B981);
  static const Color ctaDark = Color(0xFF059669);

  // 中性色
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color cardSurface = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color divider = Color(0xFFE2E8F0);

  // 状态色
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // 状态 Chip 软背景
  static const Color successSoft = Color(0xFFD1FAE5);
  static const Color warningSoft = Color(0xFFFEF3C7);
  static const Color errorSoft = Color(0xFFFEE2E2);
  static const Color infoSoft = Color(0xFFDBEAFE);
}
```

#### 1.5.2 `app_typography.dart`

```dart
import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTypography {
  AppTypography._();

  static const String fontFamily = 'Roboto';

  static const TextStyle h1 = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.3,
  );

  static const TextStyle h2 = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.3,
  );

  static const TextStyle h3 = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.4,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.5,
  );

  static const TextStyle body = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.5,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.4,
  );

  static const TextStyle button = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    letterSpacing: 0.5,
  );
}
```

#### 1.5.3 `app_spacing.dart`

```dart
class AppSpacing {
  AppSpacing._();

  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}
```

#### 1.5.4 `app_radius.dart`

```dart
class AppRadius {
  AppRadius._();

  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double pill = 999;
}
```

#### 1.5.5 `app_shadows.dart`

```dart
import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Claymorphism 风格阴影（柔和立体感）
class AppShadows {
  AppShadows._();

  static const List<BoxShadow> card = [
    BoxShadow(
      color: Color(0x0A000000),
      blurRadius: 16,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> raised = [
    BoxShadow(
      color: Color(0x14000000),
      blurRadius: 24,
      offset: Offset(0, 8),
    ),
  ];

  static const List<BoxShadow> inner = [
    BoxShadow(
      color: AppColors.primary,
      blurRadius: 0,
      offset: Offset(0, 2),
    ),
  ];
}
```

#### 1.5.6 `app_theme.dart`

```dart
import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_typography.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: AppColors.cta,
        surface: AppColors.surface,
        error: AppColors.error,
      ),
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: AppTypography.h3,
      ),
      textTheme: const TextTheme(
        headlineLarge: AppTypography.h1,
        headlineMedium: AppTypography.h2,
        titleLarge: AppTypography.h3,
        bodyLarge: AppTypography.bodyLarge,
        bodyMedium: AppTypography.body,
        bodySmall: AppTypography.caption,
        labelLarge: AppTypography.button,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.cta,
          foregroundColor: Colors.white,
          textStyle: AppTypography.button,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
```

**验收标准**：
- [ ] 6 个文件全部创建
- [ ] `flutter analyze` 无错误

---

### Task 1.6: 创建 8 个基础组件 (Part A)

**目录**：`lib/components/`

#### 1.6.1 `primary_button.dart`

```dart
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;

  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.cta,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(Colors.white),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 20),
                    const SizedBox(width: 8),
                  ],
                  Text(label, style: AppTypography.button),
                ],
              ),
      ),
    );
  }
}
```

#### 1.6.2 `outline_button.dart`

```dart
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

class OutlineButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  const OutlineButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.primary, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20),
              const SizedBox(width: 8),
            ],
            Text(label, style: AppTypography.button.copyWith(color: AppColors.primary)),
          ],
        ),
      ),
    );
  }
}
```

#### 1.6.3 `form_field.dart`

```dart
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

class AppFormField extends StatelessWidget {
  final String label;
  final String? hint;
  final TextEditingController? controller;
  final bool obscure;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final int maxLines;
  final Widget? suffixIcon;

  const AppFormField({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.obscure = false,
    this.keyboardType,
    this.validator,
    this.maxLines = 1,
    this.suffixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.body),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboardType,
          validator: validator,
          maxLines: obscure ? 1 : maxLines,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppTypography.body.copyWith(color: AppColors.textSecondary),
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: AppColors.background,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.divider),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.divider),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }
}
```

#### 1.6.4 `empty_state.dart`

```dart
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/app_spacing.dart';

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: AppColors.textSecondary),
            const SizedBox(height: AppSpacing.md),
            Text(title, style: AppTypography.h3, textAlign: TextAlign.center),
            if (subtitle != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                subtitle!,
                style: AppTypography.body.copyWith(color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.md),
              ElevatedButton(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
```

#### 1.6.5 `error_state.dart`

```dart
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/app_spacing.dart';

class ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const ErrorState({super.key, required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 64, color: AppColors.error),
            const SizedBox(height: AppSpacing.md),
            Text(
              message,
              style: AppTypography.body,
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.md),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('重试'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
```

#### 1.6.6 `loading_state.dart`

```dart
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class LoadingState extends StatelessWidget {
  final String? message;

  const LoadingState({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: AppColors.primary),
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(message!, style: const TextStyle(color: AppColors.textSecondary)),
          ],
        ],
      ),
    );
  }
}
```

#### 1.6.7 `status_chip.dart`

```dart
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
```

#### 1.6.8 `section_header.dart`

```dart
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/app_spacing.dart';

class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: AppTypography.h3),
          if (actionLabel != null && onAction != null)
            TextButton(
              onPressed: onAction,
              child: Text(actionLabel!),
            ),
        ],
      ),
    );
  }
}
```

**验收标准**：
- [ ] 8 个组件文件创建完成
- [ ] `flutter analyze` 无错误

---

### Task 1.7: 创建 8 个基础组件 (Part B)

**目录**：`lib/components/` (续)

#### 1.7.1 `list_item.dart`

```dart
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/app_spacing.dart';
import '../theme/app_shadows.dart';

class ListItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? trailingText;
  final VoidCallback? onTap;

  const ListItem({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailingText,
    this.onTap,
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
          child: Row(
            children: [
              Icon(icon, color: AppColors.primary, size: 24),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTypography.bodyLarge),
                    if (subtitle != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        subtitle!,
                        style: AppTypography.caption,
                      ),
                    ],
                  ],
                ),
              ),
              if (trailingText != null) ...[
                Text(
                  trailingText!,
                  style: AppTypography.body.copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(width: 4),
              ],
              const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
```

#### 1.7.2 `service_card.dart`

```dart
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/app_spacing.dart';
import '../theme/app_shadows.dart';

class ServiceCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback? onTap;

  const ServiceCard({
    super.key,
    required this.icon,
    required this.title,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: AppShadows.card,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                title,
                style: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

#### 1.7.3 `notice_card.dart`

```dart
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

  const NoticeCard({
    super.key,
    required this.title,
    required this.summary,
    required this.date,
    required this.category,
    this.onTap,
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
                  const Spacer(),
                  Text(date, style: AppTypography.caption),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                title,
                style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                summary,
                style: AppTypography.caption,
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
      default:
        return StatusChip(category, color: AppColors.textSecondary, background: AppColors.divider);
    }
  }
}
```

#### 1.7.4 `weather_card.dart`

```dart
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/app_spacing.dart';
import '../theme/app_shadows.dart';

class WeatherCard extends StatelessWidget {
  final String city;
  final String temperature;
  final String description;
  final IconData icon;
  final String? airQuality;

  const WeatherCard({
    super.key,
    required this.city,
    required this.temperature,
    required this.description,
    required this.icon,
    this.airQuality,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadows.raised,
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 48),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  city,
                  style: AppTypography.body.copyWith(color: Colors.white70),
                ),
                Text(
                  '$temperature°C',
                  style: AppTypography.h1.copyWith(color: Colors.white),
                ),
                Text(
                  description,
                  style: AppTypography.body.copyWith(color: Colors.white),
                ),
              ],
            ),
          ),
          if (airQuality != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'AQI $airQuality',
                style: AppTypography.caption.copyWith(color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }
}
```

#### 1.7.5 `confirm_dialog.dart`

```dart
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

class ConfirmDialog extends StatelessWidget {
  final String title;
  final String? message;
  final String confirmLabel;
  final String cancelLabel;
  final bool destructive;

  const ConfirmDialog({
    super.key,
    required this.title,
    this.message,
    this.confirmLabel = '确认',
    this.cancelLabel = '取消',
    this.destructive = false,
  });

  static Future<bool> show(
    BuildContext context, {
    required String title,
    String? message,
    String confirmLabel = '确认',
    String cancelLabel = '取消',
    bool destructive = false,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => ConfirmDialog(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        destructive: destructive,
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(title, style: AppTypography.h3),
      content: message != null ? Text(message!, style: AppTypography.body) : null,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(cancelLabel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          style: TextButton.styleFrom(
            foregroundColor: destructive ? AppColors.error : AppColors.primary,
          ),
          child: Text(confirmLabel),
        ),
      ],
    );
  }
}
```

#### 1.7.6 `image_picker_widget.dart`

```dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_shadows.dart';

class ImagePickerWidget extends StatelessWidget {
  final File? image;
  final ValueChanged<File?> onChanged;
  final double size;
  final String? label;

  const ImagePickerWidget({
    super.key,
    required this.image,
    required this.onChanged,
    this.size = 96,
    this.label,
  });

  Future<void> _pick(BuildContext context, ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source, imageQuality: 80);
    if (picked != null) onChanged(File(picked.path));
  }

  void _showSourceSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('拍照'),
              onTap: () {
                Navigator.pop(context);
                _pick(context, ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('从相册选择'),
              onTap: () {
                Navigator.pop(context);
                _pick(context, ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(label!, style: const TextStyle(fontSize: 14)),
          const SizedBox(height: 8),
        ],
        InkWell(
          onTap: () => _showSourceSheet(context),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.divider),
              boxShadow: AppShadows.card,
            ),
            child: image == null
                ? const Icon(Icons.add_a_photo, color: AppColors.textSecondary)
                : ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(image!, fit: BoxFit.cover),
                  ),
          ),
        ),
      ],
    );
  }
}
```

#### 1.7.7 `bottom_tab_bar.dart`

```dart
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class AppBottomTabBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AppBottomTabBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.textSecondary,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: '首页'),
        BottomNavigationBarItem(icon: Icon(Icons.notifications_outlined), activeIcon: Icon(Icons.notifications), label: '公告'),
        BottomNavigationBarItem(icon: Icon(Icons.event_outlined), activeIcon: Icon(Icons.event), label: '活动'),
        BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: '我的'),
      ],
    );
  }
}
```

#### 1.7.8 `app_scaffold.dart`

```dart
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class AppScaffold extends StatelessWidget {
  final String? title;
  final Widget body;
  final Widget? floatingActionButton;
  final List<Widget>? actions;
  final Widget? leading;
  final PreferredSizeWidget? appBarBottom;

  const AppScaffold({
    super.key,
    this.title,
    required this.body,
    this.floatingActionButton,
    this.actions,
    this.leading,
    this.appBarBottom,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: title == null
          ? null
          : AppBar(
              title: Text(title!),
              leading: leading,
              actions: actions,
              bottom: appBarBottom,
            ),
      body: SafeArea(child: body),
      floatingActionButton: floatingActionButton,
      backgroundColor: AppColors.background,
    );
  }
}
```

**验收标准**：
- [ ] 8 个组件文件全部创建
- [ ] `flutter analyze` 无错误

---

### Task 1.8: 7 个 Hive 数据模型

**目录**：`lib/models/`

#### 1.8.1 `user.dart`

```dart
import 'package:hive/hive.dart';

part 'user.g.dart';

@HiveType(typeId: 1)
class User extends HiveObject {
  @HiveField(0)
  final String studentId; // 学号

  @HiveField(1)
  String name;

  @HiveField(2)
  String idCardLast6; // 身份证后 6 位（首次密码）

  @HiveField(3)
  String passwordHash; // SHA-256 哈希

  @HiveField(4)
  String phone;

  @HiveField(5)
  String email;

  @HiveField(6)
  String department; // 院系

  @HiveField(7)
  String major; // 专业

  @HiveField(8)
  int grade; // 年级

  @HiveField(9)
  String avatarPath; // 本地头像路径

  @HiveField(10)
  bool passwordChanged; // 是否改过密

  @HiveField(11)
  DateTime createdAt;

  User({
    required this.studentId,
    required this.name,
    required this.idCardLast6,
    required this.passwordHash,
    this.phone = '',
    this.email = '',
    this.department = '',
    this.major = '',
    this.grade = 2024,
    this.avatarPath = '',
    this.passwordChanged = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}
```

#### 1.8.2 `warranty.dart`

```dart
import 'package:hive/hive.dart';

part 'warranty.g.dart';

@HiveType(typeId: 2)
class Warranty extends HiveObject {
  @HiveField(0)
  String id; // UUID

  @HiveField(1)
  String studentId; // 报修人学号

  @HiveField(2)
  String assetName; // 资产名称

  @HiveField(3)
  String assetCode; // 条形码

  @HiveField(4)
  String location; // 位置

  @HiveField(5)
  String contact; // 联系人

  @HiveField(6)
  String phone; // 联系电话

  @HiveField(7)
  String description; // 故障描述

  @HiveField(8)
  String imagePath; // 现场图片

  @HiveField(9)
  String status; // pending/assigned/in_progress/done/cancelled

  @HiveField(10)
  String handler; // 处理人

  @HiveField(11)
  String handlerNote; // 处理备注

  @HiveField(12)
  DateTime createdAt;

  @HiveField(13)
  DateTime? updatedAt;

  Warranty({
    required this.id,
    required this.studentId,
    required this.assetName,
    required this.assetCode,
    required this.location,
    required this.contact,
    required this.phone,
    required this.description,
    this.imagePath = '',
    this.status = 'pending',
    this.handler = '',
    this.handlerNote = '',
    DateTime? createdAt,
    this.updatedAt,
  }) : createdAt = createdAt ?? DateTime.now();
}
```

#### 1.8.3 `lostfound.dart`

```dart
import 'package:hive/hive.dart';

part 'lostfound.g.dart';

@HiveType(typeId: 3)
class LostFound extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String studentId; // 发布人

  @HiveField(2)
  String type; // lost / found / secondhand

  @HiveField(3)
  String title;

  @HiveField(4)
  String description;

  @HiveField(5)
  String location;

  @HiveField(6)
  String contact;

  @HiveField(7)
  String imagePath;

  @HiveField(8)
  String status; // open / closed

  @HiveField(9)
  double? price; // 二手价格

  @HiveField(10)
  DateTime createdAt;

  LostFound({
    required this.id,
    required this.studentId,
    required this.type,
    required this.title,
    required this.description,
    required this.location,
    required this.contact,
    this.imagePath = '',
    this.status = 'open',
    this.price,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}
```

#### 1.8.4 `activity.dart`

```dart
import 'package:hive/hive.dart';

part 'activity.g.dart';

@HiveType(typeId: 4)
class Activity extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String description;

  @HiveField(3)
  String coverPath; // 封面图

  @HiveField(4)
  String location;

  @HiveField(5)
  DateTime startTime;

  @HiveField(6)
  DateTime endTime;

  @HiveField(7)
  int maxParticipants; // 0 = 不限

  @HiveField(8)
  int currentParticipants;

  @HiveField(9)
  String organizer;

  @HiveField(10)
  String category; // 讲座/比赛/社团/体育/文艺

  @HiveField(11)
  String status; // upcoming / ongoing / finished / cancelled

  Activity({
    required this.id,
    required this.title,
    required this.description,
    this.coverPath = '',
    required this.location,
    required this.startTime,
    required this.endTime,
    this.maxParticipants = 0,
    this.currentParticipants = 0,
    this.organizer = '',
    this.category = '其他',
    this.status = 'upcoming',
  });
}
```

#### 1.8.5 `notice.dart`

```dart
import 'package:hive/hive.dart';

part 'notice.g.dart';

@HiveType(typeId: 5)
class Notice extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String content;

  @HiveField(3)
  String category; // 重要/普通/紧急

  @HiveField(4)
  String publisher; // 发布部门

  @HiveField(5)
  DateTime publishDate;

  @HiveField(6)
  int viewCount;

  @HiveField(7)
  bool pinned;

  Notice({
    required this.id,
    required this.title,
    required this.content,
    this.category = '普通',
    this.publisher = '校务办公室',
    required this.publishDate,
    this.viewCount = 0,
    this.pinned = false,
  });
}
```

#### 1.8.6 `activity_registration.dart`

```dart
import 'package:hive/hive.dart';

part 'activity_registration.g.dart';

@HiveType(typeId: 6)
class ActivityRegistration extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String activityId;

  @HiveField(2)
  String studentId;

  @HiveField(3)
  String studentName;

  @HiveField(4)
  String phone;

  @HiveField(5)
  String note;

  @HiveField(6)
  DateTime registeredAt;

  ActivityRegistration({
    required this.id,
    required this.activityId,
    required this.studentId,
    required this.studentName,
    required this.phone,
    this.note = '',
    DateTime? registeredAt,
  }) : registeredAt = registeredAt ?? DateTime.now();
}
```

#### 1.8.7 `app_meta.dart`

```dart
import 'package:hive/hive.dart';

part 'app_meta.g.dart';

@HiveType(typeId: 7)
class AppMeta extends HiveObject {
  @HiveField(0)
  String key;

  @HiveField(1)
  String value;

  AppMeta({required this.key, required this.value});
}
```

**生成 Adapter**：

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

**验收标准**：
- [ ] 7 个 `.g.dart` Adapter 文件生成
- [ ] `flutter analyze` 无错误
- [ ] `flutter test test/hive_adapter_test.dart` 通过（如果写了测试）

---

### Task 1.9: 种子数据 JSON

**目录**：`assets/seed/`

#### 1.9.1 `users.json`

```json
[
  {
    "studentId": "2021001001",
    "name": "张三",
    "idCardLast6": "011234",
    "passwordHash": "<SHA-256 of '011234'>",
    "phone": "13800138001",
    "email": "zhangsan@school.edu.cn",
    "department": "计算机学院",
    "major": "软件工程",
    "grade": 2021,
    "passwordChanged": false
  },
  {
    "studentId": "2021001002",
    "name": "李四",
    "idCardLast6": "022345",
    "passwordHash": "<SHA-256 of '022345'>",
    "phone": "13800138002",
    "email": "lisi@school.edu.cn",
    "department": "计算机学院",
    "major": "人工智能",
    "grade": 2021,
    "passwordChanged": false
  },
  {
    "studentId": "2021001003",
    "name": "王五",
    "idCardLast6": "033456",
    "passwordHash": "<SHA-256 of '033456'>",
    "phone": "13800138003",
    "email": "wangwu@school.edu.cn",
    "department": "电子信息学院",
    "major": "通信工程",
    "grade": 2021,
    "passwordChanged": false
  },
  {
    "studentId": "2021001004",
    "name": "赵六",
    "idCardLast6": "044567",
    "passwordHash": "<SHA-256 of '044567'>",
    "phone": "13800138004",
    "email": "zhaoliu@school.edu.cn",
    "department": "机械学院",
    "major": "机械设计",
    "grade": 2021,
    "passwordChanged": false
  },
  {
    "studentId": "2021001005",
    "name": "钱七",
    "idCardLast6": "055678",
    "passwordHash": "<SHA-256 of '055678'>",
    "phone": "13800138005",
    "email": "qianqi@school.edu.cn",
    "department": "外国语学院",
    "major": "英语",
    "grade": 2021,
    "passwordChanged": false
  }
]
```

> 注：实际 passwordHash 需要在运行时由 `seed_data.dart` 计算（避免硬编码哈希）。这里先留 placeholder。

#### 1.9.2 `notices.json`

```json
[
  {
    "id": "n001",
    "title": "关于2024年春季学期开学安排的通知",
    "content": "全体同学：\n\n2024年春季学期定于2月26日（周一）正式开课，请同学们按时返校注册。...",
    "category": "重要",
    "publisher": "校务办公室",
    "publishDate": "2024-02-15T09:00:00Z",
    "pinned": true
  },
  {
    "id": "n002",
    "title": "图书馆清明节开放时间调整",
    "content": "根据学校放假安排，图书馆清明节期间（4月4日-4月6日）开放时间调整为...",
    "category": "普通",
    "publisher": "图书馆",
    "publishDate": "2024-03-25T14:00:00Z",
    "pinned": false
  },
  {
    "id": "n003",
    "title": "【紧急】校园网系统维护通知",
    "content": "校园网核心交换机将于本周六（3月30日）凌晨2:00-6:00进行升级维护...",
    "category": "紧急",
    "publisher": "网络信息中心",
    "publishDate": "2024-03-28T16:00:00Z",
    "pinned": false
  },
  {
    "id": "n004",
    "title": "关于举办第十届校园科技文化节的通知",
    "content": "为丰富校园文化生活，学校将于5月举办第十届校园科技文化节...",
    "category": "重要",
    "publisher": "校团委",
    "publishDate": "2024-04-01T10:00:00Z",
    "pinned": true
  },
  {
    "id": "n005",
    "title": "期末考试安排预告",
    "content": "本学期期末考试将于6月10日-6月21日进行，具体安排请关注教务系统...",
    "category": "普通",
    "publisher": "教务处",
    "publishDate": "2024-05-20T11:00:00Z",
    "pinned": false
  }
]
```

#### 1.9.3 `activities.json`

```json
[
  {
    "id": "a001",
    "title": "人工智能前沿技术讲座",
    "description": "邀请知名学者讲解大模型、多模态等前沿话题...",
    "location": "主楼报告厅",
    "startTime": "2024-05-10T19:00:00Z",
    "endTime": "2024-05-10T21:00:00Z",
    "maxParticipants": 200,
    "organizer": "计算机学院",
    "category": "讲座"
  },
  {
    "id": "a002",
    "title": "校园歌手大赛",
    "description": "展现歌喉，追逐梦想。报名截止5月15日...",
    "location": "大学生活动中心",
    "startTime": "2024-05-20T18:30:00Z",
    "endTime": "2024-05-20T22:00:00Z",
    "maxParticipants": 50,
    "organizer": "校学生会",
    "category": "文艺"
  },
  {
    "id": "a003",
    "title": "校园马拉松",
    "description": "5km/10km 两个组别，沿校园主干道环绕...",
    "location": "田径场",
    "startTime": "2024-05-25T08:00:00Z",
    "endTime": "2024-05-25T12:00:00Z",
    "maxParticipants": 500,
    "organizer": "体育部",
    "category": "体育"
  },
  {
    "id": "a004",
    "title": "创业沙龙：如何拿到第一笔融资",
    "description": "邀请校友企业家分享创业历程...",
    "location": "创新创业学院",
    "startTime": "2024-06-01T14:00:00Z",
    "endTime": "2024-06-01T17:00:00Z",
    "maxParticipants": 80,
    "organizer": "创新创业学院",
    "category": "讲座"
  },
  {
    "id": "a005",
    "title": "机器人对抗赛",
    "description": "团队报名，每队3-5人，冠军奖金5000元...",
    "location": "工程训练中心",
    "startTime": "2024-06-15T09:00:00Z",
    "endTime": "2024-06-15T18:00:00Z",
    "maxParticipants": 30,
    "organizer": "机器人协会",
    "category": "比赛"
  }
]
```

#### 1.9.4 `lostfound.json`

```json
[
  {
    "id": "l001",
    "studentId": "2021001002",
    "type": "lost",
    "title": "丢失黑色双肩包",
    "description": "3月20日在图书馆三楼自习室丢失，内有课本和笔记本...",
    "location": "图书馆三楼",
    "contact": "李四 13800138002",
    "status": "open"
  },
  {
    "id": "l002",
    "studentId": "2021001003",
    "type": "found",
    "title": "捡到一串钥匙",
    "description": "3月22日在食堂门口捡到，含3把钥匙和一个挂件...",
    "location": "一食堂门口",
    "contact": "王五 13800138003",
    "status": "open"
  },
  {
    "id": "l003",
    "studentId": "2021001004",
    "type": "lost",
    "title": "丢失水杯",
    "description": "保温杯，黑色，杯身有'加油'字样贴纸...",
    "location": "体育馆",
    "contact": "赵六 13800138004",
    "status": "open"
  },
  {
    "id": "l004",
    "studentId": "2021001001",
    "type": "secondhand",
    "title": "二手大学英语精读课本（上下册）",
    "description": "上下册全套，几乎全新，9成新，原价90元...",
    "location": "东校区",
    "contact": "张三 13800138001",
    "price": 35.0,
    "status": "open"
  },
  {
    "id": "l005",
    "studentId": "2021001005",
    "type": "secondhand",
    "title": "二手山地自行车",
    "description": "捷安特牌，21速，骑行不到100公里...",
    "location": "西校区",
    "contact": "钱七 13800138005",
    "price": 580.0,
    "status": "open"
  },
  {
    "id": "l006",
    "studentId": "2021001002",
    "type": "found",
    "title": "捡到校园卡",
    "description": "学号20210020XX，李姓同学，请联系认领...",
    "location": "教学楼A座",
    "contact": "李四 13800138002",
    "status": "closed"
  }
]
```

**验收标准**：
- [ ] 4 个 JSON 文件创建
- [ ] JSON 格式正确（用 `python -m json.tool` 验证）

---

<a id="phase-2-routing-auth-home"></a>
## Phase 2: Routing, Auth & Home (Day 5-8)

### Task 2.1: 数据层 + 鉴权服务

**目录**：`lib/data/`

#### 2.1.1 `hive_init.dart`

```dart
import 'package:hive_flutter/hive_flutter.dart';
import 'package:hive/hive.dart';
import '../models/user.dart';
import '../models/warranty.dart';
import '../models/lostfound.dart';
import '../models/activity.dart';
import '../models/notice.dart';
import '../models/activity_registration.dart';
import '../models/app_meta.dart';

class HiveBoxes {
  static const String users = 'users';
  static const String warranties = 'warranties';
  static const String lostFound = 'lostfound';
  static const String activities = 'activities';
  static const String notices = 'notices';
  static const String registrations = 'registrations';
  static const String meta = 'meta';
  static const String session = 'session';
}

Future<void> initHive() async {
  await Hive.initFlutter();

  // 注册所有 Adapter
  Hive.registerAdapter(UserAdapter());
  Hive.registerAdapter(WarrantyAdapter());
  Hive.registerAdapter(LostFoundAdapter());
  Hive.registerAdapter(ActivityAdapter());
  Hive.registerAdapter(NoticeAdapter());
  Hive.registerAdapter(ActivityRegistrationAdapter());
  Hive.registerAdapter(AppMetaAdapter());

  // 打开所有 Box
  await Future.wait([
    Hive.openBox<User>(HiveBoxes.users),
    Hive.openBox<Warranty>(HiveBoxes.warranties),
    Hive.openBox<LostFound>(HiveBoxes.lostFound),
    Hive.openBox<Activity>(HiveBoxes.activities),
    Hive.openBox<Notice>(HiveBoxes.notices),
    Hive.openBox<ActivityRegistration>(HiveBoxes.registrations),
    Hive.openBox<AppMeta>(HiveBoxes.meta),
    Hive.openBox<String>(HiveBoxes.session),
  ]);
}
```

> ⚠️ 注意：`if (!Hive.isAdapterRegistered(...))` 等价物要写完整，避免重复注册

#### 2.1.2 `local_cache.dart`

```dart
import 'package:hive/hive.dart';
import '../models/user.dart';
import 'hive_init.dart';

class LocalCache {
  static Box<User> get _users => Hive.box<User>(HiveBoxes.users);
  static Box<String> get _session => Hive.box<String>(HiveBoxes.session);

  // 当前登录用户 ID
  static const String _kCurrentStudentId = 'current_student_id';

  static String? getCurrentStudentId() => _session.get(_kCurrentStudentId);

  static Future<void> setCurrentStudentId(String? id) async {
    if (id == null) {
      await _session.delete(_kCurrentStudentId);
    } else {
      await _session.put(_kCurrentStudentId, id);
    }
  }

  static User? getCurrentUser() {
    final id = getCurrentStudentId();
    if (id == null) return null;
    return _users.get(id);
  }

  static User? getUserByStudentId(String studentId) => _users.get(studentId);
}
```

#### 2.1.3 `seed_data.dart`

```dart
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:hive/hive.dart';
import 'package:crypto/crypto.dart';
import '../models/user.dart';
import '../models/notice.dart';
import '../models/activity.dart';
import '../models/lostfound.dart';
import 'hive_init.dart';

class SeedData {
  static const String _kSeeded = 'seeded_v1';

  /// 计算密码 SHA-256 哈希
  static String hashPassword(String password) {
    return sha256.convert(utf8.encode(password)).toString();
  }

  static Future<bool> isSeeded() async {
    final meta = Hive.box(AppMetaHiveType) as Box;
    // 简化：检查 users box 是否为空
    return Hive.box<User>(HiveBoxes.users).isNotEmpty;
  }

  static Future<void> seedIfNeeded() async {
    if (await isSeeded()) return;
    await _seedUsers();
    await _seedNotices();
    await _seedActivities();
    await _seedLostFound();
  }

  static Future<void> _seedUsers() async {
    final json = await rootBundle.loadString('assets/seed/users.json');
    final list = jsonDecode(json) as List;
    final box = Hive.box<User>(HiveBoxes.users);
    for (final raw in list) {
      final idCardLast6 = raw['idCardLast6'] as String;
      // 首次密码 = 身份证后 6 位
      final passwordHash = hashPassword(idCardLast6);
      final user = User(
        studentId: raw['studentId'] as String,
        name: raw['name'] as String,
        idCardLast6: idCardLast6,
        passwordHash: passwordHash,
        phone: raw['phone'] as String? ?? '',
        email: raw['email'] as String? ?? '',
        department: raw['department'] as String? ?? '',
        major: raw['major'] as String? ?? '',
        grade: raw['grade'] as int? ?? 2024,
        passwordChanged: raw['passwordChanged'] as bool? ?? false,
      );
      await box.put(user.studentId, user);
    }
  }

  static Future<void> _seedNotices() async {
    final json = await rootBundle.loadString('assets/seed/notices.json');
    final list = jsonDecode(json) as List;
    final box = Hive.box<Notice>(HiveBoxes.notices);
    for (final raw in list) {
      final notice = Notice(
        id: raw['id'] as String,
        title: raw['title'] as String,
        content: raw['content'] as String,
        category: raw['category'] as String,
        publisher: raw['publisher'] as String,
        publishDate: DateTime.parse(raw['publishDate'] as String),
        pinned: raw['pinned'] as bool? ?? false,
      );
      await box.put(notice.id, notice);
    }
  }

  static Future<void> _seedActivities() async {
    final json = await rootBundle.loadString('assets/seed/activities.json');
    final list = jsonDecode(json) as List;
    final box = Hive.box<Activity>(HiveBoxes.activities);
    for (final raw in list) {
      final act = Activity(
        id: raw['id'] as String,
        title: raw['title'] as String,
        description: raw['description'] as String,
        location: raw['location'] as String,
        startTime: DateTime.parse(raw['startTime'] as String),
        endTime: DateTime.parse(raw['endTime'] as String),
        maxParticipants: raw['maxParticipants'] as int? ?? 0,
        organizer: raw['organizer'] as String? ?? '',
        category: raw['category'] as String? ?? '其他',
      );
      await box.put(act.id, act);
    }
  }

  static Future<void> _seedLostFound() async {
    final json = await rootBundle.loadString('assets/seed/lostfound.json');
    final list = jsonDecode(json) as List;
    final box = Hive.box<LostFound>(HiveBoxes.lostFound);
    for (final raw in list) {
      final lf = LostFound(
        id: raw['id'] as String,
        studentId: raw['studentId'] as String,
        type: raw['type'] as String,
        title: raw['title'] as String,
        description: raw['description'] as String,
        location: raw['location'] as String,
        contact: raw['contact'] as String,
        price: (raw['price'] as num?)?.toDouble(),
        status: raw['status'] as String? ?? 'open',
      );
      await box.put(lf.id, lf);
    }
  }
}
```

> 注：`AppMetaHiveType` 是简化版占位符，实际可去掉。isSeeded 直接用 `box.isNotEmpty` 即可。

#### 2.1.4 `auth_service.dart`

```dart
import 'package:hive/hive.dart';
import '../models/user.dart';
import 'hive_init.dart';
import 'local_cache.dart';
import 'seed_data.dart';

class AuthResult {
  final bool success;
  final String? message;
  final User? user;

  AuthResult({required this.success, this.message, this.user});
}

class AuthService {
  Box<User> get _users => Hive.box<User>(HiveBoxes.users);

  Future<AuthResult> login({
    required String studentId,
    required String password,
  }) async {
    final user = _users.get(studentId);
    if (user == null) {
      return AuthResult(success: false, message: '学号不存在');
    }
    final hashed = SeedData.hashPassword(password);
    if (user.passwordHash != hashed) {
      return AuthResult(success: false, message: '密码错误');
    }
    await LocalCache.setCurrentStudentId(studentId);
    return AuthResult(success: true, user: user);
  }

  Future<AuthResult> changePassword({
    required String studentId,
    required String oldPassword,
    required String newPassword,
  }) async {
    final user = _users.get(studentId);
    if (user == null) {
      return AuthResult(success: false, message: '用户不存在');
    }
    final oldHashed = SeedData.hashPassword(oldPassword);
    if (user.passwordHash != oldHashed) {
      return AuthResult(success: false, message: '原密码错误');
    }
    if (newPassword.length < 6) {
      return AuthResult(success: false, message: '新密码至少 6 位');
    }
    user.passwordHash = SeedData.hashPassword(newPassword);
    user.passwordChanged = true;
    await user.save();
    return AuthResult(success: true, user: user);
  }

  Future<void> logout() async {
    await LocalCache.setCurrentStudentId(null);
  }

  User? currentUser() => LocalCache.getCurrentUser();
  bool mustChangePassword() {
    final user = currentUser();
    return user != null && !user.passwordChanged;
  }
}
```

#### 2.1.5 `auth_state.dart` & `auth_provider.dart`

**目录**：`lib/providers/`

`auth_state.dart`：

```dart
import '../models/user.dart';

class AuthState {
  final User? user;
  final bool loading;
  final String? error;

  const AuthState({this.user, this.loading = false, this.error});

  AuthState copyWith({User? user, bool? loading, String? error, bool clearUser = false}) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      loading: loading ?? this.loading,
      error: error,
    );
  }

  bool get isAuthenticated => user != null;
  bool get mustChangePassword => user != null && !user.passwordChanged;
}
```

`auth_provider.dart`：

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/auth_service.dart';
import '../data/local_cache.dart';
import '../models/user.dart';
import 'auth_state.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.read(authServiceProvider));
});

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthService _service;
  AuthNotifier(this._service) : super(const AuthState()) {
    _bootstrap();
  }

  void _bootstrap() {
    final user = _service.currentUser();
    if (user != null) {
      state = state.copyWith(user: user);
    }
  }

  Future<bool> login(String studentId, String password) async {
    state = state.copyWith(loading: true, error: null);
    final result = await _service.login(studentId: studentId, password: password);
    if (result.success) {
      state = state.copyWith(user: result.user, loading: false);
      return true;
    } else {
      state = state.copyWith(loading: false, error: result.message);
      return false;
    }
  }

  Future<bool> changePassword(String oldPwd, String newPwd) async {
    final user = state.user;
    if (user == null) return false;
    state = state.copyWith(loading: true, error: null);
    final result = await _service.changePassword(
      studentId: user.studentId,
      oldPassword: oldPwd,
      newPassword: newPwd,
    );
    if (result.success) {
      state = state.copyWith(user: result.user, loading: false);
      return true;
    } else {
      state = state.copyWith(loading: false, error: result.message);
      return false;
    }
  }

  Future<void> logout() async {
    await _service.logout();
    state = const AuthState();
  }

  void refreshUser() {
    final user = LocalCache.getCurrentUser();
    state = state.copyWith(user: user);
  }
}
```

**验收标准**：
- [ ] 5 个文件创建
- [ ] 启动时种子数据正确导入
- [ ] 测试账号 `2021001001` / `011234` 登录成功
- [ ] `flutter test test/auth_service_test.dart` 通过

---

### Task 2.2: 路由 + 应用入口

**目录**：`lib/router/`, `lib/`

#### 2.2.1 `app_router.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../pages/splash_page.dart';
import '../pages/login_page.dart';
import '../pages/change_password_page.dart';
import '../pages/home_page.dart';
import '../pages/about_page.dart';
import '../pages/notice_list_page.dart';
import '../pages/notice_detail_page.dart';
import '../pages/activity_list_page.dart';
import '../pages/activity_detail_page.dart';
import '../pages/lostfound_list_page.dart';
import '../pages/lostfound_form_page.dart';
import '../pages/lostfound_detail_page.dart';
import '../pages/warranty_list_page.dart';
import '../pages/warranty_form_page.dart';
import '../pages/warranty_detail_page.dart';
import '../pages/barcode_scan_page.dart';
import '../pages/ocr_text_page.dart';
import '../pages/profile_page.dart';
import '../pages/edit_profile_page.dart';
import '../pages/feedback_page.dart';
import '../providers/auth_provider.dart';

final routerProvider = Provider<GoRouter>((ref) {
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
      // 未登录
      if (loc == '/splash' || loc == '/login') return null;
      return '/login';
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashPage()),
      GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
      GoRoute(
        path: '/change-password',
        builder: (_, __) => const ChangePasswordPage(),
      ),
      GoRoute(path: '/home', builder: (_, __) => const HomePage()),

      // 公告
      GoRoute(path: '/notices', builder: (_, __) => const NoticeListPage()),
      GoRoute(
        path: '/notices/:id',
        builder: (_, s) => NoticeDetailPage(id: s.pathParameters['id']!),
      ),

      // 活动
      GoRoute(path: '/activities', builder: (_, __) => const ActivityListPage()),
      GoRoute(
        path: '/activities/:id',
        builder: (_, s) => ActivityDetailPage(id: s.pathParameters['id']!),
      ),

      // 失物招领
      GoRoute(path: '/lostfound', builder: (_, __) => const LostFoundListPage()),
      GoRoute(
        path: '/lostfound/new',
        builder: (_, __) => const LostFoundFormPage(),
      ),
      GoRoute(
        path: '/lostfound/:id',
        builder: (_, s) => LostFoundDetailPage(id: s.pathParameters['id']!),
      ),

      // 资产保修
      GoRoute(path: '/warranty', builder: (_, __) => const WarrantyListPage()),
      GoRoute(
        path: '/warranty/new',
        builder: (_, __) => const WarrantyFormPage(),
      ),
      GoRoute(
        path: '/warranty/:id',
        builder: (_, s) => WarrantyDetailPage(id: s.pathParameters['id']!),
      ),

      // 扫码 & OCR
      GoRoute(
        path: '/barcode-scan',
        builder: (_, __) => const BarcodeScanPage(),
      ),
      GoRoute(
        path: '/ocr-text',
        builder: (_, __) => const OcrTextPage(),
      ),

      // 个人中心
      GoRoute(path: '/profile', builder: (_, __) => const ProfilePage()),
      GoRoute(path: '/profile/edit', builder: (_, __) => const EditProfilePage()),
      GoRoute(path: '/feedback', builder: (_, __) => const FeedbackPage()),
      GoRoute(path: '/about', builder: (_, __) => const AboutPage()),
    ],
  );
});

class AuthRefreshNotifier extends ChangeNotifier {
  AuthRefreshNotifier(Ref ref) {
    ref.listen(authProvider, (_, __) => notifyListeners());
  }
}
```

#### 2.2.2 `app.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

class SchoolLifeApp extends ConsumerWidget {
  const SchoolLifeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: '趣生活',
      theme: AppTheme.light,
      debugShowCheckedModeBanner: false,
      routerConfig: router,
    );
  }
}
```

#### 2.2.3 `main.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';
import 'data/hive_init.dart';
import 'data/seed_data.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initHive();
  await SeedData.seedIfNeeded();
  runApp(const ProviderScope(child: SchoolLifeApp()));
}
```

**验收标准**：
- [ ] 启动后能进入 splash
- [ ] 未登录跳 login
- [ ] 登录后跳 home
- [ ] 首次登录跳 change-password
- [ ] `flutter analyze` 无错误

---

### Task 2.3: 4 个鉴权/通用页面

**目录**：`lib/pages/`

#### 2.3.1 `splash_page.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) context.go('/login');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(Icons.school, size: 56, color: AppColors.primary),
            ),
            const SizedBox(height: 24),
            Text('趣生活', style: AppTypography.h1.copyWith(color: Colors.white)),
            const SizedBox(height: 8),
            Text('SchoolLife', style: AppTypography.body.copyWith(color: Colors.white70)),
            const SizedBox(height: 48),
            const CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}
```

#### 2.3.2 `login_page.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../components/primary_button.dart';
import '../components/app_form_field.dart';
import '../providers/auth_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/app_spacing.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _studentIdCtrl = TextEditingController(text: '2021001001');
  final _passwordCtrl = TextEditingController(text: '011234');
  bool _obscure = true;

  @override
  void dispose() {
    _studentIdCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref.read(authProvider.notifier).login(
          _studentIdCtrl.text.trim(),
          _passwordCtrl.text,
        );
    if (!mounted) return;
    if (ok) {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 48),
                Center(
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(Icons.school, color: Colors.white, size: 48),
                  ),
                ),
                const SizedBox(height: 24),
                Text('欢迎登录', style: AppTypography.h1, textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text('趣生活 · 校园生活服务', style: AppTypography.body.copyWith(color: AppColors.textSecondary), textAlign: TextAlign.center),
                const SizedBox(height: 48),
                AppFormField(
                  label: '学号',
                  controller: _studentIdCtrl,
                  hint: '请输入学号',
                  keyboardType: TextInputType.number,
                  validator: (v) => (v == null || v.isEmpty) ? '请输入学号' : null,
                ),
                const SizedBox(height: AppSpacing.md),
                AppFormField(
                  label: '密码',
                  controller: _passwordCtrl,
                  hint: '首次密码为身份证后 6 位',
                  obscure: _obscure,
                  suffixIcon: IconButton(
                    icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                  validator: (v) => (v == null || v.isEmpty) ? '请输入密码' : null,
                ),
                if (state.error != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(state.error!, style: const TextStyle(color: AppColors.error)),
                ],
                const SizedBox(height: AppSpacing.lg),
                PrimaryButton(
                  label: '登录',
                  loading: state.loading,
                  onPressed: _submit,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  '测试账号：2021001001 / 011234',
                  style: AppTypography.caption,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
```

#### 2.3.3 `change_password_page.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../components/primary_button.dart';
import '../components/app_form_field.dart';
import '../providers/auth_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/app_spacing.dart';

class ChangePasswordPage extends ConsumerStatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  ConsumerState<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends ConsumerState<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _oldCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  @override
  void dispose() {
    _oldCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_newCtrl.text != _confirmCtrl.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('两次输入的密码不一致')),
      );
      return;
    }
    final ok = await ref.read(authProvider.notifier).changePassword(
          _oldCtrl.text,
          _newCtrl.text,
        );
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('密码修改成功')),
      );
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('修改密码')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.warningSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber, color: AppColors.warning),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '首次登录请修改默认密码',
                          style: AppTypography.body.copyWith(color: AppColors.warning),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppFormField(
                  label: '原密码',
                  controller: _oldCtrl,
                  obscure: true,
                  validator: (v) => (v == null || v.isEmpty) ? '请输入原密码' : null,
                ),
                const SizedBox(height: AppSpacing.md),
                AppFormField(
                  label: '新密码',
                  controller: _newCtrl,
                  obscure: true,
                  hint: '至少 6 位',
                  validator: (v) => (v == null || v.length < 6) ? '新密码至少 6 位' : null,
                ),
                const SizedBox(height: AppSpacing.md),
                AppFormField(
                  label: '确认新密码',
                  controller: _confirmCtrl,
                  obscure: true,
                  validator: (v) => (v == null || v.isEmpty) ? '请确认新密码' : null,
                ),
                if (state.error != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(state.error!, style: const TextStyle(color: AppColors.error)),
                ],
                const SizedBox(height: AppSpacing.lg),
                PrimaryButton(
                  label: '确认修改',
                  loading: state.loading,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
```

#### 2.3.4 `about_page.dart`

```dart
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/app_spacing.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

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
                child: const Icon(Icons.school, color: Colors.white, size: 56),
              ),
              const SizedBox(height: 16),
              Text('趣生活', style: AppTypography.h1),
              const SizedBox(height: 4),
              Text('SchoolLife v1.0.0', style: AppTypography.caption),
              const SizedBox(height: 32),
              _AboutItem(icon: Icons.info_outline, label: '应用介绍', value: '校园生活服务一体化平台'),
              _AboutItem(icon: Icons.fingerprint, label: '包名', value: 'com.schoollife.app'),
              _AboutItem(icon: Icons.layers, label: '技术栈', value: 'Flutter + Riverpod + Hive'),
              _AboutItem(icon: Icons.code, label: '支持最低系统', value: 'Android 5.0 (API 21)'),
              _AboutItem(icon: Icons.school_outlined, label: '课程', value: '移动应用开发课程作业'),
              const SizedBox(height: 32),
              Text(
                '© 2024 趣生活 Team',
                style: AppTypography.caption,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AboutItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _AboutItem({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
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
```

**验收标准**：
- [ ] 4 个页面文件创建
- [ ] 登录跳转流程正常
- [ ] 改密页可成功改密

---

### Task 2.4: 首页 + 天气服务

**目录**：`lib/services/`, `lib/pages/`

#### 2.4.1 `weather_service.dart`

```dart
import 'package:dio/dio.dart';

class WeatherInfo {
  final String city;
  final String temperature;
  final String description;
  final String iconCode;
  final String? airQuality;

  WeatherInfo({
    required this.city,
    required this.temperature,
    required this.description,
    required this.iconCode,
    this.airQuality,
  });
}

class WeatherService {
  // ⚠️ 课程作业使用的开发 key，过期不影响核心功能
  static const String _apiKey = 'YOUR_QWEATHER_API_KEY';
  static const String _baseUrl = 'https://devapi.qweather.com/v7';

  final Dio _dio;

  WeatherService({Dio? dio}) : _dio = dio ?? Dio();

  /// 获取实时天气（带 Mock 降级）
  Future<WeatherInfo> getCurrentWeather(String cityId) async {
    try {
      final resp = await _dio.get(
        '$_baseUrl/weather/now',
        queryParameters: {'location': cityId, 'key': _apiKey},
      );
      if (resp.statusCode == 200 && resp.data['code'] == '200') {
        final now = resp.data['now'];
        return WeatherInfo(
          city: cityId,
          temperature: now['temp'] as String,
          description: _mapDescription(now['text'] as String),
          iconCode: now['icon'] as String,
        );
      }
      throw Exception('API 返回错误');
    } catch (e) {
      // 课程作业版：API 失败时使用 Mock 数据
      return WeatherInfo(
        city: '北京',
        temperature: '22',
        description: '晴',
        iconCode: '100',
      );
    }
  }

  String _mapDescription(String text) => text;
}
```

#### 2.4.2 `home_page.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../components/weather_card.dart';
import '../components/notice_card.dart';
import '../components/service_card.dart';
import '../components/section_header.dart';
import '../models/notice.dart';
import '../data/hive_init.dart';
import '../providers/auth_provider.dart';
import '../services/weather_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/app_spacing.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  late Future<WeatherInfo> _weatherFuture;

  @override
  void initState() {
    super.initState();
    _weatherFuture = WeatherService().getCurrentWeather('101010100');
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text('趣生活', style: AppTypography.h3),
            if (user != null)
              Text(
                '你好，${user.name}',
                style: AppTypography.caption,
              ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => context.push('/profile'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {
            _weatherFuture = WeatherService().getCurrentWeather('101010100');
          });
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              FutureBuilder<WeatherInfo>(
                future: _weatherFuture,
                builder: (context, snap) {
                  if (snap.hasData) {
                    return WeatherCard(
                      city: snap.data!.city,
                      temperature: snap.data!.temperature,
                      description: snap.data!.description,
                      icon: Icons.wb_sunny,
                      airQuality: snap.data!.airQuality,
                    );
                  }
                  return Container(
                    height: 120,
                    margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.divider,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Center(child: CircularProgressIndicator()),
                  );
                },
              ),
              const SizedBox(height: 16),
              const SectionHeader(title: '校园公告'),
              _NoticeList(),
              const SizedBox(height: 8),
              const SectionHeader(title: '生活服务'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 4,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  children: [
                    ServiceCard(icon: Icons.build, title: '资产保修', color: AppColors.primary, onTap: () => context.push('/warranty')),
                    ServiceCard(icon: Icons.search, title: '失物招领', color: AppColors.cta, onTap: () => context.push('/lostfound')),
                    ServiceCard(icon: Icons.event, title: '活动报名', color: Colors.purple, onTap: () => context.push('/activities')),
                    ServiceCard(icon: Icons.notifications, title: '公告', color: Colors.orange, onTap: () => context.push('/notices')),
                    ServiceCard(icon: Icons.qr_code_scanner, title: '扫码', color: Colors.teal, onTap: () => context.push('/barcode-scan')),
                    ServiceCard(icon: Icons.text_fields, title: '文字识别', color: Colors.indigo, onTap: () => context.push('/ocr-text')),
                    ServiceCard(icon: Icons.feedback, title: '反馈', color: Colors.pink, onTap: () => context.push('/feedback')),
                    ServiceCard(icon: Icons.info, title: '关于', color: Colors.blueGrey, onTap: () => context.push('/about')),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoticeList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final box = Hive.box<Notice>(HiveBoxes.notices);
    final notices = box.values.toList()
      ..sort((a, b) {
        if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
        return b.publishDate.compareTo(a.publishDate);
      });
    final preview = notices.take(3).toList();
    if (preview.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Text('暂无公告', style: AppTypography.caption),
      );
    }
    return Column(
      children: preview
          .map((n) => NoticeCard(
                title: n.title,
                summary: n.content,
                date: n.publishDate.toString().substring(0, 10),
                category: n.category,
                onTap: () => context.push('/notices/${n.id}'),
              ))
          .toList(),
    );
  }
}
```

**验收标准**：
- [ ] 首页正常显示
- [ ] 天气卡片能加载（API 失败有 Mock）
- [ ] 公告列表显示前 3 条
- [ ] 8 个服务入口可点击

---

<a id="phase-3-ocr-plugins"></a>
## Phase 3: Native OCR Plugins (Day 9-12)

### Task 3.1: ML Kit 条形码识别 Plugin

**目录**：`android/app/src/main/java/com/schoollife/app/plugins/`

#### 3.1.1 `BarcodePlugin.java`

```java
package com.schoollife.app.plugins;

import android.app.Activity;
import androidx.annotation.NonNull;
import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.embedding.engine.plugins.activity.ActivityAware;
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;

public class BarcodePlugin implements FlutterPlugin, ActivityAware, MethodChannel.MethodCallHandler {
    private static final String CHANNEL = "com.schoollife.app/barcode";

    private MethodChannel channel;
    private Activity activity;

    @Override
    public void onAttachedToEngine(@NonNull FlutterPluginBinding binding) {
        channel = new MethodChannel(binding.getBinaryMessenger(), CHANNEL);
        channel.setMethodCallHandler(this);
    }

    @Override
    public void onMethodCall(@NonNull MethodCall call, @NonNull MethodChannel.Result result) {
        if (call.method.equals("scan")) {
            if (activity == null) {
                result.error("NO_ACTIVITY", "Activity not attached", null);
                return;
            }
            BarcodeScanActivity.start(activity, channel);
            result.success(null);
        } else {
            result.notImplemented();
        }
    }

    @Override
    public void onAttachedToActivity(@NonNull ActivityPluginBinding binding) {
        this.activity = binding.getActivity();
    }

    @Override
    public void onDetachedFromActivity() { this.activity = null; }

    @Override
    public void onDetachedFromEngine(@NonNull FlutterPluginBinding binding) {
        channel.setMethodCallHandler(null);
    }
}
```

#### 3.1.2 `BarcodeScanActivity.java`

```java
package com.schoollife.app.plugins;

import android.Manifest;
import android.app.Activity;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.os.Bundle;
import android.util.Size;
import android.widget.FrameLayout;
import android.widget.TextView;
import android.widget.Toast;

import androidx.annotation.NonNull;
import androidx.appcompat.app.AppCompatActivity;
import androidx.camera.core.CameraSelector;
import androidx.camera.core.ImageAnalysis;
import androidx.camera.core.Preview;
import androidx.camera.lifecycle.ProcessCameraProvider;
import androidx.camera.view.PreviewView;
import androidx.core.app.ActivityCompat;
import androidx.core.content.ContextCompat;

import com.google.common.util.concurrent.ListenableFuture;
import com.google.mlkit.vision.barcode.BarcodeScanner;
import com.google.mlkit.vision.barcode.BarcodeScannerOptions;
import com.google.mlkit.vision.barcode.BarcodeScanning;
import com.google.mlkit.vision.barcode.common.Barcode;
import com.google.mlkit.vision.camera.CameraSource;
import com.google.mlkit.vision.common.InputImage;

import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.atomic.AtomicBoolean;

import io.flutter.plugin.common.MethodChannel;

public class BarcodeScanActivity extends AppCompatActivity {
    private static final int CAMERA_PERMISSION_REQUEST = 1001;
    private static MethodChannel staticChannel;
    private static BarcodeScanActivity instance;

    private PreviewView previewView;
    private BarcodeScanner scanner;
    private ExecutorService cameraExecutor;
    private final AtomicBoolean handled = new AtomicBoolean(false);

    public static void start(Activity activity, MethodChannel channel) {
        staticChannel = channel;
        Intent intent = new Intent(activity, BarcodeScanActivity.class);
        activity.startActivity(intent);
    }

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        instance = this;

        FrameLayout root = new FrameLayout(this);
        previewView = new PreviewView(this);
        root.addView(previewView, new FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.MATCH_PARENT));

        TextView hint = new TextView(this);
        hint.setText("将条形码/二维码对准取景框");
        hint.setTextColor(0xFFFFFFFF);
        hint.setBackgroundColor(0x80000000);
        hint.setPadding(40, 20, 40, 20);
        FrameLayout.LayoutParams hintParams = new FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.WRAP_CONTENT,
                FrameLayout.LayoutParams.WRAP_CONTENT);
        hintParams.gravity = android.view.Gravity.TOP | android.view.Gravity.CENTER_HORIZONTAL;
        hintParams.topMargin = 80;
        root.addView(hint, hintParams);

        setContentView(root);

        cameraExecutor = Executors.newSingleThreadExecutor();

        BarcodeScannerOptions options = new BarcodeScannerOptions.Builder()
                .setBarcodeFormats(
                        Barcode.FORMAT_QR_CODE,
                        Barcode.FORMAT_CODE_128,
                        Barcode.FORMAT_CODE_39,
                        Barcode.FORMAT_EAN_13,
                        Barcode.FORMAT_EAN_8)
                .build();
        scanner = BarcodeScanning.getClient(options);

        if (ContextCompat.checkSelfPermission(this, Manifest.permission.CAMERA)
                == PackageManager.PERMISSION_GRANTED) {
            startCamera();
        } else {
            ActivityCompat.requestPermissions(this,
                    new String[]{Manifest.permission.CAMERA},
                    CAMERA_PERMISSION_REQUEST);
        }
    }

    @Override
    public void onRequestPermissionsResult(int requestCode, @NonNull String[] permissions,
                                           @NonNull int[] grantResults) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults);
        if (requestCode == CAMERA_PERMISSION_REQUEST) {
            if (grantResults.length > 0 && grantResults[0] == PackageManager.PERMISSION_GRANTED) {
                startCamera();
            } else {
                Toast.makeText(this, "需要相机权限", Toast.LENGTH_SHORT).show();
                finish();
            }
        }
    }

    private void startCamera() {
        ListenableFuture<ProcessCameraProvider> cameraProviderFuture =
                ProcessCameraProvider.getInstance(this);

        cameraProviderFuture.addListener(() -> {
            try {
                ProcessCameraProvider cameraProvider = cameraProviderFuture.get();

                Preview preview = new Preview.Builder().build();
                preview.setSurfaceProvider(previewView.getSurfaceProvider());

                ImageAnalysis analysis = new ImageAnalysis.Builder()
                        .setBackpressureStrategy(ImageAnalysis.STRATEGY_KEEP_ONLY_LATEST)
                        .build();

                analysis.setAnalyzer(cameraExecutor, imageProxy -> {
                    if (handled.get()) {
                        imageProxy.close();
                        return;
                    }
                    @SuppressWarnings("UnsafeOptInUsageError")
                    InputImage image = InputImage.fromMediaImage(
                            imageProxy.getImage(), imageProxy.getImageInfo().getRotationDegrees());
                    scanner.process(image)
                            .addOnSuccessListener(barcodes -> {
                                if (!barcodes.isEmpty() && handled.compareAndSet(false, true)) {
                                    String value = barcodes.get(0).getRawValue();
                                    runOnUiThread(() -> {
                                        if (staticChannel != null) {
                                            staticChannel.invokeMethod("onResult", value);
                                        }
                                        finish();
                                    });
                                }
                            })
                            .addOnCompleteListener(task -> imageProxy.close());
                });

                cameraProvider.bindToLifecycle(this, CameraSelector.DEFAULT_BACK_CAMERA,
                        preview, analysis);
            } catch (Exception e) {
                e.printStackTrace();
            }
        }, ContextCompat.getMainExecutor(this));
    }

    @Override
    protected void onDestroy() {
        super.onDestroy();
        if (scanner != null) scanner.close();
        if (cameraExecutor != null) cameraExecutor.shutdown();
        instance = null;
    }
}
```

#### 3.1.3 在 `MainActivity.java` 中注册

修改 [MainActivity.java](file:///e:/Android%20xiangmu/school%20life/android/app/src/main/java/com/schoollife/app/MainActivity.java)：

```java
package com.schoollife.app;

import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import com.schoollife.app.plugins.BarcodePlugin;

public class MainActivity extends FlutterActivity {
    @Override
    public void configureFlutterEngine(FlutterEngine flutterEngine) {
        super.configureFlutterEngine(flutterEngine);
        flutterEngine.getPlugins().add(new BarcodePlugin());
    }
}
```

#### 3.1.4 `android/app/build.gradle` 添加依赖

```gradle
dependencies {
    implementation 'androidx.camera:camera-core:1.3.4'
    implementation 'androidx.camera:camera-camera2:1.3.4'
    implementation 'androidx.camera:camera-lifecycle:1.3.4'
    implementation 'androidx.camera:camera-view:1.3.4'
    implementation 'com.google.mlkit:barcode-scanning:17.2.0'
}
```

#### 3.1.5 在 `AndroidManifest.xml` 中注册 Activity

```xml
<application ...>
    <activity
        android:name=".plugins.BarcodeScanActivity"
        android:exported="false"
        android:screenOrientation="portrait"
        android:theme="@style/Theme.AppCompat.Light.NoActionBar" />
</application>
```

**验收标准**：
- [ ] 插件编译通过
- [ ] 启动扫码页能请求相机权限
- [ ] 识别到条形码/二维码自动关闭并返回结果

---

### Task 3.2: Paddle-Lite OCR Plugin (含降级方案)

**目录**：`android/app/src/main/java/com/schoollife/app/plugins/paddle/`

> 由于 Paddle-Lite 集成复杂，提供两条路：3.2-A 完整实现 / 3.2-FB ML Kit 文字识别降级。

#### 3.2-A 完整实现（如时间充裕）

**PaddleOcrPlugin.java**：

```java
package com.schoollife.app.plugins.paddle;

import android.app.Activity;
import android.content.Intent;
import androidx.annotation.NonNull;
import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.embedding.engine.plugins.activity.ActivityAware;
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;
import io.flutter.plugin.common.MethodChannel.Result;

import com.schoollife.app.plugins.BarcodeScanActivity;

public class PaddleOcrPlugin implements FlutterPlugin, ActivityAware, MethodChannel.MethodCallHandler {
    private static final String CHANNEL = "com.schoollife.app/ocr";
    private MethodChannel channel;
    private Activity activity;

    @Override
    public void onAttachedToEngine(@NonNull FlutterPluginBinding binding) {
        channel = new MethodChannel(binding.getBinaryMessenger(), CHANNEL);
        channel.setMethodCallHandler(this);
    }

    @Override
    public void onMethodCall(@NonNull MethodCall call, @NonNull Result result) {
        if (call.method.equals("recognizeFromCamera")) {
            OcrCaptureActivity.start(activity, channel);
            result.success(null);
        } else if (call.method.equals("recognizeFromPath")) {
            String path = call.argument("path");
            // 在后台线程执行 OCR
            new Thread(() -> {
                try {
                    OcrPredictor predictor = new OcrPredictor(activity);
                    String text = predictor.runOcr(path);
                    activity.runOnUiThread(() -> result.success(text));
                } catch (Exception e) {
                    result.error("OCR_ERROR", e.getMessage(), null);
                }
            }).start();
        } else {
            result.notImplemented();
        }
    }

    @Override public void onAttachedToActivity(@NonNull ActivityPluginBinding b) { this.activity = b.getActivity(); }
    @Override public void onDetachedFromActivity() { this.activity = null; }
    @Override public void onDetachedFromEngine(@NonNull FlutterPluginBinding b) { channel.setMethodCallHandler(null); }
}
```

**OcrPredictor.java**：

```java
package com.schoollife.app.plugins.paddle;

import android.content.Context;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;

import com.baidu.paddle.lite.MobileConfig;
import com.baidu.paddle.lite.PaddlePredictor;
import com.baidu.paddle.lite.Tensor;

import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.util.Collections;
import java.util.List;

public class OcrPredictor {
    private final Context context;
    private PaddlePredictor detector;
    private PaddlePredictor recognizer;

    public OcrPredictor(Context context) {
        this.context = context;
        try {
            String detModelPath = copyAssetToCache("ocr/det/model.nb");
            String recModelPath = copyAssetToCache("ocr/rec/model.nb");
            String dictPath = copyAssetToCache("ocr/rec/dict.txt");

            MobileConfig detConfig = new MobileConfig();
            detConfig.setModelFromFile(detModelPath);
            detector = PaddlePredictor.createPaddlePredictor(detConfig);

            MobileConfig recConfig = new MobileConfig();
            recConfig.setModelFromFile(recModelPath);
            recognizer = PaddlePredictor.createPaddlePredictor(recConfig);
        } catch (Exception e) {
            throw new RuntimeException("OCR init failed: " + e.getMessage(), e);
        }
    }

    public String runOcr(String imagePath) {
        Bitmap bitmap = BitmapFactory.decodeFile(imagePath);
        // 1. 检测文字区域 (简化：假设整张图为文字区域)
        // 2. 识别
        // 3. 拼接结果
        return recognizeLines(bitmap);
    }

    private String recognizeLines(Bitmap bitmap) {
        // 简化：直接送整张图到 recognizer
        Bitmap resized = Bitmap.createScaledBitmap(bitmap, 320, 320, true);
        float[] inputData = bitmapToFloatArray(resized);

        Tensor input = recognizer.getInput(0);
        input.setData(inputData);

        recognizer.run();

        // 读取输出 (CTC decode, 这里简化为原始 logits → dict 查表)
        // ... 实际实现参考 PaddleOCR Android Demo
        return "识别的文字内容";
    }

    private float[] bitmapToFloatArray(Bitmap bmp) {
        int w = bmp.getWidth(), h = bmp.getHeight();
        int[] pixels = new int[w * h];
        bmp.getPixels(pixels, 0, w, 0, 0, w, h);
        float[] data = new float[3 * w * h];
        for (int i = 0; i < pixels.length; i++) {
            int c = pixels[i];
            data[i] = ((c >> 16) & 0xFF) / 255.0f;          // R
            data[w * h + i] = ((c >> 8) & 0xFF) / 255.0f;   // G
            data[2 * w * h + i] = (c & 0xFF) / 255.0f;      // B
        }
        return data;
    }

    private String copyAssetToCache(String assetPath) throws IOException {
        File out = new File(context.getCacheDir(), assetPath);
        out.getParentFile().mkdirs();
        try (InputStream in = context.getAssets().open(assetPath);
             FileOutputStream fos = new FileOutputStream(out)) {
            byte[] buf = new byte[8192];
            int n;
            while ((n = in.read(buf)) > 0) fos.write(buf, 0, n);
        }
        return out.getAbsolutePath();
    }
}
```

**`android/app/build.gradle` 添加 Paddle 依赖**：

```gradle
android {
    defaultConfig {
        ndk {
            abiFilters 'armeabi-v7a', 'arm64-v8a'
        }
    }
    externalNativeBuild {
        cmake {
            path "src/main/cpp/CMakeLists.txt"
        }
    }
}

dependencies {
    implementation 'com.baidu.paddle:paddle-lite:2.10.0'
}
```

**放置 Paddle 模型到** `android/app/src/main/assets/ocr/`：
- `ocr/det/model.nb`
- `ocr/rec/model.nb`
- `ocr/rec/dict.txt`

> ⚠️ 完整实现预计 +2 天工作量。

#### 3.2-FB 降级方案：ML Kit Text Recognition

> 适合时间紧张时使用，功能满足作业展示。

**修改 PaddleOcrPlugin.java**：

```java
// 替换 OcrPredictor 调用
import com.google.mlkit.vision.text.TextRecognition;
import com.google.mlkit.vision.text.TextRecognizer;
import com.google.mlkit.vision.text.latin.TextRecognizerOptions;
import com.google.mlkit.vision.common.InputImage;

public class PaddleOcrPlugin implements ... {
    private TextRecognizer recognizer;

    public PaddleOcrPlugin() {
        recognizer = TextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS);
    }

    // 在 recognizeFromPath 中：
    try {
        InputImage image = InputImage.fromFilePath(activity, Uri.fromFile(new File(path)));
        recognizer.process(image)
            .addOnSuccessListener(visionText -> result.success(visionText.getText()))
            .addOnFailureListener(e -> result.error("OCR_ERROR", e.getMessage(), null));
    } catch (IOException e) {
        result.error("OCR_ERROR", e.getMessage(), null);
    }
}
```

**build.gradle**：

```gradle
dependencies {
    implementation 'com.google.mlkit:text-recognition:16.0.0'
}
```

> 中文识别需改用 `com.google.mlkit:text-recognition-chinese:16.0.0`

**验收标准（任一方案）**：
- [ ] 拍照或选择图片
- [ ] 返回识别文字
- [ ] 文字可填入报修表单

**Phase 3 结束标志**：
- [ ] 条形码扫码能用
- [ ] OCR 文字识别能用

---

### Task 3.3: Flutter 端 OCR/扫码 Service + Provider

**目录**：`lib/services/`, `lib/providers/`

#### 3.3.1 `barcode_service.dart`

```dart
import 'package:flutter/services.dart';

class BarcodeService {
  static const MethodChannel _channel = MethodChannel('com.schoollife.app/barcode');

  /// 启动扫码页并返回结果
  static Future<String?> scan() async {
    try {
      final completer = _ScanCompleter();
      _channel.setMethodCallHandler((call) async {
        if (call.method == 'onResult') {
          completer.complete(call.arguments as String?);
        }
        return null;
      });
      await _channel.invokeMethod('scan');
      return await completer.future;
    } on PlatformException catch (e) {
      throw Exception('扫码失败: ${e.message}');
    }
  }
}

class _ScanCompleter {
  final _completer = _Completer();
  Future<String?> get future => _completer.future;
  void complete(String? value) => _completer.complete(value);
}

class _Completer {
  String? _value;
  bool _done = false;
  Future<String?> get future async {
    while (!_done) {
      await Future.delayed(const Duration(milliseconds: 50));
    }
    return _value;
  }
  void complete(String? value) {
    _value = value;
    _done = true;
  }
}
```

> ⚠️ 简化实现：实际推荐用 `package:flutter/foundation.dart` 的 `Completer<T>`

```dart
// 推荐实现
import 'dart:async';
import 'package:flutter/services.dart';

class BarcodeService {
  static const MethodChannel _channel = MethodChannel('com.schoollife.app/barcode');

  static Future<String?> scan() async {
    final completer = Completer<String?>();
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onResult') {
        completer.complete(call.arguments as String?);
      }
      return null;
    });
    await _channel.invokeMethod('scan');
    return completer.future;
  }
}
```

#### 3.3.2 `paddle_ocr_service.dart`

```dart
import 'dart:async';
import 'package:flutter/services.dart';

class PaddleOcrService {
  static const MethodChannel _channel = MethodChannel('com.schoollife.app/ocr');

  /// 拍照并识别
  static Future<String?> recognizeFromCamera() async {
    final completer = Completer<String?>();
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onResult') {
        completer.complete(call.arguments as String?);
      }
      return null;
    });
    await _channel.invokeMethod('recognizeFromCamera');
    return completer.future;
  }

  /// 从图片路径识别
  static Future<String> recognizeFromPath(String path) async {
    final result = await _channel.invokeMethod<String>('recognizeFromPath', {'path': path});
    return result ?? '';
  }
}
```

#### 3.3.3 `asset_parser.dart`

```dart
import 'package:flutter/services.dart';
import 'paddle_ocr_service.dart';

class AssetParser {
  /// 通过扫码获取资产编号
  static Future<String?> scanAssetCode() async {
    return await BarcodeService.scan();
  }

  /// 通过 OCR 识别资产名称
  static Future<String> ocrAssetName() async {
    final text = await PaddleOcrService.recognizeFromCamera();
    // 简单截取：取第一行非空文字作为资产名
    final line = (text ?? '')
        .split('\n')
        .map((l) => l.trim())
        .firstWhere((l) => l.isNotEmpty, orElse: () => '识别失败');
    return line;
  }
}
```

#### 3.3.4 `ocr_provider.dart`

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/barcode_service.dart';
import '../services/paddle_ocr_service.dart';

class OcrState {
  final String? lastBarcode;
  final String? lastText;
  final bool loading;
  final String? error;

  const OcrState({this.lastBarcode, this.lastText, this.loading = false, this.error});

  OcrState copyWith({String? lastBarcode, String? lastText, bool? loading, String? error}) {
    return OcrState(
      lastBarcode: lastBarcode ?? this.lastBarcode,
      lastText: lastText ?? this.lastText,
      loading: loading ?? this.loading,
      error: error,
    );
  }
}

final ocrProvider = StateNotifierProvider<OcrNotifier, OcrState>((ref) {
  return OcrNotifier();
});

class OcrNotifier extends StateNotifier<OcrState> {
  OcrNotifier() : super(const OcrState());

  Future<String?> scan() async {
    state = state.copyWith(loading: true, error: null);
    try {
      final value = await BarcodeService.scan();
      state = state.copyWith(lastBarcode: value, loading: false);
      return value;
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
      return null;
    }
  }

  Future<String?> recognize() async {
    state = state.copyWith(loading: true, error: null);
    try {
      final value = await PaddleOcrService.recognizeFromCamera();
      state = state.copyWith(lastText: value, loading: false);
      return value;
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
      return null;
    }
  }
}
```

**验收标准**：
- [ ] 3 个 Service 编译通过
- [ ] Provider 正常

---

<a id="phase-4-warranty"></a>
## Phase 4: Asset Warranty Module (Day 13-14)

### Task 4.1: 扫码 + OCR 页面

**目录**：`lib/pages/`

#### 4.1.1 `barcode_scan_page.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/ocr_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/app_spacing.dart';

class BarcodeScanPage extends ConsumerStatefulWidget {
  const BarcodeScanPage({super.key});

  @override
  ConsumerState<BarcodeScanPage> createState() => _BarcodeScanPageState();
}

class _BarcodeScanPageState extends ConsumerState<BarcodeScanPage> {
  String? _result;

  @override
  void initState() {
    super.initState();
    _startScan();
  }

  Future<void> _startScan() async {
    final result = await ref.read(ocrProvider.notifier).scan();
    if (!mounted) return;
    if (result != null && result.isNotEmpty) {
      setState(() => _result = result);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('识别成功：$result')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(ocrProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('扫码')),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.qr_code_2, size: 120, color: AppColors.primary),
                const SizedBox(height: 24),
                Text('请将条形码 / 二维码对准相机', style: AppTypography.bodyLarge),
                const SizedBox(height: 12),
                Text('支持 QR Code / Code 128 / EAN-13', style: AppTypography.caption),
                const SizedBox(height: 32),
                if (state.loading)
                  const CircularProgressIndicator()
                else if (_result != null) ...[
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.successSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.check_circle, color: AppColors.success, size: 48),
                        const SizedBox(height: 8),
                        Text('识别结果', style: AppTypography.caption),
                        const SizedBox(height: 4),
                        SelectableText(_result!, style: AppTypography.bodyLarge),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => context.pop(_result),
                          icon: const Icon(Icons.check),
                          label: const Text('使用此结果'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _startScan,
                          icon: const Icon(Icons.refresh),
                          label: const Text('重新扫码'),
                        ),
                      ),
                    ],
                  ),
                ] else
                  ElevatedButton.icon(
                    onPressed: _startScan,
                    icon: const Icon(Icons.qr_code_scanner),
                    label: const Text('开始扫码'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
```

#### 4.1.2 `ocr_text_page.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../services/paddle_ocr_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/app_spacing.dart';
import '../components/primary_button.dart';

class OcrTextPage extends ConsumerStatefulWidget {
  const OcrTextPage({super.key});

  @override
  ConsumerState<OcrTextPage> createState() => _OcrTextPageState();
}

class _OcrTextPageState extends ConsumerState<OcrTextPage> {
  File? _image;
  String? _result;
  bool _loading = false;

  Future<void> _pickAndRecognize(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source, imageQuality: 80);
    if (picked == null) return;
    setState(() {
      _image = File(picked.path);
      _loading = true;
    });
    try {
      final text = await PaddleOcrService.recognizeFromPath(picked.path);
      setState(() {
        _result = text;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('识别失败：$e')),
        );
      }
    }
  }

  void _showSourceSheet() {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('拍照'),
              onTap: () {
                Navigator.pop(context);
                _pickAndRecognize(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('从相册选择'),
              onTap: () {
                Navigator.pop(context);
                _pickAndRecognize(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('文字识别')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_image != null)
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 2))],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(_image!),
                  ),
                )
              else
                Container(
                  height: 200,
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.image, size: 64, color: AppColors.textSecondary),
                        SizedBox(height: 8),
                        Text('请选择图片', style: AppTypography.caption),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: AppSpacing.md),
              PrimaryButton(
                label: '选择图片',
                icon: Icons.add_a_photo,
                onPressed: _showSourceSheet,
              ),
              if (_loading) ...[
                const SizedBox(height: AppSpacing.lg),
                const Center(child: CircularProgressIndicator()),
              ],
              if (_result != null) ...[
                const SizedBox(height: AppSpacing.lg),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('识别结果', style: AppTypography.caption),
                      const SizedBox(height: 8),
                      SelectableText(_result!, style: AppTypography.body),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                OutlinedButton.icon(
                  onPressed: () => context.pop(_result),
                  icon: const Icon(Icons.check),
                  label: const Text('使用此结果'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
```

**验收标准**：
- [ ] 2 个页面创建
- [ ] 扫码可触发相机
- [ ] OCR 可选择图片并识别

---

### Task 4.2: 报修表单 + 列表 + 详情

#### 4.2.1 `warranty_form_page.dart`

```dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../components/primary_button.dart';
import '../components/app_form_field.dart';
import '../components/image_picker_widget.dart';
import '../models/warranty.dart';
import '../data/hive_init.dart';
import '../providers/auth_provider.dart';
import '../theme/app_spacing.dart';
import '../theme/app_colors.dart';

class WarrantyFormPage extends ConsumerStatefulWidget {
  const WarrantyFormPage({super.key});

  @override
  ConsumerState<WarrantyFormPage> createState() => _WarrantyFormPageState();
}

class _WarrantyFormPageState extends ConsumerState<WarrantyFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _assetNameCtrl = TextEditingController();
  final _assetCodeCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  File? _image;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).user;
    if (user != null) {
      _contactCtrl.text = user.name;
      _phoneCtrl.text = user.phone;
    }
  }

  @override
  void dispose() {
    _assetNameCtrl.dispose();
    _assetCodeCtrl.dispose();
    _locationCtrl.dispose();
    _contactCtrl.dispose();
    _phoneCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final user = ref.read(authProvider).user;
    if (user == null) return;
    final box = Hive.box<Warranty>(HiveBoxes.warranties);
    final w = Warranty(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      studentId: user.studentId,
      assetName: _assetNameCtrl.text.trim(),
      assetCode: _assetCodeCtrl.text.trim(),
      location: _locationCtrl.text.trim(),
      contact: _contactCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      imagePath: _image?.path ?? '',
    );
    await box.put(w.id, w);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('报修提交成功')),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('资产报修')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 扫码 + OCR 行
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final code = await context.push<String>('/barcode-scan');
                          if (code != null) _assetCodeCtrl.text = code;
                        },
                        icon: const Icon(Icons.qr_code_scanner),
                        label: const Text('扫码'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final text = await context.push<String>('/ocr-text');
                          if (text != null) {
                            final first = text.split('\n').first.trim();
                            if (first.isNotEmpty) _assetNameCtrl.text = first;
                          }
                        },
                        icon: const Icon(Icons.text_fields),
                        label: const Text('拍照识别'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                AppFormField(
                  label: '资产名称',
                  controller: _assetNameCtrl,
                  validator: (v) => (v == null || v.isEmpty) ? '请输入资产名称' : null,
                ),
                const SizedBox(height: AppSpacing.md),
                AppFormField(
                  label: '资产编号 / 条形码',
                  controller: _assetCodeCtrl,
                  validator: (v) => (v == null || v.isEmpty) ? '请输入资产编号' : null,
                ),
                const SizedBox(height: AppSpacing.md),
                AppFormField(
                  label: '位置',
                  controller: _locationCtrl,
                  hint: '如：教学楼A座 305',
                  validator: (v) => (v == null || v.isEmpty) ? '请输入位置' : null,
                ),
                const SizedBox(height: AppSpacing.md),
                AppFormField(
                  label: '联系人',
                  controller: _contactCtrl,
                  validator: (v) => (v == null || v.isEmpty) ? '请输入联系人' : null,
                ),
                const SizedBox(height: AppSpacing.md),
                AppFormField(
                  label: '联系电话',
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  validator: (v) => (v == null || v.isEmpty) ? '请输入电话' : null,
                ),
                const SizedBox(height: AppSpacing.md),
                AppFormField(
                  label: '故障描述',
                  controller: _descCtrl,
                  maxLines: 4,
                  hint: '请详细描述故障现象',
                  validator: (v) => (v == null || v.isEmpty) ? '请描述故障' : null,
                ),
                const SizedBox(height: AppSpacing.md),
                ImagePickerWidget(
                  image: _image,
                  onChanged: (f) => setState(() => _image = f),
                  size: 120,
                  label: '现场图片（可选）',
                ),
                const SizedBox(height: AppSpacing.lg),
                PrimaryButton(label: '提交报修', icon: Icons.send, onPressed: _submit),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
```

#### 4.2.2 `warranty_list_page.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../components/empty_state.dart';
import '../components/status_chip.dart';
import '../models/warranty.dart';
import '../data/hive_init.dart';
import '../providers/auth_provider.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../theme/app_colors.dart';
import '../theme/app_shadows.dart';

class WarrantyListPage extends ConsumerWidget {
  const WarrantyListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    if (user == null) return const SizedBox.shrink();
    final box = Hive.box<Warranty>(HiveBoxes.warranties);
    final list = box.values.where((w) => w.studentId == user.studentId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return Scaffold(
      appBar: AppBar(title: const Text('我的报修')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/warranty/new'),
        icon: const Icon(Icons.add),
        label: const Text('新报修'),
      ),
      body: list.isEmpty
          ? EmptyState(
              icon: Icons.build_outlined,
              title: '暂无报修记录',
              subtitle: '点击下方按钮创建第一条报修',
              actionLabel: '新建报修',
              onAction: () => context.push('/warranty/new'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: list.length,
              itemBuilder: (_, i) => _WarrantyTile(item: list[i]),
            ),
    );
  }
}

class _WarrantyTile extends StatelessWidget {
  final Warranty item;
  const _WarrantyTile({required this.item});

  Widget _buildStatusChip(String status) {
    switch (status) {
      case 'pending':
        return StatusChip.warning('待处理');
      case 'assigned':
        return StatusChip.info('已派单');
      case 'in_progress':
        return StatusChip.info('处理中');
      case 'done':
        return StatusChip.success('已完成');
      case 'cancelled':
        return StatusChip.error('已取消');
      default:
        return StatusChip(status, color: AppColors.textSecondary, background: AppColors.divider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('yyyy-MM-dd HH:mm');
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: AppShadows.card,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.push('/warranty/${item.id}'),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(item.assetName, style: AppTypography.bodyLarge)),
                    _buildStatusChip(item.status),
                  ],
                ),
                const SizedBox(height: 4),
                Text('编号：${item.assetCode}', style: AppTypography.caption),
                const SizedBox(height: 4),
                Text('位置：${item.location}', style: AppTypography.caption),
                const SizedBox(height: 8),
                Text('提交时间：${df.format(item.createdAt)}', style: AppTypography.caption),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
```

#### 4.2.3 `warranty_detail_page.dart`

```dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../components/status_chip.dart';
import '../models/warranty.dart';
import '../data/hive_init.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/app_spacing.dart';

class WarrantyDetailPage extends ConsumerWidget {
  final String id;
  const WarrantyDetailPage({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final box = Hive.box<Warranty>(HiveBoxes.warranties);
    final w = box.get(id);
    if (w == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('报修单不存在')),
      );
    }
    final df = DateFormat('yyyy-MM-dd HH:mm');

    return Scaffold(
      appBar: AppBar(title: const Text('报修详情')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(w.assetName, style: AppTypography.h2)),
                  _statusChip(w.status),
                ],
              ),
              const SizedBox(height: 16),
              _InfoRow(label: '资产编号', value: w.assetCode),
              _InfoRow(label: '位置', value: w.location),
              _InfoRow(label: '联系人', value: '${w.contact} ${w.phone}'),
              _InfoRow(label: '提交时间', value: df.format(w.createdAt)),
              if (w.updatedAt != null)
                _InfoRow(label: '更新时间', value: df.format(w.updatedAt!)),
              const SizedBox(height: 16),
              Text('故障描述', style: AppTypography.h3),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Text(w.description, style: AppTypography.body),
              ),
              if (w.imagePath.isNotEmpty && File(w.imagePath).existsSync()) ...[
                const SizedBox(height: 16),
                Text('现场图片', style: AppTypography.h3),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(File(w.imagePath)),
                ),
              ],
              if (w.handlerNote.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text('处理备注', style: AppTypography.h3),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.infoSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (w.handler.isNotEmpty)
                        Text('处理人：${w.handler}', style: AppTypography.caption),
                      const SizedBox(height: 4),
                      Text(w.handlerNote, style: AppTypography.body),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusChip(String status) {
    switch (status) {
      case 'pending':
        return StatusChip.warning('待处理');
      case 'assigned':
        return StatusChip.info('已派单');
      case 'in_progress':
        return StatusChip.info('处理中');
      case 'done':
        return StatusChip.success('已完成');
      case 'cancelled':
        return StatusChip.error('已取消');
      default:
        return StatusChip(status, color: AppColors.textSecondary, background: AppColors.divider);
    }
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 80, child: Text(label, style: AppTypography.caption)),
          Expanded(child: Text(value, style: AppTypography.body)),
        ],
      ),
    );
  }
}
```

**验收标准**：
- [ ] 报修表单可提交
- [ ] 列表显示当前用户的报修
- [ ] 详情页正常显示

---

<a id="phase-5-lostfound"></a>
## Phase 5: Lost & Found Module (Day 14-15)

### Task 5.1: 失物招领 3 页面

#### 5.1.1 `lostfound_list_page.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../components/empty_state.dart';
import '../models/lostfound.dart';
import '../data/hive_init.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/app_spacing.dart';
import '../theme/app_shadows.dart';

class LostFoundListPage extends ConsumerStatefulWidget {
  const LostFoundListPage({super.key});

  @override
  ConsumerState<LostFoundListPage> createState() => _LostFoundListPageState();
}

class _LostFoundListPageState extends ConsumerState<LostFoundListPage>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  String _filter = 'all'; // all / lost / found / secondhand

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  List<LostFound> _filterList(List<LostFound> all) {
    if (_filter == 'all') return all;
    return all.where((e) => e.type == _filter).toList();
  }

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<LostFound>(HiveBoxes.lostFound);
    final all = box.values.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final list = _filterList(all);

    return Scaffold(
      appBar: AppBar(
        title: const Text('失物招领 & 二手'),
        bottom: TabBar(
          controller: _tab,
          onTap: (i) => setState(() {
            _filter = ['lost', 'found', 'secondhand'][i];
          }),
          tabs: const [
            Tab(text: '寻物'),
            Tab(text: '招领'),
            Tab(text: '二手'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/lostfound/new'),
        icon: const Icon(Icons.add),
        label: const Text('发布'),
      ),
      body: list.isEmpty
          ? EmptyState(
              icon: Icons.search_off,
              title: '暂无信息',
              subtitle: '点击右下角发布信息',
              actionLabel: '发布',
              onAction: () => context.push('/lostfound/new'),
            )
          : TabBarView(
              controller: _tab,
              children: [
                _listView(list.where((e) => e.type == 'lost').toList()),
                _listView(list.where((e) => e.type == 'found').toList()),
                _listView(list.where((e) => e.type == 'secondhand').toList()),
              ],
            ),
    );
  }

  Widget _listView(List<LostFound> items) {
    if (items.isEmpty) {
      return const EmptyState(icon: Icons.inbox, title: '空空如也');
    }
    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: items.length,
      itemBuilder: (_, i) => _ItemCard(item: items[i]),
    );
  }
}

class _ItemCard extends StatelessWidget {
  final LostFound item;
  const _ItemCard({required this.item});

  Color _typeColor() {
    switch (item.type) {
      case 'lost': return AppColors.error;
      case 'found': return AppColors.cta;
      case 'secondhand': return Colors.purple;
      default: return AppColors.textSecondary;
    }
  }

  String _typeLabel() {
    switch (item.type) {
      case 'lost': return '寻物';
      case 'found': return '招领';
      case 'secondhand': return '二手';
      default: return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('MM-dd');
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: AppShadows.card,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.push('/lostfound/${item.id}'),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: _typeColor().withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    item.type == 'lost' ? Icons.help_outline :
                    item.type == 'found' ? Icons.check_circle_outline :
                    Icons.shopping_bag_outlined,
                    color: _typeColor(),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(item.title, style: AppTypography.bodyLarge, maxLines: 1, overflow: TextOverflow.ellipsis)),
                          if (item.price != null && item.price! > 0)
                            Text('¥${item.price!.toStringAsFixed(0)}', style: AppTypography.body.copyWith(color: AppColors.error, fontWeight: FontWeight.w600)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(item.location, style: AppTypography.caption),
                      const SizedBox(height: 2),
                      Text('${df.format(item.createdAt)} · ${_typeLabel()}', style: AppTypography.caption),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
```

#### 5.1.2 `lostfound_form_page.dart`

```dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../components/primary_button.dart';
import '../components/app_form_field.dart';
import '../components/image_picker_widget.dart';
import '../models/lostfound.dart';
import '../data/hive_init.dart';
import '../providers/auth_provider.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

class LostFoundFormPage extends ConsumerStatefulWidget {
  const LostFoundFormPage({super.key});

  @override
  ConsumerState<LostFoundFormPage> createState() => _LostFoundFormPageState();
}

class _LostFoundFormPageState extends ConsumerState<LostFoundFormPage> {
  final _formKey = GlobalKey<FormState>();
  String _type = 'lost';
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  File? _image;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).user;
    if (user != null) {
      _contactCtrl.text = '${user.name} ${user.phone}';
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _locationCtrl.dispose();
    _contactCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final user = ref.read(authProvider).user;
    if (user == null) return;
    final box = Hive.box<LostFound>(HiveBoxes.lostFound);
    final lf = LostFound(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      studentId: user.studentId,
      type: _type,
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      location: _locationCtrl.text.trim(),
      contact: _contactCtrl.text.trim(),
      imagePath: _image?.path ?? '',
      price: _type == 'secondhand' ? double.tryParse(_priceCtrl.text) : null,
    );
    await box.put(lf.id, lf);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('发布成功')),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('发布信息')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'lost', label: Text('寻物'), icon: Icon(Icons.help_outline)),
                    ButtonSegment(value: 'found', label: Text('招领'), icon: Icon(Icons.check_circle_outline)),
                    ButtonSegment(value: 'secondhand', label: Text('二手'), icon: Icon(Icons.shopping_bag_outlined)),
                  ],
                  selected: {_type},
                  onSelectionChanged: (s) => setState(() => _type = s.first),
                ),
                const SizedBox(height: AppSpacing.md),
                AppFormField(
                  label: '标题',
                  controller: _titleCtrl,
                  validator: (v) => (v == null || v.isEmpty) ? '请输入标题' : null,
                ),
                const SizedBox(height: AppSpacing.md),
                AppFormField(
                  label: '详细描述',
                  controller: _descCtrl,
                  maxLines: 4,
                  validator: (v) => (v == null || v.isEmpty) ? '请输入描述' : null,
                ),
                const SizedBox(height: AppSpacing.md),
                AppFormField(
                  label: '地点',
                  controller: _locationCtrl,
                  hint: '如：图书馆三楼',
                  validator: (v) => (v == null || v.isEmpty) ? '请输入地点' : null,
                ),
                if (_type == 'secondhand') ...[
                  const SizedBox(height: AppSpacing.md),
                  AppFormField(
                    label: '价格（元）',
                    controller: _priceCtrl,
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      if (v == null || v.isEmpty) return '请输入价格';
                      if (double.tryParse(v) == null) return '请输入有效数字';
                      return null;
                    },
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                AppFormField(
                  label: '联系方式',
                  controller: _contactCtrl,
                  validator: (v) => (v == null || v.isEmpty) ? '请输入联系方式' : null,
                ),
                const SizedBox(height: AppSpacing.md),
                ImagePickerWidget(
                  image: _image,
                  onChanged: (f) => setState(() => _image = f),
                  label: '图片（可选）',
                ),
                const SizedBox(height: AppSpacing.lg),
                PrimaryButton(label: '发布', icon: Icons.send, onPressed: _submit),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
```

#### 5.1.3 `lostfound_detail_page.dart`

```dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../models/lostfound.dart';
import '../data/hive_init.dart';
import '../components/confirm_dialog.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/app_spacing.dart';

class LostFoundDetailPage extends ConsumerWidget {
  final String id;
  const LostFoundDetailPage({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final box = Hive.box<LostFound>(HiveBoxes.lostFound);
    final lf = box.get(id);
    if (lf == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('信息不存在')));
    }
    final df = DateFormat('yyyy-MM-dd HH:mm');

    return Scaffold(
      appBar: AppBar(title: const Text('详情')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(lf.title, style: AppTypography.h1),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(df.format(lf.createdAt), style: AppTypography.caption),
                  const Spacer(),
                  if (lf.price != null && lf.price! > 0)
                    Text('¥${lf.price!.toStringAsFixed(0)}',
                        style: AppTypography.h2.copyWith(color: AppColors.error)),
                ],
              ),
              const Divider(height: 32),
              if (lf.imagePath.isNotEmpty && File(lf.imagePath).existsSync()) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(File(lf.imagePath), width: double.infinity),
                ),
                const SizedBox(height: 16),
              ],
              _InfoRow(label: '地点', value: lf.location),
              _InfoRow(label: '联系', value: lf.contact),
              const SizedBox(height: 16),
              Text('详细描述', style: AppTypography.h3),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Text(lf.description, style: AppTypography.body),
              ),
              const SizedBox(height: 24),
              if (lf.status == 'open')
                OutlinedButton.icon(
                  onPressed: () async {
                    final ok = await ConfirmDialog.show(
                      context,
                      title: '关闭信息',
                      message: '确定关闭这条信息吗？',
                      confirmLabel: '关闭',
                    );
                    if (ok) {
                      lf.status = 'closed';
                      await lf.save();
                      if (context.mounted) Navigator.pop(context);
                    }
                  },
                  icon: const Icon(Icons.close),
                  label: const Text('关闭信息'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 60, child: Text(label, style: AppTypography.caption)),
          Expanded(child: Text(value, style: AppTypography.body)),
        ],
      ),
    );
  }
}
```

**验收标准**：
- [ ] 3 页面全部创建
- [ ] 列表 Tab 切换正常
- [ ] 可发布新信息
- [ ] 详情页正常

---

<a id="phase-6-activity"></a>
## Phase 6: Activity Module (Day 15-16)

### Task 6.1: 活动 3 页面

#### 6.1.1 `activity_list_page.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../components/empty_state.dart';
import '../models/activity.dart';
import '../data/hive_init.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/app_spacing.dart';
import '../theme/app_shadows.dart';

class ActivityListPage extends ConsumerWidget {
  const ActivityListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final box = Hive.box<Activity>(HiveBoxes.activities);
    final all = box.values.toList()..sort((a, b) => a.startTime.compareTo(b.startTime));

    return Scaffold(
      appBar: AppBar(title: const Text('活动')),
      body: all.isEmpty
          ? const EmptyState(icon: Icons.event_busy, title: '暂无活动')
          : ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: all.length,
              itemBuilder: (_, i) => _ActivityCard(activity: all[i]),
            ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  final Activity activity;
  const _ActivityCard({required this.activity});

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('MM-dd HH:mm');
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadows.card,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.push('/activities/${activity.id}'),
          borderRadius: BorderRadius.circular(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 100,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primary,
                      AppColors.primaryLight,
                    ],
                  ),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: Center(
                  child: Icon(
                    _iconFor(activity.category),
                    size: 48,
                    color: Colors.white,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(activity.title, style: AppTypography.bodyLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text('${df.format(activity.startTime)} · ${activity.location}', style: AppTypography.caption),
                    const SizedBox(height: 4),
                    Text('${activity.organizer} · ${activity.category}', style: AppTypography.caption),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _iconFor(String category) {
    switch (category) {
      case '讲座': return Icons.school;
      case '比赛': return Icons.emoji_events;
      case '体育': return Icons.sports_basketball;
      case '文艺': return Icons.music_note;
      case '社团': return Icons.groups;
      default: return Icons.event;
    }
  }
}
```

#### 6.1.2 `activity_detail_page.dart` (含报名 Dialog)

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../models/activity.dart';
import '../models/activity_registration.dart';
import '../data/hive_init.dart';
import '../providers/auth_provider.dart';
import '../components/primary_button.dart';
import '../components/app_form_field.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/app_spacing.dart';

class ActivityDetailPage extends ConsumerWidget {
  final String id;
  const ActivityDetailPage({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final box = Hive.box<Activity>(HiveBoxes.activities);
    final a = box.get(id);
    if (a == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('活动不存在')));
    }
    final df = DateFormat('yyyy-MM-dd HH:mm');
    final user = ref.watch(authProvider).user;

    // 检查是否已报名
    final regBox = Hive.box<ActivityRegistration>(HiveBoxes.registrations);
    final alreadyRegistered = user != null &&
        regBox.values.any((r) => r.activityId == id && r.studentId == user.studentId);

    return Scaffold(
      appBar: AppBar(title: const Text('活动详情')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 140,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [AppColors.primary, AppColors.primaryLight]),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Center(child: Icon(Icons.event, size: 64, color: Colors.white)),
              ),
              const SizedBox(height: 16),
              Text(a.title, style: AppTypography.h1),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  _tag(Icons.business, a.organizer),
                  _tag(Icons.category, a.category),
                  if (a.maxParticipants > 0)
                    _tag(Icons.people, '${a.currentParticipants}/${a.maxParticipants}'),
                ],
              ),
              const SizedBox(height: 16),
              _InfoRow(icon: Icons.calendar_today, label: '开始时间', value: df.format(a.startTime)),
              _InfoRow(icon: Icons.calendar_today_outlined, label: '结束时间', value: df.format(a.endTime)),
              _InfoRow(icon: Icons.location_on, label: '地点', value: a.location),
              const SizedBox(height: 16),
              Text('活动介绍', style: AppTypography.h3),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Text(a.description, style: AppTypography.body),
              ),
              const SizedBox(height: 24),
              if (a.status != 'finished' && user != null)
                alreadyRegistered
                    ? Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.successSoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.check_circle, color: AppColors.success),
                            SizedBox(width: 8),
                            Text('您已报名此活动', style: TextStyle(color: AppColors.success)),
                          ],
                        ),
                      )
                    : PrimaryButton(
                        label: '立即报名',
                        icon: Icons.how_to_reg,
                        onPressed: () => _showRegisterDialog(context, ref, a),
                      ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tag(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.textSecondary),
          const SizedBox(width: 4),
          Text(text, style: AppTypography.caption),
        ],
      ),
    );
  }

  void _showRegisterDialog(BuildContext context, WidgetRef ref, Activity a) {
    final nameCtrl = TextEditingController(text: ref.read(authProvider).user?.name ?? '');
    final phoneCtrl = TextEditingController(text: ref.read(authProvider).user?.phone ?? '');
    final noteCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetCtx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(sheetCtx).viewInsets.bottom,
          left: AppSpacing.lg,
          right: AppSpacing.lg,
          top: AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('报名 ${a.title}', style: AppTypography.h3, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.md),
            AppFormField(label: '姓名', controller: nameCtrl),
            const SizedBox(height: AppSpacing.sm),
            AppFormField(label: '电话', controller: phoneCtrl, keyboardType: TextInputType.phone),
            const SizedBox(height: AppSpacing.sm),
            AppFormField(label: '备注', controller: noteCtrl, maxLines: 2),
            const SizedBox(height: AppSpacing.md),
            PrimaryButton(
              label: '确认报名',
              onPressed: () async {
                final user = ref.read(authProvider).user;
                if (user == null) return;
                final regBox = Hive.box<ActivityRegistration>(HiveBoxes.registrations);
                final reg = ActivityRegistration(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  activityId: a.id,
                  studentId: user.studentId,
                  studentName: nameCtrl.text,
                  phone: phoneCtrl.text,
                  note: noteCtrl.text,
                );
                await regBox.put(reg.id, reg);
                a.currentParticipants += 1;
                await a.save();
                if (sheetCtx.mounted) {
                  Navigator.pop(sheetCtx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('报名成功')),
                  );
                  (context as Element).markNeedsBuild();
                }
              },
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow({required this.icon, required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 8),
          Text('$label：', style: AppTypography.caption),
          Expanded(child: Text(value, style: AppTypography.body)),
        ],
      ),
    );
  }
}
```

**验收标准**：
- [ ] 活动列表显示
- [ ] 活动详情正常
- [ ] 报名 Dialog 可提交
- [ ] 已报名状态显示

---

<a id="phase-7-notice-profile"></a>
## Phase 7: Notice & Profile Modules (Day 16-17)

### Task 7.1: 公告 2 页面

#### 7.1.1 `notice_list_page.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../components/notice_card.dart';
import '../components/empty_state.dart';
import '../models/notice.dart';
import '../data/hive_init.dart';

class NoticeListPage extends ConsumerWidget {
  const NoticeListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final box = Hive.box<Notice>(HiveBoxes.notices);
    final list = box.values.toList()
      ..sort((a, b) {
        if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
        return b.publishDate.compareTo(a.publishDate);
      });

    return Scaffold(
      appBar: AppBar(title: const Text('校园公告')),
      body: list.isEmpty
          ? const EmptyState(icon: Icons.notifications_off, title: '暂无公告')
          : ListView.builder(
              itemCount: list.length,
              itemBuilder: (_, i) => NoticeCard(
                title: list[i].title,
                summary: list[i].content,
                date: list[i].publishDate.toString().substring(0, 10),
                category: list[i].category,
                onTap: () => context.push('/notices/${list[i].id}'),
              ),
            ),
    );
  }
}
```

#### 7.1.2 `notice_detail_page.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../models/notice.dart';
import '../data/hive_init.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/app_spacing.dart';

class NoticeDetailPage extends ConsumerStatefulWidget {
  final String id;
  const NoticeDetailPage({super.key, required this.id});

  @override
  ConsumerState<NoticeDetailPage> createState() => _NoticeDetailPageState();
}

class _NoticeDetailPageState extends ConsumerState<NoticeDetailPage> {
  @override
  void initState() {
    super.initState();
    // 增加阅读量
    final box = Hive.box<Notice>(HiveBoxes.notices);
    final n = box.get(widget.id);
    if (n != null) {
      n.viewCount += 1;
      n.save();
    }
  }

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<Notice>(HiveBoxes.notices);
    final n = box.get(widget.id);
    if (n == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child Text('公告不存在')));
    }
    final df = DateFormat('yyyy-MM-dd HH:mm');
    return Scaffold(
      appBar: AppBar(title: const Text('公告详情')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(n.title, style: AppTypography.h1),
              const SizedBox(height: 8),
              Text('${n.publisher} · ${df.format(n.publishDate)} · 阅读 ${n.viewCount}', style: AppTypography.caption),
              const Divider(height: 32),
              Text(n.content, style: AppTypography.bodyLarge),
            ],
          ),
        ),
      ),
    );
  }
}
```

### Task 7.2: 个人中心 + 编辑 + 反馈

#### 7.2.1 `profile_page.dart`

```dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:image_picker/image_picker.dart';
import '../components/list_item.dart';
import '../providers/auth_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/app_spacing.dart';
import '../theme/app_shadows.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    if (user == null) return const SizedBox.shrink();

    return Scaffold(
      appBar: AppBar(title: const Text('我的')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                boxShadow: AppShadows.card,
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () async {
                      final picker = ImagePicker();
                      final picked = await picker.pickImage(source: ImageSource.gallery);
                      if (picked != null) {
                        user.avatarPath = picked.path;
                        await user.save();
                        ref.read(authProvider.notifier).refreshUser();
                      }
                    },
                    child: CircleAvatar(
                      radius: 36,
                      backgroundColor: AppColors.primary,
                      backgroundImage: user.avatarPath.isNotEmpty && File(user.avatarPath).existsSync()
                          ? FileImage(File(user.avatarPath))
                          : null,
                      child: user.avatarPath.isEmpty || !File(user.avatarPath).existsSync()
                          ? Text(user.name.characters.first, style: AppTypography.h1.copyWith(color: Colors.white))
                          : null,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.name, style: AppTypography.h2),
                        const SizedBox(height: 4),
                        Text('学号：${user.studentId}', style: AppTypography.caption),
                        const SizedBox(height: 2),
                        Text('${user.department} · ${user.major}', style: AppTypography.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit, color: AppColors.primary),
                    onPressed: () => context.push('/profile/edit'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('账户与安全', style: AppTypography.caption),
            const SizedBox(height: 4),
            ListItem(
              icon: Icons.lock_outline,
              title: '修改密码',
              onTap: () => context.push('/change-password'),
            ),
            ListItem(
              icon: Icons.feedback,
              title: '意见反馈',
              trailingText: '投诉建议',
              onTap: () => context.push('/feedback'),
            ),
            ListItem(
              icon: Icons.info_outline,
              title: '关于趣生活',
              trailingText: 'v1.0.0',
              onTap: () => context.push('/about'),
            ),
            const SizedBox(height: AppSpacing.lg),
            ListItem(
              icon: Icons.logout,
              title: '退出登录',
              onTap: () async {
                await ref.read(authProvider.notifier).logout();
                if (context.mounted) context.go('/login');
              },
            ),
          ],
        ),
      ),
    );
  }
}
```

#### 7.2.2 `edit_profile_page.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../components/primary_button.dart';
import '../components/app_form_field.dart';
import '../providers/auth_provider.dart';
import '../theme/app_spacing.dart';

class EditProfilePage extends ConsumerStatefulWidget {
  const EditProfilePage({super.key});

  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  late final _phoneCtrl;
  late final _emailCtrl;
  late final _deptCtrl;
  late final _majorCtrl;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).user!;
    _phoneCtrl = TextEditingController(text: user.phone);
    _emailCtrl = TextEditingController(text: user.email);
    _deptCtrl = TextEditingController(text: user.department);
    _majorCtrl = TextEditingController(text: user.major);
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _deptCtrl.dispose();
    _majorCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final user = ref.read(authProvider).user!;
    user.phone = _phoneCtrl.text.trim();
    user.email = _emailCtrl.text.trim();
    user.department = _deptCtrl.text.trim();
    user.major = _majorCtrl.text.trim();
    await user.save();
    ref.read(authProvider.notifier).refreshUser();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('已保存')),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.read(authProvider).user!;
    return Scaffold(
      appBar: AppBar(title: const Text('编辑资料')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              AppFormField(label: '学号', controller: TextEditingController(text: user.studentId), keyboardType: TextInputType.number),
              const SizedBox(height: AppSpacing.sm),
              AppFormField(label: '姓名', controller: TextEditingController(text: user.name)),
              const SizedBox(height: AppSpacing.sm),
              AppFormField(label: '电话', controller: _phoneCtrl, keyboardType: TextInputType.phone),
              const SizedBox(height: AppSpacing.sm),
              AppFormField(label: '邮箱', controller: _emailCtrl, keyboardType: TextInputType.emailAddress),
              const SizedBox(height: AppSpacing.sm),
              AppFormField(label: '院系', controller: _deptCtrl),
              const SizedBox(height: AppSpacing.sm),
              AppFormField(label: '专业', controller: _majorCtrl),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(label: '保存', onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}
```

#### 7.2.3 `feedback_page.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../components/primary_button.dart';
import '../components/app_form_field.dart';
import '../models/app_meta.dart';
import '../data/hive_init.dart';
import '../providers/auth_provider.dart';
import '../theme/app_spacing.dart';

class FeedbackPage extends ConsumerStatefulWidget {
  const FeedbackPage({super.key});

  @override
  ConsumerState<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends ConsumerState<FeedbackPage> {
  final _formKey = GlobalKey<FormState>();
  final _contentCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).user;
    if (user != null) _contactCtrl.text = user.phone;
  }

  @override
  void dispose() {
    _contentCtrl.dispose();
    _contactCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final box = Hive.box<AppMeta>(HiveBoxes.meta);
    final ts = DateTime.now().toIso8601String();
    await box.put('feedback_$ts', AppMeta(
      key: 'feedback_$ts',
      value: '${_contentCtrl.text}|${_contactCtrl.text}',
    ));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('反馈已提交，感谢您的支持！')),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('意见反馈')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                AppFormField(
                  label: '反馈内容',
                  controller: _contentCtrl,
                  maxLines: 6,
                  hint: '请描述您的问题或建议',
                  validator: (v) => (v == null || v.isEmpty) ? '请输入反馈内容' : null,
                ),
                const SizedBox(height: AppSpacing.md),
                AppFormField(
                  label: '联系方式（选填）',
                  controller: _contactCtrl,
                  hint: '方便我们联系您',
                ),
                const SizedBox(height: AppSpacing.lg),
                PrimaryButton(label: '提交反馈', icon: Icons.send, onPressed: _submit),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
```

**验收标准**：
- [ ] 公告列表+详情
- [ ] 个人中心 + 编辑
- [ ] 反馈可提交

---

<a id="phase-8-build"></a>
## Phase 8: Build & Package (Day 17)

### Task 8.1: 全量测试 + Lint

```bash
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
```

**验收标准**：
- [ ] `flutter analyze` 0 错误
- [ ] `flutter test` 全部通过

### Task 8.2: 手动测试场景

- [ ] 启动 → splash → login
- [ ] 登录学号 `2021001001` 密码 `011234`
- [ ] 强制改密 → home
- [ ] 首页天气/公告/8 入口
- [ ] 扫码 → 启动相机 → 返回结果
- [ ] OCR → 选图 → 返回文字
- [ ] 报修 → 扫码填充 → 提交 → 列表显示
- [ ] 失物招领 → Tab 切换 → 发布 → 详情
- [ ] 活动 → 报名 → 已报名状态
- [ ] 公告 → 详情
- [ ] 个人中心 → 编辑资料 → 退出登录

### Task 8.3: Debug APK 打包

```bash
flutter build apk --debug
# 输出位置
# build/app/outputs/flutter-apk/app-debug.apk
```

**验收标准**：
- [ ] APK 文件生成
- [ ] APK 可在 Android 5.0+ 设备安装运行
- [ ] 包含本地 Hive 种子数据
- [ ] 包含 17MB Paddle-Lite 模型（或 ML Kit 降级后体积）

### Task 8.4: 交付检查清单

#### 必备文件
- [ ] `app-debug.apk`
- [ ] `README.md`（说明如何安装、测试账号、核心功能）
- [ ] 源代码完整（不含 build/、.dart_tool/）

#### 课程作业需要展示
- [ ] 演示视频或截图（含 22 个核心页面）
- [ ] 课程设计文档（可选）
- [ ] 团队成员分工（如适用）

---

## 总览：22 个页面清单

| # | 页面 | 路由 | 状态 |
|---|------|------|------|
| 1 | Splash | `/splash` | ✓ |
| 2 | Login | `/login` | ✓ |
| 3 | Change Password | `/change-password` | ✓ |
| 4 | Home | `/home` | ✓ |
| 5 | Barcode Scan | `/barcode-scan` | ✓ |
| 6 | OCR Text | `/ocr-text` | ✓ |
| 7 | Warranty List | `/warranty` | ✓ |
| 8 | Warranty Form | `/warranty/new` | ✓ |
| 9 | Warranty Detail | `/warranty/:id` | ✓ |
| 10 | LostFound List | `/lostfound` | ✓ |
| 11 | LostFound Form | `/lostfound/new` | ✓ |
| 12 | LostFound Detail | `/lostfound/:id` | ✓ |
| 13 | Activity List | `/activities` | ✓ |
| 14 | Activity Detail | `/activities/:id` | ✓ |
| 15 | Notice List | `/notices` | ✓ |
| 16 | Notice Detail | `/notices/:id` | ✓ |
| 17 | Profile | `/profile` | ✓ |
| 18 | Edit Profile | `/profile/edit` | ✓ |
| 19 | Change Password (Profile) | `/change-password` | ✓ (复用) |
| 20 | Feedback | `/feedback` | ✓ |
| 21 | About | `/about` | ✓ |
| 22 | Register Dialog | (BottomSheet in Activity Detail) | ✓ |

---

## 风险与降级策略

| 风险 | 降级策略 |
|------|----------|
| Paddle-Lite 集成失败 | 使用 **Task 3.2-FB** ML Kit Text Recognition 16.0.0（已提供完整替代代码） |
| 和风天气 API 限流 | WeatherService 已内置 Mock 降级 |
| Hive 适配器冲突 | 重命名 typeId（已锁定 1-7） |
| 相机权限被拒 | Toast 提示 + 引导设置 |
| APK 体积过大 | 关闭 Paddle-Lite 后约 25MB |

---

## 执行方式选择

实施计划已完成。请选择执行方式：

### 方式 A：subagent-driven（推荐）✓
- 每个 Task 派发给独立的子 agent 执行
- 主 agent 只做监督和汇总
- 优点：可并行、隔离干净、节省上下文
- 缺点：需 30 分钟+ 启动时间

### 方式 B：inline execution
- 主 agent 顺序执行所有 Task
- 优点：随时可调整
- 缺点：上下文压力大、耗时

**下一步：选 A 还是 B？**

