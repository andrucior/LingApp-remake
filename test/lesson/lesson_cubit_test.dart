import 'package:flutter_app/features/lesson/data/lesson_repository.dart';
import 'package:flutter_app/features/lesson/domain/lesson.dart';
import 'package:flutter_app/features/lesson/presentation/lesson_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeLessonRepository implements LessonRepository {
  _FakeLessonRepository({this.error});

  final Object? error;
  final List<String> requestedTopics = [];

  @override
  Future<Lesson> generateLesson({required String topic}) async {
    requestedTopics.add(topic);
    final failure = error;
    if (failure != null) {
      throw failure;
    }
    return Lesson(
      topic: topic,
      title: 'Lesson: $topic',
      sections: const [
        LessonSection(heading: 'Overview', paragraphs: ['About the topic.']),
        LessonSection(heading: 'Practice', paragraphs: ['Do the exercises.']),
      ],
    );
  }
}

void main() {
  group('LessonCubit', () {
    test('emits generating then ready with the generated lesson', () async {
      final repository = _FakeLessonRepository();
      final cubit = LessonCubit(repository: repository);
      addTearDown(cubit.close);

      final statuses = <LessonStatus>[];
      final subscription = cubit.stream.listen((state) {
        statuses.add(state.status);
      });

      await cubit.startGeneration(topic: 'preterite');
      await _pumpEvents();

      expect(statuses.first, LessonStatus.generating);
      expect(statuses.last, LessonStatus.ready);
      expect(repository.requestedTopics, ['preterite']);
      expect(cubit.state.lesson?.title, 'Lesson: preterite');
      expect(cubit.state.lesson?.sections, hasLength(2));
      expect(cubit.state.errorMessage, isNull);

      await subscription.cancel();
    });

    test('defaults to an empty topic when none is given', () async {
      final repository = _FakeLessonRepository();
      final cubit = LessonCubit(repository: repository);
      addTearDown(cubit.close);

      await cubit.startGeneration();

      expect(repository.requestedTopics, ['']);
    });

    test('emits failure when the repository throws', () async {
      final repository = _FakeLessonRepository(error: StateError('boom'));
      final cubit = LessonCubit(repository: repository);
      addTearDown(cubit.close);

      await cubit.startGeneration(topic: 'gustar');

      expect(cubit.state.status, LessonStatus.failure);
      expect(cubit.state.errorMessage, contains('boom'));
      expect(cubit.state.lesson, isNull);
    });
  });
}

/// Flushes pending microtasks so stream listeners observe all emissions.
Future<void> _pumpEvents() async {
  for (var i = 0; i < 20; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}
