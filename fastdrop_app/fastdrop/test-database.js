/**
 * FastDrop Database Test Script
 * Tests Supabase operations to identify specific database issues
 */

import { createClient } from '@supabase/supabase-js';
import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

// Load environment variables
const envPath = path.join(__dirname, '.env');
const envContent = fs.readFileSync(envPath, 'utf8');
const envVars = {};
envContent.split('\n').forEach(line => {
  const [key, value] = line.split('=');
  if (key && value) {
    envVars[key] = value;
  }
});

const supabaseUrl = envVars.VITE_SUPABASE_URL;
const supabaseKey = envVars.VITE_SUPABASE_ANON_KEY;

console.log('🚀 FastDrop Database Connection Test\n');

if (!supabaseUrl || !supabaseKey) {
  console.log('❌ ERROR: Missing Supabase environment variables');
  console.log('   - VITE_SUPABASE_URL:', supabaseUrl ? 'SET' : 'MISSING');
  console.log('   - VITE_SUPABASE_ANON_KEY:', supabaseKey ? 'SET' : 'MISSING');
  process.exit(1);
}

console.log('✅ Supabase credentials found');
console.log('🔗 URL:', supabaseUrl);
console.log('🔑 Key:', supabaseKey.substring(0, 20) + '...\n');

// Create Supabase client
const supabase = createClient(supabaseUrl, supabaseKey);

async function testDatabaseConnection() {
  console.log('📊 Testing Database Connection...\n');
  
  try {
    // Test 1: Connect to Supabase
    console.log('1. Testing basic connection...');
    const { data, error } = await supabase
      .from('profiles')
      .select('count', { count: 'exact', head: true });
    
    if (error) {
      console.log('❌ PROFILES TABLE ERROR:', error.message);
      console.log('   This means the profiles table doesn\'t exist or can\'t be accessed');
      console.log('   You need to run the Supabase migration files');
    } else {
      console.log('✅ Profiles table accessible, count:', data);
    }
    
    // Test 2: Check deliveries table
    console.log('\n2. Testing deliveries table...');
    const { data: deliveryData, error: deliveryError } = await supabase
      .from('deliveries')
      .select('count', { count: 'exact', head: true });
    
    if (deliveryError) {
      console.log('❌ DELIVERIES TABLE ERROR:', deliveryError.message);
      console.log('   This means the deliveries table doesn\'t exist');
    } else {
      console.log('✅ Deliveries table accessible, count:', deliveryData);
    }
    
    // Test 3: Check delivery_events table
    console.log('\n3. Testing delivery_events table...');
    const { data: eventsData, error: eventsError } = await supabase
      .from('delivery_events')
      .select('count', { count: 'exact', head: true });
    
    if (eventsError) {
      console.log('❌ DELIVERY_EVENTS TABLE ERROR:', eventsError.message);
      console.log('   This means the delivery_events table doesn\'t exist');
    } else {
      console.log('✅ Delivery events table accessible, count:', eventsData);
    }
    
  } catch (err) {
    console.log('❌ CONNECTION ERROR:', err.message);
    console.log('   This could be:');
    console.log('   - Network connectivity issue');
    console.log('   - Invalid Supabase URL/Key');
    console.log('   - Supabase project doesn\'t exist');
  }
  
  console.log('\n' + '='.repeat(60));
  console.log('🔍 SUMMARY OF ISSUES FOUND:');
  console.log('='.repeat(60));
  
  console.log('\n📋 REQUIRED MIGRATION FILES (run these in Supabase):');
  console.log('   1. Create profiles table');
  console.log('   2. Create deliveries table');
  console.log('   3. Create delivery_events table');
  console.log('   4. Enable Row Level Security (RLS)');
  console.log('   5. Create security policies');
  console.log('   6. Enable real-time for deliveries');
  
  console.log('\n🗂️  MIGRATION FILES LOCATION:');
  console.log('   /workspace/supabase_files/supabase/migrations/');
  
  console.log('\n⚡ QUICK SETUP INSTRUCTIONS:');
  console.log('   1. Go to your Supabase dashboard');
  console.log('   2. Open the SQL editor');
  console.log('   3. Copy and run each .sql file in order');
  console.log('   4. Or use Supabase CLI: supabase db push');
  
  console.log('\n🚀 AFTER MIGRATION, TEST:');
  console.log('   - Sign up with email');
  console.log('   - Create a profile');
  console.log('   - Create a delivery request');
  console.log('   - Check real-time updates');
}

testDatabaseConnection();