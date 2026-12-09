import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

class FlashcardItem {
  const FlashcardItem({
    required this.id,
    required this.deckId,
    required this.question,
    required this.answer,
    this.wrongAnswers = const [],
    this.hint,
    this.isMastered = false,
    required this.createdAt,
    required this.updatedAt,
    this.isSynced = true,
  });

  final String id;
  final String deckId;
  final String question;
  final String answer;
  final List<String> wrongAnswers;
  final String? hint;
  final bool isMastered;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isSynced;

  factory FlashcardItem.fromJson(Map<String, dynamic> json) {
    final rawWrong = (json['wrongAnswers'] as List<dynamic>?) ?? const [];
    return FlashcardItem(
      id: (json['id'] as String?) ?? '',
      deckId: (json['deckId'] as String?) ?? '',
      question: (json['question'] as String?) ?? '',
      answer: (json['answer'] as String?) ?? '',
      wrongAnswers: rawWrong
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList(),
      hint: json['hint'] as String?,
      isMastered: (json['isMastered'] as bool?) ?? false,
      createdAt: _parseDate(json['createdAt']),
      updatedAt: _parseDate(json['updatedAt']),
      isSynced: true,
    );
  }

  factory FlashcardItem.fromSqlite(Map<String, dynamic> map) {
    final rawWrongJson = map['wrong_answers'] as String?;
    var parsedWrong = <String>[];
    if (rawWrongJson != null && rawWrongJson.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawWrongJson) as List<dynamic>;
        parsedWrong = decoded
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toList();
      } catch (_) {}
    }

    return FlashcardItem(
      id: map['id'] as String,
      deckId: map['deck_id'] as String,
      question: map['question'] as String,
      answer: map['answer'] as String,
      wrongAnswers: parsedWrong,
      hint: map['hint'] as String?,
      isMastered: ((map['is_mastered'] as num?)?.toInt() ?? 0) == 1,
      createdAt:
          DateTime.tryParse(map['created_at'] as String) ?? DateTime.now(),
      updatedAt:
          DateTime.tryParse(map['updated_at'] as String) ?? DateTime.now(),
      isSynced: ((map['is_synced'] as num?)?.toInt() ?? 1) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'deckId': deckId,
      'question': question,
      'answer': answer,
      'wrongAnswers': wrongAnswers,
      'hint': hint,
      'isMastered': isMastered,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  Map<String, dynamic> toSqlite() {
    return {
      'id': id,
      'deck_id': deckId,
      'question': question,
      'answer': answer,
      'wrong_answers': jsonEncode(wrongAnswers),
      'hint': hint,
      'is_mastered': isMastered ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_synced': isSynced ? 1 : 0,
    };
  }

  FlashcardItem copyWith({
    String? question,
    String? answer,
    List<String>? wrongAnswers,
    String? hint,
    bool clearHint = false,
    bool? isMastered,
    DateTime? updatedAt,
    bool? isSynced,
  }) {
    return FlashcardItem(
      id: id,
      deckId: deckId,
      question: question ?? this.question,
      answer: answer ?? this.answer,
      wrongAnswers: wrongAnswers ?? this.wrongAnswers,
      hint: clearHint ? null : (hint ?? this.hint),
      isMastered: isMastered ?? this.isMastered,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  static DateTime _parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }
}
