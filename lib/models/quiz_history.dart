import 'package:cloud_firestore/cloud_firestore.dart';

class QuizHistory {
  const QuizHistory({
    required this.id,
    required this.userId,
    required this.title,
    required this.sourceType,
    this.sourceId,
    required this.category,
    this.difficulty,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.score,
    required this.durationSeconds,
    required this.completedAt,
    this.isSynced = true,
  });

  final String id;
  final String userId;
  final String title;
  final String sourceType;
  final String? sourceId;
  final String category;
  final String? difficulty;
  final int totalQuestions;
  final int correctAnswers;
  final int score;
  final int durationSeconds;
  final DateTime completedAt;
  final bool isSynced;

  bool get isTrivia => sourceType == 'trivia';

  factory QuizHistory.fromJson(Map<String, dynamic> json) {
    return QuizHistory(
      id: (json['id'] as String?) ?? '',
      userId: (json['userId'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      sourceType: (json['sourceType'] as String?) ?? 'deck',
      sourceId: json['sourceId'] as String?,
      category: (json['category'] as String?) ?? 'Umum',
      difficulty: json['difficulty'] as String?,
      totalQuestions: (json['totalQuestions'] as num?)?.toInt() ?? 0,
      correctAnswers: (json['correctAnswers'] as num?)?.toInt() ?? 0,
      score: (json['score'] as num?)?.toInt() ?? 0,
      durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 0,
      completedAt: _parseDate(json['completedAt']),
      isSynced: true,
    );
  }

  factory QuizHistory.fromSqlite(Map<String, dynamic> map) {
    return QuizHistory(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      title: map['title'] as String,
      sourceType: map['source_type'] as String,
      sourceId: map['source_id'] as String?,
      category: map['category'] as String,
      difficulty: map['difficulty'] as String?,
      totalQuestions: (map['total_questions'] as num).toInt(),
      correctAnswers: (map['correct_answers'] as num).toInt(),
      score: (map['score'] as num).toInt(),
      durationSeconds: (map['duration_seconds'] as num).toInt(),
      completedAt:
          DateTime.tryParse(map['completed_at'] as String) ?? DateTime.now(),
      isSynced: ((map['is_synced'] as num?)?.toInt() ?? 1) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'sourceType': sourceType,
      'sourceId': sourceId,
      'category': category,
      'difficulty': difficulty,
      'totalQuestions': totalQuestions,
      'correctAnswers': correctAnswers,
      'score': score,
      'durationSeconds': durationSeconds,
      'completedAt': Timestamp.fromDate(completedAt),
    };
  }

  Map<String, dynamic> toSqlite() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'source_type': sourceType,
      'source_id': sourceId,
      'category': category,
      'difficulty': difficulty,
      'total_questions': totalQuestions,
      'correct_answers': correctAnswers,
      'score': score,
      'duration_seconds': durationSeconds,
      'completed_at': completedAt.toIso8601String(),
      'is_synced': isSynced ? 1 : 0,
    };
  }

  QuizHistory copyWith({bool? isSynced}) {
    return QuizHistory(
      id: id,
      userId: userId,
      title: title,
      sourceType: sourceType,
      sourceId: sourceId,
      category: category,
      difficulty: difficulty,
      totalQuestions: totalQuestions,
      correctAnswers: correctAnswers,
      score: score,
      durationSeconds: durationSeconds,
      completedAt: completedAt,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  static DateTime _parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }
}
