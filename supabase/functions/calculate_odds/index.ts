import { corsHeaders } from '../_shared/cors.ts';
import { getServiceClient, jsonResponse, errorResponse } from '../_shared/supabase.ts';

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: corsHeaders });

  try {
    const url      = new URL(req.url);
    const event_id = url.searchParams.get('event_id');
    if (!event_id) return errorResponse('event_id query param required');

    const db = getServiceClient();

    const { data: event, error } = await db
      .from('events')
      .select('id, pool_yes, pool_no, status')
      .eq('id', event_id)
      .single();
    if (error || !event) return errorResponse('Event not found', 404);

    const poolYes = parseFloat(event.pool_yes);
    const poolNo  = parseFloat(event.pool_no);
    const total   = poolYes + poolNo;

    // In CPMM: price of YES = pool_no / total (more NO liquidity = YES is more likely)
    const prob_yes = poolNo  / total;
    const prob_no  = poolYes / total;

    // Estimated shares for a 100-coin bet (for display)
    const HOUSE_EDGE = 0.05;
    const sampleBet  = 100;
    const net        = sampleBet * (1 - HOUSE_EDGE);
    const k          = poolYes * poolNo;

    const newPoolNo_yes   = poolNo + net;
    const shares_for_yes  = poolYes - k / newPoolNo_yes;

    const newPoolYes_no   = poolYes + net;
    const shares_for_no   = poolNo  - k / newPoolYes_no;

    return jsonResponse({
      event_id,
      pool_yes:           poolYes,
      pool_no:            poolNo,
      prob_yes:           prob_yes,
      prob_no:            prob_no,
      prob_yes_pct:       Math.round(prob_yes * 100),
      prob_no_pct:        Math.round(prob_no  * 100),
      sample_bet:         sampleBet,
      sample_shares_yes:  shares_for_yes,
      sample_shares_no:   shares_for_no,
    });
  } catch (e) {
    return errorResponse(`Internal error: ${e.message}`, 500);
  }
});
