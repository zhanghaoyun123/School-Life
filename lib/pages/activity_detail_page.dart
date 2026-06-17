// 校园活动详情页
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../components/app_scaffold.dart';
import '../components/error_state.dart';
import '../components/loading_state.dart';
import '../components/primary_button.dart';
import '../components/confirm_dialog.dart';
import '../models/activity.dart';
import '../providers/activity_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/date_formatter.dart';
import '../utils/status_helper.dart';

class ActivityDetailPage extends ConsumerStatefulWidget {
  final String activityId;

  const ActivityDetailPage({super.key, required this.activityId});

  @override
  ConsumerState<ActivityDetailPage> createState() => _ActivityDetailPageState();
}

class _ActivityDetailPageState extends ConsumerState<ActivityDetailPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref
          .read(activityDetailProvider(widget.activityId).notifier)
          .loadById();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(activityDetailProvider(widget.activityId));

    return AppScaffold(
      title: '活动详情',
      body: _buildBody(state),
    );
  }

  Widget _buildBody(ActivityDetailState state) {
    if (state is ActivityDetailInitial || state is ActivityDetailLoading) {
      return const LoadingState(message: '正在加载活动详情...');
    }

    if (state is ActivityDetailError) {
      return ErrorState(
        message: state.message,
        onRetry: () {
          ref
              .read(activityDetailProvider(widget.activityId).notifier)
              .loadById();
        },
      );
    }

    if (state is ActivityDetailLoaded) {
      return _buildDetail(state);
    }

    return const SizedBox.shrink();
  }

  Widget _buildDetail(ActivityDetailLoaded state) {
    final activity = state.activity;
    final hasCover = activity.coverPath.isNotEmpty;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 封面图
                _CoverSection(hasCover: hasCover, coverPath: activity.coverPath),
                // 内容区
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 标题 + 状态 Chip
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              activity.title,
                              style: AppTypography.h1,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          StatusHelper.activityChip(activity.status),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      // 信息卡片
                      _InfoCard(activity: activity, formatDateTime: DateFormatter.dateTime),
                      const SizedBox(height: AppSpacing.lg),
                      // 描述区
                      const Text('活动详情', style: AppTypography.h2),
                      const SizedBox(height: AppSpacing.sm),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          border: Border.all(color: AppColors.divider),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.06),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Text(
                          activity.description,
                          style: AppTypography.body,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        // 底部按钮
        _BottomButton(state: state, activityId: widget.activityId),
      ],
    );
  }
}

class _CoverSection extends StatelessWidget {
  final bool hasCover;
  final String coverPath;

  const _CoverSection({required this.hasCover, required this.coverPath});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
      ),
      child: hasCover
          ? Image.network(
              coverPath,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const Center(
                child: Icon(Icons.event, size: 64, color: AppColors.primary),
              ),
            )
          : const Center(
              child: Icon(Icons.event, size: 64, color: AppColors.primary),
            ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final Activity activity;
  final String Function(DateTime) formatDateTime;

  const _InfoCard({
    required this.activity,
    required this.formatDateTime,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.divider),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _InfoTile(
            icon: Icons.access_time,
            label: '活动时间',
            value:
                '${formatDateTime(activity.startTime)} - ${formatDateTime(activity.endTime)}',
          ),
          const Divider(height: AppSpacing.lg),
          _InfoTile(
            icon: Icons.location_on_outlined,
            label: '活动地点',
            value: activity.location,
          ),
          const Divider(height: AppSpacing.lg),
          _InfoTile(
            icon: Icons.person_outline,
            label: '组织者',
            value: activity.organizer.isNotEmpty ? activity.organizer : '未知',
          ),
          const Divider(height: AppSpacing.lg),
          _InfoTile(
            icon: Icons.people_outline,
            label: '报名人数',
            value:
                '${activity.currentParticipants}${activity.maxParticipants > 0 ? ' / ${activity.maxParticipants}人' : ' 人 (不限)'}',
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: AppSpacing.sm),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTypography.caption),
            const SizedBox(height: 2),
            Text(value, style: AppTypography.body),
          ],
        ),
      ],
    );
  }
}

class _BottomButton extends ConsumerWidget {
  final ActivityDetailLoaded state;
  final String activityId;

  const _BottomButton({required this.state, required this.activityId});

  Widget _buildDisabledButton(String label) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: SafeArea(
        child: PrimaryButton(
          label: label,
          onPressed: null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activity = state.activity;
    final isRegistered = state.isRegistered;

    // 已取消
    if (activity.status == 'cancelled') {
      return _buildDisabledButton('活动已取消');
    }

    // 已结束
    if (activity.status == 'finished') {
      return _buildDisabledButton('活动已结束');
    }

    // 进行中（不允许再报名/取消）
    if (activity.status == 'ongoing') {
      return _buildDisabledButton('活动进行中，报名已截止');
    }

    // upcoming：已报名 → 取消报名
    if (isRegistered) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.divider)),
        ),
        child: SafeArea(
          child: PrimaryButton(
            label: '取消报名',
            icon: Icons.close,
            onPressed: () async {
              final confirmed = await ConfirmDialog.show(
                context,
                title: '取消报名',
                message: '确定要取消报名「${activity.title}」吗？',
                destructive: true,
              );
              if (confirmed && context.mounted) {
                final ok = await ref
                    .read(activityDetailProvider(activityId).notifier)
                    .unregister();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(ok ? '已取消报名' : '操作失败')),
                  );
                }
              }
            },
          ),
        ),
      );
    }

    // upcoming：未报名 → 报名（需检查满员）
    final isFull = activity.maxParticipants > 0 &&
        activity.currentParticipants >= activity.maxParticipants;
    if (isFull) {
      return _buildDisabledButton('报名已满 (${activity.currentParticipants}/${activity.maxParticipants})');
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: SafeArea(
        child: PrimaryButton(
          label: '报名参加',
          icon: Icons.how_to_reg,
          onPressed: () async {
            final confirmed = await ConfirmDialog.show(
              context,
              title: '确认报名',
              message: '确认报名「${activity.title}」？',
            );
            if (confirmed && context.mounted) {
              final ok = await ref
                  .read(activityDetailProvider(activityId).notifier)
                  .register();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(ok ? '报名成功' : '报名失败')),
                );
              }
            }
          },
        ),
      ),
    );
  }
}