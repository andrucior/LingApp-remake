import 'package:equatable/equatable.dart';

import 'difficulty_level.dart';
import 'learning_objective.dart';
import 'lesson_section.dart';

/// A generated language lesson: an ordered set of [LessonSection]s that
/// teach a topic at a given difficulty level.
class Lesson extends Equatable {
  /// Creates a lesson.
  const Lesson({
    required this.id,
    required this.title,
    required this.topic,
    required this.difficulty,
    this.description = '',
    this.objectives = const [],
    this.sections = const [],
  });

  /// A stable identifier for the lesson.
  final String id;

  /// The title shown to the learner.
  final String title;

  /// The subject the lesson teaches, e.g. `ordering food in Spanish`.
  final String topic;

  /// An optional longer introduction rendered before the first section.
  final String description;

  /// The proficiency level the content is written for.
  final DifficultyLevel difficulty;

  /// What the learner should be able to do after completing the lesson.
  final List<LearningObjective> objectives;

  /// The ordered sections that make up the lesson body.
  final List<LessonSection> sections;

  /// Parses a lesson from a JSON object.
  factory Lesson.fromJson(Map<String, dynamic> json) {
    return Lesson(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      topic: json['topic'] as String? ?? '',
      description: json['description'] as String? ?? '',
      difficulty: DifficultyLevel.fromJson(json['difficulty'] as String?),
      objectives: (json['objectives'] as List<Object?>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(LearningObjective.fromJson)
          .toList(),
      sections: (json['sections'] as List<Object?>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(LessonSection.fromJson)
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'topic': topic,
    'description': description,
    'difficulty': difficulty.toJson(),
    'objectives': objectives.map((objective) => objective.toJson()).toList(),
    'sections': sections.map((section) => section.toJson()).toList(),
  };

  @override
  List<Object?> get props => [
    id,
    title,
    topic,
    description,
    difficulty,
    objectives,
    sections,
  ];
}
