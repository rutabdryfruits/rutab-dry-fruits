-- =====================================================================
-- Rutab Dry Fruits — Supabase সেটআপ (Supabase → SQL Editor → New query → Run)
-- আগে "ধাপ ০" দিয়ে এখনকার অবস্থা দেখুন, তারপর বাকিগুলো চালান।
-- =====================================================================

-- ধাপ ০: এখন কোন টেবিলে কী নিরাপত্তা-নিয়ম (policy) আছে দেখুন
select schemaname, tablename, policyname, roles, cmd, qual
from pg_policies where tablename in ('orders','order_items','reviews','products','site_data');

-- ধাপ ১: ক্লাউড সিঙ্কের টেবিল (সব সেটিংস এখানে থাকবে, সব ডিভাইস এখান থেকে পড়বে)
create table if not exists public.site_data (
  key text primary key,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);
alter table public.site_data enable row level security;

drop policy if exists rutab_site_read   on public.site_data;
drop policy if exists rutab_site_insert on public.site_data;
drop policy if exists rutab_site_update on public.site_data;
-- সবাই 'main' পড়তে পারবে; 'private' (ক্রয়মূল্য) শুধু লগইন করা অ্যাডমিন
create policy rutab_site_read   on public.site_data for select using (key <> 'private' or auth.role() = 'authenticated');
create policy rutab_site_insert on public.site_data for insert to authenticated with check (true);
create policy rutab_site_update on public.site_data for update to authenticated using (true) with check (true);

-- ধাপ ২: অর্ডার — গ্রাহক শুধু নতুন অর্ডার দিতে পারবে, দেখতে/বদলাতে পারবে শুধু অ্যাডমিন
alter table public.orders      enable row level security;
alter table public.order_items enable row level security;
drop policy if exists rutab_orders_insert on public.orders;
drop policy if exists rutab_orders_read   on public.orders;
drop policy if exists rutab_orders_update on public.orders;
create policy rutab_orders_insert on public.orders for insert to anon, authenticated with check (true);
create policy rutab_orders_read   on public.orders for select to authenticated using (true);
create policy rutab_orders_update on public.orders for update to authenticated using (true) with check (true);
drop policy if exists rutab_items_insert on public.order_items;
drop policy if exists rutab_items_read   on public.order_items;
create policy rutab_items_insert on public.order_items for insert to anon, authenticated with check (true);
create policy rutab_items_read   on public.order_items for select to authenticated using (true);
-- ⚠️ ধাপ ০-তে যদি orders/order_items-এ আগের কোনো পুরনো policy দেখেন যেটা anon-কে select দেয়,
-- সেটা মুছুন:  drop policy "<পুরনো নাম>" on public.orders;

-- ধাপ ৩: ছবি আপলোড (অ্যাডমিন যে ছবি দেয় সেটা product-images বাকেটে যাবে)
drop policy if exists rutab_img_insert on storage.objects;
drop policy if exists rutab_img_update on storage.objects;
create policy rutab_img_insert on storage.objects for insert to authenticated with check (bucket_id = 'product-images');
create policy rutab_img_update on storage.objects for update to authenticated using (bucket_id = 'product-images') with check (bucket_id = 'product-images');
