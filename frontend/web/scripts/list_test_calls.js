// List calls for test@test.com using Firebase Admin SDK
const admin = require('firebase-admin');
const path = require('path');
const fs = require('fs');

const serviceAccountPath = path.resolve(__dirname, '..', '..', '..', 'backend', 'service-account-key.json');
if (!fs.existsSync(serviceAccountPath)) {
  console.error('service account key not found at', serviceAccountPath);
  process.exit(1);
}

admin.initializeApp({
  credential: admin.credential.cert(require(serviceAccountPath)),
});

const auth = admin.auth();
const db = admin.firestore();

async function main() {
  try {
    const user = await auth.getUserByEmail('test@test.com');
    console.log('Found user:', user.uid);
    const callsSnap = await db.collection('users').doc(user.uid).collection('calls').get();
    console.log('Calls count:', callsSnap.size);
    callsSnap.forEach(doc => {
      console.log(' -', doc.id, doc.data());
    });

    const analysesSnap = await db.collection('analyses').where('userUid', '==', user.uid).get();
    console.log('Analyses count:', analysesSnap.size);
    analysesSnap.forEach(doc => {
      console.log(' *', doc.id, doc.data());
    });
  } catch (e) {
    console.error(e);
    process.exit(1);
  }
}

main();
