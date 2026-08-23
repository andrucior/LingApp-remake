import 'package:flutter/foundation.dart';

import '../data/flashcard_repository.dart';
import '../domain/flashcard.dart';

/// Lifecycle of generated flashcard data held by [FlashcardProvider].
enum FlashcardGenerationStatus { initial, loading, success, failure }

/// Holds AI-generated flashcards plus their loading and error state.
///
/// The provider is isolated from other feature state: it only touches the
/// flashcard repository and exposes the generated results to the UI.
class FlashcardProvider extends ChangeNotifier {
  /// Creates a provider that loads generated cards through the repository.
  FlashcardProvider({required this._repository});

  final FlashcardRepository _repository;

  FlashcardGenerationStatus _status = FlashcardGenerationStatus.initial;
  List<Flashcard> _cards = const [];
  String? _errorMessage;

  /// Current lifecycle status of the generated cards.
  FlashcardGenerationStatus get status => _status;

  /// Generated (or fetched) flashcards; empty until loaded or published.
  List<Flashcard> get cards => List.unmodifiable(_cards);

  /// Description of the last failure, or `null` when there is none.
  String? get errorMessage => _errorMessage;

  /// Whether a load or generation is currently in flight.
  bool get isLoading => _status == FlashcardGenerationStatus.loading;

  /// Whether the last operation failed.
  bool get hasError => _status == FlashcardGenerationStatus.failure;

  /// Fetches stored cards through the repository.
  Future<void> load() async {
    _status = FlashcardGenerationStatus.loading;
    _errorMessage = null;
    notifyListeners();
    try {
      _cards = await _repository.fetch();
      _status = FlashcardGenerationStatus.success;
    } catch (error) {
      _errorMessage = error.toString();
      _status = FlashcardGenerationStatus.failure;
    }
    notifyListeners();
  }

  /// Replaces the current cards with freshly generated ones.
  void publishGenerated(List<Flashcard> cards) {
    _cards = List.of(cards);
    _errorMessage = null;
    _status = FlashcardGenerationStatus.success;
    notifyListeners();
  }

  /// Appends a single generated card to the current set.
  void addGenerated(Flashcard card) {
    _cards = [..._cards, card];
    _errorMessage = null;
    if (_status != FlashcardGenerationStatus.loading) {
      _status = FlashcardGenerationStatus.success;
    }
    notifyListeners();
  }

  /// Records a generation failure with a user-facing [message].
  void reportError(String message) {
    _errorMessage = message;
    _status = FlashcardGenerationStatus.failure;
    notifyListeners();
  }
}
