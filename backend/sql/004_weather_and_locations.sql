-- =============================================================================
-- CROPILOT - Phase 6 Migration: Farm Coordinates & Weather Alert Dismissals
-- Run this in Supabase Dashboard -> SQL Editor.
-- =============================================================================

-- 1. Add latitude & longitude to public.farms for live weather lookup.
alter table public.farms
  add column if not exists latitude double precision,
  add column if not exists longitude double precision;

-- 2. Store dismissed weather alerts per user.
create table if not exists public.weather_alert_dismissals (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  alert_key text not null,
  dismissed_at timestamptz not null default now(),
  unique (user_id, alert_key)
);

create index if not exists idx_weather_alert_dismissals_user
  on public.weather_alert_dismissals (user_id);

alter table public.weather_alert_dismissals enable row level security;

drop policy if exists "Users can view own alert dismissals" on public.weather_alert_dismissals;
create policy "Users can view own alert dismissals"
  on public.weather_alert_dismissals for select
  using (auth.uid() = user_id);

drop policy if exists "Users can insert own alert dismissals" on public.weather_alert_dismissals;
create policy "Users can insert own alert dismissals"
  on public.weather_alert_dismissals for insert
  with check (auth.uid() = user_id);

drop policy if exists "Users can delete own alert dismissals" on public.weather_alert_dismissals;
create policy "Users can delete own alert dismissals"
  on public.weather_alert_dismissals for delete
  using (auth.uid() = user_id);

grant select, insert, delete on table public.weather_alert_dismissals to authenticated;

notify pgrst, 'reload schema';
