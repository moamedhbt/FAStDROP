-- COMPLETE RPC FUNCTIONS: Drop existing and create new ones

-- Step 1: Drop existing functions (they have wrong return types)
DROP FUNCTION IF EXISTS accept_delivery(uuid);
DROP FUNCTION IF EXISTS release_delivery(uuid);  
DROP FUNCTION IF EXISTS mark_delivered(uuid);

-- Step 2: Create new functions with correct return types

-- Function to accept a delivery
CREATE OR REPLACE FUNCTION accept_delivery(delivery_id uuid)
RETURNS TABLE (
  id uuid,
  created_at timestamptz,
  created_by uuid,
  restaurant_name text,
  address text,
  phone text,
  food_price numeric,
  delivery_fee numeric,
  notes text,
  status text,
  assigned_to uuid,
  assigned_at timestamptz,
  delivered_at timestamptz,
  canceled_at timestamptz
)
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  delivery_record RECORD;
  current_user uuid;
BEGIN
  -- Get current user
  current_user := auth.uid();
  
  -- Check if user is authenticated
  IF current_user IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;
  
  -- Check if delivery exists and is open
  SELECT * INTO delivery_record 
  FROM deliveries 
  WHERE id = delivery_id AND status = 'open';
  
  IF delivery_record IS NULL THEN
    RAISE EXCEPTION 'Delivery not found or not available';
  END IF;
  
  -- Check if user is a rider
  IF NOT EXISTS (
    SELECT 1 FROM profiles 
    WHERE id = current_user AND role = 'rider'
  ) THEN
    RAISE EXCEPTION 'Only riders can accept deliveries';
  END IF;
  
  -- Accept the delivery
  UPDATE deliveries 
  SET 
    status = 'assigned',
    assigned_to = current_user,
    assigned_at = now()
  WHERE id = delivery_id;
  
  -- Log the event
  INSERT INTO delivery_events (delivery_id, event_type, actor, details)
  VALUES (delivery_id, 'accepted', current_user, 'Delivery accepted by rider');
  
  -- Return the updated delivery
  RETURN QUERY
  SELECT d.id, d.created_at, d.created_by, d.restaurant_name, d.address, d.phone, 
         d.food_price, d.delivery_fee, d.notes, d.status, d.assigned_to, 
         d.assigned_at, d.delivered_at, d.canceled_at
  FROM deliveries d
  WHERE d.id = delivery_id;
  
END;
$$;

-- Function to release a delivery
CREATE OR REPLACE FUNCTION release_delivery(delivery_id uuid)
RETURNS TABLE (
  id uuid,
  created_at timestamptz,
  created_by uuid,
  restaurant_name text,
  address text,
  phone text,
  food_price numeric,
  delivery_fee numeric,
  notes text,
  status text,
  assigned_to uuid,
  assigned_at timestamptz,
  delivered_at timestamptz,
  canceled_at timestamptz
)
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  delivery_record RECORD;
  current_user uuid;
BEGIN
  -- Get current user
  current_user := auth.uid();
  
  -- Check if user is authenticated
  IF current_user IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;
  
  -- Check if delivery exists and is assigned to current user
  SELECT * INTO delivery_record 
  FROM deliveries 
  WHERE id = delivery_id AND status = 'assigned' AND assigned_to = current_user;
  
  IF delivery_record IS NULL THEN
    RAISE EXCEPTION 'Delivery not found or not assigned to you';
  END IF;
  
  -- Release the delivery
  UPDATE deliveries 
  SET 
    status = 'open',
    assigned_to = NULL,
    assigned_at = NULL
  WHERE id = delivery_id;
  
  -- Log the event
  INSERT INTO delivery_events (delivery_id, event_type, actor, details)
  VALUES (delivery_id, 'released', current_user, 'Delivery released by rider');
  
  -- Return the updated delivery
  RETURN QUERY
  SELECT d.id, d.created_at, d.created_by, d.restaurant_name, d.address, d.phone, 
         d.food_price, d.delivery_fee, d.notes, d.status, d.assigned_to, 
         d.assigned_at, d.delivered_at, d.canceled_at
  FROM deliveries d
  WHERE d.id = delivery_id;
  
END;
$$;

-- Function to mark delivery as delivered
CREATE OR REPLACE FUNCTION mark_delivered(delivery_id uuid)
RETURNS TABLE (
  id uuid,
  created_at timestamptz,
  created_by uuid,
  restaurant_name text,
  address text,
  phone text,
  food_price numeric,
  delivery_fee numeric,
  notes text,
  status text,
  assigned_to uuid,
  assigned_at timestamptz,
  delivered_at timestamptz,
  canceled_at timestamptz
)
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  delivery_record RECORD;
  current_user uuid;
BEGIN
  -- Get current user
  current_user := auth.uid();
  
  -- Check if user is authenticated
  IF current_user IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;
  
  -- Check if delivery exists and is assigned to current user
  SELECT * INTO delivery_record 
  FROM deliveries 
  WHERE id = delivery_id AND status = 'assigned' AND assigned_to = current_user;
  
  IF delivery_record IS NULL THEN
    RAISE EXCEPTION 'Delivery not found or not assigned to you';
  END IF;
  
  -- Mark as delivered
  UPDATE deliveries 
  SET 
    status = 'delivered',
    delivered_at = now()
  WHERE id = delivery_id;
  
  -- Log the event
  INSERT INTO delivery_events (delivery_id, event_type, actor, details)
  VALUES (delivery_id, 'delivered', current_user, 'Delivery marked as completed by rider');
  
  -- Return the updated delivery
  RETURN QUERY
  SELECT d.id, d.created_at, d.created_by, d.restaurant_name, d.address, d.phone, 
         d.food_price, d.delivery_fee, d.notes, d.status, d.assigned_to, 
         d.assigned_at, d.delivered_at, d.canceled_at
  FROM deliveries d
  WHERE d.id = delivery_id;
  
END;
$$;

-- Test the functions
-- SELECT * FROM accept_delivery('00000000-0000-0000-0000-000000000000');
-- SELECT * FROM release_delivery('00000000-0000-0000-0000-000000000000');
-- SELECT * FROM mark_delivered('00000000-0000-0000-0000-000000000000');