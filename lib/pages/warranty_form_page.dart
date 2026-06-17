import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../components/app_scaffold.dart';
import '../components/image_picker_widget.dart';
import '../constants/app_options.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_radius.dart';
import '../theme/app_typography.dart';
import '../models/warranty.dart';
import '../providers/repository_providers.dart';
import '../utils/id_generator.dart';

class WarrantyFormPage extends ConsumerStatefulWidget {
  final String? id;

  const WarrantyFormPage({super.key, this.id});

  @override
  ConsumerState<WarrantyFormPage> createState() => _WarrantyFormPageState();
}

class _WarrantyFormPageState extends ConsumerState<WarrantyFormPage> {
  final _formKey = GlobalKey<FormState>();
  bool _submitting = false;

  // ─── Controllers ───
  final _nameCtrl = TextEditingController();
  final _studentIdCtrl = TextEditingController();
  final _departmentCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _storageLocationCtrl = TextEditingController();
  final _userNameCtrl = TextEditingController();
  final _assetNameCtrl = TextEditingController();
  final _assetCodeCtrl = TextEditingController();
  final _specificationCtrl = TextEditingController();
  final _repairContentCtrl = TextEditingController();
  final _detailDescriptionCtrl = TextEditingController();

  // ─── Radio/Select ───
  String _campus = '郑州校区';
  String _assetCategory = '固定资产';
  String? _repairCategory;

  bool _isEdit = false;
  Warranty? _original;

  // ─── 图片 ───
  File? _barcodeImage;
  File? _repairImage;

  // ─── 流水号 ───
  late final String _serialNo;

  @override
  void initState() {
    super.initState();
    _serialNo = _makeSerialNo();
    if (widget.id != null) _loadWarranty();
  }

  String _makeSerialNo() {
    final now = DateTime.now();
    final y = now.year.toString();
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    final ms = now.millisecondsSinceEpoch.toString().substring(8);
    return '$y$m${d}$ms';
  }

  Future<void> _loadWarranty() async {
    final repo = ref.read(warrantyRepositoryProvider);
    _original = await repo.getById(widget.id!);
    if (_original == null) return;
    setState(() {
      _isEdit = true;
      _nameCtrl.text = _original!.name;
      _studentIdCtrl.text = _original!.studentId;
      _departmentCtrl.text = _original!.department;
      _phoneCtrl.text = _original!.phone;
      _campus = _original!.campus;
      _assetCategory = _original!.assetCategory;
      _repairCategory = _original!.repairCategory;
      _storageLocationCtrl.text = _original!.storageLocation;
      _userNameCtrl.text = _original!.userName;
      _assetNameCtrl.text = _original!.assetName;
      _assetCodeCtrl.text = _original!.assetCode;
      _specificationCtrl.text = _original!.specification;
      _repairContentCtrl.text = _original!.repairContent;
      _detailDescriptionCtrl.text = _original!.detailDescription;
    });
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);

    final warranty = Warranty(
      id: _isEdit ? widget.id! : IdGenerator.generate(),
      studentId: _studentIdCtrl.text,
      assetName: _assetNameCtrl.text,
      assetCode: _assetCodeCtrl.text,
      location: _storageLocationCtrl.text,
      contact: _nameCtrl.text,
      phone: _phoneCtrl.text,
      description: _detailDescriptionCtrl.text,
      status: _isEdit ? _original?.status ?? 'pending' : 'pending',
      handler: _original?.handler ?? '',
      handlerNote: _original?.handlerNote ?? '',
      createdAt: _isEdit ? _original?.createdAt ?? DateTime.now() : DateTime.now(),
      updatedAt: DateTime.now(),
      reportTime: DateTime.now().toString().split(' ')[0],
      name: _nameCtrl.text,
      department: _departmentCtrl.text,
      campus: _campus,
      assetCategory: _assetCategory,
      repairCategory: _repairCategory ?? '',
      storageLocation: _storageLocationCtrl.text,
      userName: _userNameCtrl.text,
      specification: _specificationCtrl.text,
      repairContent: _repairContentCtrl.text,
      detailDescription: _detailDescriptionCtrl.text,
    );

    try {
      final repo = ref.read(warrantyRepositoryProvider);
      await repo.save(warranty);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_isEdit ? '修改成功' : '提交成功'), backgroundColor: AppColors.success),
        );
        if (context.canPop()) context.pop();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('提交失败，请重试'), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _studentIdCtrl.dispose();
    _departmentCtrl.dispose();
    _phoneCtrl.dispose();
    _storageLocationCtrl.dispose();
    _userNameCtrl.dispose();
    _assetNameCtrl.dispose();
    _assetCodeCtrl.dispose();
    _specificationCtrl.dispose();
    _repairContentCtrl.dispose();
    _detailDescriptionCtrl.dispose();
    super.dispose();
  }

  // ═══════════════════════════════════════════
  //  Build Helpers
  // ═══════════════════════════════════════════

  Widget _field({
    required String label,
    required TextEditingController controller,
    bool required = false,
    String? hint,
    TextInputType keyboard = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        decoration: InputDecoration(
          labelText: required ? '$label*' : label,
          hintText: hint,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            borderSide: const BorderSide(color: AppColors.divider),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            borderSide: const BorderSide(color: AppColors.primary),
          ),
        ),
        validator: required ? (v) => (v?.isEmpty ?? true) ? '请输入$label' : null : null,
      ),
    );
  }

  Widget _radio({
    required String label,
    required String value,
    required List<String> options,
    required ValueChanged<String> onChanged,
    bool required = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(required ? '$label*' : label, style: AppTypography.body),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: options.map((o) {
              final selected = value == o;
              return GestureDetector(
                onTap: () => onChanged(o),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.primary.withOpacity(0.08) : AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    border: Border.all(
                      color: selected ? AppColors.primary : AppColors.divider,
                      width: selected ? 1.5 : 1,
                    ),
                    boxShadow: selected
                        ? [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.15),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                        size: 18,
                        color: selected ? AppColors.primary : AppColors.textHint,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        o,
                        style: AppTypography.body.copyWith(
                          color: selected ? AppColors.primary : AppColors.textPrimary,
                          fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _imagePicker({required String label}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
      child: ImagePickerWidget(
        image: label.contains('条码') ? _barcodeImage : _repairImage,
        label: label,
        onChanged: (file) {
          setState(() {
            if (label.contains('条码')) {
              _barcodeImage = file;
            } else {
              _repairImage = file;
            }
          });
        },
      ),
    );
  }

  Widget _cardHeader(String title, {IconData icon = Icons.info_outline}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _cardBody({required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(AppRadius.lg)),
        boxShadow: [
          BoxShadow(color: AppColors.primary.withOpacity(0.06), blurRadius: 12, offset: const Offset(0, 4)),
          BoxShadow(color: AppColors.primary.withOpacity(0.04), blurRadius: 4, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(children: children),
    );
  }

  // ═══════════════════════════════════════════
  //  Build
  // ═══════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: _isEdit ? '编辑报修' : '后勤报修申请',
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 100),
          child: Column(
            children: [
              // ── 温馨提醒 ──
              Container(
                margin: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF5F5),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: const Color(0xFFFFCDD2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.info_outline, size: 18, color: Colors.red),
                        const SizedBox(width: AppSpacing.sm),
                        Text('温馨提示', style: AppTypography.body.copyWith(color: Colors.red, fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _tip('此流程适用于非网络类报修。'),
                    _tip('当天17:00前提交的申请，次日上门维修；17:00后提交的申请顺延一天。'),
                    _tip('固定资产维修需确保资产编码、资产名称、规格型号、存放地点填写无误。'),
                    _tip('非固定资产维修公共区域时，请在详细描述中写明具体地点。'),
                    _tip('学生仅限于申报本宿舍楼维修。'),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // ── 流水号 ──
              Container(
                margin: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.primary.withOpacity(0.12)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.tag, size: 18, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Text('流水号', style: AppTypography.body.copyWith(color: AppColors.textSecondary)),
                    const Spacer(),
                    Text(_serialNo, style: AppTypography.body.copyWith(fontWeight: FontWeight.w600, color: AppColors.primary)),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // ── 卡片 1：申请信息 ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Column(children: [
                  _cardHeader('申请信息', icon: Icons.person_outline),
                  _cardBody(children: [
                    _field(label: '姓名', controller: _nameCtrl, required: true),
                    _field(label: '学工号', controller: _studentIdCtrl, required: true),
                    _field(label: '单位/学院', controller: _departmentCtrl, required: true),
                    _field(label: '联系电话', controller: _phoneCtrl, required: true, keyboard: TextInputType.phone),
                  ]),
                ]),
              ),
              const SizedBox(height: AppSpacing.md),

              // ── 卡片 2：报修信息 ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Column(children: [
                  _cardHeader('报修信息', icon: Icons.build_outlined),
                  _cardBody(children: [
                    _radio(label: '校区', value: _campus, options: AppOptions.campuses, onChanged: (v) => setState(() => _campus = v), required: true),
                    _radio(
                      label: '资产类别',
                      value: _assetCategory,
                      options: AppOptions.assetCategories,
                      onChanged: (v) => setState(() => _assetCategory = v),
                      required: true,
                    ),
                    _radio(label: '报修类别', value: _repairCategory ?? '', options: AppOptions.repairCategories, onChanged: (v) => setState(() => _repairCategory = v), required: true),
                    _field(label: '存放地点', controller: _storageLocationCtrl, required: true, hint: '请详细填写报修区域，如：XX楼XX室'),
                    _field(label: '使用人', controller: _userNameCtrl, required: true),
                    _field(label: '资产名称', controller: _assetNameCtrl, required: true),
                    _field(label: '资产编码', controller: _assetCodeCtrl, required: true),
                    _imagePicker(label: '上传固定资产条码照片'),
                    _field(label: '规格型号', controller: _specificationCtrl, required: true, hint: '如无请填写"空白"'),
                    _field(label: '维修内容', controller: _repairContentCtrl, required: true),
                    _imagePicker(label: '上传图片'),
                    _field(label: '详细描述', controller: _detailDescriptionCtrl, required: true, hint: '请详细描述故障现象'),
                  ]),
                ]),
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
      // ── 底部栏 ──
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: const Offset(0, -2))],
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => context.pop(),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
                  ),
                  child: const Text('取消'),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: _submitting ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
                  ),
                  child: _submitting
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Text('提交申请', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tip(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(Icons.circle, size: 6, color: Colors.red),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(text, style: AppTypography.bodySmall.copyWith(color: Colors.red.shade700, height: 1.5))),
        ],
      ),
    );
  }
}