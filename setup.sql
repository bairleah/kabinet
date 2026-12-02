-- Supabase → SQL Editor → вставить целиком → Run (можно запускать повторно)

create table if not exists public.cabinet_state (
  user_id    uuid primary key references auth.users(id) on delete cascade,
  data       jsonb not null,
  updated_at timestamptz not null default now()
);
alter table public.cabinet_state enable row level security;

drop policy if exists "own row select" on public.cabinet_state;
drop policy if exists "own row insert" on public.cabinet_state;
drop policy if exists "own row update" on public.cabinet_state;
create policy "own row select" on public.cabinet_state for select using (auth.uid() = user_id);
create policy "own row insert" on public.cabinet_state for insert with check (auth.uid() = user_id);
create policy "own row update" on public.cabinet_state for update using (auth.uid() = user_id) with check (auth.uid() = user_id);

insert into storage.buckets (id, name, public) values ('cabinet-files', 'cabinet-files', false)
on conflict (id) do nothing;

drop policy if exists "own files select" on storage.objects;
drop policy if exists "own files insert" on storage.objects;
drop policy if exists "own files update" on storage.objects;
drop policy if exists "own files delete" on storage.objects;
create policy "own files select" on storage.objects for select to authenticated
  using (bucket_id = 'cabinet-files' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "own files insert" on storage.objects for insert to authenticated
  with check (bucket_id = 'cabinet-files' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "own files update" on storage.objects for update to authenticated
  using (bucket_id = 'cabinet-files' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "own files delete" on storage.objects for delete to authenticated
  using (bucket_id = 'cabinet-files' and (storage.foldername(name))[1] = auth.uid()::text);
