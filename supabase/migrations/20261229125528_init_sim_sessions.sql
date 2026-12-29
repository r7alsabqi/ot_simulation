-- OT Simulation: completed simulation sessions.
create table if not exists public.sim_sessions (
  id           uuid primary key default gen_random_uuid(),
  user_id      uuid not null default auth.uid() references auth.users (id) on delete cascade,
  scenario_id  text not null,
  courses      jsonb not null,              -- course per 10-minute block, e.g. ["a","a","b"]
  completed    jsonb not null default '[]', -- keys of the actions ticked by the moderator
  labs_sent    jsonb not null default '[]', -- block indexes where labs were sent
  finished_at  timestamptz not null default now()
);

create index if not exists sim_sessions_user_idx on public.sim_sessions (user_id, finished_at desc);

-- Row level security: each user sees only their own sessions.
alter table public.sim_sessions enable row level security;

create policy "sim_sessions_select_own" on public.sim_sessions for select to authenticated
  using ((select auth.uid()) = user_id);
create policy "sim_sessions_insert_own" on public.sim_sessions for insert to authenticated
  with check ((select auth.uid()) = user_id);
create policy "sim_sessions_delete_own" on public.sim_sessions for delete to authenticated
  using ((select auth.uid()) = user_id);

-- Signed-out visitors get no access at all.
revoke all on public.sim_sessions from anon, authenticated;
grant select, insert, delete on public.sim_sessions to authenticated;
