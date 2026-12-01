-- =============================================================================
-- CROPILOT - Phase 4 Migration: Add conversation_id to chat_messages
-- Run this in Supabase Dashboard -> SQL Editor.
-- =============================================================================

alter table public.chat_messages
  add column if not exists conversation_id uuid not null default gen_random_uuid();

create index if not exists idx_chat_messages_conversation
  on public.chat_messages (user_id, conversation_id, created_at asc);

notify pgrst, 'reload schema';
