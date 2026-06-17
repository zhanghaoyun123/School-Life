// 公告详情页（使用 noticeDetailProvider）
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../components/app_scaffold.dart';
import '../components/loading_state.dart';
import '../components/error_state.dart';
import '../components/status_chip.dart';
import '../providers/notice_provider.dart';
import '../providers/repository_providers.dart';
import '../services/notice_sync_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_shadows.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

class NoticeDetailPage extends ConsumerStatefulWidget {
  final String noticeId;

  const NoticeDetailPage({super.key, required this.noticeId});

  @override
  ConsumerState<NoticeDetailPage> createState() => _NoticeDetailPageState();
}

class _NoticeDetailPageState extends ConsumerState<NoticeDetailPage> {
  String? _loadedContent;
  bool _contentLoading = false;

  StatusChip _chipForCategory(String category) {
    switch (category) {
      case '紧急':
        return StatusChip.error('紧急');
      case '普通':
        return StatusChip.info('普通');
      case '活动':
        return StatusChip.success('活动');
      default:
        return StatusChip(
          label: category,
          color: AppColors.textSecondary,
          background: AppColors.divider,
        );
    }
  }

  String _formatDate(DateTime d) {
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}  '
        '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final detailState = ref.watch(noticeDetailProvider(widget.noticeId));

    return AppScaffold(
      title: '公告详情',
      body: _buildBody(detailState),
    );
  }

  /// 判断内容是否为 JSON 占位符（web-sourced notices）
  Map<String, dynamic>? _tryParsePlaceholder(String content) {
    if (!content.startsWith('{')) return null;
    try {
      final map = jsonDecode(content) as Map<String, dynamic>;
      if (map.containsKey('url') && map.containsKey('loaded')) {
        return map;
      }
    } catch (_) {}
    return null;
  }

  /// 从网站加载正文内容
  Future<void> _loadWebContent(String url) async {
    setState(() => _contentLoading = true);
    try {
      final syncService = ref.read(noticeSyncServiceProvider);
      final content = await syncService.fetchArticleContent(url);
      if (mounted && content != null) {
        setState(() {
          _loadedContent = content;
          _contentLoading = false;
        });
      } else if (mounted) {
        setState(() => _contentLoading = false);
      }
    } catch (_) {
      if (mounted) setState(() => _contentLoading = false);
    }
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Widget _buildBody(NoticeDetailState state) {
    if (state is NoticeDetailLoading) {
      return const LoadingState(message: '加载公告详情...');
    }
    if (state is NoticeDetailError) {
      return ErrorState(
        message: state.message,
        onRetry: () => ref.read(noticeDetailProvider(widget.noticeId).notifier).load(),
      );
    }
    if (state is NoticeDetailLoaded) {
      final n = state.notice;

      // 检查内容是否为 JSON 占位符（来自网站同步的公告）
      final placeholder = _tryParsePlaceholder(n.content);
      if (placeholder != null && _loadedContent == null) {
        // 内容尚未加载，触发加载
        final url = placeholder['url'] as String;
        Future.microtask(() => _loadWebContent(url));
      }

      final displayContent = _loadedContent ??
          (placeholder != null ? '正在加载正文...' : n.content);

      return SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 标题
            Text(n.title, style: AppTypography.h1),
            const SizedBox(height: AppSpacing.md),

            // 发布者 + 时间 + 类型标签
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppSpacing.sm),
                  ),
                  child: const Icon(Icons.person,
                      size: 16, color: AppColors.primary),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      n.publisher,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      _formatDate(n.publishDate),
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.textHint),
                    ),
                  ],
                ),
                const Spacer(),
                _chipForCategory(n.category),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),

            // 分隔线
            Container(height: 1, color: AppColors.divider),
            const SizedBox(height: AppSpacing.lg),

            // Claymorphism 卡片包裹正文
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                boxShadow: AppShadows.card,
              ),
              child: _contentLoading
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(AppSpacing.xl),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  : Text(
                      displayContent,
                      style: AppTypography.body.copyWith(height: 1.8),
                    ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // ─── 相关链接 ───
            if (placeholder != null)
              _buildRelatedLink(placeholder['url'] as String),

            const SizedBox(height: AppSpacing.xxl),
          ],
        ),
      );
    }
    return const LoadingState(message: '加载公告详情...');
  }

  Widget _buildRelatedLink(String url) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.15)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _launchUrl(url),
        child: Row(
          children: [
            const Icon(Icons.link, size: 18, color: AppColors.primary),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                '查看原文',
                style: AppTypography.body.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                  decoration: TextDecoration.underline,
                  decorationColor: AppColors.primary.withValues(alpha: 0.4),
                ),
              ),
            ),
            const Icon(Icons.open_in_new, size: 14, color: AppColors.primary),
          ],
        ),
      ),
    );
  }
}