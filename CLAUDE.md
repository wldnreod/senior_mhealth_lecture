# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Senior MHealth is an 8-week educational project for backend development using Google Cloud Platform and Firebase. Students implement a cloud-based healthcare backend for seniors while the AI service and frontend applications are pre-built. The codebase is designed as a **universal template** - every student creates their own Firebase/GCP project with unique project IDs.

**Critical**: This repository has **no hardcoded project IDs**. All configuration uses environment variables and template files.

## Architecture

### Multi-Service Backend Architecture

```
Backend Services (3 layers):
├── backend/functions/              # Student Implementation Area (Firebase Functions)
│   ├── index.js                    # Main entry - weekly TODO assignments
│   └── src/                        # CRUD APIs, auth, triggers (students build)
│
├── backend/ai-service/             # Pre-built AI Service (Cloud Run)
│   ├── app/main.py                 # FastAPI server - Gemini API integration
│   └── services/gemini_analyzer.py # Mental health text analysis
│
├── backend/api-service/            # Pre-built API Service (Cloud Run/optional)
│   └── app/                        # FastAPI - health reports, seniors data
│
└── backend/libraries/              # Shared Python Libraries
    └── voice_analysis/             # Advanced voice analysis pipeline
        ├── analysis/               # Core analysis modules
        │   ├── core/              # Voice & text analysis engines
        │   ├── mental_health/     # Mental health indicators
        │   ├── sincnet/           # SincNet audio processing
        │   ├── timeseries/        # Trend analysis & prediction
        │   └── pipeline/          # Speaker identification & reports
        ├── features/              # MFCC/MEL feature extraction
        ├── labeling/              # Smart labeling systems
        └── monitoring/            # Metrics & logging
```

### Frontend Applications (Pre-built)

```
Frontend (Reference Only):
├── frontend/web/                  # Next.js 15 - Vercel deployment
│   ├── app/                      # App Router architecture
│   └── components/               # React 19 components
└── frontend/mobile/              # Flutter - caregiver/senior apps
```

### Key Integration Points

**Firebase Functions (index.js) → AI Service (Cloud Run)**
- Storage trigger: `processVoiceFile` → uploads voice file → calls `/analyze-audio`
- Uses FormData multipart upload with Storage URI (gs://)
- AI service performs: Speech-to-Text → Text Analysis → Mental Health Scoring
- Results stored back in Firestore `calls` collection

**Firestore Data Flow**
```
users/{userId}/calls/{callId}
  ├── status: 'uploaded' → 'processing' → 'completed'/'failed'
  ├── analysisStatus: tracks AI processing state
  ├── filePath: Storage path (calls/{userId}/{seniorId}/{callId}/file)
  └── analysisResult: AI service response (scores, transcription)
```

**Environment Configuration Pattern**
1. Environment variables (highest priority)
2. `project.config.json` (per-student, gitignored)
3. `project.config.template.json` (template, version controlled)
4. Code defaults (placeholder only, warns if used)

## Common Development Tasks

### Backend Development (Student Work)

**Run Firebase Emulators** (local testing)
```bash
cd backend/functions
npm run serve                    # Functions + Firestore
npm run emulator                 # All emulators
# Access Emulator UI: http://localhost:4000
```

**Deploy Functions**
```bash
cd backend/functions
firebase deploy --only functions              # All functions
firebase deploy --only functions:helloWorld   # Single function
```

**Test Deployed Functions**
```bash
# Health check (test function)
curl https://asia-northeast3-<PROJECT_ID>.cloudfunctions.net/helloWorld

# Storage trigger testing: upload file to Firebase Storage at:
# gs://<BUCKET>/calls/{userId}/{seniorId}/{callId}/audio.wav
```

### AI Service Development

**Local Development**
```bash
cd backend/ai-service
python -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate
pip install -r requirements.txt

# Set environment variables
export GOOGLE_API_KEY="your-gemini-api-key"

# Run locally
python -m app.main
# Server runs on http://localhost:8080
```

**Deploy to Cloud Run**
```bash
cd backend/ai-service
./deploy.sh  # Uses Cloud Build for automated deployment
```

**Test AI Service**
```bash
# Health check
curl http://localhost:8080/health

# Analyze text
curl -X POST http://localhost:8080/analyze \
  -H "Content-Type: application/json" \
  -d '{"text": "요즘 기분이 우울하고 힘들어요", "user_id": "user123"}'
```

### Frontend Development (Reference)

**Web App (Next.js)**
```bash
cd frontend/web
npm install
npm run dev              # Development server on http://localhost:3000
npm run build            # Production build
npm run type-check       # TypeScript validation
```

**Deploy to Vercel**
```bash
cd frontend/web
npm run vercel:preview    # Preview deployment
npm run vercel:deploy     # Production deployment
```

### Cross-Platform Setup

**Automated Setup** (recommended)
```bash
npm run setup  # Or: node scripts/setup-cross-platform.js
npm run validate           # Verify environment
```

## Critical Configuration Notes

### Environment Variables Management

**Required for Development**:
```bash
# Core GCP/Firebase IDs (MUST SET)
GCP_PROJECT_ID=your-project-id
GCP_PROJECT_NUMBER=123456789
GCP_REGION=asia-northeast3
FIREBASE_PROJECT_ID=your-project-id

# API Keys
GEMINI_API_KEY=your-gemini-api-key  # For AI service

# Service URLs (after deployment)
CLOUD_RUN_AI_URL=https://your-ai-service.run.app
```

**File Priority Order**:
1. `.env` files (local dev, gitignored)
2. `project.config.json` (per-student config, gitignored)
3. Cloud Run/Functions environment variables (production)

### Firebase Configuration

**Emulator Ports** (firebase.json):
- Auth: 9099
- Firestore: 8080
- Hosting: 5000
- Storage: 9199
- Emulator UI: 4000

**Default Region**: `asia-northeast3` (Seoul)

**Storage Bucket Pattern**: `{PROJECT_ID}.firebasestorage.app`

### Important Patterns

**Service Account Key Management**:
- Multiple copies may exist (backend/, root/, CI locations)
- Recommendation: Use `GOOGLE_APPLICATION_CREDENTIALS` env var
- Never commit: `serviceAccountKey.json`, `service-account-key.json`

**Project ID Detection**:
- Cloud Functions: Uses `process.env.GCP_PROJECT_ID` or runtime context
- Python services: Load from env or `project.config.json`
- No hardcoded fallbacks in production

## Voice Analysis Library Architecture

The `backend/libraries/voice_analysis` module provides advanced analysis capabilities:

**Core Analysis Pipeline**:
1. **Audio Processing** (`analysis/sincnet/`): SincNet-based voice feature extraction
2. **Text Analysis** (`analysis/core/text_analysis.py`): NLP sentiment analysis
3. **Mental Health Scoring** (`analysis/mental_health/`): Depression, anxiety, cognitive indicators
4. **Time-Series Analysis** (`analysis/timeseries/`): Trend detection, baseline comparison, risk prediction
5. **Report Generation** (`analysis/pipeline/report_generator.py`): Clinical-style reports

**Key Components**:
- `analysis/pipeline/main_pipeline.py`: End-to-end orchestration
- `analysis/utils/firestore_connector.py`: Firestore integration
- `analysis/utils/firebase_storage_connector.py`: Storage access
- `features/`: MFCC and MEL spectrogram extractors
- `monitoring/`: Metrics collection and logging

## Weekly Implementation Guide

Students follow TODOs in `backend/functions/index.js`:

- **Week 2**: Authentication API (Firebase Auth + custom claims)
- **Week 3**: Health Data CRUD (Firestore operations)
- **Week 4**: Cloud Functions triggers (Firestore triggers, scheduled functions)
- **Week 5**: Storage + AI integration (File upload, AI API calls, FCM notifications)
- **Week 6**: Production deployment (Health checks, error handling)

**Utility Functions Provided** (reference):
- `authenticateUser()`: JWT token verification middleware
- `handleError()`: Error handling middleware
- `sendSuccess()` / `sendError()`: Response helpers

## Testing Strategy

**Backend Functions**:
```bash
cd backend/functions
npm run emulator  # Test against emulators
firebase functions:log  # View deployed function logs
```

**AI Service**:
```bash
cd backend/ai-service
python -m pytest tests/
python tests/test_analyzer.py  # Direct test execution
```

**Integration Testing**:
1. Start Firebase emulators
2. Run AI service locally
3. Upload test audio to Storage emulator
4. Verify trigger execution in Firestore

## Security Considerations

**Always Gitignored**:
- `.env` files
- `project.config.json`
- `**/serviceAccountKey.json`
- `**/service-account-key.json`
- `auth_users.json`

**CORS Configuration**:
- Defined in `project.config.json` under `security.corsOrigins`
- Includes localhost for development
- Vercel URL for production web app

**Authentication Pattern**:
- Firebase Auth for user authentication
- Custom claims for role-based access (senior/caregiver)
- Bearer tokens in Authorization headers
- Token verification in `authenticateUser()` middleware

## Common Issues

**Project ID Not Found**:
- Ensure `.env` or `project.config.json` exists with valid IDs
- Run `firebase use --add` to connect Firebase project
- Check `process.env.GCP_PROJECT_ID` is set

**Storage Trigger Not Firing**:
- Verify bucket name matches in `firebase.json` (storage.bucket)
- Check file path pattern: `calls/{userId}/{seniorId}/{callId}/{file}`
- Avoid duplicate triggers on `_converted.wav` files (filtered in code)

**AI Service Connection Failed**:
- Set `CLOUD_RUN_AI_URL` environment variable in Functions config
- Use `firebase functions:config:set services.ai_url="https://..."`
- Verify AI service is deployed and accessible

**CORS Errors**:
- Update `security.corsOrigins` in `project.config.json`
- Redeploy services after configuration changes
- Check preflight OPTIONS requests

## Deployment Checklist

1. **Environment Setup**: All `YOUR_*` placeholders replaced in configs
2. **API Keys**: Gemini API key set in Cloud Run environment
3. **Service URLs**: AI service URL configured in Functions environment
4. **CORS Origins**: Production URLs added to allowed origins
5. **Firestore Rules**: Security rules deployed (`firestore.rules`)
6. **Storage Rules**: Upload permissions configured (`storage.rules`)

## Additional Resources

Weekly learning materials in `docs/`:
- `docs/week{N}_theory.md`: Theoretical concepts
- `docs/week{N}_practice.md`: Hands-on exercises
- `setup/scripts/week{N}-setup.sh`: Automated setup scripts
