import 'package:cloud_firestore/cloud_firestore.dart';

class FlashcardDeck {
  const FlashcardDeck({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.category,
    this.level = 'Dasar',
    this.targetDate,
    required this.colorHex,
    required this.iconName,
    required this.cardCount,
    required this.masteredCount,
    required this.createdAt,
    required this.updatedAt,
    this.isSynced = true,
  });

  final String id;
  final String userId;
  final String title;
  final String description;
  final String category;
  final String level;
  final DateTime? targetDate;
  final String colorHex;
  final String iconName;
  final int cardCount;
  final int masteredCount;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isSynced;

  double get masteryProgress {
    if (cardCount <= 0) return 0;
    return (masteredCount / cardCount).clamp(0.0, 1.0);
  }

  factory FlashcardDeck.fromJson(Map<String, dynamic> json) {
    return FlashcardDeck(
      id: (json['id'] as String?) ?? '',
      userId: (json['userId'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      category: (json['category'] as String?) ?? 'Umum',
      level: (json['level'] as String?) ?? 'Dasar',
      targetDate: _parseOptionalDate(json['targetDate']),
      colorHex: (json['colorHex'] as String?) ?? '#007AFF',
      iconName: (json['iconName'] as String?) ?? 'book',
      cardCount: (json['cardCount'] as num?)?.toInt() ?? 0,
      masteredCount: (json['masteredCount'] as num?)?.toInt() ?? 0,
      createdAt: _parseDate(json['createdAt']),
      updatedAt: _parseDate(json['updatedAt']),
      isSynced: true,
    );
  }

  factory FlashcardDeck.fromSqlite(Map<String, dynamic> map) {
    final rawTarget = map['target_date'] as String?;
    return FlashcardDeck(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      title: map['title'] as String,
      description: map['description'] as String,
      category: map['category'] as String,
      level: (map['level'] as String?) ?? 'Dasar',
      targetDate: rawTarget == null ? null : DateTime.tryParse(rawTarget),
      colorHex: map['color_hex'] as String,
      iconName: map['icon_name'] as String,
      cardCount: (map['card_count'] as num).toInt(),
      masteredCount: (map['mastered_count'] as num).toInt(),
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
      'userId': userId,
      'title': title,
      'description': description,
      'category': category,
      'level': level,
      'targetDate': targetDate == null ? null : Timestamp.fromDate(targetDate!),
      'colorHex': colorHex,
      'iconName': iconName,
      'cardCount': cardCount,
      'masteredCount': masteredCount,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  Map<String, dynamic> toSqlite() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'description': description,
      'category': category,
      'level': level,
      'target_date': targetDate?.toIso8601String(),
      'color_hex': colorHex,
      'icon_name': iconName,
      'card_count': cardCount,
      'mastered_count': masteredCount,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_synced': isSynced ? 1 : 0,
    };
  }

  FlashcardDeck copyWith({
    String? title,
    String? description,
    String? category,
    String? level,
    DateTime? targetDate,
    bool clearTargetDate = false,
    String? colorHex,
    String? iconName,
    int? cardCount,
    int? masteredCount,
    DateTime? updatedAt,
    bool? isSynced,
  }) {
    return FlashcardDeck(
      id: id,
      userId: userId,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      level: level ?? this.level,
      targetDate: clearTargetDate ? null : (targetDate ?? this.targetDate),
      colorHex: colorHex ?? this.colorHex,
      iconName: iconName ?? this.iconName,
      cardCount: cardCount ?? this.cardCount,
      masteredCount: masteredCount ?? this.masteredCount,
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

  static DateTime? _parseOptionalDate(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}
