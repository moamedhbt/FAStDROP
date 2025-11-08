-- FIXED RLS Policies (Fixes infinite recursion)

-- Drop existing problematic policies
drop policy if exists profiles_self_read on profiles;
drop policy if exists profiles_self_update on profiles;
drop policy if exists profiles_insert on profiles;
drop policy if exists deliveries_read_open on deliveries;
drop policy if exists deliveries_create on deliveries;
drop policy if exists deliveries_update_admin on deliveries;
drop policy if exists delivery_events_read on delivery_events;

-- Recreate profiles policies WITHOUT infinite recursion
-- Allow users to read their own profile
create policy profiles_self_read on profiles
for select using (id = auth.uid());

-- Allow users to update their own profile
create policy profiles_self_update on profiles
for update using (id = auth.uid());

-- Allow users to insert their own profile
create policy profiles_insert on profiles
for insert with check (id = auth.uid());

-- Recreate deliveries policies
-- deliveries read access
create policy deliveries_read_open on deliveries
for select using (
  status = 'open'
  or created_by = auth.uid()
  or assigned_to = auth.uid()
  or auth.uid() is null -- For testing without auth
);

-- deliveries create (customers only) - simplified for now
create policy deliveries_create on deliveries
for insert with check (created_by = auth.uid());

-- updates go through RPCs; block direct updates
create policy deliveries_update_admin on deliveries
for update using (false);

-- delivery_events: read own events
create policy delivery_events_read on delivery_events
for select using (
  actor = auth.uid() 
  or exists (select 1 from deliveries d where d.id = delivery_id and (d.created_by = auth.uid() or d.assigned_to = auth.uid()))
  or auth.uid() is null -- For testing without auth
);

-- Also enable RLS for tables if not already enabled
alter table profiles enable row level security;
alter table deliveries enable row level security;
alter table delivery_events enable row level security;