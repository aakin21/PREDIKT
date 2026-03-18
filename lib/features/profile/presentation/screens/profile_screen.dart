import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../auth/providers/user_provider.dart';
import '../../../events/providers/events_provider.dart';
import '../../../market/providers/order_book_provider.dart';
import '../../providers/daily_reward_provider.dart';
import '../widgets/coin_display.dart';
import '../widgets/streak_widget.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  RewardedAd? _rewardedAd;
  bool _adLoading = false;

  @override
  void initState() {
    super.initState();
    _loadAd();
  }

  @override
  void dispose() {
    _rewardedAd?.dispose();
    super.dispose();
  }

  void _loadAd() {
    setState(() => _adLoading = true);
    RewardedAd.load(
      adUnitId: 'ca-app-pub-3940256099942544/5224354917', // test ad unit
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded:       (ad) => setState(() { _rewardedAd = ad; _adLoading = false; }),
        onAdFailedToLoad: (_)  => setState(() { _rewardedAd = null; _adLoading = false; }),
      ),
    );
  }

  Future<void> _showAd() async {
    if (_rewardedAd == null) return;
    _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _rewardedAd = null;
        _loadAd();
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        _rewardedAd = null;
        _loadAd();
      },
    );
    await _rewardedAd!.show(
      onUserEarnedReward: (_, __) async {
        final result = await ref.read(dailyRewardProvider.notifier).claimAdReward();
        if (!mounted) return;
        if (result != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('+50 coin kazandın! (${result['ad_claims_today']}/5)'),
              backgroundColor: AppColors.coin,
            ),
          );
        } else {
          final err = ref.read(dailyRewardProvider).error?.toString() ?? '';
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(err.replaceAll('Exception: ', '')),
                backgroundColor: AppColors.danger),
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(userProvider);
    final isDark    = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: userAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error:   (e, _) => Center(child: Text('Hata: $e')),
        data: (user) {
          if (user == null) {
            return const Center(child: Text('Kullanıcı bulunamadı'));
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(userProvider),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              children: [
                // Avatar + isim
                Center(
                  child: Column(children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: AppColors.primary200,
                      child: Text(
                        user.username.substring(0, 1).toUpperCase(),
                        style: AppTextStyles.displayLarge.copyWith(color: AppColors.primary700),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(user.displayName ?? user.username, style: AppTextStyles.headlineSmall),
                    Text('@${user.username}',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                        )),
                  ]),
                ),
                const SizedBox(height: AppSpacing.xxl),

                // Coin bakiye
                Center(child: CoinDisplay(coins: user.coins, large: true)),
                const SizedBox(height: AppSpacing.xxl),

                // Streak
                StreakWidget(streakCount: user.streakCount),
                const SizedBox(height: AppSpacing.lg),

                // Günlük coin butonu
                _DailyClaimButton(streakCount: user.streakCount),
                const SizedBox(height: AppSpacing.lg),

                // Reklam izle
                _AdRewardButton(
                  adClaimsToday: user.adClaimsToday,
                  adLoading:     _adLoading,
                  rewardedAd:    _rewardedAd,
                  onTap:         _showAd,
                ),
                const SizedBox(height: AppSpacing.xxl),

                // Aktif pozisyonlar
                _MyPositionsSection(),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DailyClaimButton extends ConsumerWidget {
  const _DailyClaimButton({required this.streakCount});
  final int streakCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoading = ref.watch(dailyRewardProvider).isLoading;

    return FilledButton.icon(
      onPressed: isLoading
          ? null
          : () async {
              final result = await ref.read(dailyRewardProvider.notifier).claimDaily();
              if (!context.mounted) return;
              if (result != null) {
                final bonus   = result['streak_bonus'] == true ? ' + 200 streak bonusu!' : '';
                final reward  = result['reward'] as int;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('+$reward coin kazandın!$bonus'),
                    backgroundColor: AppColors.coin,
                  ),
                );
              } else {
                final err = ref.read(dailyRewardProvider).error?.toString() ?? '';
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(err.replaceAll('Exception: ', '')),
                    backgroundColor: AppColors.danger,
                  ),
                );
              }
            },
      icon: const Icon(Icons.calendar_today),
      label: const Text('Günlük Coin Al (+20)', style: AppTextStyles.labelLarge),
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.success,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.sm)),
      ),
    );
  }
}

class _AdRewardButton extends StatelessWidget {
  const _AdRewardButton({
    required this.adClaimsToday,
    required this.adLoading,
    required this.rewardedAd,
    required this.onTap,
  });
  final int adClaimsToday;
  final bool adLoading;
  final RewardedAd? rewardedAd;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final remaining = 5 - adClaimsToday;
    final canWatch  = remaining > 0 && rewardedAd != null && !adLoading;

    return OutlinedButton.icon(
      onPressed: canWatch ? onTap : null,
      icon: adLoading
          ? const SizedBox(height: 16, width: 16,
              child: CircularProgressIndicator(strokeWidth: 2))
          : const Icon(Icons.play_circle_outline),
      label: Text(
        remaining > 0
            ? 'Reklam İzle (+50 coin) — Kalan: $remaining/5'
            : 'Günlük reklam limitine ulaştın',
        style: AppTextStyles.labelLarge,
      ),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        side: BorderSide(
          color: canWatch ? AppColors.primary600 : AppColors.textSecondaryLight,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.sm)),
      ),
    );
  }
}

class _MyPositionsSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventsAsync = ref.watch(eventsProvider);
    final isDark      = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Aktif Tahminlerim', style: AppTextStyles.titleMedium),
        const SizedBox(height: AppSpacing.md),
        eventsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error:   (_, __) => const SizedBox.shrink(),
          data: (events) {
            if (events.isEmpty) {
              return Text(
                'Henüz aktif tahminin yok',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                ),
              );
            }
            return Column(
              children: events.map((event) {
                return Consumer(builder: (_, ref, __) {
                  final positions = ref.watch(myPositionsProvider(event.id)).valueOrNull;
                  if (positions == null || positions.isEmpty) return const SizedBox.shrink();
                  return Container(
                    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(
                        color: isDark ? AppColors.borderDark : AppColors.borderLight,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(event.title,
                            style: AppTextStyles.titleMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                        const SizedBox(height: AppSpacing.sm),
                        ...positions.entries.map((e) => Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              e.key == 'yes' ? 'EVET' : 'HAYIR',
                              style: AppTextStyles.labelLarge.copyWith(
                                color: e.key == 'yes' ? AppColors.success : AppColors.danger,
                              ),
                            ),
                            Text('${e.value.toStringAsFixed(2)} pay',
                                style: AppTextStyles.bodyMedium),
                          ],
                        )),
                      ],
                    ),
                  );
                });
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}
