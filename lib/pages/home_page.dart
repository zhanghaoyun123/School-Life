// 首页：天气卡片 + 公告列表 + 服务入口
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../components/notice_card.dart';
import '../components/section_header.dart';
import '../components/service_card.dart';
import '../components/weather_card.dart';
import '../models/notice.dart';
import '../providers/auth_provider.dart';
import '../providers/notice_provider.dart';
import '../providers/service_providers.dart';
import '../repositories/weather_repository.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/date_formatter.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  late Future<WeatherInfo> _weatherFuture;

  @override
  void initState() {
    super.initState();
    _weatherFuture = _loadWeather();
    Future.microtask(() => ref.read(noticeListProvider.notifier).loadAll());
  }

  Future<WeatherInfo> _loadWeather() {
    // 走 WeatherService（业务层包装），使用 wttr.in 免费 API 获取郑州实时天气
    return ref.read(weatherServiceProvider).getCurrentWeather('Zhengzhou');
  }

  Future<void> _onRefresh() async {
    setState(() {
      _weatherFuture = _loadWeather();
    });
    await _weatherFuture;
  }

  Future<void> _launchSchoolNotice() async {
    final uri = Uri.parse('https://www.ztbu.edu.cn/html/1004/');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text('趣生活',
                style: AppTypography.h3.copyWith(color: Colors.white)),
            if (user != null)
              Text(
                '你好，${user.name}',
                style: AppTypography.caption.copyWith(color: Colors.white70),
              ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => context.push('/profile'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              FutureBuilder<WeatherInfo>(
                future: _weatherFuture,
                builder: (context, snap) {
                  if (snap.hasData) {
                    final w = snap.data!;
                    return WeatherCard(
                      city: w.city,
                      temperature: w.temperature,
                      description: w.description,
                      icon: w.weatherIcon,
                      extraInfo: w.extraInfo,
                      airQuality: w.airQuality,
                      onTap: () => context.push('/weather'),
                    );
                  }
                  return Container(
                    height: 120,
                    margin: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.divider,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Center(child: CircularProgressIndicator()),
                  );
                },
              ),
              const SizedBox(height: 16),
              SectionHeader(
                title: '校园公告',
                actionLabel: '查看更多',
                onAction: () => _launchSchoolNotice(),
              ),
              const _NoticeList(),
              const SizedBox(height: 8),
              const SectionHeader(title: '生活服务'),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 4,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.75,
                  children: [
                    ServiceCard(
                      icon: Icons.build,
                      title: '资产保修',
                      color: AppColors.primary,
                      onTap: () => context.push('/warranty'),
                    ),
                    ServiceCard(
                      icon: Icons.search,
                      title: '失物招领',
                      color: AppColors.cta,
                      onTap: () => context.push('/lostfound'),
                    ),
                    ServiceCard(
                      icon: Icons.event,
                      title: '活动报名',
                      color: Colors.purple,
                      onTap: () => context.push('/activities'),
                    ),
                    ServiceCard(
                      icon: Icons.notifications,
                      title: '公告',
                      color: Colors.orange,
                      onTap: () => context.push('/notices'),
                    ),
                    ServiceCard(
                      icon: Icons.qr_code_scanner,
                      title: '扫码',
                      color: Colors.teal,
                      onTap: () => context.push('/barcode-scan'),
                    ),
                    ServiceCard(
                      icon: Icons.text_fields,
                      title: '文字识别',
                      color: Colors.indigo,
                      onTap: () => context.push('/ocr-text'),
                    ),
                    ServiceCard(
                      icon: Icons.feedback,
                      title: '反馈',
                      color: Colors.pink,
                      onTap: () => context.push('/feedback'),
                    ),
                    ServiceCard(
                      icon: Icons.info,
                      title: '关于',
                      color: Colors.blueGrey,
                      onTap: () => context.push('/about'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

/// 公告预览（取前 3 条，按置顶 + 时间倒序）
class _NoticeList extends ConsumerWidget {
  const _NoticeList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(noticeListProvider);
    final notices = state is NoticeListLoaded ? state.notices : <Notice>[];
    final sorted = List<Notice>.from(notices)
      ..sort((a, b) {
        if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
        return b.publishDate.compareTo(a.publishDate);
      });
    final preview = sorted.take(3).toList();
    if (preview.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.md),
        child: Text('暂无公告', style: AppTypography.caption),
      );
    }
    return Column(
      children: preview
          .map((n) => NoticeCard(
                title: n.title,
                summary: n.displaySummary,
                date: DateFormatter.dateOnly(n.publishDate),
                category: n.category,
                pinned: n.pinned,
                onTap: () => context.push('/notices/${n.id}'),
              ))
          .toList(),
    );
  }
}
