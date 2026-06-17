// 失物招领/二手列表页
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../components/app_scaffold.dart';
import '../components/empty_state.dart';
import '../components/error_state.dart';
import '../components/loading_state.dart';
import '../providers/lostfound_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_shadows.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/date_formatter.dart';
import '../utils/status_helper.dart';

class LostFoundListPage extends ConsumerStatefulWidget {
  const LostFoundListPage({super.key});

  @override
  ConsumerState<LostFoundListPage> createState() => _LostFoundListPageState();
}

class _LostFoundListPageState extends ConsumerState<LostFoundListPage> {
  String _currentType = 'lost';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(lostFoundListProvider.notifier).loadByType(_currentType);
    });
  }

  void _switchType(String type) {
    if (_currentType == type) return;
    setState(() => _currentType = type);
    ref.read(lostFoundListProvider.notifier).loadByType(type);
  }

  @override
  Widget build(BuildContext context) {
    final listState = ref.watch(lostFoundListProvider);

    return AppScaffold(
      title: '失物招领',
      appBarBottom: PreferredSize(
        preferredSize: const Size.fromHeight(48),
        child: _buildTabBar(),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await context.push('/lostfound/create');
          ref.read(lostFoundListProvider.notifier).loadByType(_currentType);
        },
        backgroundColor: AppColors.cta,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('发布信息'),
      ),
      body: _buildBody(context, listState),
    );
  }

  Widget _buildTabBar() {
    const tabs = [
      ('lost', '寻物'),
      ('found', '招领'),
      ('secondhand', '二手'),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 4),
      child: Row(
        children: tabs.map((tab) {
          final selected = _currentType == tab.$1;
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                right: tab.$1 != 'secondhand' ? AppSpacing.xs : 0,
                left: tab.$1 != 'lost' ? AppSpacing.xs : 0,
              ),
              child: GestureDetector(
                onTap: () => _switchType(tab.$1),
                child: Container(
                  height: 40,
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.primary.withValues(alpha: 0.15)
                        : Colors.white.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: selected
                        ? Border.all(color: AppColors.primary, width: 1.5)
                        : Border.all(color: AppColors.divider),
                  ),
                  child: Center(
                    child: Text(
                      tab.$2,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: selected ? AppColors.primary : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildBody(BuildContext context, LostFoundListState state) {
    if (state is LostFoundListInitial) {
      return const LoadingState(message: '加载中...');
    }

    if (state is LostFoundListLoading) {
      return const LoadingState(message: '加载中...');
    }

    if (state is LostFoundListError) {
      return ErrorState(
        message: state.message,
        onRetry: () {
          ref.read(lostFoundListProvider.notifier).loadByType(_currentType);
        },
      );
    }

    if (state is LostFoundListLoaded) {
      final items = state.items;
      if (items.isEmpty) {
        return EmptyState(
          icon: Icons.search_outlined,
          title: '暂无信息',
          subtitle: '当前分类下还没有发布信息～',
          actionLabel: '发布信息',
          onAction: () => context.push('/lostfound/create'),
        );
      }

      return RefreshIndicator(
        onRefresh: () async {
          await ref.read(lostFoundListProvider.notifier).loadByType(_currentType);
        },
        color: AppColors.primary,
        child: ListView.builder(
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: items.length,
          itemBuilder: (context, i) {
            final item = items[i];
            return _buildCard(context, item);
          },
        ),
      );
    }

    return const LoadingState(message: '加载中...');
  }

  Widget _buildCard(BuildContext context, dynamic item) {
    final typeChip = StatusHelper.lostFoundTypeChip(item.type);
    final timeStr = DateFormatter.dateTime(item.createdAt);
    final priceText = item.type == 'secondhand' && item.price != null
        ? '¥${item.price!.toStringAsFixed(0)}'
        : null;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          onTap: () {
            context.push('/lostfound/${item.id}');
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
                        Icons.inventory_2_outlined,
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
                            item.title,
                            style: AppTypography.h3.copyWith(fontSize: 15),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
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
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, size: 18, color: AppColors.textHint),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  item.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 12, color: AppColors.textHint),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        item.location,
                        style: AppTypography.caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Icon(Icons.access_time, size: 12, color: AppColors.textHint),
                    const SizedBox(width: 4),
                    Text(timeStr, style: AppTypography.caption),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}