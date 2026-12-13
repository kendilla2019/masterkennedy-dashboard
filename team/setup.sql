-- Team Master Baccarat dashboard: run this ONCE in Supabase > SQL Editor > New query > Run.
-- Project: lljdjeztpwxreywyodda (same project as the MasterKennedy Dashboard).
-- Safe to run again: it only creates what is missing.

create table if not exists mb_team (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  role text default '',
  ord bigint default 0,
  created_at timestamptz default now()
);

-- Time in / time out, one row per person per day
create table if not exists mb_attendance (
  id uuid primary key default gen_random_uuid(),
  person uuid references mb_team(id) on delete cascade,
  date date not null,
  time_in timestamptz default now(),
  time_out timestamptz,
  unique (person, date)
);

-- Every piece of content: Master Baccarat (MB) and Nextstack (NS)
create table if not exists mb_posts (
  id uuid primary key default gen_random_uuid(),
  brand text not null default 'MB',        -- MB or NS
  kind text not null default 'Reel',       -- MB: Reel, Vlog, Live, Replay, Content | NS: Testimonial, Reel, Talk, Vlog, Video
  title text not null,
  date date not null,
  time text default '',
  owner uuid references mb_team(id) on delete set null,
  stage text not null default 'Idea',      -- Idea, Script, Shoot, Edit, Ready, Posted
  platforms text[] default array['FB','TikTok','YouTube','IG'],  -- where it should go up
  posted text[] default array[]::text[],   -- where it is already up
  notes text default '',
  link text default '',
  created_at timestamptz default now()
);

-- Daily task checklist per person
create table if not exists mb_routine (
  id uuid primary key default gen_random_uuid(),
  person uuid references mb_team(id) on delete cascade,
  title text not null,
  ord bigint default 0
);
create table if not exists mb_done (
  id text primary key,                     -- "<date>_<routine id>"
  date date not null,
  task uuid references mb_routine(id) on delete cascade,
  done_at timestamptz default now()
);

-- Let the site (publishable key) read and write these tables.
do $$
declare t text;
begin
  foreach t in array array['mb_team','mb_attendance','mb_posts','mb_routine','mb_done'] loop
    execute format('alter table %I enable row level security', t);
    execute format('drop policy if exists "team tracker access" on %I', t);
    execute format('create policy "team tracker access" on %I for all to anon, authenticated using (true) with check (true)', t);
  end loop;
end $$;

-- The team
insert into mb_team (name, role, ord)
select v.name, v.role, v.ord from (values
  ('Jhoeriz','Supervisor',1),
  ('Alfred','',2),
  ('Marc','Operations',3),
  ('Jonas','Editor',4)
) as v(name, role, ord)
where not exists (select 1 from mb_team t where t.name = v.name);

-- This week from Kennedy's Google Calendar
insert into mb_posts (brand, kind, title, date, time, stage)
select v.brand, v.kind, v.title, v.date::date, v.time, v.stage from (values
  ('MB','Live','Live show','2026-12-15','18:00','Idea'),
  ('MB','Live','Live show','2026-12-16','19:00','Idea'),
  ('MB','Content','Okada money content shoot','2026-12-18','','Shoot')
) as v(brand, kind, title, date, time, stage)
where not exists (select 1 from mb_posts p where p.title = v.title and p.date = v.date::date);
