-- Soyabean's Bloom Field — Supabase schema
-- Paste this into Supabase → SQL Editor → "New query" and click Run.
-- Safe to re-run (idempotent).
--
-- After running it, copy your project URL and anon key from
--   Settings → API → "Project URL" and "anon public"
-- and paste them into config.js.

-- =========================================================
-- 1) field_state — one row holding the shared startedAt
-- =========================================================
create table if not exists public.field_state (
  id          int primary key,
  started_at  timestamptz not null default now(),
  constraint single_row check (id = 1)
);

-- Seed the single row if it doesn't exist yet.
-- The first time this file runs, started_at becomes "day 1" for everyone.
insert into public.field_state (id, started_at)
values (1, now())
on conflict (id) do nothing;

alter table public.field_state enable row level security;

drop policy if exists "anyone can read field_state" on public.field_state;
create policy "anyone can read field_state"
  on public.field_state for select
  using (true);

-- (No write policies on field_state — the single row is set once here
--  and edited only from the SQL editor if you ever want to reset day 1.)

-- =========================================================
-- 2) tended_flowers — which flowers have been watered, and how often
-- =========================================================
create table if not exists public.tended_flowers (
  day_index       int primary key,
  flower_id       text not null,
  tended_count    int  not null default 1,
  last_tended_at  timestamptz not null default now()
);

alter table public.tended_flowers enable row level security;

drop policy if exists "anyone can read tends" on public.tended_flowers;
create policy "anyone can read tends"
  on public.tended_flowers for select
  using (true);

-- We do NOT give anon direct insert/update on tended_flowers; instead
-- they go through the tend_flower() RPC below, which encapsulates a
-- safe upsert-and-increment.

-- =========================================================
-- 3) RPC: tend_flower(day_index, flower_id)
--    Upserts a row and increments tended_count atomically.
-- =========================================================
create or replace function public.tend_flower(p_day int, p_flower text)
returns void
language sql
security definer
set search_path = public
as $$
  insert into public.tended_flowers (day_index, flower_id, tended_count, last_tended_at)
  values (p_day, p_flower, 1, now())
  on conflict (day_index) do update
    set tended_count   = tended_flowers.tended_count + 1,
        last_tended_at = now(),
        flower_id      = excluded.flower_id;
$$;

revoke all on function public.tend_flower(int, text) from public;
grant execute on function public.tend_flower(int, text) to anon, authenticated;

-- =========================================================
-- 4) Realtime: broadcast tended_flowers changes
-- =========================================================
-- Enable Postgres Changes replication for tended_flowers so the site
-- can subscribe with supabase.channel(...).on('postgres_changes', ...)
-- and see other visitors' tends appear in real time.
--
-- If the publication already has the table, the ADD TABLE will raise;
-- we swallow the "already member" error with a DO block.
do $$
begin
  begin
    alter publication supabase_realtime add table public.tended_flowers;
  exception
    when duplicate_object then null;
    when others then null;
  end;
end $$;

-- =========================================================
-- 5) activity_log — site opens, button presses, flower clicks
-- =========================================================
create table if not exists public.activity_log (
  id          bigserial primary key,
  created_at  timestamptz not null default now(),
  event_type  text not null,     -- e.g. 'page_open', 'tend_button_click', 'kick_button_click'
  details     jsonb,              -- arbitrary payload (day_index, flower_id, etc.)
  session_id  text,               -- random id kept for one browser tab lifetime
  country     text,
  region      text,
  city        text,
  timezone    text,
  user_agent  text
);

-- Helpful indexes for scanning the log later
create index if not exists activity_log_created_idx on public.activity_log (created_at desc);
create index if not exists activity_log_event_idx   on public.activity_log (event_type, created_at desc);

alter table public.activity_log enable row level security;

-- Anon may insert (public site). Nobody reads from the browser; use the
-- Supabase Table Editor or SQL editor to review the log.
drop policy if exists "anyone can insert activity" on public.activity_log;
create policy "anyone can insert activity"
  on public.activity_log for insert
  with check (true);

-- =========================================================
-- Handy helpers (optional)
-- =========================================================
-- To reset the whole field to day 1 right now:
--   update public.field_state set started_at = now() where id = 1;
--   truncate public.tended_flowers;
-- Note: The site is now configured for a 12-hour growth cycle (DAY_MS = 12h).
-- To view recent activity:
--   select created_at, event_type, city, country, details
--     from public.activity_log order by created_at desc limit 100;
