import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../components/app_button.dart';
import '../components/app_text_field.dart';

class FeedbackPage extends StatefulWidget {
  const FeedbackPage({super.key});
  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  final _contentCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();

  @override
  void dispose() {
    _contentCtrl.dispose();
    _contactCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('意见反馈')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(label: '反馈内容', hint: '请描述你的问题或建议...', controller: _contentCtrl, isRequired: true, maxLines: 6, maxLength: 500, prefixIcon: Icons.edit_outlined),
            const SizedBox(height: AppSpacing.md),
            AppTextField(label: '联系方式（选填）', hint: '手机号/邮箱，方便我们回复', controller: _contactCtrl, prefixIcon: Icons.contact_mail_outlined, keyboardType: TextInputType.emailAddress),
            const SizedBox(height: AppSpacing.xl),
            AppButton(label: '提交反馈', onPressed: () {
              if (_contentCtrl.text.trim().length < 5) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('反馈内容至少5个字')));
                return;
              }
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('感谢你的反馈！')));
              Navigator.pop(context);
            }),
          ],
        ),
      ),
    );
  }
}