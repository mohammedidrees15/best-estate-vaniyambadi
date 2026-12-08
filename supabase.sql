-- Run once in a new Supabase project. Add owner UUID separately after creating user.
create table public.admin_users (user_id uuid primary key references auth.users(id) on delete cascade);
alter table public.admin_users enable row level security;
revoke all on public.admin_users from anon, authenticated;
create function public.is_admin() returns boolean language sql stable security definer set search_path = '' as $$ select exists(select 1 from public.admin_users where user_id = (select auth.uid())); $$;
revoke all on function public.is_admin() from public;
grant execute on function public.is_admin() to authenticated;
create table public.properties (
 id uuid primary key default gen_random_uuid(), title text not null check(length(trim(title))>0), size numeric not null check(size>0), dimensions text not null default '', address text not null check(length(trim(address))>0), landmark text not null default '', status text not null default 'available' check(status in ('available','sold')), photos text[] not null check(cardinality(photos) between 1 and 12), sketch text, created_at timestamptz not null default now()
);
alter table public.properties enable row level security;
grant select on public.properties to anon, authenticated;
grant insert, update, delete on public.properties to authenticated;
create policy "Public reads properties" on public.properties for select to anon, authenticated using (true);
create policy "Admins insert" on public.properties for insert to authenticated with check ((select public.is_admin()));
create policy "Admins update" on public.properties for update to authenticated using ((select public.is_admin())) with check ((select public.is_admin()));
create policy "Admins delete" on public.properties for delete to authenticated using ((select public.is_admin()));
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values ('property-media','property-media',true,5242880,array['image/jpeg','image/png','image/webp']);
create policy "Admins upload media" on storage.objects for insert to authenticated with check (bucket_id='property-media' and (select public.is_admin()));
create policy "Admins read media metadata" on storage.objects for select to authenticated using (bucket_id='property-media' and (select public.is_admin()));
create policy "Admins delete media" on storage.objects for delete to authenticated using (bucket_id='property-media' and (select public.is_admin()));
