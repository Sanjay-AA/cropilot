-- =============================================================================
-- CROPILOT - Phase 7 Migration: NeuroIrrigation Logs, Settings, and Reminders
-- Run this in Supabase Dashboard -> SQL Editor.
-- =============================================================================

-- 1. IRRIGATION LOGS (farmer-entered irrigation records)
create table if not exists public.irrigation_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  farm_id uuid not null references public.farms (id) on delete cascade,
  plot_id uuid references public.plots (id) on delete set null,
  irrigated_at timestamptz not null default now(),
  litres double precision,
  minutes double precision,
  method text,
  note text,
  created_at timestamptz not null default now()
);

create index if not exists idx_irrigation_logs_user_date
  on public.irrigation_logs (user_id, irrigated_at desc);

alter table public.irrigation_logs enable row level security;

drop policy if exists "Users can view own irrigation logs" on public.irrigation_logs;
create policy "Users can view own irrigation logs"
  on public.irrigation_logs for select
  using (auth.uid() = user_id);

drop policy if exists "Users can insert own irrigation logs" on public.irrigation_logs;
create policy "Users can insert own irrigation logs"
  on public.irrigation_logs for insert
  with check (auth.uid() = user_id);

drop policy if exists "Users can update own irrigation logs" on public.irrigation_logs;
create policy "Users can update own irrigation logs"
  on public.irrigation_logs for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "Users can delete own irrigation logs" on public.irrigation_logs;
create policy "Users can delete own irrigation logs"
  on public.irrigation_logs for delete
  using (auth.uid() = user_id);

grant select, insert, update, delete on table public.irrigation_logs to authenticated;

-- 2. IRRIGATION SETTINGS (per farm or plot)
create table if not exists public.irrigation_settings (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  farm_id uuid not null references public.farms (id) on delete cascade,
  plot_id uuid references public.plots (id) on delete cascade,
  soil_type text not null default 'loam' check (soil_type in ('sand', 'loam', 'clay')),
  irrigation_method text not null default 'drip' check (irrigation_method in ('drip', 'sprinkler', 'flood', 'none')),
  flow_rate_lpm double precision,
  updated_at timestamptz not null default now()
);

create unique index if not exists idx_irrigation_settings_farm_unique
  on public.irrigation_settings (user_id, farm_id)
  where plot_id is null;

create unique index if not exists idx_irrigation_settings_plot_unique
  on public.irrigation_settings (user_id, plot_id)
  where plot_id is not null;

alter table public.irrigation_settings enable row level security;

drop policy if exists "Users can view own irrigation settings" on public.irrigation_settings;
create policy "Users can view own irrigation settings"
  on public.irrigation_settings for select
  using (auth.uid() = user_id);

drop policy if exists "Users can insert own irrigation settings" on public.irrigation_settings;
create policy "Users can insert own irrigation settings"
  on public.irrigation_settings for insert
  with check (auth.uid() = user_id);

drop policy if exists "Users can update own irrigation settings" on public.irrigation_settings;
create policy "Users can update own irrigation settings"
  on public.irrigation_settings for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "Users can delete own irrigation settings" on public.irrigation_settings;
create policy "Users can delete own irrigation settings"
  on public.irrigation_settings for delete
  using (auth.uid() = user_id);

grant select, insert, update, delete on table public.irrigation_settings to authenticated;

-- 3. IRRIGATION REMINDERS (schedule)
create table if not exists public.irrigation_reminders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  farm_id uuid not null references public.farms (id) on delete cascade,
  plot_id uuid references public.plots (id) on delete set null,
  title text not null,
  scheduled_time text not null,
  days_of_week text not null default 'Daily',
  enabled boolean not null default true,
  created_at timestamptz not null default now()
);

create index if not exists idx_irrigation_reminders_user
  on public.irrigation_reminders (user_id, created_at desc);

alter table public.irrigation_reminders enable row level security;

drop policy if exists "Users can view own irrigation reminders" on public.irrigation_reminders;
create policy "Users can view own irrigation reminders"
  on public.irrigation_reminders for select
  using (auth.uid() = user_id);

drop policy if exists "Users can insert own irrigation reminders" on public.irrigation_reminders;
create policy "Users can insert own irrigation reminders"
  on public.irrigation_reminders for insert
  with check (auth.uid() = user_id);

drop policy if exists "Users can update own irrigation reminders" on public.irrigation_reminders;
create policy "Users can update own irrigation reminders"
  on public.irrigation_reminders for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "Users can delete own irrigation reminders" on public.irrigation_reminders;
create policy "Users can delete own irrigation reminders"
  on public.irrigation_reminders for delete
  using (auth.uid() = user_id);

grant select, insert, update, delete on table public.irrigation_reminders to authenticated;

notify pgrst, 'reload schema';
