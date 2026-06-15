import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../components/glass_card.dart';
import '../components/empty_state.dart';
import '../services.dart';
import '../models.dart';

class NoticeListPage extends StatefulWidget {
  const NoticeListPage({super.key});
  @override
  State<NoticeListPage> createState() => _NoticeListPageState();
}

class _NoticeListPageState extends State<NoticeListPage> {
  late Future<List<Notice>> _future;

  @override
  void initState() {
    super.initState();
    _future = NoticeService.getList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('校园公告')),
      body: FutureBuilder<List<Notice>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primaryDark));
          }
          final notices = snapshot.data ?? [];
          if (notices.isEmpty) {
            return const EmptyState(icon: Icons.campaign_outlined, title: '暂无公告', subtitle: '还没有发布任何公告哦～');
          }
          return ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: notices.length,
            itemBuilder: (context, i) {
              final n = notices[i];
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: GlassCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  onTap: () => Navigator.pushNamed(context, '/notice-detail', arguments: n.id),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(n.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.text)),
                    const SizedBox(height: 4),
                    Text(n.summary, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                    const SizedBox(height: 8),
                    Row(children: [
                      const Icon(Icons.person_outline, size: 14, color: AppColors.textHint),
                      const SizedBox(width: 4),
                      Text(n.author, style: const TextStyle(fontSize: 11, color: AppColors.textHint)),
                      const Spacer(),
                      const Icon(Icons.access_time, size: 14, color: AppColors.textHint),
                      const SizedBox(width: 4),
                      Text(n.date, style: const TextStyle(fontSize: 11, color: AppColors.textHint)),
                    ]),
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