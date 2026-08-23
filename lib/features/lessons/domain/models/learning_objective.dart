import 'package:equatable/equatable.dart';

/// A skill or piece of knowledge the learner is expected to gain from a lesson.
class LearningObjective extends Equatable {
  /// Creates an objective with a single-sentence [description].
  const LearningObjective({required this.description});

  /// What the learner should be able to do after completing the lesson.
  final String description;

  /// Parses an objective from a JSON object.
  factory LearningObjective.fromJson(Map<String, dynamic> json) {
    return LearningObjective(description: json['description'] as String? ?? '');
  }

  Map<String, dynamic> toJson() => {'description': description};

  @override
  List<Object?> get props => [description];
}
