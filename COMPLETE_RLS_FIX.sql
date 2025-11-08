-- COMPREHENSIVE FIX: Drop ALL problematic policies and recreate from scratch

-- Step 1: Drop ALL existing policies that might be causing recursion
DROP POLICY IF EXISTS "profiles_self_read" ON profiles;
DROP POLICY IF EXISTS "profiles_self_update" ON profiles;
DROP POLICY IF EXISTS "profiles_insert" ON profiles;
DROP POLICY IF EXISTS "profiles_self_read" ON profiles;
DROP POLICY IF EXISTS "deliveries_read_open" ON deliveries;
DROP POLICY IF EXISTS "deliveries_create" ON deliveries;
DROP POLICY IF EXISTS "deliveries_update_admin" ON deliveries;
DROP POLICY IF EXISTS "delivery_events_read" ON delivery_events;

-- Step 2: Disable RLS temporarily to break the cycle
ALTER TABLE profiles DISABLE ROW LEVEL SECURITY;
ALTER TABLE deliveries DISABLE ROW LEVEL SECURITY;
ALTER TABLE delivery_events DISABLE ROW LEVEL SECURITY;

-- Step 3: Re-enable RLS
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE deliveries ENABLE ROW LEVEL SECURITY;
ALTER TABLE delivery_events ENABLE ROW LEVEL SECURITY;

-- Step 4: Create SIMPLE, non-recursive policies
-- Profiles: Allow authenticated users to read/write their own profile
CREATE POLICY "profiles_own_access" ON profiles
  FOR ALL USING (id = auth.uid());

-- Deliveries: Allow read access for everyone (simplified for testing)
CREATE POLICY "deliveries_read_all" ON deliveries
  FOR SELECT USING (true);

-- Deliveries: Allow insert by authenticated users
CREATE POLICY "deliveries_create_auth" ON deliveries
  FOR INSERT WITH CHECK (auth.uid() IS NOT NULL AND created_by = auth.uid());

-- Deliveries: Allow updates only through RPC (direct updates disabled)
CREATE POLICY "deliveries_no_direct_update" ON deliveries
  FOR UPDATE USING (false);

-- Delivery events: Allow read access for everyone
CREATE POLICY "delivery_events_read_all" ON delivery_events
  FOR SELECT USING (true);

-- Delivery events: Allow insert by authenticated users
CREATE POLICY "delivery_events_insert_auth" ON delivery_events
  FOR INSERT WITH CHECK (auth.uid() IS NOT NULL AND actor = auth.uid());

-- Test the fix with these commands in SQL Editor:
-- SELECT * FROM profiles LIMIT 1;
-- SELECT * FROM deliveries LIMIT 1;
-- SELECT * FROM delivery_events LIMIT 1;