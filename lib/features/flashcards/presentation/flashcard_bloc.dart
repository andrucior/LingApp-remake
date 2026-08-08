import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../data/flashcard_repository.dart';
import '../domain/flashcard.dart';

sealed class FlashcardEvent extends Equatable {
  const FlashcardEvent();
  @override
  List<Object> get props => [];
}
final class FlashcardsRequested extends FlashcardEvent { const FlashcardsRequested(); }
final class FlashcardAdded extends FlashcardEvent {
  const FlashcardAdded(this.caption, this.translation);
  final String caption;
  final String translation;
  @override List<Object> get props => [caption, translation];
}
final class FlashcardAdvanced extends FlashcardEvent { const FlashcardAdvanced(); }

enum FlashcardStatus { initial, loading, success, failure }
class FlashcardState extends Equatable {
  const FlashcardState({this.status = FlashcardStatus.initial, this.cards = const [], this.index = 0, this.errorMessage});
  final FlashcardStatus status;
  final List<Flashcard> cards;
  final int index;
  final String? errorMessage;
  bool get isComplete => cards.isNotEmpty && index >= cards.length;
  FlashcardState copyWith({FlashcardStatus? status, List<Flashcard>? cards, int? index, String? errorMessage}) => FlashcardState(status: status ?? this.status, cards: cards ?? this.cards, index: index ?? this.index, errorMessage: errorMessage);
  @override List<Object?> get props => [status, cards, index, errorMessage];
}

class FlashcardBloc extends Bloc<FlashcardEvent, FlashcardState> {
  FlashcardBloc(this._repository) : super(const FlashcardState()) {
    on<FlashcardsRequested>(_onRequested);
    on<FlashcardAdded>(_onAdded);
    on<FlashcardAdvanced>((event, emit) { if (state.index < state.cards.length) emit(state.copyWith(index: state.index + 1)); });
  }
  final FlashcardRepository _repository;
  Future<void> _onRequested(FlashcardsRequested event, Emitter<FlashcardState> emit) async {
    emit(state.copyWith(status: FlashcardStatus.loading, errorMessage: null));
    try { emit(FlashcardState(status: FlashcardStatus.success, cards: await _repository.fetch())); } catch (error) { emit(state.copyWith(status: FlashcardStatus.failure, errorMessage: error.toString())); }
  }
  Future<void> _onAdded(FlashcardAdded event, Emitter<FlashcardState> emit) async {
    try { final card = await _repository.add(caption: event.caption, translation: event.translation); emit(state.copyWith(cards: [...state.cards, card])); } catch (error) { emit(state.copyWith(errorMessage: error.toString())); }
  }
}
