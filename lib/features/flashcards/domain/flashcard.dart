import 'package:equatable/equatable.dart';

class Flashcard extends Equatable {
  const Flashcard({required this.id, required this.caption, required this.translation});

  final String id;
  final String caption;
  final String translation;

  @override
  List<Object> get props => [id, caption, translation];
}
