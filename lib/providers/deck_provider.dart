import 'package:flutter/foundation.dart';

import '../core/utils/id_generator.dart';
import '../models/flashcard_deck.dart';
import '../models/flashcard_item.dart';
import '../models/quiz_question.dart';
import '../services/firebase_bootstrap.dart';
import '../services/firestore_service.dart';
import '../services/local_db_service.dart';

class DeckProvider extends ChangeNotifier {
  DeckProvider({
    required this._localDbService,
    required this._firestoreService,
  });

  final LocalDbService _localDbService;
  final FirestoreService _firestoreService;

  List<FlashcardDeck> _decks = [];
  final Map<String, List<FlashcardItem>> _cardsByDeck = {};
  bool _isLoading = false;
  bool _isSyncing = false;
  String _searchQuery = '';
  String _selectedCategory = 'Semua';
  bool _isGridView = true;
  String? _errorMessage;

  List<FlashcardDeck> get decks => List.unmodifiable(_decks);
  bool get isLoading => _isLoading;
  bool get isSyncing => _isSyncing;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  bool get isGridView => _isGridView;
  String? get errorMessage => _errorMessage;

  int get totalCards => _decks.fold(0, (sum, d) => sum + d.cardCount);
  int get totalMastered => _decks.fold(0, (sum, d) => sum + d.masteredCount);

  List<FlashcardDeck> get filteredDecks {
    final query = _searchQuery.trim().toLowerCase();
    return _decks.where((deck) {
      final matchesCategory =
          _selectedCategory == 'Semua' ||
          deck.category.toLowerCase() == _selectedCategory.toLowerCase();
      final matchesQuery =
          query.isEmpty ||
          deck.title.toLowerCase().contains(query) ||
          deck.description.toLowerCase().contains(query) ||
          deck.category.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  FlashcardDeck? findDeckById(String deckId) {
    for (final deck in _decks) {
      if (deck.id == deckId) return deck;
    }
    return null;
  }

  List<FlashcardItem> cardsForDeck(String deckId) {
    return List.unmodifiable(_cardsByDeck[deckId] ?? const []);
  }

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void setSelectedCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void toggleViewMode() {
    _isGridView = !_isGridView;
    notifyListeners();
  }

  Future<void> loadForUser(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _decks = await _localDbService.getDecks(userId);
      for (final deck in _decks) {
        _cardsByDeck[deck.id] = await _localDbService.getCardsByDeck(deck.id);
      }
      _isLoading = false;
      notifyListeners();

      if (FirebaseBootstrap.isAvailable) {
        await syncWithCloud(userId);
      }
    } catch (_) {
      _errorMessage = 'Gagal memuat set kartu lokal.';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadCards(String userId, String deckId) async {
    final localCards = await _localDbService.getCardsByDeck(deckId);
    _cardsByDeck[deckId] = localCards;
    notifyListeners();

    if (!FirebaseBootstrap.isAvailable) return;
    try {
      final remoteCards = await _firestoreService.fetchCards(userId, deckId);
      if (remoteCards.isNotEmpty) {
        await _localDbService.upsertCards(remoteCards);
        _cardsByDeck[deckId] = await _localDbService.getCardsByDeck(deckId);
        await _recalculateDeckStats(userId, deckId);
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<FlashcardDeck> createDeck({
    required String userId,
    required String title,
    required String description,
    required String category,
    String level = 'Dasar',
    DateTime? targetDate,
    required String colorHex,
    required String iconName,
  }) async {
    final now = DateTime.now();
    var deck = FlashcardDeck(
      id: IdGenerator.next('deck'),
      userId: userId,
      title: title.trim(),
      description: description.trim(),
      category: category,
      level: level,
      targetDate: targetDate,
      colorHex: colorHex,
      iconName: iconName,
      cardCount: 0,
      masteredCount: 0,
      createdAt: now,
      updatedAt: now,
      isSynced: false,
    );

    await _localDbService.upsertDeck(deck);
    _decks = [deck, ..._decks];
    _cardsByDeck[deck.id] = [];
    notifyListeners();

    if (FirebaseBootstrap.isAvailable) {
      try {
        await _firestoreService.upsertDeck(userId, deck);
        deck = deck.copyWith(isSynced: true);
        await _localDbService.upsertDeck(deck);
        _replaceDeckInMemory(deck);
        notifyListeners();
      } catch (_) {}
    }

    return deck;
  }

  Future<FlashcardDeck> updateDeck({
    required FlashcardDeck existing,
    required String title,
    required String description,
    required String category,
    String? level,
    DateTime? targetDate,
    bool clearTargetDate = false,
    required String colorHex,
    required String iconName,
  }) async {
    var updated = existing.copyWith(
      title: title.trim(),
      description: description.trim(),
      category: category,
      level: level ?? existing.level,
      targetDate: targetDate,
      clearTargetDate: clearTargetDate,
      colorHex: colorHex,
      iconName: iconName,
      updatedAt: DateTime.now(),
      isSynced: false,
    );

    await _localDbService.upsertDeck(updated);
    _replaceDeckInMemory(updated);
    notifyListeners();

    if (FirebaseBootstrap.isAvailable) {
      try {
        await _firestoreService.upsertDeck(updated.userId, updated);
        updated = updated.copyWith(isSynced: true);
        await _localDbService.upsertDeck(updated);
        _replaceDeckInMemory(updated);
        notifyListeners();
      } catch (_) {}
    }

    return updated;
  }

  Future<void> deleteDeck(String userId, String deckId) async {
    await _localDbService.deleteDeck(deckId);
    _decks = _decks.where((d) => d.id != deckId).toList();
    _cardsByDeck.remove(deckId);
    notifyListeners();

    if (FirebaseBootstrap.isAvailable) {
      try {
        await _firestoreService.deleteDeck(userId, deckId);
      } catch (_) {}
    }
  }

  Future<FlashcardItem> createCard({
    required String userId,
    required String deckId,
    required String question,
    required String answer,
    List<String> wrongAnswers = const [],
    String? hint,
  }) async {
    final now = DateTime.now();
    final trimmedHint = hint?.trim();
    final cleanedWrong = wrongAnswers
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    var card = FlashcardItem(
      id: IdGenerator.next('card'),
      deckId: deckId,
      question: question.trim(),
      answer: answer.trim(),
      wrongAnswers: cleanedWrong,
      hint: (trimmedHint == null || trimmedHint.isEmpty) ? null : trimmedHint,
      isMastered: false,
      createdAt: now,
      updatedAt: now,
      isSynced: false,
    );

    await _localDbService.upsertCard(card);
    final list = List<FlashcardItem>.from(_cardsByDeck[deckId] ?? const [])
      ..add(card);
    _cardsByDeck[deckId] = list;
    await _recalculateDeckStats(userId, deckId);
    notifyListeners();

    if (FirebaseBootstrap.isAvailable) {
      try {
        await _firestoreService.upsertCard(userId, card);
        card = card.copyWith(isSynced: true);
        await _localDbService.upsertCard(card);
        _replaceCardInMemory(card);
        notifyListeners();
      } catch (_) {}
    }

    return card;
  }

  Future<FlashcardItem> updateCard({
    required String userId,
    required FlashcardItem existing,
    required String question,
    required String answer,
    List<String> wrongAnswers = const [],
    String? hint,
  }) async {
    final trimmedHint = hint?.trim();
    final cleanedWrong = wrongAnswers
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    var updated = existing.copyWith(
      question: question.trim(),
      answer: answer.trim(),
      wrongAnswers: cleanedWrong,
      hint: (trimmedHint == null || trimmedHint.isEmpty) ? null : trimmedHint,
      clearHint: trimmedHint == null || trimmedHint.isEmpty,
      updatedAt: DateTime.now(),
      isSynced: false,
    );

    await _localDbService.upsertCard(updated);
    _replaceCardInMemory(updated);
    await _recalculateDeckStats(userId, existing.deckId);
    notifyListeners();

    if (FirebaseBootstrap.isAvailable) {
      try {
        await _firestoreService.upsertCard(userId, updated);
        updated = updated.copyWith(isSynced: true);
        await _localDbService.upsertCard(updated);
        _replaceCardInMemory(updated);
        notifyListeners();
      } catch (_) {}
    }

    return updated;
  }

  Future<void> deleteCard({
    required String userId,
    required String deckId,
    required String cardId,
  }) async {
    await _localDbService.deleteCard(cardId);
    final list = List<FlashcardItem>.from(_cardsByDeck[deckId] ?? const [])
      ..removeWhere((c) => c.id == cardId);
    _cardsByDeck[deckId] = list;
    await _recalculateDeckStats(userId, deckId);
    notifyListeners();

    if (FirebaseBootstrap.isAvailable) {
      try {
        await _firestoreService.deleteCard(userId, deckId, cardId);
      } catch (_) {}
    }
  }

  Future<void> setCardMastered({
    required String userId,
    required FlashcardItem card,
    required bool isMastered,
  }) async {
    if (card.isMastered == isMastered) return;
    var updated = card.copyWith(
      isMastered: isMastered,
      updatedAt: DateTime.now(),
      isSynced: false,
    );

    await _localDbService.upsertCard(updated);
    _replaceCardInMemory(updated);
    await _recalculateDeckStats(userId, card.deckId);
    notifyListeners();

    if (FirebaseBootstrap.isAvailable) {
      try {
        await _firestoreService.upsertCard(userId, updated);
        updated = updated.copyWith(isSynced: true);
        await _localDbService.upsertCard(updated);
        _replaceCardInMemory(updated);
        notifyListeners();
      } catch (_) {}
    }
  }

  Future<FlashcardDeck> importTriviaAsDeck({
    required String userId,
    required String title,
    required List<QuizQuestion> questions,
  }) async {
    final deck = await createDeck(
      userId: userId,
      title: title,
      description: 'Diimpor dari Bank Soal Trivia (${questions.length} soal).',
      category: 'Trivia',
      colorHex: '#30B0C7',
      iconName: 'sparkles',
    );

    for (final q in questions) {
      final wrongChoices = q.options
          .where((option) => option != q.correctAnswer)
          .take(3)
          .toList();
      await createCard(
        userId: userId,
        deckId: deck.id,
        question: q.question,
        answer: q.correctAnswer,
        wrongAnswers: wrongChoices,
        hint: 'Kategori: ${q.category}',
      );
    }

    return findDeckById(deck.id) ?? deck;
  }

  Future<FlashcardDeck> createStarterDeck(String userId) async {
    final deck = await createDeck(
      userId: userId,
      title: 'Dasar Flutter & Dart',
      description: 'Kartu ringkas konsep inti Flutter, widget, state management, dan async Dart.',
      category: 'Pemrograman',
      colorHex: '#007AFF',
      iconName: 'code',
    );

    const starterCards = [
      (
        'Apa perbedaan StatelessWidget dan StatefulWidget?',
        'StatelessWidget bersifat statis tanpa state internal, sedangkan StatefulWidget menyimpan State yang bisa berubah saat runtime.',
        'Perhatikan kata State pada namanya',
      ),
      (
        'Apa fungsi kata kunci async dan await di Dart?',
        'Menjalankan operasi asinkron (Future) secara berurutan sehingga kode lebih mudah dibaca tanpa nested callback.',
        'Digunakan pada proses API dan database',
      ),
      (
        'Widget apa yang digunakan untuk menyusun elemen secara horizontal dan vertikal?',
        'Row untuk susunan horizontal dan Column untuk susunan vertikal.',
        'Materi Layout Dasar',
      ),
      (
        'Apa peran ChangeNotifier dalam package Provider?',
        'Menyimpan state aplikasi dan memberi tahu widget pendengar lewat notifyListeners() saat data berubah.',
        'Materi State Management',
      ),
      (
        'Perbedaan SharedPreferences dan SQLite (sqflite)?',
        'SharedPreferences menyimpan pengaturan kecil key-value, sedangkan sqflite menyimpan data terstruktur dalam tabel relasional.',
        'Materi Penyimpanan Lokal',
      ),
    ];

    for (final (q, a, hint) in starterCards) {
      await createCard(
        userId: userId,
        deckId: deck.id,
        question: q,
        answer: a,
        hint: hint,
      );
    }

    return findDeckById(deck.id) ?? deck;
  }

  Future<bool> syncWithCloud(String userId) async {
    if (!FirebaseBootstrap.isAvailable) return false;
    _isSyncing = true;
    notifyListeners();

    try {
      for (final deck in _decks) {
        if (!deck.isSynced) {
          await _firestoreService.upsertDeck(userId, deck);
          await _localDbService.upsertDeck(deck.copyWith(isSynced: true));
        }
        final cards = _cardsByDeck[deck.id] ?? const [];
        for (final card in cards) {
          if (!card.isSynced) {
            await _firestoreService.upsertCard(userId, card);
            await _localDbService.upsertCard(card.copyWith(isSynced: true));
          }
        }
      }

      final remoteDecks = await _firestoreService.fetchDecks(userId);
      if (remoteDecks.isNotEmpty) {
        await _localDbService.upsertDecks(remoteDecks);
        for (final deck in remoteDecks) {
          final remoteCards = await _firestoreService.fetchCards(
            userId,
            deck.id,
          );
          if (remoteCards.isNotEmpty) {
            await _localDbService.upsertCards(remoteCards);
          }
        }
      }

      _decks = await _localDbService.getDecks(userId);
      for (final deck in _decks) {
        _cardsByDeck[deck.id] = await _localDbService.getCardsByDeck(deck.id);
      }
      return true;
    } catch (_) {
      return false;
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  void clearMemory() {
    _decks = [];
    _cardsByDeck.clear();
    _searchQuery = '';
    _selectedCategory = 'Semua';
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> _recalculateDeckStats(String userId, String deckId) async {
    final deck = findDeckById(deckId);
    if (deck == null) return;
    final cards = _cardsByDeck[deckId] ?? const [];
    final mastered = cards.where((c) => c.isMastered).length;
    var updatedDeck = deck.copyWith(
      cardCount: cards.length,
      masteredCount: mastered,
      updatedAt: DateTime.now(),
      isSynced: false,
    );
    await _localDbService.upsertDeck(updatedDeck);
    _replaceDeckInMemory(updatedDeck);

    if (FirebaseBootstrap.isAvailable) {
      try {
        await _firestoreService.upsertDeck(userId, updatedDeck);
        updatedDeck = updatedDeck.copyWith(isSynced: true);
        await _localDbService.upsertDeck(updatedDeck);
        _replaceDeckInMemory(updatedDeck);
      } catch (_) {}
    }
  }

  void _replaceDeckInMemory(FlashcardDeck updated) {
    final index = _decks.indexWhere((d) => d.id == updated.id);
    if (index == -1) {
      _decks = [updated, ..._decks];
    } else {
      final copy = List<FlashcardDeck>.from(_decks);
      copy[index] = updated;
      copy.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      _decks = copy;
    }
  }

  void _replaceCardInMemory(FlashcardItem updated) {
    final list = List<FlashcardItem>.from(
      _cardsByDeck[updated.deckId] ?? const [],
    );
    final index = list.indexWhere((c) => c.id == updated.id);
    if (index == -1) {
      list.add(updated);
    } else {
      list[index] = updated;
    }
    _cardsByDeck[updated.deckId] = list;
  }
}
