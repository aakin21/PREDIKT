import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../auth/providers/user_provider.dart';
import '../../data/models/order_model.dart';
import '../../providers/market_provider.dart';

class BuySheet extends ConsumerStatefulWidget {
  const BuySheet({super.key, required this.order});
  final OrderModel order;

  static Future<bool> show(BuildContext context, OrderModel order) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BuySheet(order: order),
    );
    return result ?? false;
  }

  @override
  ConsumerState<BuySheet> createState() => _BuySheetState();
}

class _BuySheetState extends ConsumerState<BuySheet> {
  final _sharesCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _sharesCtrl.text = widget.order.sharesAvailable.toStringAsFixed(2);
  }

  @override
  void dispose() {
    _sharesCtrl.dispose();
    super.dispose();
  }

  double get _shares => double.tryParse(_sharesCtrl.text) ?? 0;
  int    get _totalCost => (_shares * widget.order.pricePerShare).ceil();

  Future<void> _submit() async {
    if (_shares <= 0 || _shares > widget.order.sharesAvailable) return;
    final success = await ref.read(marketProvider.notifier).buyShares(
          orderId: widget.order.id,
          shares:  _shares,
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
    final isLoading  = ref.watch(marketProvider).isLoading;
    final userAsync  = ref.watch(userProvider);
    final balance    = userAsync.valueOrNull?.coins ?? 0;
    final isDark     = Theme.of(context).brightness == Brightness.dark;
    final outcomeStr = widget.order.outcome == 'yes' ? 'EVET' : 'HAYIR';
    final outcomeColor = widget.order.outcome == 'yes' ? AppColors.success : AppColors.danger;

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

            Row(children: [
              Text('Pay Al — ', style: AppTextStyles.headlineSmall),
              Text(outcomeStr,
                  style: AppTextStyles.headlineSmall.copyWith(color: outcomeColor)),
            ]),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Fiyat: ${widget.order.pricePerShare} coin / pay',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondaryLight),
            ),
            Text(
              'Mevcut: ${widget.order.sharesAvailable.toStringAsFixed(2)} pay',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondaryLight),
            ),
            const SizedBox(height: AppSpacing.xl),

            TextField(
              controller: _sharesCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: 'Almak istediğin pay',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppSpacing.sm)),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Cost summary
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
                borderRadius: BorderRadius.circular(AppSpacing.sm),
              ),
              child: Column(children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Toplam maliyet',
                        style: AppTextStyles.bodyMedium.copyWith(
                            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight)),
                    Text('$_totalCost coin', style: AppTextStyles.titleMedium),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Bakiyeniz',
                        style: AppTextStyles.bodyMedium.copyWith(
                            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight)),
                    Row(children: [
                      const Icon(Icons.monetization_on, size: 14, color: AppColors.coin),
                      const SizedBox(width: 4),
                      Text('$balance', style: AppTextStyles.bodyMedium),
                    ]),
                  ],
                ),
              ]),
            ),
            const SizedBox(height: AppSpacing.xl),

            FilledButton(
              onPressed: isLoading || _shares <= 0 ||
                      _shares > widget.order.sharesAvailable ||
                      _totalCost > balance
                  ? null
                  : _submit,
              style: FilledButton.styleFrom(
                backgroundColor: outcomeColor,
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.sm),
                ),
              ),
              child: isLoading
                  ? const SizedBox(
                      height: 20, width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text(
                      _totalCost > balance ? 'Yetersiz bakiye' : '$_totalCost coin ile Al',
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
