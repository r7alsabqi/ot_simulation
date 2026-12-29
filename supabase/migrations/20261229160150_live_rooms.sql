-- OT Simulation: live rooms. The moderator writes the state; residents who know the code follow it.
create table public.live_rooms (
  code         text primary key check (code ~ '^[A-HJ-NP-Z2-9]{6}$'),
  owner_id     uuid not null default auth.uid() references auth.users (id) on delete cascade,
  scenario_id  text not null check (length(scenario_id) <= 100),
  state        jsonb not null check (length(state::text) <= 4000),
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);

create index live_rooms_owner_idx on public.live_rooms (owner_id);

-- Only the moderator who created a room can read, change or delete its row directly.
alter table public.live_rooms enable row level security;

create policy "live_rooms_select_own" on public.live_rooms for select to authenticated
  using ((select auth.uid()) = owner_id);
create policy "live_rooms_insert_own" on public.live_rooms for insert to authenticated
  with check ((select auth.uid()) = owner_id);
create policy "live_rooms_update_own" on public.live_rooms for update to authenticated
  using ((select auth.uid()) = owner_id) with check ((select auth.uid()) = owner_id);
create policy "live_rooms_delete_own" on public.live_rooms for delete to authenticated
  using ((select auth.uid()) = owner_id);

revoke all on public.live_rooms from anon, authenticated;
grant select, insert, delete on public.live_rooms to authenticated;
grant update (state) on public.live_rooms to authenticated;

-- Residents read one room by its code, so rooms cannot be listed.
create function public.get_live_room(p_code text) returns jsonb
language sql stable security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'scenario_id', r.scenario_id,
    'state', r.state,
    'age_ms', greatest(0, floor(extract(epoch from (now() - r.updated_at)) * 1000))::bigint
  )
  from public.live_rooms r
  where r.code = p_code;
$$;
revoke all on function public.get_live_room(text) from public, anon;
grant execute on function public.get_live_room(text) to authenticated;

create function public.touch_live_room() returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end $$;
revoke all on function public.touch_live_room() from public, anon, authenticated;

create trigger live_rooms_touch before update on public.live_rooms
  for each row execute function public.touch_live_room();

-- Tells everyone in the room that something changed; they then read the new state.
create function public.notify_live_room() returns trigger
language plpgsql security definer
set search_path = ''
as $$
begin
  perform realtime.send('{}'::jsonb, 'changed', 'room:' || new.code, true);
  return null;
end $$;
revoke all on function public.notify_live_room() from public, anon, authenticated;

create trigger live_rooms_notify after update on public.live_rooms
  for each row execute function public.notify_live_room();

-- Signed-in users may listen to a room. There is no insert policy, so clients cannot send messages.
create policy "live_rooms_listen" on realtime.messages for select to authenticated
  using (extension = 'broadcast' and (select realtime.topic()) like 'room:%');
