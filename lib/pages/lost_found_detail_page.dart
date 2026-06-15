import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../components/glass_card.dart';
import '../components/status_chip.dart';
import '../services.dart';
import '../models.dart';

class LostFoundDetailPage extends StatefulWidget {
  const LostFoundDetailPage({super.key});
  @override
  State<LostFoundDetailPage> createState() => _LostFoundDetailPageState();
}

class _LostFoundDetailPageState extends State<LostFoundDetailPage> {
  late Future<LostFoundItem?> _future;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final id = ModalRoute.of(context)?.settings.arguments as String? ?? '1';
    _future = LostFoundService.getById(id);
  }

  ChipType _chipType(String type) => type == '失物' ? ChipType.warning : ChipType.success;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('失物详情')),
      body: FutureBuilder<LostFoundItem?>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primaryDark));
          }
          final item = snapshot.data;
          if (item == null) return const Center(child: Text('信息不存在', style: TextStyle(color: AppColors.textHint)));
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(width: 56, height: 56, decoration: BoxDecoration(color: AppColors.secondary.withAlpha(25), borderRadius: BorderRadius.circular(AppRadius.lg)), child: const Icon(Icons.inventory_2_outlined, size: 28, color: AppColors.secondary)),
                const SizedBox(width: 14),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(item.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.text)),
                  const SizedBox(height: 4),
                  StatusChip(label: item.type, type: _chipType(item.type)),
                ])),
              ]),
              const SizedBox(height: AppSpacing.lg),
              GlassCard(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(children: [
                  _row(Icons.location_on_outlined, '地点', item.location),
                  _row(Icons.access_time, '时间', item.date),
                  _row(Icons.contact_phone_outlined, '联系方式', item.contact),
                  _row(Icons.info_outline, '状态', item.status),
                ]),
              ),
              const SizedBox(height: AppSpacing.md),
              const Text('详细描述', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.text)),
              const SizedBox(height: AppSpacing.sm),
              Text(item.description, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.5)),
            ]),
          );
        },
      ),
    );
  }

  Widget _row(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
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