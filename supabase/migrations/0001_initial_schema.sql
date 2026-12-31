-- HOTPICO initial schema
create extension if not exists pgcrypto;

create type public.order_status as enum (
  'awaiting_payment',
  'awaiting_admin',
  'accepted',
  'preparing',
  'ready',
  'out_for_delivery',
  'completed',
  'rejected',
  'cancelled'
);

create type public.payment_method as enum ('card_to_card', 'cash_on_delivery');
create type public.fulfillment_method as enum ('delivery', 'pickup');
create type public.payment_status as enum ('not_required', 'receipt_submitted', 'verified', 'rejected', 'pay_on_delivery');

create table public.store_settings (
  id boolean primary key default true check (id),
  store_name text not null default 'هات پیکو',
  city text not null default 'رامهرمز',
  address text not null default '',
  phone text not null default '',
  logo_url text,
  primary_color text not null default '#D83A24',
  accent_color text not null default '#F5A623',
  delivery_fee bigint not null default 0 check (delivery_fee >= 0),
  card_holder text not null default '',
  card_number text not null default '',
  is_open boolean not null default true,
  accept_asap boolean not null default true,
  accept_scheduled boolean not null default true,
  minimum_preparation_minutes integer not null default 30 check (minimum_preparation_minutes between 0 and 720),
  currency_label text not null default 'تومان',
  updated_at timestamptz not null default now()
);

insert into public.store_settings (id) values (true) on conflict (id) do nothing;

create table public.business_hours (
  id bigint generated always as identity primary key,
  weekday smallint not null check (weekday between 0 and 6),
  opens_at time,
  closes_at time,
  is_closed boolean not null default false,
  unique (weekday)
);

create table public.store_closures (
  id uuid primary key default gen_random_uuid(),
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  note text not null default '',
  check (ends_at > starts_at)
);

create table public.categories (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  description text not null default '',
  image_url text,
  sort_order integer not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table public.products (
  id uuid primary key default gen_random_uuid(),
  category_id uuid references public.categories(id) on delete set null,
  name text not null,
  description text not null default '',
  image_url text,
  price bigint not null check (price >= 0),
  sort_order integer not null default 0,
  is_available boolean not null default true,
  options jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.banners (
  id uuid primary key default gen_random_uuid(),
  title text not null default '',
  subtitle text not null default '',
  image_url text not null,
  target_type text not null default 'none' check (target_type in ('none','category','product','url')),
  target_value text not null default '',
  sort_order integer not null default 0,
  is_active boolean not null default true,
  starts_at timestamptz,
  ends_at timestamptz
);

create table public.orders (
  id uuid primary key default gen_random_uuid(),
  tracking_code text not null unique default upper(encode(gen_random_bytes(5), 'hex')),
  customer_name text not null,
  customer_phone text not null,
  fulfillment public.fulfillment_method not null,
  delivery_address text not null default '',
  address_note text not null default '',
  scheduled_for timestamptz,
  payment_method public.payment_method not null,
  payment_status public.payment_status not null,
  status public.order_status not null default 'awaiting_admin',
  subtotal bigint not null check (subtotal >= 0),
  delivery_fee bigint not null default 0 check (delivery_fee >= 0),
  total bigint not null check (total >= 0),
  customer_note text not null default '',
  admin_note text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check ((fulfillment = 'pickup' and delivery_fee = 0) or fulfillment = 'delivery'),
  check (fulfillment <> 'delivery' or length(trim(delivery_address)) > 0)
);

create table public.order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  product_id uuid references public.products(id) on delete set null,
  product_name text not null,
  unit_price bigint not null check (unit_price >= 0),
  quantity integer not null check (quantity between 1 and 50),
  selected_options jsonb not null default '[]'::jsonb,
  line_total bigint not null check (line_total >= 0)
);

create table public.order_events (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  status public.order_status not null,
  message text not null default '',
  created_at timestamptz not null default now()
);

create table public.payment_receipts (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  storage_path text not null,
  review_status public.payment_status not null default 'receipt_submitted',
  admin_note text not null default '',
  created_at timestamptz not null default now()
);

create table public.order_devices (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  fcm_token text not null,
  platform text not null default 'android',
  created_at timestamptz not null default now(),
  unique (order_id, fcm_token)
);

create table public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default 'مدیر',
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create index orders_status_created_idx on public.orders(status, created_at desc);
create index orders_phone_created_idx on public.orders(customer_phone, created_at desc);
create index order_items_order_idx on public.order_items(order_id);
create index order_events_order_idx on public.order_events(order_id, created_at);
create index products_category_sort_idx on public.products(category_id, sort_order);
create index banners_sort_idx on public.banners(sort_order);

-- All application operations must go through validated Edge Functions.
-- Direct table access from mobile clients is intentionally disabled.
alter table public.store_settings enable row level security;
alter table public.business_hours enable row level security;
alter table public.store_closures enable row level security;
alter table public.categories enable row level security;
alter table public.products enable row level security;
alter table public.banners enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;
alter table public.order_events enable row level security;
alter table public.payment_receipts enable row level security;
alter table public.order_devices enable row level security;
alter table public.admin_users enable row level security;

-- No anon/authenticated policies are created here. Edge Functions use the
-- server-only service role after validating the customer tracking credentials
-- or the authenticated admin identity and role.
