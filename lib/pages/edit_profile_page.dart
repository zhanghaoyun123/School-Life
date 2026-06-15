import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../components/app_button.dart';
import '../components/app_text_field.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});
  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _n = TextEditingController(text: '张三');
  final _p = TextEditingController(text: '138****5678');

  @override
  void dispose() { _n.dispose(); _p.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('编辑资料')),
      body: ListView(padding: const EdgeInsets.all(AppSpacing.lg), children: [
        Center(child: Stack(children: [
          Container(width: 80, height: 80, decoration: BoxDecoration(color: AppColors.primary.withAlpha(25), borderRadius: BorderRadius.circular(AppRadius.full)), child: const Icon(Icons.person_rounded, size: 44, color: AppColors.primaryDark)),
          Positioned(right: 0, bottom: 0, child: Container(width: 28, height: 28, decoration: const BoxDecoration(color: AppColors.primaryDark, shape: BoxShape.circle), child: const Icon(Icons.camera_alt, size: 14, color: AppColors.white))),
        ])),
        const SizedBox(height: AppSpacing.xl),
        AppTextField(label: '昵称', hint: '请输入昵称', controller: _n, isRequired: true, prefixIcon: Icons.badge_outlined),
        const SizedBox(height: AppSpacing.md),
        AppTextField(label: '手机号', hint: '请输入手机号', controller: _p, isRequired: true, keyboardType: TextInputType.phone, prefixIcon: Icons.phone_outlined),
        const SizedBox(height: AppSpacing.xl),
        AppButton(label: '保存', onPressed: () => Navigator.pop(context)),
      ]),
    );
  }
}