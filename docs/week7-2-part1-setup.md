# Week 7-2 Part 1: Flutter 모바일 앱 환경 설정 🚀

> **🎯 실습 목표**: Flutter 앱 개발을 위한 Firebase 환경 설정 및 백엔드 API 활성화

## 📋 **AI 코딩 가이드 - 환경 설정 단계**

### **🏗️ Phase 1: 환경 준비 (30분)**
- **1.1** Firebase 모바일 앱 등록 (15분) - 수동 작업
- **1.2** 백엔드 API 활성화 (15분)

### **🔧 Phase 2: Firebase 연결 (15분)**
- **2.1** Firebase 연결 설정 (15분)

---

# 🏗️ **Phase 1: 환경 준비**

## **1.1 Firebase 모바일 앱 등록** 📱
**⏱️ 소요 시간**: 15분 | **🎯 난이도**: ⭐⭐ | **👤 작업 유형**: 수동 작업

### **🎯 AI 작업 지침**
이 단계는 **사용자 수동 작업**이 필요합니다. AI는 다음을 수행합니다:
- 사용자에게 Firebase Console 접속 안내
- 단계별 수동 작업 가이드 제공
- 작업 완료 후 파일 검증

### **📋 작업 목표**
- Firebase Console에서 Android 앱 등록
- google-services.json 파일 다운로드
- 앱 설정 파일 배치

### **⚠️ 중요: 사용자 수동 작업 필요**
이 과정은 **AI가 자동화할 수 없으며**, **사용자가 수동으로** Firebase Console에서 진행해야 합니다.

### **📋 수동 작업 단계**

**1단계: Firebase Console 접속**
1. [Firebase Console](https://console.firebase.google.com/) 접속
2. 기존 프로젝트 선택 또는 새 프로젝트 생성
3. 프로젝트 설정 → 일반 탭으로 이동

**2단계: Android 앱 등록**
1. **"Android 앱 추가"** 버튼 클릭
2. **Android 패키지 이름**: `com.seniormhealth.app` 입력
3. **앱 닉네임**: `Senior MHealth Mobile` 입력
4. **디버그 서명 인증서 SHA-1**: (선택사항) 비워두고 진행
5. **"앱 등록"** 버튼 클릭

**3단계: google-services.json 다운로드**
1. **"google-services.json 다운로드"** 버튼 클릭
2. 파일을 `frontend/mobile/android/app/` 폴더에 저장
3. 파일명이 정확히 `google-services.json`인지 확인

### **🤖 AI 자동 검증 코드**

```bash
# AI가 수행할 검증 작업
echo "🔍 Firebase 설정 파일 검증 중..."

# google-services.json 파일 존재 확인
if [ -f "frontend/mobile/android/app/google-services.json" ]; then
    echo "✅ google-services.json 파일 존재 확인"
    ls -la frontend/mobile/android/app/google-services.json
else
    echo "❌ google-services.json 파일이 없습니다. 수동 작업을 완료해주세요."
    exit 1
fi

# 파일 내용 확인 (프로젝트 ID 검증)
echo "📋 프로젝트 ID 검증:"
grep "project_id" frontend/mobile/android/app/google-services.json
```

### **✅ AI 성공 검증 기준**
```
✓ Firebase Console에서 Android 앱 등록 완료
✓ google-services.json 파일 다운로드됨
✓ 파일이 frontend/mobile/android/app/ 위치에 배치됨
✓ 파일 내용에 올바른 project_id 포함됨
```

### **🔄 AI 다음 단계 안내**
1.1 단계 완료 후 → **1.2 백엔드 API 활성화** 진행

---

## **1.2 백엔드 API 활성화** ⚠️
**⏱️ 소요 시간**: 15분 | **🎯 난이도**: ⭐⭐⭐ | **🔥 중요도**: 🔥🔥🔥

### **🎯 AI 작업 지침**
AI는 다음을 수행합니다:
- Firebase Blaze 플랜 업그레이드 안내 (수동 작업)
- Cloud Functions 코드 검증
- API 엔드포인트 테스트
- 배포 상태 확인

### **📋 작업 목표**
- Firebase Blaze 플랜 업그레이드
- Cloud Functions API 구현 확인
- 서울 리전(asia-northeast3)에 배포
- API 엔드포인트 테스트

### **🚨 중요 사항**
- **이 단계를 건너뛰면 모바일 앱이 작동하지 않습니다**
- **경로 설정**이 가장 중요합니다
- **리전 설정**을 asia-northeast3(서울)로 반드시 지정해야 합니다
- **Firebase Blaze 플랜**(유료) 설정이 필요합니다

### **🤖 AI 자동 검증 코드**

```bash
# AI가 수행할 백엔드 검증 작업
echo "🔍 백엔드 API 상태 검증 중..."

# 1. Cloud Functions 코드 확인
echo "📋 Cloud Functions 설정 검증:"
cd backend/functions
grep -n "region.*asia-northeast3" index.js
grep -n "app.get.*health" index.js

# 2. API 엔드포인트 테스트
echo "🌐 API 엔드포인트 테스트:"
PROJECT_ID=$(grep FIREBASE_PROJECT_ID .env | cut -d'=' -f2)
curl -s "https://asia-northeast3-${PROJECT_ID}.cloudfunctions.net/api/health"

# 3. 배포 상태 확인
echo "📊 배포 상태 확인:"
firebase functions:list
```

### **✅ AI 성공 검증 기준**
```
✓ Firebase Blaze 플랜 활성화됨
✓ Cloud Functions가 asia-northeast3 리전에 배포됨
✓ API Health Check 응답 정상 (200 OK)
✓ 모든 함수가 올바른 리전에 배포됨
```

### **🔄 AI 다음 단계 안내**
1.2 단계 완료 후 → **2.1 Firebase 연결 설정** 진행

---

## **📋 상세 백엔드 API 활성화 가이드**

### **⚠️ 주의사항: 가장 흔한 실수들**

#### **1. 🔴 경로 문제 (가장 중요!)**

**❌ 잘못된 예 - Express 라우트에 /api 프리픽스 포함:**
```javascript
// ❌ 이렇게 하면 안됩니다!
app.get('/api/health', (req, res) => { ... });
// 실제 URL: /api/api/health (중복!)
```

**✅ 올바른 예 - Express 라우트에 /api 프리픽스 없이:**
```javascript
// ✅ 올바른 방법
app.get('/health', (req, res) => { ... });
// Cloud Function 이름이 'api'이므로 실제 URL: /api/health
```

**이유**: Cloud Function을 `exports.api`로 내보내면, 함수 이름 자체가 경로에 포함됩니다.
- 배포된 URL: `https://[region]-[project-id].cloudfunctions.net/api`
- Express 라우트 `/health` → 최종 URL: `/api/health` ✅
- Express 라우트 `/api/health` → 최종 URL: `/api/api/health` ❌

#### **2. 🟡 리전 설정 문제**

**❌ 잘못된 예 - 리전 지정 없음:**
```javascript
exports.api = functions.https.onRequest(app);
// → us-central1에 배포됨 (미국)
```

**✅ 올바른 예 - asia-northeast3 지정:**
```javascript
exports.api = functions.region('asia-northeast3').https.onRequest(app);
// → asia-northeast3에 배포됨 (서울)
```

#### **3. 🟠 하드코딩 문제**

**❌ 잘못된 예:**
```javascript
bucket: 'credible-runner-474101-f6.firebasestorage.app'
```

**✅ 올바른 예:**
```javascript
bucket: `${process.env.GCLOUD_PROJECT}.firebasestorage.app`
```

### **🔧 Cloud Functions 코드 구조 이해**

#### **파일: `backend/functions/index.js`**

**주요 구성요소:**

1. **필수 패키지 import**
```javascript
const express = require('express');
const cors = require('cors');  // ⚠️ 중요: cors 반드시 import 필요
const { Storage } = require('@google-cloud/storage');
const multer = require('multer');
```

2. **Express 앱 및 Storage 초기화**
```javascript
const app = express();
const storage = new Storage();

// ✅ 환경변수 사용 (하드코딩 금지!)
const bucketName = process.env.GCP_PROJECT_ID ?
  `${process.env.GCP_PROJECT_ID}.appspot.com` :
  `${process.env.GCLOUD_PROJECT}.appspot.com`;
const bucket = storage.bucket(bucketName);

// Multer 설정
const upload = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: 10 * 1024 * 1024 }  // 10MB 제한
});
```

3. **미들웨어 설정**
```javascript
app.use(cors({ origin: true, credentials: true }));
app.use(express.json());
```

4. **API 엔드포인트 예시**
```javascript
// Health Check (인증 불필요)
// ⚠️ 경로: '/health' (NOT '/api/health')
app.get('/health', (req, res) => {
  res.json({
    status: "healthy",
    timestamp: new Date().toISOString(),
    version: "1.0.0",
    service: "senior-mhealth-backend"
  });
});

// 음성 파일 업로드 (인증 필요)
// ⚠️ 경로: '/audio/upload' (NOT '/api/audio/upload')
app.post('/audio/upload', authenticateUser, upload.single('audio'), async (req, res) => {
  // 구현 내용은 index.js 참고
});
```

### **🚀 Cloud Functions 배포 가이드**

#### **1. 배포 전 체크리스트**
```bash
# 1. backend/functions 디렉토리로 이동
cd backend/functions

# 2. 필요한 패키지 설치 확인
npm install

# 3. index.js 파일에서 다음 확인:
# - cors import 포함 여부
# - region('asia-northeast3') 지정 여부
# - Express 라우트 경로에 /api 중복 없는지
# - 하드코딩된 프로젝트 ID 없는지
```

#### **2. Firebase CLI로 배포**
```bash
# Firebase 배포 (권장)
firebase deploy --only functions

# 또는 특정 함수만 배포
firebase deploy --only functions:api
```

#### **3. 배포 확인**
```bash
# 배포된 함수 목록 확인
firebase functions:list

# 모든 함수가 asia-northeast3에 배포되었는지 확인
firebase functions:list | grep asia-northeast3
```

#### **4. API 테스트**
```bash
# Health Check 테스트
PROJECT_ID=$(firebase use | grep "Now using project" | cut -d' ' -f4)
curl "https://asia-northeast3-${PROJECT_ID}.cloudfunctions.net/api/health"

# 예상 응답:
# {
#   "status": "healthy",
#   "timestamp": "2025-10-21T...",
#   "version": "1.0.0",
#   "service": "senior-mhealth-backend"
# }
```

### **🔍 배포 트러블슈팅**

#### **❌ 오류 1: "Please check billing account associated"**
- **원인**: Firebase Blaze 플랜이 활성화되지 않음
- **해결**: Firebase Console → 사용량 및 결제 → Blaze 플랜 업그레이드

#### **❌ 오류 2: "cors is not defined"**
- **원인**: cors 패키지가 설치되지 않음
- **해결**: `npm install cors` 실행

#### **❌ 오류 3: 함수가 us-central1에 배포됨**
- **원인**: region 설정이 누락됨
- **해결**: `functions.region('asia-northeast3').https.onRequest(app)` 사용

#### **❌ 오류 4: "Cannot POST /health-data"**
- **원인**: Express 라우트에 /api 프리픽스 포함
- **해결**: 라우트에서 /api 제거 (Cloud Function 이름이 이미 /api)

---

# 🔧 **Phase 2: Firebase 연결**

## **2.1 Firebase 연결 설정** 🔥
**⏱️ 소요 시간**: 15분 | **🎯 난이도**: ⭐⭐

### **🎯 AI 작업 지침**
AI는 다음을 수행합니다:
- FlutterFire CLI 설치 및 설정
- Firebase 프로젝트 연결
- 설정 파일 생성 및 검증
- 프로젝트 구조 검증

### **📋 작업 목표**
- FlutterFire CLI로 Firebase 프로젝트 연결
- Firebase 설정 파일 생성 및 확인
- 프로젝트 구조 검증

### **🤖 AI 자동 실행 코드**

```bash
# AI가 수행할 Firebase 연결 작업
echo "🔧 Firebase 연결 설정 중..."

# 1. FlutterFire CLI 설치 확인
echo "📦 FlutterFire CLI 설치 확인:"
flutterfire --version || dart pub global activate flutterfire_cli

# 2. 프로젝트 디렉터리로 이동
cd frontend/mobile

# 3. 환경 변수에서 프로젝트 ID 추출
PROJECT_ID=$(grep FIREBASE_PROJECT_ID .env | cut -d'=' -f2)
echo "🔍 사용할 Firebase 프로젝트: $PROJECT_ID"

# 4. Firebase 프로젝트 연결 (Android만)
flutterfire configure --project=$PROJECT_ID --platforms=android

# 5. 생성된 파일 확인
echo "📋 Firebase 설정 파일 검증:"
ls -la android/app/google-services.json
ls -la lib/firebase_options.dart

# 6. 프로젝트 ID 검증
echo "🔍 프로젝트 ID 검증:"
grep "project_id" android/app/google-services.json
grep "projectId" lib/firebase_options.dart
```

### **✅ AI 성공 검증 기준**
```
✓ FlutterFire CLI version 0.2.0+
✓ Created android/app/google-services.json
✓ Created lib/firebase_options.dart
✓ 프로젝트 ID가 올바르게 설정됨
```

### **🔄 AI 다음 단계 안내**
2.1 단계 완료 후 → **Part 2: 앱 빌드 및 배포** 진행

### **📋 Firebase 서비스 확인 (수동 확인 필요)**
- ✅ **Authentication**: 이메일/비밀번호 로그인 활성화
- ✅ **Firestore Database**: Native 모드로 설정
- ✅ **Cloud Storage**: 파일 업로드용
- ✅ **Cloud Messaging**: 푸시 알림용

### **🔐 보안 규칙 (이미 설정되어 있어야 함)**

**Firestore Rules**:
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // 인증된 사용자만 접근 가능
    function isAuthenticated() {
      return request.auth != null;
    }

    // 관리자 권한 체크
    function isAdmin() {
      return isAuthenticated() && request.auth.token.get('role', '') == 'admin';
    }

    // 케어기버 권한 체크
    function isCaregiver() {
      return isAuthenticated() &&
        (request.auth.token.get('role', '') == 'caregiver' || isAdmin());
    }

    // 사용자 프로필
    match /users/{userId} {
      allow read: if isAuthenticated() &&
        (request.auth.uid == userId || isAdmin());
      allow update: if isAuthenticated() &&
        request.auth.uid == userId;
      allow create: if request.auth != null && request.auth.uid == userId;
      allow delete: if isAdmin();

      // 사용자별 시니어 데이터
      match /seniors/{seniorId} {
        allow read: if isAuthenticated() && request.auth.uid == userId;
        allow write: if isAuthenticated() && request.auth.uid == userId;
        allow create: if isAuthenticated() && request.auth.uid == userId;
      }

      // 사용자별 통화 기록
      match /calls/{callId} {
        allow read: if isAuthenticated() && request.auth.uid == userId;
        allow write: if isAuthenticated() && request.auth.uid == userId;
      }

      // 사용자별 분석 결과
      match /analyses/{analysisId} {
        allow read: if isAuthenticated() && request.auth.uid == userId;
        allow write: if isAuthenticated() && request.auth.uid == userId;
      }
    }
  }
}
```

**Storage Rules**:
```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    // 인증 확인
    function isAuthenticated() {
      return request.auth != null;
    }

    // 관리자 확인
    function isAdmin() {
      return isAuthenticated() && request.auth.token.get('role', '') == 'admin';
    }

    // 케어기버 확인
    function isCaregiver() {
      return isAuthenticated() &&
        (request.auth.token.get('role', '') == 'caregiver' || isAdmin());
    }

    // 파일 크기 제한 (100MB)
    function isValidSize() {
      return request.resource.size < 100 * 1024 * 1024;
    }

    // 오디오 파일 타입 확인
    function isAudioFile() {
      return request.resource.contentType.matches('audio/.*');
    }

    // 통화 녹음 파일
    match /calls/{seniorId}/{callId}/{fileName} {
      allow read: if isAuthenticated();
      allow write: if isCaregiver() && isValidSize() && isAudioFile();
      allow delete: if isAdmin();
    }

    // 임시 업로드 폴더
    match /temp/{userId}/{fileName} {
      allow read: if isAuthenticated() && request.auth.uid == userId;
      allow write: if isAuthenticated() &&
        request.auth.uid == userId &&
        isValidSize() &&
        isAudioFile();
      allow delete: if isAuthenticated() && request.auth.uid == userId;
    }
  }
}
```

---

## **📋 Part 1 완료 체크리스트**

### **✅ 환경 설정 완료 확인**
- [ ] Firebase Console에서 Android 앱 등록 완료
- [ ] google-services.json 파일 다운로드 및 배치
- [ ] Firebase Blaze 플랜 활성화
- [ ] Cloud Functions API 배포 확인
- [ ] FlutterFire CLI 설치 및 설정
- [ ] Firebase 프로젝트 연결 완료

### **🔄 다음 단계**
Part 1 완료 후 → **Part 2: 앱 빌드 및 배포** 진행

---

## **📋 Part 1 완료 체크리스트**

### **✅ 환경 설정 완료 확인**
- [ ] Firebase Console에서 Android 앱 등록 완료
- [ ] google-services.json 파일 다운로드 및 배치
- [ ] Firebase Blaze 플랜 활성화
- [ ] Cloud Functions API 배포 확인
- [ ] FlutterFire CLI 설치 및 설정
- [ ] Firebase 프로젝트 연결 완료

### **🔄 다음 단계**
Part 1 완료 후 → **Part 2: 앱 빌드 및 배포** 진행

---

## **⚠️ 문제 해결 가이드**

### **Firebase Console 접속 문제**
- Google 계정으로 로그인 확인
- 프로젝트 권한 확인
- 브라우저 캐시 삭제 후 재시도

### **google-services.json 파일 문제**
- 파일명 정확성 확인 (대소문자 구분)
- 파일 경로 확인: `frontend/mobile/android/app/`
- 파일 내용의 프로젝트 ID 확인

### **FlutterFire CLI 설치 문제**
```bash
# FlutterFire CLI 재설치
dart pub global activate flutterfire_cli

# PATH 설정 확인 (Windows)
$env:PATH += ";$env:USERPROFILE\AppData\Local\Pub\Cache\bin"

# 설치 확인
flutterfire --version
```

### **백엔드 API 문제**
- Firebase Blaze 플랜 활성화 확인
- Cloud Functions 리전 설정 확인 (asia-northeast3)
- API 엔드포인트 테스트: `curl -s "https://asia-northeast3-{PROJECT_ID}.cloudfunctions.net/api/health"`
