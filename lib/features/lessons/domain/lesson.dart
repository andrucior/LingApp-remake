import 'package:equatable/equatable.dart';

/// A generated learning lesson with its title and body content.
class Lesson extends Equatable {
  const Lesson({required this.id, required this.title, required this.content});

  final String id;
  final String title;
  final String content;

  @override
  List<Object> get props => [id, title, content];
}
