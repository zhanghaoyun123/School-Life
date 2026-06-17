// 编辑资料页（含头像上传）
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../components/app_scaffold.dart';
import '../components/form_field.dart';
import '../components/image_picker_widget.dart';
import '../components/primary_button.dart';
import '../providers/auth_provider.dart';
import '../providers/profile_provider.dart';
import '../theme/app_spacing.dart';

class EditProfilePage extends ConsumerStatefulWidget {
  const EditProfilePage({super.key});

  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  File? _avatarFile;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).user;
    _nameCtrl = TextEditingController(text: user?.name ?? '');
    _phoneCtrl = TextEditingController(text: user?.phone ?? '');
    if (user?.avatarPath != null && user!.avatarPath.isNotEmpty) {
      final f = File(user.avatarPath);
      if (f.existsSync()) _avatarFile = f;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    try {
      final user = ref.read(authProvider).user;
      if (user == null) return;

      user.name = _nameCtrl.text.trim();
      user.phone = _phoneCtrl.text.trim();
      if (_avatarFile != null) {
        user.avatarPath = _avatarFile!.path;
      }

      // 通过 profileProvider 保存（底层走 userRepositoryProvider）
      await ref.read(profileProvider.notifier).updateProfile(user);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('保存成功')),
        );
        context.pop();
      }
    } catch (e) {
      setState(() => _saving = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('保存失败: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;

    return AppScaffold(
      title: '编辑资料',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // 头像上传区域
              Center(
                child: ImagePickerWidget(
                  image: _avatarFile,
                  label: '头像',
                  onChanged: (file) => setState(() => _avatarFile = file),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // 学号（只读）
              AppFormField(
                label: '学号',
                controller: TextEditingController(
                    text: user?.studentId ?? ''),
              ),
              const SizedBox(height: AppSpacing.md),

              // 姓名
              AppFormField(
                label: '姓名',
                hint: '请输入姓名',
                controller: _nameCtrl,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return '请输入姓名';
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),

              // 手机号
              AppFormField(
                label: '手机号',
                hint: '请输入手机号',
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
              ),

              const SizedBox(height: AppSpacing.xl),

              PrimaryButton(
                label: '保存',
                onPressed: _save,
                loading: _saving,
              ),
            ],
          ),
        ),
      ),
    );
  }
}