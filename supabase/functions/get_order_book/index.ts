import { corsHeaders } from '../_shared/cors.ts';
import { getServiceClient, jsonResponse, errorResponse } from '../_shared/supabase.ts';

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: corsHeaders });

  try {
    const url      = new URL(req.url);
    const event_id = url.searchParams.get('event_id');
    const outcome  = url.searchParams.get('outcome');

    if (!event_id || !outcome) return errorResponse('event_id and outcome query params required');
    if (!['yes', 'no'].includes(outcome)) return errorResponse('outcome must be yes or no');

    const db = getServiceClient();

    // Fetch open sell orders, aggregate by price
    const { data: orders, error } = await db
      .from('orders')
      .select('price_per_share, shares_total, shares_filled, user_id')
      .eq('event_id', event_id)
      .eq('outcome', outcome)
      .eq('side', 'sell')
      .in('status', ['open', 'partially_filled'])
      .order('price_per_share', { ascending: true });

    if (error) return errorResponse('Failed to fetch order book');

    // Aggregate: group by price
    const priceMap: Record<number, { total_shares: number; order_count: number }> = {};
    for (const o of orders ?? []) {
      const available = parseFloat(o.shares_total) - parseFloat(o.shares_filled);
      if (available <= 0) continue;
      const price = o.price_per_share;
      if (!priceMap[price]) priceMap[price] = { total_shares: 0, order_count: 0 };
      priceMap[price].total_shares += available;
      priceMap[price].order_count  += 1;
    }

    const asks = Object.entries(priceMap)
      .map(([price, data]) => ({
        price_per_share: parseInt(price),
        available_shares: data.total_shares,
        order_count:      data.order_count,
      }))
      .sort((a, b) => a.price_per_share - b.price_per_share);

    // Recent trades for this event/outcome
    const { data: recentTrades } = await db
      .from('trades')
      .select('shares, price_per_share, total_coins, created_at')
      .eq('event_id', event_id)
      .eq('outcome', outcome)
      .order('created_at', { ascending: false })
      .limit(20);

    return jsonResponse({
      event_id,
      outcome,
      asks,
      recent_trades: recentTrades ?? [],
    });
  } catch (e) {
    return errorResponse(`Internal error: ${e.message}`, 500);
  }
});
