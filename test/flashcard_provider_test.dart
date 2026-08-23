import 'package:flutter_app/features/flashcards/data/flashcard_repository.dart';
import 'package:flutter_app/features/flashcards/domain/flashcard.dart';
import 'package:flutter_app/features/flashcards/presentation/flashcard_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('load fetches cards and moves from loading to success', () async {
    final provider = FlashcardProvider(repository: _FakeFlashcardRepository());
    addTearDown(provider.dispose);

    final statuses = <FlashcardGenerationStatus>[];
    provider.addListener(() => statuses.add(provider.status));

    await provider.load();

    expect(statuses, [
      FlashcardGenerationStatus.loading,
      FlashcardGenerationStatus.success,
    ]);
    expect(provider.cards, const [
      Flashcard(id: '1', caption: 'hola', translation: 'hello'),
    ]);
  });

  test('load reports failure when the repository throws', () async {
    final provider = FlashcardProvider(
      repository: _FailingFlashcardRepository(),
    );
    addTearDown(provider.dispose);

    await provider.load();

    expect(provider.hasError, isTrue);
    expect(provider.errorMessage, isNotNull);
    expect(provider.cards, isEmpty);
  });

  test('publishGenerated replaces cards with generated results', () {
    final provider = FlashcardProvider(repository: _FakeFlashcardRepository());
    addTearDown(provider.dispose);

    var notified = 0;
    provider.addListener(() => notified++);

    provider.publishGenerated(const [
      Flashcard(id: 'g1', caption: 'gracias', translation: 'thank you'),
    ]);

    expect(provider.status, FlashcardGenerationStatus.success);
    expect(notified, 1);
    expect(provider.cards.single.id, 'g1');
  });

  test('addGenerated appends a single card', () {
    final provider = FlashcardProvider(repository: _FakeFlashcardRepository());
    addTearDown(provider.dispose);

    provider.publishGenerated(const [
      Flashcard(id: '1', caption: 'hola', translation: 'hello'),
    ]);
    provider.addGenerated(
      const Flashcard(id: '2', caption: 'adiós', translation: 'goodbye'),
    );

    expect(provider.cards.length, 2);
    expect(provider.cards.last.id, '2');
  });
}

class _FakeFlashcardRepository implements FlashcardRepository {
  @override
  Future<Flashcard> add({
    required String caption,
    required String translation,
    String? sourceLanguage,
    String? targetLanguage,
  }) async {
    return Flashcard(id: '2', caption: caption, translation: translation);
  }

  @override
  Future<List<Flashcard>> fetch() async {
    return const [Flashcard(id: '1', caption: 'hola', translation: 'hello')];
  }
}

class _FailingFlashcardRepository implements FlashcardRepository {
  @override
  Future<Flashcard> add({
    required String caption,
    required String translation,
    String? sourceLanguage,
    String? targetLanguage,
  }) async {
    throw StateError('No authenticated user.');
  }

  @override
  Future<List<Flashcard>> fetch() async {
    throw StateError('No authenticated user.');
  }
}
