import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_client.dart';

class RealtimeService {
  RealtimeChannel subscribeToEvent(
    String eventId,
    void Function(Map<String, dynamic>) onUpdate,
  ) {
    return supabase
        .channel('event-$eventId')
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'events',
          filter: PostgresChangeFilter(
            type: FilterType.eq,
            column: 'id',
            value: eventId,
          ),
          callback: (payload) => onUpdate(payload.newRecord),
        )
        .subscribe();
  }

  RealtimeChannel subscribeToOrderBook(
    String eventId,
    void Function() onChanged,
  ) {
    return supabase
        .channel('order-book-$eventId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'orders',
          filter: PostgresChangeFilter(
            type: FilterType.eq,
            column: 'event_id',
            value: eventId,
          ),
          callback: (_) => onChanged(),
        )
        .subscribe();
  }
}
