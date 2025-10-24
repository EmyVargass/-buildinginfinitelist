import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:stream_transform/stream_transform.dart';
import '../../domain/entities/pokemon_card.dart';
import '../../domain/repositories/pokemon_card_repository.dart';

part 'pokemon_card_event.dart';
part 'pokemon_card_state.dart';

const _throttleDuration = Duration(milliseconds: 100);

EventTransformer<E> throttleDroppable<E>(Duration duration) {
  return (events, mapper) {
    return droppable<E>().call(events.throttle(duration), mapper);
  };
}

class PokemonCardBloc extends Bloc<PokemonCardEvent, PokemonCardState> {
  PokemonCardBloc({required PokemonCardRepository pokemonCardRepository})
      : _pokemonCardRepository = pokemonCardRepository,
        super(const PokemonCardState()) {
    on<CardsFetched>(
      _onCardsFetched,
      transformer: throttleDroppable(_throttleDuration),
    );
    on<CardsRefreshed>(_onCardsRefreshed);
    on<FilterChanged>(_onFilterChanged);
  }

  final PokemonCardRepository _pokemonCardRepository;
  int _currentPage = 1;

  Future<void> _onCardsFetched(
    CardsFetched event,
    Emitter<PokemonCardState> emit,
  ) async {
    if (state.hasReachedMax) return;
    try {
      if (state.status == PokemonCardStatus.initial) {
        final cards = await _pokemonCardRepository.getCards(
          page: _currentPage,
          typeFilters: state.activeFilters.isNotEmpty ? state.activeFilters : null,
        );
        _currentPage++;
        return emit(state.copyWith(
          status: PokemonCardStatus.success,
          cards: cards,
          hasReachedMax: false,
        ));
      }

      final cards = await _pokemonCardRepository.getCards(
        page: _currentPage,
        typeFilters: state.activeFilters.isNotEmpty ? state.activeFilters : null,
      );
      _currentPage++;
      if (cards.isEmpty) {
        emit(state.copyWith(hasReachedMax: true));
      } else {
        emit(state.copyWith(
          status: PokemonCardStatus.success,
          cards: List.of(state.cards)..addAll(cards),
          hasReachedMax: false,
        ));
      }
    } catch (_) {
      emit(state.copyWith(status: PokemonCardStatus.failure));
    }
  }

  Future<void> _onCardsRefreshed(
    CardsRefreshed event,
    Emitter<PokemonCardState> emit,
  ) async {
    _currentPage = 1;
    emit(const PokemonCardState()); // Reset to initial state
    
    try {
      final cards = await _pokemonCardRepository.getCards(
        page: _currentPage,
        typeFilters: state.activeFilters.isNotEmpty ? state.activeFilters : null,
      );
      _currentPage++;
      emit(state.copyWith(
        status: PokemonCardStatus.success,
        cards: cards,
        hasReachedMax: false,
      ));
    } catch (_) {
      emit(state.copyWith(status: PokemonCardStatus.failure));
    }
  }

  Future<void> _onFilterChanged(
    FilterChanged event,
    Emitter<PokemonCardState> emit,
  ) async {
    // Actualizar filtros y resetear estado
    _currentPage = 1;
    emit(state.copyWith(
      status: PokemonCardStatus.initial,
      cards: [],
      hasReachedMax: false,
      activeFilters: event.newFilters,
    ));
    
    // Cargar datos con nuevos filtros
    try {
      final cards = await _pokemonCardRepository.getCards(
        page: _currentPage,
        typeFilters: event.newFilters.isNotEmpty ? event.newFilters : null,
      );
      _currentPage++;
      emit(state.copyWith(
        status: PokemonCardStatus.success,
        cards: cards,
        hasReachedMax: cards.isEmpty,
      ));
    } catch (_) {
      emit(state.copyWith(status: PokemonCardStatus.failure));
    }
  }
}