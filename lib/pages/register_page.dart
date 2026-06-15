import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../components/app_button.dart';
import '../components/app_text_field.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _accountController = TextEditingController();
  final _nicknameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _accountController.dispose();
    _nicknameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('创建账号'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: '学号/账号',
                hint: '请输入学号',
                controller: _accountController,
                isRequired: true,
                prefixIcon: Icons.person_outline,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: '昵称',
                hint: '请输入昵称',
                controller: _nicknameController,
                isRequired: true,
                prefixIcon: Icons.badge_outlined,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: '密码',
                hint: '请输入密码（至少6位）',
                controller: _passwordController,
                isPassword: true,
                isRequired: true,
                prefixIcon: Icons.lock_outline,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: '确认密码',
                hint: '请再次输入密码',
                controller: _confirmPasswordController,
                isPassword: true,
                isRequired: true,
                prefixIcon: Icons.lock_outline,
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                label: '注册',
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: AppSpacing.md),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('已有账号？立即登录 →'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}