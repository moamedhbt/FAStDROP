#!/bin/bash
echo "🧪 Final Database Verification Test"
echo "===================================="
echo ""

SUPABASE_URL="https://lophnabihtnzyashupmz.supabase.co"
SUPABASE_ANON_KEY="eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImxvcGhuYWJpaHRuenlhc2h1cG16Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjIzNzY5ODYsImV4cCI6MjA3Nzk1Mjk4Nn0.7-Go1pF0wpvU7MbYmM2qdYQO4zOC1hDh_kHXqRcj1k4"

echo "Testing database tables..."
echo ""

# Test profiles table
response=$(curl -s -H "apikey: $SUPABASE_ANON_KEY" "$SUPABASE_URL/rest/v1/profiles?select=id&limit=1" -w "%{http_code}")
if echo "$response" | grep -q "200"; then
    echo "✅ PROFILES table: WORKING"
else
    echo "❌ PROFILES table: Still has issues"
fi

# Test deliveries table
response=$(curl -s -H "apikey: $SUPABASE_ANON_KEY" "$SUPABASE_URL/rest/v1/deliveries?select=id&limit=1" -w "%{http_code}")
if echo "$response" | grep -q "200"; then
    echo "✅ DELIVERIES table: WORKING"
else
    echo "❌ DELIVERIES table: Still has issues"
fi

# Test RPC functions
echo ""
echo "Testing RPC functions..."
for func in accept_delivery release_delivery mark_delivered; do
    response=$(curl -s -X POST -H "apikey: $SUPABASE_ANON_KEY" -H "Content-Type: application/json" -d '{"delivery_id":"00000000-0000-0000-0000-000000000000"}' "$SUPABASE_URL/rest/v1/rpc/$func" -w "%{http_code}")
    if echo "$response" | grep -q "404"; then
        echo "❌ $func() function: NOT FOUND"
    else
        echo "✅ $func() function: EXISTS"
    fi
done

echo ""
echo "===================================="
echo "🎯 If all show ✅ then your app is ready!"
echo "🚀 Run: cd /workspace/fastdrop_app/fastdrop && npm run dev"
echo "===================================="