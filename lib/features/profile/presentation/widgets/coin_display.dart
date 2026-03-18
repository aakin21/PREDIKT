import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_spacing.dart';

class CoinDisplay extends StatelessWidget {
  const CoinDisplay({super.key, required this.coins, this.large = false});
  final int coins;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.monetization_on,
          color: AppColors.coin,
          size: large ? 28 : 18,
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(
          _format(coins),
          style: large
              ? AppTextStyles.displayLarge.copyWith(color: AppColors.coin)
              : AppTextStyles.titleMedium.copyWith(color: AppColors.coin),
        ),
      ],
    );
  }

  String _format(int c) {
    if (c >= 1000000) return '${(c / 1000000).toStringAsFixed(1)}M';
    if (c >= 1000)    return '${(c / 1000).toStringAsFixed(1)}K';
    return c.toString();
  }
}
