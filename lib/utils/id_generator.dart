/// 统一 ID 生成器
/// 所有业务对象创建时走这里生成 ID，方便未来切换 UUID 等方案。
class IdGenerator {
  IdGenerator._();

  /// 基于时间戳的简易 ID（毫秒级唯一）
  static String generate() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }
}