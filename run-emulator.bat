@echo off
REM 에뮬레이터 및 ADB 설정 스크립트

REM Flutter의 내장 SDK manager를 사용하여 에뮬레이터 부팅 및 앱 실행

echo.
echo =================================
echo Android 에뮬레이터 시작 및 앱 설치
echo =================================
echo.

REM 1. Flutter 경로 설정
set "FLUTTER_PATH=C:\flutter"
set "PATH=%FLUTTER_PATH%\bin;%PATH%"

REM 2. 에뮬레이터 실행 (백그라운드에서)
echo [1/3] 에뮬레이터 시작 중...
start "" "%FLUTTER_PATH%\bin\flutter.bat" emulators --launch Medium_Phone_API_36.1

REM 3. 에뮬레이터가 부팅될 때까지 대기 (60초)
echo [2/3] 에뮬레이터 부팅 대기 중 (60초)...
timeout /t 60 /nobreak

REM 4. Flutter run으로 앱 설치 및 실행
echo [3/3] 앱을 에뮬레이터에 설치 중...
cd /d "C:\senior_mhealth_lecture\frontend\mobile"
call "%FLUTTER_PATH%\bin\flutter.bat" run

pause
