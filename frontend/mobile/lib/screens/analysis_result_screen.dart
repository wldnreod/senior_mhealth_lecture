import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firebase_upload_service.dart';

class AnalysisResultScreen extends StatefulWidget {
  final String callId;

  const AnalysisResultScreen({
    super.key,
    required this.callId,
  });

  @override
  State<AnalysisResultScreen> createState() => _AnalysisResultScreenState();
}

class _AnalysisResultScreenState extends State<AnalysisResultScreen> {
  @override
  Widget build(BuildContext context) {
    final uploadService = context.read<FirebaseUploadService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('분석 결과'),
        elevation: 0,
      ),
      body: StreamBuilder<Map<String, dynamic>?>(
        stream: uploadService.getCallAnalysisStream(widget.callId),
        builder: (context, snapshot) {
          // 로딩 상태
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // 데이터가 없는 경우
          if (!snapshot.hasData || snapshot.data == null) {
            return const Center(
              child: Text('분석 결과를 찾을 수 없습니다'),
            );
          }

          final callData = snapshot.data!;
          final analysisStatus = callData['analysisStatus'] ?? 'pending';
          final analysisResult = callData['analysisResult'] as Map<String, dynamic>?;

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 상태 카드
                  Card(
                    color: _getStatusColor(analysisStatus),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          Icon(
                            _getStatusIcon(analysisStatus),
                            color: Colors.white,
                            size: 32,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  '분석 상태',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _getStatusLabel(analysisStatus),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 분석 결과 (분석이 완료된 경우)
                  if (analysisStatus == 'completed' && analysisResult != null)
                    ..._buildAnalysisResults(analysisResult)
                  else if (analysisStatus == 'processing')
                    Card(
                      color: Colors.blue.shade50,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            const SizedBox(
                              width: 50,
                              height: 50,
                              child: CircularProgressIndicator(
                                strokeWidth: 3,
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'AI 분석이 진행 중입니다',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              '최대 5분 소요될 수 있습니다',
                              style: TextStyle(
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else if (analysisStatus == 'pending')
                    Card(
                      color: Colors.orange.shade50,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            Icon(
                              Icons.hourglass_empty,
                              color: Colors.orange.shade700,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                '분석 대기 중입니다',
                                style: TextStyle(
                                  color: Colors.orange.shade700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  const SizedBox(height: 24),

                  // 통화 정보
                  Text(
                    '통화 정보',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  _buildInfoRow(
                    '통화 ID',
                    widget.callId,
                  ),
                  _buildInfoRow(
                    '파일명',
                    callData['fileName'] ?? '-',
                  ),
                  _buildInfoRow(
                    '업로드 시간',
                    _formatTimestamp(callData['uploadedAt']),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  List<Widget> _buildAnalysisResults(Map<String, dynamic> analysisResult) {
    return [
      Text(
        '분석 결과',
        style: Theme.of(context).textTheme.titleLarge,
      ),
      const SizedBox(height: 12),

      // 감정 상태
      if (analysisResult.containsKey('emotional_state'))
        _buildResultCard(
          title: '감정 상태',
          content: analysisResult['emotional_state'] ?? 'N/A',
          icon: Icons.sentiment_satisfied,
          color: Colors.green,
        ),

      // 음성 분석 요약
      if (analysisResult.containsKey('summary'))
        _buildResultCard(
          title: '음성 분석 요약',
          content: analysisResult['summary'] ?? 'N/A',
          icon: Icons.description,
          color: Colors.blue,
        ),

      // 건강 요약
      if (analysisResult.containsKey('health_summary'))
        _buildResultCard(
          title: '건강 평가',
          content: analysisResult['health_summary'] ?? 'N/A',
          icon: Icons.favorite,
          color: Colors.red,
        ),

      // 전체 응답 (개발자용)
      ExpansionTile(
        title: const Text('상세 분석 결과 (JSON)'),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Text(
                analysisResult.toString(),
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ],
      ),
    ];
  }

  Widget _buildResultCard({
    required String title,
    required String content,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              content,
              style: const TextStyle(
                fontSize: 14,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 14,
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'completed':
        return Colors.green.shade500;
      case 'processing':
        return Colors.blue.shade500;
      case 'pending':
        return Colors.orange.shade500;
      case 'error':
        return Colors.red.shade500;
      default:
        return Colors.grey.shade500;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'completed':
        return Icons.check_circle;
      case 'processing':
        return Icons.hourglass_bottom;
      case 'pending':
        return Icons.schedule;
      case 'error':
        return Icons.error;
      default:
        return Icons.help;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'completed':
        return '분석 완료';
      case 'processing':
        return '분석 중';
      case 'pending':
        return '분석 대기';
      case 'error':
        return '분석 오류';
      default:
        return status;
    }
  }

  String _formatTimestamp(dynamic timestamp) {
    if (timestamp == null) return '-';
    if (timestamp is Timestamp) {
      final dateTime = timestamp.toDate();
      return '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')} '
          '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    }
    return timestamp.toString();
  }
}
