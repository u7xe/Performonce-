-- Performonce / PC Performance Academy
-- Execute once in Supabase SQL Editor before invites.sql.

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  email text,
  status text not null default 'pending'
    check (status in ('pending', 'approved', 'rejected')),
  role text not null default 'student'
    check (role in ('student', 'admin')),
  created_at timestamptz not null default now()
);

create table public.lives (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  url text not null,
  kind text not null default 'live'
    check (kind in ('live', 'replay')),
  starts_at timestamptz not null default now(),
  created_at timestamptz not null default now()
);

create table public.docs (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  cat text not null
    check (cat in ('exam', 'serie', 'cours', 'regles')),
  part text
    check (part in ('algebre', 'analyse')),
  path text not null,
  created_at timestamptz not null default now(),
  constraint docs_rules_part_check
    check (cat <> 'regles' or part is not null)
);

create or replace function public.is_admin()
returns boolean
language sql
security definer
set search_path = public
stable
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'admin' and status = 'approved'
  );
$$;

create or replace function public.is_approved()
returns boolean
language sql
security definer
set search_path = public
stable
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and status = 'approved'
  );
$$;

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, full_name, email)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'full_name', 'Sans nom'),
    new.email
  );
  return new;
end;
$$;

create trigger on_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_user();

alter table public.profiles enable row level security;
alter table public.lives enable row level security;
alter table public.docs enable row level security;

create policy "profiles: own or admin read"
on public.profiles for select
using (id = auth.uid() or public.is_admin());

create policy "profiles: admin update"
on public.profiles for update
using (public.is_admin())
with check (public.is_admin());

create policy "lives: approved read"
on public.lives for select
using (public.is_approved());

create policy "lives: admin write"
on public.lives for all
using (public.is_admin())
with check (public.is_admin());

create policy "docs: approved read"
on public.docs for select
using (public.is_approved());

create policy "docs: admin write"
on public.docs for all
using (public.is_admin())
with check (public.is_admin());

-- Private PDF bucket. Files are never publicly readable.
insert into storage.buckets (id, name, public)
values ('pdfs', 'pdfs', false);

create policy "pdfs: approved read"
on storage.objects for select
using (bucket_id = 'pdfs' and public.is_approved());

create policy "pdfs: admin upload"
on storage.objects for insert
with check (bucket_id = 'pdfs' and public.is_admin());

create policy "pdfs: admin delete"
on storage.objects for delete
using (bucket_id = 'pdfs' and public.is_admin());

-- After signing up on the site, replace the email below with your own
-- and run this statement once to grant the first admin account:
-- update public.profiles
-- set role = 'admin', status = 'approved'
-- where email = 'YOUR-EMAIL@example.com';
