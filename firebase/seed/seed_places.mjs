// Script idempotent Node.js (Firebase Admin SDK) pour peupler/mettre à jour Firestore
// Usage:
//   cd firebase/seed && npm install firebase-admin
//   GOOGLE_APPLICATION_CREDENTIALS=./service-account.json node seed_places.mjs

import { readFileSync } from 'node:fs';
import { resolve, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import { initializeApp, applicationDefault } from 'firebase-admin/app';
import { getFirestore, FieldValue } from 'firebase-admin/firestore';

const __dirname = dirname(fileURLToPath(import.meta.url));
const jsonPath = resolve(__dirname, '../../assets/data/benin_places_v2.json');

initializeApp({ credential: applicationDefault() });
const db = getFirestore();

const places = JSON.parse(readFileSync(jsonPath, 'utf-8'));
const batchSize = 400;

for (let i = 0; i < places.length; i += batchSize) {
  const chunk = places.slice(i, i + batchSize);
  const batch = db.batch();
  for (const place of chunk) {
    const ref = db.collection('places').doc(place.id);
    batch.set(
      ref,
      {
        ...place,
        updatedAt: FieldValue.serverTimestamp(),
      },
      { merge: true },
    );
  }
  await batch.commit();
}

console.log(`✅ ${places.length} lieux synchronisés dans Firestore (collection "places").`);
