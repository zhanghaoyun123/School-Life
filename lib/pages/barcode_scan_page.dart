// 条形码扫描页
// 流程：点击"开始扫码"→ BarcodeService.scan() 启动原生 BarcodeScanActivity
//      → 识别到内容自动关闭 → 通过 MethodChannel onResult 回调 → 页面展示结果
// 结果可"复制到剪贴板"或"返回上一页带回值"
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../components/app_scaffold.dart';
import '../components/empty_state.dart';
import '../components/loading_state.dart';
import '../components/primary_button.dart';
import '../providers/ocr_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

class BarcodeScanPage extends ConsumerStatefulWidget {
  /// true 表示选择模式（用于保修表单回填），识别后自动 pop 并返回结果
  final bool selectMode;

  const BarcodeScanPage({super.key, this.selectMode = false});

  @override
  ConsumerState<BarcodeScanPage> createState() => _BarcodeScanPageState();
}

class _BarcodeScanPageState extends ConsumerState<BarcodeScanPage> {
  Future<void> _onScan() async {
    final value = await ref.read(ocrProvider.notifier).scan();
    if (!mounted) return;

    if (widget.selectMode && value != null && value.isNotEmpty) {
      // 选择模式：带结果返回上一页
      context.pop(value);
    }
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('已复制到剪贴板')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(ocrProvider);
    final barcode = state.lastBarcode;

    return AppScaffold(
      title: '扫码',
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 顶部说明卡片
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.divider),
              ),
              child: Row(
                children: [
                  const Icon(Icons.qr_code_scanner, color: AppColors.primary, size: 32),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      '点击下方按钮启动相机，识别二维码/条形码后自动返回结果。',
                      style: AppTypography.body.copyWith(color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            PrimaryButton(
              label: '开始扫码',
              icon: Icons.qr_code_scanner,
              loading: state.loading,
              onPressed: state.loading ? null : _onScan,
            ),

            const SizedBox(height: AppSpacing.lg),

            // 错误提示
            if (state.error != null) ...[
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  state.error!,
                  style: AppTypography.caption.copyWith(color: AppColors.error),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],

            // 加载态
            if (state.loading) ...[
              const LoadingState(message: '正在打开相机…'),
            ] else if (barcode != null && barcode.isNotEmpty) ...[
              // 识别结果展示
              Expanded(child: _ResultPanel(value: barcode, onCopy: () => _copyToClipboard(barcode))),
            ] else ...[
              // 占位
              const Expanded(
                child: EmptyState(
                  icon: Icons.qr_code,
                  title: '尚未识别',
                  subtitle: '支持 QR / Code128 / Code39 / EAN-13 / EAN-8',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 识别结果面板
class _ResultPanel extends StatelessWidget {
  final String value;
  final VoidCallback onCopy;
  const _ResultPanel({required this.value, required this.onCopy});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Icon(Icons.check_circle, color: AppColors.success),
              SizedBox(width: AppSpacing.xs),
              Text('识别成功', style: AppTypography.h3),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(8),
            ),
            child: SelectableText(value, style: AppTypography.body),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onCopy,
                  icon: const Icon(Icons.copy, size: 18),
                  label: const Text('复制'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
