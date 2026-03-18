import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_spacing.dart';

class StreakWidget extends StatelessWidget {
  const StreakWidget({super.key, required this.streakCount});
  final int streakCount;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: streakCount >= 7
            ? const LinearGradient(
                colors: [Color(0xFFFF6B00), Color(0xFFFFD700)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: streakCount < 7
            ? (isDark ? AppColors.surfaceDark : AppColors.surfaceLight)
            : null,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: streakCount >= 7
              ? Colors.transparent
              : isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ),
      child: Row(
        children: [
          Text(
            streakCount >= 7 ? '🔥' : '⚡',
            style: const TextStyle(fontSize: 32),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$streakCount Günlük Seri',
                  style: AppTextStyles.titleMedium.copyWith(
                    color: streakCount >= 7 ? Colors.white : null,
                  ),
                ),
                Text(
                  streakCount >= 7
                      ? 'Muhteşem! Bugün +200 bonus!'
                      : '7 günde +200 coin bonus',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: streakCount >= 7
                        ? Colors.white.withOpacity(0.85)
                        : isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  ),
                ),
              ],
            ),
          ),
          // Progress dots
          Row(
            children: List.generate(7, (i) => Padding(
              padding: const EdgeInsets.only(left: 3),
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < streakCount
                      ? (streakCount >= 7 ? Colors.white : AppColors.coin)
                      : (isDark ? AppColors.borderDark : AppColors.borderLight),
                ),
              ),
            )),
          ),
        ],
      ),
    );
  }
}
