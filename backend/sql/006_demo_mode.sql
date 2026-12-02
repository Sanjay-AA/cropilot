-- Phase: Demo Mode isolated tables (never mixed with real user tables).
-- Run this in the Supabase SQL editor, then run: python scripts/seed_demo.py

create table if not exists public.demo_farms (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null,
  name text not null,
  location text,
  latitude double precision,
  longitude double precision,
  total_area double precision,
  area_unit text not null default 'acres',
  farm_type text,
  scenario text not null default 'normal' check (scenario in ('dry_spell', 'rainy_week', 'normal')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.demo_plots (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null,
  farm_id uuid not null references public.demo_farms(id) on delete cascade,
  name text not null,
  crop text not null,
  area double precision not null,
  area_unit text not null default 'acres',
  growth_stage text not null,
  sowing_date date,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.demo_irrigation_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null,
  farm_id uuid not null references public.demo_farms(id) on delete cascade,
  plot_id uuid references public.demo_plots(id) on delete set null,
  irrigated_at timestamptz not null default now(),
  litres double precision,
  minutes double precision,
  method text,
  note text,
  created_at timestamptz not null default now()
);

create table if not exists public.demo_irrigation_settings (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null,
  farm_id uuid not null references public.demo_farms(id) on delete cascade,
  plot_id uuid references public.demo_plots(id) on delete cascade,
  soil_type text not null default 'loam' check (soil_type in ('sand', 'loam', 'clay')),
  irrigation_method text not null default 'drip' check (irrigation_method in ('drip', 'sprinkler', 'flood', 'none')),
  flow_rate_lpm double precision,
  updated_at timestamptz not null default now()
);

create table if not exists public.demo_irrigation_reminders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null,
  farm_id uuid not null references public.demo_farms(id) on delete cascade,
  plot_id uuid references public.demo_plots(id) on delete set null,
  title text not null,
  scheduled_time text not null,
  days_of_week text not null default 'Daily',
  enabled boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.demo_scans (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null,
  crop text not null,
  image_path text,
  is_plant_leaf boolean,
  image_quality text,
  visible_symptoms jsonb not null default '[]'::jsonb,
  possible_issues jsonb not null default '[]'::jsonb,
  general_care_tips jsonb not null default '[]'::jsonb,
  see_expert boolean not null default false,
  see_expert_reason text,
  source_label text not null default 'demo',
  is_demo boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.demo_chat_messages (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null,
  conversation_id uuid not null,
  role text not null check (role in ('user', 'assistant')),
  content text not null,
  source_label text,
  created_at timestamptz not null default now()
);

alter table public.demo_farms enable row level security;
alter table public.demo_plots enable row level security;
alter table public.demo_irrigation_logs enable row level security;
alter table public.demo_irrigation_settings enable row level security;
alter table public.demo_irrigation_reminders enable row level security;
alter table public.demo_scans enable row level security;
alter table public.demo_chat_messages enable row level security;

drop policy if exists "demo_farms_own" on public.demo_farms;
create policy "demo_farms_own" on public.demo_farms
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
drop policy if exists "demo_plots_own" on public.demo_plots;
create policy "demo_plots_own" on public.demo_plots
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
drop policy if exists "demo_irrigation_logs_own" on public.demo_irrigation_logs;
create policy "demo_irrigation_logs_own" on public.demo_irrigation_logs
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
drop policy if exists "demo_irrigation_settings_own" on public.demo_irrigation_settings;
create policy "demo_irrigation_settings_own" on public.demo_irrigation_settings
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
drop policy if exists "demo_irrigation_reminders_own" on public.demo_irrigation_reminders;
create policy "demo_irrigation_reminders_own" on public.demo_irrigation_reminders
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
drop policy if exists "demo_scans_own" on public.demo_scans;
create policy "demo_scans_own" on public.demo_scans
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
drop policy if exists "demo_chat_messages_own" on public.demo_chat_messages;
create policy "demo_chat_messages_own" on public.demo_chat_messages
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

grant select, insert, update, delete on
  public.demo_farms,
  public.demo_plots,
  public.demo_irrigation_logs,
  public.demo_irrigation_settings,
  public.demo_irrigation_reminders,
  public.demo_scans,
  public.demo_chat_messages
to authenticated;
