import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../components/app_button.dart';
import '../components/status_chip.dart';
import '../services.dart';
import '../models.dart';

class ActivityDetailPage extends StatefulWidget {
  const ActivityDetailPage({super.key});
  @override
  State<ActivityDetailPage> createState() => _ActivityDetailPageState();
}

class _ActivityDetailPageState extends State<ActivityDetailPage> {
  late Future<Activity?> _future;
  bool _registered = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final id = ModalRoute.of(context)?.settings.arguments as String? ?? '1';
    _future = ActivityService.getById(id);
  }

  ChipType _chipType(String status) {
    switch (status) {
      case '热招中': return ChipType.warning;
      case '即将开始': return ChipType.primary;
      case '报名中': return ChipType.success;
      default: return ChipType.primary;
    }
  }

  void _showDialog(Activity a) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xl)),
        title: const Text('确认报名', style: TextStyle(color: AppColors.text)),
        content: Text('确认报名「${a.title}」？', style: const TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
          AppButton(label: '确认报名', onPressed: () {
            Navigator.pop(ctx);
            setState(() => _registered = true);
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('报名成功')));
          }, height: 40),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('活动详情')),
      body: FutureBuilder<Activity?>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primaryDark));
          }
          final a = snapshot.data;
          if (a == null) return const Center(child: Text('活动不存在', style: TextStyle(color: AppColors.textHint)));
          return Column(children: [
            Expanded(child: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(height: 200, width: double.infinity, color: AppColors.primary.withAlpha(20), child: const Center(child: Icon(Icons.event, size: 64, color: AppColors.primaryDark))),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [Expanded(child: Text(a.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.text))), StatusChip(label: a.status, type: _chipType(a.status))]),
                  const SizedBox(height: AppSpacing.md),
                  _info(Icons.access_time, a.time),
                  const SizedBox(height: 6),
                  _info(Icons.location_on_outlined, a.location),
                  const SizedBox(height: 6),
                  _info(Icons.people_outline, '${a.currentCount}人已报名 / ${a.maxCount}人限额'),
                  const SizedBox(height: 6),
                  _info(Icons.category_outlined, a.category),
                  const SizedBox(height: AppSpacing.lg),
                  Container(height: 1, color: AppColors.border),
                  const SizedBox(height: AppSpacing.lg),
                  const Text('活动详情', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppColors.text)),
                  const SizedBox(height: AppSpacing.sm),
                  Text(a.description, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.6)),
                  const SizedBox(height: AppSpacing.xxl),
                ]),
              ),
            ]))),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(color: AppColors.surface, border: Border(top: BorderSide(color: AppColors.border))),
              child: SafeArea(
                child: AppButton(
                  label: _registered ? '已报名 (${a.currentCount}/${a.maxCount})' : '立即报名 (${a.currentCount}/${a.maxCount})',
                  onPressed: (_registered || a.isFull) ? null : () => _showDialog(a),
                ),
              ),
            ),
          ]);
        },
      ),
    );
  }

  Widget _info(IconData icon, String text) {
    return Row(children: [
      Icon(icon, size: 16, color: AppColors.primaryDark),
      const SizedBox(width: 8),
      Text(text, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
    ]);
  }
}