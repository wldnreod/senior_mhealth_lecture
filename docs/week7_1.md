# Week 7-1: Flutter 모바일 앱 개발 환경 설정 📱

> **🎯 목표**: Flutter 모바일 앱 개발을 위한 완전한 개발 환경 구축

## 📋 실습 개요

**총 소요 시간**: 약 60-90분
**난이도**: 초급 (환경 설정)
**준비 사항**: Windows 10/11, 안정적인 인터넷 연결

### 🚀 실습 단계
1. **Flutter SDK 설치** (15분)
2. **Android Studio 설정** (25분)
3. **Firebase 프로젝트 연결** (15분)
4. **프로젝트 환경 구성** (20분)
5. **개발 환경 검증** (10분)

---

## Step 1: Flutter SDK 설치 🚀
**소요 시간**: 15분 | **난이도**: ⭐⭐

### 🎯 이 단계에서 해야 할 일
- Flutter SDK 다운로드 및 설치
- 환경 변수 PATH 설정
- 설치 확인

### 💻 AI 실행 코드

**1단계: Flutter SDK 다운로드**
```bash
# Flutter 최신 안정 버전 다운로드
curl -o flutter_windows_stable.zip https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.16.0-stable.zip
```

**2단계: 설치 및 PATH 설정**
```powershell
# 압축 해제 (C:\flutter 폴더에)
Expand-Archive -Path flutter_windows_stable.zip -DestinationPath C:\

# PATH 환경 변수에 Flutter 추가
[Environment]::SetEnvironmentVariable("Path", $env:Path + ";C:\flutter\bin", [EnvironmentVariableTarget]::Machine)

# PowerShell 재시작 (새 터미널 열기)
```

**3단계: 설치 확인**
```bash
flutter --version
flutter doctor
```

### ✅ 성공 기준
```
Flutter 3.16.0 • channel stable
Tools • Dart 3.2.0 • DevTools 2.28.4
```

### ⚠️ 주의사항
- 관리자 권한으로 PowerShell 실행 필요
- PATH 설정 후 반드시 터미널 재시작
- 바이러스 백신이 Flutter 파일을 차단할 수 있음

---

## Step 2: Android Studio 설정 📱
**소요 시간**: 25분 | **난이도**: ⭐⭐⭐

### 🎯 이 단계에서 해야 할 일
- Android Studio 다운로드 및 설치
- Android SDK 구성 요소 설치
- SDK 라이센스 동의

### 💻 AI 실행 코드

**1단계: Android Studio 설치**
```bash
# Android Studio 다운로드 (자동화 어려움 - 수동 설치 필요)
echo "Android Studio 수동 다운로드 및 설치 필요"
echo "URL: https://developer.android.com/studio"
echo "설치 옵션: Standard Installation 선택"
```

**2단계: SDK 구성 요소 설치**
```bash
# Android SDK 라이센스 동의
flutter doctor --android-licenses
# 모든 라이센스에 'y' 입력

# SDK 경로 확인
echo $env:ANDROID_HOME
```

**3단계: Flutter Doctor 확인**
```bash
flutter doctor -v
```

### ✅ 성공 기준
```
[✓] Android toolchain - develop for Android devices (Android SDK version 34.0.0)
[✓] Android Studio (version 2024.x)
```

### ⚠️ 주의사항
- Android Studio 설치 시 "Standard Installation" 선택 필수
- SDK 다운로드는 인터넷 속도에 따라 10-20분 소요
- 라이센스 동의 시 모든 항목에 'y' 입력 필요

### 🔧 필수 SDK 구성 요소
- Android 14.0 (API 34)
- Android SDK Build-Tools (최신)
- Android SDK Command-line Tools (latest)


---

## 3. Flutter 개발 환경 검증 🔍

### 3-1. Flutter Doctor 실행

**명령어:**
```powershell
flutter doctor
```

**✅ 예상 출력 (모두 ✓):**
```
[✓] Flutter (Channel stable, 3.x.x)
[✓] Windows Version
[✓] Android toolchain - develop for Android devices
[✓] Android Studio (version 2024.x)
[✓] VS Code
[✓] Connected device
[✓] Network resources
```

### 3-2. 문제 해결

**1. Android 라이센스 경고:**
```powershell
flutter doctor --android-licenses
# 모든 라이센스에 'y' 입력
```

**2. Android SDK 경로 문제:**
```powershell
# ANDROID_HOME 확인
echo $env:ANDROID_HOME

# 올바른 경로로 설정
$env:ANDROID_HOME = "C:\Users\[사용자명]\AppData\Local\Android\Sdk"
```

**3. Android Studio 인식 안됨:**
- Android Studio를 한 번 실행하여 초기 설정 완료
- Flutter 플러그인 설치 확인

**4. Command-line tools 누락:**
- Android Studio → SDK Manager → SDK Tools 탭
- "Android SDK Command-line Tools (latest)" 체크 후 Apply

---

## Step 3: Firebase 프로젝트 연결 🔥
**소요 시간**: 15분 | **난이도**: ⭐⭐

### 🎯 이 단계에서 해야 할 일
- FlutterFire CLI 설치 및 PATH 설정
- Firebase 프로젝트 연결
- 설정 파일 생성 확인

### 💻 AI 실행 코드

**1단계: FlutterFire CLI 설치**
```bash
# FlutterFire CLI 전역 설치
dart pub global activate flutterfire_cli

# PATH에 Dart pub global bin 추가
$env:PATH += ";$env:USERPROFILE\AppData\Local\Pub\Cache\bin"
```

**2단계: Firebase 프로젝트 연결**
```bash
# 프로젝트 디렉터리로 이동
cd frontend/mobile

# Firebase 프로젝트 연결 (Android만)
flutterfire configure --project=credible-runner-474101-f6 --platforms=android
```

**3단계: 설정 확인**
```bash
# 생성된 Firebase 설정 파일 확인
ls lib/firebase_options.dart
cat lib/firebase_options.dart | head -10
```

### ✅ 성공 기준
```
✓ Firebase project configured successfully
✓ lib/firebase_options.dart file created
✓ FlutterFire CLI version 0.2.0+
```

### ⚠️ 주의사항
- PowerShell 재시작 후 flutterfire 명령 사용
- Android 플랫폼만 선택 (iOS 제외)
- 프로젝트 ID는 정확히 `credible-runner-474101-f6` 사용

---

## Step 4: 프로젝트 환경 구성 📦
**소요 시간**: 20분 | **난이도**: ⭐⭐

### 🎯 이 단계에서 해야 할 일
- Flutter 패키지 의존성 추가
- 환경 변수 파일 생성
- Android Gradle 설정 최적화

### 💻 AI 실행 코드

**1단계: pubspec.yaml 업데이트**
```yaml
# pubspec.yaml에 추가
dependencies:
  flutter_dotenv: ^5.1.0  # 환경 변수 관리

flutter:
  assets:
    - .env  # 환경 변수 파일
```

**2단계: 환경 변수 파일 생성**
```bash
# .env 파일 생성
cat > .env << 'EOF'
# Firebase Configuration
FIREBASE_PROJECT_ID=credible-runner-474101-f6
API_BASE_URL=https://asia-northeast3-credible-runner-474101-f6.cloudfunctions.net/api

# App Configuration
APP_NAME=Senior MHealth
APP_VERSION=1.0.0
PACKAGE_NAME=com.seniormhealth.app
EOF
```

**3단계: main.dart 환경 변수 초기화**
```dart
// lib/main.dart 수정
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");  // 환경 변수 로드
  await Firebase.initializeApp();
  runApp(MyApp());
}
```

**4단계: Android Gradle 최적화**
```properties
# android/gradle.properties 설정
org.gradle.jvmargs=-Xmx4G -XX:MaxMetaspaceSize=2G
android.useAndroidX=true
android.enableJetifier=false
```

**5단계: 의존성 설치**
```bash
flutter pub get
```

### ✅ 성공 기준
```
✓ pubspec.yaml 업데이트 완료
✓ .env 파일 생성됨
✓ flutter pub get 성공
✓ Gradle 설정 최적화됨
```

### ⚠️ 주의사항
- dotenv 로드는 Firebase 초기화 전에 실행
- Jetifier 비활성화는 모든 라이브러리가 AndroidX 호환일 때만 안전
- Kotlin 플러그인 버전은 2.1.0 사용## Step 5: 개발 환경 검증 ✅
**소요 시간**: 10분 | **난이도**: ⭐

### 🎯 이 단계에서 해야 할 일
- Flutter Doctor 전체 검증
- 디버그 빌드 테스트
- 환경 설정 완료 확인

### 💻 AI 실행 코드

**1단계: 전체 환경 검증**
```bash
# Flutter Doctor 상세 검사
flutter doctor -v

# Android 라이센스 최종 확인
flutter doctor --android-licenses
```

**2단계: 빌드 테스트**
```bash
# 프로젝트 디렉터리로 이동
cd frontend/mobile

# 디버그 APK 빌드 테스트
flutter build apk --debug

# 빌드 결과 확인
ls -la build/app/outputs/flutter-apk/
```

**3단계: 환경 설정 파일 검증**
```bash
# 필수 파일들 존재 확인
ls -la lib/firebase_options.dart
ls -la .env
ls -la android/app/google-services.json

# pubspec.yaml 의존성 확인
grep -A 5 "dependencies:" pubspec.yaml
```

### ✅ 성공 기준
```
[✓] Flutter (Channel stable, 3.x.x)
[✓] Android toolchain - develop for Android devices
[✓] Android Studio (version 2024.x)
[✓] VS Code
✓ Built build/app/outputs/flutter-apk/app-debug.apk
```

### ⚠️ 문제 해결
```bash
# Flutter Doctor 이슈 해결
flutter doctor --android-licenses  # 라이센스 문제
flutter clean && flutter pub get   # 의존성 문제
```

---

## 🎉 환경 설정 완료!

### 📋 최종 체크리스트
- [ ] **Step 1**: Flutter SDK 설치 및 PATH 설정
- [ ] **Step 2**: Android Studio 및 SDK 구성
- [ ] **Step 3**: Firebase 프로젝트 연결
- [ ] **Step 4**: 프로젝트 환경 구성
- [ ] **Step 5**: 개발 환경 검증

### 🚀 다음 단계
환경 설정이 완료되었습니다! 이제 **Week 7-2**에서 실제 APK 빌드와 배포를 진행합니다.

### 💡 핵심 포인트
- **Flutter SDK**: 모바일 앱 개발 프레임워크
- **Android Studio**: Android 개발 도구 및 에뮬레이터
- **Firebase**: 백엔드 서비스 연결
- **환경 변수**: 설정값 관리
- **Gradle 최적화**: 빌드 성능 향상

---
