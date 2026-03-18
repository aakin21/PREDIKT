-- 004_secondary_market.sql
-- CLOB order book for secondary market (Ek A)
-- Users trade shares with each other before event resolution.
-- AMM pools are NOT affected. House edge does NOT apply here.

-- ─────────────────────────────────────────────
-- ORDERS
-- ─────────────────────────────────────────────
create type order_side   as enum ('sell', 'buy');
create type order_status as enum ('open', 'partially_filled', 'filled', 'cancelled');

create table public.orders (
  id              uuid primary key default uuid_generate_v4(),
  event_id        uuid not null references public.events(id) on delete cascade,
  user_id         uuid not null references public.users(id) on delete cascade,
  outcome         bet_outcome not null,             -- which outcome's shares
  side            order_side not null,
  price_per_share integer not null check (price_per_share between 1 and 99),  -- in coins
  shares_total    numeric(18,6) not null check (shares_total > 0),
  shares_filled   numeric(18,6) not null default 0,
  status          order_status not null default 'open',
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now()
);

create index orders_event_outcome_idx on public.orders(event_id, outcome, side, status);
create index orders_user_id_idx       on public.orders(user_id);

create trigger trg_orders_updated_at
  before update on public.orders
  for each row execute function public.set_updated_at();

-- ─────────────────────────────────────────────
-- TRADES (filled matches between orders)
-- ─────────────────────────────────────────────
create table public.trades (
  id              uuid primary key default uuid_generate_v4(),
  event_id        uuid not null references public.events(id) on delete cascade,
  sell_order_id   uuid not null references public.orders(id),
  buy_order_id    uuid not null references public.orders(id),
  seller_id       uuid not null references public.users(id),
  buyer_id        uuid not null references public.users(id),
  outcome         bet_outcome not null,
  shares          numeric(18,6) not null check (shares > 0),
  price_per_share integer not null,
  total_coins     integer not null,                 -- shares * price_per_share (rounded)
  created_at      timestamptz not null default now()
);

create index trades_event_id_idx   on public.trades(event_id);
create index trades_seller_id_idx  on public.trades(seller_id);
create index trades_buyer_id_idx   on public.trades(buyer_id);

-- ─────────────────────────────────────────────
-- RLS: ORDERS
-- ─────────────────────────────────────────────
alter table public.orders enable row level security;

create policy "orders: public read open orders"
  on public.orders for select
  using (true);

-- Insert/update via edge functions (service role)

-- ─────────────────────────────────────────────
-- RLS: TRADES
-- ─────────────────────────────────────────────
alter table public.trades enable row level security;

create policy "trades: public read"
  on public.trades for select
  using (true);

-- Insert via edge functions (service role)

-- ─────────────────────────────────────────────
-- Realtime: enable for order book live updates
-- ─────────────────────────────────────────────
alter publication supabase_realtime add table public.orders;
alter publication supabase_realtime add table public.trades;
