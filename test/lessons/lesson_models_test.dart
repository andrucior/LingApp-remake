import 'package:flutter_app/features/lessons/domain/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const lesson = Lesson(
    id: 'lesson-001',
    title: 'Ordering food',
    topic: 'ordering food in Spanish',
    description: 'Learn how to order a meal.',
    difficulty: DifficultyLevel.intermediate,
    objectives: [LearningObjective(description: 'Ask for the menu politely.')],
    sections: [
      LessonSection(
        id: 'section-001',
        title: 'Key phrases',
        type: LessonSectionType.vocabulary,
        content: 'Use these words when ordering.',
        vocabulary: [
          VocabularyItem(
            term: 'la carta',
            translation: 'the menu',
            exampleSentence: '¿Me trae la carta, por favor?',
          ),
        ],
      ),
      LessonSection(
        id: 'section-002',
        title: 'Check yourself',
        type: LessonSectionType.practice,
        exercises: [
          Exercise(prompt: 'How do you say "the menu"?', answer: 'la carta'),
          Exercise(
            prompt: '"Waiter!" in Spanish:',
            answer: 'camarero',
            options: ['camarero', 'cuchara', 'cuenta'],
          ),
        ],
      ),
    ],
  );

  group('Lesson JSON', () {
    test('round-trips through toJson and fromJson', () {
      final restored = Lesson.fromJson(lesson.toJson());

      expect(restored, lesson);
      expect(
        DifficultyLevel.fromJson(restored.toJson()['difficulty'] as String?),
        DifficultyLevel.intermediate,
      );
    });

    test('parses missing fields to safe defaults', () {
      final lesson = Lesson.fromJson(const {});

      expect(lesson.id, '');
      expect(lesson.title, '');
      expect(lesson.difficulty, DifficultyLevel.beginner);
      expect(lesson.objectives, isEmpty);
      expect(lesson.sections, isEmpty);
    });
  });

  group('LessonSection JSON', () {
    test('round-trips vocabulary and exercises', () {
      final section = lesson.sections.first;
      final restored = LessonSection.fromJson(section.toJson());

      expect(restored, section);
      expect(restored.type, LessonSectionType.vocabulary);
      expect(restored.vocabulary.single.term, 'la carta');
    });
  });

  group('LessonSectionType.fromJson', () {
    test('parses known names and falls back to overview', () {
      expect(LessonSectionType.fromJson('grammar'), LessonSectionType.grammar);
      expect(
        LessonSectionType.fromJson('unknown-kind'),
        LessonSectionType.overview,
      );
      expect(LessonSectionType.fromJson(null), LessonSectionType.overview);
    });
  });

  group('Exercise', () {
    test('is multiple choice only when options are present', () {
      const open = Exercise(prompt: 'Say hello', answer: 'hola');
      const choice = Exercise(
        prompt: 'Say hello',
        answer: 'hola',
        options: ['adiós', 'hola'],
      );

      expect(open.isMultipleChoice, isFalse);
      expect(choice.isMultipleChoice, isTrue);
    });

    test('ignores non-string entries in options', () {
      final exercise = Exercise.fromJson({
        'prompt': 'pick one',
        'answer': 'b',
        'options': [1, 'a', null, 'b'],
      });

      expect(exercise.options, ['a', 'b']);
    });
  });
}
