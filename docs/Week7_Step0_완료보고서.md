# Week 7 Step 0 완료 보고서

**날짜**: 2025-10-21
**프로젝트**: Senior MHealth Lecture
**완료 항목**: FCM 알림 시스템 구현 + Express API 활성화

---

## 📋 완료된 작업 요약

### 1. FCM 알림 시스템 구현 ✅

#### 1.1 FCM 토큰 등록 API
- **함수**: `registerFCMToken`
- **리전**: asia-northeast3 (서울)
- **URL**: `https://asia-northeast3-credible-runner-474101-f6.cloudfunctions.net/registerFCMToken`
- **메서드**: POST
- **요청 Body**:
```json
{
  "userId": "string (required)",
  "token": "string (required)",
  "platform": "string (optional, default: 'unknown')",
  "email": "string (optional)"
}
```
- **응답 예시**:
```json
{
  "success": true,
  "message": "Token registered successfully",
  "userId": "user-123"
}
```

#### 1.2 FCM 알림 헬퍼 함수
- **함수**: `sendAnalysisCompleteNotification`
- **위치**: `backend/functions/index.js` (lines 428-512)
- **기능**:
  - AI 음성 분석 완료 시 자동 FCM 알림 전송
  - 만료된 토큰 자동 삭제
  - Android/iOS 플랫폼별 알림 설정

#### 1.3 processVoiceFile 통합
- **변경 위치**: `backend/functions/index.js` (lines 229-231)
- **동작 흐름**:
  1. 음성 파일 업로드 → Storage Trigger
  2. AI 분석 요청 (Google AI Studio API)
  3. 분석 결과 Firestore 저장
  4. **FCM 알림 전송** ← 새로 추가됨

---

### 2. Week 7 Express API 구현 ✅

#### 2.1 통합 API 엔드포인트
- **함수**: `api`
- **리전**: asia-northeast3 (서울)
- **Base URL**: `https://asia-northeast3-credible-runner-474101-f6.cloudfunctions.net/api`

#### 2.2 제공 엔드포인트

##### 1) Health Check
```
GET /health
```
**응답 예시**:
```json
{
  "status": "healthy",
  "timestamp": "2025-10-21T13:34:46.814Z",
  "version": "1.0.0",
  "service": "senior-mhealth-backend"
}
```

##### 2) 음성 파일 업로드
```
POST /audio/upload
Headers: Authorization: Bearer <Firebase ID Token>
Content-Type: multipart/form-data
```
**요청 Body**:
- `audio`: File (required, max 10MB)
- `seniorId`: string (optional, default: 'default')

**응답 예시**:
```json
{
  "success": true,
  "callId": "call_1729513234567_xyz123",
  "storagePath": "calls/userId/seniorId/callId/filename.wav",
  "message": "파일 업로드 성공"
}
```

##### 3) 건강 데이터 생성
```
POST /health-data
Headers: Authorization: Bearer <Firebase ID Token>
Content-Type: application/json
```
**요청 Body**:
```json
{
  "type": "heartRate | bloodPressure | steps | etc",
  "value": 75,
  "unit": "bpm",
  "timestamp": "2025-10-21T12:00:00Z" (optional)
}
```
**응답 예시**:
```json
{
  "success": true,
  "id": "healthData_doc_id",
  "data": {
    "userId": "user-123",
    "type": "heartRate",
    "value": 75,
    "unit": "bpm",
    "timestamp": "Firestore Timestamp"
  }
}
```

##### 4) 건강 데이터 조회
```
GET /health-data/:userId?type=heartRate&startDate=2025-01-01&endDate=2025-12-31
Headers: Authorization: Bearer <Firebase ID Token>
```
**응답 예시**:
```json
{
  "success": true,
  "count": 10,
  "data": [
    {
      "id": "doc_id",
      "userId": "user-123",
      "type": "heartRate",
      "value": 75,
      "unit": "bpm",
      "timestamp": "Firestore Timestamp"
    }
  ]
}
```

---

### 3. Firebase 모바일 앱 설정 ✅

#### 3.1 Android 앱 등록
- **Package Name**: `com.seniormhealth.app`
- **App ID**: `1:117743917401:android:74b0e84aea05a3acef9448`
- **설정 파일**: `frontend/mobile/android/app/google-services.json` ✅

#### 3.2 Gradle 설정
- `android/build.gradle`: Google Services classpath 추가 ✅
- `android/app/build.gradle`: Google Services plugin 적용 ✅

---

## 🔧 배포된 Cloud Functions

| 함수 이름 | 버전 | 리전 | 타입 | 트리거 |
|-----------|------|------|------|--------|
| **api** | v1 | asia-northeast3 | HTTPS | `/api/*` |
| **registerFCMToken** | v1 | asia-northeast3 | HTTPS | `/registerFCMToken` |
| **processVoiceFile** | v2 | asia-northeast3 | Storage | `object.finalized` |
| helloWorld | v2 | asia-northeast3 | HTTPS | `/helloWorld` |
| testDB | v2 | asia-northeast3 | HTTPS | `/testDB` |

---

## 📱 Flutter 모바일 앱 환경 설정

### .env 파일 설정

`frontend/mobile/.env` 파일에 다음 내용을 추가하세요:

```env
# Backend API Base URLs
API_BASE_URL=https://asia-northeast3-credible-runner-474101-f6.cloudfunctions.net/api
FCM_REGISTER_URL=https://asia-northeast3-credible-runner-474101-f6.cloudfunctions.net/registerFCMToken
AI_SERVICE_URL=https://ai-service-117743917401.asia-northeast3.run.app

# Firebase Project
FIREBASE_PROJECT_ID=credible-runner-474101-f6
FIREBASE_STORAGE_BUCKET=credible-runner-474101-f6.appspot.com

# Region
GCP_REGION=asia-northeast3
```

### Flutter 앱에서 사용 방법

```dart
import 'package:flutter_dotenv/flutter_dotenv.dart';

// 초기화 (main.dart)
await dotenv.load(fileName: ".env");

// 사용 예시
final apiBaseUrl = dotenv.env['API_BASE_URL'];
final response = await http.get(Uri.parse('$apiBaseUrl/health'));
```

---

## ✅ 테스트 완료 항목

### Backend API 테스트
- ✅ Health Check: 정상 응답
- ✅ FCM 토큰 등록: Firestore 저장 확인
- ✅ 인증 미들웨어: 토큰 없을 시 401 오류 정상 반환
- ✅ 모든 함수 asia-northeast3 리전 배포 확인

### 예상되는 동작 흐름
1. **사용자 로그인** → Firebase Auth 토큰 발급
2. **FCM 토큰 획득** → `registerFCMToken` API 호출
3. **음성 파일 업로드** → `/api/audio/upload` 호출
4. **AI 분석 자동 실행** → processVoiceFile Storage Trigger
5. **FCM 알림 수신** → 모바일 앱 포그라운드/백그라운드 알림 표시
6. **건강 데이터 CRUD** → `/api/health-data` 엔드포인트 사용

---

## ⚠️ 주의사항 및 위험 요소

### 1. Firebase 결제 (Blaze 플랜)
- **현황**: Blaze 플랜으로 업그레이드 완료
- **무료 할당량**: Cloud Functions 200만 호출/월
- **모니터링 필요**: Firebase Console > 사용량 및 결제 > 매월 확인

### 2. FCM 토큰 관리
- **만료 토큰**: 자동 삭제 로직 구현됨
- **보안**: FCM 토큰은 민감 정보 아님 (서버 측에서만 사용)
- **갱신**: `onTokenRefresh` 리스너로 자동 갱신 (fcm_service.dart:61-65)

### 3. API 인증
- **필수**: Firebase ID Token 필요 (Authorization 헤더)
- **토큰 만료**: 1시간 후 자동 만료 → Flutter에서 자동 갱신 필요
- **예외**: Health Check, FCM 토큰 등록은 인증 불필요

### 4. 리전 설정
- **중요**: 모든 함수가 asia-northeast3(서울)에 배포되어야 함
- **지연 시간**: 서울 리전 사용으로 한국 사용자 대기 시간 최소화
- **확인 명령**: `firebase functions:list --project credible-runner-474101-f6`

### 5. CORS 설정
- **현재 설정**: 모든 origin 허용 (`origin: true`)
- **프로덕션 권장**: 특정 도메인만 허용
```javascript
cors({
  origin: ['https://yourdomain.com', 'https://app.yourdomain.com'],
  credentials: true
})
```

### 6. 파일 업로드 제한
- **최대 크기**: 10MB (multer 설정)
- **허용 형식**: 모든 MIME 타입 (개선 권장)
- **권장 수정**:
```javascript
const upload = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: 10 * 1024 * 1024 },
  fileFilter: (req, file, cb) => {
    // 음성 파일만 허용
    if (file.mimetype.startsWith('audio/')) {
      cb(null, true);
    } else {
      cb(new Error('음성 파일만 업로드 가능합니다'), false);
    }
  }
});
```

---

## 🚀 다음 단계 (Week 7 Step 1, 2, 3...)

### Step 1: Flutter 앱 - 사용자 인증 UI
- [ ] 로그인/회원가입 화면 구현
- [ ] Firebase Auth 통합
- [ ] 인증 상태 관리 (Provider/Riverpod)

### Step 2: Flutter 앱 - FCM 통합
- [ ] FCM 초기화 및 토큰 등록
- [ ] 포그라운드/백그라운드 알림 처리
- [ ] 알림 탭 시 화면 전환

### Step 3: Flutter 앱 - 음성 녹음 및 업로드
- [ ] 음성 녹음 UI 구현
- [ ] 파일 업로드 API 연동
- [ ] 업로드 진행 상태 표시

### Step 4: Flutter 앱 - 분석 결과 조회
- [ ] 분석 결과 목록 화면
- [ ] 상세 분석 결과 화면
- [ ] 실시간 업데이트 (Firestore Snapshot)

### Step 5: Flutter 앱 - 건강 데이터 관리
- [ ] 건강 데이터 입력 폼
- [ ] 데이터 조회 및 시각화 (차트)
- [ ] 건강 데이터 CRUD 연동

---

## 📚 참고 문서

- [Firebase Cloud Functions 문서](https://firebase.google.com/docs/functions)
- [Flutter FCM 설정 가이드](https://firebase.google.com/docs/cloud-messaging/flutter/client)
- [Express.js 공식 문서](https://expressjs.com/)
- [Firebase Admin SDK](https://firebase.google.com/docs/admin/setup)

---

## 🔍 트러블슈팅

### 문제 1: FCM 토큰이 등록되지 않음
**원인**: Firebase 프로젝트 설정 불일치
**해결**: `google-services.json` 파일 재다운로드 및 package name 확인

### 문제 2: API 호출 시 401 오류
**원인**: Firebase ID Token 미포함 또는 만료
**해결**:
```dart
final user = FirebaseAuth.instance.currentUser;
final token = await user?.getIdToken();
final response = await http.post(
  Uri.parse('$apiBaseUrl/audio/upload'),
  headers: {'Authorization': 'Bearer $token'},
);
```

### 문제 3: 음성 파일 업로드 후 분석 안 됨
**원인**: Storage Trigger 실행 실패 또는 AI API 오류
**해결**:
- Firebase Console > Functions > Logs 확인
- Firestore `users/{userId}/calls/{callId}` 문서의 `analysisStatus` 필드 확인

### 문제 4: us-central1 리전에 함수 배포됨
**원인**: `functions.region()` 미지정
**해결**:
```javascript
exports.myFunction = functions.region('asia-northeast3').https.onRequest(...);
```

---

## 💾 백업 파일

- **원본 백업**: `backend/functions/index.js.backup.20251021_205612` (14KB)
- **백업 시점**: FCM 구현 시작 전
- **복원 방법**:
```bash
cp backend/functions/index.js.backup.20251021_205612 backend/functions/index.js
firebase deploy --only functions
```

---

**작성자**: Claude Code
**프로젝트**: credible-runner-474101-f6
**완료일**: 2025-10-21
