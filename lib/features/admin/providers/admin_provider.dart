import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../proposals/data/models/proposal_model.dart';

class AdminState {
  const AdminState({this.isLoading = false, this.error});
  final bool isLoading;
  final String? error;
  AdminState copyWith({bool? isLoading, String? error}) =>
      AdminState(isLoading: isLoading ?? this.isLoading, error: error);
}

class AdminNotifier extends StateNotifier<AdminState> {
  AdminNotifier() : super(const AdminState());

  // ── Events ──────────────────────────────────────────
  Future<bool> createEvent({
    required String title,
    required String description,
    required String category,
    required DateTime closesAt,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final user = Supabase.instance.client.auth.currentUser;
      await Supabase.instance.client.from('events').insert({
        'title':       title.trim(),
        'description': description.trim(),
        'category':    category,
        'closes_at':   closesAt.toIso8601String(),
        'created_by':  user?.id,
      });
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<bool> resolveEvent(String eventId, String outcome) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final resp = await Supabase.instance.client.functions.invoke(
        'resolve_event',
        body: {'event_id': eventId, 'outcome': outcome},
      );
      if (resp.status != 200) {
        state = state.copyWith(isLoading: false,
            error: resp.data?['error']?.toString() ?? 'Hata');
        return false;
      }
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<bool> cancelEvent(String eventId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final resp = await Supabase.instance.client.functions.invoke(
        'cancel_event',
        body: {'event_id': eventId},
      );
      if (resp.status != 200) {
        state = state.copyWith(isLoading: false,
            error: resp.data?['error']?.toString() ?? 'Hata');
        return false;
      }
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  // ── Proposals ───────────────────────────────────────
  Future<bool> approveProposal(String proposalId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final user = Supabase.instance.client.auth.currentUser;
      await Supabase.instance.client.from('proposals').update({
        'status':      'approved',
        'reviewed_by': user?.id,
        'reviewed_at': DateTime.now().toIso8601String(),
      }).eq('id', proposalId);

      // Give reward to proposer
      final proposal = await Supabase.instance.client
          .from('proposals').select('user_id').eq('id', proposalId).single();
      final userId = proposal['user_id'] as String;
      final userRow = await Supabase.instance.client
          .from('users').select('coins').eq('id', userId).single();
      final newCoins = (userRow['coins'] as int) + 100;
      await Supabase.instance.client
          .from('users').update({'coins': newCoins}).eq('id', userId);
      await Supabase.instance.client.from('coin_transactions').insert({
        'user_id':       userId,
        'type':          'proposal_approved',
        'amount':        100,
        'balance_after': newCoins,
        'ref_id':        proposalId,
        'note':          'Öneri onaylandı',
      });

      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<bool> rejectProposal(String proposalId, {String? note}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final user = Supabase.instance.client.auth.currentUser;
      await Supabase.instance.client.from('proposals').update({
        'status':      'rejected',
        'admin_note':  note,
        'reviewed_by': user?.id,
        'reviewed_at': DateTime.now().toIso8601String(),
      }).eq('id', proposalId);
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  // ── Reports ─────────────────────────────────────────
  Future<bool> markReportReviewed(String reportId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await Supabase.instance.client
          .from('reports').update({'is_reviewed': true}).eq('id', reportId);
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }
}

final adminProvider =
    StateNotifierProvider<AdminNotifier, AdminState>((_) => AdminNotifier());

// Pending proposals
final pendingProposalsProvider = StreamProvider<List<ProposalModel>>((ref) {
  return Supabase.instance.client
      .from('proposals')
      .stream(primaryKey: ['id'])
      .eq('status', 'pending')
      .order('upvote_count', ascending: false)
      .map((rows) => rows.map(ProposalModel.fromJson).toList());
});

// Unreviewed reports
final unreviewedReportsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return await Supabase.instance.client
      .from('reports')
      .select('*')
      .eq('is_reviewed', false)
      .order('created_at', ascending: false)
      .limit(50);
});

// All events for admin management
final allEventsAdminProvider = StreamProvider<List<Map<String, dynamic>>>((ref) {
  return Supabase.instance.client
      .from('events')
      .stream(primaryKey: ['id'])
      .order('created_at', ascending: false)
      .map((rows) => rows.cast<Map<String, dynamic>>());
});
