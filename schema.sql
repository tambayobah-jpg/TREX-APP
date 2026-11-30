-- Run once in a NEW Supabase project. Never expose a service-role key.
begin;
create table public.listings (
 id uuid primary key default gen_random_uuid(), owner_id uuid not null references auth.users(id) on delete cascade,
 title text not null check(char_length(title) between 1 and 100), kind text not null check(kind in ('product','service')),
 category text not null check(category in ('Vehicles','Phones','Property','Electronics','Fashion','Auto Parts','Furniture','Agriculture','Services','Jobs','Food','Other')),
 city text not null check(city in ('Freetown','Waterloo','Bo','Kenema','Makeni','Koidu','Port Loko','Other')),
 price numeric(11,2) not null check(price between 0 and 999999999), description text not null check(char_length(description) between 1 and 2000),
 phone text check(char_length(phone)<=30), image_path text, state text not null default 'active' check(state in ('active','removed','blocked')),
 created_at timestamptz not null default now(), check(image_path is null or split_part(image_path,'/',1)=owner_id::text)
);
create index listings_active_idx on public.listings(state,created_at desc);
create index listings_owner_idx on public.listings(owner_id);
create table public.ad_requests(id uuid primary key default gen_random_uuid(),owner_id uuid not null references auth.users(id) on delete cascade,listing_id uuid not null references public.listings(id) on delete cascade,package text not null check(package in ('boost','featured','business')),status text not null default 'pending' check(status in ('pending','approved','rejected')),created_at timestamptz not null default now());
create table public.reports(id uuid primary key default gen_random_uuid(),reporter_id uuid not null references auth.users(id) on delete cascade,listing_id uuid not null references public.listings(id) on delete cascade,reason text not null check(char_length(reason) between 1 and 500),created_at timestamptz not null default now());
alter table public.listings enable row level security;
alter table public.ad_requests enable row level security;
alter table public.reports enable row level security;
revoke all on public.listings,public.ad_requests,public.reports from anon,authenticated;
grant select on public.listings to anon,authenticated;
grant insert(owner_id,title,kind,category,city,price,description,phone,image_path) on public.listings to authenticated;
grant update(state) on public.listings to authenticated;
grant select on public.ad_requests to authenticated;
grant insert(owner_id,listing_id,package) on public.ad_requests to authenticated;
grant insert(reporter_id,listing_id,reason) on public.reports to authenticated;
create policy listing_read on public.listings for select using(state='active' or owner_id=(select auth.uid()));
create policy listing_create on public.listings for insert to authenticated with check(owner_id=(select auth.uid()) and state='active');
create policy listing_remove on public.listings for update to authenticated using(owner_id=(select auth.uid()) and state='active') with check(owner_id=(select auth.uid()) and state='removed');
create policy ads_read on public.ad_requests for select to authenticated using(owner_id=(select auth.uid()));
create policy ads_create on public.ad_requests for insert to authenticated with check(owner_id=(select auth.uid()) and status='pending' and exists(select 1 from public.listings l where l.id=listing_id and l.owner_id=(select auth.uid()) and l.state='active'));
create policy report_create on public.reports for insert to authenticated with check(reporter_id=(select auth.uid()) and exists(select 1 from public.listings l where l.id=listing_id and l.state='active'));
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values('listing-images','listing-images',true,5242880,array['image/jpeg','image/png','image/webp']);
create policy photo_upload on storage.objects for insert to authenticated with check(bucket_id='listing-images' and (storage.foldername(name))[1]=(select auth.uid())::text);
create policy photo_delete on storage.objects for delete to authenticated using(bucket_id='listing-images' and (storage.foldername(name))[1]=(select auth.uid())::text);
create policy photo_owner_read on storage.objects for select to authenticated using(bucket_id='listing-images' and (storage.foldername(name))[1]=(select auth.uid())::text);
commit;
