-- BizPilot multi-tenant foundation
create extension if not exists pgcrypto;

create table if not exists public.businesses (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  owner_id uuid not null references auth.users(id) on delete restrict,
  currency text not null default 'INR',
  created_at timestamptz not null default now()
);

create table if not exists public.business_members (
  business_id uuid not null references public.businesses(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null check (role in ('owner','admin','manager','staff')),
  created_at timestamptz not null default now(),
  primary key (business_id,user_id)
);

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses(id) on delete cascade,
  name text not null,
  sku text,
  category text,
  purchase_price numeric(12,2) not null default 0 check (purchase_price >= 0),
  selling_price numeric(12,2) not null default 0 check (selling_price >= 0),
  quantity integer not null default 0 check (quantity >= 0),
  low_stock_threshold integer not null default 5 check (low_stock_threshold >= 0),
  created_at timestamptz not null default now(),
  unique (business_id,sku)
);

create table if not exists public.customers (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses(id) on delete cascade,
  name text not null,
  phone text,
  email text,
  created_at timestamptz not null default now()
);

create table if not exists public.sales (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses(id) on delete cascade,
  customer_id uuid references public.customers(id) on delete set null,
  total numeric(12,2) not null check (total >= 0),
  payment_method text not null default 'cash',
  payment_status text not null default 'paid' check (payment_status in ('paid','partial','pending')),
  created_at timestamptz not null default now()
);

create table if not exists public.sale_items (
  id uuid primary key default gen_random_uuid(),
  sale_id uuid not null references public.sales(id) on delete cascade,
  product_id uuid references public.products(id) on delete set null,
  description text not null,
  quantity integer not null check (quantity > 0),
  unit_price numeric(12,2) not null check (unit_price >= 0),
  line_total numeric(12,2) not null check (line_total >= 0)
);

create table if not exists public.expenses (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses(id) on delete cascade,
  category text not null,
  description text,
  amount numeric(12,2) not null check (amount > 0),
  spent_at date not null default current_date,
  created_at timestamptz not null default now()
);

create table if not exists public.payments (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses(id) on delete cascade,
  customer_id uuid references public.customers(id) on delete set null,
  sale_id uuid references public.sales(id) on delete set null,
  amount numeric(12,2) not null check (amount > 0),
  method text not null default 'cash',
  received_at timestamptz not null default now()
);

create table if not exists public.subscriptions (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null unique references public.businesses(id) on delete cascade,
  plan text not null default 'free' check (plan in ('free','starter','business')),
  status text not null default 'inactive' check (status in ('active','inactive','past_due','cancelled')),
  provider_subscription_id text,
  current_period_end timestamptz,
  updated_at timestamptz not null default now()
);

create or replace function public.is_business_member(target_business uuid)
returns boolean language sql stable security definer set search_path = public
as $$ select exists (select 1 from public.business_members m where m.business_id=target_business and m.user_id=auth.uid()) $$;

alter table public.businesses enable row level security;
alter table public.business_members enable row level security;
alter table public.products enable row level security;
alter table public.customers enable row level security;
alter table public.sales enable row level security;
alter table public.sale_items enable row level security;
alter table public.expenses enable row level security;
alter table public.payments enable row level security;
alter table public.subscriptions enable row level security;

create policy "members can view their businesses" on public.businesses for select using (public.is_business_member(id));
create policy "owners can create businesses" on public.businesses for insert with check (owner_id=auth.uid());
create policy "members can view membership" on public.business_members for select using (public.is_business_member(business_id));
create policy "owners can add themselves" on public.business_members for insert with check (
  user_id=auth.uid() and role='owner' and exists(select 1 from public.businesses b where b.id=business_id and b.owner_id=auth.uid())
);

create policy "members manage products" on public.products for all using (public.is_business_member(business_id)) with check (public.is_business_member(business_id));
create policy "members manage customers" on public.customers for all using (public.is_business_member(business_id)) with check (public.is_business_member(business_id));
create policy "members manage sales" on public.sales for all using (public.is_business_member(business_id)) with check (public.is_business_member(business_id));
create policy "members manage expenses" on public.expenses for all using (public.is_business_member(business_id)) with check (public.is_business_member(business_id));
create policy "members manage payments" on public.payments for all using (public.is_business_member(business_id)) with check (public.is_business_member(business_id));
create policy "members view subscriptions" on public.subscriptions for select using (public.is_business_member(business_id));
create policy "members manage sale items through business sales" on public.sale_items for all
using (exists(select 1 from public.sales s where s.id=sale_id and public.is_business_member(s.business_id)))
with check (exists(select 1 from public.sales s where s.id=sale_id and public.is_business_member(s.business_id)));

create index if not exists products_business_idx on public.products(business_id);
create index if not exists sales_business_created_idx on public.sales(business_id,created_at desc);
create index if not exists expenses_business_date_idx on public.expenses(business_id,spent_at desc);
create index if not exists customers_business_idx on public.customers(business_id);
