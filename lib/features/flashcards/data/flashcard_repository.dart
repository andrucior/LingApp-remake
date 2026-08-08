import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../domain/flashcard.dart';

abstract interface class FlashcardRepository {
  Future<List<Flashcard>> fetch();
  Future<Flashcard> add({
    required String caption,
    required String translation,
    String? sourceLanguage,
    String? targetLanguage,
  });
}

class FirestoreFlashcardRepository implements FlashcardRepository {
  FirestoreFlashcardRepository({
    required FirebaseAuth auth,
    required FirebaseFirestore firestore,
  })  : _auth = auth,
        _firestore = firestore;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _collection {
    final user = _auth.currentUser;
    if (user == null) throw StateError('No authenticated user.');
    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('flashcards');
  }

  @override
  Future<List<Flashcard>> fetch() async {
    final snapshot = await _collection.get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      return Flashcard(
        id: doc.id,
        caption: data['caption'] as String? ?? '',
        translation: data['translation'] as String? ?? '',
      );
    }).toList(growable: false);
  }

  @override
  Future<Flashcard> add({
    required String caption,
    required String translation,
    String? sourceLanguage,
    String? targetLanguage,
  }) async {
    final data = <String, String>{
      'caption': caption,
      'translation': translation,
    };
    if (sourceLanguage != null) data['source'] = sourceLanguage;
    if (targetLanguage != null) data['target'] = targetLanguage;
    final doc = await _collection.add(data);
    return Flashcard(id: doc.id, caption: caption, translation: translation);
  }
}
