// 业务 Service Provider
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'repository_providers.dart';
import '../services/auth_service.dart';
import '../services/weather_service.dart';

/// AuthService Provider（仅业务层包装，不影响其他模块）
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(
    authRepository: ref.read(authRepositoryProvider),
    userRepository: ref.read(userRepositoryProvider),
  );
});

/// WeatherService Provider
final weatherServiceProvider = Provider<WeatherService>((ref) {
  return WeatherService(
    repository: ref.read(weatherRepositoryProvider),
  );
});
