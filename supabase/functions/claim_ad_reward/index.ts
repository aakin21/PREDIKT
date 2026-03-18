import { corsHeaders } from '../_shared/cors.ts';
import { getServiceClient, getUserClient, jsonResponse, errorResponse } from '../_shared/supabase.ts';

const AD_REWARD    = 50;
const MAX_PER_DAY  = 5;

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: corsHeaders });

  try {
    const authHeader = req.headers.get('Authorization');
    if (!authHeader) return errorResponse('Unauthorized', 401);

    const userClient = getUserClient(authHeader);
    const { data: { user }, error: authError } = await userClient.auth.getUser();
    if (authError || !user) return errorResponse('Unauthorized', 401);

    const db = getServiceClient();

    const { data: userRow, error: userErr } = await db
      .from('users')
      .select('coins, ad_claims_today, last_ad_claim_at')
      .eq('id', user.id)
      .single();
    if (userErr || !userRow) return errorResponse('User not found', 404);

    // Reset counter if last claim was on a different UTC day
    let adClaimsToday = userRow.ad_claims_today;
    if (userRow.last_ad_claim_at) {
      const lastDate = new Date(userRow.last_ad_claim_at).toISOString().slice(0, 10);
      const today    = new Date().toISOString().slice(0, 10);
      if (lastDate !== today) adClaimsToday = 0;
    }

    if (adClaimsToday >= MAX_PER_DAY) {
      return errorResponse(`Daily ad limit reached (${MAX_PER_DAY}/day)`);
    }

    const newCoins        = userRow.coins + AD_REWARD;
    const newAdClaims     = adClaimsToday + 1;

    await db.from('users').update({
      coins:            newCoins,
      ad_claims_today:  newAdClaims,
      last_ad_claim_at: new Date().toISOString(),
    }).eq('id', user.id);

    await db.from('ad_views').insert({ user_id: user.id });

    await db.from('coin_transactions').insert({
      user_id:       user.id,
      type:          'ad_reward',
      amount:        AD_REWARD,
      balance_after: newCoins,
      note:          `Ad reward (${newAdClaims}/${MAX_PER_DAY} today)`,
    });

    return jsonResponse({
      reward:          AD_REWARD,
      ad_claims_today: newAdClaims,
      remaining_today: MAX_PER_DAY - newAdClaims,
      new_balance:     newCoins,
    });
  } catch (e) {
    return errorResponse(`Internal error: ${e.message}`, 500);
  }
});
