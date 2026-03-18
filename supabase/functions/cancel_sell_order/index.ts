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

    const { order_id } = await req.json();
    if (!order_id) return errorResponse('order_id required');

    const db = getServiceClient();

    const { data: order, error: orderErr } = await db
      .from('orders')
      .select('id, user_id, status')
      .eq('id', order_id)
      .single();
    if (orderErr || !order) return errorResponse('Order not found', 404);
    if (order.user_id !== user.id) return errorResponse('Not your order', 403);
    if (!['open', 'partially_filled'].includes(order.status))
      return errorResponse('Order cannot be cancelled');

    await db.from('orders').update({ status: 'cancelled' }).eq('id', order_id);

    return jsonResponse({ cancelled: true, order_id });
  } catch (e) {
    return errorResponse(`Internal error: ${e.message}`, 500);
  }
});
