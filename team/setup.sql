-- Team Master Baccarat tracker: run this ONCE in Supabase > SQL Editor > New query > Run.
-- Project: lljdjeztpwxreywyodda (same project as the MasterKennedy Dashboard).

create table if not exists mb_team (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  role text default '',
  ord bigint default 0,
  created_at timestamptz default now()
);

create table if not exists mb_routine (
  id uuid primary key default gen_random_uuid(),
  person uuid references mb_team(id) on delete cascade,
  title text not null,
  ord bigint default 0
);

create table if not exists mb_tasks (
  id uuid primary key default gen_random_uuid(),
  person uuid references mb_team(id) on delete cascade,
  title text not null,
  date date not null,
  done boolean default false
);

create table if not exists mb_done (
  id text primary key,              -- "<date>_<routine id>"
  date date not null,
  task uuid references mb_routine(id) on delete cascade,
  done_at timestamptz default now()
);

create table if not exists mb_content (
  id uuid primary key default gen_random_uuid(),
  date date not null,
  type text not null default 'Reel', -- Reel, Vlog, Video, Live
  title text not null,
  time text default '',
  owner uuid references mb_team(id) on delete set null,
  stage text not null default 'Idea' -- Idea, Shoot, Edit, Ready, Posted
);

-- Let the site (publishable key) read and write these tables.
do $$
declare t text;
begin
  foreach t in array array['mb_team','mb_routine','mb_tasks','mb_done','mb_content'] loop
    execute format('alter table %I enable row level security', t);
    execute format('drop policy if exists "team tracker access" on %I', t);
    execute format('create policy "team tracker access" on %I for all to anon, authenticated using (true) with check (true)', t);
  end loop;
end $$;

-- This week's content from Kennedy's Google Calendar.
insert into mb_content (date, type, title, time, stage) values
  ('2026-12-14', 'Live',  'Live', '18:00', 'Idea'),
  ('2026-12-16', 'Live',  'Live', '19:00', 'Idea'),
  ('2026-12-18', 'Video', 'Okada money content shoot', '', 'Shoot');
