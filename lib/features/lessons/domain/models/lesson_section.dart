import 'package:equatable/equatable.dart';

import 'exercise.dart';
import 'vocabulary_item.dart';

/// The pedagogical role a [LessonSection] plays inside a [Lesson].
enum LessonSectionType {
  overview,
  vocabulary,
  grammar,
  dialogue,
  practice,
  summary;

  /// Parses a section type from its JSON name, falling back to
  /// [LessonSectionType.overview].
  static LessonSectionType fromJson(String? value) =>
      LessonSectionType.values.asNameMap()[value] ?? LessonSectionType.overview;

  /// Serializes this type to its JSON name.
  String toJson() => name;
}

/// One building block of a [Lesson], such as a vocabulary list or a
/// grammar explanation.
class LessonSection extends Equatable {
  /// Creates a lesson section.
  ///
  /// The payloads are optional so any section can be constructed; in
  /// practice [vocabulary] is populated for vocabulary sections and
  /// [exercises] for practice sections.
  const LessonSection({
    required this.id,
    required this.title,
    this.type = LessonSectionType.overview,
    this.content = '',
    this.vocabulary = const [],
    this.exercises = const [],
  });

  /// A stable identifier for the section within its lesson.
  final String id;

  /// The heading shown to the learner.
  final String title;

  /// How the section should be presented.
  final LessonSectionType type;

  /// Markdown-formatted body text: explanations, dialogue lines, notes.
  final String content;

  /// Vocabulary entries introduced by this section.
  final List<VocabularyItem> vocabulary;

  /// Practice questions attached to this section.
  final List<Exercise> exercises;

  /// Parses a lesson section from a JSON object.
  factory LessonSection.fromJson(Map<String, dynamic> json) {
    return LessonSection(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      type: LessonSectionType.fromJson(json['type'] as String?),
      content: json['content'] as String? ?? '',
      vocabulary: (json['vocabulary'] as List<Object?>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(VocabularyItem.fromJson)
          .toList(),
      exercises: (json['exercises'] as List<Object?>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(Exercise.fromJson)
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'type': type.toJson(),
    'content': content,
    'vocabulary': vocabulary.map((item) => item.toJson()).toList(),
    'exercises': exercises.map((exercise) => exercise.toJson()).toList(),
  };

  @override
  List<Object?> get props => [id, title, type, content, vocabulary, exercises];
}
