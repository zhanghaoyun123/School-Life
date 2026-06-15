import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../components/glass_card.dart';
import '../components/status_chip.dart';
import '../components/empty_state.dart';
import '../services.dart';
import '../models.dart';

class LostFoundListPage extends StatefulWidget {
  const LostFoundListPage({super.key});
  @override
  State<LostFoundListPage> createState() => _LostFoundListPageState();
}

class _LostFoundListPageState extends State<LostFoundListPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late Future<List<LostFoundItem>> _future;
  String _filter = '全部';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      final tabs = ['全部', '失物', '招领'];
      setState(() => _filter = tabs[_tabController.index]);
    });
    _future = LostFoundService.getList();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  ChipType _chipType(String type) => type == '失物' ? ChipType.warning : ChipType.success;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('失物招领'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 4),
            decoration: BoxDecoration(color: Colors.white.withAlpha(64), borderRadius: BorderRadius.circular(AppRadius.md)),
            child: TabBar(
              controller: _tabController,
              indicatorSize: TabBarIndicatorSize.tab,
              indicator: BoxDecoration(color: AppColors.primary.withAlpha(38), borderRadius: BorderRadius.circular(AppRadius.md)),
              dividerColor: Colors.transparent,
              labelColor: AppColors.primaryDark,
              unselectedLabelColor: AppColors.textHint,
              labelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              tabs: const [Tab(text: '全部'), Tab(text: '失物'), Tab(text: '招领')],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/lost-found-form'),
        backgroundColor: AppColors.primary, foregroundColor: AppColors.white,
        icon: const Icon(Icons.add), label: const Text('发布信息'),
      ),
      body: FutureBuilder<List<LostFoundItem>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primaryDark));
          }
          var items = snapshot.data ?? [];
          if (_filter != '全部') items = items.where((i) => i.type == _filter).toList();
          if (items.isEmpty) {
            return const EmptyState(icon: Icons.search_outlined, title: '暂无信息', subtitle: '还没有发布失物招领信息～');
          }
          return ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: items.length,
            itemBuilder: (context, i) {
              final item = items[i];
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: GlassCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  onTap: () => Navigator.pushNamed(context, '/lost-found-detail', arguments: item.id),
                  child: Row(children: [
                    Container(width: 44, height: 44, decoration: BoxDecoration(color: AppColors.secondary.withAlpha(25), borderRadius: BorderRadius.circular(AppRadius.md)), child: const Icon(Icons.inventory_2_outlined, size: 22, color: AppColors.secondary)),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Text(item.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.text)),
                        const SizedBox(width: 8),
                        StatusChip(label: item.type, type: _chipType(item.type)),
                      ]),
                      const SizedBox(height: 4),
                      Text(item.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                      const SizedBox(height: 4),
                      Row(children: [
                        const Icon(Icons.location_on_outlined, size: 12, color: AppColors.textHint),
                        const SizedBox(width: 2),
                        Text(item.location, style: const TextStyle(fontSize: 11, color: AppColors.textHint)),
                        const SizedBox(width: 12),
                        const Icon(Icons.access_time, size: 12, color: AppColors.textHint),
                        const SizedBox(width: 2),
                        Text(item.date, style: const TextStyle(fontSize: 11, color: AppColors.textHint)),
                      ]),
                    ])),
                    const Icon(Icons.chevron_right, size: 18, color: AppColors.textHint),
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