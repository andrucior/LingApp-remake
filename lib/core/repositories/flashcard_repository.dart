import '../models/flashcard.dart';

/// Contract for storing and retrieving [Flashcard]s.
abstract interface class FlashcardRepository {
  /// Returns every stored flashcard, or an empty list when none exist.
  Future<List<Flashcard>> findAll();

  /// Returns the flashcard stored under [id], or `null` when absent.
  Future<Flashcard?> findById(String id);

  /// Persists [flashcard] and returns its storage identifier.
  Future<String> save(Flashcard flashcard);

  /// Deletes the flashcard stored under [id].
  ///
  /// Returns `true` when a flashcard was removed, `false` when absent.
  Future<bool> delete(String id);
}
