// 天气卡片
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/app_spacing.dart';
import '../theme/app_shadows.dart';

class WeatherCard extends StatelessWidget {
  final String city;
  final String temperature;
  final String description;
  final IconData icon;
  final String? airQuality;
  final String? extraInfo;
  final VoidCallback? onTap;

  const WeatherCard({
    super.key,
    required this.city,
    required this.temperature,
    required this.description,
    required this.icon,
    this.airQuality,
    this.extraInfo,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadows.raised,
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 48),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  city,
                  style: AppTypography.body.copyWith(
                    color: Colors.white.withOpacity(0.85),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$temperature°C',
                  style: AppTypography.h1.copyWith(color: Colors.white),
                ),
                Text(
                  description,
                  style: AppTypography.body.copyWith(color: Colors.white),
                ),
                if (extraInfo != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    extraInfo!,
                    style: AppTypography.caption.copyWith(
                      color: Colors.white.withOpacity(0.75),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (airQuality != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'AQI $airQuality',
                style: AppTypography.caption.copyWith(color: Colors.white),
              ),
            ),
          if (onTap != null) ...[
            const SizedBox(width: AppSpacing.sm),
            const Icon(Icons.chevron_right, color: Colors.white70, size: 24),
          ],
        ],
      ),
      ),
    );
  }
}
