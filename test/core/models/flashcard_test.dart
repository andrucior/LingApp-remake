import 'package:flutter_app/core/models/flashcard.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('decodes a complete JSON map', () {
    final flashcard = Flashcard.fromJson({
      'question': 'What is "hello" in Spanish?',
      'answer': 'Hola',
      'tags': ['greetings', 'basics'],
    });

    expect(flashcard.question, 'What is "hello" in Spanish?');
    expect(flashcard.answer, 'Hola');
    expect(flashcard.tags, ['greetings', 'basics']);
  });

  test('defaults tags to empty when the key is missing', () {
    final flashcard = Flashcard.fromJson(const {
      'question': '2 + 2?',
      'answer': '4',
    });

    expect(flashcard.tags, isEmpty);
  });

  test('round-trips through toJson', () {
    const original = Flashcard(
      question: 'Capital of France?',
      answer: 'Paris',
      tags: ['geography'],
    );

    final decoded = Flashcard.fromJson(original.toJson());

    expect(decoded, equals(original));
  });

  test('cards with identical fields are equal', () {
    const first = Flashcard(question: 'q', answer: 'a');
    const second = Flashcard(question: 'q', answer: 'a');

    expect(first, equals(second));
  });
}
