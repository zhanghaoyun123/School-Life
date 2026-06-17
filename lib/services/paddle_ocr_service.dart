// OCR 文字识别 Service（Phase 3 降级方案：内部走 ML Kit Text Recognition）
// MethodChannel: com.schoollife.app/ocr
import 'dart:async';

import 'package:flutter/services.dart';

class PaddleOcrService {
  static const MethodChannel _channel = MethodChannel('com.schoollife.app/ocr');

  /// 拍照并识别（当前降级方案不支持，调用会抛出异常）。
  /// 保留接口占位，便于后续切换回 Paddle-Lite 完整方案。
  static Future<String?> recognizeFromCamera() async {
    try {
      final result = await _channel.invokeMethod<String?>('recognizeFromCamera');
      return result;
    } on PlatformException catch (e) {
      throw Exception('OCR 失败: ${e.message}');
    }
  }

  /// 从本地图片路径识别文字（中英文混合，依赖 ML Kit 中文模型）。
  /// 失败抛出 Exception。
  static Future<String> recognizeFromPath(String path) async {
    try {
      final result = await _channel.invokeMethod<String>('recognizeFromPath', {'path': path});
      return result ?? '';
    } on PlatformException catch (e) {
      throw Exception('OCR 失败: ${e.message}');
    }
  }
}
