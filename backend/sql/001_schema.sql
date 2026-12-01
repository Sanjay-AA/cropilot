-- =============================================================================
-- CROPILOT - Phase 2 Initial Database Schema & Row Level Security (Supabase)
-- Run this entire script in the Supabase Dashboard -> SQL Editor.
-- =============================================================================

-- Enable UUID generation helper
create extension if not exists "pgcrypto";

-- -----------------------------------------------------------------------------
-- 1. PROFILES
-- One row per authenticated user (linked 1:1 to auth.users).
-- -----------------------------------------------------------------------------
create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  full_name text,
  phone text,
  language text not null default 'en',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.profiles enable row level security;

drop policy if exists "Users can view own profile" on public.profiles;
create policy "Users can view own profile"
  on public.profiles for select
  using (auth.uid() = id);

drop policy if exists "Users can insert own profile" on public.profiles;
create policy "Users can insert own profile"
  on public.profiles for insert
  with check (auth.uid() = id);

drop policy if exists "Users can update own profile" on public.profiles;
create policy "Users can update own profile"
  on public.profiles for update
  using (auth.uid() = id)
  with check (auth.uid() = id);

-- Automatically create a profiles row when a new user signs up in Supabase Auth.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, full_name)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'full_name', '')
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row
  execute function public.handle_new_user();

-- -----------------------------------------------------------------------------
-- 2. FARMS
-- Farms owned by a user.
-- -----------------------------------------------------------------------------
create table if not exists public.farms (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  name text not null,
  location text,
  total_area double precision,
  area_unit text not null default 'acres',
  farm_type text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_farms_user_id on public.farms (user_id);

alter table public.farms enable row level security;

drop policy if exists "Users can view own farms" on public.farms;
create policy "Users can view own farms"
  on public.farms for select
  using (auth.uid() = user_id);

drop policy if exists "Users can insert own farms" on public.farms;
create policy "Users can insert own farms"
  on public.farms for insert
  with check (auth.uid() = user_id);

drop policy if exists "Users can update own farms" on public.farms;
create policy "Users can update own farms"
  on public.farms for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "Users can delete own farms" on public.farms;
create policy "Users can delete own farms"
  on public.farms for delete
  using (auth.uid() = user_id);

-- -----------------------------------------------------------------------------
-- 3. PLOTS
-- Individual crop plots belonging to a farm (and user).
-- -----------------------------------------------------------------------------
create table if not exists public.plots (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  farm_id uuid not null references public.farms (id) on delete cascade,
  name text not null,
  crop text not null,
  area double precision not null,
  area_unit text not null default 'acres',
  growth_stage text not null,
  sowing_date date,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_plots_user_id on public.plots (user_id);
create index if not exists idx_plots_farm_id on public.plots (farm_id);

alter table public.plots enable row level security;

drop policy if exists "Users can view own plots" on public.plots;
create policy "Users can view own plots"
  on public.plots for select
  using (auth.uid() = user_id);

drop policy if exists "Users can insert own plots" on public.plots;
create policy "Users can insert own plots"
  on public.plots for insert
  with check (
    auth.uid() = user_id
    and exists (
      select 1 from public.farms f
      where f.id = farm_id and f.user_id = auth.uid()
    )
  );

drop policy if exists "Users can update own plots" on public.plots;
create policy "Users can update own plots"
  on public.plots for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "Users can delete own plots" on public.plots;
create policy "Users can delete own plots"
  on public.plots for delete
  using (auth.uid() = user_id);

-- -----------------------------------------------------------------------------
-- 4. CHAT_MESSAGES (FarmBrain AI conversation history)
-- -----------------------------------------------------------------------------
create table if not exists public.chat_messages (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  conversation_id uuid not null default gen_random_uuid(),
  plot_id uuid references public.plots (id) on delete set null,
  role text not null check (role in ('user', 'assistant')),
  content text not null,
  source_label text, -- e.g., 'gemini' or 'System'
  created_at timestamptz not null default now()
);

create index if not exists idx_chat_messages_user_created
  on public.chat_messages (user_id, created_at desc);

alter table public.chat_messages enable row level security;

drop policy if exists "Users can view own chat messages" on public.chat_messages;
create policy "Users can view own chat messages"
  on public.chat_messages for select
  using (auth.uid() = user_id);

drop policy if exists "Users can insert own chat messages" on public.chat_messages;
create policy "Users can insert own chat messages"
  on public.chat_messages for insert
  with check (auth.uid() = user_id);

drop policy if exists "Users can delete own chat messages" on public.chat_messages;
create policy "Users can delete own chat messages"
  on public.chat_messages for delete
  using (auth.uid() = user_id);

-- -----------------------------------------------------------------------------
-- 5. SCANS (Crop Doctor leaf inspection records)
-- -----------------------------------------------------------------------------
create table if not exists public.scans (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  plot_id uuid references public.plots (id) on delete set null,
  crop text not null,
  image_path text, -- Path in Supabase Storage bucket
  diagnosis text,
  confidence double precision,
  recommendations text,
  source_label text, -- e.g., 'Gemini Vision AI'
  created_at timestamptz not null default now()
);

create index if not exists idx_scans_user_created
  on public.scans (user_id, created_at desc);

alter table public.scans enable row level security;

drop policy if exists "Users can view own scans" on public.scans;
create policy "Users can view own scans"
  on public.scans for select
  using (auth.uid() = user_id);

drop policy if exists "Users can insert own scans" on public.scans;
create policy "Users can insert own scans"
  on public.scans for insert
  with check (auth.uid() = user_id);

drop policy if exists "Users can delete own scans" on public.scans;
create policy "Users can delete own scans"
  on public.scans for delete
  using (auth.uid() = user_id);

-- -----------------------------------------------------------------------------
-- 6. GRANTS FOR SUPABASE API ROLES (required alongside RLS for PostgREST)
-- -----------------------------------------------------------------------------
grant usage on schema public to anon, authenticated;
grant select, insert, update on table public.profiles to authenticated;
grant select, insert, update, delete on table public.farms to authenticated;
grant select, insert, update, delete on table public.plots to authenticated;
grant select, insert, delete on table public.chat_messages to authenticated;
grant select, insert, delete on table public.scans to authenticated;
