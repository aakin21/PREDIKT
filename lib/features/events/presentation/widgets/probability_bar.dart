import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

class ProbabilityBar extends StatelessWidget {
  const ProbabilityBar({super.key, required this.probYesPct});

  final int probYesPct;

  @override
  Widget build(BuildContext context) {
    final yesFraction = probYesPct / 100;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.full),
      child: SizedBox(
        height: 8,
        child: Row(
          children: [
            Flexible(
              flex: probYesPct,
              child: Container(color: AppColors.success),
            ),
            Flexible(
              flex: 100 - probYesPct,
              child: Container(color: AppColors.danger),
            ),
          ],
        ),
      ),
    );
  }
}
