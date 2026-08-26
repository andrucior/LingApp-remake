import '../domain/lesson.dart';

/// Contract for producing structured lessons for presentation.
abstract interface class LessonRepository {
  /// Generates a [Lesson] about [topic].
  Future<Lesson> generateLesson({required String topic});
}

/// Placeholder [LessonRepository] that returns a structured sample lesson.
///
/// The backend lesson endpoint is not available yet; this implementation
/// keeps the UI fully functional and will be replaced by the real
/// generator once the API exists.
class SampleLessonRepository implements LessonRepository {
  const SampleLessonRepository();

  @override
  Future<Lesson> generateLesson({required String topic}) async {
    final title = topic.isEmpty ? 'Getting started' : 'Lesson: $topic';
    return Lesson(
      topic: topic,
      title: title,
      sections: [
        LessonSection(
          heading: 'Overview',
          paragraphs: [
            'This sample lesson introduces $topic with a short overview.',
            'Each section can contain several paragraphs of explanations.',
          ],
        ),
        const LessonSection(
          heading: 'Key vocabulary',
          paragraphs: [
            'Vocabulary items are listed here so they are easy to review.',
          ],
        ),
        LessonSection(
          heading: 'Example dialogue',
          paragraphs: ['A short dialogue demonstrates $topic in context.'],
        ),
        LessonSection(
          heading: 'Practice',
          paragraphs: ['Finish by practising what you learned about $topic.'],
        ),
      ],
    );
  }
}
