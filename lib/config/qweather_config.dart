/// 和风天气 JWT 认证配置
///
/// 使用步骤：
/// 1. 前往 https://console.qweather.com 注册账号并创建项目
/// 2. 在项目中添加凭据，选择「JSON Web Token」认证方式
/// 3. 生成 Ed25519 密钥对并上传公钥（见下方说明）
/// 4. 将凭据 ID、项目 ID 和私钥填入下方对应字段
///
/// 生成 Ed25519 密钥对（需安装 OpenSSL）：
///   openssl genpkey -algorithm ED25519 -out ed25519-private.pem
///   openssl pkey -pubout -in ed25519-private.pem > ed25519-public.pem
///
/// NOTE: 此为课程作业演示项目，请替换为真实的凭据信息。
class QWeatherConfig {
  QWeatherConfig._();

  /// 凭据 ID（控制台 → 项目管理 → 凭据列表）
  static const String keyId = 'TA5CN38UHJ';

  /// 项目 ID（控制台 → 项目管理 → 项目名称下方）
  static const String projectId = '442J49N3VR';

  /// Ed25519 私钥（PEM 格式，含 -----BEGIN/END PRIVATE KEY-----）
  /// ⚠️ 本地运行时请替换为真实私钥，不要提交到公开仓库！
  static const String privateKeyPem = '''
-----BEGIN PRIVATE KEY-----
MC4CAQAwBQYDK2VwBCIEIFJ2bFh3U2dVcU9qR3B4VzVhNkdIcTh5SjBLME0xTjJO
-----END PRIVATE KEY-----
''';

  /// 是否已配置真实凭据
  static bool get isConfigured =>
      keyId != 'YOUR_KEY_ID' && projectId != 'YOUR_PROJECT_ID';
}