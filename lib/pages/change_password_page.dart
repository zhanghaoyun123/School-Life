import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../components/app_button.dart';
import '../components/app_text_field.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});
  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _o = TextEditingController();
  final _n = TextEditingController();
  final _c = TextEditingController();
  @override
  void dispose() { _o.dispose(); _n.dispose(); _c.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('修改密码')),
      body: SingleChildScrollView(padding: const EdgeInsets.all(AppSpacing.lg), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        AppTextField(label: '旧密码', hint: '请输入当前密码', controller: _o, isPassword: true, isRequired: true, prefixIcon: Icons.lock_outline),
        const SizedBox(height: AppSpacing.md),
        AppTextField(label: '新密码', hint: '请输入新密码（至少6位）', controller: _n, isPassword: true, isRequired: true, prefixIcon: Icons.lock_reset),
        const SizedBox(height: AppSpacing.md),
        AppTextField(label: '确认新密码', hint: '请再次输入新密码', controller: _c, isPassword: true, isRequired: true, prefixIcon: Icons.lock_outline),
        const SizedBox(height: AppSpacing.xl),
        AppButton(label: '确认修改', onPressed: () => Navigator.pop(context)),
      ])),
    );
  }
}