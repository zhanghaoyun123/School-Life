import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../components/glass_card.dart';
import '../components/status_chip.dart';
import '../components/empty_state.dart';
import '../services.dart';
import '../models.dart';

class RepairListPage extends StatefulWidget {
  const RepairListPage({super.key});
  @override
  State<RepairListPage> createState() => _RepairListPageState();
}

class _RepairListPageState extends State<RepairListPage> {
  late Future<List<RepairOrder>> _future;

  @override
  void initState() {
    super.initState();
    _future = RepairService.getList();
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
      appBar: AppBar(title: const Text('我的报修')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/repair-form'),
        backgroundColor: AppColors.primary, foregroundColor: AppColors.white,
        icon: const Icon(Icons.add), label: const Text('新建报修'),
      ),
      body: FutureBuilder<List<RepairOrder>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primaryDark));
          }
          final repairs = snapshot.data ?? [];
          if (repairs.isEmpty) {
            return const EmptyState(icon: Icons.build_outlined, title: '暂无报修记录', subtitle: '还没有提交过报修哦～');
          }
          return ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: repairs.length,
            itemBuilder: (context, i) {
              final r = repairs[i];
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: GlassCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  onTap: () => Navigator.pushNamed(context, '/repair-detail', arguments: r.id),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Container(width: 36, height: 36, decoration: BoxDecoration(color: AppColors.primary.withAlpha(25), borderRadius: BorderRadius.circular(AppRadius.md)), child: const Icon(Icons.build_outlined, size: 18, color: AppColors.primaryDark)),
                      const SizedBox(width: 10),
                      Text(r.type, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.text)),
                      const Spacer(),
                      StatusChip(label: r.status, type: _chipType(r.status)),
                    ]),
                    const SizedBox(height: 6),
                    Text(r.location, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                    const SizedBox(height: 4),
                    Text(r.description, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: AppColors.textHint)),
                    const SizedBox(height: 4),
                    Align(alignment: Alignment.centerRight, child: Text(r.date, style: const TextStyle(fontSize: 11, color: AppColors.textHint))),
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