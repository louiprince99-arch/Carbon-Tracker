-- Carbon Daybook: tables for sign-in and sync.
-- Paste into Supabase > SQL Editor > New query, then Run. Safe to run more than once.
-- Each row is one person's profile or one day. The app keeps its own timestamps (updated_at_ms).

create table if not exists public.daybook_profiles (
  user_id uuid primary key references auth.users (id) on delete cascade,
  data jsonb not null,
  updated_at_ms bigint not null default 0
);

create table if not exists public.daybook_days (
  user_id uuid not null references auth.users (id) on delete cascade,
  day date not null,
  data jsonb not null,
  updated_at_ms bigint not null default 0,
  primary key (user_id, day)
);

-- Each person can only ever see and change their own rows.
alter table public.daybook_profiles enable row level security;
alter table public.daybook_days enable row level security;

drop policy if exists "Own profile" on public.daybook_profiles;
create policy "Own profile" on public.daybook_profiles
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "Own days" on public.daybook_days;
create policy "Own days" on public.daybook_days
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

-- Newer Supabase projects no longer open new tables to the app automatically,
-- so grant access here. The policies above still limit everyone to their own rows.
grant select, insert, update, delete on public.daybook_profiles to authenticated;
grant select, insert, update, delete on public.daybook_days to authenticated;
revoke all on public.daybook_profiles from anon;
revoke all on public.daybook_days from anon;
