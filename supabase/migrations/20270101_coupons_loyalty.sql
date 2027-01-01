-- Samariya Foods: coupons + loyalty points
alter table public.orders
  add column if not exists coupon_code text,
  add column if not exists discount_amount numeric(10,2) not null default 0;

create table if not exists public.coupons (
  code text primary key,
  discount_percent integer not null default 0 check (discount_percent between 0 and 100),
  discount_fixed numeric(10,2) not null default 0 check (discount_fixed >= 0),
  min_order numeric(10,2) not null default 0 check (min_order >= 0),
  max_discount numeric(10,2),
  active boolean not null default true,
  expires_at timestamptz,
  created_at timestamptz not null default now()
);

alter table public.coupons enable row level security;
drop policy if exists coupons_read_active on public.coupons;
create policy coupons_read_active on public.coupons
for select to anon, authenticated
using (active = true and (expires_at is null or expires_at > now()));

create table if not exists public.loyalty_points (
  customer_id uuid primary key references auth.users(id) on delete cascade,
  points integer not null default 0 check (points >= 0),
  updated_at timestamptz not null default now()
);
alter table public.loyalty_points enable row level security;
drop policy if exists loyalty_read_own on public.loyalty_points;
create policy loyalty_read_own on public.loyalty_points
for select to authenticated using (auth.uid() = customer_id);

create table if not exists public.loyalty_ledger (
  id bigint generated always as identity primary key,
  customer_id uuid not null references auth.users(id) on delete cascade,
  order_id uuid not null unique references public.orders(id) on delete cascade,
  points_earned integer not null check (points_earned >= 0),
  created_at timestamptz not null default now()
);
alter table public.loyalty_ledger enable row level security;
drop policy if exists loyalty_ledger_read_own on public.loyalty_ledger;
create policy loyalty_ledger_read_own on public.loyalty_ledger
for select to authenticated using (auth.uid() = customer_id);

grant select on public.coupons to anon, authenticated;
grant select on public.loyalty_points, public.loyalty_ledger to authenticated;

insert into public.coupons (code, discount_percent, min_order, max_discount, active)
values ('SAMARIYA10', 10, 199, 50, true),
       ('WELCOME20', 20, 149, 40, true),
       ('SAFSPP01', 10, 0, null, true)
on conflict (code) do update set
  discount_percent = excluded.discount_percent,
  discount_fixed = excluded.discount_fixed,
  min_order = excluded.min_order,
  max_discount = excluded.max_discount,
  active = excluded.active;

create or replace function public.award_samariya_loyalty_points()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  earned integer;
begin
  if new.status = 'Delivered' and old.status is distinct from 'Delivered' then
    earned := floor(greatest(coalesce(new.total, 0), 0) / 100)::integer;
    if earned > 0 then
      insert into public.loyalty_ledger (customer_id, order_id, points_earned)
      values (new.customer_id, new.id, earned)
      on conflict (order_id) do nothing;
      if found then
        insert into public.loyalty_points (customer_id, points, updated_at)
        values (new.customer_id, earned, now())
        on conflict (customer_id) do update
          set points = public.loyalty_points.points + excluded.points,
              updated_at = now();
      end if;
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists trg_award_samariya_loyalty on public.orders;
create trigger trg_award_samariya_loyalty
after update of status on public.orders
for each row execute function public.award_samariya_loyalty_points();
