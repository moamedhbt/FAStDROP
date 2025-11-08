#!/bin/bash

echo "🧪 Testing SIMPLE RPC Functions..."
echo ""

# Test 1: Simple test - check if functions exist
echo "1️⃣ Testing function existence..."
curl -s -X POST 'https://lophnabihtnzyashupmz.supabase.co/rest/v1/rpc/accept_delivery' \
  -H "apikey: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImxvcGhuYWJpaHRuenlhc2h1cG16Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjIzNzY5ODYsImV4cCI6MjA3Nzk1Mjk4Nn0.7-Go1pF0wpvU7MbYmM2qdYQO4zOC1hDh_kHXqRcj1k4" \
  -H "Content-Type: application/json" \
  -d '{"delivery_id": "00000000-0000-0000-0000-000000000000"}' \
  -w "\nStatus: %{http_code}\n" | head -10

echo ""
echo "2️⃣ Testing release function..."
curl -s -X POST 'https://lophnabihtnzyashupmz.supabase.co/rest/v1/rpc/release_delivery' \
  -H "apikey: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImxvcGhuYWJpaHRuenlhc2h1cG16Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjIzNzY5ODYsImV4cCI6MjA3Nzk1Mjk4Nn0.7-Go1pF0wpvU7MbYmM2qdYQO4zOC1hDh_kHXqRcj1k4" \
  -H "Content-Type: application/json" \
  -d '{"delivery_id": "00000000-0000-0000-0000-000000000000"}' \
  -w "\nStatus: %{http_code}\n" | head -10

echo ""
echo "3️⃣ Testing mark delivered function..."
curl -s -X POST 'https://lophnabihtnzyashupmz.supabase.co/rest/v1/rpc/mark_delivered' \
  -H "apikey: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImxvcGhuYWJpaHRuenlhc2h1cG16Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjIzNzY5ODYsImV4cCI6MjA3Nzk1Mjk4Nn0.7-Go1pF0wpvU7MbYmM2qdYQO4zOC1hDh_kHXqRcj1k4" \
  -H "Content-Type: application/json" \
  -d '{"delivery_id": "00000000-0000-0000-0000-000000000000"}' \
  -w "\nStatus: %{http_code}\n" | head -10

echo ""
echo "✅ Test complete!"