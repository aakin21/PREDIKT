import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/models/order_model.dart';
import '../../../features/auth/providers/auth_provider.dart';

// Open sell orders for an event+outcome — realtime
final ordersProvider = StreamProvider.family<List<OrderModel>, ({String eventId, String outcome})>(
  (ref, args) {
    return Supabase.instance.client
        .from('orders')
        .stream(primaryKey: ['id'])
        .eq('event_id', args.eventId)
        .eq('outcome', args.outcome)
        .eq('side', 'sell')
        .order('price_per_share', ascending: true)
        .map((rows) => rows
            .map(OrderModel.fromJson)
            .where((o) => o.status == 'open' || o.status == 'partially_filled')
            .toList());
  },
);

// Aggregated order book entries
final orderBookProvider = Provider.family<List<OrderBookEntry>, ({String eventId, String outcome})>(
  (ref, args) {
    final orders = ref.watch(ordersProvider(args)).valueOrNull ?? [];
    final map = <int, ({double shares, int count})>{};
    for (final o in orders) {
      final avail = o.sharesAvailable;
      if (avail <= 0) continue;
      final existing = map[o.pricePerShare];
      map[o.pricePerShare] = existing == null
          ? (shares: avail, count: 1)
          : (shares: existing.shares + avail, count: existing.count + 1);
    }
    return map.entries
        .map((e) => OrderBookEntry(
              pricePerShare:   e.key,
              availableShares: e.value.shares,
              orderCount:      e.value.count,
            ))
        .toList()
      ..sort((a, b) => a.pricePerShare.compareTo(b.pricePerShare));
  },
);

// User's own positions for an event
final myPositionsProvider = StreamProvider.family<Map<String, double>, String>(
  (ref, eventId) {
    final user = ref.watch(currentUserProvider);
    if (user == null) return Stream.value({});
    return Supabase.instance.client
        .from('positions')
        .stream(primaryKey: ['id'])
        .eq('user_id', user.id)
        .eq('event_id', eventId)
        .eq('is_claimed', false)
        .map((rows) {
          final result = <String, double>{};
          for (final r in rows) {
            result[r['outcome'] as String] =
                double.parse(r['shares'].toString());
          }
          return result;
        });
  },
);

// User's open sell orders for an event
final myOrdersProvider = StreamProvider.family<List<OrderModel>, String>(
  (ref, eventId) {
    final user = ref.watch(currentUserProvider);
    if (user == null) return Stream.value([]);
    return Supabase.instance.client
        .from('orders')
        .stream(primaryKey: ['id'])
        .eq('user_id', user.id)
        .eq('event_id', eventId)
        .eq('side', 'sell')
        .order('created_at', ascending: false)
        .map((rows) => rows
            .map(OrderModel.fromJson)
            .where((o) => o.status == 'open' || o.status == 'partially_filled')
            .toList());
  },
);
