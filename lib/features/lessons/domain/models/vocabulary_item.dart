import 'package:equatable/equatable.dart';

/// A single vocabulary entry taught within a [LessonSection].
class VocabularyItem extends Equatable {
  /// Creates a vocabulary entry.
  const VocabularyItem({
    required this.term,
    required this.translation,
    this.exampleSentence,
  });

  /// The word or phrase in the target language.
  final String term;

  /// The meaning of [term] in the learner's language.
  final String translation;

  /// An optional sentence demonstrating the usage of [term].
  final String? exampleSentence;

  /// Parses a vocabulary item from a JSON object.
  factory VocabularyItem.fromJson(Map<String, dynamic> json) {
    return VocabularyItem(
      term: json['term'] as String? ?? '',
      translation: json['translation'] as String? ?? '',
      exampleSentence: json['exampleSentence'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'term': term,
    'translation': translation,
    'exampleSentence': exampleSentence,
  };

  @override
  List<Object?> get props => [term, translation, exampleSentence];
}
