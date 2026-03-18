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

    const { order_id, shares } = await req.json();
    if (!order_id || !shares) return errorResponse('order_id and shares required');
    if (typeof shares !== 'number' || shares <= 0) return errorResponse('shares must be positive');

    const db = getServiceClient();

    // Get order
    const { data: order, error: orderErr } = await db
      .from('orders')
      .select('id, event_id, user_id, outcome, side, price_per_share, shares_total, shares_filled, status')
      .eq('id', order_id)
      .single();
    if (orderErr || !order) return errorResponse('Order not found', 404);
    if (order.side !== 'sell') return errorResponse('Can only buy from sell orders');
    if (!['open', 'partially_filled'].includes(order.status))
      return errorResponse('Order is not available');
    if (order.user_id === user.id) return errorResponse('Cannot buy your own order');

    const remainingShares = parseFloat(order.shares_total) - parseFloat(order.shares_filled);
    if (shares > remainingShares)
      return errorResponse(`Only ${remainingShares.toFixed(6)} shares available in this order`);

    const totalCost = Math.ceil(shares * order.price_per_share);

    // Get buyer balance
    const { data: buyerRow } = await db
      .from('users').select('coins').eq('id', user.id).single();
    if (!buyerRow) return errorResponse('Buyer not found', 404);
    if (buyerRow.coins < totalCost)
      return errorResponse(`Insufficient coins. Need ${totalCost}, have ${buyerRow.coins}`);

    // Get seller balance
    const { data: sellerRow } = await db
      .from('users').select('coins').eq('id', order.user_id).single();
    if (!sellerRow) return errorResponse('Seller not found', 404);

    const buyerNewBalance  = buyerRow.coins  - totalCost;
    const sellerNewBalance = sellerRow.coins + totalCost;

    // Deduct from buyer
    await db.from('users').update({ coins: buyerNewBalance  }).eq('id', user.id);
    // Credit seller
    await db.from('users').update({ coins: sellerNewBalance }).eq('id', order.user_id);

    // Transfer shares: reduce seller's position
    const { data: sellerPos } = await db
      .from('positions')
      .select('id, shares')
      .eq('user_id', order.user_id)
      .eq('event_id', order.event_id)
      .eq('outcome', order.outcome)
      .eq('is_claimed', false)
      .maybeSingle();

    if (sellerPos) {
      const newSellerShares = parseFloat(sellerPos.shares) - shares;
      if (newSellerShares <= 0) {
        await db.from('positions').delete().eq('id', sellerPos.id);
      } else {
        await db.from('positions').update({ shares: newSellerShares }).eq('id', sellerPos.id);
      }
    }

    // Add shares to buyer
    const { data: buyerPos } = await db
      .from('positions')
      .select('id, shares')
      .eq('user_id', user.id)
      .eq('event_id', order.event_id)
      .eq('outcome', order.outcome)
      .eq('is_claimed', false)
      .maybeSingle();

    if (buyerPos) {
      await db.from('positions').update({
        shares: parseFloat(buyerPos.shares) + shares,
      }).eq('id', buyerPos.id);
    } else {
      await db.from('positions').insert({
        user_id:    user.id,
        event_id:   order.event_id,
        outcome:    order.outcome,
        shares:     shares,
        cost_coins: totalCost,
      });
    }

    // Update order
    const newFilled     = parseFloat(order.shares_filled) + shares;
    const newOrderStatus = newFilled >= parseFloat(order.shares_total) ? 'filled' : 'partially_filled';
    await db.from('orders').update({
      shares_filled: newFilled,
      status:        newOrderStatus,
    }).eq('id', order_id);

    // Record trade
    const { data: trade } = await db
      .from('trades')
      .insert({
        event_id:        order.event_id,
        sell_order_id:   order_id,
        buy_order_id:    order_id, // same order for CLOB fill
        seller_id:       order.user_id,
        buyer_id:        user.id,
        outcome:         order.outcome,
        shares:          shares,
        price_per_share: order.price_per_share,
        total_coins:     totalCost,
      })
      .select('id')
      .single();

    // Coin transactions
    await db.from('coin_transactions').insert([
      {
        user_id:       user.id,
        type:          'buy_order_filled',
        amount:        -totalCost,
        balance_after: buyerNewBalance,
        ref_id:        order.event_id,
        note:          `Bought ${shares} ${order.outcome} shares @ ${order.price_per_share}`,
      },
      {
        user_id:       order.user_id,
        type:          'sell_order_filled',
        amount:        totalCost,
        balance_after: sellerNewBalance,
        ref_id:        order.event_id,
        note:          `Sold ${shares} ${order.outcome} shares @ ${order.price_per_share}`,
      },
    ]);

    return jsonResponse({
      trade_id:      trade?.id,
      shares_bought: shares,
      total_cost:    totalCost,
      new_balance:   buyerNewBalance,
    });
  } catch (e) {
    return errorResponse(`Internal error: ${e.message}`, 500);
  }
});
