-- Phase: Curated Treatment Guidelines for Crop Doctor & FarmBrain.
-- Readable by all signed-in users; writable only via service_role.

create table if not exists public.treatment_guidelines (
  id uuid primary key default gen_random_uuid(),
  crop text not null,
  issue_key text not null,
  issue_name text not null,
  category text not null check (category in ('natural', 'nutrient', 'chemical')),
  product_or_method text not null,
  active_ingredient text,
  usage_amount_text text not null,
  application_frequency text not null,
  max_applications integer,
  pre_harvest_interval_days integer,
  safety_notes text not null,
  source_name text not null,
  source_url text not null,
  source_year integer not null,
  review_status text not null default 'pending_expert_review'
    check (review_status in ('pending_expert_review', 'reviewed')),
  reviewed_by text,
  reviewed_at timestamptz,
  created_at timestamptz not null default now()
);

create index if not exists idx_treatment_guidelines_crop_issue
  on public.treatment_guidelines (crop, issue_key);

alter table public.treatment_guidelines enable row level security;

drop policy if exists "treatment_guidelines_read_authenticated" on public.treatment_guidelines;
create policy "treatment_guidelines_read_authenticated"
  on public.treatment_guidelines
  for select
  to authenticated
  using (true);

grant select on public.treatment_guidelines to authenticated;
grant all on public.treatment_guidelines to service_role;

-- Store matched controlled issue_keys on scans and demo_scans
alter table public.scans
  add column if not exists issue_keys jsonb not null default '[]'::jsonb;

alter table public.demo_scans
  add column if not exists issue_keys jsonb not null default '[]'::jsonb;
