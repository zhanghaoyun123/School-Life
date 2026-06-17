// 报修详情页
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';

import '../components/app_scaffold.dart';
import '../components/confirm_dialog.dart';
import '../components/loading_state.dart';
import '../components/primary_button.dart';
import '../components/outline_button.dart';
import '../components/section_header.dart';
import '../providers/auth_provider.dart';
import '../providers/repository_providers.dart';
import '../providers/warranty_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_shadows.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/date_formatter.dart';
import '../utils/status_helper.dart';

class WarrantyDetailPage extends ConsumerStatefulWidget {
  final String warrantyId;
  const WarrantyDetailPage({super.key, this.warrantyId = ''});

  @override
  ConsumerState<WarrantyDetailPage> createState() => _WarrantyDetailPageState();
}

class _WarrantyDetailPageState extends ConsumerState<WarrantyDetailPage> {
  dynamic _warranty;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    final id = widget.warrantyId;
    if (id.isEmpty) return;
    final repo = ref.read(warrantyRepositoryProvider);
    final item = await repo.getById(id);
    if (mounted) {
      setState(() => _warranty = item);
    }
  }

  Future<void> _cancelWarranty() async {
    if (_warranty == null) return;
    final confirmed = await ConfirmDialog.show(
      context,
      title: '取消报修',
      message: '确定要取消该报修单吗？取消后无法恢复。',
      confirmLabel: '确定取消',
      destructive: true,
    );
    if (!confirmed) return;

    final updated = _warranty;
    updated.status = 'cancelled';
    updated.updatedAt = DateTime.now();
    final success =
        await ref.read(warrantyFormProvider.notifier).update(updated);
    if (success && mounted) {
      ref.read(warrantyListProvider.notifier).updateItem(updated);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('报修已取消'), backgroundColor: AppColors.success),
      );
      _loadDetail();
    }
  }

  Future<void> _deleteWarranty() async {
    if (_warranty == null) return;
    final confirmed = await ConfirmDialog.show(
      context,
      title: '删除报修',
      message: '确定要删除该报修记录吗？此操作不可撤销。',
      confirmLabel: '删除',
      destructive: true,
    );
    if (!confirmed) return;

    final success = await ref
        .read(warrantyListProvider.notifier)
        .deleteWarranty(_warranty.id);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('报修已删除'), backgroundColor: AppColors.success),
      );
      if (context.canPop()) {
        context.pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final currentUserId = auth.user?.studentId ?? '';

    if (_warranty == null) {
      return const AppScaffold(
        title: '报修详情',
        body: LoadingState(message: '加载中...'),
      );
    }

    final w = _warranty!;
    final canCancel = w.status == 'pending' && w.studentId == currentUserId;
    final canDelete =
        w.studentId == currentUserId;

    final statusChip = StatusHelper.warrantyChip(w.status);
    final timeStr = DateFormatter.dateTime(w.createdAt);

    return AppScaffold(
      title: '报修详情',
      actions: [
        if (canDelete)
          IconButton(
            icon: const Icon(Icons.delete_outline, color: AppColors.error),
            onPressed: _deleteWarranty,
            tooltip: '删除',
          ),
      ],
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── 头部卡片 ───
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                boxShadow: AppShadows.card,
              ),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    child: const Icon(
                      Icons.build_outlined,
                      size: 28,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          w.assetName,
                          style: AppTypography.h1,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            statusChip,
                            const SizedBox(width: 8),
                            Text(
                              '${w.deviceType}',
                              style: AppTypography.caption,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            // ─── 详情卡片 ───
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                boxShadow: AppShadows.card,
              ),
              child: Column(
                children: [
                  _infoRow(Icons.category_outlined, '设备类型', w.deviceType),
                  _divider(),
                  _infoRow(Icons.qr_code, '设备条码', w.assetCode.isNotEmpty ? w.assetCode : '未录入'),
                  _divider(),
                  _infoRow(Icons.phone_outlined, '联系电话', w.phone),
                  _divider(),
                  _infoRow(Icons.location_on_outlined, '报修位置', w.location),
                  _divider(),
                  _infoRow(Icons.access_time, '提交时间', timeStr),
                  if (w.updatedAt != null) ...[
                    _divider(),
                    _infoRow(
                      Icons.update,
                      '更新时间',
                      DateFormatter.dateTime(w.updatedAt!),
                    ),
                  ],
                  if (w.handler.isNotEmpty) ...[
                    _divider(),
                    _infoRow(Icons.person_outline, '处理人', w.handler),
                  ],
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            // ─── 故障描述 ───
            const SectionHeader(title: '故障描述'),
            const SizedBox(height: AppSpacing.sm),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                boxShadow: AppShadows.card,
              ),
              child: Text(
                w.description,
                style: AppTypography.body.copyWith(height: 1.6),
              ),
            ),

            if (w.handlerNote.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              const SectionHeader(title: '处理备注'),
              const SizedBox(height: AppSpacing.sm),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.infoSoft,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                child: Text(
                  w.handlerNote,
                  style: AppTypography.body.copyWith(height: 1.6),
                ),
              ),
            ],

            const SizedBox(height: AppSpacing.xl),

            // ─── 操作按钮 ───
            if (canCancel) ...[
              PrimaryButton(
                label: '取消报修',
                icon: Icons.cancel_outlined,
                onPressed: _cancelWarranty,
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            if (canDelete) ...[
              OutlineButton(
                label: '删除记录',
                icon: Icons.delete_outline,
                onPressed: _deleteWarranty,
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 10),
          Text(label, style: AppTypography.body.copyWith(color: AppColors.textSecondary)),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              style: AppTypography.body.copyWith(fontWeight: FontWeight.w500),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return const Divider(height: 1, color: AppColors.divider);
  }
}