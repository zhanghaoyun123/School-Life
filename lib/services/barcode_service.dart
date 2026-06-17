// 条形码扫描 Service
// 通过 MethodChannel 调用原生 BarcodeScanActivity，结果通过 onResult 异步回传
import 'dart:async';

import 'package:flutter/services.dart';

class BarcodeService {
  static const MethodChannel _channel = MethodChannel('com.schoollife.app/barcode');

  /// 启动原生扫码页，识别到任意条形码/二维码后自动关闭并返回内容。
  /// 失败抛出 Exception（权限被拒、相机错误、未识别等）。
  static Future<String?> scan() async {
    final completer = Completer<String?>();
    // 注册一次性回调 handler（每次调用前重置，避免多次回调干扰）
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onResult') {
        final value = call.arguments;
        if (value is String) {
          if (!completer.isCompleted) completer.complete(value);
        } else {
          if (!completer.isCompleted) completer.complete(null);
        }
      }
      return null;
    });

    try {
      await _channel.invokeMethod('scan');
    } on PlatformException catch (e) {
      if (!completer.isCompleted) completer.completeError(Exception('扫码失败: ${e.message}'));
    } on MissingPluginException catch (e) {
      if (!completer.isCompleted) completer.completeError(Exception('扫码插件未注册: ${e.message}'));
    }

    return completer.future;
  }
}
