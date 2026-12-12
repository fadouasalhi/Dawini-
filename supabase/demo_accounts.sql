-- Demo doctor accounts, so the team can sign in without registering first.
-- Run after schema.sql: Supabase > SQL Editor > paste this file > Run.
-- Safe to run twice. A license that already has an account is left alone.
--
--   Email                  Password     Doctor
--   karim@dawini.test      Dawini2026   Dr. Karim Mansouri (DZ-DOC-1002)
--   salima@dawini.test     Dawini2026   Dr. Salima Haddad  (DZ-DOC-1003)
--   meriem@dawini.test     Dawini2026   Dr. Meriem Toumi   (DZ-DOC-1005)
--
-- DZ-DOC-1001 stays free to show "Create doctor account", and DZ-DOC-1004 to
-- show "pending approval". Patients have no login (anonymous accounts).
--
-- DEMO ONLY: these passwords are public. Delete the accounts before real use.

do $$
declare
  demo record;
  uid  uuid;
begin
  for demo in
    select * from (values
      ('karim@dawini.test',  'DZ-DOC-1002'),
      ('salima@dawini.test', 'DZ-DOC-1003'),
      ('meriem@dawini.test', 'DZ-DOC-1005')
    ) as t (email, license)
  loop
    if not exists (
      select 1 from public.doctors
      where license_number = demo.license and user_id is null
    ) then
      raise notice '% skipped: license missing or already has an account', demo.license;
      continue;
    end if;

    select id into uid from auth.users where email = demo.email;

    if uid is null then
      uid := gen_random_uuid();

      -- The empty strings matter: sign-in fails if these tokens are null.
      insert into auth.users (
        instance_id, id, aud, role, email, encrypted_password,
        email_confirmed_at, raw_app_meta_data, raw_user_meta_data,
        created_at, updated_at,
        confirmation_token, recovery_token,
        email_change, email_change_token_new
      ) values (
        '00000000-0000-0000-0000-000000000000', uid,
        'authenticated', 'authenticated', demo.email,
        extensions.crypt('Dawini2026', extensions.gen_salt('bf')),
        now(), '{"provider": "email", "providers": ["email"]}', '{}',
        now(), now(), '', '', '', ''
      );

      insert into auth.identities (
        provider_id, user_id, identity_data, provider,
        last_sign_in_at, created_at, updated_at
      ) values (
        uid::text, uid,
        jsonb_build_object(
          'sub', uid::text, 'email', demo.email, 'email_verified', true
        ),
        'email', now(), now(), now()
      );
    end if;

    update public.doctors set user_id = uid
    where license_number = demo.license and user_id is null;
  end loop;
end;
$$;

-- Check: the three doctors with their email.
select d.name, d.license_number, u.email
from public.doctors d
join auth.users u on u.id = d.user_id
order by d.license_number;
