create table if not exists public.order_drafts (
 customer_id uuid primary key references auth.users(id) on delete cascade,
 draft jsonb not null default '{}'::jsonb,
 updated_at timestamptz not null default now()
);
alter table public.order_drafts enable row level security;
drop policy if exists customer_drafts_select_own on public.order_drafts;
create policy customer_drafts_select_own on public.order_drafts for select to authenticated using (auth.uid() = customer_id);
drop policy if exists customer_drafts_insert_own on public.order_drafts;
create policy customer_drafts_insert_own on public.order_drafts for insert to authenticated with check (auth.uid() = customer_id);
drop policy if exists customer_drafts_update_own on public.order_drafts;
create policy customer_drafts_update_own on public.order_drafts for update to authenticated using (auth.uid() = customer_id) with check (auth.uid() = customer_id);
drop policy if exists customer_drafts_delete_own on public.order_drafts;
create policy customer_drafts_delete_own on public.order_drafts for delete to authenticated using (auth.uid() = customer_id);
grant select, insert, update, delete on public.order_drafts to authenticated;
