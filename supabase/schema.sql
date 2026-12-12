-- Dawini backend (partial): doctors, teleconsultations, chat messages and
-- FCM device tokens. Paste this whole file in Supabase > SQL Editor > Run.
-- Medicines and health records are NOT here: they stay on the phone (sqflite).

-- ---------------------------------------------------------------- tables

create table public.doctors (
  id               uuid primary key default gen_random_uuid(),
  -- set when the doctor creates their account (claim_doctor_license below)
  user_id          uuid unique references auth.users (id) on delete set null,
  name             text not null,
  specialty        text not null,
  years_experience int not null default 0,
  languages        text[] not null default '{}',
  bio              text not null default '',
  rating           numeric not null default 0,
  price            numeric not null default 0,
  license_number   text not null unique,
  is_verified      boolean not null default false, -- ticked by an admin in the dashboard
  is_available     boolean not null default true,
  photo_url        text
);

-- One verification code per license (demo stand-in for a medical council check).
-- RLS is on with no policy, so the app can never read this table directly.
create table public.doctor_license_codes (
  license_number text primary key references public.doctors (license_number) on delete cascade,
  code           text not null
);

create table public.consultations (
  id                 uuid primary key default gen_random_uuid(),
  doctor_id          uuid not null references public.doctors (id) on delete cascade,
  patient_id         uuid not null default auth.uid() references auth.users (id) on delete cascade,
  patient_profile_id text not null,  -- which care profile on the patient's phone
  patient_name       text not null,
  patient_photo      text,           -- asset name of the profile picture, no real photo
  status             text not null default 'active' check (status in ('pending', 'active', 'closed')),
  paid_amount        numeric not null default 0,
  created_at         timestamptz not null default now()
);

create table public.messages (
  id              uuid primary key default gen_random_uuid(),
  consultation_id uuid not null references public.consultations (id) on delete cascade,
  sender_role     text not null check (sender_role in ('patient', 'doctor')),
  sender_id       uuid not null default auth.uid() references auth.users (id) on delete cascade,
  text            text not null check (length(trim(text)) > 0),
  created_at      timestamptz not null default now()
);

create table public.device_tokens (
  user_id    uuid not null default auth.uid() references auth.users (id) on delete cascade,
  token      text not null,
  platform   text not null default 'android',
  updated_at timestamptz not null default now(),
  primary key (user_id, token)
);

create index on public.consultations (doctor_id);
create index on public.consultations (patient_id);
create index on public.messages (consultation_id, created_at);

-- ---------------------------------------------------------------- row level security

alter table public.doctors              enable row level security;
alter table public.doctor_license_codes enable row level security;
alter table public.consultations        enable row level security;
alter table public.messages             enable row level security;
alter table public.device_tokens        enable row level security;

-- Is the signed-in user the doctor of this doctors row?
create or replace function public.is_doctor_user(p_doctor_id uuid)
returns boolean
language sql stable security definer set search_path = public
as $$
  select exists (select 1 from doctors where id = p_doctor_id and user_id = auth.uid());
$$;

-- doctors: every signed-in user (patients are anonymous users) can read the list.
create policy "signed-in users read doctors"
  on public.doctors for select to authenticated
  using (true);

-- A doctor edits only their own row, and only these columns (not is_verified!).
create policy "doctor updates own row"
  on public.doctors for update to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid());
revoke update on public.doctors from authenticated, anon;
grant update (specialty, bio, price, languages, is_available) on public.doctors to authenticated;

-- consultations: the patient who paid, or the doctor of the consultation.
create policy "patient or doctor reads consultation"
  on public.consultations for select to authenticated
  using (patient_id = auth.uid() or public.is_doctor_user(doctor_id));

create policy "patient creates own consultation"
  on public.consultations for insert to authenticated
  with check (patient_id = auth.uid());

create policy "patient or doctor closes consultation"
  on public.consultations for update to authenticated
  using (patient_id = auth.uid() or public.is_doctor_user(doctor_id))
  with check (patient_id = auth.uid() or public.is_doctor_user(doctor_id));
revoke update on public.consultations from authenticated, anon;
grant update (status) on public.consultations to authenticated;

-- messages: readable by the two people of the consultation.
create policy "consultation members read messages"
  on public.messages for select to authenticated
  using (exists (
    select 1 from consultations c
    where c.id = consultation_id
      and (c.patient_id = auth.uid() or public.is_doctor_user(c.doctor_id))
  ));

-- Each side writes as itself only, and not in a closed consultation.
create policy "members write as themselves"
  on public.messages for insert to authenticated
  with check (
    sender_id = auth.uid()
    and exists (
      select 1 from consultations c
      where c.id = consultation_id
        and c.status <> 'closed'
        and (
          (sender_role = 'patient' and c.patient_id = auth.uid())
          or (sender_role = 'doctor' and public.is_doctor_user(c.doctor_id))
        )
    )
  );

-- device_tokens: each user manages only their own tokens.
create policy "users manage own tokens"
  on public.device_tokens for all to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

-- One phone gets the pushes of one user only: the last one signed in.
create or replace function public.keep_one_user_per_token()
returns trigger
language plpgsql security definer set search_path = public
as $$
begin
  delete from device_tokens where token = new.token and user_id <> new.user_id;
  return new;
end;
$$;

revoke execute on function public.keep_one_user_per_token() from public, anon, authenticated;

create trigger one_user_per_token
  before insert or update on public.device_tokens
  for each row execute function public.keep_one_user_per_token();

-- ---------------------------------------------------------------- doctor account creation

-- Step 1 of "Create doctor account": is this license + code valid and free?
-- Returns 'ok', 'invalid' or 'taken'.
create or replace function public.check_doctor_license(p_license text, p_code text)
returns text
language plpgsql stable security definer set search_path = public
as $$
declare
  d doctors%rowtype;
begin
  select * into d from doctors where upper(license_number) = upper(trim(p_license));
  if not found or not exists (
    select 1 from doctor_license_codes c
    where c.license_number = d.license_number and c.code = trim(p_code)
  ) then
    return 'invalid';
  end if;
  if d.user_id is not null then
    return 'taken';
  end if;
  return 'ok';
end;
$$;

-- Step 2, right after sign-up: link the new account to the doctor row.
create or replace function public.claim_doctor_license(p_license text, p_code text)
returns text
language plpgsql security definer set search_path = public
as $$
declare
  result text;
begin
  if auth.uid() is null then
    return 'invalid';
  end if;
  result := check_doctor_license(p_license, p_code);
  if result = 'ok' then
    update doctors set user_id = auth.uid()
    where upper(license_number) = upper(trim(p_license)) and user_id is null;
  end if;
  return result;
end;
$$;

revoke execute on function public.check_doctor_license(text, text) from public, anon;
revoke execute on function public.claim_doctor_license(text, text) from public, anon;
revoke execute on function public.is_doctor_user(uuid) from public, anon;
grant execute on function public.check_doctor_license(text, text) to authenticated;
grant execute on function public.claim_doctor_license(text, text) to authenticated;
grant execute on function public.is_doctor_user(uuid) to authenticated;

-- ---------------------------------------------------------------- realtime

alter publication supabase_realtime add table public.consultations;
alter publication supabase_realtime add table public.messages;

-- ---------------------------------------------------------------- demo data

insert into public.doctors
  (name, specialty, years_experience, languages, bio, rating, price, license_number, is_verified, is_available, photo_url)
values
  ('Dr. Amira Benali', 'General medicine', 12, '{Arabic,French,English}',
   'Family physician helping patients manage daily medications, blood pressure, and routine check-ups.',
   4.9, 2000, 'DZ-DOC-1001', true, true, 'assets/images/nadia.jpg'),
  ('Dr. Karim Mansouri', 'Cardiology', 15, '{Arabic,French}',
   'Cardiologist focused on hypertension, heart-safe prescriptions, and long-term adherence.',
   4.8, 3500, 'DZ-DOC-1002', true, true, 'assets/images/mama.jpg'),
  ('Dr. Salima Haddad', 'Endocrinology / Diabetes', 10, '{Arabic,English}',
   'Endocrinologist supporting diabetes care, blood glucose monitoring, and Metformin guidance.',
   4.9, 3000, 'DZ-DOC-1003', true, false, 'assets/images/nadia.jpg'),
  ('Dr. Youssef Khelifi', 'Geriatrics', 18, '{Arabic,French,English}',
   'Geriatric specialist helping elderly patients and family caregivers simplify multi-medicine schedules.',
   4.7, 4000, 'DZ-DOC-1004', false, true, 'assets/images/mama.jpg'),
  ('Dr. Meriem Toumi', 'Pharmacy', 8, '{Arabic,English}',
   'Clinical pharmacist answering general questions about medicine timing, food interactions, and storage.',
   4.8, 1500, 'DZ-DOC-1005', true, true, 'assets/images/pills.jpg');

-- Demo verification codes (in real life the medical council would check the license).
insert into public.doctor_license_codes (license_number, code) values
  ('DZ-DOC-1001', '123456'),
  ('DZ-DOC-1002', '123456'),
  ('DZ-DOC-1003', '123456'),
  ('DZ-DOC-1004', '123456'),
  ('DZ-DOC-1005', '123456');
