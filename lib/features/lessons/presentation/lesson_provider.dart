import 'package:flutter/foundation.dart';

import '../domain/lesson.dart';

/// Lifecycle of the generated lesson held by [LessonProvider].
enum LessonGenerationStatus { initial, loading, success, failure }

/// Holds the AI-generated lesson plus its loading and error state.
///
/// The provider is isolated from other feature state: generators publish
/// their results here and the UI listens, with no cross-feature coupling.
class LessonProvider extends ChangeNotifier {
  LessonGenerationStatus _status = LessonGenerationStatus.initial;
  Lesson? _lesson;
  String? _errorMessage;

  /// Current lifecycle status of the generated lesson.
  LessonGenerationStatus get status => _status;

  /// The generated lesson, or `null` before one is published.
  Lesson? get lesson => _lesson;

  /// Description of the last failure, or `null` when there is none.
  String? get errorMessage => _errorMessage;

  /// Whether a generation is currently in flight.
  bool get isLoading => _status == LessonGenerationStatus.loading;

  /// Whether the last generation failed.
  bool get hasError => _status == LessonGenerationStatus.failure;

  /// Marks a generation as started; clears any previous result or error.
  void beginGeneration() {
    _status = LessonGenerationStatus.loading;
    _lesson = null;
    _errorMessage = null;
    notifyListeners();
  }

  /// Publishes the generated [lesson] as the current result.
  void publishGenerated(Lesson lesson) {
    _lesson = lesson;
    _errorMessage = null;
    _status = LessonGenerationStatus.success;
    notifyListeners();
  }

  /// Records a generation failure with a user-facing [message].
  void reportError(String message) {
    _errorMessage = message;
    _status = LessonGenerationStatus.failure;
    notifyListeners();
  }

  /// Clears the generated lesson and resets to the initial state.
  void clear() {
    _status = LessonGenerationStatus.initial;
    _lesson = null;
    _errorMessage = null;
    notifyListeners();
  }
}
