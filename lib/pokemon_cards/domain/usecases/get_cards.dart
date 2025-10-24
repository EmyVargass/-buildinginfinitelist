import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../entities/entities.dart';
import '../repositories/pokemon_cards_repository.dart';
import 'usecase.dart';

/// Caso de uso para obtener una lista de cartas Pokémon con filtros opcionales
class GetCards extends UseCase<List<PokemonCard>, GetCardsParams> {
  GetCards(this.repository);

  final PokemonCardsRepository repository;

  @override
  Future<Either<Failure, List<PokemonCard>>> call(GetCardsParams params) async {
    return await repository.getCards(
      page: params.page,
      pageSize: params.pageSize,
      name: params.name,
      types: params.types,
      set: params.set,
    );
  }
}

/// Parámetros para el caso de uso GetCards
class GetCardsParams extends Equatable {
  const GetCardsParams({
    this.page = 1,
    this.pageSize = 20,
    this.name,
    this.types,
    this.set,
  });

  final int page;
  final int pageSize;
  final String? name;
  final List<String>? types;
  final String? set;

  @override
  List<Object?> get props => [page, pageSize, name, types, set];

  @override
  String toString() {
    return 'GetCardsParams(page: $page, pageSize: $pageSize, name: $name, types: $types, set: $set)';
  }
}