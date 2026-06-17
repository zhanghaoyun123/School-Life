// 资产识别高层封装
// 组合 BarcodeService（扫码）和 PaddleOcrService（OCR），供业务层调用
import 'barcode_service.dart';
import 'paddle_ocr_service.dart';

class AssetParser {
  /// 启动原生扫码页，返回资产编号（条形码/二维码内容）。
  static Future<String?> scanAssetCode() async {
    return await BarcodeService.scan();
  }

  /// 通过 OCR 识别图片中的资产名（取第一行非空文字）。
  /// 失败时回退 '识别失败'。
  static Future<String> ocrAssetName(String imagePath) async {
    final text = await PaddleOcrService.recognizeFromPath(imagePath);
    if (text.isEmpty) return '识别失败';
    final line = text
        .split('\n')
        .map((l) => l.trim())
        .firstWhere((l) => l.isNotEmpty, orElse: () => '识别失败');
    return line;
  }

  /// 识别整段文字（保留换行），供表单回填。
  static Future<String> ocrRawText(String imagePath) async {
    return await PaddleOcrService.recognizeFromPath(imagePath);
  }
}
