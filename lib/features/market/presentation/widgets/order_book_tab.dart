import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../data/models/order_model.dart';
import '../../providers/market_provider.dart';
import '../../providers/order_book_provider.dart';
import 'sell_sheet.dart';
import 'buy_sheet.dart';

class OrderBookTab extends ConsumerStatefulWidget {
  const OrderBookTab({super.key, required this.eventId, required this.eventIsOpen});
  final String eventId;
  final bool eventIsOpen;

  @override
  ConsumerState<OrderBookTab> createState() => _OrderBookTabState();
}

class _OrderBookTabState extends ConsumerState<OrderBookTab>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    final myOrders    = ref.watch(myOrdersProvider(widget.eventId)).valueOrNull ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Outcome tabs
        TabBar(
          controller: _tab,
          tabs: const [Tab(text: 'EVET Piyasası'), Tab(text: 'HAYIR Piyasası')],
          labelColor: AppColors.primary600,
          indicatorColor: AppColors.primary600,
        ),

        Expanded(
          child: TabBarView(
            controller: _tab,
            children: [
              _OrderList(eventId: widget.eventId, outcome: 'yes', currentUserId: currentUser?.id),
              _OrderList(eventId: widget.eventId, outcome: 'no',  currentUserId: currentUser?.id),
            ],
          ),
        ),

        // My open orders
        if (myOrders.isNotEmpty) ...[
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
            child: Text('Açık Emirlerim', style: AppTextStyles.titleMedium),
          ),
          ...myOrders.map((o) => _MyOrderTile(order: o)),
        ],

        // Action buttons
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(children: [
            if (widget.eventIsOpen)
              Expanded(
                child: FilledButton(
                  onPressed: () => SellSheet.show(context, widget.eventId),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.warning,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.sm),
                    ),
                  ),
                  child: const Text('Pay Sat'),
                ),
              ),
          ]),
        ),
      ],
    );
  }
}

class _OrderList extends ConsumerWidget {
  const _OrderList({required this.eventId, required this.outcome, this.currentUserId});
  final String eventId;
  final String outcome;
  final String? currentUserId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final book = ref.watch(orderBookProvider((eventId: eventId, outcome: outcome)));
    final allOrders = ref.watch(ordersProvider((eventId: eventId, outcome: outcome))).valueOrNull ?? [];

    if (book.isEmpty) {
      return Center(
        child: Text(
          'Açık emir yok',
          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondaryLight),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
          child: Row(
            children: [
              Expanded(child: Text('Fiyat', style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondaryLight))),
              Expanded(child: Text('Pay', style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondaryLight), textAlign: TextAlign.center)),
              Expanded(child: Text('Emir', style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondaryLight), textAlign: TextAlign.right)),
            ],
          ),
        ),
        ...book.map((entry) {
          // Find first order at this price that isn't the current user's
          final buyableOrder = allOrders.firstWhere(
            (o) => o.pricePerShare == entry.pricePerShare && o.userId != currentUserId,
            orElse: () => allOrders.firstWhere((o) => o.pricePerShare == entry.pricePerShare),
          );
          return _OrderBookRow(entry: entry, order: buyableOrder, currentUserId: currentUserId);
        }),
      ],
    );
  }
}

class _OrderBookRow extends ConsumerWidget {
  const _OrderBookRow({required this.entry, required this.order, this.currentUserId});
  final OrderBookEntry entry;
  final OrderModel order;
  final String? currentUserId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canBuy = order.userId != currentUserId;

    return ListTile(
      onTap: canBuy
          ? () => BuySheet.show(context, order)
          : null,
      title: Row(children: [
        Expanded(
          child: Text(
            '${entry.pricePerShare} coin',
            style: AppTextStyles.titleMedium.copyWith(color: AppColors.primary600),
          ),
        ),
        Expanded(
          child: Text(
            entry.availableShares.toStringAsFixed(2),
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyLarge,
          ),
        ),
        Expanded(
          child: Text(
            '${entry.orderCount} emir',
            textAlign: TextAlign.right,
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondaryLight),
          ),
        ),
      ]),
      trailing: canBuy
          ? const Icon(Icons.shopping_cart_outlined, size: 18, color: AppColors.primary600)
          : null,
    );
  }
}

class _MyOrderTile extends ConsumerWidget {
  const _MyOrderTile({required this.order});
  final OrderModel order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoading = ref.watch(marketProvider).isLoading;

    return ListTile(
      title: Text(
        '${order.outcome == "yes" ? "EVET" : "HAYIR"} — '
        '${order.sharesAvailable.toStringAsFixed(2)} pay @ ${order.pricePerShare} coin',
        style: AppTextStyles.bodyMedium,
      ),
      subtitle: Text(
        'Doldu: ${order.sharesFilled.toStringAsFixed(2)} / ${order.sharesTotal.toStringAsFixed(2)}',
        style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondaryLight),
      ),
      trailing: IconButton(
        icon: const Icon(Icons.cancel_outlined, color: AppColors.danger),
        onPressed: isLoading
            ? null
            : () async {
                final ok = await ref.read(marketProvider.notifier).cancelSellOrder(order.id);
                if (!context.mounted) return;
                if (!ok) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(ref.read(marketProvider).error ?? 'Hata'),
                      backgroundColor: AppColors.danger,
                    ),
                  );
                }
              },
      ),
    );
  }
}
