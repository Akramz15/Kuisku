import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/flashcard_deck.dart';
import '../models/flashcard_item.dart';
import '../models/quiz_history.dart';
import '../models/user_profile.dart';
import 'firebase_bootstrap.dart';

class FirestoreService {
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _firestore.collection('users').doc(uid);

  CollectionReference<Map<String, dynamic>> _decksCol(String uid) =>
      _userDoc(uid).collection('decks');

  CollectionReference<Map<String, dynamic>> _cardsCol(
    String uid,
    String deckId,
  ) => _decksCol(uid).doc(deckId).collection('cards');

  CollectionReference<Map<String, dynamic>> _historiesCol(String uid) =>
      _userDoc(uid).collection('quiz_histories');

  Future<void> saveUserProfile(UserProfile profile) async {
    if (!FirebaseBootstrap.isAvailable) return;
    await _userDoc(profile.uid)
        .set(profile.toFirestore(), SetOptions(merge: true));
  }

  Future<UserProfile?> getUserProfile(String uid) async {
    if (!FirebaseBootstrap.isAvailable) return null;
    final snapshot = await _userDoc(uid).get();
    final data = snapshot.data();
    if (data == null) return null;
    return UserProfile.fromJson(data);
  }

  Future<List<FlashcardDeck>> fetchDecks(String uid) async {
    if (!FirebaseBootstrap.isAvailable) return const [];
    final snapshot = await _decksCol(uid)
        .orderBy('updatedAt', descending: true)
        .get();
    return snapshot.docs
        .map((doc) => FlashcardDeck.fromJson({...doc.data(), 'id': doc.id}))
        .toList();
  }

  Future<void> upsertDeck(String uid, FlashcardDeck deck) async {
    if (!FirebaseBootstrap.isAvailable) return;
    await _decksCol(uid)
        .doc(deck.id)
        .set(deck.toMap(), SetOptions(merge: true));
  }

  Future<void> deleteDeck(String uid, String deckId) async {
    if (!FirebaseBootstrap.isAvailable) return;
    final cardsSnapshot = await _cardsCol(uid, deckId).get();
    final batch = _firestore.batch();
    for (final doc in cardsSnapshot.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(_decksCol(uid).doc(deckId));
    await batch.commit();
  }

  Future<List<FlashcardItem>> fetchCards(String uid, String deckId) async {
    if (!FirebaseBootstrap.isAvailable) return const [];
    final snapshot = await _cardsCol(
      uid,
      deckId,
    ).orderBy('createdAt', descending: false).get();
    return snapshot.docs
        .map(
          (doc) => FlashcardItem.fromJson({
            ...doc.data(),
            'id': doc.id,
            'deckId': deckId,
          }),
        )
        .toList();
  }

  Future<void> upsertCard(String uid, FlashcardItem card) async {
    if (!FirebaseBootstrap.isAvailable) return;
    await _cardsCol(
      uid,
      card.deckId,
    ).doc(card.id).set(card.toMap(), SetOptions(merge: true));
  }

  Future<void> deleteCard(String uid, String deckId, String cardId) async {
    if (!FirebaseBootstrap.isAvailable) return;
    await _cardsCol(uid, deckId).doc(cardId).delete();
  }

  Future<List<QuizHistory>> fetchHistories(String uid) async {
    if (!FirebaseBootstrap.isAvailable) return const [];
    final snapshot = await _historiesCol(uid)
        .orderBy('completedAt', descending: true)
        .get();
    return snapshot.docs
        .map((doc) => QuizHistory.fromJson({...doc.data(), 'id': doc.id}))
        .toList();
  }

  Future<void> upsertHistory(String uid, QuizHistory history) async {
    if (!FirebaseBootstrap.isAvailable) return;
    await _historiesCol(uid)
        .doc(history.id)
        .set(history.toMap(), SetOptions(merge: true));
  }

  Future<void> deleteHistory(String uid, String historyId) async {
    if (!FirebaseBootstrap.isAvailable) return;
    await _historiesCol(uid).doc(historyId).delete();
  }
}
