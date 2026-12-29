-- Run this whole file in Supabase > SQL Editor. It is safe to run more than once.
-- Replace YOUR-USER-ID (only here, one place) with your UID from Authentication > Users.
create or replace function public.is_owner() returns boolean
language sql stable set search_path = '' as
$$ select coalesce(auth.uid() = 'YOUR-USER-ID'::uuid, false) $$;

create table if not exists public.site (id int primary key check (id = 1), data jsonb not null);
alter table public.site enable row level security;
grant select on public.site to anon, authenticated;
grant insert, update on public.site to authenticated;

drop policy if exists "public read" on public.site;
drop policy if exists "owner insert" on public.site;
drop policy if exists "owner update" on public.site;
create policy "public read" on public.site for select using (true);
create policy "owner insert" on public.site for insert to authenticated with check (public.is_owner());
create policy "owner update" on public.site for update to authenticated using (public.is_owner()) with check (public.is_owner());

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('media', 'media', true, 5242880, array['image/jpeg','image/png','image/webp','image/gif','application/pdf'])
on conflict (id) do update set public = true, file_size_limit = excluded.file_size_limit, allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "owner upload" on storage.objects;
create policy "owner upload" on storage.objects for insert to authenticated with check (bucket_id = 'media' and public.is_owner());
