import { initializeApp } from 'firebase/app';
import { getAuth, Auth } from 'firebase/auth';
import { getFirestore, Firestore } from 'firebase/firestore';

const firebaseConfig = {
  apiKey: "AIzaSyAOH36Szcvb33MLPj0mAwn0XRL0pyyXpDQ",
  authDomain: "fastdrop-b6248.firebaseapp.com",
  projectId: "fastdrop-b6248",
  storageBucket: "fastdrop-b6248.firebasestorage.app",
  messagingSenderId: "1024386619613",
  appId: "1:1024386619613:web:bca527eef40e78f871e334",
  measurementId: "G-YZW9J550YK"
};

// Initialize Firebase
const app = initializeApp(firebaseConfig);

// Initialize Firebase Auth
export const auth: Auth = getAuth(app);

// Initialize Firestore
export const db: Firestore = getFirestore(app);

// Types
export type UserProfile = {
  uid: string;
  email?: string | null;
  phoneNumber?: string | null;
  displayName: string;
  role: 'customer' | 'rider';
  createdAt: Date;
  lastLoginAt: Date;
  vehicle?: 'bike' | 'scooter' | 'car' | null;
  rating?: number;
  totalDeliveries?: number;
};

export type Delivery = {
  id: string;
  created_at: Date;
  created_by: string;
  restaurant_name: string;
  address: string;
  phone?: string;
  food_price: number;
  delivery_fee: number;
  notes?: string;
  status: 'open' | 'assigned' | 'delivered' | 'canceled';
  assigned_to?: string;
  assigned_at?: Date;
  delivered_at?: Date;
  canceled_at?: Date;
};
