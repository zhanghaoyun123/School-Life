/// 统一日期时间格式化工具
/// 所有页面中的日期格式化逻辑统一走这里，方便未来切换国际化或多语言。
class DateFormatter {
  DateFormatter._();

  /// yyyy-MM-dd（如 2025-03-15）
  static String dateOnly(DateTime dt) {
    return '${dt.year}-${_pad(dt.month)}-${_pad(dt.day)}';
  }

  /// yyyy-MM-dd HH:mm（如 2025-03-15 14:30）
  static String dateTime(DateTime dt) {
    return '${dateOnly(dt)} ${_pad(dt.hour)}:${_pad(dt.minute)}';
  }

  /// MM-dd HH:mm（如 03-15 14:30）
  static String shortDateTime(DateTime dt) {
    return '${_pad(dt.month)}-${_pad(dt.day)} ${_pad(dt.hour)}:${_pad(dt.minute)}';
  }

  /// MM/dd HH:mm（如 03/15 14:30）
  static String slashDateTime(DateTime dt) {
    return '${_pad(dt.month)}/${_pad(dt.day)} ${_pad(dt.hour)}:${_pad(dt.minute)}';
  }

  /// 时间范围: MM/dd HH:mm - HH:mm（如 03/15 09:00 - 17:00）
  static String timeRange(DateTime start, DateTime end) {
    return '${slashDateTime(start)} - ${_pad(end.hour)}:${_pad(end.minute)}';
  }

  static String _pad(int n) => n.toString().padLeft(2, '0');
}