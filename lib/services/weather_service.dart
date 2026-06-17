// 业务层 Service：WeatherService
// 内部走 WeatherRepository，UI 层不感知具体实现（HTTP / Mock）
import '../repositories/weather_repository.dart';

class WeatherService {
  final WeatherRepository _repo;

  WeatherService({required WeatherRepository repository}) : _repo = repository;

  /// 拉取实时天气，失败时 Repository 内部 Mock 降级
  Future<WeatherInfo> getCurrentWeather(String cityId) {
    return _repo.getCurrentWeather(cityId);
  }
}
