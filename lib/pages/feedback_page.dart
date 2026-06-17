// 意见反馈页
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../components/app_scaffold.dart';
import '../components/form_field.dart';
import '../components/primary_button.dart';
import '../providers/auth_provider.dart';
import '../providers/repository_providers.dart';
import '../repositories/feedback_repository.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/id_generator.dart';

class FeedbackPage extends ConsumerStatefulWidget {
  const FeedbackPage({super.key});

  @override
  ConsumerState<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends ConsumerState<FeedbackPage> {
  final _formKey = GlobalKey<FormState>();
  final _contentCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  String _selectedType = 'bug';
  bool _submitting = false;
  bool _submitted = false;

  @override
  void dispose() {
    _contentCtrl.dispose();
    _contactCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final user = ref.read(authProvider).user;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请先登录')),
      );
      return;
    }

    setState(() => _submitting = true);

    try {
      final entry = FeedbackEntry(
        id: IdGenerator.generate(),
        studentId: user.studentId,
        type: _selectedType,
        content: _contentCtrl.text.trim(),
        contact: _contactCtrl.text.trim(),
        createdAt: DateTime.now(),
      );

      await ref.read(feedbackRepositoryProvider).submit(entry);

      setState(() {
        _submitting = false;
        _submitted = true;
      });
    } catch (e) {
      setState(() => _submitting = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('提交失败: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // 提交成功后显示成功页
    if (_submitted) {
      return AppScaffold(
        title: '意见反馈',
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle_outline,
                    size: 80, color: AppColors.cta),
                const SizedBox(height: AppSpacing.md),
               const Text(
                  '感谢你的反馈！',
                  style: AppTypography.h2,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  '我们会认真对待每一条建议',
                  style: AppTypography.body.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                PrimaryButton(
                  label: '返回',
                  onPressed: () => context.pop(),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return AppScaffold(
      title: '意见反馈',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 反馈类型选择
              Text(
                '反馈类型',
                style: AppTypography.body.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'bug', label: Text('Bug 反馈')),
                  ButtonSegment(
                      value: 'suggestion', label: Text('功能建议')),
                  ButtonSegment(value: 'other', label: Text('其他')),
                ],
                selected: {_selectedType},
                onSelectionChanged: (v) =>
                    setState(() => _selectedType = v.first),
                style: SegmentedButton.styleFrom(
                  selectedBackgroundColor: AppColors.primary,
                  selectedForegroundColor: Colors.white,
                  backgroundColor: AppColors.surface,
                ),
              ),

              const SizedBox(height: AppSpacing.md),

              // 内容输入（≥10字）
              AppFormField(
                label: '反馈内容',
                hint: '请描述你的问题或建议（至少10个字）...',
                controller: _contentCtrl,
                maxLines: 6,
                validator: (v) {
                  if (v == null || v.trim().length < 10) {
                    return '反馈内容至少10个字';
                  }
                  return null;
                },
              ),

              const SizedBox(height: AppSpacing.md),

              // 联系方式（选填）
              AppFormField(
                label: '联系方式（选填）',
                hint: '手机号/邮箱，方便我们回复',
                controller: _contactCtrl,
                keyboardType: TextInputType.emailAddress,
              ),

              const SizedBox(height: AppSpacing.xl),

              PrimaryButton(
                label: '提交反馈',
                onPressed: _submit,
                loading: _submitting,
              ),
            ],
          ),
        ),
      ),
    );
  }
}