import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../auth/providers/user_provider.dart';
import '../../../events/data/models/event_model.dart';
import '../../providers/bet_provider.dart';

class BetBottomSheet extends ConsumerStatefulWidget {
  const BetBottomSheet({super.key, required this.event});
  final EventModel event;

  static Future<bool> show(BuildContext context, EventModel event) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BetBottomSheet(event: event),
    );
    return result ?? false;
  }

  @override
  ConsumerState<BetBottomSheet> createState() => _BetBottomSheetState();
}

class _BetBottomSheetState extends ConsumerState<BetBottomSheet> {
  String _outcome = 'yes';
  final _amountCtrl = TextEditingController(text: '100');

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  int get _amount => int.tryParse(_amountCtrl.text) ?? 0;

  double get _estimatedShares => _amount > 0
      ? estimateShares(
          poolYes: widget.event.poolYes,
          poolNo:  widget.event.poolNo,
          outcome: _outcome,
          amount:  _amount,
        )
      : 0;

  Future<void> _submit() async {
    if (_amount <= 0) return;
    final success = await ref.read(betProvider.notifier).placeBet(
          eventId: widget.event.id,
          outcome: _outcome,
          amount:  _amount,
        );
    if (!mounted) return;
    if (success) {
      Navigator.of(context).pop(true);
    } else {
      final error = ref.read(betProvider).error ?? 'Hata oluştu';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: AppColors.danger),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final betState  = ref.watch(betProvider);
    final userAsync = ref.watch(userProvider);
    final balance   = userAsync.valueOrNull?.coins ?? 0;
    final isDark    = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
        ),
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.borderDark : AppColors.borderLight,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            const Text('Tahmin Yap', style: AppTextStyles.headlineSmall),
            const SizedBox(height: AppSpacing.sm),
            Text(
              widget.event.title,
              style: AppTextStyles.bodyMedium.copyWith(
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.xl),

            // YES / NO toggle
            Row(
              children: [
                Expanded(child: _OutcomeButton(
                  label:    'EVET',
                  sublabel: '%${widget.event.probYesPct}',
                  selected: _outcome == 'yes',
                  color:    AppColors.success,
                  onTap:    () => setState(() => _outcome = 'yes'),
                )),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: _OutcomeButton(
                  label:    'HAYIR',
                  sublabel: '%${widget.event.probNoPct}',
                  selected: _outcome == 'no',
                  color:    AppColors.danger,
                  onTap:    () => setState(() => _outcome = 'no'),
                )),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),

            // Amount input
            Row(
              children: [
                const Icon(Icons.monetization_on, color: AppColors.coin, size: 20),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: TextField(
                    controller: _amountCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: 'Miktar (coin)',
                      helperText: 'Bakiye: $balance coin',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppSpacing.sm),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // Quick amount chips
            const SizedBox(height: AppSpacing.md),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [50, 100, 250, 500, 1000].map((v) {
                  return Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: ActionChip(
                      label: Text('$v'),
                      onPressed: () => setState(() => _amountCtrl.text = '$v'),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Estimate
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
                borderRadius: BorderRadius.circular(AppSpacing.sm),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Tahmini pay',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                      )),
                  Text(
                    _estimatedShares > 0
                        ? _estimatedShares.toStringAsFixed(2)
                        : '—',
                    style: AppTextStyles.titleMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // Submit
            FilledButton(
              onPressed: betState.isLoading || _amount <= 0 || _amount > balance
                  ? null
                  : _submit,
              style: FilledButton.styleFrom(
                backgroundColor: _outcome == 'yes' ? AppColors.success : AppColors.danger,
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.sm),
                ),
              ),
              child: betState.isLoading
                  ? const SizedBox(
                      height: 20, width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : Text(
                      _amount > balance
                          ? 'Yetersiz bakiye'
                          : '${_outcome == "yes" ? "EVET" : "HAYIR"} — $_amount coin',
                      style: AppTextStyles.labelLarge,
                    ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
  }
}

class _OutcomeButton extends StatelessWidget {
  const _OutcomeButton({
    required this.label,
    required this.sublabel,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final String sublabel;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(AppSpacing.sm),
          border: Border.all(
            color: selected ? color : AppColors.borderLight,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Text(label,
                style: AppTextStyles.titleMedium.copyWith(
                  color: selected ? color : null,
                )),
            Text(sublabel,
                style: AppTextStyles.labelSmall.copyWith(
                  color: selected ? color : AppColors.textSecondaryLight,
                )),
          ],
        ),
      ),
    );
  }
}
