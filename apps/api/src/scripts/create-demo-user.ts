import mongoose from 'mongoose';
import bcrypt from 'bcryptjs';
import dotenv from 'dotenv';
import path from 'path';

dotenv.config({ path: path.resolve(__dirname, '../../.env') });
dotenv.config({ path: path.resolve(__dirname, '../../../../.env') });

const MONGODB_URI = process.env.MONGODB_URI || 'mongodb+srv://appmission100hospital_db_user:WeqgFzgY0eyM3Z6C@cluster0.4rsdaiz.mongodb.net/mission100?retryWrites=true&w=majority';

import { User } from '../models/User';
import { FitnessLog } from '../models/FitnessLog';
import { HealthCheckup } from '../models/HealthCheckup';

async function main() {
  console.log('Connecting to MongoDB...');
  await mongoose.connect(MONGODB_URI);
  console.log('Connected to MongoDB:', mongoose.connection.name);

  // Check who owns that phone
  const existingByPhone = await User.findOne({ phone: '+919876543210' });
  if (existingByPhone) {
    console.log('Existing user with phone +919876543210 has email:', existingByPhone.email);
  }

  // 1. Patient Demo User
  const passwordHash = await bcrypt.hash('Password@123', 12);
  const expiryDate = new Date();
  expiryDate.setFullYear(expiryDate.getFullYear() + 1);

  // Clean any old demo accounts first to prevent duplicate key conflicts
  await User.deleteMany({ email: 'demo@mission100.com' });
  if (existingByPhone && existingByPhone.email !== 'demo@mission100.com') {
    // If the phone belongs to an old test user, clear or update phone
    await User.updateOne({ _id: existingByPhone._id }, { $set: { phone: '+919800000001' } });
  }

  const demoUser = await User.create({
    email: 'demo@mission100.com',
    passwordHash,
    role: 'PATIENT',
    phone: '+919876543210',
    isVerified: true,
    isActive: true,
    profile: {
      firstName: 'Rahul',
      lastName: 'Sharma',
      dateOfBirth: new Date('1992-05-15'),
      gender: 'MALE',
      bloodGroup: 'B_POSITIVE',
      height: 175,
      weight: 72,
      address: 'Flat 402, Green Valley Apartments, New Delhi',
      city: 'New Delhi',
      state: 'Delhi',
      pincode: '110001',
      emergencyContact: 'Priya Sharma',
      emergencyPhone: '+919876543211',
    },
    activeMembership: {
      planId: 'gold_plan_annual',
      planName: 'Gold Care Plan',
      startDate: new Date(),
      expiryDate: expiryDate,
      isActive: true,
      totalConsultations: 12,
      usedConsultations: 3,
      totalFullBodyCheckups: 1,
      usedFullBodyCheckups: 0,
      totalHomeVisits: 2,
      usedHomeVisits: 1,
    },
  });

  console.log('Demo Patient created:', demoUser.email, demoUser._id);

  // 2. Demo Patient 2 (Basic / No Membership)
  await User.deleteMany({ email: 'patient@mission100.com' });
  await User.create({
    email: 'patient@mission100.com',
    passwordHash: await bcrypt.hash('Patient@123', 12),
    role: 'PATIENT',
    phone: '+919876500002',
    isVerified: true,
    isActive: true,
    profile: {
      firstName: 'Amit',
      lastName: 'Verma',
      gender: 'MALE',
      address: 'Sector 15, Rohini, Delhi',
    },
    activeMembership: {
      isActive: false,
    },
  });

  // 3. Admin Demo User
  await User.deleteMany({ email: 'admin@mission100.com' });
  await User.create({
    email: 'admin@mission100.com',
    passwordHash: await bcrypt.hash('Admin@123', 12),
    role: 'ADMIN',
    phone: '+919999999998',
    isVerified: true,
    isActive: true,
    profile: {
      firstName: 'Admin',
      lastName: 'Operator',
    },
  });

  // 4. Initial Vitals for demo@mission100.com
  const today = new Date();
  today.setHours(0, 0, 0, 0);

  await FitnessLog.findOneAndUpdate(
    { userId: demoUser._id, date: { $gte: today } },
    {
      userId: demoUser._id,
      date: today,
      steps: 6420,
      distance: 4.8,
      caloriesBurned: 280,
      activeMinutes: 45,
      waterIntake: 1500, // 6 cups * 250ml
      heartRate: {
        resting: 72,
        current: 75,
      },
      bloodPressure: {
        systolic: 120,
        diastolic: 80,
        timestamp: new Date(),
        time: '10:30 AM',
      },
    },
    { upsert: true, new: true }
  );
  console.log('Sample vitals logged for demo patient.');

  // 5. Sample Booked Checkup for demo@mission100.com
  await HealthCheckup.findOneAndUpdate(
    { user: demoUser._id, focusArea: 'Full Body Check-up' },
    {
      user: demoUser._id,
      focusArea: 'Full Body Check-up',
      packageId: 'full_body_checkup',
      price: 999,
      paymentStatus: 'PAID',
      status: 'SAMPLE_COLLECTED',
      preferredDate: '25/11/2026',
      patientName: 'Rahul Sharma',
      phone: '+919876543210',
      address: 'Flat 402, Green Valley Apartments, New Delhi',
      symptoms: 'Routine annual preventive health assessment',
    },
    { upsert: true, new: true }
  );
  console.log('Sample booked checkup created for demo patient.');

  await mongoose.disconnect();
  console.log('Finished successfully.');
  process.exit(0);
}

main().catch((err) => {
  console.error('Error in create-demo-user:', err);
  process.exit(1);
});
