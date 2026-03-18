import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MarketState {
  const MarketState({this.isLoading = false, this.error});
  final bool isLoading;
  final String? error;

  MarketState copyWith({bool? isLoading, String? error}) =>
      MarketState(isLoading: isLoading ?? this.isLoading, error: error);
}

class MarketNotifier extends StateNotifier<MarketState> {
  MarketNotifier() : super(const MarketState());

  Future<bool> createSellOrder({
    required String eventId,
    required String outcome,
    required double shares,
    required int pricePerShare,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final resp = await Supabase.instance.client.functions.invoke(
        'create_sell_order',
        body: {
          'event_id':        eventId,
          'outcome':         outcome,
          'shares':          shares,
          'price_per_share': pricePerShare,
        },
      );
      if (resp.status != 200) {
        state = state.copyWith(isLoading: false, error: resp.data?['error']?.toString() ?? 'Hata');
        return false;
      }
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<bool> cancelSellOrder(String orderId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final resp = await Supabase.instance.client.functions.invoke(
        'cancel_sell_order',
        body: {'order_id': orderId},
      );
      if (resp.status != 200) {
        state = state.copyWith(isLoading: false, error: resp.data?['error']?.toString() ?? 'Hata');
        return false;
      }
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<bool> buyShares({
    required String orderId,
    required double shares,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final resp = await Supabase.instance.client.functions.invoke(
        'buy_shares',
        body: {'order_id': orderId, 'shares': shares},
      );
      if (resp.status != 200) {
        state = state.copyWith(isLoading: false, error: resp.data?['error']?.toString() ?? 'Hata');
        return false;
      }
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }
}

final marketProvider = StateNotifierProvider<MarketNotifier, MarketState>(
  (_) => MarketNotifier(),
);
