#!/bin/bash

echo "🔍 Checking RPC Functions in Database..."

# Check if functions exist in the database
curl -s -X GET 'https://lophnabihtnzyashupmz.supabase.co/rest/v1/' \
  -H "apikey: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImxvcGhuYWJpaHRuenlhc2h1cG16Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjIzNzY5ODYsImV4cCI6MjA3Nzk1Mjk4Nn0.7-Go1pF0wpvU7MbYmM2qdYQO4zOC1hDh_kHXqRcj1k4" \
  -H "Content-Type: application/json" | head -20

echo ""
echo "🧪 Testing a simple RPC call to see schema cache..."

# Try calling with a different parameter name
curl -s -X POST 'https://lophnabihtnzyashupmz.supabase.co/rest/v1/rpc/accept_delivery' \
  -H "apikey: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImxvcGhuYWJpaHRuenlhc2h1cG16Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjIzNzY5ODYsImV4cCI6MjA3Nzk1Mjk4Nn0.7-Go1pF0wpvU7MbYmM2qdYQO4zOC1hDh_kHXqRcj1k4" \
  -H "Content-Type: application/json" \
  -d '{"p_delivery": "00000000-0000-0000-0000-000000000000"}' \
  -w "\nStatus: %{http_code}\n" | head -10

echo ""
echo "✅ Check complete!"