// 失物招领/二手详情页
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../components/app_scaffold.dart';
import '../components/confirm_dialog.dart';
import '../components/loading_state.dart';
import '../components/primary_button.dart';
import '../components/outline_button.dart';
import '../components/section_header.dart';
import '../components/status_chip.dart';
import '../providers/auth_provider.dart';
import '../providers/lostfound_provider.dart';
import '../providers/repository_providers.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_shadows.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

class LostFoundDetailPage extends ConsumerStatefulWidget {
  final String itemId;
  const LostFoundDetailPage({super.key, this.itemId = ''});

  @override
  ConsumerState<LostFoundDetailPage> createState() => _LostFoundDetailPageState();
}

class _LostFoundDetailPageState extends ConsumerState<LostFoundDetailPage> {
  dynamic _item;
  String _publisherName = '';

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    final id = widget.itemId;
    if (id.isEmpty) return;
    final repo = ref.read(lostFoundRepositoryProvider);
    final item = await repo.getById(id);
    if (mounted && item != null) {
      setState(() => _item = item);
      _loadPublisherName(item.studentId);
    }
  }

  Future<void> _loadPublisherName(String studentId) async {
    final repo = ref.read(userRepositoryProvider);
    final user = await repo.getById(studentId);
    if (mounted && user != null) {
      setState(() => _publisherName = user.name);
    }
  }

  Future<void> _markResolved() async {
    if (_item == null) return;
    final confirmed = await ConfirmDialog.show(
      context,
      title: '标记为已处理',
      message: '确定要将该信息标记为已处理吗？',
      confirmLabel: '确定',
    );
    if (!confirmed) return;

    final updated = _item;
    updated.status = 'closed';
    await ref.read(lostFoundRepositoryProvider).save(updated);
    if (mounted) {
      ref.read(lostFoundListProvider.notifier).updateItem(updated);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('已标记为已处理'), backgroundColor: AppColors.success),
      );
      _loadDetail();
    }
  }

  Future<void> _deleteItem() async {
    if (_item == null) return;
    final confirmed = await ConfirmDialog.show(
      context,
      title: '删除记录',
      message: '确定要删除该记录吗？此操作不可撤销。',
      confirmLabel: '删除',
      destructive: true,
    );
    if (!confirmed) return;

    final success = await ref.read(lostFoundListProvider.notifier).deleteItem(_item.id);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('已删除'), backgroundColor: AppColors.success),
      );
      if (context.canPop()) {
        context.pop();
      }
    }
  }

  String _formatTime(DateTime dt) {
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} '
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  StatusChip _typeChip(String type) {
    final label = lostFoundTypeLabel(type);
    switch (type) {
      case 'lost':
        return StatusChip.warning(label);
      case 'found':
        return StatusChip.success(label);
      case 'secondhand':
        return StatusChip.info(label);
      default:
        return StatusChip(label: label, color: AppColors.textHint, background: AppColors.divider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final currentUserId = auth.user?.studentId ?? '';

    if (_item == null) {
      return const AppScaffold(
        title: '详情',
        body: LoadingState(message: '加载中...'),
      );
    }

    final item = _item;
    final isOwner = item.studentId == currentUserId;
    final canMarkResolved = isOwner && item.status == 'open';
    final canDelete = isOwner;

    final timeStr = _formatTime(item.createdAt);
    final typeChip = _typeChip(item.type);
    final priceText = item.type == 'secondhand' && item.price != null
        ? '¥${item.price!.toStringAsFixed(2)}'
        : null;

    return AppScaffold(
      title: '详情',
      actions: [
        if (canDelete)
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.white),
            onPressed: _deleteItem,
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
                      Icons.inventory_2_outlined,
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
                          item.title,
                          style: AppTypography.h1,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            typeChip,
                            if (priceText != null) ...[
                              const SizedBox(width: 8),
                              Text(
                                priceText,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.error,
                                ),
                              ),
                            ],
                            const SizedBox(width: 8),
                            if (item.status == 'closed')
                              StatusChip(
                                label: '已处理',
                                color: AppColors.textHint,
                                background: AppColors.divider.withValues(alpha: 0.5),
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
                  _infoRow(Icons.location_on_outlined, '地点', item.location),
                  _divider(),
                  _infoRow(Icons.phone_outlined, '联系电话', item.contact),
                  _divider(),
                  _infoRow(Icons.access_time, '发布时间', timeStr),
                  if (_publisherName.isNotEmpty) ...[
                    _divider(),
                    _infoRow(Icons.person_outline, '发布者', _publisherName),
                  ],
                ],
              ),
            ),

            // ─── 图片 ───
            if (item.imagePath.isNotEmpty && File(item.imagePath).existsSync()) ...[
              const SizedBox(height: AppSpacing.md),
              const SectionHeader(title: '图片'),
              const SizedBox(height: AppSpacing.sm),
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  boxShadow: AppShadows.card,
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.file(
                  File(item.imagePath),
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
            ],

            const SizedBox(height: AppSpacing.md),

            // ─── 描述 ───
            const SectionHeader(title: '详细描述'),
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
                item.description,
                style: AppTypography.body.copyWith(height: 1.6),
              ),
            ),

            const SizedBox(height: AppSpacing.xl),

            // ─── 操作按钮 ───
            if (canMarkResolved) ...[
              PrimaryButton(
                label: '标记为已处理',
                icon: Icons.check_circle_outline,
                onPressed: _markResolved,
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            if (canDelete) ...[
              OutlineButton(
                label: '删除记录',
                icon: Icons.delete_outline,
                onPressed: _deleteItem,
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