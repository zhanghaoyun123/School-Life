// 应用脚手架（统一背景色 + AppBar + SafeArea）
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_colors.dart';

class AppScaffold extends StatelessWidget {
  final String? title;
  final Widget body;
  final Widget? floatingActionButton;
  final List<Widget>? actions;
  final Widget? leading;
  final PreferredSizeWidget? appBarBottom;
  final Widget? bottomNavigationBar;
  final Color? backgroundColor;
  final bool showBack;

  const AppScaffold({
    super.key,
    this.title,
    required this.body,
    this.floatingActionButton,
    this.actions,
    this.leading,
    this.appBarBottom,
    this.bottomNavigationBar,
    this.backgroundColor,
    this.showBack = true,
  });

  @override
  Widget build(BuildContext context) {
    final goRouter = GoRouter.of(context);
    return Scaffold(
      appBar: title == null
          ? null
          : AppBar(
              title: Text(title!),
              leading: leading ??
                  (showBack && goRouter.canPop()
                      ? IconButton(
                          icon: const Icon(Icons.arrow_back_ios, size: 20),
                          onPressed: () => goRouter.pop(),
                        )
                      : null),
              actions: actions,
              bottom: appBarBottom,
            ),
      body: SafeArea(child: body),
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
      backgroundColor: backgroundColor ?? AppColors.background,
    );
  }
}
