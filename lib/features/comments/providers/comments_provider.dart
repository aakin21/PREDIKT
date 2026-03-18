import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/models/comment_model.dart';

// Top-level comments for an event (no replies in list — replies loaded separately)
final commentsProvider = StreamProvider.family<List<CommentModel>, String>((ref, eventId) {
  return Supabase.instance.client
      .from('comments')
      .stream(primaryKey: ['id'])
      .eq('event_id', eventId)
      .eq('is_deleted', false)
      .order('created_at', ascending: true)
      .map((rows) => rows.map(CommentModel.fromJson).toList());
});

class CommentNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> post({
    required String eventId,
    required String body,
    String? parentId,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) throw Exception('Giriş yapmalısın');
      if (body.trim().length > 280) throw Exception('En fazla 280 karakter');
      await Supabase.instance.client.from('comments').insert({
        'event_id':  eventId,
        'user_id':   user.id,
        'body':      body.trim(),
        'parent_id': parentId,
      });
    });
  }

  Future<void> softDelete(String commentId) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await Supabase.instance.client
          .from('comments')
          .update({'is_deleted': true})
          .eq('id', commentId);
    });
  }

  Future<void> toggleLike(String commentId, bool isLiked) async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    if (isLiked) {
      await Supabase.instance.client
          .from('comment_likes')
          .delete()
          .eq('user_id', user.id)
          .eq('comment_id', commentId);
      final current = await Supabase.instance.client
          .from('comments').select('like_count').eq('id', commentId).single();
      final newCount = ((current['like_count'] as int) - 1).clamp(0, 999999);
      await Supabase.instance.client
          .from('comments').update({'like_count': newCount}).eq('id', commentId);
    } else {
      await Supabase.instance.client
          .from('comment_likes')
          .insert({'user_id': user.id, 'comment_id': commentId});
      final current = await Supabase.instance.client
          .from('comments').select('like_count').eq('id', commentId).single();
      await Supabase.instance.client
          .from('comments')
          .update({'like_count': (current['like_count'] as int) + 1})
          .eq('id', commentId);
    }
  }
}

final commentNotifierProvider =
    AsyncNotifierProvider<CommentNotifier, void>(CommentNotifier.new);

// User's liked comment IDs for an event
final myLikedCommentIdsProvider = FutureProvider.family<Set<String>, String>((ref, eventId) async {
  final user = Supabase.instance.client.auth.currentUser;
  if (user == null) return {};
  final rows = await Supabase.instance.client
      .from('comment_likes')
      .select('comment_id')
      .eq('user_id', user.id);
  return rows.map((r) => r['comment_id'] as String).toSet();
});
