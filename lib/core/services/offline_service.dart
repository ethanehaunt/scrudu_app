import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

const _kPendingKey = 'offline_pending_submissions';

class PendingSubmission {
  final String examId;
  final String studentId;
  final String attemptId; // empty if startAttempt never completed
  final int score;
  final int totalMarks;
  final double percentage;
  final String submittedAt;
  final List<Map<String, dynamic>> answers;

  const PendingSubmission({
    required this.examId,
    required this.studentId,
    required this.attemptId,
    required this.score,
    required this.totalMarks,
    required this.percentage,
    required this.submittedAt,
    required this.answers,
  });

  Map<String, dynamic> toJson() => {
        'examId': examId,
        'studentId': studentId,
        'attemptId': attemptId,
        'score': score,
        'totalMarks': totalMarks,
        'percentage': percentage,
        'submittedAt': submittedAt,
        'answers': answers,
      };

  factory PendingSubmission.fromJson(Map<String, dynamic> json) =>
      PendingSubmission(
        examId: json['examId'] as String,
        studentId: json['studentId'] as String,
        attemptId: json['attemptId'] as String,
        score: json['score'] as int,
        totalMarks: json['totalMarks'] as int,
        percentage: (json['percentage'] as num).toDouble(),
        submittedAt: json['submittedAt'] as String,
        answers: (json['answers'] as List)
            .cast<Map<String, dynamic>>(),
      );
}

class OfflineService {
  static Future<List<PendingSubmission>> getPending() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kPendingKey);
    if (raw == null) return [];
    final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    return list.map(PendingSubmission.fromJson).toList();
  }

  static Future<void> queue(PendingSubmission submission) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = await getPending();
    existing.add(submission);
    await prefs.setString(
        _kPendingKey, jsonEncode(existing.map((s) => s.toJson()).toList()));
  }

  static Future<void> remove(String attemptId, String examId) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = await getPending();
    existing.removeWhere(
        (s) => s.attemptId == attemptId && s.examId == examId);
    await prefs.setString(
        _kPendingKey, jsonEncode(existing.map((s) => s.toJson()).toList()));
  }

  static Future<bool> hasPending() async {
    final list = await getPending();
    return list.isNotEmpty;
  }
}
