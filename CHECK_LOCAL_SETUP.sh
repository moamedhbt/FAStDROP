#!/bin/bash

echo "🧪 FASTDROP LOCAL SETUP CHECK"
echo "=============================="
echo ""

# Check Node.js
echo "1️⃣ Checking Node.js..."
if command -v node &> /dev/null; then
    NODE_VERSION=$(node --version)
    echo "   ✅ Node.js: $NODE_VERSION"
else
    echo "   ❌ Node.js: NOT INSTALLED"
    echo "   📥 Download from: https://nodejs.org/"
fi

# Check npm
echo ""
echo "2️⃣ Checking npm..."
if command -v npm &> /dev/null; then
    NPM_VERSION=$(npm --version)
    echo "   ✅ npm: $NPM_VERSION"
else
    echo "   ❌ npm: NOT INSTALLED"
fi

# Check pnpm
echo ""
echo "3️⃣ Checking pnpm..."
if command -v pnpm &> /dev/null; then
    PNPM_VERSION=$(pnpm --version)
    echo "   ✅ pnpm: $PNPM_VERSION"
else
    echo "   ❌ pnpm: NOT INSTALLED"
    echo "   📥 Install with: npm install -g pnpm"
fi

# Check if we're in the right directory
echo ""
echo "4️⃣ Checking project directory..."
if [ -f "package.json" ]; then
    echo "   ✅ package.json: FOUND"
    if [ -f ".env" ]; then
        echo "   ✅ .env file: FOUND"
    else
        echo "   ❌ .env file: MISSING"
        echo "   📋 Create .env file with Supabase credentials"
    fi
else
    echo "   ❌ package.json: NOT FOUND"
    echo "   📁 Make sure you're in the project directory"
fi

echo ""
echo "=============================="
echo "📋 NEXT STEPS"
echo "=============================="
echo ""
echo "If all checks pass:"
echo "  1. Run: pnpm install"
echo "  2. Run: pnpm dev"
echo "  3. Open: http://localhost:5173"
echo ""
echo "If any checks fail:"
echo "  - Install missing requirements"
echo "  - Navigate to correct project directory"
echo "  - Create missing .env file"
echo ""
echo "✅ Ready to test FastDrop!"