-- Run once in the SQL Editor of the dedicated Pierre's SIM Championship Supabase project.
-- Existing driver rows are preserved and assigned to Monza GT4.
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

alter table public.championship_settings
  add column if not exists silverstone_track text not null default 'Silverstone Circuit';
alter table public.championship_settings
  add column if not exists silverstone_car text not null default 'GT3';

notify pgrst, 'reload schema';
