-- Dawini Supabase PostgreSQL schema
-- Execute in Supabase Dashboard -> SQL Editor.

create table if not exists public.dawini_profiles (
  user_id uuid not null references auth.users(id) on delete cascade,
  id text not null,
  name text not null,
  relationship text not null,
  photo_asset text not null default '',
  has_consent boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (user_id, id)
);

create table if not exists public.dawini_medicines (
  user_id uuid not null references auth.users(id) on delete cascade,
  id text not null,
  profile_id text not null,
  name text not null,
  dose text not null,
  pills_per_dose integer not null check (pills_per_dose > 0),
  times jsonb not null default '[]'::jsonb,
  weekdays jsonb not null default '[true,true,true,true,true,true,true]'::jsonb,
  pharmacist_note text not null default '',
  expiry_date date,
  pills_left integer not null default 0 check (pills_left >= 0),
  photo_asset text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (user_id, id)
);

create table if not exists public.dawini_dose_logs (
  user_id uuid not null references auth.users(id) on delete cascade,
  id text not null,
  medicine_id text not null,
  scheduled_hour integer not null check (scheduled_hour between 0 and 23),
  scheduled_minute integer not null check (scheduled_minute between 0 and 59),
  status text not null check (status in ('taken', 'late', 'missed', 'skipped', 'pending')),
  date date not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (user_id, id)
);

create table if not exists public.dawini_check_ins (
  user_id uuid not null references auth.users(id) on delete cascade,
  id text not null,
  profile_id text not null,
  date date not null,
  mood integer not null check (mood between 1 and 5),
  symptoms jsonb not null default '[]'::jsonb,
  glucose double precision,
  notes text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (user_id, id)
);

create table if not exists public.dawini_settings (
  user_id uuid primary key references auth.users(id) on delete cascade,
  active_profile_id text,
  locale text not null default 'en',
  text_size text not null default 'standard',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists dawini_medicines_user_profile_idx
  on public.dawini_medicines (user_id, profile_id);
create index if not exists dawini_dose_logs_user_date_idx
  on public.dawini_dose_logs (user_id, date desc);
create index if not exists dawini_check_ins_user_date_idx
  on public.dawini_check_ins (user_id, date desc);

alter table public.dawini_profiles enable row level security;
alter table public.dawini_medicines enable row level security;
alter table public.dawini_dose_logs enable row level security;
alter table public.dawini_check_ins enable row level security;
alter table public.dawini_settings enable row level security;

drop policy if exists "dawini_profiles_select_own" on public.dawini_profiles;
drop policy if exists "dawini_profiles_insert_own" on public.dawini_profiles;
drop policy if exists "dawini_profiles_update_own" on public.dawini_profiles;
drop policy if exists "dawini_profiles_delete_own" on public.dawini_profiles;
create policy "dawini_profiles_select_own"
  on public.dawini_profiles for select to authenticated
  using ((select auth.uid()) = user_id);
create policy "dawini_profiles_insert_own"
  on public.dawini_profiles for insert to authenticated
  with check ((select auth.uid()) = user_id);
create policy "dawini_profiles_update_own"
  on public.dawini_profiles for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
create policy "dawini_profiles_delete_own"
  on public.dawini_profiles for delete to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "dawini_medicines_select_own" on public.dawini_medicines;
drop policy if exists "dawini_medicines_insert_own" on public.dawini_medicines;
drop policy if exists "dawini_medicines_update_own" on public.dawini_medicines;
drop policy if exists "dawini_medicines_delete_own" on public.dawini_medicines;
create policy "dawini_medicines_select_own"
  on public.dawini_medicines for select to authenticated
  using ((select auth.uid()) = user_id);
create policy "dawini_medicines_insert_own"
  on public.dawini_medicines for insert to authenticated
  with check ((select auth.uid()) = user_id);
create policy "dawini_medicines_update_own"
  on public.dawini_medicines for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
create policy "dawini_medicines_delete_own"
  on public.dawini_medicines for delete to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "dawini_dose_logs_select_own" on public.dawini_dose_logs;
drop policy if exists "dawini_dose_logs_insert_own" on public.dawini_dose_logs;
drop policy if exists "dawini_dose_logs_update_own" on public.dawini_dose_logs;
drop policy if exists "dawini_dose_logs_delete_own" on public.dawini_dose_logs;
create policy "dawini_dose_logs_select_own"
  on public.dawini_dose_logs for select to authenticated
  using ((select auth.uid()) = user_id);
create policy "dawini_dose_logs_insert_own"
  on public.dawini_dose_logs for insert to authenticated
  with check ((select auth.uid()) = user_id);
create policy "dawini_dose_logs_update_own"
  on public.dawini_dose_logs for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
create policy "dawini_dose_logs_delete_own"
  on public.dawini_dose_logs for delete to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "dawini_check_ins_select_own" on public.dawini_check_ins;
drop policy if exists "dawini_check_ins_insert_own" on public.dawini_check_ins;
drop policy if exists "dawini_check_ins_update_own" on public.dawini_check_ins;
drop policy if exists "dawini_check_ins_delete_own" on public.dawini_check_ins;
create policy "dawini_check_ins_select_own"
  on public.dawini_check_ins for select to authenticated
  using ((select auth.uid()) = user_id);
create policy "dawini_check_ins_insert_own"
  on public.dawini_check_ins for insert to authenticated
  with check ((select auth.uid()) = user_id);
create policy "dawini_check_ins_update_own"
  on public.dawini_check_ins for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
create policy "dawini_check_ins_delete_own"
  on public.dawini_check_ins for delete to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "dawini_settings_select_own" on public.dawini_settings;
drop policy if exists "dawini_settings_insert_own" on public.dawini_settings;
drop policy if exists "dawini_settings_update_own" on public.dawini_settings;
drop policy if exists "dawini_settings_delete_own" on public.dawini_settings;
create policy "dawini_settings_select_own"
  on public.dawini_settings for select to authenticated
  using ((select auth.uid()) = user_id);
create policy "dawini_settings_insert_own"
  on public.dawini_settings for insert to authenticated
  with check ((select auth.uid()) = user_id);
create policy "dawini_settings_update_own"
  on public.dawini_settings for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
create policy "dawini_settings_delete_own"
  on public.dawini_settings for delete to authenticated
  using ((select auth.uid()) = user_id);

grant usage on schema public to authenticated;
grant select, insert, update, delete on all tables in schema public to authenticated;

create or replace function public.dawini_set_updated_at()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists dawini_profiles_updated_at on public.dawini_profiles;
create trigger dawini_profiles_updated_at before update on public.dawini_profiles
  for each row execute function public.dawini_set_updated_at();
drop trigger if exists dawini_medicines_updated_at on public.dawini_medicines;
create trigger dawini_medicines_updated_at before update on public.dawini_medicines
  for each row execute function public.dawini_set_updated_at();
drop trigger if exists dawini_dose_logs_updated_at on public.dawini_dose_logs;
create trigger dawini_dose_logs_updated_at before update on public.dawini_dose_logs
  for each row execute function public.dawini_set_updated_at();
drop trigger if exists dawini_check_ins_updated_at on public.dawini_check_ins;
create trigger dawini_check_ins_updated_at before update on public.dawini_check_ins
  for each row execute function public.dawini_set_updated_at();
drop trigger if exists dawini_settings_updated_at on public.dawini_settings;
create trigger dawini_settings_updated_at before update on public.dawini_settings
  for each row execute function public.dawini_set_updated_at();
