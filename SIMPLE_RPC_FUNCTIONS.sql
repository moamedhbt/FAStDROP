-- SIMPLIFIED RPC FUNCTIONS - Test version first

-- Drop existing functions
DROP FUNCTION IF EXISTS accept_delivery(uuid);
DROP FUNCTION IF EXISTS release_delivery(uuid);  
DROP FUNCTION IF EXISTS mark_delivered(uuid);

-- Simple accept function
CREATE OR REPLACE FUNCTION accept_delivery(delivery_id uuid)
RETURNS TABLE (
  id uuid,
  status text,
  assigned_to uuid
)
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  delivery_record RECORD;
  current_user uuid;
BEGIN
  -- Get current user (using request.jwt.claims which is available in Supabase)
  current_user := (current_setting('request.jwt.claims', true)::json->>'sub')::uuid;
  
  -- Check if user is authenticated
  IF current_user IS NULL OR current_user = '00000000-0000-0000-0000-000000000000'::uuid THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;
  
  -- Check if delivery exists and is open
  SELECT * INTO delivery_record 
  FROM deliveries 
  WHERE id = delivery_id AND status = 'open';
  
  IF delivery_record IS NULL THEN
    RAISE EXCEPTION 'Delivery not found or not available';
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
  SELECT d.id, d.status, d.assigned_to
  FROM deliveries d
  WHERE d.id = delivery_id;
  
END;
$$;

-- Simple release function
CREATE OR REPLACE FUNCTION release_delivery(delivery_id uuid)
RETURNS TABLE (
  id uuid,
  status text,
  assigned_to uuid
)
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  delivery_record RECORD;
  current_user uuid;
BEGIN
  -- Get current user
  current_user := (current_setting('request.jwt.claims', true)::json->>'sub')::uuid;
  
  -- Check if user is authenticated
  IF current_user IS NULL OR current_user = '00000000-0000-0000-0000-000000000000'::uuid THEN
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
  SELECT d.id, d.status, d.assigned_to
  FROM deliveries d
  WHERE d.id = delivery_id;
  
END;
$$;

-- Simple mark delivered function
CREATE OR REPLACE FUNCTION mark_delivered(delivery_id uuid)
RETURNS TABLE (
  id uuid,
  status text,
  delivered_at timestamptz
)
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  delivery_record RECORD;
  current_user uuid;
BEGIN
  -- Get current user
  current_user := (current_setting('request.jwt.claims', true)::json->>'sub')::uuid;
  
  -- Check if user is authenticated
  IF current_user IS NULL OR current_user = '00000000-0000-0000-0000-000000000000'::uuid THEN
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
  SELECT d.id, d.status, d.delivered_at
  FROM deliveries d
  WHERE d.id = delivery_id;
  
END;
$$;