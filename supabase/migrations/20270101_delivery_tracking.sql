-- Samariya Foods: privacy-limited live delivery GPS tracking
-- Run once in Supabase SQL Editor.
create table if not exists public.delivery_tracking (
  order_id uuid primary key references public.orders(id) on delete cascade,
  customer_id uuid not null,
  latitude double precision not null check (latitude between -90 and 90),
  longitude double precision not null check (longitude between -180 and 180),
  accuracy_m integer,
  is_sharing boolean not null default false,
  updated_at timestamptz not null default now()
);

alter table public.delivery_tracking enable row level security;

drop policy if exists "Customers and admin can read delivery tracking" on public.delivery_tracking;
create policy "Customers and admin can read delivery tracking"
on public.delivery_tracking for select to authenticated
using (
  customer_id = auth.uid()
  or auth.uid() = 'fda92f60-5d81-47ec-b7bf-922d6d1ceadc'::uuid
);

drop policy if exists "Admin can insert delivery tracking" on public.delivery_tracking;
create policy "Admin can insert delivery tracking"
on public.delivery_tracking for insert to authenticated
with check (auth.uid() = 'fda92f60-5d81-47ec-b7bf-922d6d1ceadc'::uuid);

drop policy if exists "Admin can update delivery tracking" on public.delivery_tracking;
create policy "Admin can update delivery tracking"
on public.delivery_tracking for update to authenticated
using (auth.uid() = 'fda92f60-5d81-47ec-b7bf-922d6d1ceadc'::uuid)
with check (auth.uid() = 'fda92f60-5d81-47ec-b7bf-922d6d1ceadc'::uuid);

grant select, insert, update on public.delivery_tracking to authenticated;
