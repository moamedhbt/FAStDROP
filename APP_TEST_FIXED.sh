#!/bin/bash

echo "🧪 FastDrop App - React Import Fix Test"
echo "========================================"

# Check if dev server is running
if curl -s http://localhost:5173 > /dev/null; then
    echo "✅ Dev server is running on http://localhost:5173"
else
    echo "❌ Dev server is not running. Please run 'pnpm dev' first"
    exit 1
fi

# Test 1: Check if page loads
echo ""
echo "Test 1: Checking page load..."
response=$(curl -s http://localhost:5173)
if echo "$response" | grep -q "FastDrop"; then
    echo "✅ Page loads successfully with FastDrop title"
else
    echo "❌ Page load failed"
fi

# Test 2: Check for React errors in console
echo ""
echo "Test 2: Checking browser console for React errors..."
echo "Please check your browser console manually:"
echo "- Open http://localhost:5173"
echo "- Open Developer Tools (F12)"
echo "- Look for any red error messages"
echo ""

# Test 3: Check if auth components are working
echo "Test 3: Expected behavior after fix:"
echo "✅ Should see FastDrop logo and welcome message"
echo "✅ Should see 'Continue with Phone' and 'Continue with Email' buttons"
echo "✅ Clicking buttons should show form inputs"
echo "✅ No 'Cannot read properties of null' errors"
echo ""

echo "Test 4: Demo testing instructions:"
echo "📱 Phone demo: Enter phone number containing '555' (e.g., +15551234567)"
echo "📧 Email demo: Enter email containing 'test' or 'demo' (e.g., test@example.com)"
echo "🔢 OTP demo: Use code '123456' or '000000'"
echo ""

echo "🎯 If all tests pass, your FastDrop app is working correctly!"
echo "💡 You can now test user registration and authentication flow."