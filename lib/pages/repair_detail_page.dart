import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../components/glass_card.dart';
import '../components/status_chip.dart';
import '../services.dart';
import '../models.dart';

class RepairDetailPage extends StatefulWidget {
  const RepairDetailPage({super.key});
  @override
  State<RepairDetailPage> createState() => _RepairDetailPageState();
}

class _RepairDetailPageState extends State<RepairDetailPage> {
  late Future<RepairOrder?> _future;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final id = ModalRoute.of(context)?.settings.arguments as String? ?? '1';
    _future = RepairService.getById(id);
  }

  ChipType _chipType(String status) {
    switch (status) {
      case '处理中': return ChipType.primary;
      case '已完成': return ChipType.success;
      case '待处理': return ChipType.warning;
      default: return ChipType.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('报修详情')),
      body: FutureBuilder<RepairOrder?>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primaryDark));
          }
          final r = snapshot.data;
          if (r == null) return const Center(child: Text('报修记录不存在', style: TextStyle(color: AppColors.textHint)));
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text('${r.type} — 报修详情', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.text))),
                StatusChip(label: r.status, type: _chipType(r.status)),
              ]),
              const SizedBox(height: AppSpacing.lg),
              _infoRow(Icons.location_on_outlined, '报修地点', r.location),
              const SizedBox(height: AppSpacing.sm),
              _infoRow(Icons.access_time, '提交时间', r.date),
              const SizedBox(height: AppSpacing.sm),
              _infoRow(Icons.build_outlined, '报修类型', r.type),
              const SizedBox(height: AppSpacing.lg),
              Container(height: 1, color: AppColors.border),
              const SizedBox(height: AppSpacing.lg),
              const Text('问题描述', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.text)),
              const SizedBox(height: AppSpacing.sm),
              Text(r.description, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.5)),
              const SizedBox(height: AppSpacing.xxl),
            ]),
          );
        },
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 12),
      child: Row(children: [
        Icon(icon, size: 18, color: AppColors.primaryDark),
        const SizedBox(width: 10),
        Text(label, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
        const Spacer(),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.text)),
      ]),
    );
  }
}