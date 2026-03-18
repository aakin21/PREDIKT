-- 003_pg_cron_setup.sql
-- Automated event lifecycle via pg_cron (every 5 minutes)

-- pg_cron extension must be enabled in Supabase dashboard:
-- Database → Extensions → pg_cron

-- ─────────────────────────────────────────────
-- Function: close expired open events
-- ─────────────────────────────────────────────
create or replace function public.close_expired_events()
returns void language plpgsql security definer as $$
begin
  update public.events
  set
    status     = 'closed',
    updated_at = now()
  where
    status    = 'open'
    and closes_at <= now();
end;
$$;

-- ─────────────────────────────────────────────
-- pg_cron job: run every 5 minutes
-- ─────────────────────────────────────────────
-- NOTE: pg_cron requires the cron schema. Run this after enabling the extension.
-- The job name must be unique; re-running this migration is idempotent via the
-- delete+insert pattern below.

select cron.unschedule('close-expired-events') where exists (
  select 1 from cron.job where jobname = 'close-expired-events'
);

select cron.schedule(
  'close-expired-events',
  '*/5 * * * *',
  $$ select public.close_expired_events(); $$
);

-- ─────────────────────────────────────────────
-- Function: reset daily ad claim counters at midnight UTC
-- ─────────────────────────────────────────────
create or replace function public.reset_daily_ad_claims()
returns void language plpgsql security definer as $$
begin
  update public.users
  set ad_claims_today = 0
  where ad_claims_today > 0;
end;
$$;

select cron.unschedule('reset-daily-ad-claims') where exists (
  select 1 from cron.job where jobname = 'reset-daily-ad-claims'
);

select cron.schedule(
  'reset-daily-ad-claims',
  '0 0 * * *',
  $$ select public.reset_daily_ad_claims(); $$
);
