import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../data/lesson_repository.dart';
import '../domain/lesson.dart';

enum LessonStatus { initial, generating, ready, failure }

/// Holds the lifecycle of a generated lesson.
class LessonState extends Equatable {
  const LessonState({
    this.status = LessonStatus.initial,
    this.lesson,
    this.errorMessage,
  });

  final LessonStatus status;
  final Lesson? lesson;
  final String? errorMessage;

  LessonState copyWith({
    LessonStatus? status,
    Lesson? lesson,
    String? errorMessage,
  }) {
    return LessonState(
      status: status ?? this.status,
      lesson: lesson ?? this.lesson,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, lesson, errorMessage];
}

/// Drives lesson generation for [LessonScreen].
class LessonCubit extends Cubit<LessonState> {
  LessonCubit({required this._repository}) : super(const LessonState());

  final LessonRepository _repository;

  /// Generates a new lesson about [topic], replacing any previous one.
  Future<void> startGeneration({String topic = ''}) async {
    emit(state.copyWith(status: LessonStatus.generating, errorMessage: null));

    try {
      final lesson = await _repository.generateLesson(topic: topic);
      emit(state.copyWith(status: LessonStatus.ready, lesson: lesson));
    } catch (error) {
      emit(
        state.copyWith(
          status: LessonStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }
}
