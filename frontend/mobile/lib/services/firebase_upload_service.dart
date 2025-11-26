import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'dart:io';

/// Firebase Storage 업로드 및 Firestore 관리 서비스
class FirebaseUploadService extends ChangeNotifier {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // 업로드 진행상황
  double _uploadProgress = 0.0;
  bool _isUploading = false;
  String? _uploadError;

  // Getter
  double get uploadProgress => _uploadProgress;
  bool get isUploading => _isUploading;
  String? get uploadError => _uploadError;

  /// 음성 파일을 Firebase Storage에 업로드
  /// 경로: calls/{userId}/{seniorId}/{callId}/{fileName}
  Future<String?> uploadAudioFile({
    required String filePath,
    required String userId,
    required String seniorId,
    required String callId,
  }) async {
    _isUploading = true;
    _uploadProgress = 0.0;
    _uploadError = null;
    notifyListeners();

    try {
      final file = File(filePath);
      if (!await file.exists()) {
        _uploadError = '파일이 존재하지 않습니다: $filePath';
        _isUploading = false;
        notifyListeners();
        return null;
      }

      // 파일명 생성 (예: 2025-11-13_143022.wav)
      final fileName =
          'call_${DateTime.now().millisecondsSinceEpoch}.wav';
      
      // Firebase Storage 경로 생성
      final uploadPath = 'calls/$userId/$seniorId/$callId/$fileName';

      if (kDebugMode) {
        print('📤 Firebase Storage 업로드 시작');
        print('   경로: $uploadPath');
        print('   파일 크기: ${(await file.length()) / (1024 * 1024)} MB');
      }

      // Storage Reference 생성
      final ref = _storage.ref(uploadPath);

      // 업로드 태스크 생성 및 진행상황 모니터링
      final uploadTask = ref.putFile(file);

      // 진행상황 모니터링
      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        final progress = snapshot.bytesTransferred / snapshot.totalBytes;
        _uploadProgress = progress;
        
        if (kDebugMode) {
          print('   진행: ${(progress * 100).toStringAsFixed(1)}%');
        }
        notifyListeners();
      });

      // 업로드 완료 대기
      await uploadTask;

      if (kDebugMode) {
        print('✅ Firebase Storage 업로드 완료');
      }

      // Firestore에 통화 메타데이터 저장
      await _saveCallMetadata(
        userId: userId,
        seniorId: seniorId,
        callId: callId,
        fileName: fileName,
        filePath: uploadPath,
      );

      _isUploading = false;
      _uploadProgress = 1.0;
      notifyListeners();

      return uploadPath;
    } catch (e) {
      _uploadError = '업로드 오류: $e';
      _isUploading = false;
      
      if (kDebugMode) {
        print('❌ 업로드 실패: $e');
      }
      notifyListeners();
      return null;
    }
  }

  /// Firestore에 통화 메타데이터 저장
  Future<void> _saveCallMetadata({
    required String userId,
    required String seniorId,
    required String callId,
    required String fileName,
    required String filePath,
  }) async {
    try {
      final callRef = _firestore
          .collection('calls')
          .doc(callId);

      await callRef.set({
        'callId': callId,
        'userId': userId,
        'seniorId': seniorId,
        'fileName': fileName,
        'filePath': filePath,
        'status': 'uploaded',
        'analysisStatus': 'pending',
        'uploadedAt': FieldValue.serverTimestamp(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (kDebugMode) {
        print('✅ Firestore 메타데이터 저장 완료');
      }
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ Firestore 저장 오류: $e');
      }
    }
  }

  /// Firestore에서 분석 결과 실시간 수신
  Stream<Map<String, dynamic>?> getCallAnalysisStream(String callId) {
    return _firestore
        .collection('calls')
        .doc(callId)
        .snapshots()
        .map((snapshot) {
      if (!snapshot.exists) {
        return null;
      }
      return snapshot.data() as Map<String, dynamic>;
    });
  }

  /// 통화 히스토리 조회
  Stream<List<Map<String, dynamic>>> getUserCallsStream(String userId) {
    return _firestore
        .collection('calls')
        .where('userId', isEqualTo: userId)
        .orderBy('uploadedAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => doc.data() as Map<String, dynamic>)
          .toList();
    });
  }
}
