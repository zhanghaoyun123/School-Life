// HTTP 实现：WeatherRepository
// 使用 wttr.in 免费 API，无需注册/API Key
import 'package:dio/dio.dart';

import '../weather_repository.dart';

class HttpWeatherRepository implements WeatherRepository {
  static const String _baseUrl = 'https://wttr.in';

  final Dio _dio;

  HttpWeatherRepository({Dio? dio})
      : _dio = dio ??
            Dio(BaseOptions(
              connectTimeout: const Duration(seconds: 8),
              receiveTimeout: const Duration(seconds: 8),
            ));

  /// 天气码 → 中文描述映射（wttr.in 天气码）
  static const Map<int, String> _weatherCodeMap = {
    113: '晴', 116: '晴间多云', 119: '多云', 122: '阴',
    143: '雾', 176: '小雨', 179: '小雪', 182: '雨夹雪',
    185: '冻雨', 200: '雷阵雨', 227: '暴风雪', 230: '暴雪',
    248: '大雾', 260: '冻雾', 263: '毛毛雨', 266: '冻毛毛雨',
    281: '冻雨', 284: '冰雹', 293: '零星小雨', 296: '小雨',
    299: '中雨', 302: '大雨', 305: '暴雨', 308: '特大暴雨',
    311: '冻雨', 314: '小冰雹', 317: '冰雹', 320: '小雪',
    323: '中雪', 326: '大雪', 329: '暴雪', 332: '大雪',
    335: '暴雪', 338: '大雪', 350: '冰雹', 353: '阵雨',
    356: '中雨', 359: '大雨', 362: '雨夹雪', 365: '雨夹雪',
    368: '小雪', 371: '大雪', 374: '冰雹', 377: '冰雹',
    386: '雷阵雨', 389: '雷暴', 392: '雷暴雪', 395: '大雪',
  };

  @override
  Future<WeatherInfo> getCurrentWeather(String cityId) async {
    try {
      final resp = await _dio.get(
        '$_baseUrl/$cityId',
        queryParameters: {'format': 'j1'},
      );
      if (resp.statusCode == 200 && resp.data is Map) {
        final data = resp.data as Map<String, dynamic>;
        final current = data['current_condition'];
        if (current is List && current.isNotEmpty) {
          final now = current[0] as Map<String, dynamic>;
          final descList = now['weatherDesc'] as List?;
          final desc = (descList != null && descList.isNotEmpty)
              ? (descList[0] as Map)['value']?.toString() ?? '未知'
              : '未知';
          final codeStr = now['weatherCode']?.toString() ?? '113';
          final code = int.tryParse(codeStr) ?? 113;
          final cnDesc = _weatherCodeMap[code] ?? desc;
          final temp = now['temp_C']?.toString() ?? '--';
          final humidity = now['humidity']?.toString();
          final windspeed = now['windspeedKmph']?.toString();

          return WeatherInfo(
            city: '郑州',
            temperature: temp,
            description: cnDesc,
            iconCode: codeStr,
            humidity: humidity,
            windspeed: windspeed,
          );
        }
      }
      throw Exception('API 返回格式异常');
    } catch (e) {
      // 网络失败时降级 Mock，不抛异常
      return const WeatherInfo(
        city: '郑州',
        temperature: '--',
        description: '加载失败',
        iconCode: '113',
      );
    }
  }
}