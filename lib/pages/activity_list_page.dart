// 校园活动列表页
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../components/app_scaffold.dart';
import '../components/empty_state.dart';
import '../components/loading_state.dart';
import '../components/error_state.dart';
import '../components/status_chip.dart';
import '../models/activity.dart';
import '../providers/activity_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/date_formatter.dart';
import '../utils/status_helper.dart';

class ActivityListPage extends ConsumerStatefulWidget {
  const ActivityListPage({super.key});

  @override
  ConsumerState<ActivityListPage> createState() => _ActivityListPageState();
}

class _ActivityListPageState extends ConsumerState<ActivityListPage> {
  String? _selectedStatus;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(activityListProvider.notifier).loadAll();
    });
  }

  void _onStatusChanged(String? status) {
    setState(() => _selectedStatus = status);
    if (status == null || status.isEmpty) {
      ref.read(activityListProvider.notifier).loadAll();
    } else {
      ref.read(activityListProvider.notifier).loadByStatus(_mapTabToStatus(status));
    }
  }

  String? _mapTabToStatus(String tab) {
    switch (tab) {
      case 'upcoming':
        return 'upcoming';
      case 'ongoing':
        return 'ongoing';
      case 'finished':
        return 'finished';
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(activityListProvider);

    return AppScaffold(
      title: '校园活动',
      appBarBottom: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: Padding(
          padding: const EdgeInsets.only(
            left: AppSpacing.md,
            right: AppSpacing.md,
            bottom: AppSpacing.sm,
          ),
          child: SegmentedButton<String?>(
            segments: const [
              ButtonSegment(value: null, label: Text('全部', style: TextStyle(fontSize: 13))),
              ButtonSegment(value: 'upcoming', label: Text('报名中', style: TextStyle(fontSize: 13))),
              ButtonSegment(value: 'ongoing', label: Text('进行中', style: TextStyle(fontSize: 13))),
              ButtonSegment(value: 'finished', label: Text('已结束', style: TextStyle(fontSize: 13))),
            ],
            selected: {_selectedStatus},
            onSelectionChanged: (set) => _onStatusChanged(set.first),
            style: ButtonStyle(
              backgroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return AppColors.primary;
                }
                return AppColors.surface;
              }),
              foregroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return Colors.white;
                }
                return AppColors.textPrimary;
              }),
            ),
          ),
        ),
      ),
      body: _buildBody(state),
    );
  }

  Widget _buildBody(ActivityListState state) {
    if (state is ActivityListInitial || state is ActivityListLoading) {
      return const LoadingState(message: '正在加载活动...');
    }

    if (state is ActivityListError) {
      return ErrorState(
        message: state.message,
        onRetry: () => ref.read(activityListProvider.notifier).loadAll(),
      );
    }

    if (state is ActivityListLoaded) {
      final activities = state.activities;

      if (activities.isEmpty) {
        return EmptyState(
          icon: Icons.event_busy,
          title: '暂无活动',
          subtitle: '敬请期待更多精彩活动',
          actionLabel: '刷新',
          onAction: () => ref.read(activityListProvider.notifier).refresh(),
        );
      }

      return RefreshIndicator(
        onRefresh: () => ref.read(activityListProvider.notifier).refresh(),
        color: AppColors.primary,
        child: ListView.builder(
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: activities.length,
          itemBuilder: (context, index) {
            final activity = activities[index];
            return _ActivityCard(
              activity: activity,
              statusChip: StatusHelper.activityChip(activity.status),
              timeRange: DateFormatter.timeRange(
                activity.startTime,
                activity.endTime,
              ),
              onTap: () => context.push('/activities/${activity.id}'),
            );
          },
        ),
      );
    }

    return const SizedBox.shrink();
  }
}

class _ActivityCard extends StatelessWidget {
  final Activity activity;
  final StatusChip statusChip;
  final String timeRange;
  final VoidCallback onTap;

  const _ActivityCard({
    required this.activity,
    required this.statusChip,
    required this.timeRange,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasCover = activity.coverPath.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        elevation: 2,
        shadowColor: AppColors.primary.withValues(alpha: 0.08),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 封面区域
              Container(
                height: 140,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
                ),
                child: hasCover
                    ? ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(AppRadius.lg),
                        ),
                        child: Image.network(
                          activity.coverPath,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.event,
                            size: 48,
                            color: AppColors.primary,
                          ),
                        ),
                      )
                    : const Center(
                        child: Icon(Icons.event, size: 48, color: AppColors.primary),
                      ),
              ),
              // 信息区
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 标题
                    Text(
                      activity.title,
                      style: AppTypography.h3,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    // 时间
                    _InfoRow(
                      icon: Icons.access_time,
                      text: timeRange,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    // 地点
                    _InfoRow(
                      icon: Icons.location_on_outlined,
                      text: activity.location,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    // 底部：报名人数 + 状态
                    Row(
                      children: [
                        const Icon(Icons.people_outline,
                            size: 14, color: AppColors.textHint),
                        const SizedBox(width: 4),
                        Text(
                          '${activity.currentParticipants}/${activity.maxParticipants > 0 ? activity.maxParticipants.toString() : '不限'}',
                          style: AppTypography.bodySmall,
                        ),
                        const Spacer(),
                        statusChip,
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppColors.textHint),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            text,
            style: AppTypography.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}