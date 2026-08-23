import 'package:equatable/equatable.dart';

/// The kind of media attached to a lesson section.
enum LessonMediaType { image, audio, video, link }

/// Optional media attached to a lesson section.
class LessonMedia extends Equatable {
  /// Creates a media reference of [type] pointing at [url].
  const LessonMedia({required this.type, required this.url, this.caption});

  /// The media kind used to pick a presenter widget.
  final LessonMediaType type;

  /// The source location of the media (network URL or deep link).
  final String url;

  /// An optional human-readable caption shown below the media.
  final String? caption;

  @override
  List<Object?> get props => [type, url, caption];
}

/// A titled block of a lesson containing paragraphs and optional media.
class LessonSection extends Equatable {
  /// Creates a lesson section with a [heading] and body content.
  const LessonSection({
    required this.heading,
    this.paragraphs = const [],
    this.media,
  });

  /// The section heading rendered prominently.
  final String heading;

  /// Ordered paragraphs forming the section body.
  final List<String> paragraphs;

  /// Optional media displayed after the paragraphs.
  final LessonMedia? media;

  @override
  List<Object?> get props => [heading, paragraphs, media];
}

/// A generated lesson made of an ordered list of sections.
class Lesson extends Equatable {
  /// Creates a lesson about [topic] composed of [sections].
  const Lesson({
    required this.topic,
    required this.title,
    this.sections = const [],
  });

  /// The subject the lesson was generated for.
  final String topic;

  /// The display title of the lesson.
  final String title;

  /// Ordered sections presented top to bottom.
  final List<LessonSection> sections;

  @override
  List<Object?> get props => [topic, title, sections];
}
