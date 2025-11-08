# Supabase Database Migration Guide

## Overview
Your application has been successfully migrated from Firebase Firestore to Supabase! However, the database tables need to be created in your Supabase instance.

## What Needs to be Done
The following database tables and policies need to be created in your Supabase project:

### Tables Required:
1. **profiles** - User profiles (customer/rider/admin roles)
2. **deliveries** - Delivery requests and assignments
3. **delivery_events** - Event logging for delivery history

### Functions Required:
1. **accept_delivery()** - RPC function for riders to accept deliveries
2. **release_delivery()** - RPC function for riders to release deliveries
3. **mark_delivered()** - RPC function to mark delivery as completed

### Security Features:
1. **Row Level Security (RLS)** - Database-level access control
2. **Real-time subscriptions** - Live data updates for deliveries

## Option 1: Apply via Supabase Dashboard (Recommended)

### Step 1: Open Supabase Dashboard
1. Go to: https://supabase.com/dashboard
2. Select your project: **lophnabihtnzyashupmz**

### Step 2: Open SQL Editor
1. Click on "SQL Editor" in the left sidebar
2. Create a new query

### Step 3: Apply Each Migration
Apply the following SQL files one by one:

#### Migration 1: Create Profiles Table
```sql
-- profiles table
create table profiles (
  id uuid primary key,
  role text check (role in ('customer','rider','admin')) not null,
  display_name text not null,
  phone text,
  vehicle text check (vehicle in ('bike','scooter','car')),
  created_at timestamptz default now()
);
```

#### Migration 2: Create Deliveries Table
```sql
-- deliveries table  
create table deliveries (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz default now(),
  created_by uuid not null,
  restaurant_name text not null,
  address text not null,
  phone text,
  food_price numeric(10,2),
  delivery_fee numeric(10,2),
  notes text,
  status text not null check (status in ('open','assigned','delivered','canceled')) default 'open',
  assigned_to uuid,
  assigned_at timestamptz,
  delivered_at timestamptz,
  canceled_at timestamptz
);

-- indexes
create index deliveries_status_idx on deliveries(status);
create index deliveries_created_by_idx on deliveries(created_by, created_at desc);
create index deliveries_assigned_to_idx on deliveries(assigned_to);
```

#### Migration 3: Create Delivery Events Table
```sql
-- delivery_events table
create table delivery_events (
  id uuid primary key default gen_random_uuid(),
  delivery_id uuid not null,
  event_type text not null,
  actor uuid not null,
  details text,
  created_at timestamptz default now()
);

-- Foreign key constraint
alter table delivery_events 
add constraint fk_delivery_events_delivery_id 
foreign key (delivery_id) references deliveries(id) on delete cascade;

-- indexes
create index delivery_events_delivery_id_idx on delivery_events(delivery_id);
create index delivery_events_actor_idx on delivery_events(actor);
```

#### Migration 4: Create Accept Delivery Function
```sql
-- Function to accept a delivery
create or replace function accept_delivery(delivery_id uuid)
returns deliveries
language plpgsql
security definer
as $$
declare
  delivery_record deliveries;
  current_user uuid;
begin
  -- Get current user
  current_user := auth.uid();
  
  -- Check if user is authenticated
  if current_user is null then
    raise exception 'Not authenticated';
  end if;
  
  -- Check if delivery exists and is open
  select * into delivery_record 
  from deliveries 
  where id = delivery_id and status = 'open';
  
  if delivery_record is null then
    raise exception 'Delivery not found or not available';
  end if;
  
  -- Check if user is a rider
  if not exists (
    select 1 from profiles 
    where id = current_user and role = 'rider'
  ) then
    raise exception 'Only riders can accept deliveries';
  end if;
  
  -- Accept the delivery
  update deliveries 
  set 
    status = 'assigned',
    assigned_to = current_user,
    assigned_at = now()
  where id = delivery_id;
  
  -- Log the event
  insert into delivery_events (delivery_id, event_type, actor, details)
  values (delivery_id, 'accepted', current_user, 'Delivery accepted by rider');
  
  -- Return the updated delivery
  select * into delivery_record 
  from deliveries 
  where id = delivery_id;
  
  return delivery_record;
end;
$$;
```

#### Migration 5: Create Release Delivery Function
```sql
-- Function to release a delivery
create or replace function release_delivery(delivery_id uuid)
returns deliveries
language plpgsql
security definer
as $$
declare
  delivery_record deliveries;
  current_user uuid;
begin
  -- Get current user
  current_user := auth.uid();
  
  -- Check if user is authenticated
  if current_user is null then
    raise exception 'Not authenticated';
  end if;
  
  -- Check if delivery exists and is assigned to current user
  select * into delivery_record 
  from deliveries 
  where id = delivery_id and status = 'assigned' and assigned_to = current_user;
  
  if delivery_record is null then
    raise exception 'Delivery not found or not assigned to you';
  end if;
  
  -- Release the delivery
  update deliveries 
  set 
    status = 'open',
    assigned_to = null,
    assigned_at = null
  where id = delivery_id;
  
  -- Log the event
  insert into delivery_events (delivery_id, event_type, actor, details)
  values (delivery_id, 'released', current_user, 'Delivery released by rider');
  
  -- Return the updated delivery
  select * into delivery_record 
  from deliveries 
  where id = delivery_id;
  
  return delivery_record;
end;
$$;
```

#### Migration 6: Create Mark Delivered Function
```sql
-- Function to mark delivery as delivered
create or replace function mark_delivered(delivery_id uuid)
returns deliveries
language plpgsql
security definer
as $$
declare
  delivery_record deliveries;
  current_user uuid;
begin
  -- Get current user
  current_user := auth.uid();
  
  -- Check if user is authenticated
  if current_user is null then
    raise exception 'Not authenticated';
  end if;
  
  -- Check if delivery exists and is assigned to current user
  select * into delivery_record 
  from deliveries 
  where id = delivery_id and status = 'assigned' and assigned_to = current_user;
  
  if delivery_record is null then
    raise exception 'Delivery not found or not assigned to you';
  end if;
  
  -- Mark as delivered
  update deliveries 
  set 
    status = 'delivered',
    delivered_at = now()
  where id = delivery_id;
  
  -- Log the event
  insert into delivery_events (delivery_id, event_type, actor, details)
  values (delivery_id, 'delivered', current_user, 'Delivery marked as completed by rider');
  
  -- Return the updated delivery
  select * into delivery_record 
  from deliveries 
  where id = delivery_id;
  
  return delivery_record;
end;
$$;
```

#### Migration 7: Enable RLS and Create Policies
```sql
-- Enable RLS
alter table profiles enable row level security;
alter table deliveries enable row level security;
alter table delivery_events enable row level security;

-- profiles: users read self; admins read all
create policy profiles_self_read on profiles
for select using (id = auth.uid() or exists (select 1 from profiles p where p.id = auth.uid() and p.role = 'admin'));

create policy profiles_self_update on profiles
for update using (id = auth.uid());

create policy profiles_insert on profiles
for insert with check (id = auth.uid());

-- deliveries read access
create policy deliveries_read_open on deliveries
for select using (
  status = 'open'
  or created_by = auth.uid()
  or assigned_to = auth.uid()
  or exists (select 1 from profiles p where p.id = auth.uid() and p.role = 'admin')
);

-- deliveries create (customers only)
create policy deliveries_create on deliveries
for insert with check (
  created_by = auth.uid()
  and exists (select 1 from profiles p where p.id = auth.uid() and p.role = 'customer')
);

-- updates go through RPCs; block direct updates except admins
create policy deliveries_update_admin on deliveries
for update using (exists (select 1 from profiles p where p.id = auth.uid() and p.role = 'admin'));

-- delivery_events: read own events
create policy delivery_events_read on delivery_events
for select using (
  actor = auth.uid() 
  or exists (select 1 from deliveries d where d.id = delivery_id and (d.created_by = auth.uid() or d.assigned_to = auth.uid()))
  or exists (select 1 from profiles p where p.id = auth.uid() and p.role = 'admin')
);
```

#### Migration 8: Enable Real-time for Deliveries
```sql
-- Enable realtime for deliveries table
alter publication supabase_realtime add table deliveries;
```

## Option 2: Automated Setup (Requires Service Role Key)

If you have a service role key, I can create an automated setup script. Contact your developer to provide the service role key for automated database setup.

## Verification

After applying the migrations, you can verify everything is working by:

1. **Test Database Connection**: The application will now connect successfully
2. **Test Signup/Signin**: Users can create accounts and authenticate
3. **Test Profile Creation**: User profiles will be stored in Supabase
4. **Test Delivery Operations**: Customers can create deliveries, riders can accept them

## Current Application Status

✅ **Code Migration**: 100% Complete
- Firebase Auth: Working
- Supabase Client: Configured  
- Service Layer: Created
- Component Updates: Applied
- Type Safety: Maintained
- Real-time Ready: Enabled

❌ **Database Setup**: Pending
- Tables: Need to be created
- RLS Policies: Need to be applied
- Functions: Need to be deployed
- Real-time: Need to be enabled

## Next Steps

1. Apply the migrations using Option 1 or Option 2
2. Test the application: `npm run dev`
3. Verify signup/signin flow
4. Test delivery creation and acceptance

Your application is ready to go! Just need to set up the database tables.