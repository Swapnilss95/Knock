# Firestore Seed Script for Knock App

This script seeds the initial data for the Knock app's Firestore database.

## Prerequisites

1. **Node.js** (v18 or higher)
2. **Firebase Service Account Key** for the `knock-6c9d2` project

## Setup

1. **Get your Service Account Key:**
   - Go to [Firebase Console](https://console.firebase.google.com/)
   - Select project: `knock-6c9d2`
   - Go to **Project Settings** → **Service Accounts**
   - Click **"Generate new private key"**
   - Save the downloaded JSON file as `serviceAccountKey.json` in this directory

2. **Install dependencies:**
   ```bash
   npm install
   ```

## Run the Seed Script

```bash
npm run seed
```

Or directly:
```bash
node seed-firestore.js
```

## What Gets Seeded

### `services` collection (6 documents)
| Name | Description | Icon | Color | Order |
|------|-------------|------|-------|-------|
| AC Repair | Cooling & servicing | ac_unit | #00BFFF | 0 |
| TV Repair | All brands & sizes | tv | #F59E0B | 1 |
| Fan Repair | Ceiling & table fans | toys | #FCD34D | 2 |
| Refrigerator | Gas & compressor | kitchen | #4ADE80 | 3 |
| Washing Machine | Front & top load | | | 4 |
| Microwave | | | | 5 |

### `timeSlots` collection (4 documents)
| Label | Start | End | Order |
|-------|-------|-----|-------|
| 9:00 AM – 11:00 AM | 09:00 | 11:00 | 0 |
| 11:00 AM – 1:00 PM | 11:00 | 13:00 | 1 |
| 2:00 PM – 4:00 PM | 14:00 | 16:00 | 2 |
| 4:00 PM – 6:00 PM | 16:00 | 18:00 | 3 |

## Collections Created Automatically

These collections are created automatically when users interact with the app:
- **`users`** - User profiles (created on signup)
- **`requests`** - Service requests (created when users book)
- **`technicians`** - Technician profiles (created when technicians register)

## Firestore Security Rules

Make sure your Firestore rules allow read/write for authenticated users. Example:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can read/write their own profile
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }

    // Users can read services and timeSlots
    match /services/{doc} {
      allow read: if request.auth != null;
    }
    match /timeSlots/{doc} {
      allow read: if request.auth != null;
    }

    // Users can create/read their own requests
    match /requests/{requestId} {
      allow read, write: if request.auth != null && request.auth.uid == resource.data.uid;
      allow create: if request.auth != null && request.auth.uid == request.resource.data.uid;
    }

    // Technicians can read assigned requests
    match /technicians/{techId} {
      allow read: if request.auth != null;
    }
  }
}
```

## Verify Data in Firebase Console

After running the seed script, check:
1. Go to [Firebase Console](https://console.firebase.google.com/) → `knock-6c9d2`
2. Navigate to **Firestore Database** → **Data**
3. You should see `services` and `timeSlots` collections with the seeded data