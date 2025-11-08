# FastDrop Vercel Deployment Script

#!/bin/bash

echo "🚀 FastDrop Vercel Deployment"
echo "=============================="

# Check if Vercel CLI is installed
if ! command -v vercel &> /dev/null; then
    echo "📦 Installing Vercel CLI..."
    npm install -g vercel
fi

# Check if user is logged in
echo "🔐 Checking Vercel login..."
vercel whoami &> /dev/null
if [ $? -ne 0 ]; then
    echo "❌ Please login to Vercel first:"
    echo "   vercel login"
    exit 1
fi

echo "✅ Vercel CLI ready!"
echo ""
echo "🚀 Deploying to Vercel..."
vercel

echo ""
echo "🌍 After deployment:"
echo "1. Go to your Vercel dashboard"
echo "2. Select your FastDrop project"
echo "3. Go to Settings > Environment Variables"
echo "4. Add the following variables:"
echo ""
echo "VITE_SUPABASE_URL=https://lophnabihtnzyashupmz.supabase.co"
echo "VITE_SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImxvcGhuYWJpHRuenlhc2h1cG16Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjIzNzY5ODYsImV4cCI6MjA3Nzk1Mjk4Nn0.7-Go1pF0wpvU7MbYmM2qdYQO4zOC1hDh_kHXqRcj1k4"
echo ""
echo "5. Redeploy the project"
echo "6. Test your deployed app!"
echo ""
echo "🎉 Deployment complete!"