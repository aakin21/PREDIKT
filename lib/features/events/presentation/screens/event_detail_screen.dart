import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../betting/presentation/widgets/bet_bottom_sheet.dart';
import '../../../comments/presentation/widgets/comments_section.dart';
import '../../../market/presentation/widgets/order_book_tab.dart';
import '../../providers/events_provider.dart';
import '../widgets/probability_bar.dart';

class EventDetailScreen extends ConsumerWidget {
  final String id;
  const EventDetailScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventAsync = ref.watch(eventByIdProvider(id));
    final isDark     = Theme.of(context).brightness == Brightness.dark;

    return eventAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error:   (e, _) => Scaffold(body: Center(child: Text('Hata: $e'))),
      data: (event) {
        if (event == null) {
          return const Scaffold(body: Center(child: Text('Tahmin bulunamadı')));
        }

        return DefaultTabController(
          length: 3,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Tahmin Detayı'),
              bottom: const TabBar(
                tabs: [
                  Tab(text: 'Tahmin'),
                  Tab(text: 'Yorum'),
                  Tab(text: 'Piyasa'),
                ],
                labelColor: AppColors.primary600,
                indicatorColor: AppColors.primary600,
              ),
            ),
            body: TabBarView(
              children: [
                // ── TAB 1: Tahmin detayı ──────────────────────────────
                SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _CategoryChip(category: event.category),
                      const SizedBox(height: AppSpacing.lg),

                      Text(event.title, style: AppTextStyles.headlineSmall),
                      if (event.description != null && event.description!.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          event.description!,
                          style: AppTextStyles.bodyLarge.copyWith(
                            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.xxl),

                      Container(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          border: Border.all(
                            color: isDark ? AppColors.borderDark : AppColors.borderLight,
                          ),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('EVET', style: AppTextStyles.titleMedium.copyWith(color: AppColors.success)),
                                Text('%${event.probYesPct}', style: AppTextStyles.displayLarge.copyWith(color: AppColors.success)),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            ProbabilityBar(probYesPct: event.probYesPct),
                            const SizedBox(height: AppSpacing.lg),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('HAYIR', style: AppTextStyles.titleMedium.copyWith(color: AppColors.danger)),
                                Text('%${event.probNoPct}', style: AppTextStyles.displayLarge.copyWith(color: AppColors.danger)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      Row(
                        children: [
                          Expanded(child: _StatBox(
                            label: 'Havuz',
                            value: _formatPool(event.poolYes + event.poolNo),
                            icon:  Icons.monetization_on,
                            color: AppColors.coin,
                          )),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(child: _StatBox(
                            label: 'Kapanış',
                            value: _timeLeft(event.closesAt),
                            icon:  Icons.schedule,
                            color: AppColors.primary600,
                          )),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xxl),

                      if (event.isOpen)
                        FilledButton.icon(
                          onPressed: () async {
                            final ok = await BetBottomSheet.show(context, event);
                            if (ok && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Tahmin yapıldı!'),
                                  backgroundColor: AppColors.success,
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.trending_up),
                          label: const Text('Tahmin Yap', style: AppTextStyles.labelLarge),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primary600,
                            minimumSize: const Size.fromHeight(52),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppSpacing.sm),
                            ),
                          ),
                        )
                      else
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.surfaceDark : AppColors.backgroundLight,
                            borderRadius: BorderRadius.circular(AppSpacing.sm),
                            border: Border.all(
                              color: isDark ? AppColors.borderDark : AppColors.borderLight,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.lock_outline, size: 16,
                                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                              const SizedBox(width: AppSpacing.sm),
                              Text(
                                event.status == 'resolved'
                                    ? 'Sonuç: ${event.resolvedOutcome == "yes" ? "EVET" : "HAYIR"}'
                                    : 'Bu tahmin kapandı',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),

                // ── TAB 2: Yorumlar ───────────────────────────────────
                SingleChildScrollView(
                  child: CommentsSection(eventId: event.id),
                ),

                // ── TAB 3: İkincil piyasa ─────────────────────────────
                OrderBookTab(eventId: event.id, eventIsOpen: event.isOpen),
              ],
            ),
          ),
        );
      },
    );
  }

  String _timeLeft(DateTime closes) {
    final diff = closes.difference(DateTime.now());
    if (diff.isNegative) return 'Kapandı';
    if (diff.inDays > 0)  return '${diff.inDays} gün';
    if (diff.inHours > 0) return '${diff.inHours} saat';
    return '${diff.inMinutes} dakika';
  }

  String _formatPool(double pool) {
    if (pool >= 1000) return '${(pool / 1000).toStringAsFixed(1)}K';
    return pool.toStringAsFixed(0);
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.category});
  final String category;

  static const _labels = {
    'sports':        'Spor',
    'politics':      'Siyaset',
    'entertainment': 'Eğlence',
    'technology':    'Teknoloji',
    'finance':       'Finans',
    'other':         'Diğer',
  };

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.primary50,
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
        child: Text(
          _labels[category] ?? category,
          style: AppTextStyles.labelSmall.copyWith(color: AppColors.primary600),
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({required this.label, required this.value, required this.icon, required this.color});
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(label, style: AppTextStyles.labelSmall.copyWith(color: color)),
        ]),
        const SizedBox(height: AppSpacing.sm),
        Text(value, style: AppTextStyles.titleMedium),
      ]),
    );
  }
}
