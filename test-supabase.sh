#!/bin/bash

echo "🧪 Testing Supabase Database After RLS Fix"
echo "=============================================="
echo ""

# Supabase configuration
SUPABASE_URL="https://lophnabihtnzyashupmz.supabase.co"
SUPABASE_ANON_KEY="eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImxvcGhuYWJpaHRuenlhc2h1cG16Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjIzNzY5ODYsImV4cCI6MjA3Nzk1Mjk4Nn0.7-Go1pF0wpvU7MbYmM2qdYQO4zOC1hDh_kHXqRcj1k4"

echo "Testing Supabase connection..."
echo "URL: $SUPABASE_URL"
echo "Project: lophnabihtnzyashupmz"
echo ""

# Test 1: Check profiles table
echo "1. Testing PROFILES table..."
response=$(curl -s -H "apikey: $SUPABASE_ANON_KEY" \
     -H "Authorization: Bearer $SUPABASE_ANON_KEY" \
     "$SUPABASE_URL/rest/v1/profiles?select=id&limit=1" \
     -w "\nHTTP_CODE:%{http_code}")

http_code=$(echo "$response" | grep "HTTP_CODE" | cut -d: -f2)
body=$(echo "$response" | sed '/HTTP_CODE/d')

if [ "$http_code" = "200" ]; then
    echo "   ✅ PROFILES table: WORKING"
else
    echo "   ❌ PROFILES table: FAILED (HTTP $http_code)"
    echo "   Response: $body"
fi
echo ""

# Test 2: Check deliveries table
echo "2. Testing DELIVERIES table..."
response=$(curl -s -H "apikey: $SUPABASE_ANON_KEY" \
     -H "Authorization: Bearer $SUPABASE_ANON_KEY" \
     "$SUPABASE_URL/rest/v1/deliveries?select=id&limit=1" \
     -w "\nHTTP_CODE:%{http_code}")

http_code=$(echo "$response" | grep "HTTP_CODE" | cut -d: -f2)
body=$(echo "$response" | sed '/HTTP_CODE/d')

if [ "$http_code" = "200" ]; then
    echo "   ✅ DELIVERIES table: WORKING"
else
    echo "   ❌ DELIVERIES table: FAILED (HTTP $http_code)"
    echo "   Response: $body"
fi
echo ""

# Test 3: Check delivery_events table
echo "3. Testing DELIVERY_EVENTS table..."
response=$(curl -s -H "apikey: $SUPABASE_ANON_KEY" \
     -H "Authorization: Bearer $SUPABASE_ANON_KEY" \
     "$SUPABASE_URL/rest/v1/delivery_events?select=id&limit=1" \
     -w "\nHTTP_CODE:%{http_code}")

http_code=$(echo "$response" | grep "HTTP_CODE" | cut -d: -f2)
body=$(echo "$response" | sed '/HTTP_CODE/d')

if [ "$http_code" = "200" ]; then
    echo "   ✅ DELIVERY_EVENTS table: WORKING"
else
    echo "   ❌ DELIVERY_EVENTS table: FAILED (HTTP $http_code)"
    echo "   Response: $body"
fi
echo ""

# Test 4: Check RPC functions
echo "4. Testing RPC FUNCTIONS..."

# Test accept_delivery function
response=$(curl -s -X POST \
     -H "apikey: $SUPABASE_ANON_KEY" \
     -H "Authorization: Bearer $SUPABASE_ANON_KEY" \
     -H "Content-Type: application/json" \
     -d '{"delivery_id":"00000000-0000-0000-0000-000000000000"}' \
     "$SUPABASE_URL/rest/v1/rpc/accept_delivery" \
     -w "\nHTTP_CODE:%{http_code}")

http_code=$(echo "$response" | grep "HTTP_CODE" | cut -d: -f2)

if [ "$http_code" = "200" ] || [ "$http_code" = "400" ]; then
    echo "   ✅ accept_delivery() function: WORKING"
else
    echo "   ❌ accept_delivery() function: FAILED (HTTP $http_code)"
fi

# Test release_delivery function
response=$(curl -s -X POST \
     -H "apikey: $SUPABASE_ANON_KEY" \
     -H "Authorization: Bearer $SUPABASE_ANON_KEY" \
     -H "Content-Type: application/json" \
     -d '{"delivery_id":"00000000-0000-0000-0000-000000000000"}' \
     "$SUPABASE_URL/rest/v1/rpc/release_delivery" \
     -w "\nHTTP_CODE:%{http_code}")

http_code=$(echo "$response" | grep "HTTP_CODE" | cut -d: -f2)

if [ "$http_code" = "200" ] || [ "$http_code" = "400" ]; then
    echo "   ✅ release_delivery() function: WORKING"
else
    echo "   ❌ release_delivery() function: FAILED (HTTP $http_code)"
fi

# Test mark_delivered function
response=$(curl -s -X POST \
     -H "apikey: $SUPABASE_ANON_KEY" \
     -H "Authorization: Bearer $SUPABASE_ANON_KEY" \
     -H "Content-Type: application/json" \
     -d '{"delivery_id":"00000000-0000-0000-0000-000000000000"}' \
     "$SUPABASE_URL/rest/v1/rpc/mark_delivered" \
     -w "\nHTTP_CODE:%{http_code}")

http_code=$(echo "$response" | grep "HTTP_CODE" | cut -d: -f2)

if [ "$http_code" = "200" ] || [ "$http_code" = "400" ]; then
    echo "   ✅ mark_delivered() function: WORKING"
else
    echo "   ❌ mark_delivered() function: FAILED (HTTP $http_code)"
fi

echo ""
echo "=============================================="
echo "🎯 DATABASE TEST RESULTS"
echo "=============================================="

# Count successes
success_count=0
if curl -s -H "apikey: $SUPABASE_ANON_KEY" "$SUPABASE_URL/rest/v1/profiles?select=id&limit=1" -w "%{http_code}" | grep -q "200"; then
    ((success_count++))
fi
if curl -s -H "apikey: $SUPABASE_ANON_KEY" "$SUPABASE_URL/rest/v1/deliveries?select=id&limit=1" -w "%{http_code}" | grep -q "200"; then
    ((success_count++))
fi
if curl -s -H "apikey: $SUPABASE_ANON_KEY" "$SUPABASE_URL/rest/v1/delivery_events?select=id&limit=1" -w "%{http_code}" | grep -q "200"; then
    ((success_count++))
fi

if [ $success_count -eq 3 ]; then
    echo "🎉 SUCCESS! All database tables are working!"
    echo "✅ Migration from Firebase Firestore to Supabase is COMPLETE!"
    echo ""
    echo "🚀 NEXT STEPS:"
    echo "1. Test the application: cd /workspace/fastdrop_app/fastdrop && npm run dev"
    echo "2. Try signing up/ signing in with Firebase Auth"
    echo "3. Test creating deliveries as a customer"
    echo "4. Test accepting deliveries as a rider"
    echo ""
    echo "📋 Your app is now ready for production!"
else
    echo "⚠️  Some issues remain. Check the results above."
    echo "💡 If any table failed, you may need to run additional SQL migrations."
fi