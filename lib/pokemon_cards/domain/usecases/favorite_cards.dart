import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../entities/entities.dart';
import '../repositories/pokemon_cards_repository.dart';
import 'usecase.dart';

/// Caso de uso para manejar cartas favoritas - agregar una carta a favoritos
class SaveFavoriteCard extends UseCase<void, SaveFavoriteCardParams> {
  SaveFavoriteCard(this.repository);

  final PokemonCardsRepository repository;

  @override
  Future<Either<Failure, void>> call(SaveFavoriteCardParams params) async {
    return await repository.saveFavoriteCard(params.card);
  }
}

/// Parámetros para el caso de uso SaveFavoriteCard
class SaveFavoriteCardParams extends Equatable {
  const SaveFavoriteCardParams({required this.card});

  final PokemonCard card;

  @override
  List<Object> get props => [card];
}

/// Caso de uso para remover una carta de favoritos
class RemoveFavoriteCard extends UseCase<void, RemoveFavoriteCardParams> {
  RemoveFavoriteCard(this.repository);

  final PokemonCardsRepository repository;

  @override
  Future<Either<Failure, void>> call(RemoveFavoriteCardParams params) async {
    if (params.cardId.isEmpty) {
      return Left(InvalidInputFailure('El ID de la carta no puede estar vacío'));
    }

    return await repository.removeFavoriteCard(params.cardId);
  }
}

/// Parámetros para el caso de uso RemoveFavoriteCard
class RemoveFavoriteCardParams extends Equatable {
  const RemoveFavoriteCardParams({required this.cardId});

  final String cardId;

  @override
  List<Object> get props => [cardId];
}

/// Caso de uso para obtener todas las cartas favoritas
class GetFavoriteCards extends UseCase<List<PokemonCard>, NoParams> {
  GetFavoriteCards(this.repository);

  final PokemonCardsRepository repository;

  @override
  Future<Either<Failure, List<PokemonCard>>> call(NoParams params) async {
    return await repository.getFavoriteCards();
  }
}

/// Caso de uso para verificar si una carta está en favoritos
class IsFavoriteCard extends UseCase<bool, IsFavoriteCardParams> {
  IsFavoriteCard(this.repository);

  final PokemonCardsRepository repository;

  @override
  Future<Either<Failure, bool>> call(IsFavoriteCardParams params) async {
    if (params.cardId.isEmpty) {
      return Left(InvalidInputFailure('El ID de la carta no puede estar vacío'));
    }

    return await repository.isFavoriteCard(params.cardId);
  }
}

/// Parámetros para el caso de uso IsFavoriteCard
class IsFavoriteCardParams extends Equatable {
  const IsFavoriteCardParams({required this.cardId});

  final String cardId;

  @override
  List<Object> get props => [cardId];
}