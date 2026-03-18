import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../data/models/event_model.dart';
import 'probability_bar.dart';

class EventCard extends StatelessWidget {
  const EventCard({super.key, required this.event});

  final EventModel event;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () => context.push('/events/${event.id}'),
      child: Container(
        margin: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: isDark ? AppColors.borderDark : AppColors.borderLight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Category chip
              _CategoryChip(category: event.category),
              const SizedBox(height: AppSpacing.sm),

              // Title
              Text(event.title, style: AppTextStyles.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: AppSpacing.lg),

              // Probability bar
              ProbabilityBar(probYesPct: event.probYesPct),
              const SizedBox(height: AppSpacing.sm),

              // Yes / No labels
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('EVET  %${event.probYesPct}',
                      style: AppTextStyles.labelSmall.copyWith(color: AppColors.success)),
                  Text('HAYIR  %${event.probNoPct}',
                      style: AppTextStyles.labelSmall.copyWith(color: AppColors.danger)),
                ],
              ),

              const SizedBox(height: AppSpacing.md),
              const Divider(height: 1),
              const SizedBox(height: AppSpacing.md),

              // Footer: closes_at + pool
              Row(
                children: [
                  Icon(Icons.schedule, size: 13,
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                  const SizedBox(width: 4),
                  Text(
                    _timeLeft(event.closesAt),
                    style: AppTextStyles.labelSmall.copyWith(
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                    ),
                  ),
                  const Spacer(),
                  Icon(Icons.monetization_on, size: 13, color: AppColors.coin),
                  const SizedBox(width: 4),
                  Text(
                    _formatPool(event.poolYes + event.poolNo),
                    style: AppTextStyles.labelSmall.copyWith(color: AppColors.coin),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _timeLeft(DateTime closes) {
    final diff = closes.difference(DateTime.now());
    if (diff.isNegative) return 'Kapandı';
    if (diff.inDays > 0)   return '${diff.inDays}g kaldı';
    if (diff.inHours > 0)  return '${diff.inHours}s kaldı';
    return '${diff.inMinutes}dk kaldı';
  }

  String _formatPool(double pool) {
    if (pool >= 1000) return '${(pool / 1000).toStringAsFixed(1)}K';
    return pool.toStringAsFixed(0);
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.category});
  final String category;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.primary50,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text(
        _label(category),
        style: AppTextStyles.labelSmall.copyWith(color: AppColors.primary600),
      ),
    );
  }

  String _label(String cat) {
    const map = {
      'sports':        'Spor',
      'politics':      'Siyaset',
      'entertainment': 'Eğlence',
      'technology':    'Teknoloji',
      'finance':       'Finans',
      'other':         'Diğer',
    };
    return map[cat] ?? cat;
  }
}
