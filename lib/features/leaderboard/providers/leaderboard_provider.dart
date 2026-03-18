import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../auth/data/models/user_model.dart';

final leaderboardProvider = FutureProvider<List<UserModel>>((ref) async {
  final rows = await Supabase.instance.client
      .from('users')
      .select('id, username, display_name, avatar_url, coins, streak_count, is_admin')
      .order('coins', ascending: false)
      .limit(100);
  return rows.map(UserModel.fromJson).toList();
});
