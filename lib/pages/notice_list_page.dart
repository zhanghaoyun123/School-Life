// 公告列表页（带分类 Tab 过滤）
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../components/app_scaffold.dart';
import '../components/empty_state.dart';
import '../components/loading_state.dart';
import '../components/error_state.dart';
import '../components/notice_card.dart';
import '../constants/app_options.dart';
import '../providers/notice_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../utils/date_formatter.dart';

class NoticeListPage extends ConsumerStatefulWidget {
  const NoticeListPage({super.key});

  @override
  ConsumerState<NoticeListPage> createState() => _NoticeListPageState();
}

class _NoticeListPageState extends ConsumerState<NoticeListPage> {
  int _selectedTab = 0;
  bool _syncing = false;

  static const _tabs = AppOptions.noticeTabs;
  static const _categories = AppOptions.noticeCategories;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(noticeListProvider.notifier).loadAll();
      _syncFromWeb();
    });
  }

  void _onTabChanged(int index) {
    setState(() => _selectedTab = index);
    final cat = _categories[index];
    if (cat == null) {
      ref.read(noticeListProvider.notifier).loadAll();
    } else {
      ref.read(noticeListProvider.notifier).loadByType(cat);
    }
  }

  Future<void> _syncFromWeb() async {
    setState(() => _syncing = true);
    try {
      await ref.read(noticeListProvider.notifier).syncFromWeb();
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }

  Future<void> _openSchoolNotice() async {
    final uri = Uri.parse('https://www.ztbu.edu.cn/html/1004/');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(noticeListProvider);

    return AppScaffold(
      title: '校园公告',
      actions: [
        IconButton(
          icon: const Icon(Icons.language),
          onPressed: _openSchoolNotice,
          tooltip: '打开学校官网公告',
        ),
        IconButton(
          icon: _syncing
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : const Icon(Icons.sync),
          onPressed: _syncing ? null : _syncFromWeb,
          tooltip: '从学校后勤网站同步公告',
        ),
      ],
      appBarBottom: PreferredSize(
        preferredSize: const Size.fromHeight(48),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Row(
            children: List.generate(_tabs.length, (i) {
              final selected = _selectedTab == i;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(_tabs[i]),
                  selected: selected,
                  onSelected: (_) => _onTabChanged(i),
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                  backgroundColor: AppColors.surface,
                  side: BorderSide(
                    color: selected ? AppColors.primary : AppColors.divider,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
      body: _buildBody(state),
    );
  }

  Widget _buildBody(NoticeListState state) {
    if (state is NoticeListLoading) {
      return const LoadingState(message: '加载公告中...');
    }
    if (state is NoticeListError) {
      return ErrorState(
        message: state.message,
        onRetry: () => ref.read(noticeListProvider.notifier).loadAll(),
      );
    }
    if (state is NoticeListLoaded) {
      final notices = state.notices;
      if (notices.isEmpty) {
        return const EmptyState(
          icon: Icons.campaign_outlined,
          title: '暂无公告',
          subtitle: '还没有发布任何公告哦～',
        );
      }
      return RefreshIndicator(
        onRefresh: () => ref.read(noticeListProvider.notifier).refresh(),
        color: AppColors.primary,
        child: ListView.builder(
          padding: const EdgeInsets.only(
            top: AppSpacing.sm,
            bottom: AppSpacing.lg,
          ),
          itemCount: notices.length,
          itemBuilder: (context, i) {
            final n = notices[i];
            return NoticeCard(
              title: n.title,
              summary: n.displaySummary,
              date: DateFormatter.dateOnly(n.publishDate),
              category: n.category,
              pinned: n.pinned,
              onTap: () => context.push('/notices/${n.id}'),
            );
          },
        ),
      );
    }
    return const LoadingState(message: '加载公告中...');
  }
}