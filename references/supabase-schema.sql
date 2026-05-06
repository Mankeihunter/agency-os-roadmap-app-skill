-- ============================================================
-- Roadmap App . Multi-Workspace Supabase Schema
-- ============================================================
-- Trägt beliebig viele Workspaces in einem Supabase-Projekt.
-- Daten-Isolation via `workspace`-Spalte (= Workspace-Slug).
-- Run once: https://supabase.com/dashboard/project/<your-project>/sql/new
-- ============================================================

-- ---------- Tasks ----------
create table if not exists public.roadmap_tasks (
  workspace    text not null,
  task_id      int not null,
  done         boolean default false not null,
  completed_at timestamptz,
  completed_by text,
  updated_at   timestamptz default now() not null,
  updated_by   text,
  primary key (workspace, task_id)
);

create index if not exists roadmap_tasks_workspace_idx on public.roadmap_tasks(workspace);

alter table public.roadmap_tasks enable row level security;

drop policy if exists "anon_full_access" on public.roadmap_tasks;
create policy "anon_full_access" on public.roadmap_tasks
  for all
  using (true)
  with check (true);

-- ---------- Notes ----------
create table if not exists public.roadmap_notes (
  id         uuid primary key default gen_random_uuid(),
  workspace  text not null,
  task_id    int not null,
  text       text not null,
  author     text not null,
  created_at timestamptz default now() not null
);

create index if not exists roadmap_notes_workspace_idx on public.roadmap_notes(workspace);
create index if not exists roadmap_notes_task_lookup_idx on public.roadmap_notes(workspace, task_id);

alter table public.roadmap_notes enable row level security;

drop policy if exists "anon_full_access" on public.roadmap_notes;
create policy "anon_full_access" on public.roadmap_notes
  for all
  using (true)
  with check (true);

-- ---------- Realtime ----------
do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime' and tablename = 'roadmap_tasks'
  ) then
    alter publication supabase_realtime add table public.roadmap_tasks;
  end if;

  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime' and tablename = 'roadmap_notes'
  ) then
    alter publication supabase_realtime add table public.roadmap_notes;
  end if;
end$$;

-- ============================================================
-- Verify:
--   select workspace, count(*) from public.roadmap_tasks group by workspace;
--   select workspace, count(*) from public.roadmap_notes group by workspace;
-- ============================================================
