-- 002_rls_policies.sql
-- Row Level Security policies for all tables

-- ─────────────────────────────────────────────
-- Helper: current user is admin
-- ─────────────────────────────────────────────
create or replace function public.is_admin()
returns boolean language sql security definer stable as $$
  select coalesce(
    (auth.jwt() -> 'app_metadata' ->> 'is_admin')::boolean,
    false
  );
$$;

-- ─────────────────────────────────────────────
-- USERS
-- ─────────────────────────────────────────────
alter table public.users enable row level security;

create policy "users: public read"
  on public.users for select using (true);

create policy "users: own write"
  on public.users for update
  using (auth.uid() = id)
  with check (auth.uid() = id);

create policy "users: insert on signup"
  on public.users for insert
  with check (auth.uid() = id);

-- ─────────────────────────────────────────────
-- EVENTS
-- ─────────────────────────────────────────────
alter table public.events enable row level security;

create policy "events: public read"
  on public.events for select using (true);

create policy "events: admin write"
  on public.events for insert
  with check (public.is_admin());

create policy "events: admin update"
  on public.events for update
  using (public.is_admin());

-- ─────────────────────────────────────────────
-- POSITIONS
-- ─────────────────────────────────────────────
alter table public.positions enable row level security;

create policy "positions: own read"
  on public.positions for select
  using (auth.uid() = user_id);

-- Insert/update handled by edge functions (service role), no user-direct policy needed

-- ─────────────────────────────────────────────
-- PROPOSALS
-- ─────────────────────────────────────────────
alter table public.proposals enable row level security;

create policy "proposals: public read"
  on public.proposals for select using (true);

create policy "proposals: auth insert"
  on public.proposals for insert
  with check (auth.uid() = user_id);

create policy "proposals: admin update"
  on public.proposals for update
  using (public.is_admin());

-- ─────────────────────────────────────────────
-- PROPOSAL VOTES
-- ─────────────────────────────────────────────
alter table public.proposal_votes enable row level security;

create policy "proposal_votes: own read"
  on public.proposal_votes for select
  using (auth.uid() = user_id);

create policy "proposal_votes: auth insert"
  on public.proposal_votes for insert
  with check (auth.uid() = user_id);

create policy "proposal_votes: own delete"
  on public.proposal_votes for delete
  using (auth.uid() = user_id);

-- ─────────────────────────────────────────────
-- COMMENTS
-- ─────────────────────────────────────────────
alter table public.comments enable row level security;

create policy "comments: public read non-deleted"
  on public.comments for select
  using (is_deleted = false or auth.uid() = user_id or public.is_admin());

create policy "comments: auth insert"
  on public.comments for insert
  with check (auth.uid() = user_id);

create policy "comments: own soft delete"
  on public.comments for update
  using (auth.uid() = user_id or public.is_admin())
  with check (auth.uid() = user_id or public.is_admin());

-- ─────────────────────────────────────────────
-- COMMENT LIKES
-- ─────────────────────────────────────────────
alter table public.comment_likes enable row level security;

create policy "comment_likes: public read"
  on public.comment_likes for select using (true);

create policy "comment_likes: auth insert"
  on public.comment_likes for insert
  with check (auth.uid() = user_id);

create policy "comment_likes: own delete"
  on public.comment_likes for delete
  using (auth.uid() = user_id);

-- ─────────────────────────────────────────────
-- REPORTS
-- ─────────────────────────────────────────────
alter table public.reports enable row level security;

create policy "reports: admin read"
  on public.reports for select
  using (public.is_admin());

create policy "reports: auth insert"
  on public.reports for insert
  with check (auth.uid() = reporter_id);

create policy "reports: admin update"
  on public.reports for update
  using (public.is_admin());

-- ─────────────────────────────────────────────
-- COIN TRANSACTIONS
-- ─────────────────────────────────────────────
alter table public.coin_transactions enable row level security;

create policy "coin_transactions: own read"
  on public.coin_transactions for select
  using (auth.uid() = user_id);

-- All inserts via edge functions (service role only)

-- ─────────────────────────────────────────────
-- AD VIEWS
-- ─────────────────────────────────────────────
alter table public.ad_views enable row level security;

create policy "ad_views: own read"
  on public.ad_views for select
  using (auth.uid() = user_id);

-- All inserts via edge functions (service role only)
