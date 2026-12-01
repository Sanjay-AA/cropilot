-- =============================================================================
-- CROPILOT - Phase 5 Migration: Private 'scans' Storage Policies + scans columns
-- Run this in Supabase Dashboard -> SQL Editor.
-- =============================================================================

-- 0. Create the private 'scans' bucket if it does not exist yet.
insert into storage.buckets (id, name, public)
values ('scans', 'scans', false)
on conflict (id) do nothing;

-- 1. Storage policies for the private 'scans' bucket.
-- Files are stored as: {user_id}/{scan_id}.jpg
drop policy if exists "Users can upload own scan images" on storage.objects;
create policy "Users can upload own scan images"
  on storage.objects for insert
  to authenticated
  with check (
    bucket_id = 'scans'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

drop policy if exists "Users can view own scan images" on storage.objects;
create policy "Users can view own scan images"
  on storage.objects for select
  to authenticated
  using (
    bucket_id = 'scans'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

drop policy if exists "Users can delete own scan images" on storage.objects;
create policy "Users can delete own scan images"
  on storage.objects for delete
  to authenticated
  using (
    bucket_id = 'scans'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

-- 2. Structured vision result columns on public.scans (no numeric confidence).
alter table public.scans
  add column if not exists is_plant_leaf boolean,
  add column if not exists image_quality text,
  add column if not exists visible_symptoms jsonb not null default '[]'::jsonb,
  add column if not exists possible_issues jsonb not null default '[]'::jsonb,
  add column if not exists general_care_tips jsonb not null default '[]'::jsonb,
  add column if not exists see_expert boolean not null default false,
  add column if not exists see_expert_reason text;

notify pgrst, 'reload schema';
