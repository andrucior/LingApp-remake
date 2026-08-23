import 'package:flutter_app/core/models/flashcard.dart';
import 'package:flutter_app/core/repositories/flashcard_repository.dart';
import 'package:flutter_test/flutter_test.dart';

class InMemoryFlashcardRepository implements FlashcardRepository {
  final Map<String, Flashcard> _storage = {};
  var _nextId = 0;

  @override
  Future<List<Flashcard>> findAll() async => _storage.values.toList();

  @override
  Future<Flashcard?> findById(String id) async => _storage[id];

  @override
  Future<String> save(Flashcard flashcard) async {
    final id = 'card-${_nextId++}';
    _storage[id] = flashcard;
    return id;
  }

  @override
  Future<bool> delete(String id) async => _storage.remove(id) != null;
}

void main() {
  late InMemoryFlashcardRepository repository;

  setUp(() {
    repository = InMemoryFlashcardRepository();
  });

  test('starts empty', () async {
    expect(await repository.findAll(), isEmpty);
    expect(await repository.findById('missing'), isNull);
  });

  test('save stores a card under a new id', () async {
    const card = Flashcard(question: 'q', answer: 'a');

    final id = await repository.save(card);

    expect(await repository.findById(id), equals(card));
    expect(await repository.findAll(), hasLength(1));
  });

  test('delete reports whether a card was removed', () async {
    const card = Flashcard(question: 'q', answer: 'a');
    final id = await repository.save(card);

    expect(await repository.delete(id), isTrue);
    expect(await repository.delete(id), isFalse);
    expect(await repository.findById(id), isNull);
  });
}
