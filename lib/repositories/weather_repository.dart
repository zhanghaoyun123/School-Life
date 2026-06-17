// 天气仓库抽象接口
// 默认实现：HttpWeatherRepository（wttr.in 免费 API），失败 Mock 降级
import 'package:flutter/material.dart';

class WeatherInfo {
  final String city;
  final String temperature; // 单位 °C
  final String description; // 晴 / 多云
  final String iconCode;
  final String? airQuality;
  final String? humidity;   // 湿度 %
  final String? windspeed;  // 风速 km/h

  const WeatherInfo({
    required this.city,
    required this.temperature,
    required this.description,
    required this.iconCode,
    this.airQuality,
    this.humidity,
    this.windspeed,
  });

  /// 根据天气码返回对应的 Material Icon（和风天气 icon 码）
  IconData get weatherIcon {
    final code = int.tryParse(iconCode) ?? 100;
    if (code == 100 || code == 150) return Icons.wb_sunny; // 晴
    if (code == 101 || code == 151) return Icons.cloud;     // 多云
    if (code == 102 || code == 152) return Icons.wb_cloudy; // 少云
    if (code == 103 || code == 153) return Icons.wb_cloudy; // 晴间多云
    if (code == 104 || code == 154) return Icons.cloud;     // 阴
    if (code >= 300 && code < 400) return Icons.water_drop; // 雨
    if (code >= 400 && code < 500) return Icons.ac_unit;    // 雪
    if (code >= 500 && code < 600) return Icons.foggy;      // 雾/霾
    if (code == 900) return Icons.whatshot;                  // 热
    if (code == 901) return Icons.ac_unit;                   // 冷
    return Icons.wb_sunny;
  }

  /// 右侧额外信息文本（湿度 + 风速）
  String? get extraInfo {
    final parts = <String>[];
    if (humidity != null) parts.add('湿度 $humidity%');
    if (windspeed != null) parts.add('风速 $windspeed km/h');
    return parts.isEmpty ? null : parts.join('  ');
  }
}

abstract class WeatherRepository {
  /// 获取实时天气
  /// [cityId] 城市名（如 Zhengzhou）或城市 ID
  /// 实现内部：网络失败时降级 Mock，不抛异常
  Future<WeatherInfo> getCurrentWeather(String cityId);
}