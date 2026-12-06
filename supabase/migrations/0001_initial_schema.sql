-- QurbanMart Initial Supabase PostgreSQL Schema
-- Follows supabase-postgres-best-practices:
--   - Wrap auth.uid() in (select auth.uid()) inside RLS policies
--   - Index every FK and RLS-filtered column
--   - Use text, timestamptz, bigint, uuid
--   - SECURITY DEFINER RPCs with set search_path = '' and explicit auth.uid() checks

create extension if not exists pgcrypto;

-- 1. PROFILES
create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  full_name text not null default '',
  email text not null default '',
  phone text not null default '',
  avatar_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.profiles enable row level security;

create policy profiles_select_own on public.profiles
  for select to authenticated
  using ((select auth.uid()) = id);

create policy profiles_update_own on public.profiles
  for update to authenticated
  using ((select auth.uid()) = id)
  with check ((select auth.uid()) = id);

-- 2. USER ADDRESSES
create table if not exists public.user_addresses (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  label text not null,
  recipient_name text not null,
  phone text not null,
  full_address text not null,
  is_primary boolean not null default false,
  created_at timestamptz not null default now()
);

create index if not exists user_addresses_user_id_idx
  on public.user_addresses (user_id, is_primary desc, created_at desc);

alter table public.user_addresses enable row level security;

create policy user_addresses_select_own on public.user_addresses
  for select to authenticated
  using ((select auth.uid()) = user_id);

create policy user_addresses_insert_own on public.user_addresses
  for insert to authenticated
  with check ((select auth.uid()) = user_id);

create policy user_addresses_update_own on public.user_addresses
  for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy user_addresses_delete_own on public.user_addresses
  for delete to authenticated
  using ((select auth.uid()) = user_id);

create or replace function public.ensure_single_primary_address()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.is_primary then
    update public.user_addresses
    set is_primary = false
    where user_id = new.user_id
      and id <> new.id
      and is_primary = true;
  end if;
  return new;
end;
$$;

drop trigger if exists trg_single_primary_address on public.user_addresses;
create trigger trg_single_primary_address
  before insert or update on public.user_addresses
  for each row
  execute function public.ensure_single_primary_address();

-- 3. FARMS & ANIMALS (CATALOG)
create table if not exists public.farms (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  location text not null,
  rating numeric(2,1) not null default 5.0,
  reviews_count integer not null default 0,
  about text not null default '',
  banner_url text,
  avatar_url text,
  created_at timestamptz not null default now()
);

alter table public.farms enable row level security;

create policy farms_public_read on public.farms
  for select to anon, authenticated
  using (true);

create table if not exists public.animals (
  id uuid primary key default gen_random_uuid(),
  farm_id uuid not null references public.farms (id) on delete cascade,
  name text not null,
  category text not null check (category in ('Sapi', 'Kambing', 'Domba')),
  breed text not null default '',
  weight text not null,
  age text not null,
  location text not null,
  price bigint not null check (price > 0),
  stock integer not null default 1 check (stock >= 0),
  description text not null default '',
  image_url text,
  gallery_urls text[] not null default '{}',
  created_at timestamptz not null default now()
);

create index if not exists animals_farm_id_idx on public.animals (farm_id);
create index if not exists animals_category_idx on public.animals (category) where stock > 0;

alter table public.animals enable row level security;

create policy animals_public_read on public.animals
  for select to anon, authenticated
  using (true);

-- 4. PARTNER FOUNDATIONS (YAYASAN)
create table if not exists public.foundations (
  id uuid primary key default gen_random_uuid(),
  label text not null,
  name text not null,
  pic_name text not null,
  phone text not null,
  address text not null,
  quota_label text not null default '',
  is_active boolean not null default true
);

alter table public.foundations enable row level security;

create policy foundations_public_read on public.foundations
  for select to anon, authenticated
  using (is_active = true);

-- 5. FAVORITES
create table if not exists public.favorites (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  animal_id uuid not null references public.animals (id) on delete cascade,
  created_at timestamptz not null default now(),
  unique (user_id, animal_id)
);

create index if not exists favorites_user_id_idx on public.favorites (user_id);
create index if not exists favorites_animal_id_idx on public.favorites (animal_id);

alter table public.favorites enable row level security;

create policy favorites_select_own on public.favorites
  for select to authenticated
  using ((select auth.uid()) = user_id);

create policy favorites_insert_own on public.favorites
  for insert to authenticated
  with check ((select auth.uid()) = user_id);

create policy favorites_delete_own on public.favorites
  for delete to authenticated
  using ((select auth.uid()) = user_id);

-- 6. WALLETS & WALLET TRANSACTIONS (TABUNGAN / SALDO QURBAN)
create table if not exists public.wallets (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references auth.users (id) on delete cascade,
  balance bigint not null default 0 check (balance >= 0),
  updated_at timestamptz not null default now()
);

create index if not exists wallets_user_id_idx on public.wallets (user_id);

alter table public.wallets enable row level security;

create policy wallets_select_own on public.wallets
  for select to authenticated
  using ((select auth.uid()) = user_id);

create table if not exists public.wallet_transactions (
  id uuid primary key default gen_random_uuid(),
  wallet_id uuid not null references public.wallets (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  title text not null,
  amount bigint not null check (amount > 0),
  is_income boolean not null,
  reference_order_id uuid,
  created_at timestamptz not null default now()
);

create index if not exists wallet_transactions_wallet_id_idx
  on public.wallet_transactions (wallet_id, created_at desc);
create index if not exists wallet_transactions_user_id_idx
  on public.wallet_transactions (user_id, created_at desc);

alter table public.wallet_transactions enable row level security;

create policy wallet_transactions_select_own on public.wallet_transactions
  for select to authenticated
  using ((select auth.uid()) = user_id);

-- 7. ORDERS, TRACKING EVENTS & REPORTS
create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  order_code text not null unique,
  user_id uuid not null references auth.users (id) on delete cascade,
  animal_id uuid not null references public.animals (id),
  animal_snapshot jsonb not null,
  distribution_type text not null check (distribution_type in ('delivery', 'sedekah')),
  address_id uuid references public.user_addresses (id) on delete set null,
  foundation_id uuid references public.foundations (id) on delete set null,
  custom_recipient jsonb,
  payment_method text not null,
  total_amount bigint not null check (total_amount > 0),
  status text not null default 'Dalam Proses',
  created_at timestamptz not null default now()
);

create index if not exists orders_user_id_idx
  on public.orders (user_id, created_at desc);
create index if not exists orders_animal_id_idx on public.orders (animal_id);
create index if not exists orders_address_id_idx on public.orders (address_id);
create index if not exists orders_foundation_id_idx on public.orders (foundation_id);

alter table public.orders enable row level security;

create policy orders_select_own on public.orders
  for select to authenticated
  using ((select auth.uid()) = user_id);

create table if not exists public.order_tracking_events (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  title text not null,
  description text not null default '',
  is_completed boolean not null default false,
  event_time timestamptz not null default now()
);

create index if not exists order_tracking_events_order_id_idx
  on public.order_tracking_events (order_id, event_time asc);
create index if not exists order_tracking_events_user_id_idx
  on public.order_tracking_events (user_id);

alter table public.order_tracking_events enable row level security;

create policy order_tracking_select_own on public.order_tracking_events
  for select to authenticated
  using ((select auth.uid()) = user_id);

create table if not exists public.order_reports (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  title text not null,
  notes text not null default '',
  photo_url text,
  created_at timestamptz not null default now()
);

create index if not exists order_reports_order_id_idx
  on public.order_reports (order_id, created_at desc);
create index if not exists order_reports_user_id_idx
  on public.order_reports (user_id);

alter table public.order_reports enable row level security;

create policy order_reports_select_own on public.order_reports
  for select to authenticated
  using ((select auth.uid()) = user_id);

-- 8. AUTO-CREATE PROFILE & WALLET ON SIGN-UP
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, full_name, email)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'full_name', ''),
    coalesce(new.email, '')
  )
  on conflict (id) do nothing;

  insert into public.wallets (user_id, balance)
  values (new.id, 0)
  on conflict (user_id) do nothing;

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row
  execute function public.handle_new_user();

-- 9. SECURE WALLET TOP-UP RPC
create or replace function public.top_up_wallet(
  p_amount bigint,
  p_description text default 'Isi Saldo (Top Up)'
)
returns bigint
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := (select auth.uid());
  v_wallet_id uuid;
  v_new_balance bigint;
begin
  if v_user_id is null then
    raise exception 'UNAUTHENTICATED';
  end if;
  if p_amount is null or p_amount <= 0 then
    raise exception 'INVALID_AMOUNT';
  end if;

  insert into public.wallets (user_id, balance)
  values (v_user_id, 0)
  on conflict (user_id) do nothing;

  update public.wallets
  set balance = balance + p_amount,
      updated_at = now()
  where user_id = v_user_id
  returning id, balance into v_wallet_id, v_new_balance;

  insert into public.wallet_transactions (wallet_id, user_id, title, amount, is_income)
  values (v_wallet_id, v_user_id, coalesce(nullif(trim(p_description), ''), 'Isi Saldo (Top Up)'), p_amount, true);

  return v_new_balance;
end;
$$;

revoke execute on function public.top_up_wallet(bigint, text) from public, anon;
grant execute on function public.top_up_wallet(bigint, text) to authenticated;

-- 10. ATOMIC CHECKOUT RPC
create or replace function public.create_qurban_order(
  p_animal_id uuid,
  p_distribution_type text,
  p_address_id uuid default null,
  p_foundation_id uuid default null,
  p_custom_recipient jsonb default null,
  p_payment_method text default 'Saldo Qurban'
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := (select auth.uid());
  v_animal record;
  v_wallet record;
  v_order_id uuid;
  v_order_code text;
begin
  if v_user_id is null then
    raise exception 'UNAUTHENTICATED';
  end if;

  if p_distribution_type not in ('delivery', 'sedekah') then
    raise exception 'INVALID_DISTRIBUTION_TYPE';
  end if;

  -- Consistent lock order: lock animal first, then wallet
  select id, name, category, weight, age, location, price, stock, image_url
  into v_animal
  from public.animals
  where id = p_animal_id
  for update;

  if not found then
    raise exception 'ANIMAL_NOT_FOUND';
  end if;

  if v_animal.stock < 1 then
    raise exception 'OUT_OF_STOCK';
  end if;

  if p_payment_method = 'Saldo Qurban' then
    select id, balance
    into v_wallet
    from public.wallets
    where user_id = v_user_id
    for update;

    if not found or v_wallet.balance < v_animal.price then
      raise exception 'INSUFFICIENT_BALANCE';
    end if;

    update public.wallets
    set balance = balance - v_animal.price,
        updated_at = now()
    where id = v_wallet.id;
  end if;

  update public.animals
  set stock = stock - 1
  where id = v_animal.id;

  v_order_code := '#QM' || to_char(now(), 'YYMMDDHH24MISS') || substr(gen_random_uuid()::text, 1, 4);

  insert into public.orders (
    order_code, user_id, animal_id, animal_snapshot,
    distribution_type, address_id, foundation_id, custom_recipient,
    payment_method, total_amount, status
  )
  values (
    v_order_code,
    v_user_id,
    v_animal.id,
    jsonb_build_object(
      'id', v_animal.id,
      'name', v_animal.name,
      'category', v_animal.category,
      'weight', v_animal.weight,
      'age', v_animal.age,
      'location', v_animal.location,
      'price', v_animal.price,
      'image_url', v_animal.image_url
    ),
    p_distribution_type,
    p_address_id,
    p_foundation_id,
    p_custom_recipient,
    p_payment_method,
    v_animal.price,
    'Dalam Proses'
  )
  returning id into v_order_id;

  if p_payment_method = 'Saldo Qurban' then
    insert into public.wallet_transactions (wallet_id, user_id, title, amount, is_income, reference_order_id)
    values (v_wallet.id, v_user_id, 'Pembayaran ' || v_animal.name, v_animal.price, false, v_order_id);
  end if;

  insert into public.order_tracking_events (order_id, user_id, title, description, is_completed)
  values (
    v_order_id,
    v_user_id,
    'Pesanan Diterima',
    'Pesanan ' || v_animal.name || ' sedang diproses oleh peternak.',
    true
  );

  return v_order_id;
end;
$$;

revoke execute on function public.create_qurban_order(uuid, text, uuid, uuid, jsonb, text) from public, anon;
grant execute on function public.create_qurban_order(uuid, text, uuid, uuid, jsonb, text) to authenticated;

-- 11. STORAGE BUCKETS
insert into storage.buckets (id, name, public)
values
  ('avatars', 'avatars', true),
  ('catalog', 'catalog', true),
  ('order-reports', 'order-reports', true)
on conflict (id) do nothing;

create policy avatars_upload_own on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

create policy avatars_update_own on storage.objects
  for update to authenticated
  using (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

create policy public_buckets_read on storage.objects
  for select to anon, authenticated
  using (bucket_id in ('avatars', 'catalog', 'order-reports'));
