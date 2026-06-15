import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../components/glass_card.dart';
import '../components/status_chip.dart';
import '../components/empty_state.dart';
import '../services.dart';
import '../models.dart';

class ActivityListPage extends StatefulWidget {
  const ActivityListPage({super.key});
  @override
  State<ActivityListPage> createState() => _ActivityListPageState();
}

class _ActivityListPageState extends State<ActivityListPage> {
  late Future<List<Activity>> _future;

  @override
  void initState() {
    super.initState();
    _future = ActivityService.getList();
  }

  ChipType _chipType(String status) {
    switch (status) {
      case '热招中': return ChipType.warning;
      case '即将开始': return ChipType.primary;
      case '报名中': return ChipType.success;
      default: return ChipType.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('校园活动')),
      body: FutureBuilder<List<Activity>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primaryDark));
          }
          final acts = snapshot.data ?? [];
          if (acts.isEmpty) {
            return const EmptyState(icon: Icons.event_busy, title: '暂无活动', subtitle: '敬请期待更多精彩活动');
          }
          return ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: acts.length,
            itemBuilder: (context, i) {
              final a = acts[i];
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: GlassCard(
                  padding: EdgeInsets.zero,
                  onTap: () => Navigator.pushNamed(context, '/activity-detail', arguments: a.id),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Container(
                      height: 140,
                      decoration: BoxDecoration(color: AppColors.primary.withAlpha(20), borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.xl))),
                      child: const Center(child: Icon(Icons.event, size: 48, color: AppColors.primaryDark)),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(a.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppColors.text)),
                        const SizedBox(height: 6),
                        Row(children: [
                          const Icon(Icons.access_time, size: 14, color: AppColors.textHint),
                          const SizedBox(width: 4),
                          Expanded(child: Text(a.time.split(' - ').first, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary))),
                          const SizedBox(width: 12),
                          const Icon(Icons.location_on_outlined, size: 14, color: AppColors.textHint),
                          const SizedBox(width: 4),
                          Text(a.location, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                        ]),
                        const SizedBox(height: 8),
                        Row(children: [
                          const Icon(Icons.people_outline, size: 14, color: AppColors.textHint),
                          const SizedBox(width: 4),
                          Text('${a.currentCount}人已报名', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                          const Spacer(),
                          StatusChip(label: a.status, type: _chipType(a.status)),
                        ]),
                      ]),
                    ),
                  ]),
                ),
              );
            },
          );
        },
      ),
    );
  }
}