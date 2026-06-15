import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services.dart';
import '../models.dart';

class NoticeDetailPage extends StatefulWidget {
  const NoticeDetailPage({super.key});
  @override
  State<NoticeDetailPage> createState() => _NoticeDetailPageState();
}

class _NoticeDetailPageState extends State<NoticeDetailPage> {
  late Future<Notice?> _future;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final id = ModalRoute.of(context)?.settings.arguments as String? ?? '1';
    _future = NoticeService.getById(id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('公告详情')),
      body: FutureBuilder<Notice?>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primaryDark));
          }
          final n = snapshot.data;
          if (n == null) {
            return const Center(child: Text('公告不存在', style: TextStyle(color: AppColors.textHint)));
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(n.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.text)),
              const SizedBox(height: AppSpacing.md),
              Row(children: [
                Container(width: 32, height: 32, decoration: BoxDecoration(color: AppColors.primary.withAlpha(25), borderRadius: BorderRadius.circular(AppRadius.md)), child: const Icon(Icons.person, size: 16, color: AppColors.primaryDark)),
                const SizedBox(width: 8),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(n.author, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.text)),
                  Text(n.date, style: const TextStyle(fontSize: 11, color: AppColors.textHint)),
                ]),
              ]),
              const SizedBox(height: AppSpacing.lg),
              Container(height: 1, color: AppColors.border),
              const SizedBox(height: AppSpacing.lg),
              Text(n.content, style: const TextStyle(fontSize: 15, color: AppColors.text, height: 1.6)),
              const SizedBox(height: AppSpacing.xxl),
            ]),
          );
        },
      ),
    );
  }
}