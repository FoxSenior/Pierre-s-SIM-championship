-- Pierre's SIM Championship: complete schema for fresh installs and safe upgrades.
create extension if not exists pgcrypto;

create table if not exists public.championship_settings (
  id integer primary key check (id = 1),
  track text not null default 'Autodromo Nazionale Monza',
  car text not null default 'Porsche 718 Cayman GT4 Clubsport',
  silverstone_track text not null default 'Silverstone Circuit',
  silverstone_car text not null default 'Mercedes-AMG GT3 2020',
  formula3_track text not null default 'Red Bull Ring',
  formula3_car text not null default 'Dallara F3',
  updated_at timestamptz not null default now()
);

alter table public.championship_settings
  add column if not exists silverstone_track text not null default 'Silverstone Circuit';
alter table public.championship_settings
  add column if not exists silverstone_car text not null default 'Mercedes-AMG GT3 2020';
alter table public.championship_settings
  add column if not exists formula3_track text not null default 'Red Bull Ring';
alter table public.championship_settings
  add column if not exists formula3_car text not null default 'Dallara F3';

insert into public.championship_settings
  (id,track,car,silverstone_track,silverstone_car,formula3_track,formula3_car)
values
  (1,'Autodromo Nazionale Monza','Porsche 718 Cayman GT4 Clubsport',
   'Silverstone Circuit','Mercedes-AMG GT3 2020','Red Bull Ring','Dallara F3')
on conflict (id) do nothing;

create table if not exists public.drivers (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 1 and 32),
  surname text not null default '' check (char_length(surname) <= 48),
  photo_path text,
  favorite_brand text,
  podium_color text not null default '#00e5ff'
    check (podium_color ~ '^#[0-9A-Fa-f]{6}$'),
  best_ms integer not null check (best_ms > 0),
  country text not null,
  region text,
  series text not null default 'monza',
  created_at timestamptz not null default now()
);

alter table public.drivers add column if not exists surname text not null default '';
alter table public.drivers add column if not exists photo_path text;
alter table public.drivers add column if not exists favorite_brand text;
alter table public.drivers add column if not exists podium_color text not null default '#00e5ff';
alter table public.drivers add column if not exists series text not null default 'monza';

alter table public.drivers drop constraint if exists drivers_country_check;
alter table public.drivers drop constraint if exists drivers_country_iso_code;
alter table public.drivers
  add constraint drivers_country_iso_code check (country ~ '^[a-z]{2}$');

alter table public.drivers drop constraint if exists driver_region_rule;
alter table public.drivers
  add constraint driver_region_rule
  check ((country = 'es' and region is not null) or (country <> 'es' and region is null));

alter table public.drivers drop constraint if exists drivers_series_rule;
alter table public.drivers
  add constraint drivers_series_rule
  check (series in ('monza','silverstone','formula3','f1-archive'));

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
using ((auth.jwt()->>'email') = 'foxseniorty@gmail.com')
with check ((auth.jwt()->>'email') = 'foxseniorty@gmail.com');

drop policy if exists "public read drivers" on public.drivers;
create policy "public read drivers" on public.drivers
for select to anon, authenticated using (true);

drop policy if exists "admin add drivers" on public.drivers;
create policy "admin add drivers" on public.drivers
for insert to authenticated
with check ((auth.jwt()->>'email') = 'foxseniorty@gmail.com');

drop policy if exists "admin update drivers" on public.drivers;
create policy "admin update drivers" on public.drivers
for update to authenticated
using ((auth.jwt()->>'email') = 'foxseniorty@gmail.com')
with check ((auth.jwt()->>'email') = 'foxseniorty@gmail.com');

drop policy if exists "admin delete drivers" on public.drivers;
create policy "admin delete drivers" on public.drivers
for delete to authenticated
using ((auth.jwt()->>'email') = 'foxseniorty@gmail.com');

do $$ begin
  alter publication supabase_realtime add table public.drivers;
exception when duplicate_object then null;
end $$;

do $$ begin
  alter publication supabase_realtime add table public.championship_settings;
exception when duplicate_object then null;
end $$;

-- Driver photos: public viewing, administrator-only uploads/updates/deletes.
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values('driver-photos','driver-photos',true,5242880,array['image/jpeg','image/png','image/webp'])
on conflict (id) do update
set public = true,
    file_size_limit = 5242880,
    allowed_mime_types = array['image/jpeg','image/png','image/webp'];

drop policy if exists "PSC public read driver photos" on storage.objects;
create policy "PSC public read driver photos" on storage.objects
for select to public using (bucket_id = 'driver-photos');

drop policy if exists "PSC admin upload driver photos" on storage.objects;
create policy "PSC admin upload driver photos" on storage.objects
for insert to authenticated
with check (bucket_id = 'driver-photos' and (auth.jwt()->>'email') = 'foxseniorty@gmail.com');

drop policy if exists "PSC admin update driver photos" on storage.objects;
create policy "PSC admin update driver photos" on storage.objects
for update to authenticated
using (bucket_id = 'driver-photos' and (auth.jwt()->>'email') = 'foxseniorty@gmail.com')
with check (bucket_id = 'driver-photos' and (auth.jwt()->>'email') = 'foxseniorty@gmail.com');

drop policy if exists "PSC admin delete driver photos" on storage.objects;
create policy "PSC admin delete driver photos" on storage.objects
for delete to authenticated
using (bucket_id = 'driver-photos' and (auth.jwt()->>'email') = 'foxseniorty@gmail.com');

notify pgrst, 'reload schema';
