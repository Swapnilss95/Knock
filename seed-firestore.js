/**
 * Firestore Seed Script for "Monochrome Repair" (knock-6c9d2)
 *
 * This script seeds the initial services and timeSlots collections.
 * Run with: node seed-firestore.js
 *
 * Prerequisites:
 * 1. npm install firebase-admin
 * 2. Set GOOGLE_APPLICATION_CREDENTIALS env var to your service account key
 *    OR place serviceAccountKey.json in project root
 */

const admin = require('firebase-admin');
const path = require('path');

// Initialize Firebase Admin
function initializeApp() {
  // Try to load service account from file
  const serviceAccountPath = path.join(__dirname, 'serviceAccountKey.json');

  if (admin.apps.length === 0) {
    try {
      const serviceAccount = require(serviceAccountPath);
      admin.initializeApp({
        credential: admin.credential.cert(serviceAccount),
        projectId: 'knock-6c9d2'
      });
      console.log('✅ Firebase Admin initialized with service account');
    } catch (error) {
      // Fallback to default credentials (gcloud auth application-default login)
      admin.initializeApp({
        projectId: 'knock-6c9d2'
      });
      console.log('✅ Firebase Admin initialized with default credentials');
    }
  }

  return admin.firestore();
}

// Seed data
const services = [
  {
    name: 'AC Repair',
    description: 'Cooling & servicing',
    iconName: 'ac_unit',
    iconColor: 0xFF00BFFF,
    isActive: true,
    sortOrder: 0,
    createdAt: admin.firestore.FieldValue.serverTimestamp()
  },
  {
    name: 'TV Repair',
    description: 'All brands & sizes',
    iconName: 'tv',
    iconColor: 0xFFF59E0B,
    isActive: true,
    sortOrder: 1,
    createdAt: admin.firestore.FieldValue.serverTimestamp()
  },
  {
    name: 'Fan Repair',
    description: 'Ceiling & table fans',
    iconName: 'toys',
    iconColor: 0xFFFCD34D,
    isActive: true,
    sortOrder: 2,
    createdAt: admin.firestore.FieldValue.serverTimestamp()
  },
  {
    name: 'Refrigerator',
    description: 'Gas & compressor',
    iconName: 'kitchen',
    iconColor: 0xFF4ADE80,
    isActive: true,
    sortOrder: 3,
    createdAt: admin.firestore.FieldValue.serverTimestamp()
  },
  {
    name: 'Washing Machine',
    description: 'Front & top load',
    iconName: 'local_laundry_service',
    iconColor: 0xFFA78BFA,
    isActive: true,
    sortOrder: 4,
    createdAt: admin.firestore.FieldValue.serverTimestamp()
  },
  {
    name: 'Microwave',
    description: 'All types',
    iconName: 'microwave',
    iconColor: 0xFFFB923C,
    isActive: true,
    sortOrder: 5,
    createdAt: admin.firestore.FieldValue.serverTimestamp()
  }
];

const timeSlots = [
  {
    label: '9:00 AM – 11:00 AM',
    timeStart: '09:00',
    timeEnd: '11:00',
    isActive: true,
    sortOrder: 0,
    createdAt: admin.firestore.FieldValue.serverTimestamp()
  },
  {
    label: '11:00 AM – 1:00 PM',
    timeStart: '11:00',
    timeEnd: '13:00',
    isActive: true,
    sortOrder: 1,
    createdAt: admin.firestore.FieldValue.serverTimestamp()
  },
  {
    label: '2:00 PM – 4:00 PM',
    timeStart: '14:00',
    timeEnd: '16:00',
    isActive: true,
    sortOrder: 2,
    createdAt: admin.firestore.FieldValue.serverTimestamp()
  },
  {
    label: '4:00 PM – 6:00 PM',
    timeStart: '16:00',
    timeEnd: '18:00',
    isActive: true,
    sortOrder: 3,
    createdAt: admin.firestore.FieldValue.serverTimestamp()
  }
];

async function seedCollection(db, collectionName, data, idField = null) {
  const collectionRef = db.collection(collectionName);
  const snapshot = await collectionRef.limit(1).get();

  if (!snapshot.empty) {
    console.log(`⏭️  ${collectionName}: Already has data, skipping seed`);
    return;
  }

  console.log(`🌱 Seeding ${collectionName}...`);
  const batch = db.batch();

  for (const item of data) {
    let docRef;
    if (idField && item[idField]) {
      docRef = collectionRef.doc(item[idField]);
    } else {
      docRef = collectionRef.doc(); // Auto-generate ID
    }
    batch.set(docRef, item);
  }

  await batch.commit();
  console.log(`✅ ${collectionName}: Seeded ${data.length} documents`);
}

async function main() {
  console.log('🚀 Starting Firestore seed for knock-6c9d2...\n');

  const db = initializeApp();

  try {
    // Seed services
    await seedCollection(db, 'services', services);

    // Seed timeSlots
    await seedCollection(db, 'timeSlots', timeSlots);

    console.log('\n🎉 All seed data uploaded successfully!');
    console.log('\n📋 Collections created:');
    console.log('   - services (6 documents)');
    console.log('   - timeSlots (4 documents)');
    console.log('\n📝 Other collections (created on-demand):');
    console.log('   - users (created on signup)');
    console.log('   - requests (created when users book services)');
    console.log('   - technicians (created when technicians register)');

    process.exit(0);
  } catch (error) {
    console.error('\n❌ Seed failed:', error);
    process.exit(1);
  }
}

main();