import 'package:dartz/dartz.dart';
import 'package:meta/meta.dart';
import '../entities/entities.dart';

/// Contrato abstracto que define las operaciones disponibles para las cartas Pokémon.
/// 
/// Esta interfaz define qué puede hacer el sistema con las cartas Pokémon,
/// pero no especifica cómo se implementa. La implementación concreta estará
/// en la capa de datos.
@immutable
abstract class PokemonCardsRepository {
  /// Obtiene una lista de cartas Pokémon con paginación opcional
  /// 
  /// [page] - Número de página (opcional, por defecto 1)
  /// [pageSize] - Tamaño de página (opcional, por defecto 20)
  /// [name] - Filtro por nombre (opcional)
  /// [types] - Filtro por tipos (opcional)
  /// [set] - Filtro por conjunto (opcional)
  /// 
  /// Retorna [Either] con [Failure] en caso de error o [List<PokemonCard>] en caso de éxito
  Future<Either<Failure, List<PokemonCard>>> getCards({
    int page = 1,
    int pageSize = 20,
    String? name,
    List<String>? types,
    String? set,
  });

  /// Obtiene una carta específica por su ID
  /// 
  /// [cardId] - Identificador único de la carta
  /// 
  /// Retorna [Either] con [Failure] en caso de error o [PokemonCard] en caso de éxito
  Future<Either<Failure, PokemonCard>> getCardById(String cardId);

  /// Obtiene todas las cartas de un conjunto específico
  /// 
  /// [setId] - Identificador del conjunto
  /// 
  /// Retorna [Either] con [Failure] en caso de error o [List<PokemonCard>] en caso de éxito
  Future<Either<Failure, List<PokemonCard>>> getCardsBySet(String setId);

  /// Busca cartas por nombre
  /// 
  /// [query] - Término de búsqueda
  /// [page] - Número de página (opcional, por defecto 1)
  /// [pageSize] - Tamaño de página (opcional, por defecto 20)
  /// 
  /// Retorna [Either] con [Failure] en caso de error o [List<PokemonCard>] en caso de éxito
  Future<Either<Failure, List<PokemonCard>>> searchCards({
    required String query,
    int page = 1,
    int pageSize = 20,
  });

  /// Obtiene la lista de todos los conjuntos disponibles
  /// 
  /// Retorna [Either] con [Failure] en caso de error o [List<PokemonSet>] en caso de éxito
  Future<Either<Failure, List<PokemonSet>>> getSets();

  /// Obtiene información de un conjunto específico
  /// 
  /// [setId] - Identificador del conjunto
  /// 
  /// Retorna [Either] con [Failure] en caso de error o [PokemonSet] en caso de éxito
  Future<Either<Failure, PokemonSet>> getSetById(String setId);

  /// Obtiene los tipos de Pokémon disponibles
  /// 
  /// Retorna [Either] con [Failure] en caso de error o [List<String>] en caso de éxito
  Future<Either<Failure, List<String>>> getTypes();

  /// Guarda una carta en favoritos (cache local)
  /// 
  /// [card] - Carta a guardar en favoritos
  /// 
  /// Retorna [Either] con [Failure] en caso de error o [void] en caso de éxito
  Future<Either<Failure, void>> saveFavoriteCard(PokemonCard card);

  /// Remueve una carta de favoritos
  /// 
  /// [cardId] - ID de la carta a remover
  /// 
  /// Retorna [Either] con [Failure] en caso de error o [void] en caso de éxito
  Future<Either<Failure, void>> removeFavoriteCard(String cardId);

  /// Obtiene todas las cartas favoritas guardadas localmente
  /// 
  /// Retorna [Either] con [Failure] en caso de error o [List<PokemonCard>] en caso de éxito
  Future<Either<Failure, List<PokemonCard>>> getFavoriteCards();

  /// Verifica si una carta está en favoritos
  /// 
  /// [cardId] - ID de la carta a verificar
  /// 
  /// Retorna [Either] con [Failure] en caso de error o [bool] en caso de éxito
  Future<Either<Failure, bool>> isFavoriteCard(String cardId);
}