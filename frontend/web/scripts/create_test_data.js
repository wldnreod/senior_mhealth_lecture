// Create test users, upload a dummy audio file to Firebase Storage and
// create Firestore documents required by the Web App for demo/testing.
// Usage: (from frontend/web) node scripts/create_test_data.js

const admin = require('firebase-admin');
const fs = require('fs');
const path = require('path');

// Path to service account key (project root/backend)
const serviceAccountPath = path.resolve(__dirname, '..', '..', '..', 'backend', 'service-account-key.json');

if (!fs.existsSync(serviceAccountPath)) {
  console.error('service-account-key.json not found at', serviceAccountPath);
  process.exit(1);
}

// Use explicit firebase storage bucket if provided via env, otherwise
// default to the project's Firebase Storage bucket domain which is
// usually `<project-id>.firebasestorage.app`.
const inferredBucket = process.env.NEXT_PUBLIC_FIREBASE_STORAGE_BUCKET || (require(serviceAccountPath).project_id + '.firebasestorage.app');
admin.initializeApp({
  credential: admin.credential.cert(require(serviceAccountPath)),
  storageBucket: inferredBucket
});

const auth = admin.auth();
const db = admin.firestore();
const bucket = admin.storage().bucket();

async function createTestUser(email, password, displayName) {
  try {
    const user = await auth.getUserByEmail(email);
    console.log('User already exists:', email, 'uid=', user.uid);
    return user;
  } catch (e) {
    // create
    const newUser = await auth.createUser({ email, password, displayName, emailVerified: true });
    console.log('Created user', email, 'uid=', newUser.uid);
    return newUser;
  }
}

async function uploadAudioFileFromRepo(callId, sourceFilePath) {
  if (!fs.existsSync(sourceFilePath)) throw new Error('Source file not found: ' + sourceFilePath);
  const ext = path.extname(sourceFilePath) || '.dat';
  const dest = `calls/${callId}${ext}`;
  await bucket.upload(sourceFilePath, { destination: dest });
  console.log('Uploaded file to storage at', dest);
  return dest;
}

async function createCallAndAnalysis(userUid, callId, storagePath, durationSec = 60) {
  // Create call doc under users/{uid}/calls/{callId}
  const callRef = db.collection('users').doc(userUid).collection('calls').doc(callId);
  await callRef.set({
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
    duration: durationSec,
    storagePath,
    status: 'uploaded',
    analyzed: false
  });
  console.log('Created call doc:', callRef.path);

  // Create a simple analysis doc in 'analyses' collection
  const analysisRef = db.collection('analyses').doc(callId);
  await analysisRef.set({
    callId,
    userUid,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
    result: {
      depression_score: 0.3,
      anxiety_score: 0.2,
      cognitive_function: 0.8,
      overall_status: '정상 범위',
      source: 'auto-seeded'
    }
  });
  console.log('Created analysis doc:', analysisRef.path);

  return { callId, callRefPath: callRef.path, analysisRefPath: analysisRef.path };
}

async function main() {
  const user = await createTestUser('test@test.com', 'test123', '테스트 사용자');

  // Look for audio files in the repo's data/ directory
  const dataDir = path.resolve(__dirname, '..', '..', '..', 'data');
  if (!fs.existsSync(dataDir)) {
    console.error('data/ directory not found at', dataDir);
    process.exit(1);
  }

  const files = fs.readdirSync(dataDir).filter(f => /\.(m4a|wav|mp3)$/i.test(f));
  if (files.length === 0) {
    console.error('No audio files found in', dataDir);
    process.exit(1);
  }

  const created = [];
  for (const file of files) {
    const callId = 'test-call-' + Date.now() + '-' + Math.floor(Math.random() * 10000);
    const sourcePath = path.join(dataDir, file);
    try {
      const storagePath = await uploadAudioFileFromRepo(callId, sourcePath);
      const info = await createCallAndAnalysis(user.uid, callId, storagePath, 60);
      created.push(info);
    } catch (e) {
      console.error('Error processing', file, e.message || e);
    }
  }

  console.log('\nTest data created successfully for files:', files);
  console.log(created);
  process.exit(0);
}

main().catch(err => { console.error(err); process.exit(1); });
