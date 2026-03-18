import { corsHeaders } from '../_shared/cors.ts';
import { getServiceClient, getUserClient, jsonResponse, errorResponse } from '../_shared/supabase.ts';

const DAILY_REWARD   = 20;
const STREAK_BONUS   = 200;
const STREAK_TARGET  = 7;
const COOLDOWN_HOURS = 20; // allow claiming after 20h (not strict 24h)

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
      .select('coins, streak_count, last_daily_claim_at')
      .eq('id', user.id)
      .single();
    if (userErr || !userRow) return errorResponse('User not found', 404);

    const now      = new Date();
    const lastClaim = userRow.last_daily_claim_at ? new Date(userRow.last_daily_claim_at) : null;

    // Check cooldown
    if (lastClaim) {
      const hoursSince = (now.getTime() - lastClaim.getTime()) / (1000 * 60 * 60);
      if (hoursSince < COOLDOWN_HOURS) {
        const nextClaimAt = new Date(lastClaim.getTime() + COOLDOWN_HOURS * 60 * 60 * 1000);
        return errorResponse(`Already claimed. Next claim at ${nextClaimAt.toISOString()}`);
      }
    }

    // Streak logic: consecutive if last claim was within 48h
    let newStreak = 1;
    if (lastClaim) {
      const hoursSince = (now.getTime() - lastClaim.getTime()) / (1000 * 60 * 60);
      newStreak = hoursSince < 48 ? userRow.streak_count + 1 : 1;
    }

    const isStreakBonus = newStreak % STREAK_TARGET === 0;
    const totalReward   = DAILY_REWARD + (isStreakBonus ? STREAK_BONUS : 0);
    const newCoins      = userRow.coins + totalReward;

    await db.from('users').update({
      coins:               newCoins,
      streak_count:        newStreak,
      last_daily_claim_at: now.toISOString(),
    }).eq('id', user.id);

    // Transaction for daily reward
    await db.from('coin_transactions').insert({
      user_id:       user.id,
      type:          'daily_claim',
      amount:        DAILY_REWARD,
      balance_after: userRow.coins + DAILY_REWARD,
      note:          `Daily reward — streak ${newStreak}`,
    });

    // Separate transaction for streak bonus
    if (isStreakBonus) {
      await db.from('coin_transactions').insert({
        user_id:       user.id,
        type:          'streak_bonus',
        amount:        STREAK_BONUS,
        balance_after: newCoins,
        note:          `${STREAK_TARGET}-day streak bonus`,
      });
    }

    return jsonResponse({
      reward:       totalReward,
      streak:       newStreak,
      streak_bonus: isStreakBonus,
      new_balance:  newCoins,
    });
  } catch (e) {
    return errorResponse(`Internal error: ${e.message}`, 500);
  }
});
