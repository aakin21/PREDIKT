import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../providers/market_provider.dart';
import '../../providers/order_book_provider.dart';

class SellSheet extends ConsumerStatefulWidget {
  const SellSheet({super.key, required this.eventId});
  final String eventId;

  static Future<bool> show(BuildContext context, String eventId) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SellSheet(eventId: eventId),
    );
    return result ?? false;
  }

  @override
  ConsumerState<SellSheet> createState() => _SellSheetState();
}

class _SellSheetState extends ConsumerState<SellSheet> {
  String _outcome = 'yes';
  final _sharesCtrl = TextEditingController(text: '1');
  final _priceCtrl  = TextEditingController(text: '50');

  @override
  void dispose() {
    _sharesCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  double get _shares => double.tryParse(_sharesCtrl.text) ?? 0;
  int    get _price  => int.tryParse(_priceCtrl.text)  ?? 0;

  Future<void> _submit() async {
    if (_shares <= 0 || _price < 1 || _price > 99) return;
    final success = await ref.read(marketProvider.notifier).createSellOrder(
          eventId:       widget.eventId,
          outcome:       _outcome,
          shares:        _shares,
          pricePerShare: _price,
        );
    if (!mounted) return;
    if (success) {
      Navigator.of(context).pop(true);
    } else {
      final error = ref.read(marketProvider).error ?? 'Hata oluştu';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: AppColors.danger),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final positions  = ref.watch(myPositionsProvider(widget.eventId)).valueOrNull ?? {};
    final myOrders   = ref.watch(myOrdersProvider(widget.eventId)).valueOrNull ?? [];
    final isLoading  = ref.watch(marketProvider).isLoading;
    final isDark     = Theme.of(context).brightness == Brightness.dark;

    final ownedShares   = positions[_outcome] ?? 0.0;
    final lockedShares  = myOrders
        .where((o) => o.outcome == _outcome)
        .fold(0.0, (sum, o) => sum + o.sharesAvailable);
    final available     = ownedShares - lockedShares;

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
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.borderDark : AppColors.borderLight,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const Text('Pay Sat', style: AppTextStyles.headlineSmall),
            const SizedBox(height: AppSpacing.xl),

            // Outcome toggle
            Row(children: [
              Expanded(child: _ToggleBtn(
                label: 'EVET payı',
                shares: positions['yes'] ?? 0,
                selected: _outcome == 'yes',
                color: AppColors.success,
                onTap: () => setState(() => _outcome = 'yes'),
              )),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: _ToggleBtn(
                label: 'HAYIR payı',
                shares: positions['no'] ?? 0,
                selected: _outcome == 'no',
                color: AppColors.danger,
                onTap: () => setState(() => _outcome = 'no'),
              )),
            ]),
            const SizedBox(height: AppSpacing.lg),

            Text(
              'Mevcut: ${available.toStringAsFixed(2)} pay',
              style: AppTextStyles.bodyMedium.copyWith(
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Shares
            TextField(
              controller: _sharesCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: 'Pay miktarı',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppSpacing.sm)),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Price
            TextField(
              controller: _priceCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: 'Fiyat / pay (coin)',
                helperText: '1 ile 99 arasında olmalı',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppSpacing.sm)),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Summary
            if (_shares > 0 && _price > 0)
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
                  borderRadius: BorderRadius.circular(AppSpacing.sm),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Toplam değer',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                        )),
                    Text('${(_shares * _price).ceil()} coin',
                        style: AppTextStyles.titleMedium),
                  ],
                ),
              ),
            const SizedBox(height: AppSpacing.xl),

            FilledButton(
              onPressed: isLoading || _shares <= 0 || _shares > available || _price < 1 || _price > 99
                  ? null
                  : _submit,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.warning,
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.sm),
                ),
              ),
              child: isLoading
                  ? const SizedBox(
                      height: 20, width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Satış Emri Ver', style: AppTextStyles.labelLarge),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
  }
}

class _ToggleBtn extends StatelessWidget {
  const _ToggleBtn({
    required this.label,
    required this.shares,
    required this.selected,
    required this.color,
    required this.onTap,
  });
  final String label;
  final double shares;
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
          border: Border.all(color: selected ? color : AppColors.borderLight, width: selected ? 2 : 1),
        ),
        child: Column(children: [
          Text(label, style: AppTextStyles.labelLarge.copyWith(color: selected ? color : null)),
          Text('${shares.toStringAsFixed(2)} pay',
              style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondaryLight)),
        ]),
      ),
    );
  }
}
