alter table public.staff
  add column if not exists is_active boolean not null default true;

alter table public.profiles
  drop constraint if exists profiles_approval_status_check;
alter table public.profiles
  add constraint profiles_approval_status_check
  check (approval_status in ('pending', 'approved', 'disabled'));

create or replace function public.deactivate_employee(p_staff_id text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_employee_id uuid;
  v_employee_role text;
begin
  if auth.uid() is null
    or public.current_access_role() is distinct from 'Supervisor'
    or public.current_approval_status() is distinct from 'approved' then
    raise exception 'Only approved supervisors can deactivate employees';
  end if;

  perform 1
  from public.staff as employee
  where employee.id = p_staff_id
    and employee.is_active
  for update;

  if not found then
    raise exception 'Active employee not found';
  end if;

  select profile.id, profile.access_role
  into v_employee_id, v_employee_role
  from public.profiles as profile
  where profile.staff_id = p_staff_id
  for update;

  if found and v_employee_role is distinct from 'Pegawai' then
    raise exception 'Only employee records can be deactivated';
  end if;

  insert into public.checklist_daily_reports (
    report_date,
    task_id,
    staff_id,
    staff_name,
    role,
    unit_name,
    task_title,
    session,
    deadline,
    task_type,
    completed,
    evidence_path,
    obstacle_note
  )
  select
    task.state_date,
    task.id,
    task.staff_id,
    task.staff_name,
    task.role,
    task.unit_name,
    task.title,
    task.session,
    task.deadline,
    task.type,
    task.completed,
    task.evidence_path,
    task.obstacle_note
  from public.checklist_tasks as task
  where task.staff_id = p_staff_id
    and task.is_active
  on conflict (report_date, task_id) do nothing;

  update public.checklist_tasks
  set is_active = false
  where staff_id = p_staff_id
    and is_active;

  update public.staff
  set is_active = false
  where id = p_staff_id;

  update public.profiles
  set approval_status = 'disabled'
  where id = v_employee_id;
end;
$$;

revoke all on function public.deactivate_employee(text) from public;
grant execute on function public.deactivate_employee(text) to authenticated;
