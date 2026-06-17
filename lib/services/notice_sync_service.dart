// 校园公告同步服务：从 https://houqin.ztbu.edu.cn/ 抓取公告并合并到本地 Hive
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:html/parser.dart' as html_parser;

import '../models/notice.dart';
import '../repositories/notice_repository.dart';

class NoticeSyncService {
  final Dio _dio;
  static const _baseUrl = 'https://houqin.ztbu.edu.cn';

  NoticeSyncService({Dio? dio})
      : _dio = dio ??
            Dio(BaseOptions(
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 10),
            ));

  /// 从网站抓取公告列表并合并到本地 Hive
  /// 返回本次新增的公告数量
  Future<int> sync(NoticeRepository local) async {
    final webNotices = await _fetchAllNotices();
    int newCount = 0;

    for (final notice in webNotices) {
      final existing = await local.getById(notice.id);
      if (existing == null) {
        await local.save(notice);
        newCount++;
      }
    }
    return newCount;
  }

  /// 抓取"通知公告"列表
  Future<List<Notice>> _fetchAllNotices() async {
    final results = <Notice>[];
    final noticeNotices = await _fetchList('$_baseUrl/26955/', '重要');
    results.addAll(noticeNotices);
    return results;
  }

  /// 抓取单个列表页
  Future<List<Notice>> _fetchList(String url, String category) async {
    try {
      final resp = await _dio.get(url);
      final doc = html_parser.parse(resp.data.toString());
      final notices = <Notice>[];

      // 找到所有链接
      final links = doc.querySelectorAll('a');
      for (final link in links) {
        final href = link.attributes['href'] ?? '';
        if (!href.contains('content-')) continue;

        final title = link.text.trim();
        if (title.isEmpty || title.length < 4) continue;

        // 提取 content ID
        final idMatch = RegExp(r'content-(\d+)').firstMatch(href);
        if (idMatch == null) continue;
        final contentId = idMatch.group(1)!;

        // 从父元素文本中提取日期
        final parent = link.parent;
        String dateStr = '';
        if (parent != null) {
          final dateMatch = RegExp(r'(\d{4}-\d{2}-\d{2})').firstMatch(parent.text);
          dateStr = dateMatch?.group(1) ?? '';
        }

        final publishDate = DateTime.tryParse(dateStr) ?? DateTime.now();
        final fullUrl = href.startsWith('http') ? href : '$_baseUrl$href';

        // 来源 URL 存为 JSON: {"url":"..."}，详情页按需加载
        final contentPlaceholder = jsonEncode({'url': fullUrl, 'loaded': false});

        notices.add(Notice(
          id: 'web-$contentId',
          title: title,
          content: contentPlaceholder,
          category: category == '通知公告' ? '重要' : '普通',
          publisher: '后勤处',
          publishDate: publishDate,
          viewCount: 0,
          pinned: false,
        ));
      }
      return notices;
    } catch (e) {
      return [];
    }
  }

  /// 获取文章详情页的正文内容
  Future<String?> fetchArticleContent(String sourceUrl) async {
    try {
      final resp = await _dio.get(sourceUrl);
      final doc = html_parser.parse(resp.data.toString());
      final body = doc.body;
      if (body == null) return null;

      // 移除 script / style / nav / footer 等无关标签
      body.querySelectorAll('script').forEach((e) => e.remove());
      body.querySelectorAll('style').forEach((e) => e.remove());
      body.querySelectorAll('nav').forEach((e) => e.remove());
      body.querySelectorAll('footer').forEach((e) => e.remove());
      body.querySelectorAll('.footer').forEach((e) => e.remove());

      // 提取正文文本
      final text = body.text
          .replaceAll(RegExp(r'\s*\n\s*'), '\n')
          .replaceAll(RegExp(r'\n{3,}'), '\n\n')
          .trim();

      if (text.isEmpty) return null;

      // 截取合理长度（去除尾部导航等）
      const maxLen = 3000;
      return text.length > maxLen ? text.substring(0, maxLen) : text;
    } catch (e) {
      return null;
    }
  }
}