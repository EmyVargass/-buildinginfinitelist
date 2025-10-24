import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../entities/entities.dart';
import '../repositories/pokemon_cards_repository.dart';
import 'usecase.dart';

/// Caso de uso para obtener una carta específica por su ID
class GetCardById extends UseCase<PokemonCard, GetCardByIdParams> {
  GetCardById(this.repository);

  final PokemonCardsRepository repository;

  @override
  Future<Either<Failure, PokemonCard>> call(GetCardByIdParams params) async {
    if (params.cardId.isEmpty) {
      return Left(InvalidInputFailure('El ID de la carta no puede estar vacío'));
    }

    return await repository.getCardById(params.cardId);
  }
}

/// Parámetros para el caso de uso GetCardById
class GetCardByIdParams extends Equatable {
  const GetCardByIdParams({required this.cardId});

  final String cardId;

  @override
  List<Object> get props => [cardId];

  @override
  String toString() => 'GetCardByIdParams(cardId: $cardId)';
}