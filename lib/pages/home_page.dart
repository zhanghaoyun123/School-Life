import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../components/glass_card.dart';
import '../components/service_card.dart';
import '../services.dart';
import '../models.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<WeatherInfo> _weatherFuture;
  late Future<List<Notice>> _noticesFuture;

  @override
  void initState() {
    super.initState();
    _weatherFuture = WeatherService.getCurrent();
    _noticesFuture = NoticeService.getList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _buildHeader(),
            const SizedBox(height: AppSpacing.md),
            _buildWeatherCard(),
            const SizedBox(height: AppSpacing.md),
            _buildNoticeCard(context),
            const SizedBox(height: AppSpacing.lg),
            _buildSectionTitle('常用服务'),
            const SizedBox(height: AppSpacing.sm),
            _buildServiceGrid(context),
            const SizedBox(height: AppSpacing.xxl),
          ]),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('校园生活服务', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.text)),
        Icon(Icons.notifications_outlined, color: AppColors.textSecondary),
      ]),
    );
  }

  Widget _buildWeatherCard() {
    return FutureBuilder<WeatherInfo>(
      future: _weatherFuture,
      builder: (context, snapshot) {
        final w = snapshot.data;
        return GlassCard(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(children: [
            Container(
              width: 52, height: 52,
              decoration: BoxDecoration(color: AppColors.warning.withAlpha(25), borderRadius: BorderRadius.circular(AppRadius.lg)),
              child: const Icon(Icons.wb_sunny, size: 28, color: Color(0xFF8F7F5B)),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  w != null ? '${w.condition}  ${w.temperature}°C' : '加载中...',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.text),
                ),
                const SizedBox(height: 2),
                Text(
                  w != null ? '${w.city} · ${w.weekday}' : '',
                  style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                ),
              ]),
            ),
          ]),
        );
      },
    );
  }

  Widget _buildNoticeCard(BuildContext context) {
    return FutureBuilder<List<Notice>>(
      future: _noticesFuture,
      builder: (context, snapshot) {
        final latest = snapshot.hasData && snapshot.data!.isNotEmpty ? snapshot.data!.first : null;
        return GlassCard(
          onTap: () => Navigator.pushNamed(context, '/notices'),
          child: Row(children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(color: AppColors.secondary.withAlpha(25), borderRadius: BorderRadius.circular(AppRadius.md)),
              child: const Icon(Icons.campaign_outlined, size: 20, color: AppColors.secondary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('校园公告', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.text)),
                const SizedBox(height: 2),
                Text(
                  latest?.title ?? '暂无公告',
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ]),
            ),
            const Text('更多 →', style: TextStyle(fontSize: 12, color: AppColors.primaryDark)),
          ]),
        );
      },
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.text));
  }

  Widget _buildServiceGrid(BuildContext context) {
    final entries = ServiceEntryService.getEntries();
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: entries.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3, mainAxisSpacing: AppSpacing.sm, crossAxisSpacing: AppSpacing.sm, childAspectRatio: 0.9,
      ),
      itemBuilder: (context, index) {
        final e = entries[index];
        return ServiceCard(icon: Icons.campaign_outlined, label: e.label, onTap: () => Navigator.pushNamed(context, e.route));
      },
    );
  }
}