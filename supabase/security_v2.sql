-- Agriloft CRM – Security update v2
-- Run ONCE in Supabase → SQL Editor → New query → paste everything → Run. Safe to run again.
-- Run it after schema.sql and ref_data.sql (if you ever re-run schema.sql, run this file again after it).
--
-- What it adds on top of the existing rules:
--   1. A blocked officer loses access to his data immediately (not after his login expires).
--   2. Each check-in gets the server's own time (received_at), so a backdated or edited check-in time is visible to Admin.
--   3. Photo bucket accepts only images up to 1 MB.
--   4. The public farmer form / forgot-password can't be flooded with junk entries.
--   5. Outside visitors (not logged in) get no table access except the farmer form, forgot-password and settings.
--   6. A final check lists every table and whether its lock (row level security) is ON.

-- 1. "Is this user an active (not blocked) login?"
create or replace function public.agl_active()
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.profiles p where p.id = auth.uid() and coalesce(p.blocked, false) = false);
$$;

alter table public.agl_gps            enable row level security;
alter table public.agl_villages       enable row level security;
alter table public.agl_attendance     enable row level security;
alter table public.agl_farmers        enable row level security;
alter table public.agl_farmer_finance enable row level security;
alter table public.agl_leads          enable row level security;
alter table public.agl_regs           enable row level security;
alter table public.agl_resets         enable row level security;
alter table public.agl_settings       enable row level security;
alter table public.profiles           enable row level security;

-- Attendance: officer adds/reads only his own; Admin reads all
drop policy if exists agl_att_sel on public.agl_attendance;
drop policy if exists agl_att_ins on public.agl_attendance;
create policy agl_att_sel on public.agl_attendance for select to authenticated
  using (public.gv_is_admin() or (user_id = auth.uid() and public.agl_active()));
create policy agl_att_ins on public.agl_attendance for insert to authenticated
  with check (user_id = auth.uid() and public.agl_active());

-- Farmers: officer only his own; Admin all
drop policy if exists agl_f_sel on public.agl_farmers;
drop policy if exists agl_f_ins on public.agl_farmers;
drop policy if exists agl_f_upd on public.agl_farmers;
create policy agl_f_sel on public.agl_farmers for select to authenticated
  using (public.gv_is_admin() or (created_by = auth.uid() and public.agl_active()));
create policy agl_f_ins on public.agl_farmers for insert to authenticated
  with check (created_by = auth.uid() and public.agl_active());
create policy agl_f_upd on public.agl_farmers for update to authenticated
  using (public.gv_is_admin() or (created_by = auth.uid() and public.agl_active()))
  with check (public.gv_is_admin() or (created_by = auth.uid() and public.agl_active()));

-- Loans / assets / money details: officer can only ENTER them for his own farmer, never read them back; only Admin reads
drop policy if exists agl_fin_sel on public.agl_farmer_finance;
drop policy if exists agl_fin_ins on public.agl_farmer_finance;
create policy agl_fin_sel on public.agl_farmer_finance for select to authenticated using (public.gv_is_admin());
create policy agl_fin_ins on public.agl_farmer_finance for insert to authenticated
  with check (public.gv_is_admin() or (public.agl_active() and exists (
    select 1 from public.agl_farmers f where f.id = farmer_id and f.created_by = auth.uid())));

-- Green Valley leads: officer only his own; Admin all
drop policy if exists agl_l_sel on public.agl_leads;
drop policy if exists agl_l_ins on public.agl_leads;
drop policy if exists agl_l_upd on public.agl_leads;
create policy agl_l_sel on public.agl_leads for select to authenticated
  using (public.gv_is_admin() or (created_by = auth.uid() and public.agl_active()));
create policy agl_l_ins on public.agl_leads for insert to authenticated
  with check (public.gv_is_admin() or (created_by = auth.uid() and public.agl_active()));
create policy agl_l_upd on public.agl_leads for update to authenticated
  using (public.gv_is_admin() or (created_by = auth.uid() and public.agl_active()))
  with check (public.gv_is_admin() or (created_by = auth.uid() and public.agl_active()));

-- Own profile: a blocked officer can no longer read it either
drop policy if exists agl_profiles_select on public.profiles;
create policy agl_profiles_select on public.profiles for select to authenticated
  using (public.gv_is_admin() or (id = auth.uid() and public.agl_active()));

-- 2. Server time on every check-in (the phone's time stays in "at"; offline check-ins keep the time they were taken)
alter table public.agl_attendance add column if not exists received_at timestamptz not null default now();

-- 3. Photos: images only, max 1 MB each (the app already shrinks photos to about 50–100 KB)
update storage.buckets set public = false, file_size_limit = 1048576,
  allowed_mime_types = array['image/jpeg','image/png','image/webp']
where id = 'agl-files';
drop policy if exists agl_files2_ins on storage.objects;
drop policy if exists agl_files2_sel on storage.objects;
create policy agl_files2_ins on storage.objects for insert to authenticated
  with check (bucket_id = 'agl-files' and (storage.foldername(name))[1] = auth.uid()::text and public.agl_active());
create policy agl_files2_sel on storage.objects for select to authenticated
  using (bucket_id = 'agl-files' and (public.gv_is_admin() or ((storage.foldername(name))[1] = auth.uid()::text and public.agl_active())));

-- 4. Public farmer form and forgot-password: sensible sizes only (old rows are not touched)
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'agl_regs_sane') then
    alter table public.agl_regs add constraint agl_regs_sane check (
      char_length(name) between 1 and 100 and phone ~ '^[0-9]{10}$'
      and char_length(coalesce(village,'')) <= 100 and char_length(coalesce(mandal,'')) <= 60
      and char_length(coalesce(acres,'')) <= 20 and coalesce(cardinality(needs),0) <= 20) not valid;
  end if;
  if not exists (select 1 from pg_constraint where conname = 'agl_resets_sane') then
    alter table public.agl_resets add constraint agl_resets_sane check (char_length(login_id) between 1 and 60) not valid;
  end if;
end $$;

-- 5. Not-logged-in visitors: only the farmer form, forgot-password request and settings (company name, social links)
revoke all on public.profiles, public.agl_gps, public.agl_villages, public.agl_attendance, public.agl_farmers,
  public.agl_farmer_finance, public.agl_leads from anon;
do $$ begin
  if to_regclass('public.agl_ref') is not null then execute 'revoke all on public.agl_ref from anon'; end if;
end $$;

notify pgrst, 'reload schema';

-- 6. Check: every row must say lock_on = true
select c.relname as table_name, c.relrowsecurity as lock_on
from pg_class c join pg_namespace n on n.oid = c.relnamespace
where n.nspname = 'public' and c.relkind = 'r' and (c.relname like 'agl_%' or c.relname = 'profiles')
order by 1;
