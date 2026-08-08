import 'package:flutter_app/features/flashcards/data/flashcard_repository.dart';
import 'package:flutter_app/features/flashcards/domain/flashcard.dart';
import 'package:flutter_app/features/flashcards/presentation/flashcard_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('loads cards from the repository', () async {
    final bloc = FlashcardBloc(_FakeFlashcardRepository());
    addTearDown(bloc.close);

    bloc.add(const FlashcardsRequested());

    await expectLater(
      bloc.stream,
      emitsInOrder([
        const FlashcardState(status: FlashcardStatus.loading),
        const FlashcardState(
          status: FlashcardStatus.success,
          cards: [
            Flashcard(id: '1', caption: 'hola', translation: 'hello'),
          ],
        ),
      ]),
    );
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
