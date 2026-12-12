-- Pierre's SIM Championship: schema for fresh installs and safe upgrade.
create extension if not exists pgcrypto;

create table if not exists public.championship_settings (
  id integer primary key check (id = 1),
  track text not null default 'Autodromo Nazionale Monza',
  car text not null default 'Porsche 718 Cayman GT4 Clubsport',
  silverstone_track text not null default 'Silverstone Circuit',
  silverstone_car text not null default 'GT3',
  updated_at timestamptz not null default now()
);

alter table public.championship_settings
  add column if not exists silverstone_track text not null default 'Silverstone Circuit';
alter table public.championship_settings
  add column if not exists silverstone_car text not null default 'GT3';

insert into public.championship_settings(id,track,car,silverstone_track,silverstone_car)
values(1,'Autodromo Nazionale Monza','Porsche 718 Cayman GT4 Clubsport','Silverstone Circuit','GT3')
on conflict(id) do nothing;

create table if not exists public.drivers (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 1 and 32),
  best_ms integer not null check (best_ms > 0),
  country text not null check(country in ('es','ar')),
  region text,
  series text not null default 'monza',
  created_at timestamptz not null default now(),
  constraint driver_region_rule check (
    (country='es' and region is not null) or (country='ar' and region is null)
  ),
  constraint drivers_series_rule check (series in ('monza','silverstone'))
);

-- Safe upgrade for an existing installation: all existing laps become Monza records.
alter table public.drivers
  add column if not exists series text not null default 'monza';

do $$ begin
  if not exists (
    select 1 from pg_constraint
    where conname='drivers_series_rule'
      and conrelid='public.drivers'::regclass
  ) then
    alter table public.drivers
      add constraint drivers_series_rule check (series in ('monza','silverstone'));
  end if;
end $$;

alter table public.championship_settings enable row level security;
alter table public.drivers enable row level security;
grant select on public.championship_settings, public.drivers to anon, authenticated;
grant insert, update, delete on public.championship_settings, public.drivers to authenticated;

drop policy if exists "public read settings" on public.championship_settings;
create policy "public read settings" on public.championship_settings
for select to anon, authenticated using (true);
drop policy if exists "admin manage settings" on public.championship_settings;
create policy "admin manage settings" on public.championship_settings
for all to authenticated
using ((auth.jwt()->>'email')='foxseniorty@gmail.com')
with check ((auth.jwt()->>'email')='foxseniorty@gmail.com');

drop policy if exists "public read drivers" on public.drivers;
create policy "public read drivers" on public.drivers
for select to anon, authenticated using (true);
drop policy if exists "admin add drivers" on public.drivers;
create policy "admin add drivers" on public.drivers
for insert to authenticated
with check ((auth.jwt()->>'email')='foxseniorty@gmail.com');
drop policy if exists "admin update drivers" on public.drivers;
create policy "admin update drivers" on public.drivers
for update to authenticated
using ((auth.jwt()->>'email')='foxseniorty@gmail.com')
with check ((auth.jwt()->>'email')='foxseniorty@gmail.com');
drop policy if exists "admin delete drivers" on public.drivers;
create policy "admin delete drivers" on public.drivers
for delete to authenticated
using ((auth.jwt()->>'email')='foxseniorty@gmail.com');

do $$ begin
  alter publication supabase_realtime add table public.drivers;
exception when duplicate_object then null;
end $$;
do $$ begin
  alter publication supabase_realtime add table public.championship_settings;
exception when duplicate_object then null;
end $$;

notify pgrst, 'reload schema';
