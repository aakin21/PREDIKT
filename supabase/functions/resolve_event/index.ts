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

    // Admin check via JWT app_metadata
    const jwt = authHeader.replace('Bearer ', '');
    const payload = JSON.parse(atob(jwt.split('.')[1]));
    if (!payload?.app_metadata?.is_admin) return errorResponse('Admin only', 403);

    const { event_id, outcome } = await req.json();
    if (!event_id || !outcome) return errorResponse('event_id and outcome required');
    if (!['yes', 'no'].includes(outcome)) return errorResponse('outcome must be yes or no');

    const db = getServiceClient();

    // Get event
    const { data: event, error: eventErr } = await db
      .from('events').select('id, status, pool_yes, pool_no').eq('id', event_id).single();
    if (eventErr || !event) return errorResponse('Event not found', 404);
    if (event.status !== 'closed') return errorResponse('Event must be closed before resolving');

    const totalPool = parseFloat(event.pool_yes) + parseFloat(event.pool_no);

    // Get all winning positions (not yet claimed)
    const { data: winningPositions, error: posErr } = await db
      .from('positions')
      .select('id, user_id, shares')
      .eq('event_id', event_id)
      .eq('outcome', outcome)
      .eq('is_claimed', false);
    if (posErr) return errorResponse('Failed to fetch positions');

    if (!winningPositions || winningPositions.length === 0) {
      // No winners — just resolve the event
      await db.from('events').update({
        status:           'resolved',
        resolved_outcome: outcome,
      }).eq('id', event_id);
      return jsonResponse({ resolved: true, payouts: 0 });
    }

    // Total winning shares
    const totalWinningShares = winningPositions.reduce(
      (sum, p) => sum + parseFloat(p.shares), 0
    );

    // Pay each winner
    let payoutCount = 0;
    for (const pos of winningPositions) {
      const userShares = parseFloat(pos.shares);
      const payout     = Math.floor((userShares / totalWinningShares) * totalPool);
      if (payout <= 0) continue;

      // Get current user balance
      const { data: userRow } = await db
        .from('users').select('coins').eq('id', pos.user_id).single();
      if (!userRow) continue;

      const newBalance = userRow.coins + payout;

      await db.from('users').update({ coins: newBalance }).eq('id', pos.user_id);
      await db.from('positions').update({ is_claimed: true }).eq('id', pos.id);
      await db.from('coin_transactions').insert({
        user_id:       pos.user_id,
        type:          'bet_won',
        amount:        payout,
        balance_after: newBalance,
        ref_id:        event_id,
        note:          `Won bet on ${outcome} — event resolved`,
      });
      payoutCount++;
    }

    // Mark all losing positions as claimed too (no payout)
    await db.from('positions')
      .update({ is_claimed: true })
      .eq('event_id', event_id)
      .neq('outcome', outcome)
      .eq('is_claimed', false);

    // Resolve event
    await db.from('events').update({
      status:           'resolved',
      resolved_outcome: outcome,
    }).eq('id', event_id);

    return jsonResponse({ resolved: true, payouts: payoutCount, total_pool: totalPool });
  } catch (e) {
    return errorResponse(`Internal error: ${e.message}`, 500);
  }
});
