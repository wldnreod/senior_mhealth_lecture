import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/audio_recorder_service.dart';
import '../services/firebase_upload_service.dart';
import 'package:uuid/uuid.dart';

class RecordingScreen extends StatefulWidget {
  final String seniorId;

  const RecordingScreen({
    super.key,
    required this.seniorId,
  });

  @override
  State<RecordingScreen> createState() => _RecordingScreenState();
}

class _RecordingScreenState extends State<RecordingScreen> {
  late String _callId;
  String? _uploadedFilePath;
  bool _isAnalyzing = false;

  @override
  void initState() {
    super.initState();
    _callId = const Uuid().v4();
    _initializeServices();
  }

  Future<void> _initializeServices() async {
    final audioService = context.read<AudioRecorderService>();
    await audioService.checkPermissionStatus();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final userId = user?.uid ?? 'unknown';

    return Scaffold(
      appBar: AppBar(
        title: const Text('통화 녹음'),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Consumer2<AudioRecorderService, FirebaseUploadService>(
          builder: (context, audioService, uploadService, _) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 녹음 상태 카드
                Card(
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        // 녹음 아이콘
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: audioService.isRecording
                                ? Colors.red.shade100
                                : Colors.grey.shade200,
                          ),
                          child: Center(
                            child: Icon(
                              audioService.isRecording
                                  ? Icons.mic
                                  : Icons.mic_none,
                              size: 50,
                              color: audioService.isRecording
                                  ? Colors.red
                                  : Colors.grey,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        // 녹음 상태 텍스트
                        Text(
                          audioService.isRecording ? '녹음 중...' : '준비됨',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color:
                                    audioService.isRecording
                                        ? Colors.red
                                        : Colors.grey,
                              ),
                        ),
                        const SizedBox(height: 10),
                        // 녹음 시간 표시
                        Text(
                          _formatDuration(audioService.recordingDuration),
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 30),

                // 업로드 진행상황
                if (uploadService.isUploading) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('업로드 진행 중...'),
                          const SizedBox(height: 10),
                          LinearProgressIndicator(
                            value: uploadService.uploadProgress,
                            minHeight: 8,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${(uploadService.uploadProgress * 100).toStringAsFixed(1)}%',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                // 분석 상태 표시
                if (_isAnalyzing)
                  Card(
                    color: Colors.blue.shade50,
                    child: const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          ),
                          SizedBox(width: 12),
                          Text('AI 분석 진행 중...'),
                        ],
                      ),
                    ),
                  ),

                // 에러 메시지
                if (uploadService.uploadError != null)
                  Card(
                    color: Colors.red.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Row(
                        children: [
                          Icon(
                            Icons.error,
                            color: Colors.red.shade700,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              uploadService.uploadError!,
                              style: TextStyle(
                                color: Colors.red.shade700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                const Spacer(),

                // 버튼 영역
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // 취소 버튼
                    if (audioService.isRecording)
                      ElevatedButton.icon(
                        onPressed: () async {
                          await audioService.cancelRecording();
                        },
                        icon: const Icon(Icons.cancel),
                        label: const Text('취소'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey,
                        ),
                      ),

                    // 녹음 시작/중지 버튼
                    ElevatedButton.icon(
                      onPressed: audioService.isRecording
                          ? () async {
                              final recordingPath =
                                  await audioService.stopRecording();
                              if (recordingPath != null &&
                                  mounted &&
                                  !uploadService.isUploading) {
                                // 즉시 업로드 시작
                                await _uploadRecording(
                                  recordingPath,
                                  userId,
                                );
                              }
                            }
                          : () async {
                              final success =
                                  await audioService.startRecording();
                              if (!success && mounted) {
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      '마이크 권한이 필요합니다',
                                    ),
                                  ),
                                );
                              }
                            },
                      icon: Icon(
                        audioService.isRecording
                            ? Icons.stop
                            : Icons.mic,
                      ),
                      label: Text(
                        audioService.isRecording
                            ? '중지'
                            : '녹음 시작',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: audioService.isRecording
                            ? Colors.red
                            : Colors.green,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _uploadRecording(
    String recordingPath,
    String userId,
  ) async {
    final uploadService = context.read<FirebaseUploadService>();

    try {
      setState(() => _isAnalyzing = true);

      final uploadedPath = await uploadService.uploadAudioFile(
        filePath: recordingPath,
        userId: userId,
        seniorId: widget.seniorId,
        callId: _callId,
      );

      if (uploadedPath != null && mounted) {
        setState(() => _uploadedFilePath = uploadedPath);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ 업로드 완료! AI 분석이 진행됩니다.'),
            duration: Duration(seconds: 3),
          ),
        );

        // 분석 완료 대기 (최대 30초)
        await _waitForAnalysis(uploadService, maxWait: 30);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ 오류: $e'),
          ),
        );
      }
    } finally {
      setState(() => _isAnalyzing = false);
      // 새 callId로 리셋
      _callId = const Uuid().v4();
    }
  }

  Future<void> _waitForAnalysis(
    FirebaseUploadService uploadService, {
    required int maxWait,
  }) async {
    final startTime = DateTime.now();

    uploadService.getCallAnalysisStream(_callId).listen((callData) {
      if (callData != null &&
          mounted &&
          callData['analysisStatus'] == 'completed') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '✅ 분석 완료! 결과 보기',
            ),
            duration: const Duration(seconds: 5),
          ),
        );
      }
    });

    // 일정 시간 후 분석 대기 종료
    await Future.delayed(Duration(seconds: maxWait));
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}
