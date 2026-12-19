-- Performonce invitations / QR system.
-- Run once AFTER schema.sql. This replaces the signup trigger function
-- so invite registrations can be auto-approved or kept pending.

create table public.invites (
  code text primary key,
  label text not null,
  auto_approve boolean not null default false,
  active boolean not null default true,
  created_at timestamptz not null default now()
);

alter table public.invites enable row level security;

create policy "invites: admin manage"
on public.invites for all
using (public.is_admin())
with check (public.is_admin());

alter table public.profiles
add column invite_label text;

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  inv public.invites%rowtype;
begin
  select *
  into inv
  from public.invites
  where code = new.raw_user_meta_data->>'invite'
    and active = true;

  insert into public.profiles (
    id, full_name, email, invite_label, status
  )
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'full_name', 'Sans nom'),
    new.email,
    inv.label,
    case when coalesce(inv.auto_approve, false)
      then 'approved'
      else 'pending'
    end
  );

  return new;
end;
$$;
