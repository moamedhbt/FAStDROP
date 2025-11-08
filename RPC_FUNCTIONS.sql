-- RPC Functions for Supabase (if they don't exist)

-- Function to accept a delivery
CREATE OR REPLACE FUNCTION accept_delivery(delivery_id uuid)
RETURNS deliveries
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  delivery_record deliveries;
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
  SELECT * INTO delivery_record 
  FROM deliveries 
  WHERE id = delivery_id;
  
  RETURN delivery_record;
END;
$$;

-- Function to release a delivery
CREATE OR REPLACE FUNCTION release_delivery(delivery_id uuid)
RETURNS deliveries
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  delivery_record deliveries;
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
  SELECT * INTO delivery_record 
  FROM deliveries 
  WHERE id = delivery_id;
  
  RETURN delivery_record;
END;
$$;

-- Function to mark delivery as delivered
CREATE OR REPLACE FUNCTION mark_delivered(delivery_id uuid)
RETURNS deliveries
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  delivery_record deliveries;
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
  SELECT * INTO delivery_record 
  FROM deliveries 
  WHERE id = delivery_id;
  
  RETURN delivery_record;
END;
$$;