import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../entities/entities.dart';
import '../repositories/pokemon_cards_repository.dart';
import 'usecase.dart';

/// Caso de uso para buscar cartas por nombre
class SearchCards extends UseCase<List<PokemonCard>, SearchCardsParams> {
  SearchCards(this.repository);

  final PokemonCardsRepository repository;

  @override
  Future<Either<Failure, List<PokemonCard>>> call(SearchCardsParams params) async {
    if (params.query.trim().isEmpty) {
      return Left(InvalidInputFailure('La consulta de búsqueda no puede estar vacía'));
    }

    if (params.query.trim().length < 2) {
      return Left(InvalidInputFailure('La consulta de búsqueda debe tener al menos 2 caracteres'));
    }

    return await repository.searchCards(
      query: params.query.trim(),
      page: params.page,
      pageSize: params.pageSize,
    );
  }
}

/// Parámetros para el caso de uso SearchCards
class SearchCardsParams extends Equatable {
  const SearchCardsParams({
    required this.query,
    this.page = 1,
    this.pageSize = 20,
  });

  final String query;
  final int page;
  final int pageSize;

  @override
  List<Object> get props => [query, page, pageSize];

  @override
  String toString() => 'SearchCardsParams(query: $query, page: $page, pageSize: $pageSize)';
}