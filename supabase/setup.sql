-- Einmalig im Supabase SQL Editor ausführen (Teil 1: Inventar)

-- 3D-Tiere
create table public.animals (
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
alter table public.animals enable row level security;
create policy "Nur eingeloggte Vorstandsmitglieder" on public.animals
  for all to authenticated using (true) with check (true);

create or replace function public.touch_updated_at() returns trigger
language plpgsql as $$
begin new.updated_at = now(); new.updated_by = auth.uid(); return new; end $$;
create trigger animals_touch before update on public.animals
  for each row execute function public.touch_updated_at();

-- Fotos (privat, nur für eingeloggte Nutzer)
insert into storage.buckets (id, name, public) values ('photos', 'photos', false)
  on conflict (id) do nothing;
create policy "Fotos lesen" on storage.objects for select to authenticated using (bucket_id = 'photos');
create policy "Fotos hochladen" on storage.objects for insert to authenticated with check (bucket_id = 'photos');
create policy "Fotos ändern" on storage.objects for update to authenticated using (bucket_id = 'photos');
create policy "Fotos löschen" on storage.objects for delete to authenticated using (bucket_id = 'photos');
