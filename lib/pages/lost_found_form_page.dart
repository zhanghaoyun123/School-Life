import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../components/app_button.dart';
import '../components/app_text_field.dart';

class LostFoundFormPage extends StatefulWidget {
  const LostFoundFormPage({super.key});
  @override
  State<LostFoundFormPage> createState() => _LostFoundFormPageState();
}

class _LostFoundFormPageState extends State<LostFoundFormPage> {
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _locCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  String _type = '失物';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _locCtrl.dispose();
    _contactCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('发布信息')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Row(children: [
              Text('信息类型', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
              Text(' *', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.error)),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: _typeBtn('失物')),
              const SizedBox(width: 12),
              Expanded(child: _typeBtn('招领')),
            ]),
            const SizedBox(height: AppSpacing.md),
            AppTextField(label: '物品名称', hint: '例如：校园卡、钥匙串', controller: _nameCtrl, isRequired: true, prefixIcon: Icons.inventory_2_outlined),
            const SizedBox(height: AppSpacing.md),
            AppTextField(label: '详细描述', hint: '描述物品特征、丢失/拾取地点', controller: _descCtrl, isRequired: true, maxLines: 4, maxLength: 300, prefixIcon: Icons.description_outlined),
            const SizedBox(height: AppSpacing.md),
            AppTextField(label: '地点', hint: '例如：图书馆二楼', controller: _locCtrl, isRequired: true, prefixIcon: Icons.location_on_outlined),
            const SizedBox(height: AppSpacing.md),
            AppTextField(label: '联系方式', hint: '请输入手机号/微信号', controller: _contactCtrl, isRequired: true, prefixIcon: Icons.contact_phone_outlined, keyboardType: TextInputType.phone),
            const SizedBox(height: AppSpacing.xl),
            AppButton(label: '发布', onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('发布成功')));
              Navigator.pop(context);
            }),
          ],
        ),
      ),
    );
  }

  Widget _typeBtn(String label) {
    final selected = _type == label;
    return GestureDetector(
      onTap: () => setState(() => _type = label),
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white.withAlpha(64),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: selected ? AppColors.primaryDark : AppColors.border),
        ),
        child: Center(child: Text(label, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: selected ? AppColors.white : AppColors.text))),
      ),
    );
  }
}