// 天气详情页
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import '../components/app_scaffold.dart';
import '../providers/service_providers.dart';
import '../repositories/weather_repository.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_radius.dart';
import '../theme/app_typography.dart';

class WeatherDetailPage extends ConsumerStatefulWidget {
  const WeatherDetailPage({super.key});

  @override
  ConsumerState<WeatherDetailPage> createState() => _WeatherDetailPageState();
}

class _WeatherDetailPageState extends ConsumerState<WeatherDetailPage> {
  WeatherInfo? _weather;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadWeather();
  }

  Future<void> _loadWeather() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final w = await ref.read(weatherServiceProvider).getCurrentWeather('Zhengzhou');
      if (!mounted) return;
      setState(() {
        _weather = w;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '加载失败: $e';
        _loading = false;
      });
    }
  }

  Future<void> _requestLocation() async {
    final status = await Permission.location.request();
    if (!mounted) return;
    if (status.isGranted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('定位权限已获取'),
          backgroundColor: AppColors.success,
        ),
      );
    } else if (status.isPermanentlyDenied) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('请在系统设置中开启定位权限'),
          backgroundColor: AppColors.warning,
        ),
      );
      openAppSettings();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: '天气详情',
      actions: [
        IconButton(
          icon: const Icon(Icons.my_location),
          onPressed: _requestLocation,
          tooltip: '申请定位权限',
        ),
      ],
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null || _weather == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 64, color: AppColors.textHint),
            const SizedBox(height: AppSpacing.md),
            Text('天气加载失败', style: AppTypography.h3),
            const SizedBox(height: AppSpacing.sm),
            Text(_error ?? '未知错误', style: AppTypography.body, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.lg),
            ElevatedButton.icon(
              onPressed: _loadWeather,
              icon: const Icon(Icons.refresh),
              label: const Text('重试'),
            ),
          ],
        ),
      );
    }

    final w = _weather!;
    return RefreshIndicator(
      onRefresh: _loadWeather,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            // 主天气卡片
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.xl),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryLight],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(AppRadius.xl),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Icon(w.weatherIcon, size: 72, color: Colors.white),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    '${w.temperature}°C',
                    style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w700, color: Colors.white),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(w.description, style: const TextStyle(fontSize: 20, color: Colors.white)),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    w.city,
                    style: AppTypography.body.copyWith(color: Colors.white.withOpacity(0.8)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // 详情网格
            Row(
              children: [
                _infoTile(icon: Icons.water_drop, label: '湿度', value: w.humidity != null ? '${w.humidity}%' : '--'),
                const SizedBox(width: AppSpacing.md),
                _infoTile(icon: Icons.air, label: '风速', value: w.windspeed != null ? '${w.windspeed} km/h' : '--'),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                _infoTile(icon: Icons.visibility, label: '空气质量', value: w.airQuality ?? '暂无数据'),
                const SizedBox(width: AppSpacing.md),
                _infoTile(icon: Icons.update, label: '更新时间', value: '实时'),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),

            // 定位权限提示
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.06),
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.primary.withOpacity(0.12)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(Icons.info_outline, size: 18, color: AppColors.primary),
                      const SizedBox(width: AppSpacing.sm),
                      Text('自动定位', style: AppTypography.body.copyWith(fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    '开启定位权限后，可自动获取您所在城市的天气信息。当前默认显示郑州天气。',
                    style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _requestLocation,
                      icon: const Icon(Icons.my_location, size: 18),
                      label: const Text('申请定位权限'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoTile({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          boxShadow: [
            BoxShadow(color: AppColors.primary.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 2)),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, size: 28, color: AppColors.primary),
            const SizedBox(height: AppSpacing.sm),
            Text(value, style: AppTypography.body.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text(label, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}