import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BetState {
  const BetState({
    this.isLoading = false,
    this.error,
    this.lastResult,
  });
  final bool isLoading;
  final String? error;
  final Map<String, dynamic>? lastResult;

  BetState copyWith({bool? isLoading, String? error, Map<String, dynamic>? lastResult}) =>
      BetState(
        isLoading:  isLoading  ?? this.isLoading,
        error:      error,
        lastResult: lastResult ?? this.lastResult,
      );
}

class BetNotifier extends StateNotifier<BetState> {
  BetNotifier() : super(const BetState());

  Future<bool> placeBet({
    required String eventId,
    required String outcome,
    required int amount,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await Supabase.instance.client.functions.invoke(
        'place_bet',
        body: {'event_id': eventId, 'outcome': outcome, 'amount': amount},
      );

      if (response.status != 200) {
        final msg = response.data?['error'] ?? 'Bahis yapılamadı';
        state = state.copyWith(isLoading: false, error: msg.toString());
        return false;
      }

      state = state.copyWith(isLoading: false, lastResult: Map<String, dynamic>.from(response.data));
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }
}

final betProvider = StateNotifierProvider<BetNotifier, BetState>((_) => BetNotifier());

// Estimated shares preview (pure calculation, no network)
double estimateShares({
  required double poolYes,
  required double poolNo,
  required String outcome,
  required int amount,
}) {
  const houseEdge = 0.05;
  final net = amount * (1 - houseEdge);
  final k   = poolYes * poolNo;
  if (outcome == 'yes') {
    final newPoolNo = poolNo + net;
    return poolYes - k / newPoolNo;
  } else {
    final newPoolYes = poolYes + net;
    return poolNo - k / newPoolYes;
  }
}
