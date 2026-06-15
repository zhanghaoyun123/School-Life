import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum ChipType { primary, success, warning, error }

class StatusChip extends StatelessWidget {
  final String label;
  final ChipType type;

  const StatusChip({
    super.key,
    required this.label,
    this.type = ChipType.primary,
  });

  Color get _bgColor {
    switch (type) {
      case ChipType.primary:
        return AppColors.primary.withAlpha(25);
      case ChipType.success:
        return AppColors.success.withAlpha(25);
      case ChipType.warning:
        return AppColors.warning.withAlpha(25);
      case ChipType.error:
        return AppColors.error.withAlpha(25);
    }
  }

  Color get _textColor {
    switch (type) {
      case ChipType.primary:
        return AppColors.primaryDark;
      case ChipType.success:
        return const Color(0xFF6B8F6B);
      case ChipType.warning:
        return const Color(0xFF8F7F5B);
      case ChipType.error:
        return const Color(0xFF8F6B6B);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _bgColor,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: _textColor,
          height: 1.2,
        ),
      ),
    );
  }
}