import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/models/event_model.dart';

// Search query state
final searchQueryProvider = StateProvider<String>((_) => '');

// Selected category filter (null = all)
final selectedCategoryProvider = StateProvider<String?>((_) => null);

// Debounced explore results
final exploreResultsProvider = FutureProvider<List<EventModel>>((ref) async {
  final query    = ref.watch(searchQueryProvider).trim().toLowerCase();
  final category = ref.watch(selectedCategoryProvider);

  var builder = Supabase.instance.client
      .from('events')
      .select()
      .order('created_at', ascending: false)
      .limit(100);

  if (category != null) {
    builder = builder.eq('category', category) as dynamic;
  }

  final rows = await builder;
  final events = (rows as List).map((r) => EventModel.fromJson(r)).toList();

  if (query.isEmpty) return events;

  return events
      .where((e) => e.title.toLowerCase().contains(query) ||
          (e.description?.toLowerCase().contains(query) ?? false))
      .toList();
});
