import 'package:equatable/equatable.dart';

/// A practice question attached to a [LessonSection].
class Exercise extends Equatable {
  /// Creates an exercise.
  ///
  /// With an empty [options] list the exercise is open-ended and [answer]
  /// is the accepted free-form response. Otherwise it is multiple choice
  /// and [answer] must be one of the options.
  const Exercise({
    required this.prompt,
    required this.answer,
    this.options = const [],
  });

  /// The question presented to the learner.
  final String prompt;

  /// The accepted answer, either the correct option or the expected response.
  final String answer;

  /// The choices for a multiple-choice exercise; empty for open-ended ones.
  final List<String> options;

  /// Whether this exercise presents [options] instead of free-form input.
  bool get isMultipleChoice => options.isNotEmpty;

  /// Parses an exercise from a JSON object.
  factory Exercise.fromJson(Map<String, dynamic> json) {
    return Exercise(
      prompt: json['prompt'] as String? ?? '',
      answer: json['answer'] as String? ?? '',
      options: (json['options'] as List<Object?>? ?? const [])
          .whereType<String>()
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'prompt': prompt,
    'answer': answer,
    'options': options,
  };

  @override
  List<Object?> get props => [prompt, answer, options];
}
