// 失物招领/二手发布页
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../components/app_scaffold.dart';
import '../components/form_field.dart';
import '../components/image_picker_widget.dart';
import '../components/primary_button.dart';
import '../components/outline_button.dart';
import '../components/section_header.dart';
import '../models/lostfound.dart';
import '../providers/auth_provider.dart';
import '../providers/lostfound_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

class LostFoundFormPage extends ConsumerStatefulWidget {
  const LostFoundFormPage({super.key});

  @override
  ConsumerState<LostFoundFormPage> createState() => _LostFoundFormPageState();
}

class _LostFoundFormPageState extends ConsumerState<LostFoundFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();

  String _type = 'lost';
  File? _image;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descriptionCtrl.dispose();
    _locationCtrl.dispose();
    _contactCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = ref.read(authProvider);
    final studentId = auth.user?.studentId ?? '';

    final item = LostFound(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      studentId: studentId,
      title: _titleCtrl.text.trim(),
      type: _type,
      description: _descriptionCtrl.text.trim(),
      location: _locationCtrl.text.trim(),
      contact: _contactCtrl.text.trim(),
      imagePath: _image?.path ?? '',
      status: 'open',
      price: _type == 'secondhand' && _priceCtrl.text.isNotEmpty
          ? double.tryParse(_priceCtrl.text.trim())
          : null,
    );

    final success = await ref.read(lostFoundFormProvider.notifier).submit(item);
    if (success && mounted) {
      ref.read(lostFoundFormProvider.notifier).reset();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('发布成功'), backgroundColor: AppColors.success),
      );
      if (context.canPop()) {
        context.pop();
      }
    } else if (mounted) {
      final formState = ref.read(lostFoundFormProvider);
      if (formState is LostFoundFormError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(formState.message), backgroundColor: AppColors.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(lostFoundFormProvider);
    final isSubmitting = formState is LostFoundFormSubmitting;
    final isSecondhand = _type == 'secondhand';

    return AppScaffold(
      title: '发布信息',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─── 类型选择 ───
              const SectionHeader(title: '信息类型'),
              const SizedBox(height: AppSpacing.sm),
              _buildTypeSelector(),
              const SizedBox(height: AppSpacing.lg),

              // ─── 基本信息 ───
              const SectionHeader(title: '基本信息'),
              const SizedBox(height: AppSpacing.sm),
              AppFormField(
                label: '标题',
                hint: '请输入物品名称',
                controller: _titleCtrl,
                prefixIcon: const Icon(Icons.inventory_2_outlined, color: AppColors.primary),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return '请输入标题';
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              AppFormField(
                label: '详细描述',
                hint: '请描述物品特征、位置等信息（至少10个字）',
                controller: _descriptionCtrl,
                maxLines: 4,
                prefixIcon: const Icon(Icons.description_outlined, color: AppColors.primary),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return '请输入描述';
                  if (v.trim().length < 10) return '描述至少需要10个字';
                  return null;
                },
              ),

              const SizedBox(height: AppSpacing.lg),

              // ─── 位置与联系 ───
              const SectionHeader(title: '位置与联系'),
              const SizedBox(height: AppSpacing.sm),
              AppFormField(
                label: '地点',
                hint: '例如：图书馆二楼',
                controller: _locationCtrl,
                prefixIcon: const Icon(Icons.location_on_outlined, color: AppColors.primary),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return '请输入地点';
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              AppFormField(
                label: '联系电话',
                hint: '请输入手机号码',
                controller: _contactCtrl,
                keyboardType: TextInputType.phone,
                prefixIcon: const Icon(Icons.phone_outlined, color: AppColors.primary),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return '请输入联系电话';
                  final phoneReg = RegExp(r'^1[3-9]\d{9}$');
                  if (!phoneReg.hasMatch(v.trim())) return '请输入有效的手机号码';
                  return null;
                },
              ),

              // ─── 二手价格 ───
              if (isSecondhand) ...[
                const SizedBox(height: AppSpacing.lg),
                const SectionHeader(title: '价格'),
                const SizedBox(height: AppSpacing.sm),
                AppFormField(
                  label: '价格（元）',
                  hint: '请输入价格',
                  controller: _priceCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  prefixIcon: const Icon(Icons.monetization_on_outlined, color: AppColors.warning),
                  validator: (v) {
                    if (v != null && v.trim().isNotEmpty) {
                      final price = double.tryParse(v.trim());
                      if (price == null || price < 0) return '请输入有效的价格';
                    }
                    return null;
                  },
                ),
              ],

              const SizedBox(height: AppSpacing.lg),

              // ─── 图片 ───
              const SectionHeader(title: '上传图片'),
              const SizedBox(height: AppSpacing.sm),
              ImagePickerWidget(
                image: _image,
                label: '支持拍照或从相册选择',
                onChanged: (file) {
                  setState(() => _image = file);
                },
              ),

              const SizedBox(height: AppSpacing.xl),

              // ─── 按钮 ───
              PrimaryButton(
                label: '发布',
                icon: Icons.send,
                loading: isSubmitting,
                onPressed: isSubmitting ? null : _submit,
              ),
              const SizedBox(height: AppSpacing.sm),
              OutlineButton(
                label: '取消',
                icon: Icons.close,
                onPressed: () {
                if (context.canPop()) context.pop();
              },
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeSelector() {
    const types = [
      ('lost', '寻物', '搜索丢失物品'),
      ('found', '招领', '发布拾取信息'),
      ('secondhand', '二手', '发布二手交易'),
    ];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: types.map((t) {
          final selected = _type == t.$1;
          return Padding(
            padding: EdgeInsets.only(
              top: t.$1 != 'lost' ? 4 : 0,
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.md),
                onTap: () => setState(() => _type = t.$1),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 12),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.primary.withValues(alpha: 0.08) : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: selected
                        ? Border.all(color: AppColors.primary, width: 1.5)
                        : Border.all(color: Colors.transparent),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        t.$1 == 'lost'
                            ? Icons.search
                            : t.$1 == 'found'
                                ? Icons.check_circle_outline
                                : Icons.swap_horiz,
                        size: 20,
                        color: selected ? AppColors.primary : AppColors.textHint,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t.$2,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: selected ? AppColors.primary : AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              t.$3,
                              style: AppTypography.caption,
                            ),
                          ],
                        ),
                      ),
                      if (selected)
                        const Icon(Icons.check_circle, size: 20, color: AppColors.primary),
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}