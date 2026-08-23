import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'flashcard.g.dart';

/// A single question/answer pair with optional topic tags.
@JsonSerializable(fieldRename: FieldRename.snake)
class Flashcard extends Equatable {
  const Flashcard({
    required this.question,
    required this.answer,
    this.tags = const [],
  });

  factory Flashcard.fromJson(Map<String, dynamic> json) =>
      _$FlashcardFromJson(json);

  final String question;
  final String answer;

  @JsonKey(defaultValue: [])
  final List<String> tags;

  Map<String, dynamic> toJson() => _$FlashcardToJson(this);

  @override
  List<Object?> get props => [question, answer, tags];
}
