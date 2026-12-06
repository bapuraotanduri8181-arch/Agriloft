-- Agriloft CRM – Reference data (mandal / GP / village info uploaded by Admin) + officer permission
-- Run ONCE in Supabase → SQL Editor → New query → paste → Run. Safe to run again.

-- 1. Permission flag on each officer (Admin ticks it in the app: రిఫరెన్స్ డేటా → అనుమతి)
alter table public.profiles add column if not exists ref_access boolean not null default false;

-- 2. Reference rows uploaded from Excel / CSV
create table if not exists public.agl_ref (
  id uuid primary key default gen_random_uuid(),
  mandal text not null,
  gp text,
  village text,
  data jsonb not null default '{}'::jsonb,
  source text,
  uploaded_by uuid default auth.uid(),
  uploaded_at timestamptz not null default now()
);
create index if not exists agl_ref_mandal_idx on public.agl_ref (mandal);

create or replace function public.agl_ref_ok()
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.profiles p where p.id = auth.uid() and p.ref_access and coalesce(p.blocked, false) = false);
$$;

alter table public.agl_ref enable row level security;
drop policy if exists agl_ref_sel on public.agl_ref;
drop policy if exists agl_ref_ins on public.agl_ref;
drop policy if exists agl_ref_upd on public.agl_ref;
drop policy if exists agl_ref_del on public.agl_ref;
-- Admin sees everything; an officer sees ONLY his own mandal, and ONLY if Admin gave permission
create policy agl_ref_sel on public.agl_ref for select to authenticated
  using (public.gv_is_admin() or (public.agl_ref_ok() and mandal = public.agl_my_mandal()));
-- Only Admin uploads / changes / deletes
create policy agl_ref_ins on public.agl_ref for insert to authenticated with check (public.gv_is_admin());
create policy agl_ref_upd on public.agl_ref for update to authenticated using (public.gv_is_admin()) with check (public.gv_is_admin());
create policy agl_ref_del on public.agl_ref for delete to authenticated using (public.gv_is_admin());

-- 3. Officers must not be able to give themselves permission (only Admin updates profiles – already the rule)
