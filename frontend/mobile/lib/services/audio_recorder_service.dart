import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:async';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

/// 오디오 녹음 서비스
/// 마이크 권한 요청, 녹음 시작/중지, 파일 저장 등을 담당
class AudioRecorderService extends ChangeNotifier {
  // 녹음 상태
  bool _isRecording = false;
  bool _isPermissionGranted = false;
  String? _currentRecordingPath;
  Duration _recordingDuration = Duration.zero;
  late Timer? _durationTimer;

  // Getter
  bool get isRecording => _isRecording;
  bool get isPermissionGranted => _isPermissionGranted;
  String? get currentRecordingPath => _currentRecordingPath;
  Duration get recordingDuration => _recordingDuration;

  /// 마이크 권한 확인 및 요청
  Future<bool> requestMicrophonePermission() async {
    try {
      final status = await Permission.microphone.request();
      
      _isPermissionGranted = status.isGranted;
      
      if (kDebugMode) {
        print('🎤 마이크 권한: ${status.isDenied ? '거부됨' : status.isDenied ? '거부됨' : '승인됨'}');
      }
      
      notifyListeners();
      return _isPermissionGranted;
    } catch (e) {
      if (kDebugMode) {
        print('❌ 권한 요청 오류: $e');
      }
      return false;
    }
  }

  /// 권한 상태 확인
  Future<void> checkPermissionStatus() async {
    final status = await Permission.microphone.status;
    _isPermissionGranted = status.isGranted;
    notifyListeners();
  }

  /// 녹음 시작
  Future<bool> startRecording() async {
    // 권한 확인
    if (!_isPermissionGranted) {
      final granted = await requestMicrophonePermission();
      if (!granted) {
        if (kDebugMode) {
          print('❌ 마이크 권한 없음');
        }
        return false;
      }
    }

    try {
      // 앱 캐시 디렉토리에서 녹음 파일 저장 경로 생성
      final directory = await getApplicationDocumentsDirectory();
      final fileName = 'recording_${DateTime.now().millisecondsSinceEpoch}.wav';
      _currentRecordingPath = '${directory.path}/$fileName';

      if (kDebugMode) {
        print('🎙️ 녹음 시작: $_currentRecordingPath');
      }

      _isRecording = true;
      _recordingDuration = Duration.zero;

      // 녹음 시간 표시 (UI 업데이트용)
      _durationTimer = Timer.periodic(const Duration(milliseconds: 100), (_) {
        _recordingDuration = _recordingDuration + const Duration(milliseconds: 100);
        notifyListeners();
      });

      notifyListeners();
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('❌ 녹음 시작 오류: $e');
      }
      _isRecording = false;
      notifyListeners();
      return false;
    }
  }

  /// 녹음 중지 및 파일 반환
  Future<String?> stopRecording() async {
    if (!_isRecording) {
      if (kDebugMode) {
        print('⚠️ 녹음 중이 아님');
      }
      return null;
    }

    try {
      _durationTimer?.cancel();
      _isRecording = false;

      final recordingPath = _currentRecordingPath;

      if (kDebugMode) {
        print('⏹️ 녹음 중지: $recordingPath');
        print('⏱️ 녹음 시간: ${_recordingDuration.inSeconds}초');
      }

      _currentRecordingPath = null;
      _recordingDuration = Duration.zero;
      notifyListeners();

      return recordingPath;
    } catch (e) {
      if (kDebugMode) {
        print('❌ 녹음 중지 오류: $e');
      }
      _isRecording = false;
      notifyListeners();
      return null;
    }
  }

  /// 녹음 취소
  Future<void> cancelRecording() async {
    if (!_isRecording) return;

    try {
      _durationTimer?.cancel();
      _isRecording = false;

      // 파일이 생성되었으면 삭제
      if (_currentRecordingPath != null) {
        final file = File(_currentRecordingPath!);
        if (await file.exists()) {
          await file.delete();
          if (kDebugMode) {
            print('🗑️ 녹음 파일 삭제됨: $_currentRecordingPath');
          }
        }
      }

      _currentRecordingPath = null;
      _recordingDuration = Duration.zero;
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print('❌ 녹음 취소 오류: $e');
      }
    }
  }

  @override
  void dispose() {
    _durationTimer?.cancel();
    super.dispose();
  }
}
