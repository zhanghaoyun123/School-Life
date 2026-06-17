// OCR / 扫码 状态管理
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/asset_parser.dart';
import '../services/barcode_service.dart';
import '../services/paddle_ocr_service.dart';

/// 扫码/OCR 业务状态
class OcrState {
  final String? lastBarcode;
  final String? lastText;
  final bool loading;
  final String? error;

  const OcrState({
    this.lastBarcode,
    this.lastText,
    this.loading = false,
    this.error,
  });

  OcrState copyWith({
    String? lastBarcode,
    String? lastText,
    bool? loading,
    Object? error = _sentinel,
  }) {
    return OcrState(
      lastBarcode: lastBarcode ?? this.lastBarcode,
      lastText: lastText ?? this.lastText,
      loading: loading ?? this.loading,
      // 用哨兵区分"未传参"和"显式置空"
      error: identical(error, _sentinel) ? this.error : error as String?,
    );
  }
}

const Object _sentinel = Object();

final ocrProvider = StateNotifierProvider<OcrNotifier, OcrState>((ref) {
  return OcrNotifier();
});

class OcrNotifier extends StateNotifier<OcrState> {
  OcrNotifier() : super(const OcrState());

  /// 启动原生扫码。返回扫码内容（成功）或 null（失败/取消）。
  Future<String?> scan() async {
    state = state.copyWith(loading: true, error: null);
    try {
      final value = await BarcodeService.scan();
      state = state.copyWith(lastBarcode: value, loading: false);
      return value;
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
      return null;
    }
  }

  /// 从图片路径识别文字。返回识别到的文字（成功）或 null（失败）。
  Future<String?> recognizeFromPath(String path) async {
    state = state.copyWith(loading: true, error: null);
    try {
      final value = await PaddleOcrService.recognizeFromPath(path);
      state = state.copyWith(lastText: value, loading: false);
      return value;
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
      return null;
    }
  }

  /// 高层封装：通过 OCR 识别资产名（取首行非空）。
  Future<String?> ocrAssetName(String path) async {
    state = state.copyWith(loading: true, error: null);
    try {
      final value = await AssetParser.ocrAssetName(path);
      state = state.copyWith(lastText: value, loading: false);
      return value;
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
      return null;
    }
  }

  /// 通过扫码获取资产编号。
  Future<String?> scanAssetCode() async {
    return await scan();
  }

  /// 清除错误信息
  void clearError() {
    state = state.copyWith(error: null);
  }
}
