-- For a database created before this rule was added to schema.sql:
-- Supabase > SQL Editor > paste this file > Run. Safe to run twice.
--
-- One phone gets the pushes of one user only: the last one signed in. Without
-- it, a phone used by a patient and then a doctor got the pushes of both.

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

drop trigger if exists one_user_per_token on public.device_tokens;
create trigger one_user_per_token
  before insert or update on public.device_tokens
  for each row execute function public.keep_one_user_per_token();
