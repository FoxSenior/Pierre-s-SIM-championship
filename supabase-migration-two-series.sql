-- Run once (safe to re-run) in the dedicated Pierre's SIM Championship Supabase project.
-- Existing driver rows and their current times are preserved.
-- All existing drivers keep their current series (Monza unless previously assigned).
alter table public.drivers add column if not exists series text not null default 'monza';
alter table public.drivers add column if not exists surname text not null default '';
alter table public.championship_settings
  add column if not exists silverstone_track text not null default 'Silverstone Circuit';
alter table public.championship_settings
  add column if not exists silverstone_car text not null default 'GT3';

-- Replace the old two-country restriction with ISO alpha-2 country codes.
alter table public.drivers drop constraint if exists drivers_country_check;
alter table public.drivers drop constraint if exists drivers_country_iso_code;
alter table public.drivers add constraint drivers_country_iso_code check (country ~ '^[a-z]{2}$');

-- Only Spain has an autonomous-community flag; all other nationalities leave region empty.
alter table public.drivers drop constraint if exists driver_region_rule;
alter table public.drivers add constraint driver_region_rule check (
  (country='es' and region is not null) or (country<>'es' and region is null)
);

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

notify pgrst, 'reload schema';

-- Driver photo uploads: public reads, admin-only writes.
alter table public.drivers add column if not exists photo_path text;
alter table public.drivers add column if not exists favorite_brand text;
alter table public.drivers add column if not exists podium_color text not null default '#00e5ff';

insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values('driver-photos','driver-photos',true,5242880,array['image/jpeg','image/png','image/webp'])
on conflict (id) do update
set public=true,file_size_limit=5242880,allowed_mime_types=array['image/jpeg','image/png','image/webp'];

drop policy if exists "PSC public read driver photos" on storage.objects;
create policy "PSC public read driver photos" on storage.objects
for select to public using (bucket_id='driver-photos');

drop policy if exists "PSC admin upload driver photos" on storage.objects;
create policy "PSC admin upload driver photos" on storage.objects
for insert to authenticated
with check (bucket_id='driver-photos' and (auth.jwt()->>'email')='foxseniorty@gmail.com');

drop policy if exists "PSC admin update driver photos" on storage.objects;
create policy "PSC admin update driver photos" on storage.objects
for update to authenticated
using (bucket_id='driver-photos' and (auth.jwt()->>'email')='foxseniorty@gmail.com')
with check (bucket_id='driver-photos' and (auth.jwt()->>'email')='foxseniorty@gmail.com');

drop policy if exists "PSC admin delete driver photos" on storage.objects;
create policy "PSC admin delete driver photos" on storage.objects
for delete to authenticated
using (bucket_id='driver-photos' and (auth.jwt()->>'email')='foxseniorty@gmail.com');

notify pgrst, 'reload schema';