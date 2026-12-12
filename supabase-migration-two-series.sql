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
