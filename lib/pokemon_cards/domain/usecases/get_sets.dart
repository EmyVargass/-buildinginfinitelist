import 'package:dartz/dartz.dart';
import '../entities/entities.dart';
import '../repositories/pokemon_cards_repository.dart';
import 'usecase.dart';

/// Caso de uso para obtener todos los conjuntos de cartas disponibles
class GetSets extends UseCase<List<PokemonSet>, NoParams> {
  GetSets(this.repository);

  final PokemonCardsRepository repository;

  @override
  Future<Either<Failure, List<PokemonSet>>> call(NoParams params) async {
    return await repository.getSets();
  }
}