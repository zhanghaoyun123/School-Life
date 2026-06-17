// 报修列表页
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';

import '../components/app_scaffold.dart';
import '../components/empty_state.dart';
import '../components/error_state.dart';
import '../components/loading_state.dart';
import '../providers/auth_provider.dart';
import '../providers/warranty_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_shadows.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/date_formatter.dart';
import '../utils/status_helper.dart';

class WarrantyListPage extends ConsumerWidget {
  const WarrantyListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final listState = ref.watch(warrantyListProvider);

    final studentId = authState.user?.studentId ?? '';

    return AppScaffold(
      title: '资产报修',
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await context.push('/warranty/create');
          if (studentId.isNotEmpty) {
            ref.read(warrantyListProvider.notifier).loadByStudent(studentId);
          }
        },
        backgroundColor: AppColors.cta,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('新建报修'),
      ),
      body: _buildBody(context, ref, listState, studentId),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    WarrantyListState state,
    String studentId,
  ) {
    // 初次加载
    if (state is WarrantyListInitial) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (studentId.isNotEmpty) {
          ref.read(warrantyListProvider.notifier).loadByStudent(studentId);
        }
      });
      return const LoadingState(message: '加载中...');
    }

    // 加载中
    if (state is WarrantyListLoading) {
      return const LoadingState(message: '加载中...');
    }

    // 错误
    if (state is WarrantyListError) {
      return ErrorState(
        message: state.message,
        onRetry: () {
          if (studentId.isNotEmpty) {
            ref.read(warrantyListProvider.notifier).loadByStudent(studentId);
          }
        },
      );
    }

    // 已加载
    if (state is WarrantyListLoaded) {
      final warranties = state.warranties;
      if (warranties.isEmpty) {
        return EmptyState(
          icon: Icons.build_outlined,
          title: '暂无报修记录',
          subtitle: '还没有提交过报修哦～',
          actionLabel: '立即报修',
          onAction: () => context.push('/warranty/create'),
        );
      }

      return RefreshIndicator(
        onRefresh: () async {
          if (studentId.isNotEmpty) {
            await ref.read(warrantyListProvider.notifier).loadByStudent(studentId);
          }
        },
        color: AppColors.primary,
        child: ListView.builder(
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: warranties.length,
          itemBuilder: (context, i) {
            final w = warranties[i];
            return _buildCard(context, ref, w);
          },
        ),
      );
    }

    return const LoadingState(message: '加载中...');
  }

  Widget _buildCard(BuildContext context, WidgetRef ref, dynamic w) {
    final statusChip = StatusHelper.warrantyChip(w.status);
    final timeStr = DateFormatter.dateTime(w.createdAt);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          onTap: () {
            context.push('/warranty/${w.id}');
          },
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              boxShadow: AppShadows.card,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: const Icon(
                        Icons.build_outlined,
                        size: 20,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            w.assetName,
                            style: AppTypography.h3.copyWith(fontSize: 15),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              const Icon(Icons.category_outlined,
                                  size: 12, color: AppColors.textHint),
                              const SizedBox(width: 4),
                              Text(
                                w.deviceType,
                                style: AppTypography.caption,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    statusChip,
                    const SizedBox(width: 4),
                    const Icon(Icons.chevron_right,
                        size: 18, color: AppColors.textHint),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined,
                        size: 12, color: AppColors.textHint),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        w.location,
                        style: AppTypography.caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Icon(Icons.access_time,
                        size: 12, color: AppColors.textHint),
                    const SizedBox(width: 4),
                    Text(timeStr, style: AppTypography.caption),
                  ],
                ),
                if (w.description.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    w.description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}