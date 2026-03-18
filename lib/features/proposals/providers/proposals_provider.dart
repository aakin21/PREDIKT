import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/models/proposal_model.dart';
import '../../auth/providers/auth_provider.dart';

// All proposals sorted by votes
final proposalsProvider = StreamProvider<List<ProposalModel>>((ref) {
  return Supabase.instance.client
      .from('proposals')
      .stream(primaryKey: ['id'])
      .order('upvote_count', ascending: false)
      .map((rows) => rows.map(ProposalModel.fromJson).toList());
});

// IDs that current user has voted on
final myVotedProposalIdsProvider = FutureProvider<Set<String>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return {};
  final rows = await Supabase.instance.client
      .from('proposal_votes')
      .select('proposal_id')
      .eq('user_id', user.id);
  return rows.map((r) => r['proposal_id'] as String).toSet();
});

class ProposalNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> submit({required String title, String? description}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) throw Exception('Giriş yapmalısın');
      await Supabase.instance.client.from('proposals').insert({
        'user_id':     user.id,
        'title':       title.trim(),
        'description': description?.trim(),
      });
    });
  }

  Future<void> vote(String proposalId) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) throw Exception('Giriş yapmalısın');

      // Check daily vote limit (3/day)
      final today = DateTime.now().toIso8601String().substring(0, 10);
      final todayVotes = await Supabase.instance.client
          .from('proposal_votes')
          .select('id')
          .eq('user_id', user.id)
          .gte('created_at', '${today}T00:00:00Z');
      if (todayVotes.length >= 3) throw Exception('Günlük 3 oy hakkını kullandın');

      await Supabase.instance.client
          .from('proposal_votes')
          .insert({'user_id': user.id, 'proposal_id': proposalId});

      // Increment count
      final current = await Supabase.instance.client
          .from('proposals')
          .select('upvote_count')
          .eq('id', proposalId)
          .single();
      await Supabase.instance.client
          .from('proposals')
          .update({'upvote_count': (current['upvote_count'] as int) + 1})
          .eq('id', proposalId);
    });
  }

  Future<void> unvote(String proposalId) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) return;

      await Supabase.instance.client
          .from('proposal_votes')
          .delete()
          .eq('user_id', user.id)
          .eq('proposal_id', proposalId);

      final current = await Supabase.instance.client
          .from('proposals')
          .select('upvote_count')
          .eq('id', proposalId)
          .single();
      final newCount = ((current['upvote_count'] as int) - 1).clamp(0, 999999);
      await Supabase.instance.client
          .from('proposals')
          .update({'upvote_count': newCount})
          .eq('id', proposalId);
    });
  }
}

final proposalNotifierProvider =
    AsyncNotifierProvider<ProposalNotifier, void>(ProposalNotifier.new);
