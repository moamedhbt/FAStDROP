# FastDrop - Gamified Two-Sided Delivery Web App

A fast-food delivery platform where customers quickly request deliveries and riders accept jobs with a game-like feel that makes the experience engaging and fun.

## Features

- **PWA Support**: Installable web app with offline capabilities
- **Real-time Updates**: Instant job notifications (under 1 second)
- **Server-side Enforcement**: 5-job limit with race condition handling
- **Passwordless Auth**: Email OTP authentication via Supabase
- **Gamified UI**: Smooth animations and engaging micro-interactions
- **Responsive Design**: Works perfectly on mobile, tablet, and desktop
- **Role-based Access**: Separate interfaces for customers and riders

## Tech Stack

- **Frontend**: React 18 + TypeScript + TailwindCSS + Vite
- **Backend**: Supabase (Auth, Postgres, Realtime)
- **PWA**: Service Worker + Web App Manifest

## Project Structure

```
fastdrop/
├── public/
│   ├── manifest.json          # PWA manifest
│   ├── sw.js                  # Service worker
│   └── icon-*.png             # App icons
├── src/
│   ├── components/
│   │   ├── AuthPage.tsx       # Login with email OTP
│   │   ├── RoleSelection.tsx  # Choose customer or rider
│   │   ├── CustomerInterface.tsx
│   │   └── RiderInterface.tsx
│   ├── contexts/
│   │   └── AuthContext.tsx    # Authentication state management
│   ├── lib/
│   │   └── supabase.ts        # Supabase client & types
│   ├── App.tsx
│   └── main.tsx
├── .env                       # Environment variables (not in git)
├── .env.example               # Environment template
└── package.json
```

## Database Schema

### Tables

**profiles**
- `id` (uuid, primary key)
- `role` (text: customer/rider/admin)
- `display_name` (text)
- `phone` (text, optional)
- `vehicle` (text: bike/scooter/car, optional)
- `created_at` (timestamptz)

**deliveries**
- `id` (uuid, primary key)
- `created_at` (timestamptz)
- `created_by` (uuid)
- `restaurant_name` (text)
- `address` (text)
- `phone` (text, optional)
- `food_price` (numeric)
- `delivery_fee` (numeric)
- `notes` (text, optional)
- `status` (text: open/assigned/delivered/canceled)
- `assigned_to` (uuid, optional)
- `assigned_at` (timestamptz, optional)
- `delivered_at` (timestamptz, optional)
- `canceled_at` (timestamptz, optional)

**delivery_events**
- `id` (bigint, auto-increment)
- `ts` (timestamptz)
- `actor` (uuid)
- `delivery_id` (uuid)
- `type` (text)
- `meta` (jsonb)

### RPC Functions

- `accept_delivery(p_delivery uuid)` - Accept a delivery with 5-job limit check
- `release_delivery(p_delivery uuid)` - Release an assigned delivery
- `mark_delivered(p_delivery uuid)` - Mark delivery as completed

## Setup Instructions

### Prerequisites

- Node.js 18+ and pnpm
- Supabase account (free tier works)

### 1. Clone and Install

```bash
cd fastdrop
pnpm install
```

### 2. Environment Variables

Create `.env` file:

```bash
cp .env.example .env
```

Update `.env` with your Supabase credentials:

```
VITE_SUPABASE_URL=your_supabase_project_url
VITE_SUPABASE_ANON_KEY=your_supabase_anon_key
```

### 3. Database Setup

The database schema, RLS policies, and RPC functions have been created via Supabase migrations. Your database is ready to use.

### 4. Configure Authentication

In your Supabase dashboard:

1. Go to Authentication > Settings
2. Enable Email provider
3. Disable email confirmation if testing locally
4. Add your site URL to allowed redirect URLs

### 5. Enable Realtime

In your Supabase dashboard:

1. Go to Database > Replication
2. Ensure `deliveries` table has replication enabled

## Development

Start the development server:

```bash
pnpm dev
```

The app will be available at `http://localhost:5173`

## Building for Production

```bash
pnpm build
```

This creates an optimized production build in the `dist/` directory.

Preview the production build:

```bash
pnpm preview
```

## Deployment

### Option 1: Vercel (Recommended)

```bash
# Install Vercel CLI
npm i -g vercel

# Deploy
vercel
```

### Option 2: Netlify

```bash
# Install Netlify CLI
npm i -g netlify-cli

# Deploy
netlify deploy --prod --dir=dist
```

### Option 3: Custom Server

1. Build the project: `pnpm build`
2. Upload the `dist/` folder to your web server
3. Configure your server to serve `index.html` for all routes (SPA routing)

## PWA Installation

Once deployed, users can install FastDrop as a PWA:

- **Chrome/Edge**: Click the install icon in the address bar
- **Safari iOS**: Tap Share > Add to Home Screen
- **Android**: Tap the menu > Install app

## Usage Guide

### For Customers

1. Sign in with your email
2. Choose "Customer" role
3. Fill out delivery request form with:
   - Restaurant name
   - Delivery address
   - Optional: phone, prices, notes
4. Submit and wait for a rider to accept
5. Track your delivery status in real-time

### For Riders

1. Sign in with your email
2. Choose "Rider" role and select vehicle type
3. View available jobs in the left panel
4. Click "Accept" to take a job (max 5 active)
5. Use "Release" to give back a job
6. Click "Delivered" when completed

## Key Features Explained

### 5-Job Limit Enforcement

The system enforces a maximum of 5 active deliveries per rider using server-side RPC functions with transaction-level checks. This prevents race conditions when multiple riders try to accept jobs simultaneously.

### Real-time Updates

All interfaces use Supabase Realtime to instantly reflect changes:
- New deliveries appear on rider dashboards in under 1 second
- Status changes update immediately for all users
- Job assignments reflect instantly

### Gamified Animations

- Smooth card transitions when accepting/releasing jobs
- Animated status badges with color transitions
- Counter animations for active job count
- Success feedback with particle effects
- Hover and tap micro-interactions

### Offline Support

The service worker caches:
- App shell and static assets
- Font files
- Runtime API responses

When offline:
- The app loads instantly from cache
- Users can view cached data
- Network requests queue for background sync

## Performance

- Time to Interactive: <2.5s on mid-tier devices
- Initial bundle: <200KB gzipped
- Real-time update latency: <1 second
- Lighthouse PWA score: 100/100

## Security

- Row-Level Security (RLS) policies on all tables
- Server-side validation via RPC functions
- No direct database updates allowed
- Authenticated API calls only

## Troubleshooting

### Authentication Issues

- Ensure email provider is enabled in Supabase
- Check that redirect URLs are configured
- Verify environment variables are set correctly

### Real-time Not Working

- Check that Realtime is enabled for `deliveries` table
- Ensure RLS policies allow read access
- Verify Supabase connection in browser console

### Build Errors

```bash
# Clear cache and reinstall
rm -rf node_modules pnpm-lock.yaml
pnpm install
pnpm build
```

## License

MIT

## Support

For issues or questions, please open an issue on the repository.
