import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../data/music_repository.dart';
import '../domain/song.dart';

sealed class MusicSearchEvent extends Equatable {
  const MusicSearchEvent();
  @override
  List<Object> get props => [];
}

final class MusicLoginRequested extends MusicSearchEvent {
  const MusicLoginRequested();
}

final class MusicLogoutRequested extends MusicSearchEvent {
  const MusicLogoutRequested();
}

final class MusicSearchSubmitted extends MusicSearchEvent {
  const MusicSearchSubmitted(this.query, this.language);
  final String query;
  final String language;
  @override
  List<Object> get props => [query, language];
}

enum MusicSearchStatus { initial, loading, success, failure }

class MusicSearchState extends Equatable {
  const MusicSearchState(
      {this.status = MusicSearchStatus.initial,
      this.songs = const [],
      this.authenticated = false,
      this.authenticating = false,
      this.errorMessage});
  final MusicSearchStatus status;
  final List<Song> songs;
  final bool authenticated;
  final bool authenticating;
  final String? errorMessage;
  MusicSearchState copyWith(
          {MusicSearchStatus? status,
          List<Song>? songs,
          bool? authenticated,
          bool? authenticating,
          String? errorMessage}) =>
      MusicSearchState(
          status: status ?? this.status,
          songs: songs ?? this.songs,
          authenticated: authenticated ?? this.authenticated,
          authenticating: authenticating ?? this.authenticating,
          errorMessage: errorMessage);
  @override
  List<Object?> get props =>
      [status, songs, authenticated, authenticating, errorMessage];
}

class MusicSearchBloc extends Bloc<MusicSearchEvent, MusicSearchState> {
  MusicSearchBloc(this._repository)
      : super(MusicSearchState(authenticated: _repository.isAuthenticated)) {
    on<MusicLoginRequested>(_login);
    on<MusicLogoutRequested>(_logout);
    on<MusicSearchSubmitted>(_search);
  }
  final MusicRepository _repository;
  Future<void> _login(
      MusicLoginRequested event, Emitter<MusicSearchState> emit) async {
    emit(state.copyWith(authenticating: true));
    try {
      await _repository.login();
      emit(state.copyWith(
          authenticated: _repository.isAuthenticated, authenticating: false));
    } catch (error) {
      emit(state.copyWith(
          authenticating: false, errorMessage: error.toString()));
    }
  }

  Future<void> _logout(
      MusicLogoutRequested event, Emitter<MusicSearchState> emit) async {
    await _repository.logout();
    emit(const MusicSearchState());
  }

  Future<void> _search(
      MusicSearchSubmitted event, Emitter<MusicSearchState> emit) async {
    emit(state.copyWith(status: MusicSearchStatus.loading, errorMessage: null));
    try {
      emit(state.copyWith(
          status: MusicSearchStatus.success,
          songs: await _repository.search(event.query, event.language),
          authenticated: _repository.isAuthenticated));
    } catch (error) {
      emit(state.copyWith(
          status: MusicSearchStatus.failure, errorMessage: error.toString()));
    }
  }
}
