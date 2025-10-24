import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pokemon_carta_tcg/pokemon_cards/domain/entities/pokemon_card.dart';
import 'package:pokemon_carta_tcg/pokemon_cards/domain/repositories/pokemon_card_repository.dart';
import 'package:pokemon_carta_tcg/pokemon_cards/presentation/bloc/pokemon_card_bloc.dart';

class MockPokemonCardRepository extends Mock implements PokemonCardRepository {}

void main() {
  group('PokemonCardBloc', () {
    late PokemonCardBloc pokemonCardBloc;
    late MockPokemonCardRepository mockRepository;

    setUp(() {
      mockRepository = MockPokemonCardRepository();
      pokemonCardBloc = PokemonCardBloc(pokemonCardRepository: mockRepository);
    });

    tearDown(() {
      pokemonCardBloc.close();
    });

    const mockCards = [
      PokemonCard(
        id: '1',
        name: 'Pikachu',
        imageUrl: 'https://example.com/pikachu.png',
        hp: '60',
        supertype: 'Pokémon',
      ),
      PokemonCard(
        id: '2',
        name: 'Charizard',
        imageUrl: 'https://example.com/charizard.png',
        hp: '120',
        supertype: 'Pokémon',
      ),
    ];

    test('initial state is correct', () {
      expect(
        pokemonCardBloc.state,
        equals(const PokemonCardState()),
      );
    });

    group('CardsFetched', () {
      test('emits [success] when cards are fetched successfully', () async {
        // Arrange
        when(() => mockRepository.getCards(page: 1, pageSize: 20))
            .thenAnswer((_) async => mockCards);

        // Act & Assert
        expectLater(
          pokemonCardBloc.stream,
          emitsInOrder([
            const PokemonCardState(
              status: PokemonCardStatus.success,
              cards: mockCards,
              hasReachedMax: false,
            ),
          ]),
        );

        pokemonCardBloc.add(CardsFetched());
      });

      test('sets hasReachedMax to true when getting empty list', () async {
        // Arrange
        when(() => mockRepository.getCards(page: 1, pageSize: 20))
            .thenAnswer((_) async => []);

        // Act
        pokemonCardBloc.add(CardsFetched());
        await Future.delayed(const Duration(milliseconds: 100));

        // Assert
        expect(pokemonCardBloc.state.status, PokemonCardStatus.success);
        expect(pokemonCardBloc.state.hasReachedMax, true);
        expect(pokemonCardBloc.state.cards, isEmpty);
      });

      test('emits [failure] when repository throws an exception', () async {
        // Arrange
        when(() => mockRepository.getCards(page: 1, pageSize: 20))
            .thenThrow(Exception('Network error'));

        // Act & Assert
        expectLater(
          pokemonCardBloc.stream,
          emitsInOrder([
            const PokemonCardState(
              status: PokemonCardStatus.failure,
            ),
          ]),
        );

        pokemonCardBloc.add(CardsFetched());
      });
    });

    group('CardsRefreshed', () {
      test('emits [success] when cards are refreshed successfully', () async {
        // Arrange
        when(() => mockRepository.getCards(page: 1, pageSize: 20))
            .thenAnswer((_) async => mockCards);

        // Act & Assert
        expectLater(
          pokemonCardBloc.stream,
          emitsInOrder([
            const PokemonCardState(
              status: PokemonCardStatus.initial,
              cards: [],
              hasReachedMax: false,
            ),
            const PokemonCardState(
              status: PokemonCardStatus.success,
              cards: mockCards,
              hasReachedMax: false,
            ),
          ]),
        );

        pokemonCardBloc.add(CardsRefreshed());
      });

      test('emits [failure] when refresh fails', () async {
        // Arrange
        when(() => mockRepository.getCards(page: 1, pageSize: 20))
            .thenThrow(Exception('Network error'));

        // Act & Assert
        expectLater(
          pokemonCardBloc.stream,
          emitsInOrder([
            const PokemonCardState(
              status: PokemonCardStatus.initial,
              cards: [],
              hasReachedMax: false,
            ),
            const PokemonCardState(
              status: PokemonCardStatus.failure,
              cards: [],
              hasReachedMax: false,
            ),
          ]),
        );

        pokemonCardBloc.add(CardsRefreshed());
      });
    });
  });
}