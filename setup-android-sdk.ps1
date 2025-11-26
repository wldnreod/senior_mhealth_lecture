# Android SDK 설정 스크립트

# 1. ANDROID_HOME 경로 설정
$ANDROID_HOME = "C:\Android\sdk"
$env:ANDROID_HOME = $ANDROID_HOME

# 2. AppData에 Android 디렉토리 생성 (배치 용도)
$AndroidAppData = "$env:APPDATA\Android"
if (-not (Test-Path $AndroidAppData)) {
    New-Item -ItemType Directory -Path $AndroidAppData -Force | Out-Null
}

# 3. cmdline-tools 다운로드 (Android SDK 관리 도구)
Write-Host "Android SDK commandline tools 다운로드 중..." -ForegroundColor Green
$cmdlineToolsUrl = "https://dl.google.com/android/repository/commandlinetools-win-10406996_latest.zip"
$downloadPath = "$env:TEMP\cmdline-tools.zip"

# 다운로드 (이미 있으면 스킵)
if (-not (Test-Path $downloadPath)) {
    Invoke-WebRequest -Uri $cmdlineToolsUrl -OutFile $downloadPath -UseBasicParsing
    Write-Host "다운로드 완료: $downloadPath" -ForegroundColor Green
} else {
    Write-Host "이미 다운로드됨: $downloadPath" -ForegroundColor Yellow
}

# 4. cmdline-tools 설치
Write-Host "cmdline-tools 설치 중..." -ForegroundColor Green
$extractPath = "$env:TEMP\cmdline-tools-extract"
if (Test-Path $extractPath) { Remove-Item -Recurse -Force $extractPath }
Expand-Archive -Path $downloadPath -DestinationPath $extractPath -Force

# cmdline-tools 디렉토리 구조 생성
$cmdlineDir = "$ANDROID_HOME\cmdline-tools\latest"
if (-not (Test-Path $cmdlineDir)) {
    New-Item -ItemType Directory -Path $cmdlineDir -Force | Out-Null
}

# cmdline-tools 이동
$extractedCmdline = "$extractPath\cmdlinetools"
if (Test-Path $extractedCmdline) {
    Copy-Item -Path "$extractedCmdline\*" -Destination $cmdlineDir -Recurse -Force
    Write-Host "cmdline-tools 설치 완료: $cmdlineDir" -ForegroundColor Green
}

# 5. PATH에 추가
$sdkmanager = "$cmdlineDir\bin\sdkmanager.bat"
if (Test-Path $sdkmanager) {
    Write-Host "sdkmanager 찾음: $sdkmanager" -ForegroundColor Green
    
    # sdkmanager로 SDK 컴포넌트 설치
    Write-Host "Android SDK 컴포넌트 설치 중... (약 5분 소요)" -ForegroundColor Green
    
    # yes를 여러 번 보내서 모든 라이센스 동의
    $licenses = @(
        "platforms;android-34",
        "platforms;android-36",
        "build-tools;36.1.0",
        "ndk;25.1.8937393",
        "emulator",
        "system-images;android-34;default;x86_64"
    )
    
    # 라이센스 동의 파일 생성
    $licensePath = "$ANDROID_HOME\licenses"
    if (-not (Test-Path $licensePath)) {
        New-Item -ItemType Directory -Path $licensePath -Force | Out-Null
    }
    
    @"
android-sdk-license
8933bad161af4d5b3a6f181c4d7d47acda5a2e5c
6A39E78B4A3651E5 (for various Android SDK licenses)
"@ | Out-File "$licensePath\android-sdk-license" -Encoding UTF8 -NoNewline
    
    @"
google-preview-license
84831b9409646a918e30573bab4c9c91346d8abd620
"@ | Out-File "$licensePath\google-preview-license" -Encoding UTF8 -NoNewline
    
    Write-Host "라이센스 파일 설치 완료" -ForegroundColor Green
    
    # sdkmanager로 컴포넌트 설치
    foreach ($package in $licenses) {
        Write-Host "설치 중: $package" -ForegroundColor Cyan
        & "$sdkmanager" --install "$package" --sdk_root="$ANDROID_HOME" 2>&1 | ForEach-Object { Write-Host $_ }
    }
    
    Write-Host "SDK 컴포넌트 설치 완료" -ForegroundColor Green
} else {
    Write-Host "sdkmanager를 찾을 수 없습니다" -ForegroundColor Red
}

# 6. 환경변수 영구 설정
Write-Host "환경변수 설정 중..." -ForegroundColor Green
[Environment]::SetEnvironmentVariable("ANDROID_HOME", $ANDROID_HOME, "User")
[Environment]::SetEnvironmentVariable("ANDROID_SDK_ROOT", $ANDROID_HOME, "User")

# 7. PATH에 Android tools 추가
$currentPath = [Environment]::GetEnvironmentVariable("PATH", "User")
$androidPaths = @(
    "$ANDROID_HOME\emulator",
    "$ANDROID_HOME\cmdline-tools\latest\bin",
    "$ANDROID_HOME\platform-tools",
    "$ANDROID_HOME\tools\bin"
)

foreach ($path in $androidPaths) {
    if ($currentPath -notcontains $path) {
        $currentPath = "$path;$currentPath"
    }
}

[Environment]::SetEnvironmentVariable("PATH", $currentPath, "User")

Write-Host "`n=== 설정 완료 ===" -ForegroundColor Green
Write-Host "ANDROID_HOME: $ANDROID_HOME" -ForegroundColor Yellow
Write-Host "`n다음 명령어로 설정 검증하세요:" -ForegroundColor Cyan
Write-Host "flutter doctor -v" -ForegroundColor White

# 환경변수 즉시 적용
$env:ANDROID_HOME = $ANDROID_HOME
$env:ANDROID_SDK_ROOT = $ANDROID_HOME
