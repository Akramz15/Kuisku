import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/flashcard_deck.dart';
import '../models/flashcard_item.dart';
import '../models/quiz_history.dart';
import '../models/trivia_category.dart';

class LocalDbService {
  static const String _databaseName = 'kuisku_local.db';
  static const int _databaseVersion = 3;

  static const String _tableDecks = 'decks';
  static const String _tableFlashcards = 'flashcards';
  static const String _tableHistories = 'quiz_histories';
  static const String _tableTriviaCategories = 'trivia_categories_cache';

  Database? _db;

  Future<Database> get database async {
    return _db ??= await _openDatabase();
  }

  Future<Database> _openDatabase() async {
    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, _databaseName);
    return openDatabase(
      fullPath,
      version: _databaseVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_tableDecks (
            id TEXT PRIMARY KEY,
            user_id TEXT NOT NULL,
            title TEXT NOT NULL,
            description TEXT NOT NULL,
            category TEXT NOT NULL,
            level TEXT NOT NULL DEFAULT 'Dasar',
            target_date TEXT,
            color_hex TEXT NOT NULL,
            icon_name TEXT NOT NULL,
            card_count INTEGER NOT NULL DEFAULT 0,
            mastered_count INTEGER NOT NULL DEFAULT 0,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL,
            is_synced INTEGER NOT NULL DEFAULT 1
          )
        ''');

        await db.execute('''
          CREATE TABLE $_tableFlashcards (
            id TEXT PRIMARY KEY,
            deck_id TEXT NOT NULL,
            question TEXT NOT NULL,
            answer TEXT NOT NULL,
            wrong_answers TEXT NOT NULL DEFAULT '[]',
            hint TEXT,
            is_mastered INTEGER NOT NULL DEFAULT 0,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL,
            is_synced INTEGER NOT NULL DEFAULT 1,
            FOREIGN KEY (deck_id) REFERENCES $_tableDecks(id) ON DELETE CASCADE
          )
        ''');

        await db.execute('''
          CREATE TABLE $_tableHistories (
            id TEXT PRIMARY KEY,
            user_id TEXT NOT NULL,
            title TEXT NOT NULL,
            source_type TEXT NOT NULL,
            source_id TEXT,
            category TEXT NOT NULL,
            difficulty TEXT,
            total_questions INTEGER NOT NULL,
            correct_answers INTEGER NOT NULL,
            score INTEGER NOT NULL,
            duration_seconds INTEGER NOT NULL,
            completed_at TEXT NOT NULL,
            is_synced INTEGER NOT NULL DEFAULT 1
          )
        ''');

        await db.execute('''
          CREATE TABLE $_tableTriviaCategories (
            id INTEGER PRIMARY KEY,
            name TEXT NOT NULL,
            cached_at TEXT NOT NULL
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            "ALTER TABLE $_tableFlashcards ADD COLUMN wrong_answers TEXT NOT NULL DEFAULT '[]'",
          );
        }
        if (oldVersion < 3) {
          await db.execute(
            "ALTER TABLE $_tableDecks ADD COLUMN level TEXT NOT NULL DEFAULT 'Dasar'",
          );
          await db.execute(
            'ALTER TABLE $_tableDecks ADD COLUMN target_date TEXT',
          );
        }
      },
    );
  }

  Future<List<FlashcardDeck>> getDecks(String userId) async {
    final db = await database;
    final rows = await db.query(
      _tableDecks,
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'updated_at DESC',
    );
    return rows.map(FlashcardDeck.fromSqlite).toList();
  }

  Future<void> upsertDeck(FlashcardDeck deck) async {
    final db = await database;
    await db.insert(
      _tableDecks,
      deck.toSqlite(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> upsertDecks(List<FlashcardDeck> decks) async {
    final db = await database;
    final batch = db.batch();
    for (final deck in decks) {
      batch.insert(
        _tableDecks,
        deck.toSqlite(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<void> deleteDeck(String deckId) async {
    final db = await database;
    await db.delete(_tableDecks, where: 'id = ?', whereArgs: [deckId]);
  }

  Future<List<FlashcardItem>> getCardsByDeck(String deckId) async {
    final db = await database;
    final rows = await db.query(
      _tableFlashcards,
      where: 'deck_id = ?',
      whereArgs: [deckId],
      orderBy: 'created_at ASC',
    );
    return rows.map(FlashcardItem.fromSqlite).toList();
  }

  Future<void> upsertCard(FlashcardItem card) async {
    final db = await database;
    await db.insert(
      _tableFlashcards,
      card.toSqlite(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> upsertCards(List<FlashcardItem> cards) async {
    final db = await database;
    final batch = db.batch();
    for (final card in cards) {
      batch.insert(
        _tableFlashcards,
        card.toSqlite(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<void> deleteCard(String cardId) async {
    final db = await database;
    await db.delete(_tableFlashcards, where: 'id = ?', whereArgs: [cardId]);
  }

  Future<List<QuizHistory>> getHistories(String userId) async {
    final db = await database;
    final rows = await db.query(
      _tableHistories,
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'completed_at DESC',
    );
    return rows.map(QuizHistory.fromSqlite).toList();
  }

  Future<void> upsertHistory(QuizHistory history) async {
    final db = await database;
    await db.insert(
      _tableHistories,
      history.toSqlite(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> upsertHistories(List<QuizHistory> histories) async {
    final db = await database;
    final batch = db.batch();
    for (final item in histories) {
      batch.insert(
        _tableHistories,
        item.toSqlite(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<void> deleteHistory(String historyId) async {
    final db = await database;
    await db.delete(_tableHistories, where: 'id = ?', whereArgs: [historyId]);
  }

  Future<List<TriviaCategory>> getCachedTriviaCategories({
    Duration? maxAge,
  }) async {
    final db = await database;
    final rows = await db.query(_tableTriviaCategories, orderBy: 'name ASC');
    if (rows.isEmpty) return const [];

    if (maxAge != null) {
      final cachedAt = DateTime.tryParse(
        (rows.first['cached_at'] as String?) ?? '',
      );
      if (cachedAt == null || DateTime.now().difference(cachedAt) > maxAge) {
        return const [];
      }
    }

    return rows.map(TriviaCategory.fromSqlite).toList();
  }

  Future<void> saveTriviaCategories(List<TriviaCategory> categories) async {
    final db = await database;
    final batch = db.batch();
    batch.delete(_tableTriviaCategories);
    for (final category in categories) {
      batch.insert(
        _tableTriviaCategories,
        category.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<void> clearTriviaCache() async {
    final db = await database;
    await db.delete(_tableTriviaCategories);
  }

  Future<void> clearUserData(String userId) async {
    final db = await database;
    await db.delete(_tableDecks, where: 'user_id = ?', whereArgs: [userId]);
    await db.delete(_tableHistories, where: 'user_id = ?', whereArgs: [userId]);
  }
}
