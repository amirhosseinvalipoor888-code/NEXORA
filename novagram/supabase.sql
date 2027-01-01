create extension if not exists pgcrypto;
create table if not exists public.messages (
  id uuid primary key default gen_random_uuid(),
  room_id text not null default 'general',
  sender_name text not null,
  body text not null,
  created_at timestamptz not null default now()
);
alter table public.messages enable row level security;
drop policy if exists "Public read messages" on public.messages;
drop policy if exists "Public insert messages" on public.messages;
create policy "Public read messages" on public.messages for select using (true);
create policy "Public insert messages" on public.messages for insert with check (true);
-- Add public.messages to the supabase_realtime publication in Supabase Dashboard.
-- Demo only: public policies are not suitable for a production messenger.
