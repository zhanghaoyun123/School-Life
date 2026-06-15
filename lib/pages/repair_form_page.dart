import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../components/app_button.dart';
import '../components/app_text_field.dart';

class RepairFormPage extends StatefulWidget {
  const RepairFormPage({super.key});

  @override
  State<RepairFormPage> createState() => _RepairFormPageState();
}

class _RepairFormPageState extends State<RepairFormPage> {
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();
  String? _selectedType;

  final _repairTypes = ['水电故障', '门窗家具', '网络故障', '空调暖气', '其他'];

  @override
  void dispose() {
    _locationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _showTypePicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
        ),
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '选择报修类型',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.text),
            ),
            const SizedBox(height: AppSpacing.md),
            ..._repairTypes.map((type) => ListTile(
                  title: Text(type),
                  trailing: _selectedType == type
                      ? const Icon(Icons.check, color: AppColors.primaryDark)
                      : null,
                  onTap: () {
                    setState(() => _selectedType = type);
                    Navigator.pop(ctx);
                  },
                )),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('报修申请')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Text(
                      '报修类型',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                    ),
                    Text(' *', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.error)),
                  ],
                ),
                const SizedBox(height: 6),
                GestureDetector(
                  onTap: _showTypePicker,
                  child: Container(
                    height: 48,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(115),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _selectedType ?? '请选择报修类型',
                            style: TextStyle(
                              fontSize: 15,
                              color: _selectedType != null ? AppColors.text : AppColors.textHint,
                            ),
                          ),
                        ),
                        const Icon(Icons.expand_more, color: AppColors.textHint),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: '报修地点',
              hint: '例如：3号宿舍楼502室',
              controller: _locationController,
              isRequired: true,
              prefixIcon: Icons.location_on_outlined,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: '问题描述',
              hint: '请详细描述故障情况...',
              controller: _descriptionController,
              isRequired: true,
              maxLines: 5,
              maxLength: 500,
              prefixIcon: Icons.description_outlined,
            ),
            const SizedBox(height: AppSpacing.md),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '上传图片（选填，最多3张）',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(64),
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: AppColors.border, style: BorderStyle.solid),
                      ),
                      child: const Icon(Icons.camera_alt_outlined, color: AppColors.textHint, size: 28),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: '提交报修',
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('报修提交成功')),
                );
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}