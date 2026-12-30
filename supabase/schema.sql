create table if not exists public.subjects (
  id text primary key check (id ~ '^[A-Za-z0-9_-]{1,128}$'),
  name text not null,
  code text not null,
  credits integer not null default 4,
  semester integer not null default 1 check (semester between 1 and 8),
  syllabus_url text not null default '',
  syllabus_file_name text not null default '',
  units jsonb not null default '[]'::jsonb,
  updated_by text not null default 'Friend',
  updated_at timestamptz not null default now()
);

alter table public.subjects
  add column if not exists semester integer not null default 1 check (semester between 1 and 8);

create table if not exists public.chapters (
  id text primary key check (id ~ '^[A-Za-z0-9_-]{1,128}$'),
  subject_id text not null references public.subjects(id) on delete cascade,
  title text not null,
  quick_note text not null default '',
  formulas text not null default '',
  mind_map text not null default '',
  mind_map_url text not null default '',
  important_qa text not null default '',
  updated_by text not null default 'Friend'
);

alter table public.chapters
  add column if not exists mind_map text not null default '',
  add column if not exists mind_map_url text not null default '',
  add column if not exists important_qa text not null default '';

create index if not exists chapters_subject_id_idx on public.chapters(subject_id);

create table if not exists public.notes (
  id text primary key check (id ~ '^[A-Za-z0-9_-]{1,128}$'),
  title text not null,
  subject_code text not null,
  content text not null,
  updated_by text not null default 'Friend',
  updated_at timestamptz not null default now()
);

create table if not exists public.updates (
  id text primary key check (id ~ '^[A-Za-z0-9_-]{1,128}$'),
  message text not null,
  author_name text not null default 'Friend',
  created_at timestamptz not null default now()
);

create table if not exists public.calendar (
  id text primary key check (id ~ '^[A-Za-z0-9_-]{1,128}$'),
  title text not null,
  date date not null,
  category text not null,
  added_by text not null default 'Friend'
);

grant usage on schema public to anon, authenticated;
grant select, insert, update, delete on public.subjects, public.chapters, public.notes, public.updates, public.calendar to anon, authenticated;

alter table public.subjects enable row level security;
alter table public.chapters enable row level security;
alter table public.notes enable row level security;
alter table public.updates enable row level security;
alter table public.calendar enable row level security;

drop policy if exists "Trusted group can edit subjects" on public.subjects;
create policy "Trusted group can edit subjects"
  on public.subjects for all to anon, authenticated
  using (true) with check (true);

drop policy if exists "Trusted group can edit chapters" on public.chapters;
create policy "Trusted group can edit chapters"
  on public.chapters for all to anon, authenticated
  using (true) with check (true);

drop policy if exists "Trusted group can edit notes" on public.notes;
create policy "Trusted group can edit notes"
  on public.notes for all to anon, authenticated
  using (true) with check (true);

drop policy if exists "Trusted group can edit updates" on public.updates;
create policy "Trusted group can edit updates"
  on public.updates for all to anon, authenticated
  using (true) with check (true);

drop policy if exists "Trusted group can edit calendar" on public.calendar;
create policy "Trusted group can edit calendar"
  on public.calendar for all to anon, authenticated
  using (true) with check (true);

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('syllabus-files', 'syllabus-files', true, 20971520, array['application/pdf'])
on conflict (id) do update
set public = excluded.public,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "Trusted group can read syllabus files" on storage.objects;
create policy "Trusted group can read syllabus files"
  on storage.objects for select to anon, authenticated
  using (bucket_id = 'syllabus-files');

drop policy if exists "Trusted group can upload syllabus files" on storage.objects;
create policy "Trusted group can upload syllabus files"
  on storage.objects for insert to anon, authenticated
  with check (bucket_id = 'syllabus-files');

drop policy if exists "Trusted group can update syllabus files" on storage.objects;
create policy "Trusted group can update syllabus files"
  on storage.objects for update to anon, authenticated
  using (bucket_id = 'syllabus-files')
  with check (bucket_id = 'syllabus-files');

drop policy if exists "Trusted group can delete syllabus files" on storage.objects;
create policy "Trusted group can delete syllabus files"
  on storage.objects for delete to anon, authenticated
  using (bucket_id = 'syllabus-files');

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('mind-maps', 'mind-maps', true, 20971520, array['image/png', 'image/jpeg', 'image/gif', 'image/webp', 'image/avif', 'image/svg+xml'])
on conflict (id) do update
set public = excluded.public,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "Trusted group can read mind maps" on storage.objects;
create policy "Trusted group can read mind maps"
  on storage.objects for select to anon, authenticated
  using (bucket_id = 'mind-maps');

drop policy if exists "Trusted group can upload mind maps" on storage.objects;
create policy "Trusted group can upload mind maps"
  on storage.objects for insert to anon, authenticated
  with check (bucket_id = 'mind-maps');

drop policy if exists "Trusted group can update mind maps" on storage.objects;
create policy "Trusted group can update mind maps"
  on storage.objects for update to anon, authenticated
  using (bucket_id = 'mind-maps')
  with check (bucket_id = 'mind-maps');

drop policy if exists "Trusted group can delete mind maps" on storage.objects;
create policy "Trusted group can delete mind maps"
  on storage.objects for delete to anon, authenticated
  using (bucket_id = 'mind-maps');

do $$
declare
  table_name text;
begin
  if not exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    raise exception 'Supabase Realtime publication is missing';
  end if;

  foreach table_name in array array['subjects', 'chapters', 'notes', 'updates', 'calendar'] loop
    if not exists (
      select 1
      from pg_publication_tables
      where pubname = 'supabase_realtime'
        and schemaname = 'public'
        and tablename = table_name
    ) then
      execute format('alter publication supabase_realtime add table public.%I', table_name);
    end if;
  end loop;
end;
$$;
