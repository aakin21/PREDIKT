-- 001_initial_schema.sql
-- Core tables for PREDIKT prediction market

-- Enable required extensions
create extension if not exists "uuid-ossp";
create extension if not exists "pgcrypto";

-- ─────────────────────────────────────────────
-- USERS
-- ─────────────────────────────────────────────
create table public.users (
  id            uuid primary key references auth.users(id) on delete cascade,
  username      text not null unique,
  display_name  text,
  avatar_url    text,
  coins         integer not null default 1000 check (coins >= 0),
  streak_count  integer not null default 0,
  last_daily_claim_at  timestamptz,
  last_ad_claim_at     timestamptz,
  ad_claims_today      integer not null default 0,
  is_admin      boolean not null default false,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);

-- ─────────────────────────────────────────────
-- EVENTS
-- ─────────────────────────────────────────────
create type event_status as enum ('open', 'closed', 'resolved', 'cancelled');
create type event_category as enum ('sports', 'politics', 'entertainment', 'technology', 'finance', 'other');

create table public.events (
  id            uuid primary key default uuid_generate_v4(),
  title         text not null,
  description   text,
  category      event_category not null default 'other',
  status        event_status not null default 'open',
  closes_at     timestamptz not null,
  resolves_at   timestamptz,
  resolved_outcome  text,                        -- 'yes' | 'no' | null
  pool_yes      numeric(18,6) not null default 500,
  pool_no       numeric(18,6) not null default 500,
  created_by    uuid references public.users(id),
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);

-- ─────────────────────────────────────────────
-- POSITIONS (bets)
-- ─────────────────────────────────────────────
create type bet_outcome as enum ('yes', 'no');

create table public.positions (
  id            uuid primary key default uuid_generate_v4(),
  user_id       uuid not null references public.users(id) on delete cascade,
  event_id      uuid not null references public.events(id) on delete cascade,
  outcome       bet_outcome not null,
  shares        numeric(18,6) not null check (shares > 0),
  cost_coins    integer not null check (cost_coins > 0),
  is_claimed    boolean not null default false,
  created_at    timestamptz not null default now()
);

create index positions_user_id_idx  on public.positions(user_id);
create index positions_event_id_idx on public.positions(event_id);

-- ─────────────────────────────────────────────
-- PROPOSALS
-- ─────────────────────────────────────────────
create type proposal_status as enum ('pending', 'approved', 'rejected');

create table public.proposals (
  id            uuid primary key default uuid_generate_v4(),
  user_id       uuid not null references public.users(id) on delete cascade,
  title         text not null,
  description   text,
  status        proposal_status not null default 'pending',
  upvote_count  integer not null default 0,
  admin_note    text,
  reviewed_by   uuid references public.users(id),
  reviewed_at   timestamptz,
  created_at    timestamptz not null default now()
);

-- ─────────────────────────────────────────────
-- PROPOSAL VOTES (günlük 3 upvote limiti uygulamada)
-- ─────────────────────────────────────────────
create table public.proposal_votes (
  id            uuid primary key default uuid_generate_v4(),
  user_id       uuid not null references public.users(id) on delete cascade,
  proposal_id   uuid not null references public.proposals(id) on delete cascade,
  created_at    timestamptz not null default now(),
  unique(user_id, proposal_id)
);

-- ─────────────────────────────────────────────
-- COMMENTS
-- ─────────────────────────────────────────────
create table public.comments (
  id            uuid primary key default uuid_generate_v4(),
  event_id      uuid not null references public.events(id) on delete cascade,
  user_id       uuid not null references public.users(id) on delete cascade,
  parent_id     uuid references public.comments(id) on delete cascade,  -- 1 seviye reply
  body          text not null check (char_length(body) <= 280),
  like_count    integer not null default 0,
  is_deleted    boolean not null default false,                          -- soft delete
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);

create index comments_event_id_idx  on public.comments(event_id);
create index comments_parent_id_idx on public.comments(parent_id);

-- ─────────────────────────────────────────────
-- COMMENT LIKES
-- ─────────────────────────────────────────────
create table public.comment_likes (
  id            uuid primary key default uuid_generate_v4(),
  user_id       uuid not null references public.users(id) on delete cascade,
  comment_id    uuid not null references public.comments(id) on delete cascade,
  created_at    timestamptz not null default now(),
  unique(user_id, comment_id)
);

-- ─────────────────────────────────────────────
-- REPORTS
-- ─────────────────────────────────────────────
create type report_target as enum ('comment', 'proposal', 'event');

create table public.reports (
  id            uuid primary key default uuid_generate_v4(),
  reporter_id   uuid not null references public.users(id) on delete cascade,
  target_type   report_target not null,
  target_id     uuid not null,
  reason        text,
  is_reviewed   boolean not null default false,
  created_at    timestamptz not null default now()
);

-- ─────────────────────────────────────────────
-- COIN TRANSACTIONS
-- ─────────────────────────────────────────────
create type coin_tx_type as enum (
  'signup_bonus',
  'daily_claim',
  'ad_reward',
  'streak_bonus',
  'proposal_approved',
  'bet_placed',
  'bet_won',
  'bet_refund',
  'sell_order_filled',
  'buy_order_filled'
);

create table public.coin_transactions (
  id            uuid primary key default uuid_generate_v4(),
  user_id       uuid not null references public.users(id) on delete cascade,
  type          coin_tx_type not null,
  amount        integer not null,                       -- positive = credit, negative = debit
  balance_after integer not null,
  ref_id        uuid,                                   -- event/order/proposal id
  note          text,
  created_at    timestamptz not null default now()
);

create index coin_transactions_user_id_idx on public.coin_transactions(user_id);

-- ─────────────────────────────────────────────
-- AD VIEWS
-- ─────────────────────────────────────────────
create table public.ad_views (
  id            uuid primary key default uuid_generate_v4(),
  user_id       uuid not null references public.users(id) on delete cascade,
  viewed_at     timestamptz not null default now()
);

-- ─────────────────────────────────────────────
-- UPDATED_AT triggers
-- ─────────────────────────────────────────────
create or replace function public.set_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger trg_users_updated_at
  before update on public.users
  for each row execute function public.set_updated_at();

create trigger trg_events_updated_at
  before update on public.events
  for each row execute function public.set_updated_at();

create trigger trg_comments_updated_at
  before update on public.comments
  for each row execute function public.set_updated_at();
