// Sync global analyses -> users/{uid}/analyses and embed analysis into user call docs
const admin = require('firebase-admin');
const path = require('path');
const fs = require('fs');

const serviceAccountPath = path.resolve(__dirname, '..', '..', '..', 'backend', 'service-account-key.json');
if (!fs.existsSync(serviceAccountPath)) {
  console.error('service-account-key.json not found at', serviceAccountPath);
  process.exit(1);
}

admin.initializeApp({
  credential: admin.credential.cert(require(serviceAccountPath)),
});

const db = admin.firestore();

async function main() {
  try {
    // find global analyses for test user
    const userEmail = 'test@test.com';
    const auth = admin.auth();
    const user = await auth.getUserByEmail(userEmail);
    console.log('Target user uid:', user.uid);

    const globalSnapshot = await db.collection('analyses').where('userUid', '==', user.uid).get();
    console.log('Found global analyses:', globalSnapshot.size);
    if (globalSnapshot.empty) return;

    for (const doc of globalSnapshot.docs) {
      const analysisData = doc.data();
      const callId = analysisData.callId;
      const analysisId = doc.id;

      // Write into users/{uid}/analyses/{analysisId}
      const userAnalysisRef = db.collection('users').doc(user.uid).collection('analyses').doc(analysisId);
      await userAnalysisRef.set(analysisData, { merge: true });
      console.log('Wrote user analysis:', userAnalysisRef.path);

      // Update call doc: set analyzed true and embed analysis
      const callRef = db.collection('users').doc(user.uid).collection('calls').doc(callId);
      const callDoc = await callRef.get();
      if (callDoc.exists) {
        await callRef.set({ analyzed: true, analysis: analysisData }, { merge: true });
        console.log('Updated call doc:', callRef.path);
      } else {
        console.warn('Call doc not found, skipping embed:', callRef.path);
      }
    }

    console.log('Sync complete');
  } catch (e) {
    console.error(e);
    process.exit(1);
  }
}

main();
