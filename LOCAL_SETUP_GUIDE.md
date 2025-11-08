# 🚀 FastDrop App - Local Setup Guide

## 📋 Prerequisites

Before running the app locally, make sure you have these installed:

1. **Node.js** (version 18 or higher)
   - Download from: https://nodejs.org/
   - Verify installation: `node --version`

2. **pnpm** (faster package manager)
   - Install: `npm install -g pnpm`
   - Verify: `pnpm --version`

## 📁 Getting the Code

The FastDrop app is located at: `/workspace/fastdrop_app/fastdrop/`

**To run on your local machine:**

### Option 1: Copy the Files
1. Copy the entire `fastdrop_app/fastdrop` folder to your local machine
2. Navigate to the folder: `cd fastdrop`
3. Install dependencies: `pnpm install`
4. Start the app: `pnpm dev`

### Option 2: Download from Cloud
1. Use the file download/export functionality to get all the source files
2. Save them to a local folder
3. Follow the same steps as Option 1

## ⚙️ Environment Setup

The `.env` file should already be configured with:
- Supabase URL and API key
- Firebase configuration
- All necessary environment variables

**Important**: If the `.env` file is missing, use the template in `.env.example` and add your own Supabase and Firebase credentials.

## 🏃‍♂️ Running the App

```bash
# 1. Navigate to the app directory
cd fastdrop

# 2. Install dependencies (first time only)
pnpm install

# 3. Start the development server
pnpm dev
```

The app will be available at: **http://localhost:5173**

## 🔧 Troubleshooting

### Port Already in Use
If port 5173 is busy, Vite will automatically use the next available port (5174, 5175, etc.)

### Dependencies Issues
```bash
# Clear node_modules and reinstall
rm -rf node_modules
rm pnpm-lock.yaml
pnpm install
```

### Environment Variables
Check that the `.env` file contains:
```
VITE_SUPABASE_URL=your_supabase_url
VITE_SUPABASE_ANON_KEY=your_supabase_anon_key
VITE_FIREBASE_API_KEY=your_firebase_api_key
VITE_FIREBASE_PROJECT_ID=your_firebase_project_id
VITE_FIREBASE_AUTH_DOMAIN=your_firebase_auth_domain
```

## 📱 Testing the App

Once running locally:
1. Open http://localhost:5173
2. Try registering a new account
3. Test the delivery workflow
4. Check the browser console for any errors

## 🎯 Expected Features
- ✅ User registration and login
- ✅ Customer role: Create delivery orders
- ✅ Rider role: View and complete deliveries  
- ✅ Admin role: Manage all deliveries
- ✅ Real-time updates
- ✅ Responsive design

## 🆘 Need Help?

If you encounter any issues:
1. Check the browser console for error messages
2. Verify all environment variables are set correctly
3. Ensure Node.js and pnpm are properly installed
4. Check that Supabase and Firebase credentials are valid

---

**Ready to go!** 🎉