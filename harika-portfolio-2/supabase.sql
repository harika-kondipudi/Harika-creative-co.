-- First: Authentication > Users > Add user (you). Turn OFF "Allow new users to sign up".
-- Then replace YOUR-USER-ID below with that user's UID and run this in the SQL Editor.
create table public.site (id int primary key check (id=1), data jsonb not null);
alter table public.site enable row level security;
create policy "public read" on public.site for select using (true);
create policy "owner insert" on public.site for insert to authenticated with check (auth.uid()='YOUR-USER-ID');
create policy "owner update" on public.site for update to authenticated using (auth.uid()='YOUR-USER-ID') with check (auth.uid()='YOUR-USER-ID');
insert into storage.buckets (id,name,public) values ('media','media',true);
create policy "owner upload" on storage.objects for insert to authenticated with check (bucket_id='media' and auth.uid()='YOUR-USER-ID');
