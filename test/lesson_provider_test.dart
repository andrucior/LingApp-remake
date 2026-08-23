import 'package:flutter_app/features/lessons/domain/lesson.dart';
import 'package:flutter_app/features/lessons/presentation/lesson_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const lesson = Lesson(
    id: 'l1',
    title: 'Greetings',
    content: 'Hola means hello.',
  );

  test('starts in the initial state with no lesson', () {
    final provider = LessonProvider();
    addTearDown(provider.dispose);

    expect(provider.status, LessonGenerationStatus.initial);
    expect(provider.lesson, isNull);
    expect(provider.isLoading, isFalse);
    expect(provider.hasError, isFalse);
  });

  test('beginGeneration enters loading and clears previous results', () {
    final provider = LessonProvider();
    addTearDown(provider.dispose);

    provider.publishGenerated(lesson);
    provider.beginGeneration();

    expect(provider.isLoading, isTrue);
    expect(provider.lesson, isNull);
    expect(provider.errorMessage, isNull);
  });

  test('publishGenerated exposes the generated lesson', () {
    final provider = LessonProvider();
    addTearDown(provider.dispose);

    var notified = 0;
    provider.addListener(() => notified++);

    provider.publishGenerated(lesson);

    expect(notified, 1);
    expect(provider.status, LessonGenerationStatus.success);
    expect(provider.lesson, same(lesson));
  });

  test('reportError records the failure message', () {
    final provider = LessonProvider();
    addTearDown(provider.dispose);

    provider.reportError('generation failed');

    expect(provider.hasError, isTrue);
    expect(provider.errorMessage, 'generation failed');
    expect(provider.lesson, isNull);
  });

  test('clear resets to the initial state', () {
    final provider = LessonProvider();
    addTearDown(provider.dispose);

    provider.publishGenerated(lesson);
    provider.clear();

    expect(provider.status, LessonGenerationStatus.initial);
    expect(provider.lesson, isNull);
    expect(provider.errorMessage, isNull);
  });
}
