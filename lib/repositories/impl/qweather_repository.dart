/// 和风天气 API v7 实现：WeatherRepository
/// 使用 JWT（Ed25519）认证方式，替代 wttr.in
import 'package:dio/dio.dart';

import '../../config/qweather_config.dart';
import '../../services/qweather_jwt_service.dart';
import '../weather_repository.dart';

class QWeatherRepository implements WeatherRepository {
  /// 和风天气免费开发 API 地址
  static const String _baseUrl = 'https://devapi.qweather.com/v7/weather';

  final Dio _dio;
  final QWeatherJwtService _jwtService;

  QWeatherRepository({Dio? dio, QWeatherJwtService? jwtService})
      : _dio = dio ??
            Dio(BaseOptions(
              connectTimeout: const Duration(seconds: 8),
              receiveTimeout: const Duration(seconds: 8),
            )),
        _jwtService = jwtService ?? QWeatherJwtService();

  /// 和风天气 icon 码 → 中文描述
  static const Map<String, String> _iconTextMap = {
    '100': '晴', '101': '多云', '102': '少云', '103': '晴间多云',
    '104': '阴', '150': '晴', '151': '多云', '152': '少云',
    '153': '晴间多云', '154': '阴',
    '300': '阵雨', '301': '强阵雨', '302': '雷阵雨', '303': '强雷阵雨',
    '304': '雷阵雨伴有冰雹', '305': '小雨', '306': '中雨', '307': '大雨',
    '308': '极端降雨', '309': '毛毛雨', '310': '暴雨', '311': '大暴雨',
    '312': '特大暴雨', '313': '冻雨', '314': '小到中雨', '315': '中到大雨',
    '316': '大到暴雨', '317': '暴雨到大暴雨', '318': '大暴雨到特大暴雨',
    '350': '阵雨', '351': '强阵雨',
    '400': '小雪', '401': '中雪', '402': '大雪', '403': '暴雪',
    '404': '雨夹雪', '405': '雨雪天气', '406': '阵雨夹雪', '407': '阵雪',
    '408': '小到中雪', '409': '中到大雪', '410': '大到暴雪',
    '456': '阵雨夹雪', '457': '阵雪',
    '500': '薄雾', '501': '雾', '502': '霾', '503': '扬沙',
    '504': '浮尘', '507': '沙尘暴', '508': '强沙尘暴',
    '509': '浓雾', '510': '强浓雾', '511': '中度霾', '512': '重度霾',
    '513': '严重霾', '514': '大雾', '515': '特强浓雾',
    '900': '热', '901': '冷', '999': '未知',
  };

  /// 郑州 LocationID
  static const String _zhengzhouId = '101180101';

  @override
  Future<WeatherInfo> getCurrentWeather(String cityId) async {
    try {
      final token = _jwtService.getOrCreateToken();
      final resp = await _dio.get(
        '$_baseUrl/now',
        queryParameters: {'location': _zhengzhouId},
        options: Options(headers: {
          'Authorization': 'Bearer $token',
        }),
      );

      if (resp.statusCode == 200 && resp.data is Map) {
        final data = resp.data as Map<String, dynamic>;
        final code = data['code']?.toString();
        if (code != '200') {
          throw Exception('API 返回错误: code=$code');
        }

        final now = data['now'] as Map<String, dynamic>?;
        if (now == null) throw Exception('API 返回格式异常');

        final iconCode = now['icon']?.toString() ?? '999';
        final text = now['text']?.toString() ?? _iconTextMap[iconCode] ?? '未知';
        final temp = now['temp']?.toString() ?? '--';
        final humidity = now['humidity']?.toString();
        final windSpeed = now['windSpeed']?.toString();

        return WeatherInfo(
          city: '郑州',
          temperature: temp,
          description: text,
          iconCode: iconCode,
          humidity: humidity,
          windspeed: windSpeed,
        );
      }
      throw Exception('API 返回格式异常');
    } catch (e) {
      // 网络失败时降级，不抛异常
      return const WeatherInfo(
        city: '郑州',
        temperature: '--',
        description: '加载失败',
        iconCode: '999',
      );
    }
  }
}