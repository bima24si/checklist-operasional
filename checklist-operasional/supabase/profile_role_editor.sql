alter table public.profiles
  drop constraint if exists profiles_access_role_check;
alter table public.profiles
  add constraint profiles_access_role_check
  check (access_role in ('Pegawai', 'Supervisor'));

create or replace function public.approve_supervisor_role_change()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.access_role = 'Supervisor' and new.approval_status <> 'disabled' then
    new.approval_status := 'approved';
  end if;
  return new;
end;
$$;

drop trigger if exists approve_supervisor_role_change on public.profiles;
create trigger approve_supervisor_role_change
  before insert or update on public.profiles
  for each row
  execute function public.approve_supervisor_role_change();

create or replace function public.current_approval_status()
returns text
language sql
stable
security definer
set search_path = ''
as $$
  select case
    when access_role = 'Supervisor' and approval_status = 'pending' then 'approved'
    else approval_status
  end
  from public.profiles
  where id = (select auth.uid())
$$;

update public.profiles
set approval_status = 'approved'
where access_role = 'Supervisor'
  and approval_status = 'pending';

revoke all on function public.current_approval_status() from public;
grant execute on function public.current_approval_status() to authenticated;

notify pgrst, 'reload schema';

select id, full_name, access_role, approval_status
from public.profiles
where access_role = 'Supervisor'
order by full_name;
