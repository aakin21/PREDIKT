import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../auth/providers/user_provider.dart';
import '../../providers/events_provider.dart';
import '../widgets/event_card.dart';
import '../widgets/featured_banner.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventsAsync  = ref.watch(eventsProvider);
    final featured     = ref.watch(featuredEventProvider);
    final userAsync    = ref.watch(userProvider);
    final isDark       = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('PREDIKT', style: AppTextStyles.headlineSmall),
        actions: [
          // Coin balance
          userAsync.when(
            data: (user) => user == null
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.lg),
                    child: Row(
                      children: [
                        const Icon(Icons.monetization_on, color: AppColors.coin, size: 18),
                        const SizedBox(width: 4),
                        Text(
                          _formatCoins(user.coins),
                          style: AppTextStyles.labelLarge.copyWith(color: AppColors.coin),
                        ),
                      ],
                    ),
                  ),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ],
      ),
      body: eventsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Text('Yüklenemedi: $e', style: AppTextStyles.bodyMedium),
        ),
        data: (events) {
          if (events.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.hourglass_empty,
                      size: 48,
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Henüz açık tahmin yok',
                    style: AppTextStyles.bodyLarge.copyWith(
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(eventsProvider),
            child: CustomScrollView(
              slivers: [
                // Featured banner
                if (featured != null)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(
                        top: AppSpacing.lg,
                        bottom: AppSpacing.lg,
                      ),
                      child: FeaturedBanner(event: featured),
                    ),
                  ),

                // Section header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.sm,
                    ),
                    child: Text(
                      'Tüm Tahminler',
                      style: AppTextStyles.titleMedium.copyWith(
                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                      ),
                    ),
                  ),
                ),

                // Event list
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => EventCard(event: events[i]),
                    childCount: events.length,
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
              ],
            ),
          );
        },
      ),
    );
  }

  String _formatCoins(int coins) {
    if (coins >= 1000) return '${(coins / 1000).toStringAsFixed(1)}K';
    return coins.toString();
  }
}
