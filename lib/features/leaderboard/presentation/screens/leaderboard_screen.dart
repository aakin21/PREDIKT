import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../providers/leaderboard_provider.dart';

class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final boardAsync  = ref.watch(leaderboardProvider);
    final currentUser = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Sıralama')),
      body: boardAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error:   (e, _) => Center(child: Text('Hata: $e')),
        data: (users) {
          if (users.isEmpty) {
            return const Center(child: Text('Henüz sıralama yok'));
          }

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(leaderboardProvider),
            child: ListView.builder(
              itemCount: users.length,
              itemBuilder: (_, i) {
                final user   = users[i];
                final rank   = i + 1;
                final isMe   = user.id == currentUser?.id;
                final isDark = Theme.of(context).brightness == Brightness.dark;

                return Container(
                  margin: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: isMe
                        ? AppColors.primary600.withOpacity(0.08)
                        : isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(
                      color: isMe
                          ? AppColors.primary600
                          : isDark ? AppColors.borderDark : AppColors.borderLight,
                      width: isMe ? 2 : 1,
                    ),
                  ),
                  child: ListTile(
                    leading: _RankBadge(rank: rank),
                    title: Row(children: [
                      Text(
                        user.displayName ?? user.username,
                        style: AppTextStyles.titleMedium.copyWith(
                          color: isMe ? AppColors.primary600 : null,
                        ),
                      ),
                      if (isMe) ...[
                        const SizedBox(width: AppSpacing.sm),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.primary600,
                            borderRadius: BorderRadius.circular(AppRadius.full),
                          ),
                          child: const Text('Sen',
                              style: TextStyle(color: Colors.white, fontSize: 10)),
                        ),
                      ],
                    ]),
                    subtitle: Text(
                      '@${user.username}',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.monetization_on, color: AppColors.coin, size: 16),
                        const SizedBox(width: 4),
                        Text(_formatCoins(user.coins), style: AppTextStyles.titleMedium),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  String _formatCoins(int coins) {
    if (coins >= 1000000) return '${(coins / 1000000).toStringAsFixed(1)}M';
    if (coins >= 1000)    return '${(coins / 1000).toStringAsFixed(1)}K';
    return coins.toString();
  }
}

class _RankBadge extends StatelessWidget {
  const _RankBadge({required this.rank});
  final int rank;

  @override
  Widget build(BuildContext context) {
    if (rank <= 3) {
      final colors = [Color(0xFFFFD700), Color(0xFFC0C0C0), Color(0xFFCD7F32)];
      final icons  = ['🥇', '🥈', '🥉'];
      return SizedBox(
        width: 36,
        child: Center(
          child: Text(icons[rank - 1], style: const TextStyle(fontSize: 24)),
        ),
      );
    }
    return SizedBox(
      width: 36,
      child: Center(
        child: Text(
          '$rank',
          style: AppTextStyles.titleMedium.copyWith(color: AppColors.textSecondaryLight),
        ),
      ),
    );
  }
}
