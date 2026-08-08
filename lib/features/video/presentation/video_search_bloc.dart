import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../data/video_repository.dart';
import '../domain/video_search_result.dart';

sealed class VideoSearchEvent extends Equatable {
  const VideoSearchEvent();
  @override
  List<Object> get props => [];
}

final class VideoSearchSubmitted extends VideoSearchEvent {
  const VideoSearchSubmitted(this.query, this.language);
  final String query;
  final String language;
  @override
  List<Object> get props => [query, language];
}

enum VideoSearchStatus { initial, loading, success, failure }

class VideoSearchState extends Equatable {
  const VideoSearchState(
      {this.status = VideoSearchStatus.initial,
      this.results = const [],
      this.errorMessage});
  final VideoSearchStatus status;
  final List<VideoSearchResult> results;
  final String? errorMessage;
  @override
  List<Object?> get props => [status, results, errorMessage];
}

class VideoSearchBloc extends Bloc<VideoSearchEvent, VideoSearchState> {
  VideoSearchBloc(this._repository) : super(const VideoSearchState()) {
    on<VideoSearchSubmitted>(_search);
  }
  final VideoRepository _repository;
  Future<void> _search(
      VideoSearchSubmitted event, Emitter<VideoSearchState> emit) async {
    emit(const VideoSearchState(status: VideoSearchStatus.loading));
    try {
      emit(VideoSearchState(
          status: VideoSearchStatus.success,
          results: await _repository.search(event.query, event.language)));
    } catch (error) {
      emit(VideoSearchState(
          status: VideoSearchStatus.failure, errorMessage: error.toString()));
    }
  }
}
