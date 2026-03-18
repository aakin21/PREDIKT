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

    const { event_id, outcome, shares, price_per_share } = await req.json();
    if (!event_id || !outcome || !shares || !price_per_share)
      return errorResponse('event_id, outcome, shares, price_per_share required');
    if (!['yes', 'no'].includes(outcome)) return errorResponse('outcome must be yes or no');
    if (typeof shares !== 'number' || shares <= 0) return errorResponse('shares must be positive');
    if (!Number.isInteger(price_per_share) || price_per_share < 1 || price_per_share > 99)
      return errorResponse('price_per_share must be between 1 and 99');

    const db = getServiceClient();

    // Check event is open or closed (can trade before resolution)
    const { data: event, error: eventErr } = await db
      .from('events').select('status').eq('id', event_id).single();
    if (eventErr || !event) return errorResponse('Event not found', 404);
    if (!['open', 'closed'].includes(event.status))
      return errorResponse('Cannot create orders for resolved or cancelled events');

    // Check user's available shares (total - already in open sell orders)
    const { data: position } = await db
      .from('positions')
      .select('shares')
      .eq('user_id', user.id)
      .eq('event_id', event_id)
      .eq('outcome', outcome)
      .eq('is_claimed', false)
      .maybeSingle();

    const ownedShares = position ? parseFloat(position.shares) : 0;

    // Sum shares already locked in open sell orders
    const { data: openOrders } = await db
      .from('orders')
      .select('shares_total, shares_filled')
      .eq('user_id', user.id)
      .eq('event_id', event_id)
      .eq('outcome', outcome)
      .eq('side', 'sell')
      .in('status', ['open', 'partially_filled']);

    const lockedShares = (openOrders ?? []).reduce(
      (sum, o) => sum + (parseFloat(o.shares_total) - parseFloat(o.shares_filled)), 0
    );

    const availableShares = ownedShares - lockedShares;
    if (availableShares < shares) {
      return errorResponse(
        `Insufficient shares. You have ${availableShares.toFixed(6)} available.`
      );
    }

    // Create sell order
    const { data: order, error: orderErr } = await db
      .from('orders')
      .insert({
        event_id,
        user_id:         user.id,
        outcome,
        side:            'sell',
        price_per_share,
        shares_total:    shares,
        shares_filled:   0,
        status:          'open',
      })
      .select('id')
      .single();
    if (orderErr) return errorResponse('Failed to create order');

    return jsonResponse({ order_id: order.id, shares, price_per_share });
  } catch (e) {
    return errorResponse(`Internal error: ${e.message}`, 500);
  }
});
