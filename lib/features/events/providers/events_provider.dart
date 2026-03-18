import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/models/event_model.dart';

// All open events — realtime stream
final eventsProvider = StreamProvider<List<EventModel>>((ref) {
  return Supabase.instance.client
      .from('events')
      .stream(primaryKey: ['id'])
      .eq('status', 'open')
      .order('created_at', ascending: false)
      .map((rows) => rows.map(EventModel.fromJson).toList());
});

// Featured: single most-traded open event (highest pool total)
final featuredEventProvider = Provider<EventModel?>((ref) {
  final events = ref.watch(eventsProvider).valueOrNull;
  if (events == null || events.isEmpty) return null;
  return events.reduce(
    (a, b) => (a.poolYes + a.poolNo) > (b.poolYes + b.poolNo) ? a : b,
  );
});

// Single event by id
final eventByIdProvider = StreamProvider.family<EventModel?, String>((ref, id) {
  return Supabase.instance.client
      .from('events')
      .stream(primaryKey: ['id'])
      .eq('id', id)
      .map((rows) => rows.isEmpty ? null : EventModel.fromJson(rows.first));
});
