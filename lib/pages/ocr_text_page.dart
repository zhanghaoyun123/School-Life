// 文字识别页（OCR）
// 流程：选择或拍照图片 → PaddleOcrService.recognizeFromPath(path) → 展示识别结果
// 结果可全选/复制，或直接带回上一页（selectMode=true）
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../components/app_scaffold.dart';
import '../components/empty_state.dart';
import '../components/error_state.dart';
import '../components/loading_state.dart';
import '../components/primary_button.dart';
import '../components/section_header.dart';
import '../providers/ocr_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

class OcrTextPage extends ConsumerStatefulWidget {
  /// true 表示选择模式（用于保修表单回填），识别后自动 pop 并返回结果
  final bool selectMode;

  const OcrTextPage({super.key, this.selectMode = false});

  @override
  ConsumerState<OcrTextPage> createState() => _OcrTextPageState();
}

class _OcrTextPageState extends ConsumerState<OcrTextPage> {
  File? _image;
  final ImagePicker _picker = ImagePicker();

  /// 显示选择图片来源底部弹窗
  void _showPickerSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('拍照'),
              onTap: () {
                Navigator.pop(sheetCtx);
                _pick(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('从相册选择'),
              onTap: () {
                Navigator.pop(sheetCtx);
                _pick(ImageSource.gallery);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _pick(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(source: source, imageQuality: 85);
      if (picked != null) {
        setState(() => _image = File(picked.path));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('图片选择失败: $e')),
      );
    }
  }

  Future<void> _onRecognize() async {
    final path = _image?.path;
    if (path == null) return;
    final value = await ref.read(ocrProvider.notifier).recognizeFromPath(path);
    if (!mounted) return;
    if (widget.selectMode && value != null && value.isNotEmpty) {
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
    final hasImage = _image != null;

    return AppScaffold(
      title: '文字识别',
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          // 图片选择区
          const SectionHeader(title: '选择图片'),
          const SizedBox(height: AppSpacing.sm),
          _ImagePickerArea(
            image: _image,
            onTap: _showPickerSheet,
            onClear: hasImage ? () => setState(() => _image = null) : null,
          ),
          const SizedBox(height: AppSpacing.lg),

          // 识别按钮
          PrimaryButton(
            label: '开始识别',
            icon: Icons.text_fields,
            loading: state.loading,
            onPressed: (!hasImage || state.loading) ? null : _onRecognize,
          ),

          const SizedBox(height: AppSpacing.lg),

          // 结果区
          if (state.error != null)
            ErrorState(
              message: state.error!,
              onRetry: hasImage ? _onRecognize : null,
            )
          else if (state.loading)
            const LoadingState(message: '正在识别文字…')
          else if (state.lastText != null)
            _ResultPanel(
              text: state.lastText!,
              onCopy: () => _copyToClipboard(state.lastText!),
            )
          else
            const EmptyState(
              icon: Icons.text_snippet,
              title: '尚未识别',
              subtitle: '选择包含文字的图片，点击"开始识别"提取文字',
            ),
        ],
      ),
    );
  }
}

/// 图片选择区域
class _ImagePickerArea extends StatelessWidget {
  final File? image;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  const _ImagePickerArea({
    required this.image,
    required this.onTap,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        height: 200,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.divider),
        ),
        child: image == null
            ? const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_a_photo, size: 48, color: AppColors.textHint),
                  SizedBox(height: AppSpacing.sm),
                  Text('点击选择图片', style: TextStyle(color: AppColors.textHint)),
                ],
              )
            : Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(image!, fit: BoxFit.cover),
                  ),
                  if (onClear != null)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Material(
                        color: Colors.black54,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: onClear,
                          child: const Padding(
                            padding: EdgeInsets.all(6),
                            child: Icon(Icons.close, color: Colors.white, size: 18),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

/// 识别结果展示面板
class _ResultPanel extends StatelessWidget {
  final String text;
  final VoidCallback onCopy;
  const _ResultPanel({required this.text, required this.onCopy});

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
              Text('识别结果', style: AppTypography.h3),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 120),
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(8),
            ),
            child: SelectableText(
              text.isEmpty ? '（未识别到文字）' : text,
              style: AppTypography.body,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: text.isEmpty ? null : onCopy,
            icon: const Icon(Icons.copy, size: 18),
            label: const Text('复制全部'),
          ),
        ],
      ),
    );
  }
}
