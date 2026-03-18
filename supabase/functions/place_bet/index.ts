import { corsHeaders } from '../_shared/cors.ts';
import { getServiceClient, getUserClient, jsonResponse, errorResponse } from '../_shared/supabase.ts';

const HOUSE_EDGE = 0.05;

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: corsHeaders });

  try {
    const authHeader = req.headers.get('Authorization');
    if (!authHeader) return errorResponse('Unauthorized', 401);

    // Get calling user
    const userClient = getUserClient(authHeader);
    const { data: { user }, error: authError } = await userClient.auth.getUser();
    if (authError || !user) return errorResponse('Unauthorized', 401);

    const { event_id, outcome, amount } = await req.json();
    if (!event_id || !outcome || !amount) return errorResponse('event_id, outcome, amount required');
    if (!['yes', 'no'].includes(outcome)) return errorResponse('outcome must be yes or no');
    if (!Number.isInteger(amount) || amount < 1) return errorResponse('amount must be a positive integer');

    const db = getServiceClient();

    // Get user record
    const { data: userRow, error: userErr } = await db
      .from('users').select('coins').eq('id', user.id).single();
    if (userErr || !userRow) return errorResponse('User not found', 404);
    if (userRow.coins < amount) return errorResponse('Insufficient coins');

    // Get event
    const { data: event, error: eventErr } = await db
      .from('events').select('id, status, closes_at, pool_yes, pool_no').eq('id', event_id).single();
    if (eventErr || !event) return errorResponse('Event not found', 404);
    if (event.status !== 'open') return errorResponse('Event is not open');
    if (new Date(event.closes_at) <= new Date()) return errorResponse('Event has closed');

    // AMM CPMM share calculation
    const poolYes = parseFloat(event.pool_yes);
    const poolNo  = parseFloat(event.pool_no);
    const k       = poolYes * poolNo;
    const net     = amount * (1 - HOUSE_EDGE);

    let shares: number;
    let newPoolYes: number;
    let newPoolNo: number;

    if (outcome === 'yes') {
      newPoolNo  = poolNo + net;
      newPoolYes = k / newPoolNo;
      shares     = poolYes - newPoolYes;
    } else {
      newPoolYes = poolYes + net;
      newPoolNo  = k / newPoolYes;
      shares     = poolNo - newPoolNo;
    }

    if (shares <= 0) return errorResponse('Amount too small');

    // Deduct coins from user
    const newCoins = userRow.coins - amount;
    const { error: coinErr } = await db
      .from('users').update({ coins: newCoins }).eq('id', user.id);
    if (coinErr) return errorResponse('Failed to deduct coins');

    // Update event pools
    const { error: poolErr } = await db
      .from('events').update({ pool_yes: newPoolYes, pool_no: newPoolNo }).eq('id', event_id);
    if (poolErr) return errorResponse('Failed to update pools');

    // Upsert position (add to existing shares if user already bet same outcome)
    const { data: existingPos } = await db
      .from('positions')
      .select('id, shares, cost_coins')
      .eq('user_id', user.id)
      .eq('event_id', event_id)
      .eq('outcome', outcome)
      .maybeSingle();

    if (existingPos) {
      await db.from('positions').update({
        shares:     existingPos.shares + shares,
        cost_coins: existingPos.cost_coins + amount,
      }).eq('id', existingPos.id);
    } else {
      await db.from('positions').insert({
        user_id:    user.id,
        event_id:   event_id,
        outcome:    outcome,
        shares:     shares,
        cost_coins: amount,
      });
    }

    // Record transaction
    await db.from('coin_transactions').insert({
      user_id:       user.id,
      type:          'bet_placed',
      amount:        -amount,
      balance_after: newCoins,
      ref_id:        event_id,
      note:          `Bet ${amount} coins on ${outcome}`,
    });

    return jsonResponse({
      shares_received: shares,
      coins_spent:     amount,
      new_balance:     newCoins,
      pool_yes:        newPoolYes,
      pool_no:         newPoolNo,
    });
  } catch (e) {
    return errorResponse(`Internal error: ${e.message}`, 500);
  }
});
