import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DailyRewardNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<Map<String, dynamic>?> claimDaily() async {
    state = const AsyncLoading();
    Map<String, dynamic>? result;
    state = await AsyncValue.guard(() async {
      final resp = await Supabase.instance.client.functions.invoke('claim_daily');
      if (resp.status != 200) {
        throw Exception(resp.data?['error']?.toString() ?? 'Hata');
      }
      result = Map<String, dynamic>.from(resp.data);
    });
    return result;
  }

  Future<Map<String, dynamic>?> claimAdReward() async {
    state = const AsyncLoading();
    Map<String, dynamic>? result;
    state = await AsyncValue.guard(() async {
      final resp = await Supabase.instance.client.functions.invoke('claim_ad_reward');
      if (resp.status != 200) {
        throw Exception(resp.data?['error']?.toString() ?? 'Hata');
      }
      result = Map<String, dynamic>.from(resp.data);
    });
    return result;
  }
}

final dailyRewardProvider =
    AsyncNotifierProvider<DailyRewardNotifier, void>(DailyRewardNotifier.new);
