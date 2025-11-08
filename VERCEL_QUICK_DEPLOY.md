# FastDrop Vercel Deployment - Quick Checklist

## Pre-Deployment (Local)
- [ ] **Fix main.tsx**: Change AuthProvider import to `AuthContext.tsx`
- [ ] **Fix FirebaseApp.tsx**: Change useAuth import to `AuthContext.tsx`  
- [ ] **Fix 7 auth components**: Add `React` to all `useState` imports
- [ ] **Test locally**: Run `pnpm dev` and verify no console errors
- [ ] **Build test**: Run `npm run build` to ensure production build works

## Environment Variables (Vercel Dashboard)
```
VITE_SUPABASE_URL=https://lophnabihtnzyashupmz.supabase.co
VITE_SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImxvcGhuYWJpHRuenlhc2h1cG16Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjIzNzY5ODYsImV4cCI6MjA3Nzk1Mjk4Nn0.7-Go1pF0wpvU7MbYmM2qdYQO4zOC1hDh_kHXqRcj1k4
```

## Deploy (3 Options)

### Option 1: GitHub + Vercel
1. Push to GitHub
2. Connect repo in Vercel dashboard
3. Auto-deploy on push

### Option 2: Vercel CLI
```bash
npm i -g vercel
vercel login
vercel
```

### Option 3: Vercel Dashboard
1. New Project
2. Import from GitHub or upload
3. Framework: Vite
4. Build Command: `npm run build`
5. Output Directory: `dist`

## Post-Deployment Tests
- [ ] Homepage loads (FastDrop logo)
- [ ] Auth flow works (test@example.com or 555-phone)
- [ ] No console errors
- [ ] Supabase API calls succeed
- [ ] User registration works

## 🚀 Ready to Deploy!
Your app will be fully functional on Vercel with:
- Authentication system
- Database integration  
- RPC functions
- All features working

---
*Quick checklist: 2025-11-09*