import { corsHeaders } from '../_shared/cors.ts';
import { getServiceClient, getUserClient, jsonResponse, errorResponse } from '../_shared/supabase.ts';

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: corsHeaders });

  try {
    const authHeader = req.headers.get('Authorization');
    if (!authHeader) return errorResponse('Unauthorized', 401);

    const userClient = getUserClient(authHeader);
    const { data: { user }, error: authError } = await userClient.auth.getUser();
    if (authError || !user) return errorResponse('Unauthorized', 401);

    const jwt = authHeader.replace('Bearer ', '');
    const payload = JSON.parse(atob(jwt.split('.')[1]));
    if (!payload?.app_metadata?.is_admin) return errorResponse('Admin only', 403);

    const { event_id } = await req.json();
    if (!event_id) return errorResponse('event_id required');

    const db = getServiceClient();

    const { data: event, error: eventErr } = await db
      .from('events').select('id, status').eq('id', event_id).single();
    if (eventErr || !event) return errorResponse('Event not found', 404);
    if (event.status === 'resolved') return errorResponse('Cannot cancel a resolved event');
    if (event.status === 'cancelled') return errorResponse('Event already cancelled');

    // Get all unclaimed positions to refund
    const { data: positions, error: posErr } = await db
      .from('positions')
      .select('id, user_id, cost_coins')
      .eq('event_id', event_id)
      .eq('is_claimed', false);
    if (posErr) return errorResponse('Failed to fetch positions');

    let refundCount = 0;
    for (const pos of positions ?? []) {
      const { data: userRow } = await db
        .from('users').select('coins').eq('id', pos.user_id).single();
      if (!userRow) continue;

      const newBalance = userRow.coins + pos.cost_coins;
      await db.from('users').update({ coins: newBalance }).eq('id', pos.user_id);
      await db.from('positions').update({ is_claimed: true }).eq('id', pos.id);
      await db.from('coin_transactions').insert({
        user_id:       pos.user_id,
        type:          'bet_refund',
        amount:        pos.cost_coins,
        balance_after: newBalance,
        ref_id:        event_id,
        note:          'Event cancelled — refund',
      });
      refundCount++;
    }

    // Cancel open secondary market orders for this event
    await db.from('orders')
      .update({ status: 'cancelled' })
      .eq('event_id', event_id)
      .in('status', ['open', 'partially_filled']);

    await db.from('events').update({ status: 'cancelled' }).eq('id', event_id);

    return jsonResponse({ cancelled: true, refunds: refundCount });
  } catch (e) {
    return errorResponse(`Internal error: ${e.message}`, 500);
  }
});
