-- Einrichtung Teil 1: Inventar (kann gefahrlos mehrfach ausgeführt werden)

-- 3D-Tiere
create table if not exists public.animals (
  id uuid primary key default gen_random_uuid(),
  number int,
  name text not null default '',
  target_group int check (target_group between 1 and 4),
  condition text not null default 'good' check (condition in ('good','worn','repair','broken')),
  notes text not null default '',
  photos text[] not null default '{}',
  deleted boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  updated_by uuid default auth.uid()
);
create index if not exists animals_updated_at on public.animals (updated_at);
alter table public.animals enable row level security;
revoke all on public.animals from anon;
grant select, insert, update, delete on public.animals to authenticated;
drop policy if exists "Nur eingeloggte Vorstandsmitglieder" on public.animals;
create policy "Nur eingeloggte Vorstandsmitglieder" on public.animals
  for all to authenticated using (true) with check (true);

create or replace function public.touch_updated_at() returns trigger
language plpgsql set search_path = '' as $$
begin new.updated_at = now(); new.updated_by = auth.uid(); return new; end $$;
drop trigger if exists animals_touch on public.animals;
create trigger animals_touch before update on public.animals
  for each row execute function public.touch_updated_at();

-- Fotos (privat, nur für eingeloggte Nutzer, max. 5 MB, nur Bilder)
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
  values ('photos', 'photos', false, 5242880, array['image/jpeg','image/png','image/webp'])
  on conflict (id) do update set public = false, file_size_limit = excluded.file_size_limit, allowed_mime_types = excluded.allowed_mime_types;
drop policy if exists "Fotos lesen" on storage.objects;
drop policy if exists "Fotos hochladen" on storage.objects;
drop policy if exists "Fotos ändern" on storage.objects;
drop policy if exists "Fotos löschen" on storage.objects;
create policy "Fotos lesen" on storage.objects for select to authenticated using (bucket_id = 'photos');
create policy "Fotos hochladen" on storage.objects for insert to authenticated with check (bucket_id = 'photos');
create policy "Fotos ändern" on storage.objects for update to authenticated using (bucket_id = 'photos');
create policy "Fotos löschen" on storage.objects for delete to authenticated using (bucket_id = 'photos');
