/// 和风天气 JWT 签名服务
/// 使用 Ed25519 算法签名，生成 Authorization: Bearer token
import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';

import '../config/qweather_config.dart';

class QWeatherJwtService {
  static final QWeatherJwtService _instance = QWeatherJwtService._();
  factory QWeatherJwtService() => _instance;
  QWeatherJwtService._();

  String? _cachedToken;
  int _expiresAt = 0;

  /// 生成或获取缓存的 JWT Token
  /// Token 有效期 15 分钟，过期前 5 分钟自动刷新
  String getOrCreateToken() {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    if (_cachedToken != null && now < _expiresAt - 300) {
      return _cachedToken!;
    }

    final iat = now - 30; // 签发时间提前 30 秒防时间偏差
    final exp = iat + 900; // 有效期 15 分钟

    final jwt = JWT(
      {
        'sub': QWeatherConfig.projectId,
        'iat': iat,
        'exp': exp,
      },
      header: {
        'alg': 'EdDSA',
        'kid': QWeatherConfig.keyId,
      },
    );

    final privateKey = EdDSAPrivateKey.fromPEM(QWeatherConfig.privateKeyPem);

    final token = jwt.sign(
      privateKey,
      algorithm: JWTAlgorithm.EdDSA,
    );

    _cachedToken = token;
    _expiresAt = exp;
    return token;
  }
}